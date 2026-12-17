# ยุบโฟลเดอร์ src/native/ ขึ้นมาอยู่ใต้ src/ โดยตรง

14 ธันวาคม 2026 · สาขา `gameplay` · ฐาน `f55afeaa`

## ปัญหาและขอบเขต

หลังจากลบซอร์สที่ไม่ใช่ชุดเล่นเกม native ปกติออกในคอมมิต `f55afeaa` ภายใต้ `src/` เหลือเพียง `src/native/` (`abi/`, `compat/`, `host/`, `scenes/`) และ `src/shared/` จึงย้ายโฟลเดอร์ย่อยทั้งหมดของ `src/native/` ขึ้นมาอยู่ใต้ `src/` โดยตรง และลบ `src/native/` ที่ว่างออก พร้อมอัปเดตสคริปต์บิลด์ สคริปต์ตรวจขอบเขต และ `README.md`

## สิ่งที่แก้

1. โครงสร้างโฟลเดอร์ใต้ `src/`:
   - ย้าย `src/native/abi` → `src/abi`
   - ย้าย `src/native/compat` → `src/compat`
   - ย้าย `src/native/host` → `src/host`
   - ย้าย `src/native/scenes` → `src/scenes`
   - ลบโฟลเดอร์ `src/native/` (เหลือ `abi/`, `compat/`, `host/`, `scenes/`, `shared/` รวม 35 ไฟล์)
2. สคริปต์บิลด์และตรวจขอบเขต:
   - `scripts/build_native_host.sh`: เปลี่ยนตัวแปรและพาธซอร์ส/include จาก `src/native` เป็น `src/` (`-I"$src/abi" -I"$src/shared"` และ `$src/host/*.cpp`)
   - `scripts/build_native_game.sh`: เปลี่ยนตัวแปร `native=$repo/src/native` เป็น `src=$repo/src` และปรับพาธ include/ซอร์สของ `scenes` กับ `shared`
   - `IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py`: ปรับจากการคัดลอก `("src/native", "src/shared")` เป็นคัดลอก `src` ทั้งโฟลเดอร์เมื่อบิลด์แยกตรวจสอบ
3. เอกสาร:
   - `README.md`: อัปเดตคำอธิบายผังซอร์สจาก `src/native/` เป็น `src/` (`abi/`, `host/`, `scenes/`, `compat/`, `shared/`)

## วิธีทำซ้ำและผลที่ตรวจได้

รันจากรากโปรเจกต์:

1. สกัดทรัพยากรและบิลด์ `build/native-game`:
   - `python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip <tmp_assets>`
   - `bash scripts/build_native_game.sh <tmp_assets> build/native-game`
   - ผล: ผ่าน
2. ตรวจขอบเขต native/DOS ด้วย `python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game`:
   - ผล: ผ่าน (exit 0), `"isolated_build_matches_install": true`, `"data_only_input_files": 99`, `"file_count": 104` (แฮช ELF ของ `rally`, `front.so`, `road.so`, `selection.so` ตรงกับก่อนย้ายโฟลเดอร์ทุกไบต์)
3. ตรวจ `front.so` High Scores ด้วย `python3 -B scripts/verify_front_scores.py build/native-game`:
   - ผล: ผ่าน (exit 0), `"truncated_and_invalid_rows": "passed"`
4. ตรวจผังและการอ้างอิงที่เหลือ:
   - `git grep -n "src/native" -- ':!IMPLEMENTATION_LOG'` ไม่พบการอ้างอิงค้าง
   - `ls -1 src` แสดง `abi`, `compat`, `host`, `scenes`, `shared` และ `find src -type f | wc -l` เท่ากับ `35`
