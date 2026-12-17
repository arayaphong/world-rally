# ปรับโครงสร้างสถานะฉาก `road` ด้วย `enum class` และ `std::variant` โดยคงความแม่นยำ 70 Hz เดิม

- **วันที่**: 2026-12-17
- **เป้าหมาย**: แก้ปัญหา God Struct และตัวเลขดิบ (Magic Numbers) ในโมดูล `road` (`selector`, `MovingObject::type`, `ObjectDescriptor::kind`, `Obstacle::kind`, `height_flags`) ให้มีความปลอดภัยทางชนิดข้อมูล (Type Safety) และสื่อความหมายชัดเจน โดยคง flat vector `std::vector<MovingObject>` และพฤติกรรมจำลอง 70 Hz ตาม `ROAD.EXE` ต้นฉบับทุกประการ

## ปัญหาที่พบก่อนแก้ไข

1. **`MovingObject` รวมฟิลด์ของวัตถุเคลื่อนที่ทุกชนิดไว้ใน struct เดียว (~30 ฟิลด์)** ใน [road.h](../src/scenes/road/road.h) และนำฟิลด์เดิมไปใช้ซ้ำคนละความหมายตามค่า `uint8_t type` เช่น
   - `type = 1` (รอแตกกระจาย): เก็บความเร็วชนไว้ใน `lateral_motion` และดัชนีรูปแบบการแตกไว้ใน `param`
   - `type = 3` (ทุ่นระเบิดสไลด์หลังรถ): เก็บความเร็วแนวดิ่ง 16.16 ไว้ใน `lateral_motion`
   - `type = 4` (จรวดล็อกเป้าด้านหน้า): เก็บระยะห่างตั้งต้น `even_gap` ไว้ใน `lateral_motion` เพื่อคำนวณทั้งโค้งพาราโบลาและเกณฑ์ระยะระเบิดชนรถ (`lateral_motion >> 1`)
   - `type = 2` (เศษวัตถุกระดอน) และ `type = 5` (ทุ่นระเบิดคลื่นสลับเลี้ยว): ใช้ `param` เก็บจำนวนครั้งกระดอนคงเหลือและสถานะถูกชนตามลำดับ
2. **ตัวเลขดิบกระจายข้ามหลายไฟล์** ทั้งรหัสอาวุธ (`-1..7`), ชนิดวัตถุฉาก (`0..9`, `0xff`), ชนิดอันตรายของอาวุธ (`desc.param` `0, 1, 3`) และบิตสถานะความสูงของรถ (`0x06000000u`, `0x00800000u` ใน `Car::airborne()`, `Car::recovering()`, และ `Camera::advance()`)

## สิ่งที่แก้ไขและเหตุผลเชิงออกแบบ

### 1. นิยาม `enum class` และบิตแฟล็กที่มีชื่อสื่อความหมายใน [road.h](../src/scenes/road/road.h)

- **`ObjectKind` (`uint8_t`)**: แทนตัวเลข `0..9` และ `0xff` ใน `ObjectDescriptor::kind` และ `Obstacle::kind`
  - `solid = 0`, `wall = 1`, `bump = 2`, `deck = 3`, `drifting_prop = 4`, `breakable_prop = 5`, `decorative = 6`, `weapon_hazard = 7`, `bonus_box = 8`, `low_launch = 9`, `none = 0xff`
- **`WeaponHazardParam` (`uint8_t`)**: แทนค่า `ObjectDescriptor::param` ของวัตถุ `ObjectKind::weapon_hazard`
  - `sliding_mine = 0`, `homing_projectile = 1`, `reverse_mine = 3`
- **`WeaponSelector` (`int8_t`)**: แทนตัวเลข `-1..7` ใน `Car::item_selector` และ `WeaponState::ai_event_command`
  - `none = -1`, `rear_mine = 0`, `homing_missile = 1`, `turbo_boost = 2`, `reverse_mine = 3`, `quake = 4`, `shield = 5`, `mine_burst = 6`, `clear_slot = 7`
  - คงตารางไบต์ `kBonusTable` 256 ช่องตาม `ROAD.EXE LE 0x4cea6` แล้วแปลงเป็น `WeaponSelector` ตอนสุ่มหยิบ ส่วนตารางคำสั่ง AI `kFarCommands` / `kCloseCommands` ใช้ค่า `WeaponSelector` โดยตรง
- **`MovingObjectType` (`uint8_t`)**: แทนรหัสชนิดของ `MovingObject` (`drifting_prop = 0`, `shatter_pending = 1`, `fragment = 2`, `sliding_hazard = 3`, `homing_projectile = 4`, `wave_mine = 5`, `explosion_fx = 6`, `idle_prop = 0xff`)
- **`HeightFlag` (`uint32_t`)**: แทนบิตสถานะแนวดิ่งใน `Car::height_flags`, `Car::prev_height_flags`, และ `Car::pending_launch` พร้อมตัวดำเนินการบิต `constexpr` (`|`, `&`, `~`, `|=`, `&=`) และ `has_any_flag(flags, mask)`
  - `low_launch = 1u << 15`, `launch = 1u << 19`, `return_offset = 1u << 20`, `recover = 1u << 23`, `contact = 1u << 24`, `descending = 1u << 25`, `ascending = 1u << 26`, `jump = 1u << 27`
  - `airborne_mask = ascending | descending` (แทน `0x06000000u`), `launch_mask = low_launch | launch`
  - ลบค่าคงที่ `kFlag*` เดิมออกจาก [road_sim_physics.h](../src/scenes/road/road_sim_physics.h) เพื่อไม่ให้ซ้ำซ้อน

### 2. แยกสถานะเฉพาะชนิดของ `MovingObject` ด้วย `std::variant` (`MovingObjectState`)

เลือกใช้ `std::variant` เก็บ inline ภายใน `MovingObject` เพื่อรักษาโครงสร้าง flat pool `std::vector<MovingObject>` (ความจุสูงสุด 256 ช่อง ไม่มีการจอง heap แยกรายชิ้น) โดยคงฟิลด์พิกัดร่วม (`id`, `lateral`, `height`, `distance`, `alive`) ไว้บน `MovingObject` และแยก payload ตามบทบาทจริง 8 สถานะ:

1. `IdleProp`: วัตถุฉากตั้งต้นที่อยู่นิ่ง หรือวัตถุ `DriftingProp` ที่ความเร็วไปข้างหน้าลดต่ำกว่า `0x8000` จนหยุดไถล
2. `DriftingProp`: วัตถุข้างทาง (`ObjectKind::drifting_prop`) ที่ถูกชนไถลด้วยความหน่วง (`lateral_motion`, `forward_motion`, `lateral_fraction`, `forward_fraction`)
3. `ShatterPending`: สถานะคั่นก่อนแตกเป็นชิ้นส่วนในเฟส `step_moving_objects` ถัดไป (`pattern`, `impact_speed`) รองรับกติกาเดิมที่รถหลายคันชน `sliding_mine` ในเฟรมเดียวกันได้ แต่ชน `breakable_prop` ซ้ำในเฟรมเดียวกันไม่ได้
4. `Fragment`: เศษชิ้นส่วนกระดอนพาราโบลาและกะพริบก่อนหายไป (`bounces_left`, `height_limit`, `origin_height`, `arc_span`, `arc_frame`, `hidden_ticks`, `visible_ticks` และความเร็วไถล)
5. `SlidingHazard`: ทุ่นระเบิดสไลด์เข้าเลนเป้าหมาย (`vertical_speed`, `half_height`, `target_lateral`) หากตกเหว (`surf.type == 2` และ `height >= 50`) จะเปลี่ยนสถานะเป็น `ShatterPending{0, 0}`
6. `HomingProjectile`: จรวดโค้งพาราโบลาล็อกเป้ารถคันหน้า (`initial_gap`, `gap`, `origin_height`, `target_car`) เมื่อ `gap <= 0` จะแตกเป็น `ExplosionFx` 6 ชิ้น
7. `WaveMine`: ทุ่นระเบิดลอยขึ้นลง (`base_height`, `wave_phase`, `triggered`) คงพฤติกรรมตั้ง `triggered = true` เมื่อถูกชนเพื่อให้รถทุกคันที่ซ้อนทับใน tick เดียวกันติดสถานะเลี้ยวสลับ (`reverse_ticks = 0x13b`) ก่อนลบตัวเองใน `step_moving_objects` ของ tick ถัดไป
8. `ExplosionFx`: สไปรต์ระเบิด 6 ทิศทาง (`origin_lateral`, `origin_height`, `slot`, `frames_left`, `anim_half`, `frame_ticks`)

ใน [road_moving.cpp](../src/scenes/road/road_moving.cpp) แยกการเรียก `split_object()` (`ShatterPending`) และ `update_homing()` (`HomingProjectile`) ออกจากแขนงที่ถือ reference เข้าไปใน `obj.state` เพื่อป้องกัน reference invalidation เมื่อ `sim.moving_objects.resize(...)` ขยายเวกเตอร์ และใน `update_drifting()` คำนวณ `move_with_drag()` ให้เสร็จก่อนสลับ variant เป็น `IdleProp{}`

### 3. ไฟล์ที่แก้ไข

- ซอร์สเกม:
  - [road.h](../src/scenes/road/road.h)
  - [road_sim_physics.h](../src/scenes/road/road_sim_physics.h)
  - [road_sim.cpp](../src/scenes/road/road_sim.cpp)
  - [road_track.cpp](../src/scenes/road/road_track.cpp)
  - [road_ai.cpp](../src/scenes/road/road_ai.cpp)
  - [road_weapons.cpp](../src/scenes/road/road_weapons.cpp)
  - [road_moving.cpp](../src/scenes/road/road_moving.cpp)
  - [road_collision.cpp](../src/scenes/road/road_collision.cpp)
  - [road_sim_physics.cpp](../src/scenes/road/road_sim_physics.cpp)
- ชุดทดสอบ C++ ที่อ้างอิงโครงสร้างภายใน `road.h` โดยตรง:
  - [verify_ai_pace_headless.cpp](evidence/2026-12-15-road-ai-pace/verify_ai_pace_headless.cpp)
  - [verify_terrain_headless.cpp](evidence/2026-12-15-road-surface-bridge-jump/verify_terrain_headless.cpp)
  - [verify_moving_collision_headless.cpp](evidence/2026-12-15-road-moving-collision/verify_moving_collision_headless.cpp)
  - [verify_weapons_bonus_headless.cpp](evidence/2026-12-15-road-weapons-bonus/verify_weapons_bonus_headless.cpp)
  - [verify_16courses_cups_audio.cpp](evidence/2026-12-17-parity-expansion-1/verify_16courses_cups_audio.cpp)
  - [verify_contact_render_audio.cpp](evidence/2026-12-17-parity-expansion-2/verify_contact_render_audio.cpp)
  - [verify_road_hud_ai_rare.cpp](evidence/2026-12-17-road-hud-ai-rare/verify_road_hud_ai_rare.cpp)

## วิธีสร้างและทำซ้ำผลทดสอบ

รันจากรากโปรเจกต์ (C11, C++17 `-Wall -Wextra -Wpedantic`, Python 3.11+):

```sh
python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/tmp-typed-assets
bash scripts/build_native_game.sh build/tmp-typed-assets build/native-game
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game
python3 -B scripts/run_native_tests.py --skip-gameplay
```

## ผลที่ตรวจได้

- `build/native-game/modules/road.so` SHA-256: `d2bfcc666ee649f22d606085312f9488b1d3e0cda1f7e36e404a0fc7942a6342` (คอมไพล์ผ่านด้วย `-std=c++17 -O2 -Wall -Wextra -Wpedantic` โดยไม่มี warning)
- `python3 -B scripts/run_native_tests.py --skip-gameplay` (ทดสอบเส้นทาง `scotland` เป็นหลัก ไม่รัน High Scores ตามข้อตกลง): **ผ่านครบ 18/18 ชุดทดสอบ**
  - Headless 13 ชุด: `cases_csv_check`, `road_lifecycle_headless`, `post_race_headless`, `credits_rolling_headless`, `road_hud_ai_rare_headless` (รวม 26 เคสความจุ pool 256 ช่อง), `front_full_headless`, `courses_cups_audio_headless`, `road_steering_headless`, `road_terrain_headless`, `road_moving_headless`, `road_weapons_headless`, `road_ai_pace_headless`, `contact_render_audio_headless`
  - End-to-end & Route (`scotland`) 5 ชุด: `keybind_x11`, `road_lifecycle_x11`, `post_race_x11`, `native_routes_x11`, `attract_cycle_headless` (`underruns=0`, `dropped=0`)

## ภาพจุดตรวจ 320×200 (Scotland)

บันทึกจาก framebuffer ขนาดจริง 320×200 พิกเซลใน `IMPLEMENTATION_LOG/evidence/2026-12-17-road-typed-state/`:

| `HomingProjectile` ลอยโค้งเข้าหารถคู่แข่ง | `ExplosionFx` 6 ชิ้นเมื่อจรวดกระทบเป้า | `HeightFlag` จุดสูงสุดของการกระโดด (`apex_step=34`) |
| --- | --- | --- |
| ![Scotland Homing Flight](evidence/2026-12-17-road-typed-state/scotland_homing_flight.png) | ![Scotland Homing Explosion](evidence/2026-12-17-road-typed-state/scotland_homing_explosion.png) | ![Scotland Jump Apex](evidence/2026-12-17-road-typed-state/scotland_jump_apex.png) |
