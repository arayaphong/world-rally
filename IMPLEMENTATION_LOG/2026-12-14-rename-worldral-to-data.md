# เปลี่ยนโฟลเดอร์ไฟล์ข้อมูลและค่าตั้งค่าเกม native จาก WorldRal/ เป็น data/

14 ธันวาคม 2026 · สาขา `gameplay` · ฐาน `eae054c0`

## ปัญหาและขอบเขต

เดิมไฟล์ตั้งค่าและไฟล์เซฟฝั่งเกม native (`SETUP/SETUP.CFG` และ `HISCORE/HISCORE.DAT`) ยังถูกเก็บไว้ใต้ `WorldRal/` ในชุดติดตั้ง เช่น `build/native-game/WorldRal/` ตามคำขอของผู้ใช้ ให้เปลี่ยนชื่อโฟลเดอร์นี้เป็น `data/` (`build/native-game/data/SETUP/SETUP.CFG` และ `build/native-game/data/HISCORE/HISCORE.DAT`) โดยคงการอ่านไฟล์ต้นทางชื่อ `WorldRal/...` จาก ZIP ต้นฉบับไว้ใน `scripts/prepare_native_resources.py`

## สิ่งที่แก้

### 1. สคริปต์เตรียม ติดตั้ง และตรวจซ้ำ

- `scripts/package_front.py` และ `scripts/package_selection.py`: เปลี่ยน `"WorldRal/SETUP/SETUP.CFG"` และ `"WorldRal/HISCORE/HISCORE.DAT"` เป็น `"data/..."`
- `scripts/prepare_native_resources.py`: เปลี่ยนปลายทาง `INSTALL_ASSETS` และ `OPTIONAL_ASSETS` เป็น `data/...` โดย map จากสมาชิกใน ZIP `WorldRal/...` (และคงการเปิด `WorldRal/WRF.GOG`, `WorldRal/WRF.DAT`, `WorldRal/LOGO/LOGO.DAT` จาก ZIP ไว้ตามเดิม)
- `scripts/install_native_game.py`: เปลี่ยน `SAVES` เป็น `data/...`, เพิ่ม `LEGACY_SAVES` เพื่อย้ายไฟล์เซฟจาก `WorldRal/` ไป `data/` อัตโนมัติเมื่ออัปเกรดชุดติดตั้งเดิม และล้างโฟลเดอร์ `WorldRal/` ที่ว่างออก
- `scripts/verify_front_scores.py`, `scripts/verify_native_routes.py`, `scripts/verify_source_layout.py` และ `IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py`: เปลี่ยนพาธตรวจสอบจาก `WorldRal/` เป็น `data/`

### 2. ซอร์ส C/C++ ใน `src/`

- `src/host/module_services.cpp`: เปลี่ยน whitelist ของ `NativeServices::write` เป็น `"data/SETUP/SETUP.CFG"` และ `"data/HISCORE/HISCORE.DAT"`
- `src/scenes/front/front.c`, `front_scores.c`, `front_setup.c`, `src/scenes/selection/selection.c`, `src/scenes/road/road_assets.cpp`: เปลี่ยนพาธอ่าน/เขียนไฟล์ตั้งค่าและคะแนนเป็น `"data/SETUP/SETUP.CFG"` และ `"data/HISCORE/HISCORE.DAT"`

## วิธีทำซ้ำและผลที่ตรวจได้

1. เตรียมทรัพยากรและบิลด์ `build/native-game`:
   - `python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip <tmp_assets>`
   - `bash scripts/build_native_game.sh <tmp_assets> build/native-game`
   - ผล: ผ่าน; `build/native-game/WorldRal/` ถูกลบออกหมด เหลือ `build/native-game/data/SETUP/SETUP.CFG` และ `build/native-game/data/HISCORE/HISCORE.DAT`
   - `git grep -n "WorldRal" src/ scripts/package_*.py scripts/verify_front_scores.py scripts/verify_native_routes.py IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py` ไม่พบการอ้างอิงค้าง
2. ตรวจขอบเขต native/DOS (`python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"isolated_build_matches_install": true`, `"data_only_input_files": 540`, `"file_count": 545` [native-boundary.json](evidence/2026-12-14-rename-worldral-to-data/native-boundary.json)
3. ตรวจ High Scores (`python3 -B scripts/verify_front_scores.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"truncated_and_invalid_rows": "passed"` [front-scores.json](evidence/2026-12-14-rename-worldral-to-data/front-scores.json)
4. ตรวจรวมทั้งบิลด์แยกและเส้นทางเล่นจริง X11/ALSA (`/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-14-rename-worldral-to-data`):
   - ผล: ผ่าน (exit 0), `"pass": true` [report.json](evidence/2026-12-14-rename-worldral-to-data/routes/report.json)
   - `high-scores`: อ่าน `data/` 2 ครั้ง (`WorldRal/` = 0), เมนู `start` / `returned-down` / `returned-up` มี `changed_vga6_pixels: 0`, ALSA รับ `106663` samples (`underruns: 0`, `dropped: 0`)
   - `scotland`: อ่าน `data/` 1 ครั้ง (`WorldRal/` = 0), `prerace` มี `changed_vga6_pixels: 0`, `ready.png` ตรงแฮชเดิม, เลี้ยวขวา/ซ้าย `{"1": 82, "-1": -69}`, `mixed_engine_ncc: 0.9858`, ALSA รับ `566933` samples (`underruns: 0`, `dropped: 0`), exit 0
   - เฟรม 320×200 ตัวอย่าง: [start.png](evidence/2026-12-14-rename-worldral-to-data/routes/start.png), [high-scores.png](evidence/2026-12-14-rename-worldral-to-data/routes/high-scores.png), [prerace.png](evidence/2026-12-14-rename-worldral-to-data/routes/prerace.png), [driving.png](evidence/2026-12-14-rename-worldral-to-data/routes/driving.png)
