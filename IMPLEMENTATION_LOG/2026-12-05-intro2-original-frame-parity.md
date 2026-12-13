# 1.3.7 · ตรวจ INTRO2 ด้วยภาพเมนูต้นฉบับ

จุดตรวจนี้ใช้รูทีนวาดเมนู เลือกถ้วย เลือกนักขับ และรับชื่อจาก `GO/INTRO2.EXE` ที่เตรียมไว้ เปลี่ยนเฉพาะรูทีนจัดลำดับรถก่อนส่งสถานะให้ RALLY ให้รันจาก C เกณฑ์ภาพคือ VGA 320×200 ตรงทุกพิกเซล ณ จุดตรวจเดียวกัน การแปลส่วนที่เหลือเป็น C ยังอยู่ระหว่างดำเนินการ งานเปลี่ยนหน้าตาเลื่อนไปหลังการตรวจความถูกต้อง [แผน](MODERN_OS_PORT_PLAN.md) · [ผลทดลองเมนู C ชุดแรก](2026-12-05-modern-os-port-1-3-7-intro2.md)

## สิ่งที่แก้ใน EXE

| รายการ | ค่า |
| --- | --- |
| ไฟล์อ้างอิง `WorldRal/GO/INTRO2.EXE` | SHA-256 `e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c` |
| ผลบิลด์จากไฟล์อ้างอิง | SHA-256 `028ddea3f6a04bac736a3a54dee8929da1b84e4d6369ac2f07d9d29d8fab08fc` |
| ช่วงแพตช์ | file offset `0x37C68–0x37CC4`, 93 ไบต์ ใน LE object 1 |
| ตำแหน่งเมื่อแมป ELF ที่ `0x10000` | `0x3EE68` เป็นตัวเชื่อม assembly, `0x3EE75` เป็นทางเข้า C |

REA ของไฟล์อ้างอิงที่ `0x3EE68` ยืนยันว่า EAX รับรหัสนักขับที่เลือก โค้ดจัดรถวนรอบ 8 ระเบียนโดยวางรถผู้เล่นท้ายแถวและตั้งธง 3 ในระเบียนนั้น แต่ละระเบียนยาว 24 ไบต์และเขียน 4 DWORD ที่ `+00h, +04h, +08h, +10h` ฟังก์ชันเขียน `+CBh = 0` และ `+D3h = 12345678h` ที่บล็อกหลัก [assembly ตัวอ้างอิง](evidence/2026-12-05-intro2-rebuild/reference-handoff.asm) · [REA ตัวอ้างอิง](evidence/2026-12-05-intro2-rebuild/reference.rea.json)

ตัวเชื่อมเก็บ `PUSHAD` เปลี่ยน `MOV ESI,imm32` เป็น `MOV EDX,imm32` โดยใช้ LE fixup เดิมที่ object offset `0x2EE6A` ซึ่งชี้ไปยังบล็อก `0x2EC60` แล้วใช้ `CALL` ส่ง EAX และ EDX ให้ `intro2_lineup` ตาม `regparm(2)` เมื่อ C คืนค่า ตัวเชื่อมใช้ `POPAD` และ `RET` โค้ด C ขนาด 73 ไบต์ และตัวเชื่อม 13 ไบต์ใช้พื้นที่เดิม 93 ไบต์ ที่เหลือเติม NOP ทั้งไฟล์มีขนาด 1,457,696 ไบต์เหมือนเดิม ตัวบิลด์ตรวจ SHA ของไฟล์ตั้งต้น ตรวจ fixup ในช่วงแพตช์ และตรวจว่า C ไม่มี relocation ของตัวเอง [ซอร์ส](../tools/decomp/src/dos/intro2.c) · [ตัวบิลด์](../tools/decomp/tools/build_intro2.py) · [assembly หลังแพตช์](evidence/2026-12-05-intro2-frame-parity/lineup-patch.asm)

ใช้ `le_image.py` กับ `audit_le_procedures.py` แมปผลบิลด์เป็น ELF i386 สำหรับ REA 6.10.1 และ Ghidra 12.2 SHA-256 ของ ELF คือ `0beff94b27d74daca09e856ef225405a6aa28cfa6aeffff850062db7d179348c` Evidence `ev_ea922092b858a4de6a55ab86f5af9220e3631c9a8809285ff5047b173ebc275e` สำหรับตัวเชื่อม และ `ev_5b52f96f74b714fe6d83ca37f98382752727a4e9c1ae702d315e356e85e58cb3` สำหรับ C ตัวตรวจ runtime บันทึกการเข้า `0x2EE75` พร้อมรหัสนักขับ [REA หลังแพตช์](evidence/2026-12-05-intro2-frame-parity/lineup-patch.rea.json)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วย GCC 16.2.1, Binutils 2.47 และ X11 ผ่าน `DISPLAY` สคริปต์เตรียมเกมจาก ZIP และสร้าง EXE เฉพาะในไดเรกทอรีเอาต์พุต โดยบิลด์ตัวรันเพื่อเทียบไฟล์เดิมกับไฟล์แพตช์ผ่าน RALLY

```sh
work=$(mktemp -d)
tools/decomp/tools/run_intro2_checks.sh World_Rally_Fever_-_Born_on_the_Road_1996.zip "$work/intro2"
```

ผลที่คาดคือ `$work/intro2/INTRO2.EXE` และ `$work/intro2/game-check/comparison.json` พร้อมภาพ PPM และ trace ตัวตรวจทดสอบ C ครบทั้ง 8 รหัสนักขับโดยเริ่มจากบล็อกที่มีค่าทดสอบครบ 219 ไบต์ แล้วตรวจทุกไบต์ที่ C เขียนและส่งผ่าน ตรวจเส้นทางจริงด้วย Rookie นักขับเริ่มต้น และ `AAA` บนตัวรัน จุดจบคือ RALLY ขอเปิด ROAD

ตัวตรวจจับภาพจาก VGA โดยตรงผ่าน `WRF_INTRO2_FRAME_PREFIX` ที่จุดแสดงหน้าถ้วย นักขับ และชื่อหลัง blit `0x3EDA2` และจับภาพสุดท้ายที่ `0x3CB7B` หลังรับอักษรตัวที่สามก่อนเปลี่ยนฉาก เปรียบเทียบ RGB 192,000 ไบต์ต่อเฟรม

## ผลตรวจ

- ภาพจากไฟล์อ้างอิงและไฟล์แพตช์ตรงทุกพิกเซลครบ 4 จุด ค่า RGB FNV-1a ตามลำดับคือ `8bafbf8b`, `a040d3d6`, `34140640` และ `3728056e` [ผลเทียบภาพ](evidence/2026-12-05-intro2-frame-parity/comparison.json) · [เฟรมหลังยืนยัน AAA](evidence/2026-12-05-intro2-frame-parity/initials-confirmed.png)
- Trace ของไฟล์แพตช์ยืนยันว่าโค้ด C ได้รหัสผู้เล่น 0 RALLY อ่านสถานะ 219 ไบต์ตรงกับไฟล์เดิม BOINK คืนสถานะเดียวกัน เฟรม Scotland ตรงกันทั้งสองจุด จากนั้น RALLY ขอเปิด ROAD [trace ฉบับแพตช์](evidence/2026-12-05-intro2-frame-parity/candidate.trace) · [trace อ้างอิง](evidence/2026-12-05-intro2-frame-parity/reference.trace)
- ผ่านทั้งรอบใช้เกมเตรียมใหม่จาก ZIP และรอบใช้ RALLY, SETUP, FADE, SPLIT, BIGI กับ START จากผลบิลด์ใน repo

## การทดลองก่อนผ่าน

- GCC i386 แบบเก็บ frame pointer ให้โค้ด C 82 ไบต์ เมื่อรวมตัวเชื่อมแล้วเกินพื้นที่เดิม 2 ไบต์ ใช้ `-fomit-frame-pointer` ลดเป็น 73 ไบต์
- รอบทดสอบซอร์สบน Linux x86-64 ครั้งแรก GCC เตือนว่า `regparm` ถูกละเว้น และชุดทดสอบถือคำเตือนเป็นข้อผิดพลาด จึงใช้แอตทริบิวต์เฉพาะเมื่อบิลด์ i386 แล้วตรวจซ้ำทั้งบน Linux และใน DOS guest
