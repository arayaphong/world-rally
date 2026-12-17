# แปลงไฟล์ภาพเฉพาะของเกมที่เหลือทั้งหมด (LOGO.DAT, .COD, .MAW, .256/.OFF) เป็น Indexed PNG

14 ธันวาคม 2026 · สาขา `gameplay` · ฐาน `eae054c0`

## ปัญหาและขอบเขต

หลังจากแปลง `.RAW` และ `.PAR` เป็น `.png` แล้ว ในชุดติดตั้งเกม native ยังเหลือไฟล์กราฟิกในรูปแบบเฉพาะของเกมเดิมอีก 4 กลุ่ม ได้แก่:

1. `WorldRal/LOGO/LOGO.DAT` (ภาพโลโก้เปิดเกม 2 เฟรม)
2. ไฟล์ฟอนต์ ไอคอน แผนที่ย่อ และเอฟเฟกต์ `.COD` (9 ไฟล์)
3. คลังเฟรมภาพ `.MAW` (`CARS.MAW`, `HERO0A..7A.MAW`, `OBJS00.MAW`, `TEXT00.MAW`)
4. ชิ้นส่วนล้อและเครื่องยนต์ `.256` + `.OFF` (`TYRES`, `ENGINES`) รวมถึงตารางกล่องชน `TANG` ที่ฝังอยู่ในหัวเฟรมของ `OBJS00.MAW`

งานนี้แปลงไฟล์ภาพทั้งหมดที่เหลือให้เป็น **8-bit Indexed PNG (Color Type 3)** แยกตารางกล่องชนของ `OBJS00` ออกเป็นไฟล์ข้อความ `wrf/OBJS/OBJS00_contacts.txt` และลบตัวถอดรหัสกราฟิกรูปแบบเฉพาะทั้งหมดออกจากซอร์ส `src/`

## สิ่งที่แก้

### 1. ตัวแปลงใน Python และสคริปต์เตรียม/ติดตั้ง

- `scripts/indexed_png.py`: เพิ่ม `logo_dat_to_pngs`, `cod_to_png`, `maw_motion_frames`, `apply_car_details`, `maw_indexed_frames`, `maw_object_contacts_text`
- `scripts/package_front.py`: แทน `WorldRal/LOGO/LOGO.DAT` ด้วย `wrf/LOGO/LOGO0.png`, `wrf/LOGO/LOGO1.png` และแทน `.COD` ด้วย `FONT8X82.png`, `FON16X16.png`
- `scripts/package_selection.py`: แทน `.COD` ด้วย `FON16X16.png`, `FONT8X82.png`
- `scripts/package_road.py`: แทน `.MAW`, `.COD`, `.256`, `.OFF` ด้วยเฟรม PNG แยกไฟล์ (`wrf/DATA/CARS/{base,tyres0,tyres1,engine0..3}/{00..26}.png`, `wrf/DATA/HERO{0..7}/{00..26}.png`, `wrf/OBJS/OBJS00/{00..28}.png`, `wrf/TEXT/TEXT00/{00..19}.png`), สไปรต์แถบแนวตั้ง `.png` (`FONT*`, `SPD16X16`, `FNT32X32`, `DUST*`, `IMPACT1`, `LEVEL00.png`) และ `wrf/OBJS/OBJS00_contacts.txt`
- `scripts/prepare_native_resources.py`: แปลง `LOGO.DAT`, `.COD`, `.MAW`, `.256`/`.OFF` เป็น `.png` และ `OBJS00_contacts.txt` ขณะเตรียมทรัพยากร
- `scripts/install_native_game.py`: ขยาย `superseded_entrypoints` ให้ลบไฟล์เก่าใต้ทั้ง `wrf/` และ `WorldRal/` (ยกเว้นไฟล์เซฟ) พร้อมลบโฟลเดอร์ย่อยที่ว่างเมื่ออัปเกรดชุดติดตั้งทับ
- `scripts/verify_front_scores.py`: เปลี่ยนฟอนต์ที่ใช้ตรวจเป็น `FONT8X82.png` และ `FON16X16.png`

### 2. โค้ด C/C++ ใน `src/`

- `src/scenes/common/front_font.h` / `src/scenes/common/front_font.c`: ลบ `front_font_decode` และ `le32` เหลือเฉพาะ `front_text`
- `src/scenes/front/front.h` / `src/scenes/front/front.c`: ลบ `front_read`; เปลี่ยน `fonts()` ให้โหลดแถบฟอนต์ `.png` (`load_strip`) และเปลี่ยน `WRF_SCENE_FADE` ให้โหลด `wrf/LOGO/LOGO0.png` กับ `wrf/LOGO/LOGO1.png`
- `src/scenes/selection/selection.c`: เปลี่ยน `load_font` ให้ถอดรหัส `FON16X16.png` และ `FONT8X82.png` ผ่าน `indexed_png_decode`
- `src/scenes/road/road_assets.cpp`: ลบ `be16`, `le32`, `image_at`, `motion_frames`, `apply_body_details`, `indexed_frames`, `object_bounds`, `decode_cod` ออกทั้งหมด แล้วใช้ `load_frames`, `load_strip` และ `load_object_contacts` อ่านจาก `.png` และ `wrf/OBJS/OBJS00_contacts.txt` แทน

## วิธีทำซ้ำและผลที่ตรวจได้

1. เตรียมทรัพยากรและบิลด์ `build/native-game`:
   - `python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip <tmp_assets>`
   - `bash scripts/build_native_game.sh <tmp_assets> build/native-game`
   - ผล: ผ่าน; ใน `build/native-game/` มี `.png` ทั้งหมด **522 ไฟล์**, `.txt` **1 ไฟล์** (`wrf/OBJS/OBJS00_contacts.txt`) และไม่เหลือ `.RAW`, `.PAR`, `.COD`, `.MAW`, `.256`, `.OFF` หรือ `LOGO.DAT` แล้ว
2. ตรวจขอบเขต native/DOS (`python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"isolated_build_matches_install": true`, `"data_only_input_files": 540`, `"file_count": 545` [native-boundary.json](evidence/2026-12-14-convert-all-graphics-to-png/native-boundary.json)
3. ตรวจ High Scores (`python3 -B scripts/verify_front_scores.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"truncated_and_invalid_rows": "passed"` และแฮช `pages_sha256`, `frame40_index_sha256`, `frame40_dac_sha256` ตรงตามเดิมทุกไบต์ [front-scores.json](evidence/2026-12-14-convert-all-graphics-to-png/front-scores.json)
4. ตรวจรวมทั้งบิลด์แยกและเส้นทางเล่นจริง X11/ALSA (`/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-14-convert-all-graphics-to-png`):
   - ผล: ผ่าน (exit 0), `"pass": true` [report.json](evidence/2026-12-14-convert-all-graphics-to-png/routes/report.json)
   - `high-scores`: อ่าน `.png` 26 ครั้ง (ไฟล์กราฟิกเฉพาะ = 0), เมนู `start` / `returned-down` / `returned-up` มี `changed_vga6_pixels: 0`, ALSA รับ `106949` samples (`underruns: 0`, `dropped: 0`)
   - `scotland`: อ่าน `.png` 519 ครั้ง (ไฟล์กราฟิกเฉพาะ = 0), `prerace` มี `changed_vga6_pixels: 0`, `ready.png` มี `rgb_sha256` ตรงเดิม, เลี้ยวขวา/ซ้าย `{"1": 81, "-1": -68}`, `mixed_engine_ncc: 0.9847`, ALSA รับ `566813` samples (`underruns: 0`, `dropped: 0`), exit 0
   - เฟรม 320×200 ตัวอย่าง: [start.png](evidence/2026-12-14-convert-all-graphics-to-png/routes/start.png), [high-scores.png](evidence/2026-12-14-convert-all-graphics-to-png/routes/high-scores.png), [prerace.png](evidence/2026-12-14-convert-all-graphics-to-png/routes/prerace.png), [driving.png](evidence/2026-12-14-convert-all-graphics-to-png/routes/driving.png)
