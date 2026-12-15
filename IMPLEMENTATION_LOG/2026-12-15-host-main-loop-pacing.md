# ย้าย Main Loop และ Frame Pacing 70 Hz มาไว้ที่ Host

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

1. เดิมแต่ละโมดูลฉาก (`front.c`, `selection.c`, `road.cpp`) ต่างถือเวลาและเรียก `clock_nanosleep` / `nanosleep` / `std::this_thread::sleep_until` เอง ในขณะที่ host ([`module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp)) เรียก `scene->update()` แบบวนซ้ำแล้วค่อย `services.pump_audio()`
2. ทำให้จังหวะ 70 Hz, catch-up cap, และการปิดโมดูลกระจัดกระจายอยู่ตามฉากต่างๆ และซ้ำซ้อนเมื่อเตรียมย้ายไป host loop เดียวสำหรับ SDL

งานนี้ย้าย fixed-timestep loop 70 Hz, catch-up cap (`max_catchup_ticks = 5`), และการ `sleep_until` มาไว้ที่ host ([`module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp)) และตัดโค้ดนับเวลา/sleep ออกจากฉากทั้งสาม โดยคง `WRF_SCENE_ABI_V2` และพฤติกรรมเกมเดิมไว้ 100%

## สิ่งที่แก้ไข

1. **[`src/abi/module_abi.h`](file:///home/arme/Projects/world-rally/src/abi/module_abi.h)**:
   - คงโครงสร้างและเวอร์ชัน `WRF_SCENE_ABI_V2` เดิม
   - อัปเดตคอมเมนต์ของ `wrf_scene_v2` ระบุว่า host เป็นเจ้าของลูป 70 Hz และเรียก `update` หนึ่งครั้งต่อ 1 tick โดยฉากไม่ต้อง sleep เอง
2. **[`src/host/module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp)**:
   - เพิ่ม `<chrono>` และ `<thread>`
   - ใน `run_scene()` กำหนด `tick_period = nanoseconds(1000000000 / 70)` และ `max_catchup_ticks = 5`
   - วนรัน `scene->update()` ตาม catch-up window เมื่อ `next_tick <= now` สูงสุดไม่เกิน 5 ticks ต่อรอบ, เรียก `services.pump_audio()` ก่อน `break` เมื่อเปลี่ยนฉากหรือปิดเกม, รีเซ็ต `next_tick = Clock::now() + tick_period` เมื่อ catch-up จนเต็มโควตาเพื่อกัน spiral-of-death, และ `std::this_thread::sleep_until(next_tick)` ที่ฝั่ง host
3. **[`src/scenes/front/front.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front.c)**:
   - ลบ `<errno.h>`, `<time.h>`, `start_clock`, `clock_gettime()`, และ `clock_nanosleep()` ท้าย `update()` (เหลือ `++tick;` ต่อ 1 การเรียก `update()`)
4. **[`src/scenes/selection/selection.c`](file:///home/arme/Projects/world-rally/src/scenes/selection/selection.c)**:
   - ลบ `<time.h>`, `previous_tick`, `clock_tick()`, และลูป catch-up + `nanosleep()` ใน `update()` ให้เดินแอนิเมชันและเรนเดอร์ 1 tick ต่อ 1 การเรียก `update()`
5. **[`src/scenes/road/road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp)**:
   - ลบ `<chrono>`, `<thread>`, `next_tick`, `tick_period`, `max_catchup_ticks`, ลูป catch-up และ `sleep_until()` ออกจาก `road.cpp` ให้ `update()` เดิน `race.step()` + `handle_events()` 1 tick เมื่อไม่ได้หยุดเกมหรือจบเกม

## วิธีทำซ้ำ

```sh
! grep -rn "sleep\|clock_gettime\|steady_clock\|<time.h>\|<chrono>\|<thread>" src/scenes/
python3 -B -c "import shutil, subprocess, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-res-'); p = Path(d.name) / 'res'; shutil.copytree('build/native-game/assets', p / 'assets'); shutil.copytree('build/native-game/data', p / 'data'); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_front_scores.py build/native-game
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing
```

## ผลทดสอบที่ตรวจได้

- ตรวจสอบไม่พบคำสั่ง timing/sleep ใน `src/scenes/`
- คอมไพล์ `build/native-game` ผ่านโดยไม่มี warning ภายใต้ `-Wall -Wextra -Wpedantic`
- `verify_front_scores.py`: ผ่าน (`reference_frame40_native_tick: 39`, `truncated_and_invalid_rows: "passed"`, ไม่มี delay จาก `clock_nanosleep`)
- `verify_source_layout.py` ([`native-boundary.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing/native-boundary.json), [`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing/routes/report.json), [`scotland.log`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing/routes/scotland.log)): `"pass": true`, `"isolated_build_matches_install": true`
  - **High Scores**: เวลารวม `4.76s`, `changed_vga6_pixels: 0` (`start`, `returned-down`, `returned-up`), `alsa_underruns: 0`, `alsa_samples_dropped: 0`
  - **Scotland**: เวลารวม `25.75s`, ช่วงแข่ง `20.73s`, `max_tick: 1076`, `prerace.png` `changed_vga6_pixels: 0`, `track05_matching_windows: 20`, `mixed_engine_ncc: 0.9875`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`

### ภาพจุดตรวจ (320×200)

- [`start.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing/routes/start.png)
- [`cup.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing/routes/cup.png)
- [`prerace.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing/routes/prerace.png)
- [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-main-loop-pacing/routes/driving.png)
