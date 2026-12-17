# ข้อ 2.2: กฎโลกสมมาตรและ Controller Pattern (`ControllerKind` / `DriverCommand`) สำหรับรถทุกคันในสนาม

- **วันที่**: 2026-12-17
- **เป้าหมาย**: แก้ความไม่สมมาตรระหว่างผู้เล่น (`sim.player`) กับรถ AI คู่แข่งในโมดูล `road` โดยแยกตัวสร้างคำสั่งขับขี่ (`ControllerKind::human` vs `ControllerKind::ai`) ออกจากระบบฟิสิกส์/การชน/อาวุธ ให้รถทุกคันในสนามใช้กฎชุดเดียวกัน: เก็บกล่องอาวุธจริง, ชนกำแพง/สิ่งกีดขวางและกระโดดเนินได้, ติดดีบัฟบังคับเลี้ยวสลับด้าน (`reverse_ticks`) และตัดสินใจยิงอาวุธสู้กันเองได้ (ทั้ง AI ยิง AI และรองรับผู้เล่นมนุษย์มากกว่า 1 คันในโครงสร้างจำลอง)

## ปัญหาที่พบก่อนแก้ไข

1. **ตัวจำลองผูกผู้เล่นไว้กับดัชนีเดี่ยว `sim.player` และ `sim.input`**: ฟิสิกส์การขับและการยิงอาวุธตรวจเงื่อนไข `i == sim.player` โดยตรง ทำให้มีผู้เล่นมนุษย์ได้เพียง 1 คันตายตัว
2. **การเก็บกล่องและการใช้อาวุธไม่สมมาตร**:
   - `try_pickup_bonus()` บล็อก `car_index != sim.player` ทำให้ AI เก็บกล่องอาวุธบนถนนไม่ได้
   - AI ไม่มีการกดยิงจากคลัง `Car::item_selector` ของตนเอง อาศัยเฉพาะคิวสคริปต์ `WeaponState` ที่สุ่มเสกของให้รถนำหน้าผู้เล่นเพียงคันเดียวเพื่อสกัดผู้เล่น ไม่มีการโจมตีระหว่าง AI ด้วยกัน
3. **การชนฉากและเนินกระโดดไม่สมมาตร**: `resolve_collisions()` เรียก `resolve_bonus_pickup()`, `scan_first_trigger()` (เนิน `bump` และ `low_launch`) และ `resolve_track()` (วัตถุทึบและกำแพง) เฉพาะกับรถผู้เล่น ทำให้รถ AI วิ่งทะลุกำแพงและสิ่งกีดขวางข้างทางทั้งหมด
4. **ดีบัฟเลี้ยวสลับด้าน (`reverse_ticks`) ไม่มีผลกับ AI**: เมื่อ AI เหยียบทุ่น `WaveMine` ตัวนับ `reverse_ticks` ถูกตั้งค่าแต่ `step_vehicles()` สลับปุ่มเลี้ยวเฉพาะเมื่อ `human == true`

## สิ่งที่แก้ไขและเหตุผลเชิงออกแบบ

### 1. Controller Pattern แยกผู้สร้างคำสั่งขับขี่ออกจากตัวรถ

ใน [road.h](../src/scenes/road/road.h), [road_ai.h](../src/scenes/road/road_ai.h), [road_ai.cpp](../src/scenes/road/road_ai.cpp) และ [road.cpp](../src/scenes/road/road.cpp):

- เพิ่ม `ControllerKind` (`ai`, `human`) และ `DriverCommand` (`buttons`, `lateral_step`, `button_steering`)
- เพิ่มสถานะต่อรถบน `Car`: `controller`, `controller_input`, `blocked_ahead`, `on_bump`, และ `last_contact` (แทนการเก็บสถานะชนฉากไว้แค่จุดเดียวใน `sim.collision` ของผู้เล่นคนเดียว โดยยังคงซิงก์ `sim.collision` กับ `sim.field[sim.player]` เพื่อความเข้ากันได้)
- เพิ่ม `RaceSimulation::is_human_car(index)`, `human_buttons(index)` และ `set_human_input(index, buttons)` รองรับการกำหนด `ControllerKind::human` ให้รถหลายคันพร้อมกัน (0..8 คัน) โดยถ้าผู้เรียกเก่าไม่ได้ตั้ง `controllers_configured` จะ fallback ไปใช้ `index == player` และ `sim.input` ตามเดิม
- เพิ่ม `update_controllers(sim)` เรียกใน [road_sim.cpp](../src/scenes/road/road_sim.cpp) ก่อน `step_weapons_before_move()` เพื่อรวมอินพุตปุ่มของรถทุกคัน (รวมปุ่ม `kFire` จากทั้งมนุษย์และ AI) เข้าสู่ไปป์ไลน์เดียวกัน

### 2. สมองกล AI สำหรับการต่อสู้ หลบสิ่งกีดขวาง และเก็บกล่องอาวุธ

ใน [road_ai.cpp](../src/scenes/road/road_ai.cpp):

- **`ai_wants_fire(sim, index)`**: อ่านตาราง `WeaponSpec` จากข้อ 2.1 เพื่อตัดสินใจกด `kFire` โจมตีรถคู่แข่งทุกคัน (`j != index` ไม่ว่าจะเป็น AI หรือผู้เล่น):
  - `front_homing`: ยิงเมื่อมีคู่แข่งคันใดก็ได้อยู่ข้างหน้าในระยะ `[min_lock_gap, max_lock_gap]` (`48..800`) และอยู่ในแนวเล็งด้านข้าง `<= 160`
  - `rear_sliding_mine` / `rear_wave_mine` / `rear_sliding_burst`: ปล่อยกับดักเมื่อมีคู่แข่งตามหลังในระยะ `[36, 480]`
  - `self_boost`: กดใช้เมื่อรถติดพื้นบนทางวิ่งปกติ (`speed_factor >= 0.95`) และยังไม่มีบูสต์ค้าง
  - `self_shield`: กดใช้เมื่อมีจรวดล็อกเป้าตัวเอง มีกับดักข้างหน้าในระยะ `180` หรือมีคู่แข่งประชิดในระยะ `220`
  - `global_quake`: กดใช้เมื่อติดพื้น ไม่มี Quake อื่นทำงานอยู่ และมีคู่แข่งติดพื้นให้โจมตี
- **`ai_input(sim, index)`**: นอกจากกระโดดข้าม `drifting_prop` แล้ว ยังสั่ง `kJump` เพื่อกระโดดข้ามกับดักอาวุธบนพื้น (`sliding_hazard` / `wave_mine` ในระยะ `[8, 140]` ข้างหน้า) ที่ไม่ใช่กับดักที่ตัวเองเพิ่งปล่อยในช่วง grace
- **`sample_driver_command(sim, index, speed_limit)`**:
  - ตรวจสิ่งกีดขวางทึบและกำแพง (`ObjectKind::solid` / `ObjectKind::wall`) ล่วงหน้า 3 แถว (`192` หน่วย) เพื่อหักหลบไปยังช่องว่างซ้าย/ขวาที่ปลอดภัยก่อนชน
  - หากทางโล่งและมือว่าง (`item_selector == WeaponSelector::none`) จะเบนเข้าหากล่อง `ObjectKind::bonus_box` ที่อยู่ข้างหน้าในระยะเอื้อม (`<= 140` หน่วยด้านข้าง)

### 3. กฎฟิสิกส์ อาวุธ และการชนแบบสมมาตรครบ 8 คัน

- **การเก็บกล่องและยิงอาวุธ** ([road_weapons.cpp](../src/scenes/road/road_weapons.cpp)):
  - เปิด `try_pickup_bonus(sim, car_index, box_uid)` ให้รถทุกคัน `0..7` เก็บอาวุธจาก `kBonusTable` ได้ พร้อมคำนวณอันดับรายคัน `car_rank(sim, car_index)` สำหรับกฎข้ามบูสต์เมื่ออยู่อันดับ 2 และตั้ง reaction cooldown `24` ticks ให้ AI หลังเก็บกล่อง
  - `step_weapons_before_move()` วนตรวจปุ่ม `kFire` ของรถครบทั้ง 8 คัน
- **การชนฉาก เนินกระโดด และการกู้รถติดกำแพง** ([road_collision.cpp](../src/scenes/road/road_collision.cpp)):
  - วนลูปครบทั้ง 8 คันใน `resolve_collisions()` เพื่อตรวจ `resolve_bonus_pickup()`, เนิน `bump` / `low_launch` (`scan_first_trigger()`), และการชนกำแพง/สิ่งกีดขวาง (`resolve_track()`) พร้อมกู้รถอัตโนมัติ (`HeightFlag::recover`) เมื่อติดสิ่งกีดขวางครบ 16 ticks ติดต่อกันไม่ว่ารถคันนั้นจะเป็นผู้เล่นหรือ AI
- **ดีบัฟบังคับเลี้ยวสลับด้าน (`reverse_ticks`)** ([road_sim_physics.cpp](../src/scenes/road/road_sim_physics.cpp)):
  - รถที่ควบคุมด้วยปุ่ม (`cmd.button_steering == true`) สลับปุ่ม `kLeft <-> kRight`
  - รถที่ควบคุมด้วย AI (`cmd.button_steering == false`) กลับเครื่องหมาย `lat_step = -lat_step` ทำให้ AI ที่เหยียบทุ่นสลับเลี้ยวเบนออกนอกไลน์จริง

## ชุดทดสอบและวิธีทำซ้ำ

เพิ่มชุดทดสอบอัตโนมัติ [verify_symmetric_controller.cpp](evidence/2026-12-17-combat-symmetric-controller/verify_symmetric_controller.cpp) และผูกเข้า [run_native_tests.py](../scripts/run_native_tests.py) ในชื่อ `road_symmetric_controller_headless`:

1. **Case 1**: ทดสอบผู้เล่นมนุษย์ 2 คันพร้อมกัน (`ControllerKind::human` บนรถ 0 และรถ 1 + AI 6 คัน) เลี้ยวคนละทางและกดยิงอาวุธแยกกันอย่างอิสระ
2. **Case 2**: ทดสอบ AI เบนเก็บกล่องอาวุธแถว 10 บน Scotland, AI คันหลังตัดสินใจยิง `HomingProjectile` ใส่ AI คันหน้าและได้แต้ม `weapon_hits_dealt` (AI-vs-AI combat), AI คันหน้าวาง `rear_mine` สกัด AI คันหลัง และ AI คันหลังกด `kJump` กระโดดข้ามทุ่นระเบิด
3. **Case 3**: ทดสอบ AI เหยียบเนิน `bump` แถว 12 บน Scotland แล้วลอยขึ้นฟ้า, ทดสอบ AI หักหลบสิ่งกีดขวางกลางถนน และทดสอบ AI ชนกำแพงกว้างโดยไม่ทะลุพร้อมเข้าสู่ `HeightFlag::recover` หลังติดครบ 16 ticks
4. **Case 4**: ทดสอบ `reverse_ticks > 0` กลับทิศการเลี้ยวของ AI ออกจากไลน์วิ่งเป้าหมาย

คำสั่งรันซ้ำจากรากโปรเจกต์:

```sh
python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/tmp-22-assets
bash scripts/build_native_game.sh build/tmp-22-assets build/native-game
python3 -B scripts/run_native_tests.py --fast
WRF_HEADLESS=1 WRF_AUDIO_DEVICE=null python3 -B scripts/verify_native_routes.py build/native-game build/tmp-22-routes
```

## ผลทดสอบ

- `build/native-game/modules/road.so` SHA-256: `0c86d583ca743a5bbe1d8da4e245fe8f3f2e25fc4d78f9aa260bd324c77a93c4`
- `python3 -B scripts/run_native_tests.py --fast`: **ผ่านครบ 15/15 ชุดทดสอบ** (รวม `road_symmetric_controller_headless` และ `road_weapon_table_owner_headless`)
- `verify_native_routes.py` (เส้นทางหลัก `scotland`): **PASS**

## ภาพจุดตรวจ 320×200 (Scotland)

| AI ยิง `HomingProjectile` โจมตีใส่ AI คันหน้าต่อหน้ากล้องผู้เล่น | AI เหยียบเนินกระโดดข้างทาง (`HeightFlag::launch`) ลอยขึ้นกลางอากาศ |
| --- | --- |
| ![Scotland AI vs AI Homing](evidence/2026-12-17-combat-symmetric-controller/scotland_ai_vs_ai_homing.png) | ![Scotland AI Bump Launch](evidence/2026-12-17-combat-symmetric-controller/scotland_ai_bump_launch.png) |
