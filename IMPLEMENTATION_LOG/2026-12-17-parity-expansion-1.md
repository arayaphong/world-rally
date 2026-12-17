# ขยายการทดสอบรายข้อ (`PARTIAL_PASS` → `PASS` รอบที่ 1)

17 ธันวาคม 2026 · สาขา `gameplay` · อ้างอิงตารางสถานะ: [NATIVE_PARITY_STATUS.md](NATIVE_PARITY_STATUS.md) · ข้อมูลดิบ: [cases.csv](evidence/native-parity-status/cases.csv)

## เป้าหมาย

ขยายชุดทดสอบอัตโนมัติแบบ headless และปิดเสียงลำโพงจริง (`WRF_HEADLESS=1`, `WRF_AUDIO_DEVICE=null`) ผ่านตัวรัน [run_native_tests.py](../scripts/run_native_tests.py) เพื่อปิดช่องว่างของรายการสถานะ `PARTIAL_PASS` กลุ่มหน้าเมนู, ครบ 16 สนาม, ครบ 4 ถ้วย และเสียงใน Scotland รวม **10 รายการ**: `R01`, `R08`, `T01`, `T02`, `T03`, `T07`, `T08`, `T09`, `T18`, `T21`

> ข้อสังเกตสำหรับ `T21` ในโหมด headless: มิกเซอร์ฝั่งโฮสต์ไม่เปิดอุปกรณ์เสียงจริง (`null`), ตัวทดสอบจับสัญญาณที่โมดูล `road.so` ส่งผ่าน `wrf_host_v2` (`set_track`, `set_engine`, `play_effect`) และเหตุการณ์จำลองใน `RaceSimulation::events` โดยตรง รวมถึงเสียงยางไถลเมื่อเบรก (`0x29`), เลี้ยว (`0x28`) และหยุด (`0x3e`)

## ชุดทดสอบและสคริปต์ที่สร้าง

1. **`front_full_headless`**: [verify_front_full_headless.c](evidence/2026-12-17-parity-expansion-1/verify_front_full_headless.c)
   - ทดสอบผ่าน ABI ของ `front.so` (`wrf_scene_v3` / `wrf_host_v2`) บน `save_tmp_root` แยกต่างหาก
   - **`T08` (`WRF_SCENE_FADE` / `WRF_SCENE_SPLIT`)**:
     - `FADE` ปล่อยจบเองครบ `LOGO0` + `LOGO1` ที่ `542` ticks → `WRF_SCENE_SPLIT`
     - `FADE` กดข้ามด้วย `Enter`, `Space`, `Escape` ทั้ง 3 ปุ่ม → `WRF_SCENE_SPLIT`
     - `SPLIT` ปล่อยจบเองและกดข้ามด้วย `Space` → `WRF_SCENE_BIGI`
   - **`T07` (`WRF_SCENE_BIGI`)**:
     - เริ่มเล่นแทร็ก `19` ตอน `enter`, ปล่อยจบเองครบ 7 ช่วง → `WRF_SCENE_START` (`fade_in_menu=0`) และหยุดแทร็ก `0` ตอน `leave`
     - กดข้ามด้วย `Enter`, `Space`, `Escape` ทั้ง 3 ปุ่ม → `WRF_SCENE_START` (`fade_in_menu=1`)
   - **`T09` (`WRF_SCENE_SETUP`)**:
     - ตั้งค่า Language → `FRENCH.LNG` (`cfg[66]=1`), Keyboard → `BE.KB` (`cfg[67]=1`), Sound Volume (`cfg[10]!=255`), Graphics toggle (`cfg[62]=0`) แล้วเลือก **Save** (`write_count=1`) → กลับ `WRF_SCENE_START`
     - เปิด `SETUP` ซ้ำโดยโหลดด้วย `FRENCH.LNG` + `BE.KB` จริง, เปลี่ยนค่าในหน่วยความจำแล้วเลือก **Cancel** (`write_count=0`) และตรวจ `memcmp` ว่า `SETUP.CFG` ยังคงเดิมครบ 68 ไบต์

2. **`courses_cups_audio_headless`**: [verify_16courses_cups_audio.cpp](evidence/2026-12-17-parity-expansion-1/verify_16courses_cups_audio.cpp)
   - ทดสอบผ่าน ABI ของ `road.so` และ `selection.so` ร่วมกับ `RaceSimulation`
   - **`R01 + R08 + T01` (`test_all_16_courses_road`)**:
     - วนครบทุกสนาม `course = 1..16` (`LEVEL00..LEVEL33`) ใน `WRF_SCENE_ROAD`: ตรวจเพลงประจำสนาม, ผ่าน fly-in/countdown, ขับเกิน 70 ticks → พักเกม `Escape` → `CONTINUE` → พักเกมอีก → `QUIT` (`WRF_SCENE_START`, `result_ready=0`)
     - รอบที่ 2 ทุกสนาม: ขับเกิน 70 ticks → พักเกม → `LOSE` (`finish_status=2`) → กดยืนยันส่ง `wrf_race_result_v2` ไป `WRF_SCENE_HISORT`
   - **`T02 + T03 + T18` (`test_all_4_cups_full_playthrough`)**:
     - วนเล่นต่อเนื่องครบทั้ง 4 ถ้วย (Rookie/Amateur/Pro-Am/Pro) × 4 สนาม (`CUP → DRIVER → NAME → PRERACE → 4 stages via HISORT → GOV`)
     - ตรวจเครดิต `{1, 2, 3, 3}`, ลำดับสนาม `cup*4 + stage + 1`, Stage 4 → `FINAL RANK` → `WINNER` → `CREDITS` (สำหรับ Pro) หรือ `START` (3 ถ้วยแรก)
     - ตรวจ `SETUP.CFG[0x39]` อัปเดตเป็น `0x01, 0x03, 0x07, 0x0F` และ `HISCORE.DAT` บันทึกเวลาผู้ชนะครบทั้ง 16 สนาม (`16000 + (c+1)*10`)
   - **`T21` (`test_t21_scotland_audio_events`)**:
     - Run A (driver 3 บน Scotland): ขับหลัง countdown (`30`, `31`) แล้วเบรก → ตรวจ `WRF_ROAD_SKID_BRAKE` (`0x29`) และปล่อยเบรก → `WRF_ROAD_SKID_STOP` (`0x3e`)
     - Run B (driver 3, ล้าง `h.effects` ก่อนเข้า, rocket-start window → boost เต็ม `top` → เลี้ยวซ้าย `80` ticks → Pause `Escape`): ตรวจ `WRF_ROAD_SKID_TURN` (`0x28`), `WRF_ROAD_SKID_STOP` (`0x3e`), เพลง Track `5` vol `64` เริ่มและหยุด `0`, `set_engine` pitch > 0 พร้อม throttle=1 และ pause throttle=0
     - ตรวจ `RaceSimulation` โดยตรงสำหรับเหตุการณ์ `weapon_pickup`, `weapon_use`, `ai_weapon_warn`, `jump_takeoff`, `jump_land`, `lap_advance` (รอบระหว่างแข่งและเข้าเส้นชัย)

3. **ตัวรันทดสอบรวม**: เพิ่ม `front_full_headless` และ `courses_cups_audio_headless` เข้าใน [run_native_tests.py](../scripts/run_native_tests.py) กลุ่ม `--fast` (รวม 7 ชุด)

## วิธีทำซ้ำและผลตรวจ

รันชุดทดสอบแบบเร็ว (headless + ปิดเสียง):

```sh
python3 -B scripts/run_native_tests.py --fast
```

ผลจาก `python3 -B scripts/run_native_tests.py --fast`:
- `cases_csv_check`: **PASS** (`0.00s`, verified 33 rows)
- `road_lifecycle_headless`: **PASS** (`24.44s`)
- `post_race_headless`: **PASS** (`0.76s`)
- `credits_rolling_headless`: **PASS** (`2.12s`)
- `road_hud_ai_rare_headless`: **PASS** (`23.45s`)
- `front_full_headless`: **PASS** (`0.34s`) — `T08`, `T07`, `T09` ผ่านครบ
- `courses_cups_audio_headless`: **PASS** (`21.44s`) — `R01+R08+T01`, `T02+T03+T18`, `T21` ผ่านครบ
- ตรวจ [SETUP.CFG](../build/native-game/data/SETUP/SETUP.CFG) หลักแล้ว: ปุ่มที่ผู้ใช้อัปเดต (`0x11=0x1e, 0x12=0x2c`) ไม่ถูกเขียนทับระหว่างการทดสอบ

## สถานะหลังปิดรอบ

- เลื่อนสถานะ `TEST_STATUS` จาก `PARTIAL_PASS` → `PASS` จำนวน **10 รายการ**: `R01`, `R08`, `T01`, `T02`, `T03`, `T07`, `T08`, `T09`, `T18`, `T21`
- ภาพรวมรายการฝั่ง Native (27 ข้อ): `PASS` **19/27**, `PARTIAL_PASS` **7/27** (`R02`–`R07`, `R09`), `UNTESTED` **0/27**, `UNSUPPORTED` **1/27** (`T22`)
