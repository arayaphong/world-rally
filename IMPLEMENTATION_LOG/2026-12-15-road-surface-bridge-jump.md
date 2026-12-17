# กลไกพื้นผิว สะพาน สันเนิน การกระโดด และการกู้รถ (Step 2A)

- วันที่: 2026-12-15
- ขอบเขต: งานข้อ (2A) — กลไกกลางชุดแรกด้านพื้นผิว, พื้นสะพาน `kind == 3`, สันเนิน, การกระโดด, และการตกเหว/กู้รถคืนสู่ทาง พร้อมเทียบเคส DOSBox แบบ headless

## 1. แหล่งอ้างอิงจาก `ROAD.EXE` และโค้ด decomp

เทียบเคียงสัญญาการทำงานแบบ 16.16 fixed-point กับไฟล์ C ที่ยืนยันใน DOSBox แล้ว:
- `tools/decomp/src/dos/road_ground.c` (`sample_ground`: `ground_height`, `ground_slope`)
- `tools/decomp/src/dos/road_surface.c` (การเลือกผิวจากไหล่ทาง `[-400, 400]`, ตัวคูณ `speed_factor`, `edge_timer`, `vertical_effect` ที่ `type == 2`, และ descriptor ลอยตัวที่ `+0x4D276`)
- `tools/decomp/src/dos/road_object_contact.c:279-330` (`sample_object_surface` สำหรับวัตถุรองรับพื้น `kind == 3` ใน `LEVEL21` / `LEVEL31` สไปรต์ 7 และ 8)
- `tools/decomp/src/dos/road_height.c` (`past_crest` เกณฑ์ความเร็ว `0x70000`, `update_height_contact`, `update_ramp` สำหรับทางลาดน้ำ `water_depth = 14`, พาราโบลาการกระโดด/เด้งจาก `base_launch`, และการกู้รถกลับสู่ `recovery_lateral`)

ค่าคงที่เพิ่มจาก `ROAD.EXE`:
- **Surface descriptors ครบทุกฟิลด์** (`speed_factor`, `spray`, `water_depth`, `id`, `type`, `edge_timer`, `anim_next`) จาก LE `0x5b87f + 0xd400` และรหัส `24`/`25` (`slot == 12`) เป็น `void_surface()` (`type = 2`, `vertical_effect = -220 << 16`)
- **`base_launch` ต่อรุ่นรถ 8 คัน** จาก LE `0x4ec38 + 0x84`: `{0x100000, 0xeb000, 0x100000, 0xf8000, 0xeb000, 0xea800, 0xf8000, 0xea800}`

## 2. การเปลี่ยนแปลงที่ทำ

- `scripts/indexed_png.py`: ปรับ `maw_object_contacts_text` ให้ส่งออกกล่องสัมผัสชนิด `kind == 3` (`kind_code = 2`) สำหรับพื้นสะพาน Kyoto (`OBJS21` / `OBJS31`)
- `src/scenes/road/road.h`: ขยาย `Surface`, `Segment` (`recovery_lateral`), `TrackData` (`decks`, `surface_by_code`, `void_surface`, `airborne_surface`), `Car` (สถานะความสูง พื้นสะพาน พาราโบลาการกระโดด และการกู้รถ), `RaceEventKind` (`jump_takeoff`, `jump_land`, `recovery_start`), และ `RaceSimulation::init_car_heights()`
- `src/scenes/road/road_course_config.cpp`: อัปเดตตาราง `surfaces_00..33` ครบ 7 ฟิลด์สำหรับทั้ง 16 สนาม
- `src/scenes/road/road_track.cpp`: โหลดจุด `DeckPoint` ของ `kind_code == 2` ลง `decks`, อ่าน `recovery_lateral` จาก `MAP` offset `+12`, และรองรับรหัส `24`/`25` (`void_surface`)
- `src/scenes/road/road_sim_physics.h`, `src/scenes/road/road_sim_physics.cpp`: เพิ่ม `kJump`/`kFire`, `sample_ground`, `sample_object_surface`, `past_crest`, `update_height_contact`, `update_edge_rumble`, `update_ramp_and_recovery`, และ `update_air_and_jump` เข้าใน `step_vehicles`, และจำกัดสเปรย์ล้อเฉพาะตอนอยู่บนพื้นและไม่ได้กู้รถ
- `src/scenes/road/road_sim.cpp`, `src/scenes/road/road.cpp`: เพิ่ม `init_car_heights()`, ปรับ `Camera::advance` ให้ติดตาม `car.height` บนสะพาน/ทางลาด, และ log event ใหม่เมื่อเปิด `WRF_TRACE`
- `src/scenes/road/road_collision.cpp`: ใช้ `car.effective_height()` เทียบความสูงเมื่อชนวัตถุ/รถ (กระโดดข้ามสิ่งกีดขวางเตี้ยได้) และข้ามการชนระหว่างกู้รถ
- `src/scenes/road/road_render.h`, `src/scenes/road/road_render.cpp`: วาดระดับความสูงรถจาก `effective_height()`, ปิด `sink`/สเปรย์ขณะลอยตัว, รองรับ `recovery_blink`, และขยาย `drawn_state` เป็น 15 ค่า

## 3. ผลทดสอบเทียบเคส DOSBox แบบ Headless และเส้นทาง Scotland

1. **เตรียมทรัพยากรและบิลด์ `build/native-game`** (0 warnings ภายใต้ `-Wall -Wextra -Wpedantic`):
   ```bash
   python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip /tmp/wrf-step2a-res
   bash scripts/build_native_game.sh /tmp/wrf-step2a-res build/native-game
   ```
2. **ชุดทดสอบ headless เทียบเคส DOSBox ทั้ง 6 หมวด** (`IMPLEMENTATION_LOG/evidence/2026-12-15-road-surface-bridge-jump/verify_terrain_headless.cpp`) **ผ่านครบ 6/6**:
   - **ไหล่ทาง (`LEVEL00` `edge-left`/`edge-right`)**: ความเร็วเกินเพดานลดด้วยอัตรา 960/tick (`0.625 * 1536`), เพดานจำกัดที่ `286720`, กลับเข้าเลน `[-400, 400]` คืนอัตราเร่ง `1536`
   - **กระโดดบนทางราบเทียบตัวควบคุม (`LEVEL00` `flat-00-jump`)**: กด `kJump` ที่ความเร็ว `294912` → `apex_step = 34` (33 ticks หลังดีดตัว ตรงกับ DOSBox `227 - 194 = 33`), `max_lift = 64 px`, แตะพื้นและเด้งครบ 3 ครั้งที่ step 68, ตัวควบคุมไม่ลอย
   - **เกตกระโดดบนทางลาดน้ำ (`LEVEL12` แถว 172)**: กดก่อน `water_depth` ถึง `14 << 16` ถูกล้างไม่กระโดด, กดหลังถึง `14 << 16` ดีดตัว (`apex_step = 34`) และเมื่อลงน้ำจำนวนเด้งถูกจำกัดเหลือ `bounces = 1`
   - **พื้นสะพาน (`LEVEL21` แถว 204–217 `bridge-21-deck` vs `bypass`)**: เลนกลาง `lateral = 0` รองรับต่อเนี่อง 138 เฟรม ไต่ถึง `max_height = 158` โดยไม่เข้าสถานะตก; เลนหลบ `lateral = 240` มี `deck_frames = 0`
   - **เกณฑ์ความเร็วสันเนิน (`LEVEL23` แถว 69)**: `458752 (0x70000)` ตกด้วย `bounces = 2` แล้วเด้งกลับสู่พื้น; `< 458752` คงอยู่บนพื้น
   - **ตกเหวและกู้รถคืนสู่ทาง (`LEVEL03` New York & `LEVEL33` Himalayas `code 24/25`)**: เข้าสู่ `DESCENDING (bounces = 4)` → `RECOVER | RETURN_OFFSET` → ยกกลับระดับผิว → เคลื่อนสู่ `recovery_lateral` บนแถวที่ปลอดภัยแล้วกลับมาขับต่อได้
3. **ตรวจ boundary และเส้นทาง Scotland (`verify_source_layout.py` ค่าเริ่มต้นตาม `AGENTS.md`)**:
   - `native-boundary.json`: `file_count: 1452`, `isolated_build_matches_install: true`
   - `routes/report.json`: `pass: true`, `handoffs: 15`, `exit: 0`, `prerace.changed_vga6_pixels: 0`, `alsa_samples_accepted: 567718`, `alsa_underruns: 0`
4. **ภาพจุดตรวจ 320×200 ที่บันทึกและตรวจสายตาแล้ว**:
   - `IMPLEMENTATION_LOG/evidence/2026-12-15-road-surface-bridge-jump/scotland_jump_apex.png`
   - `IMPLEMENTATION_LOG/evidence/2026-12-15-road-surface-bridge-jump/kyoto_bridge_deck.png`
   - `IMPLEMENTATION_LOG/evidence/2026-12-15-road-surface-bridge-jump/new_york_void_fall.png`
   - `IMPLEMENTATION_LOG/evidence/2026-12-15-road-surface-bridge-jump/himalayas_void_recovery.png`

## 4. ผลทดสอบ X11 จริงข้ามหลายสนามใหม่และการกระโดดจริง (`scripts/verify_native_gameplay.py`)

สร้างและรัน `scripts/verify_native_gameplay.py` บนหน้าต่าง X11 + ALSA ของ `build/native-game/rally` โดยกดเข้าเลือก Cup/Stage, ผ่านฉาก Prerace/เสียงดนตรีประจำสนาม, เร่งความเร็ว และกดปุ่มกระโดด (`Return`) กลางฉากจริงครบ 3 สนามใหม่:

- **ทำซ้ำ**:
  ```bash
  python3 -B scripts/verify_native_gameplay.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification
  ```
- **ผลตรวจใน `IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification/report.json`** (`pass: true`):
  - **Kyoto (`course=10`, Cup 3 Stage 2 `Right×2, Down`)**: `lap_limit=5`, `music_track=8` (`TRACK08.ogg`), `max_speed_kmh=61`, `jumps_taken=1`, `jumps_landed=2`, `alsa_samples_accepted=311564` (underruns=0, dropped=0)
  - **New York (`course=4`, Cup 1 Stage 4 `Down×3`)**: `lap_limit=5`, `music_track=4` (`TRACK04.ogg`), `max_speed_kmh=61`, `jumps_taken=1`, `jumps_landed=1`, `alsa_samples_accepted=313772` (underruns=0, dropped=0)
  - **Himalayas (`course=16`, Cup 4 Stage 4 `Left, Up`)**: `lap_limit=5`, `music_track=10` (`TRACK10.ogg`), `max_speed_kmh=68`, `jumps_taken=1`, `jumps_landed=1`, `alsa_samples_accepted=310198` (underruns=0, dropped=0)
- **ภาพจับจากหน้าต่าง X11 จริง (320×200)**:
  - `IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification/kyoto_cup.png`
  - `IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification/kyoto_prerace.png`
  - `IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification/kyoto_jump.png`
  - `IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification/new_york_jump.png`
  - `IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification/himalayas_prerace.png`
  - `IMPLEMENTATION_LOG/evidence/2026-12-15-live-gameplay-verification/himalayas_jump.png`
