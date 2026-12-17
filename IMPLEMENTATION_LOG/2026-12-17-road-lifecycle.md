# ปิดกติกาจบแข่ง `ROAD`: นับเวลาต่อรถ, 3-car finish gate, หมดเวลา 42,000 ticks และเมนูพัก 3 ตัวเลือก (`T19`, `T01`, `R08`)

17 ธันวาคม 2026 · สาขา `gameplay` · อ้างอิง [ตารางสถานะ](NATIVE_PARITY_STATUS.md) · [ข้อ 1 พักเกม](2026-12-15-road-pause-resume-quit.md) · [ข้อรอบและเส้นชัย](2026-12-15-road-lap-finish.md) · [ข้อ 19 หมดเวลา](2026-12-16-road-timeout.md)

## ปัญหาที่พบ

1. **ตัวจับเวลา HUD และรอบใช้ `sim.ticks` กลาง** ใน [road_sim_physics.cpp](../src/scenes/road/road_sim_physics.cpp) และ [road_render.cpp](../src/scenes/road/road_render.cpp) ทำให้เวลาเดินตั้งแต่ไฟเขียวก่อนข้ามเส้นเริ่มและไม่หยุดเมื่อเข้าเส้นชัย รวมถึงยังไม่มีการเก็บอันดับจบ `finish_rank` แยกต่อรถทั้ง 8 คัน
2. **เงื่อนไขจบแข่งเดิมตัดจบเมื่อผู้เล่นเข้าเส้นชัยคนเดียว** ยังไม่มีเกณฑ์ `finished_cars >= 3` (`LE 0x59F84`), เกณฑ์หมดเวลา `42,000` ticks (`race_clock`), แบนเนอร์ผลแข่ง `YOU WIN!` / `WELL DONE!` / `YOU LOSE!`, และโครงสร้างส่งผลแข่ง `wrf_race_result_v2` สำหรับส่งต่อไปยัง `HISORT`/`GOV`
3. **เมนูพักเดิมมีเพียง 2 ตัวเลือก (`resume`/`quit`)** ยังไม่มีตัวเลือก `LOSE`, การป้องกันกด `Esc` ก่อน `ticks >= 70`, และการคงเมนูพักเมื่อกด `Esc` ซ้ำ

## สิ่งที่แก้ไข

- **[src/abi/module_abi.h](../src/abi/module_abi.h)**: เพิ่ม `wrf_race_entry_v2` และ `wrf_race_result_v2` ต่อท้าย `wrf_state_v2` (`race_result`) โดยคงตำแหน่งฟิลด์เดิมก่อนหน้าทั้งหมด
- **[src/scenes/road/road.h](../src/scenes/road/road.h)** และ **[src/scenes/road/road_sim.cpp](../src/scenes/road/road_sim.cpp)**:
  - เพิ่ม `finish_rank`, `race_ticks`, `lap_ticks` ใน `Car` และ `kTimeoutTicks = 42000u`, `race_clock`, `finished_count`, `finish_status` ใน `RaceSimulation`
  - เพิ่ม `evaluate_finish_gate()` (`finished_cars >= 3` → ถ้า `race_clock >= 42000` ตั้ง `finish_status = 2`, ถ้าผู้เล่นจบตั้ง `finish_status = 1` ทับแม้พอดี tick `42000`) และ `forfeit_race()`
- **[src/scenes/road/road_sim_physics.cpp](../src/scenes/road/road_sim_physics.cpp)**: ปรับ `step_surfaces_and_laps()` ให้เริ่มนับ `race_ticks`/`lap_ticks` เมื่อรถแต่ละคันข้ามเส้นเริ่ม (`lap >= 1`), บันทึก `best_lap` เฉพาะรอบที่เร็วกว่า (ไม่เขียนรอบ `0→1`), และกำหนด `finish_rank` ครั้งเดียวเมื่อข้ามเส้นชัย (`lap > sim.limit`) ก่อนหมดเวลา
- **[src/scenes/road/road_render.h](../src/scenes/road/road_render.h)** และ **[src/scenes/road/road_render.cpp](../src/scenes/road/road_render.cpp)**:
  - แสดงเวลา HUD จาก `car.race_ticks`, `car.lap_ticks`, `car.best_lap`
  - เพิ่มเมนูพัก 3 ตัวเลือก (`> continue`, `  lose`, `  quit`) และแบนเนอร์จบแข่ง `you win!` / `well done!` / `you lose!` พร้อม `enter to return`
- **[src/scenes/road/road.cpp](../src/scenes/road/road.cpp)**:
  - เพิ่ม `write_race_result()` บันทึกผลทั้ง 8 คันลง `state->race_result` (ให้ `total_ticks = 0` เมื่อ `finish_rank == -1` และคง `best_lap_ticks` ไว้) พร้อม trace `road_result` / `road_lose`
  - กด `Esc` เปิดพักเมื่อ `ticks >= 70` (ไม่ปิดเมื่อกด `Esc` ซ้ำ), `Up` จาก `CONTINUE` วนไป `QUIT` (คงความเข้ากันได้กับสคริปต์เดิม), และ `LOSE` ตั้ง `finish_status = 2` พร้อมบันทึก `race_result`

## ผลทดสอบ

### 1. ชุดทดสอบ Headless (`verify_road_lifecycle_headless.cpp`) — **ผ่าน 4/4**

- **Case 1 (per-car `race_ticks`, `best_lap`, single `finish_rank`)**: ข้าม `0→1` ไม่ตั้ง `best_lap`, รอบช้าไม่เขียนทับ, รอบเร็วกว่าอัปเดต, ข้ามซ้ำหลังจบไม่แก้ `finish_rank`/`race_ticks`/`best_lap` — **PASS**
- **Case 2 (3-car finish gate + banners)**: จบที่ 1–2 คันยังไม่ตัดจบจนคันที่ 3 เข้าเส้น; ตรวจภาพแบนเนอร์ `YOU WIN!`, `WELL DONE!`, `YOU LOSE!` — **PASS**
- **Case 3 (timeout `42000`: `test4`, `test5`, `test6`, `c2`)**: `< 3` คันที่ `42020` ยังไม่ตัดจบจนคันที่ 3 เข้าเส้น, `41999` ยังไม่ตัดและ `42000` ตัดเป็นสถานะ `2`, `c2` ส่ง `total_ticks=0` และคง `best_lap=3312`, `test5` เข้าเส้นพอดี `42000` ได้สถานะ `1` — **PASS**
- **Case 4 (`road.so` ABI pause 3-options, `Esc < 70`, freeze, `LOSE -> race_result`)**: กด `Esc` ก่อน tick `70` ไม่พัก, กดหลัง `70` เปิดเมนู, กด `Esc` ซ้ำค้างเมนูเดิมและเฟรมแช่แข็ง, `Down → Enter` (`LOSE`) ตั้ง `result_ready=1`, `finish_status=2`, `finish_rank=-1`, `total_ticks=0` แล้ว `Enter` กลับ `START` โดย `race_result` ยังอยู่ — **PASS**

### 2. ชุดทดสอบ X11 + ALSA (`verify_road_lifecycle_x11.py`) — **ผ่าน**

- ทดสอบบน Scotland: พักเกม (`x11-pause.png`), กด `Escape` ซ้ำไม่ปิดและไม่มี `road_state` เดินต่อ, กด `Return` (`CONTINUE`) กลับมาขับต่อได้, พักแล้วกด `Down → Return` (`LOSE`) ได้ `road_lose` + `road_result finish_status=2 player_rank=-1 total_ticks=0` (`x11-lose.png`) และกด `Return` กลับ `START`, และทดสอบพักแล้ว `Up → Return` (`QUIT`) ออกสะอาด (`underruns=0`, `dropped=0`) — [report.json](evidence/2026-12-17-road-lifecycle/report.json)

### 3. ชุดทดสอบถดถอยทั้งหมด — **ผ่านครบ**

- **`verify_source_layout.py --with-hiscore`**:
  - Boundary: `data_only_input_files: 1469`, `file_count: 1474`, `isolated_build_matches_install: true`
  - `front-scores`: `reference_frame40_native_tick: 39`, `truncated_and_invalid_rows: "passed"`
  - `verify_native_routes.py --with-hiscore`: `pass: true` (`high-scores` 13 handoffs, `alsa_samples_accepted: 104809`, `underruns=0`, `dropped=0`; `scotland` 15 handoffs, `alsa_samples_accepted: 544024`, `underruns=0`, `dropped=0`)
- **`verify_native_gameplay.py`** (รันบน `build/tmp-lifecycle-install` ที่มี `SETUP.CFG` ค่าเริ่มต้น `a4bed94b...`): `pass: true` ครบ 5/5 สนาม (`kyoto`, `new_york`, `himalayas`, `hawaii`, `scotland_bonus`), `underruns=0`, `dropped=0`

## ภาพจุดตรวจ 320×200

- [pause-3options.png](evidence/2026-12-17-road-lifecycle/pause-3options.png): เมนูพัก 3 ตัวเลือก (`CONTINUE` / `LOSE` / `QUIT`)
- [finish-win.png](evidence/2026-12-17-road-lifecycle/finish-win.png): แบนเนอร์ `YOU WIN!` เมื่อจบที่ 1 หลังครบ 3 คัน
- [finish-timeout-lose.png](evidence/2026-12-17-road-lifecycle/finish-timeout-lose.png): แบนเนอร์ `YOU LOSE!` เมื่อหมดเวลา `42,000` ticks (คง `BEST LAP`)
- [x11-pause.png](evidence/2026-12-17-road-lifecycle/x11-pause.png) และ [x11-lose.png](evidence/2026-12-17-road-lifecycle/x11-lose.png): จับภาพจากหน้าต่าง X11 จริง

## วิธีทำซ้ำ

รันจากรากโครงการ:

```sh
python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/tmp-lifecycle-assets
bash scripts/build_native_game.sh build/tmp-lifecycle-assets build/tmp-lifecycle-install

cc -std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Wall -Wextra -Wpedantic -Isrc/abi -Isrc/compat -Isrc/scenes/common -c src/scenes/common/indexed_png.c -o /tmp/hl_indexed_png.o
cc -std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Wall -Wextra -Wpedantic -Isrc/abi -Isrc/compat -Isrc/scenes/common -c src/scenes/common/front_font.c -o /tmp/hl_front_font.o
cc -std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Wall -Wextra -Wpedantic -Isrc/abi -Isrc/compat -Isrc/scenes/common -c src/scenes/road/road_physics.c -o /tmp/hl_road_physics.o
c++ -std=c++17 -O2 -Wall -Wextra -Wpedantic -DHWY_SHARED_DEFINE -Isrc/abi -Isrc/compat -Isrc/scenes/common -Isrc/scenes/road \
  IMPLEMENTATION_LOG/evidence/2026-12-17-road-lifecycle/verify_road_lifecycle_headless.cpp \
  src/scenes/common/simd_blit.cpp src/scenes/road/road_ai.cpp src/scenes/road/road_assets.cpp \
  src/scenes/road/road_collision.cpp src/scenes/road/road_course_config.cpp src/scenes/road/road_ground.cpp \
  src/scenes/road/road_moving.cpp src/scenes/road/road_render.cpp src/scenes/road/road_sim.cpp \
  src/scenes/road/road_sim_physics.cpp src/scenes/road/road_track.cpp src/scenes/road/road_view.cpp \
  src/scenes/road/road_weapons.cpp /tmp/hl_indexed_png.o /tmp/hl_front_font.o /tmp/hl_road_physics.o \
  -lpng -lhwy -ldl -lm -o /tmp/verify_road_lifecycle_headless
/tmp/verify_road_lifecycle_headless build/tmp-lifecycle-install IMPLEMENTATION_LOG/evidence/2026-12-17-road-lifecycle

DISPLAY=:0 python3 -B IMPLEMENTATION_LOG/evidence/2026-12-17-road-lifecycle/verify_road_lifecycle_x11.py \
  build/tmp-lifecycle-install IMPLEMENTATION_LOG/evidence/2026-12-17-road-lifecycle
DISPLAY=:0 /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
  scripts/verify_source_layout.py build/tmp-lifecycle-assets build/tmp-lifecycle-layout --with-hiscore
DISPLAY=:0 python3 -B scripts/verify_native_gameplay.py build/tmp-lifecycle-install build/tmp-lifecycle-gameplay
rm -rf build/tmp-lifecycle-assets build/tmp-lifecycle-layout build/tmp-lifecycle-install build/tmp-lifecycle-gameplay /tmp/hl_*.o /tmp/verify_road_lifecycle_headless
```
