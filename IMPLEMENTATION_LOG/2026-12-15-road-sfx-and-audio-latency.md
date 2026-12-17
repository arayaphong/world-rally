# เพิ่มเสียงประกอบฉากแข่ง (Road SFX) และลดดีเลย์เสียง ALSA (Step 3)

- วันที่: 2026-12-15
- สาขา: `gameplay` (ต่อยอดจาก `e63c5d3d`)
- ขอบเขต:
  1. แยกไฟล์ `.wav` ของเอฟเฟกต์ในฉากแข่งครบทุกเหตุการณ์จาก `ENGLAND.MOD`, `NEWYORK.MOD`, `DESERT.MOD` (รวมเป็น `33` ไฟล์ใน `assets/SFX/`), เปลี่ยน `NativeMixer` ให้ผสมเสียงเอฟเฟกต์แบบ polyphonic (`8` ช่อง) + ช่องวนลูปเบรกแยก (`brake_voice`), preload ล่วงหน้าเมื่อเข้าฉากแข่ง, และเชื่อมเหตุการณ์ทั้งหมดใน `scenes/road/`
  2. ลดความหน่วงเสียง ALSA จากเดิม (`100 ms` buffer / `99.9 ms` `start_threshold`) ลงเหลือ `40 ms` buffer / `20 ms` `start_threshold` พร้อม pump เสียงระหว่างอ่านไฟล์ทรัพยากรเพื่อป้องกัน underrun

---

## 1. การวิเคราะห์และหลักฐานต้นฉบับ (`ROAD.EXE` และ `.MOD`)

### 1.1 ตารางคำสั่งเสียงใน `ROAD.EXE` (LE Object 1)

จากการ disassemble ไฟล์ `WorldRal/ROAD.EXE` (LE header `0x2cf8`, `data_pages_off = 0xd400`, Object 1 base `0x10000`) ที่ช่วง `0x23a94..0x23cf5`:
- `0x23a94` (`road_le_object_contact_sound`): ถ้า `id >= 0x1000` (wall) ส่งคำสั่ง `0x25` (`Hit texture`); ถ้าน้อยกว่า `0x1000` อ่าน `sound = (flags >> 4) & 0xf` (`ds:0x4ce74`) หากไม่เป็น `0` จะส่ง `sound + 0x2b` (`0x2c..0x37`), ใช้ `pitch = 0x168` และ `level = 0x20`
- `0x23afe` (`road_le_landing_effect`): ส่งคำสั่ง `0x27` (`Landing`), `pitch = 0x148`, `level = 0x24`
- `0x23b54` (`road_le_recovery_effect`): ส่งคำสั่ง `0x24` (`Long fall & crash`), `pitch = 0x1ac`, `level = 0x1c`
- `0x23b84` (`road_le_takeoff_effect`): ส่งคำสั่ง `0x26` (`Jump up`), `pitch = 0x1ac`, `level = 0x1c`
- `0x23bb4`: เมื่อข้ามเส้นขึ้นรอบถัดไป (`lap != 0 && lap != limit`) ส่งคำสั่ง `0x23` (`beep lap`), `pitch = 0x1ac`, `level = 0x1c`
- `0x23bfe` (`road_brake_effect`): ส่งคำสั่ง `0x29` (`Skid Brake`), `pitch = 0x118`, `level = 0x30`
- `0x23c2a`: จบการแข่งขัน ส่งคำสั่ง `0x3c` (`Boooo!`) หรือ `0x3d` (`Cheer8`), `pitch = 0x15e`
- `0x23c81`: รถชนกัน ส่งคำสั่ง `0x2a` (`Crash other car`), `pitch = 0x1ac`, `level = 0x20` (native คงรหัส ABI เดิม `WRF_ROAD_CAR_IMPACT = 10`)
- `0x23cad` / `road_opponent_update.c`: AI เตือนใช้อาวุธ ส่งคำสั่ง `0x2b` (`Bad-guy uses weapon`), `pitch = 0x1ac`, `level = 0x20`
- `road_powerup.c:202`: ผู้เล่นใช้อาวุธ ส่งคำสั่ง `0x33` (`Use Weapon`), `pitch = 0x116`, `level = 0x37`

### 1.2 ตารางแซมเปิล `.MOD` และ `sound` nibble ใน `OBJS*.MAW`

ตรวจสอบไฟล์ `assets/SPL/ENGLAND.MOD` (`193,560` ไบต์), `assets/SPL/NEWYORK.MOD` (instrument 4: `Long fall & crash`, `8,556` ไบต์), และ `assets/SPL/DESERT.MOD` (instrument 18: `Crash with bones`, `3,164` ไบต์) พบค่า `lead_zero` เพียง `0..14` ตัวอย่าง (`<= 1.7 ms`) จึงยืนยันได้ว่าดีเลย์ตอนชนไม่ได้เกิดจากความเงียบต้นไฟล์ `.wav`

ค่า `sound = (flags >> 4) & 0xf` จากทุกไฟล์ `OBJS*.MAW` ครบทั้ง 16 สนามอยู่ในช่วง `1..7` และ `9..12` เท่านั้น:
- `1..7` -> `0x2c..0x32` (`crash_rock.wav`, `crash_wood.wav`, `crash_tree.wav`, `crash_pole.wav`, `crash_bush.wav`, `crash_iron.wav`, `crash_special.wav`)
- `9..12` -> `0x34..0x37` (`hit_crate.wav`, `bomb_explode.wav`, `reverse_hit.wav`, `collect_weapon.wav`)

### 1.3 สาเหตุและผลลดดีเลย์เสียง ALSA

1. **สาเหตุหลัก**: `src/host/audio_output.cpp` เดิมกำหนด `device_latency_us = 100'000` เมื่อวัดจริงผ่าน `snd_pcm_get_params` และ `snd_pcm_sw_params_get_start_threshold` บนเครื่องนี้ (ALSA `default` -> PipeWire) ได้:
   - ก่อนแก้ (`100'000 us`): `buffer_frames = 2222` (`100.0 ms`), `period_frames = 555` (`25.0 ms`), `start_threshold = 2220` (`99.9 ms`)
   - เมื่อ `NativeMixer::pump()` เติมเสียงที่อัตรา `1.0x` + lookahead `rate / 70` (`~14.3 ms`), ring buffer ของ ALSA จึงค้างเต็ม ~`100 ms` ตลอดเวลา รวมกับ latency ฝั่ง host/PipeWire (~`120-140 ms` หลังเฟรมภาพ)
2. **การแก้ไข**:
   - ลด `device_latency_us` เป็น `40'000` (`40 ms`) และตั้ง `start_threshold = std::min(buffer_frames, period_frames * 2)` ได้ค่าจริง `buffer_frames = 889` (`40.0 ms`), `period_frames = 222` (`10.0 ms`), `start_threshold = 444` (`20.0 ms`)
   - เพิ่มตัววัด `snd_pcm_delay()` ขณะ `SND_PCM_STATE_RUNNING` และพิมพ์ในบรรทัดแยก `alsa_latency=...` (คงรูปแบบบรรทัด `alsa_output=...` เดิมทุกตัวอักษร)
   - ใน `NativeServices::read()` เรียก `mixer.pump(audio)` ทุก `>= 5 ms` ระหว่างโหลดทรัพยากร ~450+ ไฟล์ตอนเข้าฉากแข่ง เพื่อไม่ให้เกิด buffer underrun เมื่อ buffer เล็กลงเหลือ `40 ms`
3. **ค่าดีเลย์ที่วัดได้จริงหลังแก้** (`avg_delay_ms` รวม PipeWire node latency ใน `snd_pcm_delay()`):
   - Scotland (`verify_source_layout.py`): `55.89 ms` (`underruns=0`, `dropped=0`)
   - ทั้ง 5 เส้นทาง (`verify_native_gameplay.py`): `55.82..55.86 ms` (`underruns=0`, `dropped=0`)

---

## 2. สรุปไฟล์ที่แก้ไข

- `scripts/audio_convert.py`, `scripts/prepare_native_resources.py`, `scripts/package_road.py`: เพิ่มการสกัดและแพ็กไฟล์ `.wav` เอฟเฟกต์ฉากแข่งใหม่ 21 ไฟล์จาก `ENGLAND.MOD`, `NEWYORK.MOD`, `DESERT.MOD` (รวมเป็น `33` ไฟล์ใน `assets/SFX/`)
- `scripts/indexed_png.py`: ส่งออก `sound = (flags >> 4) & 15` เป็นคอลัมน์ที่ 4 ของแถว `H` ใน `OBJS*_contacts.txt` (`H id sprite_height sound`)
- `src/abi/module_abi.h`: ขยาย `enum wrf_road_instrument` (`WRF_ROAD_LAP_BEEP = 0x23` .. `WRF_ROAD_FINISH_CHEER = 0x3d` และ `WRF_ROAD_SKID_BRAKE_STOP = 0x28`, คง `WRF_ROAD_CAR_IMPACT = 10` และโครง `wrf_host_v2` เดิม)
- `src/host/audio_output.h`, `src/host/audio_output.cpp`: ลด `device_latency_us` เป็น `40'000`, ตั้ง `start_threshold = min(buf, period * 2)`, วัด `snd_pcm_delay()`, พิมพ์ `alsa_latency=...`
- `src/host/module_services.h`, `src/host/module_services.cpp`: pump audio ระหว่าง `NativeServices::read()` ทุก `5 ms`
- `src/host/native_mixer.h`, `src/host/native_mixer.cpp`: ขยาย `samples` เป็น `64` ช่อง, ย้าย `selection` `3..7` ไปสล็อต `3..7` เพื่อไม่ชนกับ `0x23..0x27` (`35..39`), เพิ่ม `effect_voices[8]` (polyphonic) + `brake_voice` (ลูปเบรกเฉพาะ), และ `preload_road_sfx()` เมื่อเรียก `effect(1)`
- `src/scenes/road/road.h`, `road_track.cpp`: อ่านค่า `sound` ของวัตถุแต่ละชิ้นจาก `OBJS*_contacts.txt`, เพิ่ม `RaceEventKind::ai_weapon_warn`
- `src/scenes/road/road_sim_physics.cpp`, `road_collision.cpp`, `road_weapons.cpp`: แยก `recovery_start` ตกเหว (`ev.flag = true`), แยก `jump_takeoff` จากการกดกระโดด/แผ่นดินไหว (`ev.flag`), เก็บ `ev.id` บน `bump`, และส่ง `ai_weapon_warn` เมื่อ AI ตั้งคิวอาวุธ
- `src/scenes/road/road.cpp`: map `object_sound_id()`, เล่นเสียงทุกเหตุการณ์ใน `handle_events()` และคุมลูป `WRF_ROAD_SKID_BRAKE` / `WRF_ROAD_SKID_BRAKE_STOP` ตามสถานะเบรกจริง
- `scripts/verify_native_gameplay.py`: ทดสอบเบรก (`Down` -> `native_effect=41`) หลังลงพื้นในเส้นทาง `jump`, ตรวจรหัส `native_effect=` ประจำแต่ละโหมด, และบันทึก `alsa_latency` ในรายงาน

---

## 3. การสร้างซ้ำและผลทดสอบทั้งหมด

1. **เตรียมทรัพยากรและบิลด์ `build/native-game`** (exit `0`, compiler warnings `0`, `assets/SFX/` มี `33` ไฟล์ `.wav`):
   ```sh
   /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
     scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip /tmp/wrf-prepared-sfx
   bash scripts/build_native_game.sh /tmp/wrf-prepared-sfx build/native-game
   ```
2. **ตรวจ isolated build และเส้นทางถดอย Scotland (`verify_source_layout.py` โดยไม่เปิด hiscore ตาม `AGENTS.md`)** — **ผ่าน** (exit `0`):
   ```sh
   /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
     scripts/verify_source_layout.py /tmp/wrf-prepared-sfx IMPLEMENTATION_LOG/evidence/2026-12-15-road-sfx-and-audio-latency/layout
   ```
   - `layout/native-boundary.json`: `data_only_input_files: 1468`, `isolated_build_matches_install: true`
   - `layout/routes/report.json`: `pass: true`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`, `music_and_engine`: `track05_matching_windows=17`, `mixed_engine_ncc=0.9778`
   - `layout/routes/scotland.log`: `native_effect=10` (car_impact) และ `native_effect=55` (collect_weapon), `alsa_output=... submitted=566218 accepted=566218 underruns=0 dropped=0`, `alsa_latency=buffer_frames=889 period_frames=222 start_threshold=444 avg_delay_ms=55.89`
3. **ตรวจเกมเพลย์และเสียงเอฟเฟกต์ 5 สนามบน X11 + ALSA จริง (`scripts/verify_native_gameplay.py`)** — **ผ่าน 5/5** (exit `0`):
   ```sh
   /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
     scripts/verify_native_gameplay.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-road-sfx-and-audio-latency/gameplay
   ```
   - `gameplay/report.json`: `pass: true` ครบ 5 เส้นทาง (`underruns=0`, `dropped=0`, `buffer_frames=889`, `period_frames=222`, `start_threshold=444`):
     - `kyoto` (`track=8`): `road_effects=[10, 38, 39, 41]`, `avg_delay_ms=55.84`
     - `new_york` (`track=4`): `road_effects=[10, 38, 39, 41]`, `avg_delay_ms=55.85`
     - `himalayas` (`track=10`): `road_effects=[10, 38, 39, 41]`, `avg_delay_ms=55.86`
     - `hawaii` (`track=6`): `road_effects=[10, 46]` (`WRF_ROAD_CRASH_TREE` จากชนวัตถุเคลื่อนที่), `avg_delay_ms=55.85`
     - `scotland_bonus` (`track=5`): `road_effects=[10, 51, 55]` (`collect_weapon`, `use_weapon`, `car_impact`), `avg_delay_ms=55.82`

---

## 4. ภาพจุดตรวจ 320×200 ที่ตรวจแล้ว

- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-sfx-and-audio-latency/gameplay/kyoto_jump.png` — จุดกระโดดใน Kyoto (`38` jump_up, `39` landing, `41` skid_brake)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-sfx-and-audio-latency/gameplay/hawaii_moving_contact.png` — จุดชนวัตถุเคลื่อนที่ใน Hawaii (`46` crash_tree)
- `IMPLEMENTATION_LOG/evidence/2026-12-15-road-sfx-and-audio-latency/gameplay/scotland_bonus_pickup.png` — จุดเก็บกล่องโบนัสใน Scotland (`55` collect_weapon และ `51` use_weapon)

---

## 5. ขอบเขตถัดไป

- ปิดงาน Step (3) และเก็บงานเฉพาะบนสาขา `gameplay` (ยังไม่คอมมิตหรือพุชจนกว่าผู้ใช้จะสั่ง)
