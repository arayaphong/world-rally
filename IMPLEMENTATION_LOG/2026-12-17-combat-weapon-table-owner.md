# ข้อ 2.1: ตารางสเปกอาวุธ Data-Driven (`WeaponSpec`), ความเป็นเจ้าของโพรเจกไทล์ (`owner_car`) และระบบนับเครดิตการโจมตี

- **วันที่**: 2026-12-17
- **เป้าหมาย**: ยกระดับระบบอาวุธของฉาก `road` จากโค้ดที่กระจายค่าคงที่ไว้ใน `switch`/`if` หลายไฟล์ ให้เป็นตารางข้อมูลกลางจุดเดียว (`WeaponSpec` และ `WeaponHazardSpec`) พร้อมเก็บผู้ยิง (`owner_car`), ระยะเวลาคุ้มกันผู้ยิงช่วงปล่อยอาวุธ (`spawn_grace_ticks`), และตัวนับเครดิตการโจมตีบนรถแต่ละคัน (`last_attacker`, `weapon_hits_dealt`, `weapon_hits_taken`) เพื่อเป็นฐานให้ข้อ 2.2 (Symmetric Rules & Controller) และข้อ 2.3 (Camera-Aware Combat Feedback)

## ปัญหาที่พบก่อนแก้ไข

1. **สเปกอาวุธกระจัดกระจาย**: ค่าพารามิเตอร์ของอาวุธแต่ละชนิด (ไอคอน HUD `9..16`, ระยะลอยจากพื้น `15/18/40`, ออฟเซ็ตสไปรต์ `+0/+4/+9`, ระยะเวลาบัฟ/ดีบัฟ `0x1c2/0x2bc/0x78/0x13b`, โควตายิง `4` ครั้ง, กฎข้ามบูสต์เมื่ออยู่อันดับ 2, และเงื่อนไขต้องติดพื้นของ Quake) กระจายอยู่ใน `dispatch_weapon()`, `try_pickup_bonus()`, `step_weapons_after_move()` และ `resolve_moving_contacts()`
2. **โพรเจกไทล์ไม่รู้ว่าใครเป็นคนยิง (`owner_car`)**: `MovingObject` ไม่มีข้อมูลผู้ปล่อยอาวุธ ทำให้
   - ป้องกันการชนอาวุธตัวเองช่วงเพิ่งปล่อยได้เพียงอาศัยระยะเกิดเหลื่อม `±1` หน่วย
   - ไม่สามารถระบุผู้โจมตี (`last_attacker`) หรือบันทึกสถิติจำนวนครั้งที่ยิงโดนคู่แข่ง (`weapon_hits_dealt`) / โดนยิง (`weapon_hits_taken`) ได้
   - `launch_front()` ไม่ได้ข้ามรถผู้ยิงโดยตรงเมื่อกวาดหาเป้าหมายในหน้าต่างระยะ `[0x30, 0x320]`

## สิ่งที่แก้ไขและเหตุผลเชิงออกแบบ

### 1. ตารางข้อมูลอาวุธ `WeaponSpec` และผลกระทบเมื่อชน `WeaponHazardSpec`

ประกาศโครงสร้างใน [road_weapons.h](../src/scenes/road/road_weapons.h) และเก็บตาราง `constexpr` ใน [road_weapons.cpp](../src/scenes/road/road_weapons.cpp):

- **`WeaponSpec` (`find_weapon_spec(WeaponSelector)`)**: รวบสเปกครบทั้ง 8 รายการ (`rear_mine`, `homing_missile`, `turbo_boost`, `reverse_mine`, `quake`, `shield`, `mine_burst`, `clear_slot`) ประกอบด้วย:
  - `selector`, `name`, `hud_icon`
  - `delivery` (`WeaponDelivery`: `none`, `rear_sliding_mine`, `rear_wave_mine`, `front_homing`, `self_boost`, `self_shield`, `global_quake`, `rear_sliding_burst`)
  - `effect_sprite_offset`, `spawn_clearance`, `spawn_grace_ticks` (`kDefaultSpawnGraceTicks = 12`)
  - `duration_ticks`, `max_race_uses`, `min_lock_gap`, `max_lock_gap`
  - `skip_at_rank_two`, `require_grounded`
- **`WeaponHazardSpec` (`find_weapon_hazard_spec(WeaponHazardParam)`)**: รวบพฤติกรรมเมื่อรถชนวัตถุ `ObjectKind::weapon_hazard` (`HazardContactAction`: `shatter_and_recover`, `homing_threshold_recover`, `trigger_reverse_steer`, `duration_ticks`, `shatter_event_flag`) เพื่อให้ [road_collision.cpp](../src/scenes/road/road_collision.cpp) อ่านผลกระทบจากตารางกลางโดยไม่ฝังตัวเลขดิบ `0x13b` หรือรหัสย่อยซ้ำ

### 2. ความเป็นเจ้าของโพรเจกไทล์ (`owner_car`) และภูมิคุ้มกันช่วงปล่อย (`spawn_grace_ticks`)

- ใน [road.h](../src/scenes/road/road.h):
  - เพิ่ม `int8_t owner_car{-1}` และ `uint8_t spawn_grace_ticks{0}` ใน `MovingObject`
  - เพิ่ม `int8_t attacker{-1}` และ `int8_t victim{-1}` ใน `RaceEvent`
  - เพิ่ม `int8_t last_attacker{-1}`, `uint16_t weapon_hits_dealt{0}`, และ `uint16_t weapon_hits_taken{0}` ใน `Car`
- พฤติกรรมสำคัญ:
  1. เมื่อรถปล่อยโพรเจกไทล์หรือเตะวัตถุไถล (`DriftingProp`) ระบบบันทึก `owner_car = car_index` และตั้ง `spawn_grace_ticks = 12` (ประมาณ 0.17 วินาทีที่ 70 Hz)
  2. ใน `resolve_moving_contacts()` ([road_collision.cpp](../src/scenes/road/road_collision.cpp)): หาก `obj.owner_car == i && obj.spawn_grace_ticks > 0` จะข้ามการชนทันที ป้องกันผู้ยิงโดนอาวุธตัวเองในจังหวะปล่อยแม้เบรกหรือถูกชนถอยหลัง
  3. ใน `step_weapons_after_move()` ([road_weapons.cpp](../src/scenes/road/road_weapons.cpp)): ลดค่า `spawn_grace_ticks` ลงทีละ 1 หลังจบเฟสตรวจชนของแต่ละ tick เมื่อครบ 12 ticks (`spawn_grace_ticks == 0`) ภูมิคุ้มกันจะหมดลง ทำให้หากผู้ยิงขับครบรอบกลับมาเหยียบกับดักเก่าของตัวเองในรอบถัดไป ยังคงโดนกับดักได้ตามกติกาเกมแข่งรถอาร์เคด
  4. เมื่อวัตถุแตกเป็น `Fragment` หรือระเบิดเป็น `ExplosionFx` ใน [road_moving.cpp](../src/scenes/road/road_moving.cpp) ค่า `owner_car` จะถูกส่งต่อไปยังชิ้นส่วนและเอฟเฟกต์ระเบิดทั้งหมด
  5. ใน `launch_front()` ข้าม `i == car_index` โดยตรงเพื่อไม่ให้จรวดล็อกเป้ารถผู้ยิงเองในทุกกรณี

### 3. การบันทึกเครดิตการโจมตี (`record_weapon_hit` และ Quake)

- เมื่ออาวุธโจมตีโดนรถที่ไม่มีโล่ (`protection_ticks <= 0`):
  - เพิ่ม `victim.weapon_hits_taken` และบันทึก `victim.last_attacker = attacker`
  - หาก `attacker >= 0 && attacker != victim` จะเพิ่ม `sim.field[attacker].weapon_hits_dealt` (การเหยียบกับดักตัวเองหลังหมด grace ไม่ได้แต้มโจมตี)
  - แนบ `attacker` และ `victim` ลงใน `RaceEventKind::moving_contact` พร้อมพิมพ์ `owner=%d` ใน trace ของ [road.cpp](../src/scenes/road/road.cpp)
- สำหรับ `WeaponSelector::quake`: บันทึก `last_attacker`, `weapon_hits_taken` และ `weapon_hits_dealt` ให้เฉพาะรถคู่แข่งที่อยู่บนพื้นและไม่ได้อยู่ในสถานะ `recovering()` ณ จังหวะกดใช้

## ชุดทดสอบและวิธีทำซ้ำ

เพิ่มชุดทดสอบอัตโนมัติ [verify_weapon_table_owner.cpp](evidence/2026-12-17-combat-weapon-table-owner/verify_weapon_table_owner.cpp) และผูกเข้า [run_native_tests.py](../scripts/run_native_tests.py) ในชื่อ `road_weapon_table_owner_headless`:

1. **Case 1**: ตรวจความครบถ้วนของ `WeaponSpec` ทั้ง 8 รายการ และ `WeaponHazardSpec` ทั้ง 3 รายการ
2. **Case 2**: ตรวจ `owner_car` และ `spawn_grace_ticks = 12` (วางรถทับทุ่นตัวเองตลอด 12 ticks แรกไม่ระเบิด และเมื่อเข้า tick ที่ 13 หลังหมด grace จึงระเบิดโดนตัวเองโดยไม่เพิ่ม `weapon_hits_dealt` พร้อมส่งต่อ `owner_car` ไปยัง `Fragment` ทั้ง 8 ชิ้น)
3. **Case 3**: ตรวจ AI คันที่ 3 วาง `reverse_mine` ใส่ผู้เล่น (`last_attacker == 3`, `weapon_hits_dealt == 1`, `RaceEvent` รายงาน `attacker=3, victim=0`) และตรวจกรณีเป้าหมายมีโล่ (`protection_ticks > 0`) ต้องไม่นับแต้มโจมตี
4. **Case 4**: ตรวจ `HomingProjectile` ส่งต่อ `owner_car` ไปยัง `ExplosionFx` ทั้ง 6 ชิ้น และตรวจ `Quake` นับเครดิตเฉพาะคู่แข่งที่ติดพื้น 6 คัน (ข้ามคันที่ลอยอยู่กลางอากาศ)

คำสั่งรันซ้ำจากรากโปรเจกต์:

```sh
python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/tmp-21-assets
bash scripts/build_native_game.sh build/tmp-21-assets build/native-game
python3 -B scripts/run_native_tests.py --fast
WRF_HEADLESS=1 WRF_AUDIO_DEVICE=null python3 -B scripts/verify_native_routes.py build/native-game build/tmp-21-routes
```

## ผลทดสอบ

- `build/native-game/modules/road.so` SHA-256: `fce778cc56d78d096c5512dec1e6993761806c7cfda9297789ee38574c8291cd`
- `python3 -B scripts/run_native_tests.py --fast`: **ผ่านครบ 14/14 ชุดทดสอบ** (รวม `road_weapon_table_owner_headless`)
- `verify_native_routes.py` (เส้นทางหลัก `scotland`): **PASS**

## ภาพจุดตรวจ 320×200 (Scotland)

| AI ปล่อย `WaveMine` (`owner_car=3`) ดักหน้าผู้เล่น | `HomingProjectile` (`owner_car=0`) ระเบิดเป็น `ExplosionFx` 6 ชิ้นใส่คู่แข่ง |
| --- | --- |
| ![Scotland AI Reverse Mine](evidence/2026-12-17-combat-weapon-table-owner/scotland_ai_reverse_mine.png) | ![Scotland Owner Homing Strike](evidence/2026-12-17-combat-weapon-table-owner/scotland_owner_homing_strike.png) |
