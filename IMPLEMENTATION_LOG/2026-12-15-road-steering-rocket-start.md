# ฟิสิกส์เลี้ยว/ดริฟต์ (`turn_drag`, `turn_force`, `lateral_adjustment`), เสียงล้อเอี๊ยด และออกตัวไฟเขียว (Rocket Start / Stall)

- วันที่: 2026-12-15
- สาขา: `gameplay` (ต่อจาก commit `e91ca368`)
- ขอบเขต: พอร์ตระบบแรงหน่วงและอาการไถลเวลาเข้าโค้งเต็มล็อก (`road_steering.c`, `road_lateral.c`, `road_distance.c`), เสียงล้อเอี๊ยด `Skid hard turn` (`0x28` = `ENGLAND.MOD` inst 8), และกลไกเร่งเครื่องช่วงนับถอยหลังไฟแดง-ไฟเขียว (Rocket Start / Over-rev Stall) จาก `road_speed.c` และ `ROAD.EXE`

---

## 1. แหล่งอ้างอิงจาก `ROAD.EXE` และโค้ด decomp

อ้างอิงจากโค้ด decomp ใน [road_steering.c](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_steering.c), [road_lateral.c](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_lateral.c), [road_distance.c](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_distance.c), [road_speed.c](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_speed.c) และไบนารี `WorldRal/ROAD.EXE` (LE Object 1):
- **แม่แบบรถ (`0x4ec38`, stride `0x14c`, `+0x9a` `base_turn_delay`)**: `[70, 40, 70, 1, 40, 35, 1, 35]`
- **ตารางพื้นผิวทั้ง 16 สนาม (`0x5b87f`, stride `32` ไบต์ต่อ surface)**:
  - `+0x04` (`turn_delay_factor`): ถนนปกติ `0xc000`, ถนนเปียก Scotland `surface 7` = `0x20000`, ลูกรัง/น้ำ (`0.625` / `0.6875`) = `0x88000`, อากาศ (`0x4d276`) = `0x10000`
  - `+0x0c` (`turn_drag_divisor`): ถนนปกติ `0x3000` (ยกเว้น Scotland `surface 5` = `0x4000`, ถนนเปียก `surface 7` = `0x10000`), ลูกรัง `0x4000`, น้ำ Scotland/Kyoto = `0xd000`, น้ำ Hawaii = `0x10000`
- **กลไก Steering Drag / Lateral Slide (`road_steering.c`, `road_lateral.c`, `road_distance.c`)**:
  - คิด `turn_limit` (บวก `+25%` เมื่อปล่อยคันเร่ง), `turn_increment` ตาม `speed / top`
  - เมื่อหมุนพวงมาลัยสุดล็อกค้างในทิศเดิมและความเร็ว `>= limit_speed - 0x28000` เกิน `delay = (base_turn_delay * turn_delay_factor) >> 16` tick จะเกิด `turn_force = -steering_fp` (หักล้างระยะขยับข้าง) และสะสม `turn_drag` ทีละ `rate / turn_drag_divisor` สูงสุด `speed >> 2`
  - เมื่อเปลี่ยนทิศหรือเปลี่ยนพื้นผิว คิด `lateral_target` / `lateral_timer = (0x1e0000 * turn_drag_divisor) >> 16` ให้เกิดอาการไถลค้างที่สั้นบนทางแห้ง (`0x5a000`) และยาวบนทางเปียก (`0x1e0000`)
  - เมื่อปล่อยเลี้ยว หัก `turn_drag` ออกจาก `car.speed` (`clear_turn_drag`) และลด `steering_fp` กลับ `0`
  - คิดระยะเดินหน้าสุทธิจาก `net_speed = speed - turn_drag` และหัก `penalty = (|curve_fp - steer_net_fp| * (net_speed >> 16)) >> 5`
- **เสียงล้อเอี๊ยด `Skid hard turn` (`0x23ecc..0x23f1c`)**: ใช้ `ENGLAND.MOD` instrument `8` (`skid_turn.wav`, `17,362` ไบต์, `12,049 Hz = 0x372c00 / 0x12c`, level `0x30`) เล่นวนผ่านช่องเดียวกับเบรก (`skid_voice`) เมื่อ `turn_force != 0` บนพื้น
- **Rocket Start / Over-rev Stall (`road_speed.c:39,45-51`, `0x510d6..0x51158`, `0x23e4c`)**:
  - ระหว่าง `countdown > 0` (หลังกล้องเข้ากริด) อัปเดต `start_preview` (`0x511da`) ด้วย `road_next_speed` และสะท้อนรอบเครื่องใน `engine_speed` (`min(240, start_preview * 5 / 0xdbd)`)
  - เมื่อไฟเขียวเริ่มต้น: ถ้า `start_preview` อยู่ในช่วง `[0xf000, 0x12000]` ตั้ง `start_boost_ticks = 200` (อัตราเร่ง `4×`); ถ้า `> 0x12000` ตั้ง `start_slow_ticks = 200` (อัตราเร่ง `1/4×`)

---

## 2. การเปลี่ยนแปลงที่ทำ

- `scripts/audio_convert.py`, `scripts/package_road.py`: สกัดและแพ็ก `assets/SFX/skid_turn.wav` (รวมเป็น `34` ไฟล์ใน `assets/SFX/`)
- `src/abi/module_abi.h`, `src/host/native_mixer.h`, `src/host/native_mixer.cpp`: กำหนด `WRF_ROAD_SKID_TURN = 0x28`, ย้ายคำสั่งหยุดเป็น `WRF_ROAD_SKID_STOP = 0x3e`, เปลี่ยน `brake_voice` เป็น `skid_voice`, เพิ่ม `skid_turn.wav` ใน `kRoadSfxSpecs` และ `preload_road_sfx()`
- `src/scenes/road/road.h`, `src/scenes/road/road_course_config.cpp`: เพิ่ม `turn_delay_factor` / `turn_drag_divisor` ลงทุก `Surface` ของทั้ง 16 สนาม, เพิ่มฟิลด์ steering drag/slide และ `RaceEventKind::rocket_start`, `start_preview`, `start_boost_ticks`, `start_slow_ticks`
- `src/scenes/road/road_sim_physics.h`, `src/scenes/road/road_sim_physics.cpp`, `src/scenes/road/road_sim.cpp`: เพิ่ม `base_turn_delay` ใน `CarTuning`, `step_countdown_preview()`, `update_player_steering()`, การคิด `turn_drag` + `penalty` ใน `step_vehicles()`, และล้างค่าใน `begin_recovery()`
- `src/scenes/road/road.cpp`: รองรับเสียงรอบเครื่องช่วงนับถอยหลัง, เล่น `WRF_ROAD_SKID_BRAKE` / `WRF_ROAD_SKID_TURN` / `WRF_ROAD_SKID_STOP` ตามสถานะจริง, และบันทึก `road_rocket_start` เมื่อเปิด `WRF_TRACE=1`

---

## 3. การสร้างและผลทดสอบทั้งหมด

1. **เตรียมทรัพยากรและบิลด์ `build/native-game`** (exit `0`, compiler warnings `0`, `assets/SFX/` มี `34` ไฟล์ `.wav`)
2. **ชุดทดสอบสัญญา headless (`verify_steering_rocket_headless.cpp`)** — **ผ่าน 4/4** (exit `0`):
   - Case 1: Rocket Start `[0xf000, 0x12000]` -> `start_boost_ticks = 200`, event `rocket_start` `flag=true`, เร่งออกตัว `4×`
   - Case 2: Over-rev Stall `> 0x12000` -> `start_slow_ticks = 200`, เร่งออกตัว `1/4×` และ under-rev `< 0xf000` ออกตัว `1×`
   - Case 3: `turn_drag`, `turn_force`, การหัก `turn_drag` ออกจาก `car.speed` เมื่อปล่อยเลี้ยว, และเทียบ `base_turn_delay` ระหว่าง Driver 3 (`1`) กับ Driver 0 (`70` -> `52` tick)
   - Case 4: `lateral_timer` บนทางแห้ง (`0x5a000`) เทียบทางเปียก (`0x1e0000`), แรงเสียดทาน `drift_abs` ลดความเร็วทางตรง, และเรนเดอร์ `driver3_skid_turn.png`
3. **ตรวจ isolated build และเส้นทาง Scotland (`verify_source_layout.py`, ไม่เปิด `--with-hiscore` ตาม `AGENTS.md`)** — **ผ่าน** (exit `0`):
   - `layout/native-boundary.json`: `data_only_input_files: 1469`, `isolated_build_matches_install: true`
   - `layout/routes/report.json`: `pass: true`, `turns: {'1': 86, '-1': -68}`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`
4. **ตรวจเกมเพลย์จริง 5 สนามบน X11 + ALSA (`scripts/verify_native_gameplay.py`)** — **ผ่าน 5/5** (exit `0`):
   - `gameplay/report.json`: `pass: true` (`kyoto`, `new_york`, `himalayas`, `hawaii`, `scotland_bonus`), `underruns=0`, `dropped=0`, `avg_delay_ms=55.87..55.95`

คำสั่งทำซ้ำจากรากโปรเจกต์:
```sh
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
  scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip /tmp/wrf-prepared-skid
bash scripts/build_native_game.sh /tmp/wrf-prepared-skid build/native-game
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
  scripts/verify_source_layout.py /tmp/wrf-prepared-skid IMPLEMENTATION_LOG/evidence/2026-12-15-road-steering-rocket-start/layout
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
  scripts/verify_native_gameplay.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-road-steering-rocket-start/gameplay
```

---

## 4. ภาพจุดตรวจ 320×200

- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-steering-rocket-start/driver3_skid_turn.png` — Driver 3 ดริฟต์สุดล็อกบน Scotland (headless)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-steering-rocket-start/gameplay/kyoto_jump.png` — กระโดดบน X11 จริงใน Kyoto พร้อมเบรก (`native_effect=41`)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-steering-rocket-start/gameplay/scotland_bonus_pickup.png` — เก็บและใช้อาวุธบน X11 จริงใน Scotland

---

## 5. ขอบเขตถัดไป

- ปิดงาน Steering Drag & Rocket Start เสร็จสมบูรณ์ (ยังไม่คอมมิตหรือพุชจนกว่าผู้ใช้จะสั่ง)
