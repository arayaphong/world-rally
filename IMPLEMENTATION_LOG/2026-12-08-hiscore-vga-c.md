# 1.3.10 · ส่งเฟรม HISCORE ขึ้น VGA ด้วย C

8 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, present, VGA Mode 13h, framebuffer, `A000:FA00`, DAC · [บิลด์หน้าคะแนน](2026-12-08-hiscore-c.md) · [งานตัวอักษรและตัวเลข](2026-12-08-hiscore-glyph-c.md)

`HISCORE.EXE` คัดลอกเฟรม 320×200 จากบัฟเฟอร์ RAM ไปยัง VGA Mode 13h ด้วย C ผ่านจุดเข้าเดิมที่ LE object 1 `+0x4E5BC` รูทีนคัดดัชนีสี 16,000 DWORD รวม 64,000 ไบต์ แล้วคืนให้ลูปฉากล้างบัฟเฟอร์และวาดเฟรมถัดไป [ซอร์ส C](../tools/decomp/src/dos/hiscore.c) · [ตัวเชื่อม](../tools/decomp/src/dos/hiscore_abi.S)

## สัญญาของรูทีนและรอยต่อ

ไบนารีอ้างอิงคือ `WorldRal/HISCORE/HISCORE.EXE` รุ่น WAV SHA-256 `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` บิลด์รอบนี้ SHA-256 `981e0b932d84d1c73adf9edc138531d85739ccb83615fe48742b5673170c9140` และ ELF สำหรับตรวจ SHA-256 `65c8f81e25234df8bcb5db9e731fb58b736a3c8d364029152da96b3973e15baf` บิลด์สองรอบด้วย GCC 16.2.1 และ GNU Binutils 2.47 ได้ไบนารีตรงกัน [รายงานแพตช์](evidence/2026-12-08-hiscore-vga-c/patch.json)

REA/Ghidra 12.2 ตรวจ ELF ที่แมป object 1 ฐาน `0x10000` หลักฐานอ้างอิง `ev_76a18350df7557dd090b05be4a182258ae106c0944cb2dfa81b8f97225abdbdf` ครอบคลุมตัวส่งภาพและทางเรียกในลูป หลักฐานผลบิลด์ `ev_967060e8c7a4f74584811cca7920d362f5657e6d33ab6aacc043996fb1480d51` ครอบคลุม JMP ที่ ELF `0x5E5BC` ตัวเชื่อม `0x15F89A` และฟังก์ชัน C `0x16010A` [หลักฐาน REA](evidence/2026-12-08-hiscore-vga-c/present.rea.json) · [assembly](evidence/2026-12-08-hiscore-vga-c/present-sites.asm)

| จุดตรวจ | พฤติกรรม |
| --- | --- |
| ลูป `+0x4E701` | เรียกตัวจัดการพาเลตที่ `+0x4E701` ส่งภาพที่ `+0x4E706` แล้วล้าง RAM ที่ `+0x4E70B` ก่อนวาดฉากหลังและตารางรอบถัดไป |
| ต้นทาง | อ่านตัวชี้บัฟเฟอร์ภาพจาก DWORD `+0x984` |
| ปลายทาง | คำนวณ `0xA0000 − DWORD[+0x49D]` จากค่าปรับฐาน DOS ที่ PMODE/W ให้ ในคู่ทดสอบที่บันทึกได้ปลายทาง `0xA0000` |
| ขนาด | ต้นฉบับ `REP MOVSD` นับ `0x3E80` DWORD โค้ด C ใช้ volatile store ขนาด 32 บิตและหยุดที่ offset `0xFA00` ซึ่งเป็นตำแหน่งเริ่มบล็อกร่วม 219 ไบต์ |
| แพตช์ `+0x4E5BC` | `51 56 57 8B 35` → `E9 D9 12 10 00` ที่ file offset อ้างอิง `0x549BC` และผลบิลด์ `0x54BBC` ช่วงแก้ห้าไบต์จบก่อน fixup เดิมที่ `+0x4E5C1` |

ตัวเชื่อมเก็บรีจิสเตอร์และคำนวณฐานโหลดจริงด้วย `call/pop` การเขียน volatile ระบุให้คอมไพเลอร์ส่ง store ไปยังพื้นที่ VGA โดยตรง ออกแบบตามบัฟเฟอร์และการแมปของฉากนี้ โพรบ DOSBox ตรวจการแมปที่ค่าตั้งทดสอบ และหลักฐาน static ยืนยันสูตรปลายทางที่รองรับค่าปรับฐานของต้นฉบับ

## ผลตรวจใน DOSBox

โพรบอ่านบล็อก `A000:FA00` ขนาด 219 ไบต์ก่อนเรียกตัวส่งเฟรม เมื่อรูทีนคืนค่า โพรบเทียบ RAM กับ VGA ทั้ง 64,000 ไบต์และเทียบบล็อกร่วมซ้ำ ก่อนจับดัชนีสี VGA พร้อม DAC ทั้ง 768 ไบต์ [ซอร์สโพรบ](../tools/decomp/tests/hiscore_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_dosbox.py)

| กรณี | ผล |
| --- | --- |
| ตารางคะแนนเดิม ตารางคะแนนทดสอบ และสร้างตารางใหม่ | ตรงกัน 18 จุดตรวจ ครอบคลุม Rookie, Amateur, Pro Am, Pro, เฟรมระหว่างเลื่อน และเฟรม 350 แต่ละจุดให้ RAM เท่ากับ VGA และบล็อกร่วมตรงกันครบ 219 ไบต์ก่อนและหลังคัดลอก |
| เลื่อนตามเวลา | ตรงกันอีก 2 จุดตรวจที่เฟรม 40 และ 350 ทั้งสองบิลด์เลื่อนไปหน้า Amateur เองและตรวจพบ Escape ก่อนเฟดกลับ START |
| บิลด์ใช้งานจริง | เปิดผ่าน `RALLY → START → HISCORE` อ่านตารางคะแนน แล้วกด Escape คืน DOS 0 และกลับ `START` |

รายงานทั้งห้ากรณีและข้อมูลจับจากจุดตรวจเก็บไว้พร้อมพิกัดเฟรมและแฮช [คะแนนเดิม](evidence/2026-12-08-hiscore-vga-c/existing-report.json) · [ตารางทดสอบ](evidence/2026-12-08-hiscore-vga-c/varied-report.json) · [สร้างตารางใหม่](evidence/2026-12-08-hiscore-vga-c/missing-report.json) · [เลื่อนตามเวลา](evidence/2026-12-08-hiscore-vga-c/natural-report.json) · [บิลด์จริง](evidence/2026-12-08-hiscore-vga-c/release-report.json) · [ข้อมูลจับ VGA และโพรบ](evidence/2026-12-08-hiscore-vga-c/captures.tar.gz)

โพรบจับภาพทั้งสี่หน้าโดยอ่าน VGA และ DAC หลังตัวส่งภาพที่เฟรม 40–43 และจับหน้าที่อ่านได้อีกครั้งเมื่อพบ Escape ก่อนเริ่มเฟด [Rookie](evidence/2026-12-08-hiscore-vga-c/rookie.png) · [Amateur](evidence/2026-12-08-hiscore-vga-c/amateur.png) · [Pro Am](evidence/2026-12-08-hiscore-vga-c/pro-am.png) · [Pro](evidence/2026-12-08-hiscore-vga-c/pro.png) · [ก่อนเฟดกลับ START](evidence/2026-12-08-hiscore-vga-c/before-escape-fade.png)

## ทำซ้ำ

ใช้ชุดเกม WAV ที่เตรียมแล้ว GCC, GNU Binutils, Python 3 พร้อม Pillow และ DOSBox Staging 0.83.1 (8888e) ตั้ง VGA และ `SETUP.CFG` ชุดเดียวกันในสำเนาอ้างอิงกับสำเนาบิลด์ เครื่องมือบันทึกไฟล์ `COPY*.OUT` ขนาด 10 ไบต์เป็นสอง DWORD little-endian สำหรับเฟรมและปลายทาง VGA ตามด้วยสองไบต์สำหรับผลเทียบเฟรมและบล็อกร่วม ค่า `01 01` คือผ่านทั้งคู่

```sh
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE build/hiscore/vga-repro
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/hiscore/vga-repro/HISCORE.EXE build/hiscore/vga-repro-check
```

ผลคือ `HISCORE.EXE` และ `patch.json` พร้อม `PASS` ห้ากรณี ไฟล์ PNG ที่ขนาด 320×200 และรายงานผลเทียบ RAM, VGA, DAC และบล็อกสถานะสำหรับแต่ละจุดตรวจ
