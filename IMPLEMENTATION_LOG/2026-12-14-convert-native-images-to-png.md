# แปลงไฟล์ภาพ .RAW และ .PAR ของชุด native เป็น Indexed PNG และย้าย src/shared/ ออก

14 ธันวาคม 2026 · สาขา `gameplay` · ฐาน `eae054c0`

## ปัญหาและขอบเขต

1. เดิมชุด native ยังอ่านภาพพื้นหลัง เลเยอร์ และเท็กซ์เจอร์ในรูปแบบ `.RAW` (`mhwanh`) และ `.PAR` (RLE skip-runs) ผ่าน `src/shared/indexed_media.c`
2. ไฟล์ใน `src/shared/` ไม่ได้ถูกแชร์ข้าม `native` และ `runner` อีกต่อไป (`audio_output.*` ใช้เฉพาะ `src/host/` ส่วน `indexed_media.*` ใช้เฉพาะฝั่ง `tools/decomp/`)

งานนี้จึงแปลงทรัพยากร `.RAW` และ `.PAR` ทั้งหมด (57 ไฟล์) เป็น **8-bit Indexed PNG (Color Type 3)** ที่คงตารางสี `PLTE` 256 สีครบทุกไบต์ (และเพิ่ม `tRNS` index 0 โปร่งใสสำหรับ `.PAR` ซึ่งตรวจแล้วว่าไม่ใช้สี index 0 ในพิกเซลจริง) ถอดรหัสด้วย `libpng` ใน `src/scenes/common/indexed_png.c` และย้ายไฟล์ออกจาก `src/shared/` จนลบ `src/shared/` ออกได้หมด

## สิ่งที่แก้

### 1. ย้ายไฟล์ใน `src/shared/` และลบโฟลเดอร์ `src/shared/`

- ย้าย `src/shared/audio_output.cpp` และ `src/shared/audio_output.h` ไปที่ `src/host/` และปรับ `scripts/build_native_host.sh`
- ย้าย `src/shared/indexed_media.c` และ `src/shared/indexed_media.h` ไปที่ `tools/decomp/src/shared/` พร้อมอัปเดตพาธใน `tools/decomp/src/dos/boink_video.c`, `tools/decomp/tests/indexed_media_probe.c`, `tools/decomp/tools/build_boink_c.py` และ `tools/decomp/tools/check_indexed_media.py`
- ลบโฟลเดอร์ `src/shared/`

### 2. ตัวแปลง Indexed PNG ใน Python และขั้นตอนเตรียม/ติดตั้งทรัพยากร

- สร้าง `scripts/indexed_png.py` ด้วย standard library (`struct`, `zlib`) สำหรับ `encode_indexed_png`, `raw_to_png`, `par_to_png` และ `zero_png_pixels`
- ปรับ `scripts/package_front.py` (`PAR_PALETTES` จับคู่ `INTROP1/2` กับ `INTROP3.RAW` และไฟล์ `BIGI` อื่นกับ `INTROBCK.RAW`), `scripts/package_selection.py` และ `scripts/package_road.py` ให้ระบุนามสกุล `.png`
- ปรับ `scripts/prepare_native_resources.py` ให้แปลง `.RAW` และ `.PAR` จากแผ่น `WRF.bin` เป็น `.png` ทันทีขณะเตรียมทรัพยากร
- ปรับ `scripts/install_native_game.py` (`superseded_entrypoints`) ให้ลบไฟล์ `.RAW`/`.PAR` เก่าใต้ `wrf/` ที่เคยอยู่ใน `manifest.json` เดิมเมื่ออัปเกรดชุดติดตั้งทับ
- ปรับ `scripts/verify_front_scores.py` ให้ใช้ `FLG_TILE.png`, `PORT16.png` และ `zero_png_pixels`

### 3. ตัวถอด PNG (`libpng`) และโค้ดฉาก native

- สร้าง `src/scenes/common/indexed_png.h` และ `src/scenes/common/indexed_png.c` ถอด 8-bit Indexed PNG จากหน่วยความจำผ่าน `libpng`
- ปรับ `scripts/build_native_game.sh` ให้คอมไพล์ `indexed_png.c` และลิงก์ `-lpng` กับ `front.so`, `selection.so` และ `road.so`
- ปรับ `src/scenes/front/` (`front.h`, `front.c`, `front_bigi.c`, `front_scores.c`, `front_setup.c`) ให้โหลดและปลดปล่อย `struct indexed_png` (`SPLIT.png`, `BG_LOGO.png`, `SETUP4.png`, `FLG_TILE.png`, `PORT16.png` และไฟล์ `BIGI/*.png` ทั้งหมด)
- ปรับ `src/scenes/selection/selection.c` ให้โหลด `wrf/GO/*.png` ผ่าน `indexed_png_decode`
- ปรับ `src/scenes/road/` (`road.h`, `road_assets.cpp`, `road_render.cpp`) ให้โหลด `BLOX00.png`, `SKY00AP1.png`, `SKY00AP2.png` และตัด `sky_header` ออกโดยใช้ `wrap(-back_x, int(back.w))` แทน
- อัปเดต `README.md` เพิ่ม `libpng` ในรายการแพ็กเกจพัฒนา และลบ `shared/` ออกจากผัง `src/`

## วิธีทำซ้ำและผลที่ตรวจได้

1. เตรียมทรัพยากร PNG และบิลด์ `build/native-game`:
   - `python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip <tmp_assets>`
   - `bash scripts/build_native_game.sh <tmp_assets> build/native-game`
   - ผล: ผ่าน; `build/native-game/wrf/` เหลือ `.png` ทั้งหมด **57 ไฟล์** และ `.RAW`/`.PAR` **0 ไฟล์**
2. ตรวจ `src/shared/` และ `tools/decomp/`:
   - `test ! -e src/shared` และ `git grep -n "src/shared\|indexed_media" src/ scripts/` ไม่พบการอ้างอิงค้าง
   - `gcc -std=c17 -O2 -Wall -Wextra -Werror tools/decomp/tests/indexed_media_probe.c tools/decomp/src/shared/indexed_media.c -o /tmp/indexed_media_probe` ผ่านโดยไม่มี warning
3. ตรวจขอบเขต native/DOS (`python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"isolated_build_matches_install": true`, `"data_only_input_files": 99`, `"file_count": 104`, โมดูลทั้ง 3 ตัวลิงก์ `libpng16.so.16` [native-boundary.json](evidence/2026-12-14-convert-native-images-to-png/native-boundary.json)
4. ตรวจ High Scores (`python3 -B scripts/verify_front_scores.py build/native-game`):
   - ผล: ผ่าน (exit 0), `"truncated_and_invalid_rows": "passed"` และแฮช `pages_sha256`, `frame40_index_sha256`, `frame40_dac_sha256` ตรงตามเดิมทุกไบต์ [front-scores.json](evidence/2026-12-14-convert-native-images-to-png/front-scores.json)
5. ตรวจรวมทั้งบิลด์แยกและเส้นทางเล่นจริง X11/ALSA (`/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-14-convert-native-images-to-png`):
   - ผล: ผ่าน (exit 0), `"pass": true` [report.json](evidence/2026-12-14-convert-native-images-to-png/routes/report.json)
   - `high-scores`: อ่าน `.png` 22 ครั้ง (`.raw`/`.par` = 0), เมนู `start` / `returned-down` / `returned-up` มี `changed_vga6_pixels: 0` (แฮช `rgb_sha256` ตรงเดิมทุกไบต์), ALSA รับ `106944` samples (`underruns: 0`, `dropped: 0`)
   - `scotland`: อ่าน `.png` 54 ครั้ง (`.raw`/`.par` = 0), `prerace` มี `changed_vga6_pixels: 0`, `ready.png` และ `driving.png` มี `rgb_sha256` ตรงเดิมทุกไบต์, `mixed_engine_ncc: 0.9805`, ALSA รับ `566434` samples (`underruns: 0`, `dropped: 0`), exit 0
   - เฟรม 320×200 ตัวอย่าง: [start.png](evidence/2026-12-14-convert-native-images-to-png/routes/start.png), [high-scores.png](evidence/2026-12-14-convert-native-images-to-png/routes/high-scores.png), [prerace.png](evidence/2026-12-14-convert-native-images-to-png/routes/prerace.png), [driving.png](evidence/2026-12-14-convert-native-images-to-png/routes/driving.png)
