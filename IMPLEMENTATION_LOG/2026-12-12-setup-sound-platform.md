# 1.3.3 · การตรวจอุปกรณ์เสียงเมื่อกด Accept ใน SETUP

ตัวจัดการ Sound Accept ใน `SETUP.EXE` อ่านชนิดการ์ดจาก CFG ไบต์ 1 และพอร์ตแบบ word ที่ไบต์ 2 แล้วบันทึกทั้งคู่ในสถานะอุปกรณ์ จุดตรวจตั้งอยู่ก่อนออกจากเมนูย่อย งานนี้ย้ายการตรวจอุปกรณ์และการคืนธงให้เป็น C ทางที่ตรวจไม่ผ่านกลับไปแสดงข้อความและรับคีย์ด้วยโค้ดเดิมของเกม [บัญชี callback ก่อนหน้า](2026-12-11-setup-options-c.md) · [ซอร์ส C](../tools/decomp/src/dos/setup_sound_platform.c)

ทดสอบกับ Prepared SETUP SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` เปิด ELF จาก LE object 1 ที่ฐาน `0x10000` ตามบัญชี SETUP เดิม แล้วใช้ `objcopy --add-symbol setup_accept_sound_reference=.text:0x3381c,global,function` กับจุดตรวจหลัก จุดเสริม `0x63552` และ `0x63828` เพิ่มชื่อ `setup_dsp_probe_reference` และ `setup_gf1_probe_reference` ELF ที่เพิ่มชื่อให้ทั้งสามจุดมี SHA-256 `65e8ba897e02e5fd8ef5fb384c33742b71f12ddc075dd10df1e6c634efb4d795` ตรวจ callback ด้วย REA 6.10.1 / Ghidra 12.2 หลักฐาน `ev_11c081e79e30422a3d9674a1875540265f1f15759beb9e1d15e10486edd03537` เทียบกับ objdump ของสามช่วง [หลักฐาน REA](evidence/2026-12-12-setup-sound-platform/accept.rea.json) · [คำสั่งอ้างอิง](evidence/2026-12-12-setup-sound-platform/reference.asm)

| Object offset | การอ่านและผลข้างเคียง |
| --- | --- |
| `0x3381c` | ส่ง CFG byte 1 และ word +2 ไปที่ `0x4d583` และ `0x4d585` ตามลำดับ ค่า 0 อนุญาตทันที ค่า `0x10` เรียก GF1 และ `0x20`, `0x21`, `0x22` เรียก DSP ถ้าผ่านให้เขียน 1 แบบ DWORD ที่ `0x42f6` และ `0x42fa` แล้วคืน EAX และแฟล็ก ZF=1/CF=0 ถ้าไม่ผ่านเข้าเมนูแจ้งข้อผิดพลาดที่ `0x3388a` โดยซ้อน EAX ไว้ตาม ABI เดิม |
| `0x63552` | Sound Blaster เขียน 1 ไปที่ฐานพอร์ต +6 อ่านคั่นสี่ครั้ง และเขียน 0 จากนั้นรอ bit 7 ที่ฐาน +0Eh และอ่านค่า AAh ที่ฐาน +0Ah งบอ่าน 12,000 และ 10,000 ครั้งตามลำดับ ต้นฉบับลดตัวนับก่อนประเมินผล จึงไม่รับค่าจากรอบสุดท้ายของงบ |
| `0x63828` | UltraSound เลือกรีจิสเตอร์ GF1 ผ่านฐาน +103h และเขียนค่าสูงผ่าน +105h เขียนรีจิสเตอร์ reset 4Ch เป็น 0 หน่วงด้วยการอ่านพอร์ต 300h สิบสี่ครั้ง แล้วตั้ง reset เป็น 1 เขียน AAh และ 55h ที่ DRAM ตำแหน่ง 0 และ 1 โดยใช้ 43h/44h กำหนดที่อยู่และ +107h เป็นช่องข้อมูล อ่านตำแหน่ง 0 เทียบ AAh แล้วเขียน 0 กลับที่ตำแหน่ง 0 และตั้ง reset เป็น 0 |

แพตช์เริ่มด้วย short JMP ที่ `0x3381c` จาก `50a0` เป็น `eb44` เพราะ operand ที่เริ่ม `0x3381e` มี LE fixup คำสั่ง CALL GF1 เดิมที่ `0x33862` มีไบต์ `e8c1ff0200` แทนด้วย JMP ไปตัวเชื่อม C ที่ต่อเพิ่มใน object 1 ค่าปลายทางขึ้นกับขนาด payload ที่บิลด์รวม [สเปกแพตช์](../tools/decomp/tools/setup_sound_platform_patch.py) · [ตัวเชื่อมรีจิสเตอร์](../tools/decomp/src/dos/setup_sound_platform_abi.S)

## ทำซ้ำ

ใช้ `build_setup_menu.py` สร้างบิลด์รวมจาก SETUP ที่เตรียมด้วย ZIP แล้วรันคำสั่งจากรากโปรเจกต์โดยเลือกไดเรกทอรีผลใหม่

```sh
python3 -B tools/decomp/tools/check_setup_sound_platform_dosbox.py \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  WorldRal/SETUP/SETUP.EXE build/setup-final/SETUP.EXE build/setup-sound-check
```

ตัวตรวจติดโพรบเฉพาะ EXE สำเนา แล้วเรียก callback จริงจาก LE entry ด้วยคู่ชนิดการ์ดและพอร์ต 11 ค่าแต่ละเครื่อง ทั้ง DOSBox แบบปิดการ์ด, SB16 ที่ 220h, และ UltraSound ที่ 240h ได้ 33 คู่ ผลที่คาดคือ EAX เดิมและผล ZF/CF เดิมในทางสำเร็จ รายงานเปรียบเทียบชนิดการ์ด พอร์ต ธงเมนู และการเข้าถึงจุดเริ่มข้อความผิดพลาดทุกไบต์ โพรบแทนตัวรอการกดคีย์ในหน้าข้อผิดพลาดด้วยตัวบันทึกเส้นทาง และทดสอบอุปกรณ์จำลองบน DOSBox [โพรบ](../tools/decomp/tests/setup_sound_platform_probe.S) · [ผลตรวจ](evidence/2026-12-12-setup-sound-platform/dosbox.json)

บิลด์รอบแรกใช้ `TEST AL,AL` แยกผล C ทำให้ ZF=0 เมื่อคืนสำเร็จ การตรวจการเลือกอุปกรณ์ก่อนเพิ่มข้อยืนยันแฟล็กผ่านครบ แต่โพรบใหม่หยุดก่อนบันทึกแถวแรกในทาง No Card แก้ตัวเชื่อมเป็น `CMP AL,1` ให้ตรงกับ ZF ที่ caller เดิมเห็น แล้วรันซ้ำผ่านทั้ง 33 คู่ รวม 396 ไบต์ ผลตรวจพบทางสำเร็จ 7 คู่และทางอุปกรณ์ผิดหรือพอร์ตผิด 26 คู่ [ผลก่อนแก้แฟล็ก](evidence/2026-12-12-setup-sound-platform/flags-first-attempt.json)

## ตรวจตัวเลือก Sound ทุกค่าที่มีในตาราง

เติมการทดสอบตัวจัดการค่า Sound ที่ย้ายไป C ไว้แล้ว โดยอ่านตารางเมนูใน LE จากไฟล์อ้างอิงชุดเดียวกัน ได้ 47 แถวในแปดกลุ่ม ได้แก่ ชนิดการ์ด 5, พอร์ต 8, IRQ 9, DMA 6, อัตราสุ่ม 3, ระดับเสียง CD 6, จำนวนเสียง FX 4 และระดับเสียง FX 6 แต่ละกรณีเริ่มจาก CFG ชุดเดียวกันและเรียกตัวจัดการของแถวจริง ในบิลด์ C เรียก `setup_activate_row` จาก `patch.json` และปิด callback เดิมเฉพาะไฟล์ที่ติดเครื่องมือตรวจเพื่อยืนยันว่าเส้นทาง C ทำงาน [คำสั่ง callback ทั้งแปด](evidence/2026-12-12-setup-sound-platform/choices-reference.asm) · [ตัวทดสอบ](../tools/decomp/tools/check_setup_sound_choices_dosbox.py)

โพรบตรวจ CFG 16 ไบต์แรก ค่าตั้งต้นหลังเปลี่ยนรุ่นการ์ด และค่าควบคุมเมนูสองตำแหน่งในทุกแถว ตัวตรวจจับการเรียก refresh ที่ `0x33315` และทำการเขียนสถานะ selection แบบเดียวกับที่พบต้นฟังก์ชัน การรันเมนูเต็มของชุดทดสอบ SETUP ใช้ refresh เดิมพร้อมข้อมูลภาษา ตัวทดลองเรียก refresh เต็มจาก LE entry พบการอ่านและเขียนที่อยู่ของข้อความที่ยังไม่ได้เตรียม แก้ที่โพรบและรันใหม่ หลังแก้ขั้นปิดไฟล์และการคำนวณฐานภายในตัวสังเกต ผลทั้ง 47 คู่ตรงกันรวม 1,128 ไบต์ต่อรุ่น SHA-256 `05b19efc6f4eeaab35a2bada6ec1bb6d2c95210ab0f97f47366cd64b4f18e58a` [ผลการทดลองระหว่างพัฒนา](evidence/2026-12-12-setup-sound-platform/choice-probe-attempts.json) · [ผลตรวจทุกค่า](evidence/2026-12-12-setup-sound-platform/choices-dosbox.json) · [โพรบ](../tools/decomp/tests/setup_sound_choice_probe.S)

```sh
python3 -B tools/decomp/tools/check_setup_sound_choices_dosbox.py \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  WorldRal/SETUP/SETUP.EXE build/setup-final/SETUP.EXE build/setup-sound-choices
```
