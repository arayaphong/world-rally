# ลบไฟล์และสคริปต์ที่ไม่ได้ใช้สำหรับบิลด์เกม native

14 ธันวาคม 2026 · สาขา `gameplay` · ฐาน `1006dace`

## ปัญหาและขอบเขต

เดิมภายใต้ `src/` มีไฟล์ทั้งหมด 51 ไฟล์ แต่บิลด์สำหรับเล่นเกม native ปกติ (`./run_native.py` และ `scripts/build_native_game.sh`) ใช้เพียงส่วนของตัวโฮสต์ native ฉาก `front`, `selection`, `road` และไฟล์ส่วนกลางใน `src/shared/` เท่านั้น ส่วนที่เหลือเป็นตัวรันจำลอง DOS (`src/runner/`), โมดูลทดสอบ loader (`probe.c`), ฉากทดสอบเปิดตรง (`opening.c`), ตัวอ่านจุดตรวจเก่า (`scotland_checkpoint.h`), ตัวสร้าง bundle ของ emulator (`tools/prepare-world-rally/`) และสคริปต์บิลด์/ทดสอบที่ผูกกับส่วนเหล่านั้น

ตามคำขอของผู้ใช้ ให้ลบไฟล์ที่ไม่ใช้สำหรับบิลด์และการเล่นเกม native ปกติออกจาก `src/` รวมถึงปรับหรือลบสคริปต์และเอกสารที่อ้างถึงให้สอดคล้อง โดยยังคง `tools/decomp/`, `tools/dosbox/` และ `run_dosbox.sh` ไว้

## สิ่งที่แก้

### 1. ย้ายโมดูลที่ยังใช้และลบไฟล์ที่ไม่ใช้

- ย้าย `tools/prepare-world-rally/disc.py` มาไว้ที่ `scripts/disc.py` เพื่อให้ `scripts/prepare_native_resources.py` ใช้สกัดไฟล์จากอิมเมจแผ่น `WRF.GOG` ได้ต่อ
- ลบซอร์สใน `src/` รวม 16 ไฟล์ (เหลือ 35 ไฟล์):
  - `src/runner/` ทั้งโฟลเดอร์ (13 ไฟล์: `dos.cpp`, `dos.h`, `frontend.cpp`, `frontend.h`, `main.cpp`, `mz.cpp`, `mz.h`, `protected_mode.cpp`, `protected_mode.h`, `real_mode.cpp`, `real_mode.h`, `sound_blaster.h`, `video_bios.h`)
  - `src/native/tests/probe.c` และโฟลเดอร์ `src/native/tests/`
  - `src/native/scenes/opening/opening.c` และโฟลเดอร์ `src/native/scenes/opening/`
  - `src/native/compat/scotland_checkpoint.h`
- ลบโฟลเดอร์ `tools/prepare-world-rally/`
- ลบสคริปต์บิลด์และตรวจทดสอบที่ผูกกับเป้าหมายที่ถูกลบ:
  - `scripts/build_runner.sh`
  - `scripts/build_native_runtime.sh`
  - `scripts/verify_native_module.py`
  - `scripts/verify_native_opening.py`
  - `scripts/build_prepare_bundle.sh`
  - `scripts/verify_prepare_bundle.py`

### 2. ปรับซอร์สตัวโฮสต์ native (`src/native/host/`)

- `src/native/host/native_main.cpp`: ลบ `#include "scotland_checkpoint.h"`, ลบตัวเลือก `--opening` และ `--scotland` ออกจาก `main()`, และปรับข้อความ Usage ให้เหลือ `rally [--version]` และ `rally --module INSTALL_ROOT MODULE_NAME`
- `src/native/host/module_loader.h` และ `src/native/host/module_loader.cpp`: ตัดพารามิเตอร์ `const wrf_state_v2* scotland = nullptr` ออกจาก `run_native_module()` ให้เริ่มเกมผ่าน `front` (`state.skip_setup = 1`) หรือโหลดโมดูลตรงผ่าน `--module` เท่านั้น

### 3. ปรับสคริปต์บิลด์ ติดตั้ง และตรวจซ้ำ

- `scripts/prepare_native_resources.py`: ลบ `sys.path.insert(... "tools/prepare-world-rally")` และ `import sys` โดยนำเข้า `DataTrack` จาก `scripts/disc.py` โดยตรง
- `scripts/build_native_game.sh`: เปลี่ยนเงื่อนไขตรวจโฟลเดอร์ติดตั้งเดิมจาก `modules/opening.so` เป็น `modules/front.so` และลบคำสั่งคอมไพล์ `modules/opening.so`
- `scripts/install_native_game.py`: ขยาย `superseded_entrypoints()` ให้ลบไฟล์ `.so` เก่าใต้ `modules/` ที่เคยบันทึกใน `manifest.json` แต่ไม่อยู่ในชุดใหม่ (ตรวจว่าเป็นไฟล์ปกติภายใต้ `modules/` ลงท้าย `.so` มีหัว `\x7fELF` และแฮช SHA-256 ตรงกับ manifest เดิม) เพื่อลบ `modules/opening.so` เก่าออกเมื่อบิลด์ทับ
- `scripts/verify_native_routes.py`: ย้าย `require`, `digest`, `inventory` มาไว้ในไฟล์โดยตรง (ตรวจ ELF ของ `rally`, `modules/front.so`, `modules/selection.so`, `modules/road.so`) และตัด `verify_scotland_checkpoints` ออก
- `scripts/verify_source_layout.py`: ปรับให้ตรวจเฉพาะชุด native (`build_native_game.sh`, `check_native_boundary.py`, `verify_front_scores.py`, `verify_native_routes.py`)
- `README.md`: ลบคำอธิบาย `--scotland STATE_FILE` และ `src/runner/` และปรับคำอธิบาย `src/` กับ `tools/`

## วิธีทำซ้ำและผลที่ตรวจได้

รันจากรากโปรเจกต์:

1. สกัดทรัพยากรและบิลด์ชุด native ลง `build/native-game`:
   - `python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip <tmp_assets>`
   - `bash scripts/build_native_game.sh <tmp_assets> build/native-game`
   - ผล: ผ่าน; `build/native-game/modules/` และ `build/native-game/manifest.json` เหลือเฉพาะ `front.so`, `road.so`, `selection.so` (`opening.so` เดิมถูกลบออกอัตโนมัติ)
2. ตรวจ CLI `./build/native-game/rally`:
   - `--version` คืน `rally 1` (exit 0)
   - `--opening` และ `--scotland foo` คืน Usage ใหม่ (exit 2)
3. ตรวจไวยากรณ์และการอิมพอร์ตสคริปต์ Python (`py_compile` และ `import verify_native_routes, verify_source_layout`) รวมถึงนับไฟล์ใน `src/`:
   - ผล: ผ่านทั้งหมด; เหลือไฟล์ใน `src/` ทั้งหมด 35 ไฟล์ และทุกไฟล์ถูกคอมไพล์หรือ `#include` โดย `scripts/build_native_game.sh`
4. ตรวจรวมทั้งบิลด์แยก ขอบเขต native/DOS, High Scores และเส้นทางเล่นเกมจริงบน X11/XWayland (`DISPLAY=:0`) และ ALSA ผ่าน Python ที่มี `numpy` และ `PIL`:
   - `/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-14-remove-non-native-sources`
   - ผล (exit 0):
     - `native-boundary.json`: `"isolated_build_matches_install": true`, `"data_only_input_files": 99`, `"file_count": 104`, ไม่มีสัญลักษณ์ฝั่ง DOS ใน `rally` และโมดูล `.so` ทั้ง 3 ตัว [native-boundary.json](evidence/2026-12-14-remove-non-native-sources/native-boundary.json)
     - `front-scores.json`: `"truncated_and_invalid_rows": "passed"`, `"reference_frame40_native_tick": 39` [front-scores.json](evidence/2026-12-14-remove-non-native-sources/front-scores.json)
     - `routes/report.json`: `"pass": true` [report.json](evidence/2026-12-14-remove-non-native-sources/routes/report.json)
       - เส้นทาง `high-scores`: 13 handoffs, เมนู `start` / `returned-down` / `returned-up` มี `changed_vga6_pixels: 0`, เพลง TRACK16 ตรง 22,222 samples, ALSA รับ `106979` samples (`underruns: 0`, `dropped: 0`)
       - เส้นทาง `scotland`: 15 handoffs, `prerace` มี `changed_vga6_pixels: 0`, เลี้ยวขวา/ซ้าย `lateral_change_by_direction: {"1": 81, "-1": -68}`, เสียงผสม `mixed_engine_ncc: 0.9813`, TRACK05 match 22 หน้าต่าง, ALSA รับ `566120` samples (`underruns: 0`, `dropped: 0`), ปิดเกมที่ exit 0
       - จับเฟรม 320×200 ไว้ 12 ภาพ เช่น [start.png](evidence/2026-12-14-remove-non-native-sources/routes/start.png), [high-scores.png](evidence/2026-12-14-remove-non-native-sources/routes/high-scores.png), [driving.png](evidence/2026-12-14-remove-non-native-sources/routes/driving.png)
