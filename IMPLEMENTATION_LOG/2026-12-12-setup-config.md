# 1.3.3 · ค่าตั้ง ภาษา และอุปกรณ์ของ SETUP.EXE

SETUP ใช้ C อ่านและบันทึก `SETUP.CFG` โหลดข้อความและชื่อปุ่มจากไฟล์ภาษาที่เลือก ตรวจอุปกรณ์เสียง และจัดการสถานะ Controls รวมถึงการคำนวณ threshold ของจอยสติ๊กและตารางอินพุตที่ส่งให้ RALLY งานต่อจากตัววาดและตัวรับคีย์ของ 1.3.3 [ตัววาดและตัวรับคีย์](2026-12-11-setup-menu-c.md) · [ผล Graphics, Sound และ Define Keyboard รอบก่อน](2026-12-11-setup-options-c.md)

## อินพุตและหลักฐาน REA

ใช้ `WorldRal/SETUP/SETUP.EXE` จากชุดเกมหลังเตรียม WAV ขนาด 444,149 ไบต์ SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` ใช้ `le_image.load_le` กับ `audit_le_procedures.write_analysis_elf` เพื่อแมป LE object 1 เป็น ELF i386 ที่ฐาน `0x10000` เพิ่มซิมโบล `cfg_load`, `cfg_save`, `read_language` และ `read_key_names` ที่ .text offsets `0x329ed`, `0x32a52`, `0x36838` และ `0x37d9a` ด้วย `objcopy --add-symbol` ELF ที่ใช้ตรวจมี SHA-256 `317e211f5fb9bbe5da7e9416dd2b009b6cabbf7acbeb5028e6d5e1f9d4ebf7e2` ผล REA 6.10.1 กับ Ghidra 12.2 คือ `ev_d5226512187eaf99477be54fb33a8dd0c7df9899ba27e8a0c7a185720855ed7a` ใช้ objdump ตรวจ branch, แฟล็ก และค่าใน operand ที่ decompiler จับได้ไม่ครบ [REA](evidence/2026-12-12-setup-config/io.rea.json) · [Assembly อ้างอิง](evidence/2026-12-12-setup-config/reference.asm)

| LE object offset | ข้อตกลงที่ใช้ย้ายเป็น C |
| --- | --- |
| `0x329ed` เรียกจาก `0x387da` | เปลี่ยนไปไดเรกทอรีโปรแกรมจาก pointer `0xff64` ตรวจการเปิด CFG แบบ read/write ด้วย DOS `3D02h` ที่ `0x1053b` ตั้งค่าที่ `0xff6c` เมื่อเปิดไม่ได้ อ่านสูงสุด 68 ไบต์ทับบล็อกค่าเริ่มต้นที่ object offset 0 แล้วปิดไฟล์ การอ่านไฟล์สั้นจึงคงส่วนท้ายของบล็อกเดิมไว้ เปลี่ยนกลับไปยังพาธทรัพยากรที่ `0xff68` เมื่อโหมดที่ `0x32116` ต่างจาก 1 |
| `0x32a52` เรียกจาก `0x38b4e` และ Save | สร้างหรือตัดไฟล์ที่พาธ `0x42d6` เขียน CFG 68 ไบต์จาก object offset 0 ผ่าน DOS writer ที่ `0x10217` ปิดไฟล์แล้วคืนไดเรกทอรีตามโหมด ตัวเชื่อม Save รักษารีจิสเตอร์ของตัวเรียก |
| `0x36838` เรียกจาก `0x36806` และ `0x38820` | เลือกพาธ LNG ด้วย EAX 0 หรือ 1 จากตาราง `0x4283` อ่านสูงสุด 5,120 ไบต์ลง `0x36921` เก็บความยาวที่ `0x37d25` และคืน carry เมื่อเกินขนาด ตัดข้อมูลระหว่างอัญประกาศแบบคู่ 14 ช่องข้อความที่ `0x13a1` stride 337 มีช่องว่างข้างละ 40 ไบต์ ตามด้วย 140 ช่องชื่อเมนูที่ `0x2615` stride 41 |
| `0x37d9a` เรียกจาก `0x37d68` และ `0x3883c` | ใช้ EAX เลือกผัง UK หรือ BE จากตาราง `0x42b2` อ่านไฟล์ KB สูงสุด 2,048 ไบต์ลง `0x37e1d` เก็บความยาวที่ `0x38621` และตัดข้อความเป็นชื่อปุ่ม 96 ช่องที่ `0x3c87` stride 6 ตารางข้อความแต่ละชนิดหยุดที่ sentinel DWORD `FFFFFFFFh` |

ผลที่สังเกตได้จากการทดสอบไฟล์สั้นคือข้อความที่มีอัญประกาศครบคู่ก่อนส่วนที่ถูกตัดถูกโหลดลงตาราง เมื่อพบข้อความคำอธิบายยาวที่มีแค่อัญประกาศเปิด ต้นฉบับเติมช่องว่างนำหน้าแล้วจบการโหลด ไฟล์ที่หาไม่พบเดินผ่าน DOS open เดิมและออกด้วยรหัส 2 ตัวโหลด C ปิด handle ก่อนคืน carry กรณีไฟล์ใหญ่ และจำกัดความยาวข้อความแต่ละช่องตาม stride เพื่อไม่เขียนทับช่องถัดไป โพรบครอบคลุมไฟล์ที่เกมส่งมาพร้อมชุดและอินพุตผิดรูปในขนาดที่ระบุ [ซอร์ส C](../tools/decomp/src/dos/setup_config_io.c) · [ตัวเชื่อม DOS](../tools/decomp/src/dos/setup_config_io_abi.S) · [จุดแก้ไบนารี](../tools/decomp/tools/setup_config_io_patch.py)

การทดลองตัวโหลดภาษารอบแรกใช้ตำแหน่งเริ่มต้นของช่องเป็นที่วางข้อความ โพรบพบต่างที่ไบต์แรกของตาราง `0x13a1` ตรวจคำสั่งที่ `0x368a9` พบว่าต้นฉบับเติมช่องว่างก่อนข้อความด้วย การแก้ให้เติมทั้งต้นและท้ายทำให้ผลตรงกันทั้งภาษาอังกฤษและฝรั่งเศส [ผลรอบแรก](evidence/2026-12-12-setup-config/first-resource-test.json)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วย ZIP เกม, DOSBox Staging 0.83.1 (8888e), GCC ที่คอมไพล์ `-m32` ได้, GNU Binutils, Python และ Pillow ชุดเทียบภาพใช้ FFmpeg, FFprobe และ X11 หรือ XWayland ตัวเลือก `--joystick` เปิดกรณี Linux uinput และต้องเข้าถึงอุปกรณ์ทดสอบได้ สคริปต์แยกไดเรกทอรีอ้างอิงกับไดเรกทอรีที่เปลี่ยน SETUP ออกจากกัน [สคริปต์](../tools/decomp/tools/run_setup_menu_checks.sh)

```sh
tools/decomp/tools/run_setup_menu_checks.sh \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/setup-menu-133
```

ไฟล์ผลบิลด์คือ `rebuilt/SETUP.EXE` และ `repeat/SETUP.EXE` ซึ่ง `cmp` ต้องให้ผลเท่ากัน `rebuilt/patch.json` เก็บ SHA-256, ขนาด payload, ซิมโบล และไบต์ก่อนกับหลังแต่ละตำแหน่ง ผลอัตโนมัติเก็บเป็น `automatic.json` และแต่ละชุดเมนูเก็บ `comparison.json` พร้อมเฟรม VGA 320×200

โพรบภาษาอ่านผลโดยเรียกปลายทางของ CALL จริงที่ `0x38820` หรือ `0x3883c` บันทึก carry, จำนวนไบต์ และช่วงตาราง `0x13a1–0x3ecb` ทั้งช่วง ตรวจไฟล์ปกติสี่ไฟล์พร้อมกรณีว่าง ตัดกลางข้อความ ใหญ่เกิน และไฟล์หายรวม 11 คู่ โพรบ CFG รัน RALLY จริงด้วย CFG ปกติ ใหญ่เกิน สั้น ว่าง หาย และผิดเวอร์ชันรวม 6 คู่ ทางปกติตั้งจุดหยุดเมื่อ loader พบว่า FADE ไม่อยู่ในชุดโพรบ ทางผิดเวอร์ชันตรวจรหัส 12 จาก RALLY และข้อความของ SETUP [โพรบภาษา](../tools/decomp/tools/check_setup_resources_dosbox.py) · [โพรบ CFG](../tools/decomp/tools/check_setup_dosbox.py)

## ผลที่ยืนยันกับไบนารี

บิลด์สองรอบจาก ZIP ให้ SHA-256 `ff5f45a72bc5ce70effb9a20af34e52e9bbc07e4ea943703dcece96fe914a25c` ตรงกัน ใช้ GCC 16.2.1 และ GNU Binutils 2.47 บัญชี 1.4.1 บิลด์ EXE ทั้งสิบซ้ำสองรอบและได้ SHA-256 ตรงกับหลักฐานของแต่ละไฟล์ DOSBox ที่ใช้มี SHA-256 `95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24` [ไบต์แพตช์](evidence/2026-12-12-setup-config/patch.json) · [บัญชีบิลด์ EXE ทั้งสิบ](evidence/2026-12-12-setup-config/build-audit.json)

| กรณี | ผลเทียบใน DOSBox |
| --- | --- |
| CFG อัตโนมัติ | 6 คู่ รหัสคืน ข้อความ และ CFG ตรงกัน [รายงาน](evidence/2026-12-12-setup-config/automatic.json) |
| ข้อความภาษาและชื่อปุ่ม | 11 คู่ ตารางข้อความและสถานะ DOS ตรงกัน [รายงาน](evidence/2026-12-12-setup-config/resources.json) |
| Sound Accept | 33 คู่บน DOSBox แบบไม่มีการ์ด, SB16 และ UltraSound ผลตรวจพอร์ตและธงเมนูตรงกัน [บันทึกและรายงาน](2026-12-12-setup-sound-platform.md) |
| ตัวเลือก Sound | 47 ค่าจากตารางเมนูจริง ครบชนิดการ์ด พอร์ต IRQ DMA อัตราสุ่มเสียง ระดับ CD จำนวนเสียง FX และระดับ FX [รายงาน](evidence/2026-12-12-setup-sound-platform/choices-dosbox.json) |
| Controls | 37 บันทึกตรงกัน รวมการคืนค่าหลัง Cancel ผังปุ่มที่ Save และสูตร threshold บนอินพุตที่ควบคุมได้ [บันทึกและรายงาน](2026-12-12-setup-controls-platform.md) |
| ปุ่มจอย | 54 คู่ตรงกัน ครบหกช่องบนทาง analog และ GrIP โดยโพรบป้อนสถานะอุปกรณ์ [บันทึกและรายงาน](2026-12-12-setup-button-binding.md) |
| Define Keyboard | 9 บันทึกตรงกัน ครบเปิดเมนู ปุ่มทั้งหกช่อง ยกเลิก และเปิดค่าที่คืนแล้ว [รายงาน](evidence/2026-12-12-setup-controls-platform/keyboard-dosbox.json) |

ตารางเมนูเริ่มต้นที่ `0x88` พบ 56 callback ตอนนี้ 46 callback ประมวลผลด้วย C อีก 10 callback เรียก C ในส่วนตรวจเสียง คำนวณ threshold โหลดภาษา หรือบันทึกปุ่ม แล้วเดินต่อผ่านการแสดงข้อความหรือวงรอบอินพุตใน LE การเทียบสูตร Calibrate ใช้โพรบจากจุดเรียกจริง เพราะแถวนี้ถูกซ่อนในชุดเกมที่ตรวจ GrIP ใช้ค่าจำลองของไดรเวอร์ ส่วนการทดสอบผ่านหน้าจอใช้จอยอนาล็อกจำลองผ่าน Linux uinput [บัญชี callback](evidence/2026-12-12-setup-config/menu-inventory.json)

ชุดตรวจภาพอ่านเฟรม RGB จาก AVI 320×200 ของ DOSBox และค้นหาคู่ตรงกันในช่วงรอบเหตุการณ์เดียวกันเพื่อให้พื้นหลังเคลื่อนไหวอยู่ที่เฟรมเดียวกัน รันการจับภาพแบบเปิดหน้าต่างทีละชุด การลอง Graphics พร้อมกับการรันหน้าต่าง DOSBox อีกชุดได้ภาพ 2,686 เฟรม แต่ช่วงกลับ START ที่คำนวณจากเวลาอยู่ที่เฟรม 2,759–2,787 จึงเก็บผลรอบนั้นเป็นการวินิจฉัยและรันซ้ำแยกกัน [ผลวินิจฉัย](evidence/2026-12-12-setup-config/graphics-first-trial.json)

| เส้นทางเมนู | จุดตรวจภาพตรงทุกพิกเซล | ผลหลัง Save |
| --- | ---: | --- |
| Graphics | 14 | Rotation, Camera Pan, Road Depth, 3D Objects Mapping, Road Mapping และ Dust [ผลเทียบ](evidence/2026-12-12-setup-config/graphics/comparison.json) |
| Sound | 10 | Sound FX Voices 4 และ Sound FX Volume 80 [ผลเทียบ](evidence/2026-12-12-setup-config/audio/comparison.json) |
| Define Keyboard | 9 | Accelerate เป็น C [ผลเทียบ](evidence/2026-12-12-setup-config/keyboard/comparison.json) |
| Language | 8 | ยกเลิกกลับอังกฤษ แล้วบันทึกภาษาฝรั่งเศส [ผลเทียบ](evidence/2026-12-12-setup-config/language/comparison.json) |
| Keyboard Layout | 8 | ยกเลิกกลับ UK แล้วบันทึกผัง Belgian [ผลเทียบ](evidence/2026-12-12-setup-config/keyboard-layout/comparison.json) |
| Controls ไม่มีจอย | 9 | คืน Controls หลังยกเลิกและบันทึกค่าตั้งเดิม [ผลเทียบ](evidence/2026-12-12-setup-config/no-joystick/comparison.json) |
| Define Joystick | 11 | เปิดจอยและบันทึก Accelerate เป็น BUT.1 [ผลเทียบ](evidence/2026-12-12-setup-menu-test/joystick/comparison.json) |
| ยกเลิก Define Joystick และ Controls | 14 | คืนค่าปุ่มและบันทึกสถานะปิดจอยเดิม [ผลเทียบ](evidence/2026-12-12-setup-menu-test/joystick-cancel/comparison.json) |

รวม 83 จุดภาพตรงกันและ CFG ตรงครบ 68 ไบต์ในทั้งแปดคู่ SETUP คืน DOS 0 และ RALLY เรียก START ต่อ เหตุการณ์ DOS EXEC และข้อมูลสถานะ 219 ไบต์ตรงกันกรณีละ 13 จุด เมนูที่ใช้คีย์ใช้วิดีโออ้างอิงที่บันทึกจาก DOSBox รุ่นและค่าเดียวกัน ส่วน Graphics กับ Sound ปรับชื่อ checkpoint ในรายงานอ้างอิงให้ตรงกับชื่อปัจจุบันหลังยืนยันลำดับคีย์ตรงกันทั้งชุด คอลัมน์ `reference_checkpoint_names_before_rename` ในสองรายงานยังเก็บชื่อเดิมไว้

![เฟรม VGA 320×200 หลังตั้ง Accelerate เป็น BUT.1 ก่อนยืนยันและกลับ START](evidence/2026-12-12-setup-menu-test/joystick/rebound-button.png)
