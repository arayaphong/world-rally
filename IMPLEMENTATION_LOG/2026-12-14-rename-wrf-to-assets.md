# เปลี่ยนโฟลเดอร์ทรัพยากรของเกม native จาก wrf/ เป็น assets/

14 ธันวาคม 2026 · สาขา `gameplay` · ฐาน `eae054c0`

## ปัญหาและขอบเขต

เดิมทรัพยากรฝั่งเกม native (รูปภาพ, เสียง, ฟอนต์, ข้อความ, ข้อมูลสนาม) ถูกติดตั้งไว้ใต้ `wrf/` ในชุดติดตั้ง เช่น `build/native-game/wrf/` ตามคำขอของผู้ใช้ ให้เปลี่ยนชื่อโฟลเดอร์เก็บทรัพยากรของชุด native ทั้งหมดเป็น `assets/` (เช่น `build/native-game/assets/`) โดยคงความเข้ากันได้ของตัวตรวจเสียง DOSBox (`scripts/verify_no_cd.py`) ไว้ทั้งสองพาธ

## สิ่งที่แก้

### 1. สคริปต์บิลด์ เตรียมทรัพยากร ติดตั้ง และตรวจซ้ำ

- `scripts/build_native_game.sh`: เปลี่ยน `"$game/wrf/START"` เป็น `"$game/assets/START"`
- `scripts/package_front.py`, `scripts/package_selection.py`, `scripts/package_road.py`, `scripts/prepare_native_resources.py`: เปลี่ยนพาธทรัพยากรจาก `wrf/...` เป็น `assets/...` ทั้งหมด
- `scripts/install_native_game.py`: เพิ่ม `"assets"` เข้าใน `rel.parts[0] in ("assets", "wrf", "WorldRal")` ของ `superseded_entrypoints` เพื่อลบไฟล์และโฟลเดอร์ `wrf/` เก่าออกอัตโนมัติเมื่อบิลด์ทับ `build/native-game/`
- `scripts/verify_front_scores.py`: เปลี่ยนพาธทรัพยากรทดสอบเป็น `assets/...`
- `scripts/verify_native_routes.py`: เปลี่ยน `root / "wrf/MUSIC/TRACK16.WAV"` เป็น `root / "assets/MUSIC/TRACK16.WAV"`
- `scripts/verify_no_cd.py`: เพิ่มตัวช่วย `_asset_file(root, relative)` สำหรับ `wave_reference()` และ `engine_sample()` ให้ค้นหาใน `assets/` ก่อนแล้วค่อย fallback ไป `wrf/` เพื่อให้ `runner_race_audio.verify_mix()` ใช้ได้ทั้งชุด native และ DOSBox
- `scripts/verify_source_layout.py`: อัปเดตข้อความ help ของ `native_assets` เป็น `with assets/ and WorldRal/`
- `IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py`: เปลี่ยนจาก `("wrf", "WorldRal")` เป็น `("assets", "WorldRal")`

### 2. ซอร์ส C/C++ ใน `src/`

- `src/host/native_mixer.cpp`: เปลี่ยน `"wrf/MUSIC"` → `"assets/MUSIC"` และ `"wrf/SPL"` → `"assets/SPL"`
- `src/scenes/front/front.c`, `front_bigi.c`, `front_scores.c`, `front_setup.c`: เปลี่ยนพาธ `"wrf/..."` ทั้งหมดเป็น `"assets/..."` (คงชื่อย่อ default ใน High Scores `"wrf"` ไว้ตามเดิม)
- `src/scenes/selection/selection.c`: เปลี่ยน `"wrf/GO/%s.png"`, `"wrf/DATA/FON16X16.png"`, `"wrf/DATA/FONT8X82.png"` เป็น `"assets/..."`
- `src/scenes/road/road_assets.cpp`: เปลี่ยนพาธ `"wrf/..."` ทั้ง 21 จุดเป็น `"assets/..."`

## วิธีทำซ้ำและผลที่ตรวจได้

1. เตรียมทรัพยากรและบิลด์ `build/native-game`:
   - `python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip <tmp_assets>`
   - `bash scripts/build_native_game.sh <tmp_assets> build/native-game`
   - ผล: ผ่าน; `build/native-game/wrf/` ถูกลบออกหมด และ `build/native-game/assets/` มีไฟล์ `.png` ครบ **522 ไฟล์**
   - `git grep -n "wrf/" src/ scripts/build_native_game.sh scripts/package_*.py scripts/prepare_native_resources.py scripts/verify_front_scores.py scripts/verify_native_routes.py IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py` ไม่พบการอ้างอิงค้าง
2. ตรวจขอบเขต native/DOS (`python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"isolated_build_matches_install": true`, `"data_only_input_files": 540`, `"file_count": 545` [native-boundary.json](evidence/2026-12-14-rename-wrf-to-assets/native-boundary.json)
3. ตรวจ High Scores (`python3 -B scripts/verify_front_scores.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"truncated_and_invalid_rows": "passed"` [front-scores.json](evidence/2026-12-14-rename-wrf-to-assets/front-scores.json)
4. ตรวจรวมทั้งบิลด์แยกและเส้นทางเล่นจริง X11/ALSA (`/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-14-rename-wrf-to-assets`):
   - ผล: ผ่าน (exit 0), `"pass": true` [report.json](evidence/2026-12-14-rename-wrf-to-assets/routes/report.json)
   - `high-scores`: อ่านจาก `assets/` 29 ครั้ง (`wrf/` = 0), เมนู `start` / `returned-down` / `returned-up` มี `changed_vga6_pixels: 0`, ALSA รับ `108570` samples (`underruns: 0`, `dropped: 0`)
   - `scotland`: อ่านจาก `assets/` 530 ครั้ง (`wrf/` = 0), `prerace` มี `changed_vga6_pixels: 0`, `ready.png` ตรงแฮชเดิม, เลี้ยวขวา/ซ้าย `{"1": 82, "-1": -69}`, `mixed_engine_ncc: 0.9779`, ALSA รับ `567872` samples (`underruns: 0`, `dropped: 0`), exit 0
   - เฟรม 320×200 ตัวอย่าง: [start.png](evidence/2026-12-14-rename-wrf-to-assets/routes/start.png), [high-scores.png](evidence/2026-12-14-rename-wrf-to-assets/routes/high-scores.png), [prerace.png](evidence/2026-12-14-rename-wrf-to-assets/routes/prerace.png), [driving.png](evidence/2026-12-14-rename-wrf-to-assets/routes/driving.png)
