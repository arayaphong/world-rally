# ย้ายซอร์สตามผัง native

13 ธันวาคม 2026 · `detach-dos` · ฐานก่อนย้าย `6a2d6075`

ย้ายซอร์ส 34 ไฟล์ตามผังที่ตกลงไว้ โฮสต์อยู่ใน `src/native/host/` สัญญา C ABI และรหัสฉากอยู่ใน `src/native/abi/` และแต่ละโมดูลอยู่ใต้ `src/native/scenes/` แยกตัวแปลงไฟล์เกมเดิมไปที่ `src/native/compat/` และโพรบตัวโหลดไปที่ `src/native/tests/` ตัวส่งเสียง ALSA อยู่ใน `src/shared/` เพื่อให้ทั้งโฮสต์ native และตัวรันใน `src/runner/` ใช้ร่วมกัน [ผังพร้อมชื่อไฟล์](NATIVE_SOURCE_LAYOUT_PLAN.md)

เปลี่ยนพาธซอร์สและ header ในตัวบิลด์ทั้งสองชุด ตัวบิลด์ probe สคริปต์ที่ประกอบชุดซอร์สแยก ตัวตรวจภาพถนน และตัวตรวจ BOINK ที่คัดลอกซอร์ส emulator ไปคอมไพล์ ตัวตรวจภาพถนนที่เรียก `Course::load` โดยตรงใช้ชนิดโฮสต์ ABI รุ่น 2 เพื่อให้บิลด์กับ header ปัจจุบัน สคริปต์วิเคราะห์ภาพก่อนแก้และสคริปต์วัดจังหวะภาพรุ่น ABI 1 เป็นหลักฐานที่รันกับซอร์สรุ่นที่บันทึกไว้

## ตรวจซ้ำ

จากราก checkout ใช้ C11, C++17, Python 3.11 ขึ้นไปพร้อม Pillow และ NumPy, ไลบรารี X11 และ ALSA และ ZIP เกมต้นทางที่รองรับ วาง ZIP เกมไว้ใต้ `game/` อินพุตตัวบิลด์ native คือข้อมูลใต้ `wrf/` และ `WorldRal/` จากชุด native ที่เตรียมไว้

```sh
out=$(mktemp -d)
python3 -B scripts/verify_source_layout.py build/native-game "$out/results"
```

สคริปต์บิลด์ native, probe, ตัว emulator และ zipapp ในไดเรกทอรีชั่วคราว ติดตั้ง emulator จากสำเนา ZIP และ zipapp แล้วเทียบไบนารีที่ติดตั้งกับไบนารีจากตัวบิลด์ ทั้งสองต้องตรงกัน ตัวตรวจตรวจ native ABI, บิลด์ native จากต้นไม้แยก, เปิดฉากตัวอย่าง, เล่นเส้นทาง High Scores และ Scotland และเปิด emulator ด้วย `run.sh` จนถึงเมนู START รายงานและภาพอยู่ที่พาธอาร์กิวเมนต์ที่สอง

ตรวจจากชุดใช้งานใน checkout ได้ด้วย `./build/native-game/rally` และ `./run.sh` ตามลำดับ

## ผล

- บิลด์จากผังใหม่ได้ ELF ของ native ทั้งห้าไฟล์และไบนารี emulator ตรงกับชุดใช้งานเดิมทุกไบต์ การบิลด์ zipapp ด้วย Python ระบบได้ไฟล์ตรงกับชุดเดิม ตัวทดสอบติดตั้ง zipapp ที่บิลด์ใหม่และยืนยันว่าใช้ไบนารีตัวเดียวกับที่ได้จากสคริปต์บิลด์ emulator
- ตัวโหลด native ผ่าน 6 กรณี ฉากเปิดเทียบภาพครบ 64,000 พิกเซล เปิด High Scores ได้ ขับที่ Scotland แล้วกด Quit และปิดเกมได้ ตัวตรวจบิลด์ ELF ตรงกันจากชุดซอร์สที่มีเฉพาะ `src/native/` กับ `src/shared/` [ภาพขณะขับ](evidence/2026-12-13-native-source-layout/native-driving.png)
- `run.sh` ของชุด emulator ที่ติดตั้งใหม่ใช้ `runtime/rally` กับ `libx86emu` ในชุด เปิดถึงหน้า START และปิดหน้าต่างด้วยรหัส 0 ตัวตรวจที่ใช้ชุดข้อมูลใน checkout อ่าน `ROOTS.DIR` 22 ไบต์ [ภาพเมนู START](evidence/2026-12-13-native-source-layout/emulator-menu.png)
- ตัวตรวจพื้นถนน กล้อง และการส่งภาพผ่าน รวมทั้งตรวจ 592 มุมมองด้วย AddressSanitizer และ UndefinedBehaviorSanitizer ตัวตรวจตารางกำแพงอ้างอิงบันทึกที่ออฟเซ็ต `0x2a3d8` ของออบเจ็กต์ 1 และตัวตรวจ BOINK บิลด์จากสำเนา `src/runner/` กับ `src/shared/` ได้

[รายงานพร้อมแฮชและรายละเอียดการทดสอบ](evidence/2026-12-13-native-source-layout/report.json)
