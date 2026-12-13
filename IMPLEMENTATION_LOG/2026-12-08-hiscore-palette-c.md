# 1.3.10 · ตั้งพาเลตและเฟดหน้าคะแนน HISCORE ด้วย C

8 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, `PORT16.RAW`, VGA DAC, พาเลต, เฟดเข้า, เฟดออก · [บิลด์หน้าคะแนน](2026-12-08-hiscore-c.md) · [ตัวส่งเฟรม](2026-12-08-hiscore-vga-c.md)

`HISCORE.EXE` ใช้ C เตรียมพาเลตจาก `PORT16.RAW` ส่งสีไป VGA DAC และอัปเดตเฟดเข้าออกตามตัวนับของฉาก โค้ดเลื่อนหน้ารอตัวนับเฟดกลับเป็นศูนย์ก่อนให้ `RALLY` เปิด `START` [ซอร์ส C](../tools/decomp/src/dos/hiscore.c) · [ตัวเชื่อม](../tools/decomp/src/dos/hiscore_abi.S)

## สัญญาและจุดแก้

ไบนารีอ้างอิง `WorldRal/HISCORE/HISCORE.EXE` รุ่น WAV SHA-256 `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` ผลบิลด์ SHA-256 `4e5bffc006aa3c1572758fa5766973c011f3b27281c30e7bf902af56efe2ac02` และ ELF สำหรับตรวจ SHA-256 `9e22719388ce832da806410950c7a0d218f61d4606c7f80b26dd2751253a94e1` บิลด์ซ้ำได้ไฟล์ตรงทุกไบต์ [ไบต์ก่อนและหลัง](evidence/2026-12-08-hiscore-palette-c/patch.json)

เปิด ELF i386 ที่แมป LE object 1 ฐาน `0x10000` ใน REA/Ghidra 12.2 หลักฐานอ้างอิง `ev_df1879da5851f494d0f82c02a324a8acaa0f36245a31e457d0c0b5797fcdf620` ครอบคลุมตัวเขียน DAC การลด RGB เป็น 6 บิต ตัวเริ่มฉาก และอัปเดตเฟด หลักฐานผลบิลด์ `ev_103c492e19a4c616a856ed14feb646921cb1443b56c3ae9190b05fec720b8091` ครอบคลุมรอยต่อของฉากและฟังก์ชัน C ทั้งสี่ [REA](evidence/2026-12-08-hiscore-palette-c/palette.rea.json) · [assembly](evidence/2026-12-08-hiscore-palette-c/palette-sites.asm)

| LE object 1 | ไบต์เดิม → ไบต์ใหม่ | สิ่งที่เรียก |
| --- | --- | --- |
| `0x006B9` | `66 52 66 BA C8 03` → `E9 C0 F2 14 00 90` | ตัวส่ง RGB 8 บิตไป DAC ผ่าน C โดยเลื่อนขวาสองบิตก่อนส่ง |
| `0x23B48` | `66 52 66 BA C8 03` → `E9 47 BE 12 00 90` | ตัวส่งค่า DAC ที่เตรียมไว้ผ่าน C รับดัชนีแรกใน AL จำนวนสีใน ECX และตัวชี้ RGB ใน ESI |
| `0x45A55` | `8B 35` → `EB 13` | ข้ามชุดคัดลอกพาเลต RAW ไปยังจุดประกอบหน้าคะแนน `0x45A6A` โดยเว้น LE fixup ที่ `0x45A57` |
| `0x45A7F` | `E8 E2 E0 FD FF` → `E8 2E 9E 10 00` | C อ่าน 768 ไบต์จาก `PORT16.RAW` หลังหัวไฟล์ 32 ไบต์ แล้วแปลงเป็นพาเลต 6 บิตใน RAM |
| `0x4E6FB` | `E8 86 73 FF FF` → `E8 CA 11 10 00` | ส่งพาเลตเต็ม เริ่มสถานะเฟดเข้า และตั้งเวลาค้างหน้าเป็น 700 หรือ 210 ติ๊กตามสถานะจาก RALLY |
| `0x4E701` | `E8 B7 54 FD FF` → `E8 DC 11 10 00` | อัปเดตเฟดจากตัวนับของฉากและส่ง RGB ก่อนส่งเฟรมไป VGA |

ตัวส่งตั้งดัชนีที่พอร์ต `0x3C8` แล้วเขียน RGB ตามลำดับที่ `0x3C9` พาเลตฐานอยู่ที่ `+0x24566` ตัวชี้พาเลตที่ `+0x2383C` และบัฟเฟอร์เฟดที่ `+0x23848` ค่า `+0x2381D` เลือกสถานะว่าง เฟดเข้า หรือเฟดออก ส่วน `+0x2382D` ระบุว่าเริ่มเฟดแล้ว ค่าความมืดอยู่ที่ `+0x23832` และเพิ่มหรือลดด้วยไบต์ล่างของ `speed × ticks` จาก `+0x23831` กับ `+0x1451C` การเปรียบเทียบใช้ signed byte ตามคำสั่ง LE และจบเมื่อผ่านขอบเขต 0 หรือ 63 แต่ละองค์ประกอบ RGB ถูกลดด้วยค่าความมืดและปัดขึ้นเป็นศูนย์ถ้าผลติดลบ

ชุดนี้ตรวจทางเฟดดำเข้าและออกที่ฉาก High Scores เรียกจากเมนู รูทีนเอฟเฟกต์พาเลตแบบอื่นใน LE ใช้ตัวเขียน DAC ร่วมกันและยังรอหลักฐานว่าทางใดถูกเรียกในชุดเกมที่รองรับ

## ผลตรวจใน DOSBox

- **เฟดในเกม 36 จุดต่อคู่ทดสอบ** โพรบจับ DAC ดำเมื่อเปิดฉากและพาเลตฐานจริง จากนั้นป้อนศูนย์ติ๊กหนึ่งครั้งและหนึ่งติ๊กต่อการอัปเดตเฟด โดยคืนค่าเวลาจริงก่อนเล่นเฟรมถัดไป เฟดเข้า 17 ครั้ง เฟดออก 17 ครั้ง ค่า DAC 768 ไบต์และสถานะเฟดตรงกันทุกจุดทั้งสี่กรณีที่ใส่โพรบ [ตารางเดิม](evidence/2026-12-08-hiscore-palette-c/existing-report.json) · [ตารางทดสอบ](evidence/2026-12-08-hiscore-palette-c/varied-report.json) · [สร้างตารางใหม่](evidence/2026-12-08-hiscore-palette-c/missing-report.json) · [เลื่อนตามเวลา](evidence/2026-12-08-hiscore-palette-c/natural-report.json)
- **เขียนพาเลตบางช่วง** โพรบส่ง RGB 8 บิตที่ดัชนี 11–12 และค่า DAC 6 บิตที่ 250–251 แล้วอ่านครบทั้ง 256 สี ผลตรงกับค่าที่คำนวณไว้ทุกไบต์ พาเลตเต็มจาก `PORT16.RAW` SHA-256 `58299bc7c8703667d330bd39c4c0f853d8c6523d86295190c26c2e00d90f5e80` ตรงกับ RGB ในไฟล์ช่วงไบต์ 32–799 หลังเลื่อนขวาสองบิต [ข้อมูล DAC ดิบ](evidence/2026-12-08-hiscore-palette-c/captures.tar.gz)
- **บิลด์ใช้งานจริง** เปิดผ่านฉากนำและเมนู START ดู High Scores แล้วกด Escape ให้ `HISCORE` คืน DOS 0 ก่อน `RALLY` เปิด START ผลเทียบภาพ VGA และ DAC ทั้งสี่หน้าและเฟรมระหว่างเลื่อนยังตรงกันตลอด 20 จุดตรวจ [ผลบิลด์จริง](evidence/2026-12-08-hiscore-palette-c/release-report.json) · [รายงานตรวจเฟรม](evidence/2026-12-08-hiscore-palette-c/existing-report.json)

จุดจับภาพอ่าน DAC และดัชนีพิกเซล VGA ขนาด 320×200 ใน DOSBox ภาพกลางเฟดถูกจับหลังอัปเดตพาเลตที่ค่าความมืด 32 ตอนหน้า Amateur ยังอ่านได้ ก่อนส่งต่อ START [ก่อนเฟด](evidence/2026-12-08-hiscore-palette-c/before-escape-fade.png) · [ระหว่างเฟด](evidence/2026-12-08-hiscore-palette-c/fade-out.png)

## ทำซ้ำ

ใช้ชุดเกม WAV ที่เตรียมแล้ว GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow และ DOSBox Staging 0.83.1 (8888e) [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_dosbox.py) · [โพรบ DOS](../tools/decomp/tests/hiscore_probe.S)

```sh
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE build/hiscore/palette-repro
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/hiscore/palette-repro/HISCORE.EXE build/hiscore/palette-repro-check
```

ผลคือ `HISCORE.EXE`, `patch.json` และรายงาน `PASS` ห้ากรณี ในกรณีใส่โพรบ `PALTRACE.OUT` มี 36 ระเบียน แต่ละระเบียนมีหัวแปดไบต์เป็น mode ขาเข้า, mode ขาออก, ระดับความมืด, ธงเริ่มเฟด และตัวนับแบบ DWORD little-endian ตามด้วย DAC 768 ไบต์ `PALTEST.OUT` เก็บ DAC ครบชุดหลังการเขียนสองช่วง และ `PAGE7.VGA` เก็บ DAC ตามด้วยดัชนีภาพของเฟรมกลางเฟดออก
