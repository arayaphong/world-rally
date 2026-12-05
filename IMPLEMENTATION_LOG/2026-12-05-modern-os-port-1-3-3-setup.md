# 1.3.3 · SETUP.EXE สำหรับเส้นทางเปิดเกมอัตโนมัติ

**ผ่านจุดตรวจตามแผน** เมื่อ RALLY เรียก SETUP ด้วย DWORD ค่า 1 ที่ `A000:FA00+CBh` โปรแกรมที่บิลด์จาก C อ่านและเขียน `SETUP.CFG` แล้วให้ RALLY เรียก FADE ด้วยรหัสคืน 0 ผลเทียบผ่าน 10 กรณีใน runner และ 6 กรณีใน DOSBox [แผน 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ไฟล์ SETUP.EXE](../decomp/bin/SETUP.EXE) · [ซอร์ส C](../decomp/src/dos/setup.c)

| ไฟล์ | ขนาด | SHA-256 |
| --- | ---: | --- |
| SETUP ตัวอ้างอิงในชุดพร้อมเล่น | 444,149 | `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` |
| SETUP ที่บิลด์จาก C | 11,269 | `accfc53d6f1e037598166b0d216b9158be8500451ad8f6c6b3a625e68cc81fc7` |
| SETUP.CFG ของชุดพร้อมเล่น | 68 | `a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076` |

## การวิเคราะห์และการบิลด์

REA 6.10.1 ตอบ `target_unavailable` เมื่อเปิด MZ+LE โดยตรง จึงใช้ `load_le` และ `write_analysis_elf` ที่มีอยู่แมป object 1 พร้อม fixup ที่ฐาน `0x10000` แล้วให้ REA/Ghidra วิเคราะห์ ELF ชั่วคราว แฮช ELF อ้างอิงคือ `b4f65f9150193ee67b5f3f8be9a603965ddfb3217d63e1f77fcd9df0e5fce0ca` ขอ pseudo-C ที่จุดเริ่มโปรแกรมและรูทีนอ่าน เขียน และวัดจังหวะ VGA ได้ 4 จาก 5 จุด จุด `0x42AB1` ที่ REA ไม่ได้รายการ ตรวจด้วย assembly ใน object เดียวกัน พิกัดด้านล่างใช้ฐานของ ELF ตำแหน่งในไฟล์อ้างอิงคำนวณจาก `0x8C00 + (address - 0x10000)` [ผลถอดจาก REA](evidence/2026-12-05-setup-rebuild/config.rea.json) · [ตัวอ่าน LE](../decomp/tools/le_image.py) · [การแมป ELF](../decomp/tools/audit_le_procedures.py)

- ที่ `0x202AA` เช็ก VGA mode 13h ก่อนทำงาน ที่ `0x429ED` เปิด probe แบบอ่านเขียนด้วย INT 21h/3D02h แล้วเปิดอ่าน 3D00h เพื่ออ่านไม่เกิน `44h` ไบต์ทับบัฟเฟอร์ค่าเริ่มต้นที่ `0x10000` จึงใช้ค่าเริ่มต้นเติมท้ายไฟล์สั้น ตำแหน่ง `0x487DF` ตรวจไบต์แรกเป็น `0Bh` ถ้าเวอร์ชันผิดจะคืนรหัส 1 ก่อนเขียนไฟล์
- เส้นทางเปิดเกมบนโปรไฟล์ทดสอบใช้คีย์บอร์ด จึงล้างค่า joystick calibration ที่ `+13h` และ `+14h` ค่าที่มีอยู่ในฟิลด์อื่นคงตามไฟล์ ในกรณีไม่มีไฟล์ ตัวอ้างอิงเลือกค่า `+3Bh=1` บนเครื่องทดสอบทั้งสอง โปรแกรมใหม่ใช้ค่านี้เป็นค่าเริ่มต้น เลขนี้สัมพันธ์กับการวัดเวลาเขียน VGA ที่ `0x42885` และเกณฑ์ที่ `0x48942–0x48991` ส่วนการปรับโหมดตามหน่วยความจำอยู่ถัดไปที่ `0x48991` การตรวจรับนี้ครอบคลุมการตั้งค่าอัตโนมัติด้วยโปรไฟล์ฮาร์ดแวร์ทดสอบ การเปิดหน้าตั้งค่าแบบโต้ตอบและโปรไฟล์ฮาร์ดแวร์ DOS อื่นยังอยู่นอกผลตรวจ
- ที่ `0x42A52` เปิดสร้างหรือตัดไฟล์ด้วย INT 21h/3C00h, CX=20h แล้วเขียน 68 ไบต์และปิด RALLY อ่านสถานะเดิมเต็ม 219 ไบต์จาก VGA กลับได้ เพราะตัวที่บิลด์ใหม่ไม่ต้องเขียนทับบริเวณนั้น
- ใช้ GCC 16.2.1 `-m32 -march=i386 -Os -ffreestanding` และ Binutils 2.47 ลิงก์โปรแกรม 32 บิต ทำ LE object, สแตก และ fixup 11 รายการจาก ELF ที่บิลด์ ใช้ตัวโหลด PMODE/W ที่ตรวจแฮชแล้วจากส่วน MZ ยาว `0x2728` ของไฟล์ใดไฟล์หนึ่งในชุดเกม บิลด์โดยใช้ SETUP หรือ SPLIT เป็นแหล่งตัวโหลดได้เอาต์พุตตรงกันทุกไบต์ ส่วน LE ที่สร้างใหม่เริ่มที่ object offset 0 และมี image 517 ไบต์ เปิด image ที่แมปแล้วกลับเข้าตัววิเคราะห์ REA และตรวจ runtime fixup กับ runner [สคริปต์บิลด์](../decomp/tools/build_setup.py) · [การจัดวาง LE](evidence/2026-12-05-setup-rebuild/rebuilt-le.json) · [REA ของโปรแกรมที่บิลด์](evidence/2026-12-05-setup-rebuild/rebuilt.rea.json)

## จุดตรวจ

- **ผ่าน `run.sh --step 1.9`** เปรียบเทียบ 10 กรณี ได้แก่ไฟล์จากชุดเกม ไฟล์ที่เปลี่ยนค่า calibration และค่าอื่น ไฟล์มีข้อมูลต่อท้าย ไฟล์สั้น 16 และ 67 ไบต์ ไฟล์ว่าง ไฟล์หาย พาธเป็นไดเรกทอรี และเวอร์ชันผิด ตรวจลำดับเปิด อ่าน ตัดไฟล์ เขียน ปิด ไบต์ของไฟล์ผลลัพธ์ รหัสจบ และสถานะ VGA 219 ไบต์ กรณีเวอร์ชันผิดคืน SETUP 1 และ RALLY 12 โดยไม่เขียนและไม่เรียก FADE [รายงานและ trace สองชุด](evidence/2026-12-05-setup-rebuild/comparison.json)
- **ผ่าน DOSBox Staging 0.83.1** ทดสอบผ่าน RALLY กับไฟล์ปกติ ยาว สั้น ว่าง หาย และเวอร์ชันผิด ใน fixture นี้ปล่อยให้ RALLY หยุดที่การเรียก FADE ที่ยังไม่มีไฟล์ จึงได้ loader error 7 ในเส้นทางสำเร็จ และได้ 12 เมื่อเวอร์ชันผิด ผลลัพธ์และข้อความตรงกันทุกกรณี การทดลองเรียก SETUP ตัวอ้างอิงตรงจาก text mode พบ loader guard จึงใช้ RALLY เป็นทางเข้าชุดเทียบ ส่วนการเปิดเกมด้วย runner เก่าในสำเนาแรกติดคำสั่ง CLD ของ RALLY ที่บิลด์ใหม่ แก้โดยใช้ runner จากชุดเตรียมเกมปัจจุบัน [ผล DOSBox](evidence/2026-12-05-setup-rebuild/dosbox.json)
- **ทดสอบผลบิลด์ทั้งสามร่วมกัน** วาง RALLY, SETUP และ FADE ที่บิลด์จาก C ลงในสำเนาชุดเล่น แล้วรัน `run.sh --step 3.1` ผ่านถึงเมนู START โดยได้ RGB `9f7e9fa9` การตรวจรับ SETUP ใช้ผลการเขียนไฟล์ รหัส DOS และจุดส่งต่อเป็นหลักฐาน เพราะเส้นทางเปิดเกมอัตโนมัติไม่มีหน้าตั้งค่าที่ต้องจับเฟรม [trace เปิดถึง START](evidence/2026-12-05-setup-rebuild/all-three.trace)

## ทำซ้ำ

รันจากราก repository โดยมี ZIP ต้นทางอยู่ข้าง `prepare-world-rally.pyz`

```sh
work=$(mktemp -d)
python3 prepare-world-rally.pyz --output "$work/game"
python3 decomp/tools/build_setup.py "$work/game/WorldRal/LOGO/SPLIT.EXE" "$work/SETUP.EXE"
cmp "$work/SETUP.EXE" decomp/bin/SETUP.EXE
python3 decomp/tools/check_setup_game.py prepare-world-rally.pyz \
  "World_Rally_Fever_-_Born_on_the_Road_1996.zip" "$work/SETUP.EXE" "$work/comparison"
python3 decomp/tools/check_setup_dosbox.py \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  "$work/game" "$work/SETUP.EXE" "$work/dosbox.json"
```

เปิดทดสอบผ่านเกมโดยใช้สำเนาชุดพร้อมเล่น วางไฟล์ผลบิลด์ที่ `WorldRal/SETUP/SETUP.EXE` แล้วใช้ `./run.sh --step 1.9` เพื่อตรวจการส่งต่อไป FADE หรือ `./run.sh --step 3.1` เพื่อตรวจถึงหน้า START
