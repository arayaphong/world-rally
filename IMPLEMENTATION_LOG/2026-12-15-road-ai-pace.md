# พอร์ตจังหวะความเร็ว AI (Pace / Rubber-banding) และกลยุทธ์ขับขี่ของคู่แข่ง

- วันที่: 2026-12-15
- สาขา: `gameplay` (ต่อจากงาน Road SFX & ALSA latency)
- ขอบเขต: พอร์ตระบบกำหนดเพดานความเร็วคู่แข่งตามสนาม (`road_opponent_init.c`), สูตรปรับความเร็วแบบ rubber-banding ระหว่างแข่ง (`road_opponent_update.c`, `road_surface.c`), และการควบคุมเลนแข่ง การแซง การส่ายบังหลัง และจังหวะกระโดดของ AI จาก `ROAD.EXE` (`0x5bf1f..0x5c284`)

---

## 1. แหล่งอ้างอิงจาก `ROAD.EXE` และโค้ด decomp

อ้างอิงจากโค้ด decomp ใน [road_opponent_state.h](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_opponent_state.h), [road_opponent_init.c](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_opponent_init.c), [road_opponent_update.c](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_opponent_update.c), [road_surface.c](file:///home/arme/Projects/world-rally/tools/decomp/src/dos/road_surface.c) และตาราง/โค้ดใน `WorldRal/ROAD.EXE` (LE Object 1):
- **ตารางประจำสนาม (`20` ช่อง = `4 cups × 5`, จัดดัชนีด้วย `(z / 4) * 5 + (z % 4)` โดย `z = course_id - 1`)**:
  - `COURSE_TACTICS` (`0x5c9e8`): Cup 1 = `0`, Cup 2–4 = `1`
  - `COURSE_PACE` (`0x5ca00`): `[0x57000, 0x66000, 0x5c000, 0x58000, 0, 0x5e000, 0x5d000, 0x5c000, 0x5d000, 0, 0x5f000, 0x5f000, 0x5e000, 0x5e000, 0, 0x60000, 0x5e000, 0x60000, 0x60000, 0]` (หาก `sim.limit < normal_laps` คือ `OPTIONS == 0` โหมดสั้น/ง่าย จะลบ `0x8000`)
  - `COURSE_PACE_FACTOR` (`0x5cac5`): `[0x1ea, 0x15e, 0x15e, 0x15e, 0, 0xd2, 0x15e, 0x348, 0xd2, 0, 0x8c, 0x8c, 0x8c, 0x46, 0, 0, 0, 0x8c, 0x8c, 0]`
  - `PACE_DROPS` (`0x5ca50`): `[0x2d00, 0x2400, 0x1f00, 0x3000, 0x2600, 0x3100, 0x2100]` (ข้ามรถผู้เล่นโดยไม่หักสล็อต)
  - ค่าคงที่รถ AI จาก `road_opponent_prepare`: `rate = 0xa00` (`+0x38`), `base_launch = 0x100000` (`+0x84`)
- **Rubber-banding (`road_opponent_update.c:72-100`)**:
  - คำนวณตำแหน่งคาดการณ์ `predicted = origin + grid_distance + ((int32_t(ai_base_pace) * elapsed) >> 16) + ((factor * ai_base_pace) >> 16)` โดย `origin = track.length() - 1000` และ `grid_distance = (7 - i) * 64`
  - `correction = clamp((predicted - actual) * 1024, -0x20000, +0x20000)`
  - `pace = max(0x30000, ai_base_pace + correction) + (sim.finished ? 0x50000 : 0)`
- **รูทีนขับขี่ AI (`0x5bf1f..0x5c284` ใน `ROAD.EXE`)**:
  - `0x5c0e2`: หา target lateral ด้วย linear interpolation จากฟิลด์ `recovery_lateral` (บิต `0..11` แบบ signed ของ `MAP+0x0c`) ระหว่างแถว `row` กับ `row + 1`
  - `0x5bfd0`: เมื่อ `target == 0` ตรวจรถหน้าในระยะ `<= 150` หรือรถหลังในระยะ `<= 40` ที่ `ai_base_pace >= other.ai_base_pace` (และ `ai_tactics != 0` หรือไม่ใช่ผู้เล่น) เพื่อเบี่ยงเลน `+-250` ตาม `((car.id ^ course_parity) & 1)`
  - `0x5c132`: เมื่อ `ai_tactics != 0` (`Cup 2–4`) และผู้เล่นตามหลังโดยตรงในระยะ `< 200` ให้ส่าย `ai_weave` ทีละ `2` ในช่วง `[-250, +250]` (และค่อย ๆ คลายกลับ `0` ทีละ `2` เมื่อไม่อยู่ในเงื่อนไข)
  - `0x5c20b`: จำกัดความเร็วเปลี่ยนเลนต่อ tick ที่ `8.0 * (car.speed / speed_limit)`
  - `0x5c247` + `0x5bf53`: กระโดด (`kJump`) ตามบิต 15 (`0x8000`) ของ `MAP+0x0c` (มองล่วงหน้า `64` หน่วยเมื่อ `speed >= 0x78000`) และเมื่อมีวัตถุเคลื่อนที่ `kind == 4` ขวางหน้าในช่วงระยะ `8..200` และห่างด้านข้าง `<= 57`

---

## 2. การเปลี่ยนแปลงที่ทำ

- [road.h](file:///home/arme/Projects/world-rally/src/scenes/road/road.h), [road_track.cpp](file:///home/arme/Projects/world-rally/src/scenes/road/road_track.cpp):
  - เพิ่ม `Segment::ai_jump` อ่านจากบิต `0x8000` ของ `MAP+0x0c`
  - เพิ่ม `Car::ai_base_pace`, `ai_live_pace`, `ai_weave`, `ai_weave_dir` และ `RaceSimulation::ai_pace_factor`, `ai_tactics`, `init_opponents()`
- [road_ai.h](file:///home/arme/Projects/world-rally/src/scenes/road/road_ai.h), [road_ai.cpp](file:///home/arme/Projects/world-rally/src/scenes/road/road_ai.cpp):
  - พอร์ต `init_opponents()`, `update_opponents_pace()`, `ai_input()`, และ `ai_lateral_step()` พร้อมตารางจาก `ROAD.EXE` ครบทุกสนาม
- [road_sim_physics.cpp](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim_physics.cpp):
  - ใช้ `car.ai_live_pace` และ `kAiBaseRate = 0xa00` สำหรับคู่แข่ง, ลด `kAccelerate` เมื่อ `car.speed > limit_speed` เพื่อให้ความเร็วลดลงตาม `rate` อย่างนุ่มนวลตรงกับ `road_surface.c:131-134`, ใช้ `kAiBaseLaunch = 0x100000` และ `ai_live_pace` ใน `update_air_and_jump()`, และอัปเดต `car.lateral` + `car.steer` ด้วย `ai_lateral_step()`
- [road_sim.cpp](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim.cpp), [road.cpp](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp):
  - เรียก `session->sim.init_opponents()` ใน `road::enter()` และเรียก `update_opponents_pace(*this)` ทุก tick ของ `RaceSimulation::step()`

---

## 3. การสร้างและผลทดสอบทั้งหมด

1. **คอมไพล์ `build/native-game`** (exit `0`, compiler warnings `0`)
2. **ชุดทดสอบสัญญา headless (`verify_ai_pace_headless.cpp`)** — **ผ่าน 4/4** (exit `0`):
   - Case 1: `init_opponents` ตรวจ Scotland (`1`), Rio (`2`), Tokyo (`5`), Himalayas (`16`), โหมดสั้น (`-0x8000`), และการข้ามสล็อตผู้เล่นตรงกลางโดยไม่กิน `kPaceDrops`
   - Case 2: `update_opponents_pace` ตรวจกรอบ clamp `+-0x20000`, เพดานต่ำสุด `0x30000`, และการเพิ่ม `+0x50000` หลัง `sim.finished`
   - Case 3: การเร่ง (`0xa00`/tick) และชะลอความเร็วลงนุ่มนวลใน `step_vehicles` เมื่อ `ai_live_pace` ลดต่ำกว่าความเร็วปัจจุบัน
   - Case 4: การ interpolate เส้นแข่งจาก `recovery_lateral`, ส่ายบังหลังเฉพาะ `tactics == 1`, การหลบ/แซง, `kJump` จาก `MAP ai_jump` และวัตถุ `kind == 4`, พร้อมเรนเดอร์เฟรม `tokyo_ai_pack.png`
3. **ตรวจ boundary และเส้นทางถดอย Scotland (`verify_source_layout.py` โดยไม่เปิด hiscore ตาม `AGENTS.md`)** — **ผ่าน** (exit `0`):
   - `layout/native-boundary.json`: `data_only_input_files: 1469`, `isolated_build_matches_install: true`
   - `layout/routes/report.json`: `pass: true`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`, `mixed_engine_ncc: 0.9839`
4. **ตรวจเกมเพลย์จริง 5 สนามบน X11 + ALSA (`scripts/verify_native_gameplay.py`)** — **ผ่าน 5/5** (exit `0`):
   - `gameplay/report.json`: `pass: true` ครบ `kyoto`, `new_york`, `himalayas`, `hawaii`, `scotland_bonus` (`buffer_frames=889`, `period_frames=222`, `start_threshold=444`, `avg_delay_ms=55.86..55.97`, `underruns=0`, `dropped=0`)

คำสั่งทำซ้ำจากรากโปรเจกต์:
```sh
bash scripts/build_native_game.sh build/native-game build/native-game-ai-stage && rm -rf build/native-game && mv build/native-game-ai-stage build/native-game
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
  scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-road-ai-pace/layout
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
  scripts/verify_native_gameplay.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-road-ai-pace/gameplay
```

---

## 4. ภาพจุดตรวจ 320×200

- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-ai-pace/tokyo_ai_pack.png` — ขบวนรถ AI วิ่งเข้าโค้งตามเส้นแข่งใน Tokyo (headless 180 tick)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-ai-pace/gameplay/hawaii_moving_contact.png` — คู่แข่งเข้าโค้งและชนวัตถุเคลื่อนที่บน X11 จริงใน Hawaii
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-ai-pace/gameplay/scotland_bonus_pickup.png` — คู่แข่งออกตัวนำด้วยเพดานความเร็วตามสนามบน X11 จริงใน Scotland

---

## 5. ขอบเขตถัดไป

- งานพอร์ต AI Pace / Rubber-banding เสร็จเรียบร้อย (ยังไม่คอมมิตหรือพุชจนกว่าผู้ใช้จะสั่ง)
