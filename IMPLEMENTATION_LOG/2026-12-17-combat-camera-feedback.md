# ข้อ 2.3: Camera-Aware Combat Feedback (ประกายไฟชนแบบ 3D หลายคู่พร้อมกัน และระบบเสียง/อีเวนต์ต่อสู้ตามระยะกล้อง)

- **วันที่**: 2026-12-17
- **เป้าหมาย**: ยกระดับระบบแสดงผลและเสียงของการปะทะในโมดูล `road` จากเดิมที่จำกัดเฉพาะเหตุการณ์ที่เกิดกับรถผู้เล่น (`sim.player`) เพียงคันเดียว ให้กลายเป็นระบบ **Camera-Aware Combat Feedback** ที่จำลองและส่งสัญญาณการปะทะของรถทุกคู่ในโลกด้วยพิกัด 3 มิติ วาดประกายไฟการชนระหว่างรถ AI หลายคู่พร้อมกันตามมุมมองเพอร์สเปกทีฟของกล้อง และคัดกรองเสียงอาวุธ/การระเบิด/การชนของคู่แข่งให้ดังเฉพาะเมื่อเหตุการณ์เกิดขึ้นในระยะที่กล้องมองเห็นหรือได้ยินจริง

## ปัญหาที่พบก่อนแก้ไข

1. **ประกายไฟชนรถจำกัดแค่ผู้เล่นและมีสล็อตเดียว (`std::optional<CarImpact>`)**:
   - `RaceSimulation` เก็บ `std::optional<CarImpact> car_impact` เพียง 1 ช่อง และ `record_car_impact()` บันทึกเฉพาะเมื่อรถผู้เล่นชนกับรถคันอื่น (`colliding_cars` ของ `sim.player`)
   - `draw_car_impact()` วาดสไปรต์ `IMPACT1.png` ทับบนระนาบหน้าจอ 2 มิติใกล้ตัวรถผู้เล่นเท่านั้น เมื่อรถ AI ชนกันเองข้างหน้าผู้เล่นจะไม่มีประกายไฟใด ๆ ปรากฏเลย และหากมีการชนหลายคู่พร้อมกันก็ไม่สามารถแสดงพร้อมกันได้
2. **อีเวนต์และเสียงการต่อสู้ของคู่แข่งถูกตัดทิ้งตั้งแต่ชั้น Simulation**:
   - `resolve_moving_contacts()` สร้าง `RaceEventKind::moving_contact` เฉพาะเมื่อ `i == sim.player`
   - `dispatch_weapon()` สร้าง `RaceEventKind::weapon_use` เฉพาะเมื่อ `car_index == sim.player`
   - การชนกำแพง/สิ่งกีดขวาง/เนินของรถคู่แข่งไม่มีการส่งอีเวนต์เสียงชนเลย
3. **เสียงระเบิดจรวด `WRF_ROAD_BOMB_EXPLODE` (`0x35`, `bomb_explode.wav`) ไม่เคยถูกเรียกใช้งาน**:
   - ผลจากการตรวจสอบตาราง `assets/OBJS/OBJS*_contacts.txt` ครบทั้ง 16 สนาม พบว่าสไปรต์ตัวจรวด `effect_base() + 4` (`HomingProjectile`) มีค่า `sound = 0` ส่วนสไปรต์สะเก็ดระเบิด `effect_base() + 6` (`ExplosionFx` จำนวน 6 ชิ้นที่แตกออกใน `emit_effect()`) มีค่า `sound = 10` ซึ่งแมปเป็น `0x2b + 10 = 0x35 = WRF_ROAD_BOMB_EXPLODE` ตรงกันทุกสนาม (`mine0` = `9` → `0x34`, `rev9` = `11` → `0x36`)
   - เดิม `emit_effect()` แตกสไปรต์ระเบิด 6 ชิ้นโดยไม่เคยส่ง `RaceEvent` ออกมาเลย ทำให้เสียง `bomb_explode.wav` ตายสนิทไม่เคยเล่นในเกม

## สิ่งที่แก้ไขและเหตุผลเชิงออกแบบ

### 1. Fixed-Size Multi-Slot `CarImpact` Pool และการวาดประกายไฟ 3 มิติพร้อมกันหลายคู่

- **โครงสร้างข้อมูล (`CarImpact` 8 สล็อต)** ใน [road.h](../src/scenes/road/road.h):
  - ขยาย `CarImpact` ให้เก็บคู่รถและพิกัดโลก 3 มิติ (`car_a`, `car_b`, `progress`, `lateral`, `height_fp`, `start_tick`, `side`, `visible`, `active`)
  - เปลี่ยนจาก `std::optional<CarImpact> car_impact` เป็น `std::array<CarImpact, kMaxCarImpacts> car_impacts` (`kMaxCarImpacts = 8`) ไม่มีการจองหน่วยความจำพลวัตระหว่างเฟรม และหมดอายุอัตโนมัติเมื่อครบ 16 ticks (4 เฟรม × 4 ticks) ใน [road_sim.cpp](../src/scenes/road/road_sim.cpp)
- **บันทึกการชนรถทุกคู่ (`CollidingPairList` & `record_car_impacts`)** ใน [road_collision.h](../src/scenes/road/road_collision.h) และ [road_collision.cpp](../src/scenes/road/road_collision.cpp):
  - `resolve_collisions()` คืนรายการคู่รถ `(car_a, car_b)` ที่ชนกันจริงใน tick นั้นผ่าน `CollidingPairList` บนสแต็ก
  - `record_car_impacts()` คำนวณจุดกึ่งกลางการปะทะในพิกัดโลก (รองรับรอยต่อรอบสนามด้วย `std::remainder`), ป้องกันการเปิดสล็อตซ้ำของรถคู่เดิมที่ยังแสดงผลค้างอยู่ (deduplicate ตามคู่ `car_a, car_b`), จัดสรรสล็อตว่างหรือรีไซเคิลสล็อตที่เก่าที่สุด และปล่อย `RaceEventKind::car_impact` พร้อมพิกัด `distance`, `lateral`, `attacker`, `victim`
- **การฉายภาพเพอร์สเปกทีฟ 3 มิติ (`draw_car_impacts`)** ใน [road_assets.cpp](../src/scenes/road/road_assets.cpp), [road_render.h](../src/scenes/road/road_render.h) และ [road_render.cpp](../src/scenes/road/road_render.cpp):
  - ตัดแบ่งแผ่นภาพ `IMPACT1.png` ล่วงหน้าเป็น `CourseAssets::impact_frames[4]` เพื่อใช้ซ้ำกับทั้งมุมมองใกล้และไกล
  - กรณีคู่ชนมีรถผู้เล่นร่วมอยู่ (`involves_player`): วาดประกายไฟในระนาบใกล้ด้านซ้าย/ขวา/หน้าของรถผู้เล่นตามพฤติกรรมกล้องไล่หลังเดิม
  - กรณีรถ AI ชนกันเอง (`!involves_player`): แปลงจุดปะทะ `(progress, lateral, elevation - height_fp/65536)` เข้าสู่พิกัดกล้อง 3 มิติ คำนวณขนาดสเกลเพอร์สเปกทีฟ `clamp(size * 96 / divisor, 8, size)` และส่งเข้า `Canvas::sprite()` ด้วยค่าความลึก `z_draw = max(1, min({z_mid, z_car_a, z_car_b}) - 2)`
  - **เหตุผลที่ใช้ `z_near - 2`**: หากใช้ความลึกจุดกึ่งกลาง `z_mid` สไปรต์รถคันหลังของคู่ที่ชนกัน (`z_car_a < z_mid`) จะบังประกายไฟใน Z-buffer (`1/z_mid < 1/z_car_a`) การยึดหน้าสไปรต์ของรถคันที่อยู่ใกล้กล้องที่สุดในคู่นั้นทำให้มองเห็นประกายไฟชัดเจนโดยยังคงถูกภูเขา กำแพง หรือรถคันอื่นที่อยู่ใกล้กล้องกว่าบังตามลำดับความลึกจริง

### 2. อีเวนต์การต่อสู้ของรถทุกคันและการปลุกเสียงระเบิดจรวด `bomb_explode`

- **`RaceEventKind::bomb_explode`** ([road.h](../src/scenes/road/road.h), [road_moving.cpp](../src/scenes/road/road_moving.cpp)):
  - เมื่อ `HomingProjectile` เดินทางถึงเป้า (`gap <= 0`) และเรียก `emit_effect()` เพื่อแตกเป็น `ExplosionFx` 6 ชิ้น จะปล่อย `RaceEventKind::bomb_explode` (`id = track.effect_base() + 6u`, `distance = src.distance`, `attacker = src.owner_car`) ทำให้ `object_sound_instrument(track, ev.id)` คืนค่า `0x35` (`WRF_ROAD_BOMB_EXPLODE`) เล่นเสียงระเบิดจรวดได้ครบทั้ง 16 สนาม
- **`moving_contact` และ `weapon_use` สำหรับรถทุกคัน** ([road_collision.cpp](../src/scenes/road/road_collision.cpp), [road_weapons.cpp](../src/scenes/road/road_weapons.cpp)):
  - ยกเลิกเงื่อนไข `if (i == sim.player)` ใน `resolve_moving_contacts()` และ `dispatch_weapon()` เพื่อให้การยิงอาวุธและการชนวัตถุเคลื่อนที่/กับดักของ AI ส่งพิกัดโลก (`ev.distance`, `ev.attacker`, `ev.victim`) ออกมาให้เลเยอร์เสียงคัดกรองตามตำแหน่งกล้อง
- **แยก `rival_track_contact` ออกจาก `track_contact`** ([road.h](../src/scenes/road/road.h), [road_collision.cpp](../src/scenes/road/road_collision.cpp)):
  - คง `RaceEventKind::track_contact` ไว้สำหรับ `sim.player` เหมือนเดิมเพื่อไม่ให้ชุดทดสอบฟิสิกส์เดิม (`verify_contact_render_audio.cpp`) ที่วางรถประกอบฉาก `3..7` ซ้อนกันที่ `progress = 0` สับสนกับอีเวนต์ของผู้เล่น
  - เพิ่ม `RaceEventKind::rival_track_contact` และตัวจำขอบสัญญาณรายคัน `Car::last_track_only_contact` สำหรับรถคู่แข่งที่ชนกำแพง สิ่งกีดขวาง หรือกระแทกเนิน

### 3. ตัวกรองระยะได้ยินของกล้อง (`is_within_camera_hearing`) และความเข้ากันได้ของ Trace Log

- **`RaceSimulation::is_within_camera_hearing(world_distance)`** ([road.h](../src/scenes/road/road.h), [road_sim.cpp](../src/scenes/road/road_sim.cpp)):
  - คำนวณระยะสัมพัทธ์กับรถที่กล้องจับอยู่ด้วย `rel = std::remainder(world_distance - field[player].progress, double(len))` รองรับกรณีข้ามเส้นชัยครบรอบ (lap-seam wraparound) อย่างถูกต้อง
  - กำหนดหน้าต่างการได้ยินที่ `[-192.0, +1024.0]` หน่วยตามแนวถนน (ครอบคลุมระยะไล่หลังจ่อท้าย `3` แถวด้านหลังกล้อง และระยะมองเห็นข้างหน้า `16` แถว / ~1 กม. ในมุมมองเพอร์สเปกทีฟ)
- **การคัดกรองเสียงและ Trace ใน `handle_events()`** ([road.cpp](../src/scenes/road/road.cpp)):
  - เหตุการณ์ที่ผู้เล่นเป็นผู้กระทำหรือผู้ถูกกระทำโดยตรงจะได้ยินเสียงเสมอ และคงชื่อบรรทัด trace มาตรฐานเดิม (`road_weapon_pickup`, `road_weapon_use`, `road_moving_contact`, `road_contact`) ไว้ไม่ให้กระทบสคริปต์จับจังหวะปุ่มของ `verify_native_gameplay.py`
  - เหตุการณ์ของรถคู่แข่ง (`car_impact`, `rival_track_contact`, `weapon_use`, `moving_contact`) และการระเบิด `bomb_explode` จะสั่ง `host->play_sound_effect(...)` เฉพาะเมื่อ `sim.is_within_camera_hearing(ev.distance)` เป็นจริง พร้อมแยกชื่อ trace ของคู่แข่งเป็น `road_rival_car_impact`, `road_rival_contact`, `road_rival_weapon_use`, `road_rival_moving_contact` และ `road_bomb_explode`

## ไฟล์ที่แก้ไขและสร้างเพิ่ม

- แก้ไขซอร์สโมดูล `road`:
  - [road.h](../src/scenes/road/road.h)
  - [road_collision.h](../src/scenes/road/road_collision.h)
  - [road_collision.cpp](../src/scenes/road/road_collision.cpp)
  - [road_moving.cpp](../src/scenes/road/road_moving.cpp)
  - [road_weapons.cpp](../src/scenes/road/road_weapons.cpp)
  - [road_sim.cpp](../src/scenes/road/road_sim.cpp)
  - [road_render.h](../src/scenes/road/road_render.h)
  - [road_assets.cpp](../src/scenes/road/road_assets.cpp)
  - [road_render.cpp](../src/scenes/road/road_render.cpp)
  - [road.cpp](../src/scenes/road/road.cpp)
- เพิ่มชุดทดสอบและลงทะเบียนในรันเนอร์หลัก:
  - [verify_camera_combat_feedback.cpp](evidence/2026-12-17-combat-camera-feedback/verify_camera_combat_feedback.cpp)
  - [run_native_tests.py](../scripts/run_native_tests.py) (`road_camera_feedback_headless`)

## ชุดทดสอบและวิธีทำซ้ำ

ชุดทดสอบ [verify_camera_combat_feedback.cpp](evidence/2026-12-17-combat-camera-feedback/verify_camera_combat_feedback.cpp) ตรวจสอบ 3 กรณีหลัก:

1. **Case 1 (Multi-pair `CarImpact` pool & 3D perspective sparks)**: จัดให้รถ AI 2 คู่ (`AI 1 -> AI 2` เลนซ้าย และ `AI 3 -> AI 4` เลนขวา) พุ่งชนท้ายกันพร้อมกันต่อหน้ากล้องผู้เล่นบนสนาม Scotland ตรวจว่าเปิดใช้งาน `car_impacts` 2 สล็อตพร้อมกัน, ปล่อย `car_impact` 2 อีเวนต์, วาดพิกเซลประกายไฟ 3 มิติลงบนเฟรม 320×200 จริง (`61` พิกเซลเมื่อเทียบกับเฟรมที่ซ่อนประกายไฟ) และหมดอายุสะอาดเมื่อครบ `16` ticks
2. **Case 2 (Seam-aware camera hearing + AI missile explosion events)**: ตรวจ `is_within_camera_hearing()` ข้ามรอยต่อเส้นชัย (`len - 40 -> +80` ได้ยิน, `-160` ได้ยิน, `-310` และ `+2040` เงียบ) และจำลอง `AI 1` ยิง `HomingProjectile` ถล่ม `AI 2` ต่อหน้ากล้อง ตรวจว่าเกิดครบทั้ง `weapon_use` (`attacker=1`), `moving_contact` (`victim=2`) และ `bomb_explode` (`attacker=1`) พร้อมบันทึกภาพจังหวะระเบิด 6 ชิ้นส่วน
3. **Case 3 (End-to-end `wrf_get_scene()` live audio gate)**: รันโมดูล `road` ผ่าน ABI `wrf_get_scene()->update()` บนสนาม Scotland โดยให้ผู้เล่นขับตามกลุ่ม AI ช่วงต้นเกม (ไม่กดปุ่มยิงของผู้เล่นเอง) ตรวจว่าได้ยินเสียง SFX การต่อสู้/การชนของกลุ่ม AI ที่อยู่หน้ากล้อง (`near_sfx = 1 > 0`) จากนั้นปล่อยคันเร่งให้รถผู้เล่นจอดนิ่งจนกลุ่ม AI ทิ้งห่างออกไปเกิน `+1024` หน่วย และตรวจว่าเสียงการปะทะของกลุ่ม AI ที่อยู่นอกระยะกล้องเงียบสนิท (`far_offscreen_sfx = 0`)

คำสั่งสร้างและรันซ้ำจากรากโปรเจกต์:

```sh
python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/tmp-23-assets
bash scripts/build_native_game.sh build/tmp-23-assets build/native-game
python3 -B scripts/run_native_tests.py --fast
WRF_HEADLESS=1 WRF_AUDIO_DEVICE=null /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_native_routes.py build/native-game build/tmp-23-routes
```

## ผลทดสอบ

- `build/native-game/modules/road.so` SHA-256: `c0d1e6ed1d003cfadd5c23dc0b4d42deb0b295c42326b489e7c59108cbcaa68a`
- `python3 -B scripts/run_native_tests.py --fast`: **ผ่านครบ 16/16 ชุดทดสอบ** (รวม `road_camera_feedback_headless`, `road_symmetric_controller_headless`, และ `road_weapon_table_owner_headless`)
- `verify_native_routes.py` (เส้นทางหลัก `scotland`): **PASS**

## ภาพจุดตรวจ 320×200 (Scotland)

| รถ AI 2 คู่ชนกันพร้อมกันข้างหน้ากล้อง วาดประกายไฟ 3D ทั้งซ้ายและขวาพร้อมกัน | จรวดของ AI ระเบิดใส่คู่แข่งข้างหน้ากล้อง (`bomb_explode` + สะเก็ดระเบิด 6 ชิ้น) |
| --- | --- |
| ![Scotland Multi Rival Impacts](evidence/2026-12-17-combat-camera-feedback/scotland_multi_rival_impacts.png) | ![Scotland Camera Combat Explosion](evidence/2026-12-17-combat-camera-feedback/scotland_camera_combat_explosion.png) |
