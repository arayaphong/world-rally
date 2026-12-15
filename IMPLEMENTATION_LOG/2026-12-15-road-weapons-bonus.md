# อาวุธ กล่องโบนัส (`kind == 8`) และคิวไอเท็มคู่แข่ง (Step 2C)

- วันที่: 2026-12-15
- ขอบเขต: งานข้อ (2C) — ระบบเก็บกล่องโบนัส `kind == 8`, คิวอาวุธและตารางจาก `ROAD.EXE` ครบทุก selector `0..7`, การเคลื่อนที่และการชนของวัตถุอาวุธ (`type 3/4/5/6`), คิวไอเท็ม AI, ไอคอน HUD, การผูกปุ่ม `Shift_R` (`WRF_KEY_RSHIFT`), และการทดสอบ headless DOSBox + X11 จริง + เส้นทางถดถอย Scotland

## 1. แหล่งอ้างอิงจาก `ROAD.EXE` และโค้ด decomp

อ้างอิงสัญญาและตารางจาก `ROAD.EXE` (WAV SHA-256 `3991acf...`) และไฟล์ decomp ใน `tools/decomp/src/dos/`:
- `tools/decomp/src/dos/road_object_contact.c` (`select_bonus` กรอง `last_bonus`, ข้าม `selector 2` เมื่ออยู่อันดับ 2 `hud_rank == 1`; `moving_contact` สำหรับ `kind == 7, param 0/1/3`; และการป้องกันใน `protection_ticks`)
- `tools/decomp/src/dos/road_powerup.c` (`road_powerup_dispatch` สำหรับ selector `0` วางด้านหลัง, `1` ติดตามด้านหน้าระยะค้นหา `48..800`, `2` บูสต์ `+450`, `3` วางกับดักสลับเลี้ยว, `4` แผ่นดินไหวทั่วสนาม `120` tick ยกเว้นรถที่กำลังลอยตัวหรือมีเจ้าของอยู่แล้ว, `5` โล่ป้องกัน `+700`, `6` วางกระจาย 7 ชิ้นจำกัดโควตา `4` ครั้ง, `7` ใช้หมดโดยไม่สร้างวัตถุ)
- `tools/decomp/src/dos/road_timers.c` (`boost`, `reverse`, `protection` counters, `item_cooldown`, `hud_icon = selector + 9` หรือสุ่ม `8..15` ระหว่างคูลดาวน์)
- `tools/decomp/src/dos/road_moving.c` (`type 3` วัตถุไถลกระจายข้างและแตกเป็นเศษเมื่อตกเหว `surface.type == 2`, `type 4` มิสไซล์ติดตามโค้งพาราโบลา, `type 5` กับดักลอยขึ้นลง 0..16 px, `type 6` เอฟเฟกต์ระเบิด 6 ชิ้น)
- `tools/decomp/src/dos/road_opponent_init.c` และ `tools/decomp/src/dos/road_opponent_update.c` (`ai_event_delay`, `gap` `[128..640]`, นับถอยหลัง `35` tick, ตาราง `FAR_COMMANDS` / `CLOSE_COMMANDS`)
- `tools/decomp/src/dos/road_car_contact.c` (การคำนวณความเร็วหลังชนท้ายเมื่อฝ่ายหนึ่งหรือทั้งสองฝ่ายมีโล่)
- ตารางไบนารีจาก `ROAD.EXE`: `0x4cea6` (256 ช่องโบนัส), `0x52f13` (`kBurstSpread[7]`), `0x56abb` (`kEffectFrames[6]` x 4 เฟรม), `0x5c574` (`kFarCommands[19]`), `0x5c587` (`kCloseCommands[19]`), และ `0x5ca70` (`kCourseDelay[20]`)

## 2. การเปลี่ยนแปลงที่ทำ

- `src/abi/module_abi.h`, `src/compat/setup_keys.h`, `src/host/native_frontend.cpp`: เพิ่ม `WRF_KEY_RSHIFT`, แมพ scancode `54` ใน `SETUP.CFG` และรับ `XK_Shift_R` จาก X11
- `src/scenes/road/road.h`: ขยาย `MovingObject` (รองรับ `type 3/4/5/6`), `WeaponState` (`bonus_index`, `burst_uses`, `quake_owner`, `quake_ticks`, `hud_icon`, ตัวแปรคิวอาวุธ AI), `TrackData::course_id` / `effect_base()`, `Car` (`item_selector`, `item_cooldown`, `last_bonus`, `boost_ticks`, `reverse_ticks`, `protection_ticks`), `RaceEventKind::weapon_use`, และ `RaceSimulation::init_weapons()`
- `src/scenes/road/road_track.cpp`: บันทึก `course_id` และเก็บกล่องโบนัส `kind == 8` ลงใน `obstacles`
- `src/scenes/road/road_render.h`, `src/scenes/road/road_render.cpp`: วาดไอคอนอาวุธบน HUD จาก `sim.weapons.hud_icon` และเพิ่มลง `drawn_state` (`16` ค่า)
- `src/scenes/road/road_weapons.h`, `src/scenes/road/road_weapons.cpp`: สร้างระบบอาวุธ, คิวโบนัส `kBonusTable`, `dispatch_weapon`, `try_pickup_bonus`, `step_weapons_before_move`, `step_weapons_after_move` และการคำนวณ `ai_event_delay` / `ai_event_timer`
- `src/scenes/road/road_moving.cpp`: เพิ่มการจำลอง `type 3` (slide/void shatter), `type 4` (homing arc + 6 explosion pieces), `type 5` (wave bobbing + despawn), `type 6` (4-frame explosion paths ตาม LE `0x56abb`)
- `src/scenes/road/road_sim_physics.cpp`: รองรับบูสต์ (`+25%` limit, `2x` rate) พร้อมล้างตัวจับเวลาทั้งหมดใน `begin_recovery()`, สลับ `kLeft`/`kRight` ขณะ `reverse_ticks > 0`, แผ่นดินไหวบังคับ `kJump` รถคันอื่น, รีเซ็ต `last_bonus` เมื่อขึ้นรอบใหม่, และย้าย `car.prev_height_flags = car.height_flags` ไปท้ายลูป `step_vehicles` เพื่อให้ `kFlagRecover` จากการชนหรืออาวุธเข้า `begin_recovery` ในเฟรมถัดไปถูกต้อง
- `src/scenes/road/road_collision.cpp`: รองรับการชน `kind == 7` (`param 0/1/3`), ป้องกันด้วย `protection_ticks > 0`, เพิ่ม `resolve_bonus_pickup()` สำหรับ `kind == 8`, ข้าม `kind == 8` ใน `scan_first_trigger()`, และปรับ `resolve_car()` ให้รองรับโล่ฝั่งหน้า/ฝั่งท้าย/ทั้งสองฝ่าย
- `src/scenes/road/road_sim.cpp`, `src/scenes/road/road.cpp`: เรียก `init_weapons()` ตอนเริ่มแข่ง, จัดลำดับใน `step()` ตาม `ROAD.EXE` (`step_weapons_before_move -> step_vehicles -> step_moving_objects -> resolve_collisions -> step_surfaces_and_laps -> step_weapons_after_move`), และ log `road_weapon_pickup` / `road_weapon_use` เมื่อเปิด `WRF_TRACE=1`
- `scripts/verify_native_gameplay.py`: เพิ่มเส้นทางที่ 5 (`scotland_bonus`) ขับเก็บกล่องโบนัสใน Scotland แล้วกด `Shift_R` ใช้อาวุธ

## 3. การสร้างและผลทดสอบทั้งหมด

1. **เตรียมทรัพยากรและบิลด์ `build/native-game`** (exit `0`, compiler warnings `0`):
   ```bash
   python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip /tmp/wrf-step2c-res
   bash scripts/build_native_game.sh /tmp/wrf-step2c-res build/native-game
   ```
2. **ชุดทดสอบ headless เทียบเคส DOSBox (`verify_weapons_bonus_headless.cpp`)** — **ผ่าน 7/7** (exit `0`):
   - Case 1: เก็บกล่องโบนัส `LEVEL00` แถว 10 + `LEVEL30`, ข้าม selector `2` เมื่อ `rank == 2`, `last_bonus` dedup & lap reset, ใช้และรับกล่องใหม่ในเฟรมเดียวกัน, คูลดาวน์ `3->2->1->0`
   - Case 2: วางกับดักหลัง `selector 0` (AI 2 คันทับเฟรมเดียวกันเข้าสู่ `kFlagRecover` ทั้งคู่) และโควตากระจาย 7 ชิ้น `selector 6` (`4` ครั้ง = `28` ชิ้น, ครั้งที่ `5` ล้างช่องเก็บโดยไม่สร้างเพิ่ม)
   - Case 3: มิสไซล์ติดตาม `selector 1` (ล็อกข้ามรอยต่อรอบสนาม, เป้าเลี้ยวหลบ `+220`, ขอบ `gap == motion >> 1` vs `+1`, เกราะ `protection_ticks` `1` vs `0`, แตกเป็นเอฟเฟกต์ 6 ชิ้น `type 6`)
   - Case 4: บูสต์ `selector 2` (ซ้อน `+450`, เร็วเกินเพดานปกติ, ล้างเหลือ `0` เมื่อเข้า `kFlagRecover`)
   - Case 5: กับดักสลับทิศ `selector 3` (`type 5` ขยับความสูง, กั้นด้วยโล่, สลับซ้าย-ขวาถึง tick `1->0`)
   - Case 6: แผ่นดินไหว `selector 4` (`120` tick บังคับรถอีก 7 คันกระโดด, คงค่าไว้เมื่อลอยตัวหรือมีเจ้าของอยู่) และโล่ `selector 5` (ชนท้ายแบบมีโล่คันหน้า vs มีโล่ทั้งคู่)
   - Case 7: คิวอาวุธ AI (`ai_event_delay <= 0`, ช่องว่าง `200`, รอ `35` tick แล้วยิงคำสั่ง)
3. **ทดสอบถดถอย headless บนโค้ดชุดเดียวกัน**:
   - Step (2A) (`verify_terrain_headless.cpp`): **ผ่าน 6/6** (exit `0`)
   - Step (2B) (`verify_moving_collision_headless.cpp`): **ผ่าน 6/6** (exit `0`)
4. **ทดสอบเกมเพลย์จริงผ่าน X11 + ALSA (`scripts/verify_native_gameplay.py`)**:
   ```bash
   /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
     scripts/verify_native_gameplay.py build/native-game \
     IMPLEMENTATION_LOG/evidence/2026-12-15-road-weapons-bonus/live
   ```
   - ผลใน `IMPLEMENTATION_LOG/evidence/2026-12-15-road-weapons-bonus/live/report.json`: **`"pass": true`** (ผ่านครบ 5 เส้นทาง, ALSA underruns=0, dropped=0):
     - `kyoto`, `new_york`, `himalayas`: กระโดดขึ้น/ลงครบ
     - `hawaii`: ชนวัตถุเคลื่อนที่แตกสลาย (`moving_contacts=1`, `jumps_taken=1`)
     - `scotland_bonus` (`course=1`, Stage 1.1): บันทึก `road_weapon_pickup tick=474 selector=0 box=655364 distance=19597.92 lateral=-115.20` และหลังจากกด `Shift_R` บันทึก `road_weapon_use tick=480 selector=0 distance=19633.34 lateral=-115.20` (`weapon_pickups=1`, `weapon_uses=1`, `max_speed_kmh=132`, `alsa_samples_accepted=394759`)
5. **ตรวจ boundary และเส้นทางถดถอย Scotland (`scripts/verify_source_layout.py` โดยไม่เปิด hiscore ตาม `AGENTS.md`)**:
   - `layout/native-boundary.json`: `data_only_input_files: 1447`, `file_count: 1452`, `isolated_build_matches_install: true`
   - `layout/routes/report.json`: `pass: true`, `alsa_samples_accepted: 565261`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`

## 4. ภาพจุดตรวจ 320×200 ที่ตรวจแล้ว

- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-weapons-bonus/scotland_burst_mines.png` — เฟรมสร้างกับดักหลัง `selector 6` (headless)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-weapons-bonus/scotland_homing_flight.png` — มิสไซล์ `selector 1` พุ่งเข้าหาคู่แข่งหน้าเส้นทาง (headless)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-weapons-bonus/scotland_homing_explosion.png` — จุดกระทบระเบิดหลังมิสไซล์ถึงเป้า (headless)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-weapons-bonus/live/scotland_bonus_pickup.png` — จังหวะเก็บกล่องโบนัสใน Scotland บน X11 จริง (ไอคอน HUD ด้านบนเปลี่ยนเป็นกล่องไม้ `selector 0`)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-weapons-bonus/live/scotland_bonus_use.png` — หลังกด `Shift_R` ใช้ไอเท็มใน Scotland บน X11 จริง (ไอคอน HUD คืนสู่ `X`)

## 5. ขอบเขตถัดไป

- หยุดหลังจบข้อ (2C) ตามแผน ยังไม่คอมมิตหรือพุชจนกว่าผู้ใช้จะสั่ง
