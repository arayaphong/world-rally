# วัตถุเคลื่อนที่ การแตกสลาย และการชน (Step 2B)

- วันที่: 2026-12-15
- ขอบเขต: งานข้อ (2B) — ระบบวัตถุเคลื่อนที่ (`kind 4/5`), เศษแตกกระเด็น (`type 2`), เกต `bump` / `low_launch` (`kind 2/9`), การกู้รถเมื่อติดสิ่งกีดขวาง `>= 16` ticks, และการชนระหว่างรถ AI พร้อมทดสอบ DOSBox headless, เกมเพลย์จริงบน X11 และเส้นทางถดถอย Scotland

## 1. แหล่งอ้างอิงจาก `ROAD.EXE` และโค้ด decomp

เทียบเคียงพฤติกรรมกับไฟล์ decomp และตารางใน `ROAD.EXE` (LE `0x56534`):
- `tools/decomp/src/dos/road_moving.c` (`type 0` วัตถุไถลพร้อมแรงต้าน `>> 5`, `type 1` แตกตัวด้วย 4 รูปแบบตาม `param` จาก `ROAD.EXE`, และ `type 2` เศษชิ้นส่วนที่เด้ง/กะพริบและหายหลังเด้งครบ 4 ครั้ง)
- `tools/decomp/src/dos/road_object_contact.c` (ช่วงสัมผัสแบบปิด inclusive bound ตามลำดับชิ้นส่วนในแถว สำหรับเคส `LEVEL00-012-F05356` แถว 12 `edge = 475`, เกต `edge_timer <= 0`, `kind 9` low-launch, การดีด/แตก `kind 4/5` ที่เกณฑ์ความเร็ว `0x18000`, และการกู้รถ `contact_ticks >= 16`)
- `tools/decomp/src/dos/road_car_contact.c` (การแยกรถและการถ่ายเทพลังงานความเร็วสำหรับคู่รถ AI ต่อ AI)

## 2. การเปลี่ยนแปลงที่ทำ

- `scripts/indexed_png.py`: ส่งออกความสูงสไปรต์ `H <id> <sprite_height>` และกล่องสัมผัสของทุก `kind` (`<id> <kind> <param> <depth> <left> <top> <right> <bottom>`) ใน `OBJS*_contacts.txt` ครบทั้ง 16 สนาม
- `src/scenes/road/road.h`: เพิ่ม `ObjectBox`, `ObjectDescriptor`, `MovingObject`, `Obstacle::kind`, `TrackData::{object_descriptors, initial_moving}`, `Car::{contact_ticks, pending_launch}`, `RaceEventKind::moving_contact`, และ `RaceSimulation::{moving_objects, init_moving_objects()}`
- `src/scenes/road/road_track.cpp`: พาร์สแถว `H`/กล่องสัมผัส, ย้าย `kind 4/5` จากฉากนิ่งไปเป็น `initial_moving` (จำกัด 256 ชิ้น), ยกระดับ `kind 9` (`+200` บน `object.y`), ข้ามกล่องแข็งสำหรับโบนัส `kind 8`, และคำนวณขอบเขต `depth/2` สำหรับ `kind 0, 1, 2, 9`
- `src/scenes/road/road_moving.h`, `src/scenes/road/road_moving.cpp`: ระบบจำลองวัตถุเคลื่อนที่ (`type 0/1/2`), การแตก 8 เศษชิ้นส่วน, และลบวัตถุที่หมดอายุออกจากพูล
- `src/scenes/road/road_sim_physics.h`, `src/scenes/road/road_sim_physics.cpp`: เพิ่ม `kFlagLowLaunch` (`1u << 15`), `kFlagLaunch` (`1u << 19`), และการประมวลผล `car.pending_launch`
- `src/scenes/road/road_collision.cpp`: เพิ่ม `scan_first_trigger` แบบ inclusive interval สำหรับ `bump` (`kind 2`) และ `low_launch` (`kind 9`) พร้อมตัวกรอง `edge_timer <= 0`, การชนวัตถุเคลื่อนที่ `resolve_moving_contacts` (`kind 4/5`), `contact_ticks >= 16` สำหรับ `kFlagRecover`, และการชนระหว่างรถ AI
- `src/scenes/road/road_sim.cpp`, `src/scenes/road/road_render.cpp`, `src/scenes/road/road.cpp`: เพิ่ม `init_moving_objects()`, เรียก `step_moving_objects(*this)` ใน `RaceSimulation::step()`, วาด `draw_moving_objects()` สำหรับวัตถุที่ยังมีชีวิตและอยู่ในระยะความสูง (`height < 0x3000`), และ log `road_moving_contact` เมื่อเปิด `WRF_TRACE=1`
- `scripts/verify_native_gameplay.py`: เพิ่ม `Game.wait_while_holding()` เพื่อป้องกัน `FocusOut` ปล่อยคันเร่งระหว่างค้างปุ่ม และเพิ่มเส้นทางที่ 4 (`hawaii` ชนวัตถุแตกสลาย)

## 3. การสร้างและผลทดสอบทั้งหมด

1. **เตรียมทรัพยากรและบิลด์ `build/native-game`** (exit `0`, compiler warnings `0`):
   ```bash
   python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip /tmp/wrf-step2b-res
   bash scripts/build_native_game.sh /tmp/wrf-step2b-res build/native-game
   ```
2. **ชุดทดสอบ headless เทียบเคส DOSBox (`verify_moving_collision_headless.cpp`)** — **ผ่าน 6/6** (exit `0`) และทดสอบถดถอย Step (2A) (`verify_terrain_2a`) ผ่าน 6/6 บนโค้ดชุดเดียวกัน:
   - Case 1: ขอบ `bump` แบบปิดใน `LEVEL00-012-F05356` แถว 12 (`474`/`475` ชน, `476` และความเร็ว `< 0x28000` ผ่านได้)
   - Case 2: ระงับ `bump` ขณะลอยตัวและช่วง `edge_timer > 0` (`EDGE-003`/`004`)
   - Case 3: `kind 9` low-launch (`LEVEL12` แถว 235) ดีดตัวที่ `base_launch >> 2` โดยไม่หารครึ่งความเร็ว
   - Case 4: วัตถุไถล `kind 4` (`LEVEL20` Utah 2) ชนและลอยตัวเฉพาะเมื่อความเร็ว `>= 0x18000` พร้อมแรงต้าน (`utah2_kind4_drift.png`)
   - Case 5: วัตถุแตกสลาย `kind 5` (`LEVEL32` New York 2 แถว 98) แตกเป็นเศษ `type 2` จำนวน 8 ชิ้นและหายครบหลังเด้ง 4 ครั้ง (`new_york2_kind5_shatter.png`)
   - Case 6: กู้รถเมื่อติดสิ่งกีดขวาง `>= 16` ticks และแยกตัวคู่รถ AI ชนกัน (`lateral >= 82` พร้อมลดความเร็ว)
3. **ทดสอบเกมเพลย์จริงผ่าน X11 + ALSA (`scripts/verify_native_gameplay.py`)**:
   ```bash
   /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
     scripts/verify_native_gameplay.py build/native-game \
     IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/live
   ```
   - ผลใน `IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/live/report.json`: **`"pass": true`**
   - `kyoto` (`course=10`): `max_speed_kmh=61`, `jumps_taken=1`, `jumps_landed=2`, `alsa_samples_accepted=312184` (0 underruns, 0 dropped)
   - `new_york` (`course=4`): `max_speed_kmh=60`, `jumps_taken=1`, `jumps_landed=2`, `alsa_samples_accepted=312527`
   - `himalayas` (`course=16`): `max_speed_kmh=68`, `jumps_taken=1`, `jumps_landed=1`, `alsa_samples_accepted=310092`
   - `hawaii` (`course=8`, Stage 2.4): บันทึก `road_moving_contact tick=1289 id=6 shatter=1 distance=4800.00 lateral=-85.00` (`moving_contacts=1`, `jumps_taken=1`, `max_speed_kmh=130`, `alsa_samples_accepted=659690`) และจับภาพเศษมะพร้าวแตกกระจายขณะดีดตัวได้สมบูรณ์
4. **ตรวจ boundary และเส้นทางถดถอย Scotland (`scripts/verify_source_layout.py` โดยไม่เปิด hiscore ตาม `AGENTS.md`)**:
   ```bash
   /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
     scripts/verify_source_layout.py /tmp/wrf-step2b-res \
     IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/layout
   ```
   - `layout/native-boundary.json`: `data_only_input_files: 1447`, `file_count: 1452`, `isolated_build_matches_install: true`
   - `layout/routes/report.json`: `pass: true`, `alsa_samples_accepted: 569332` (`alsa_underruns: 0`, `alsa_samples_dropped: 0`)

## 4. ภาพจุดตรวจ 320×200 ที่ตรวจแล้ว

- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/utah2_kind4_drift.png` — รถชนถัง `kind 4` ใน Utah 2 (headless render)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/new_york2_kind5_shatter.png` — แผงกั้น `kind 5` แตกเป็นเศษกระเด็นใน New York 2 (headless render)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/live/hawaii_cup.png` — เมนูเลือกสนาม 2.4 Hawaii บน X11 จริง
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/live/hawaii_prerace.png` — ฉาก Prerace 2.4 Hawaii บน X11 จริง
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-collision/live/hawaii_moving_contact.png` — จังหวะชนวัตถุแตกสลาย (`id=6`, `shatter=1`) พร้อมเศษชิ้นส่วนกลางอากาศใน Hawaii บน X11 จริง

## 5. ขอบเขตถัดไป

- หยุดหลังจบข้อ (2B) ตามคำสั่ง (ยังไม่เริ่มข้อ 2C: กล่องโบนัส/อาวุธ `kind == 8` และยังไม่คอมมิต)
