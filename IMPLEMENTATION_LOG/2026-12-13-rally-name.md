# เปิดชุด native ผ่าน rally โดยตรง

13 ธันวาคม 2026 · `detach-dos` · Linux x86-64 · XWayland

เปลี่ยนชื่อตัวรันเป็น `rally` ในซอร์ส สคริปต์ คู่มือ และชื่ออ้างอิงของบันทึกทดสอบ แพ็กชุด native ให้มีไบนารีและโมดูลโดยตรง เมื่อเรียก `rally` จากไดเรกทอรีใดก็ตาม โปรแกรมอ่านตำแหน่ง executable จาก `/proc/self/exe` แล้วหา `modules/`, `wrf/` และ `WorldRal/` สัมพัทธ์กับโฟลเดอร์นั้น พารามิเตอร์ `--opening` เปิดฉากตัวอย่าง `--scotland STATE_FILE` เปิดสนามจากไฟล์สถานะ 219 ไบต์ และ `--module ROOT NAME` ใช้ตรวจโมดูลจากตำแหน่งที่กำหนด [จุดเริ่มโปรแกรม](../src/native/host/native_main.cpp) · [คำสั่งบิลด์](../scripts/build_native_game.sh)

ตัวอัปเดตชุดติดตั้งดู manifest เดิมเพื่อลบไฟล์เปิดเกมที่ถูกแทนที่ เฉพาะไฟล์ executable หรือ shell script ชั้นบนที่ยังมี SHA-256 ตรงกับ manifest เดิม ไฟล์ตั้งค่าและคะแนนที่มีอยู่ใช้ต่อได้ สร้าง `prepare-world-rally.pyz` ใหม่ด้วยชื่อ `runtime/rally` สำหรับตัวรันฝั่ง DOS compatibility สคริปต์ `run.sh` ยังใช้กับชุดนั้น และไฟล์ตั้งค่า DOSBox เก็บไว้ตามเดิม [ตัวติดตั้ง native](../scripts/install_native_game.py) · [ตัวสร้างชุด DOS compatibility](../tools/prepare-world-rally/build_bundle.py)

## ตรวจซ้ำ

จากรากโครงการ ใช้ชุดข้อมูลเกมที่เตรียมไว้และ Python พร้อม Pillow และ NumPy สำหรับทดสอบหน้าต่างและเสียง

```sh
assets=build/native-dos-boundary/fresh.kRjawX/resources
bash scripts/build_native_game.sh "$assets" build/native-game
./build/native-game/rally --version
python3 scripts/verify_native_opening.py "$assets" build/native-game build/rally-rename/opening
python3 scripts/verify_native_routes.py build/native-game build/rally-rename/routes
bash scripts/build_native_runtime.sh build/rally-rename/probe
python3 scripts/verify_native_module.py build/rally-rename/probe
PYTHONPATH=scripts python3 tools/prepare-world-rally/build_bundle.py .
```

ตัวตรวจย้ายชุดติดตั้งไปยังพาธที่มีช่องว่างและเปิดไบนารีจาก working directory อื่น ผ่าน High Scores → Esc และ Scotland → ขับ → Quit ครบ 15 จุดส่งสถานะ รวมถึงการเปิด Scotland โดยตรง ฉากเปิดตรงครบ 64,000 พิกเซลทั้งทางกด Esc และกดปิดหน้าต่าง ตัวตรวจโหลดโมดูลผ่าน 6 กรณี ตรวจชุด DOS compatibility โดยเตรียมจากสำเนา ZIP และ `.pyz` แล้วเรียก `run.sh --version` ได้ `rally 1` และ `run.sh --step 1.2` อ่าน `ROOTS.DIR` ครบ 22 ไบต์ [ผลและแฮช](evidence/2026-12-13-rally-name/report.json)

![Scotland เปิดผ่าน rally โดยตรง](evidence/2026-12-13-rally-name/driving.png)

ยืนยันตามขอบเขตที่ตกลงเพิ่มว่า `run.sh` เป็นตัวเปิดเส้นทาง emulator ในชุดที่เตรียมด้วย `.pyz` และใน checkout ที่มีข้อมูลเกมพร้อม ทดสอบเปิด `run.sh` โดยตรงจากชุดติดตั้ง ตรวจจาก `/proc` ว่าโปรเซสคือ `runtime/rally --play WorldRal/RALLY.EXE` และโหลด `libx86emu` จากชุดนั้น จากนั้นตรวจพื้นหลังหน้า START จาก X11 และปิดหน้าต่างได้ด้วยรหัสออก 0 ชื่อ `rally` ใช้ทั้งสองเส้นทาง รวมถึงใน `.pyz` และชื่ออ้างอิงในหลักฐานที่บีบอัด [ผลตรวจตัวเรียก](evidence/2026-12-13-rally-name/report.json)
