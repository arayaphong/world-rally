# 1.3.3 · ปิดบัญชี SETUP.EXE

บิลด์ SETUP ใช้ C ควบคุมเมนูที่เข้าถึงได้ครบ 55 callback Calibrate แบบมีคำแนะนำเป็น callback เดียวในบัญชีที่เข้าถึงไม่ได้ผ่านเมนูของชุดเกมที่รองรับ งานรอบนี้ย้ายการรับทราบคำเตือนเสียง การเลือกภาษาและผังคีย์ และวงรอบตั้งปุ่มจอยหกช่องเป็น C ส่วนโพรบ Calibrate ยืนยันทั้งการคำนวณ threshold และการข้ามแถวที่ซ่อน [บันทึกตั้งต้น](2026-12-12-setup-config.md) · [บัญชี 56 callback และปลายทางที่ตรวจใน EXE](evidence/2026-12-12-setup-closure/menu-inventory.json)

| จุดเข้าเดิมใน LE object 1 | พฤติกรรมและหลักฐาน |
| --- | --- |
| `0x3381c` Sound Accept | C ตรวจอุปกรณ์และรอคีย์สามช่วงคือปล่อย กด และปล่อย คำเตือนใช้ตัวแสดงหนึ่งเฟรมที่ `0x3388a` ซึ่งคืนให้ C ที่ `0x33981` เมื่อรับทราบแล้ว Sound คงตัวเลือกเดิมไว้ให้แก้พอร์ตหรือยกเลิก โพรบผ่าน 33 คู่ รวมทางเตือน 26 คู่ [ซอร์สและหลักฐาน](2026-12-12-setup-sound-closure.md) |
| `0x367fd`, `0x37d5f` Language และ Keyboard Layout | C อัปเดต CFG โหลดทรัพยากรภาษา คืนสถานะเมนู และปรับคำต่อท้ายของสองแถวจากตารางเดิม การเปิดครั้งแรกเรียกการอัปเดตเดียวกันที่ `0x38ba0` โพรบผ่าน 7 คู่ ครบภาษาและผังคีย์ทั้งสองแบบ ทางไฟล์เกินขนาด และการอัปเดตตอนเปิด [ซอร์สและหลักฐาน](2026-12-12-setup-locale-closure.md) |
| `0x35a8f` ถึง `0x36192` เพิ่มครั้งละ `0x167` | ช่องตั้งปุ่มจอยทั้งหกใช้วงรอบ C เดียวเพื่อรอปล่อยปุ่ม รับตัวอย่าง สลับข้อความขณะรอ และจับคู่ชื่อปุ่มจากตารางของเกม ใช้บริการรอเฟรม DOS กับตัววาดที่มีอยู่ โพรบผ่าน 54 คู่ รวม analog, GrIP จำลอง และการคืนค่าหลังยกเลิก [ซอร์สและหลักฐาน](2026-12-12-setup-joystick-closure.md) |
| `0x3432f` Guided Calibrate | ตัวชี้ในแถว `0xa70` มี LE relocation เพียงรายการเดียวที่ `0xa7c` แถวเริ่มด้วยธง 0 และถูกตั้งเป็น 0 ทุกทางที่เปิด Controls หรือสลับจอย การคำนวณ threshold ที่ถูกเรียกขณะเตรียมและเปิดจอยทำงานด้วย C และมีโพรบทดสอบแยก [บัญชีตัวจัดการและสูตร](2026-12-12-setup-controls-platform.md) |

## หลักฐานการเข้าถึง Calibrate

อินพุตคือ `WorldRal/SETUP/SETUP.EXE` รุ่นเตรียม WAV SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` ใช้ `le_image.load_le` และ `audit_le_procedures.write_analysis_elf` แมป object 1 ที่ฐาน `0x10000` เพิ่มซิมโบล `controls_open=0x33f28`, `joystick_toggle=0x3411a`, `guided_calibrate=0x3432f`, `calibration_row=0xa70` และ `controls_table=0x9f0` ด้วย `objcopy --add-symbol` อิมเมจ ELF ที่ตรวจมี SHA-256 `f4b13daea8e938ea1359a91a767e196359c69c05cdb33e9006235d6281e44e71` และมีซิมโบล `menu_keys=0x32fae` จากการระบุจุดในลูปครั้งแรก เมื่อย้อนจาก CALL ที่ `0x32f7f` พบจุดเข้าตัวจัดการเมนูจริงที่ `0x32d4f` และตรวจซ้ำจากพิกัดนั้น

REA 6.10.1 และ Ghidra 12.2 ยืนยันการเลือกแถวด้วย bit 0 ในการเลื่อนขึ้น ลง และกด Enter ที่ `0x32dcd`, `0x32e5f`, `0x32ec7` ตามลำดับ คำสั่งปิดแถวเมื่อเปิด Controls อยู่ที่ `0x33ffc`, `0x34041`, `0x340ac` และเมื่อสลับจอยอยู่ที่ `0x34190`, `0x341c4`, `0x342cd`, `0x342fe` ผลหา xref ถึงตัวจัดการ Calibrate ใน Ghidra ว่าง ส่วน LE fixup ยืนยันตัวชี้ที่ใช้เรียกจากตาราง หลักฐาน REA รวม `ev_8148334dbed4a22277bea885ebb2fb688d0c767e0825478952d722c73b0f66c2` และผลตรวจจุดเข้าจริง `ev_6b930221ff90e77de59f00902ec2145a7b3ecfc943111ce0b8ca500ba1d13180` [หลักฐาน REA](evidence/2026-12-12-setup-closure/calibrate.rea.json) · [objdump](evidence/2026-12-12-setup-closure/calibrate-reference.asm)

ตัวตรวจ Controls เรียกตัวรับอินพุตที่ CALL จริงของบิลด์แต่ละฝั่ง หลังสลับสถานะอุปกรณ์หกแบบ Down จากแถว 3 ไป 5, Up จากแถว 5 ไป 3 และ Enter เมื่อโพรบตั้งตำแหน่งที่แถว 4 ตรง ๆ คืนโดยยังอยู่แถว 4 และยังไม่มีสัญญาณว่า callback ทำงาน การทดสอบควบคุมตั้งธง selectable เฉพาะสำเนาโพรบแล้วกด Enter เพื่อยืนยันว่าเครื่องหมายปลายทางทำงาน ผลรวมตรงกัน 56 ระเบียน ครอบคลุมสถานะเมนู การคืนค่า ผังปุ่ม threshold และการข้ามแถวซ่อน [รายงาน Controls](evidence/2026-12-12-setup-closure/controls.json)

## ทำซ้ำและตรวจผล

ใช้ ZIP ต้นฉบับกับ `prepare-world-rally.pyz` ใน checkout, GCC 16.2.1, Binutils 2.47, Python พร้อม Pillow, FFmpeg/FFprobe และ DOSBox Staging 0.83.1 (8888e) การเทียบเมนูใช้ X11/XWayland สำหรับส่งคีย์และจับ AVI ใน DOSBox ทีละชุด `--joystick` เพิ่มจอยแอนะล็อกจำลองที่ต้องเปิด `/dev/uinput` และอ่าน event device ได้ การทดสอบ GrIP ป้อนสถานะไดรเวอร์ในโพรบ [สคริปต์รวม](../tools/decomp/tools/run_setup_menu_checks.sh)

```sh
tools/decomp/tools/run_setup_menu_checks.sh \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/setup-closure-repeat --joystick
```

บิลด์แยกจากอินพุตเดียวกันสองรอบได้ `rebuilt/SETUP.EXE` และ `repeat/SETUP.EXE` ตรงกันทุกไบต์ SHA-256 `ec3eba854e0d7d11af1fc9f53f411efa80d671daf6d08b863d6f0834dfce4df9` ตรวจไบต์จุดกระโดดและปลายทาง C เพิ่มในบัญชี callback รันบัญชี 1.4.1 เทียบ SHA-256 ของ EXE ทั้ง 10 รายการจากการบิลด์สองรอบ [ภาพรวมไบนารีและไบต์แพตช์](evidence/2026-12-12-setup-closure/patch.json) · [รายงานบิลด์รวม](evidence/2026-12-12-setup-closure/build-audit.json)

ชุดตรวจรายรูทีนยืนยันขนาดและผลของ CFG รวม 6 คู่ ทรัพยากรภาษา 11 คู่ ตัวเลือก Sound 47 ค่า และ Define Keyboard 9 ระเบียน ใช้ผลจาก EXE แฮชเดียวกับที่ตรวจเมนู [CFG อัตโนมัติ](evidence/2026-12-12-setup-closure/automatic.json) · [ทรัพยากร](evidence/2026-12-12-setup-closure/resources.json) · [ตัวเลือก Sound](evidence/2026-12-12-setup-closure/sound-choices.json) · [Define Keyboard](evidence/2026-12-12-setup-closure/keyboard.json)

เมนู 9 เส้นทางได้ภาพ VGA 320×200 ตรงทุกพิกเซล 93 จุด SETUP คืน DOS 0 และส่งสถานะ 219 ไบต์ตรงกันก่อนกลับ START เส้นทางใหม่เลือก Sound Blaster ที่พอร์ต `230h` จากค่าปกติ `220h` เพื่อให้ DOSBox แสดงคำเตือน กด Space รับทราบ กด Escape คืนค่าพอร์ต แล้วบันทึก CFG ตรงกับอ้างอิงทั้ง 68 ไบต์ ผลของเส้นทางเดิมเทียบกับ AVI ของไฟล์อ้างอิงที่บันทึกด้วย DOSBox ไบนารีและค่าตั้งเดียวกัน [ผลรวมเมนู](evidence/2026-12-12-setup-closure/menu-summary.json) · [ผลเทียบคำเตือน](evidence/2026-12-12-setup-closure/gui/audio-warning/comparison.json)

![เฟรม VGA 320×200 ของคำเตือนพอร์ตเสียงก่อนกดรับทราบ](evidence/2026-12-12-setup-closure/gui/audio-warning/warning.png)
