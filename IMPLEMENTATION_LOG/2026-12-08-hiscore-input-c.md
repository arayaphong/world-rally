# 1.3.10 · รับคีย์บอร์ดของ HISCORE ด้วย C

8 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, IRQ1, scan code, extended key, Right, Escape · [บันทึกหน้าคะแนน](2026-12-08-hiscore-c.md) · [พาเลตและเฟด](2026-12-08-hiscore-palette-c.md)

ตัวอ่านคีย์ของ `HISCORE.EXE` ส่ง scan code จาก IRQ1 ให้ C อัปเดตคีย์ที่กดอยู่และ scan code ล่าสุด ลูปหน้าคะแนนอ่านสถานะชุดนี้เพื่อเลื่อนหน้าหรือเริ่มเฟดกลับ `START` [โค้ดตัวอ่านคีย์](../tools/decomp/src/dos/hiscore.c) · [ตัวเชื่อม IRQ1](../tools/decomp/src/dos/hiscore_abi.S)

## สัญญาและจุดแก้

ไบนารีอ้างอิง `WorldRal/HISCORE/HISCORE.EXE` รุ่น WAV SHA-256 `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` ผลบิลด์ SHA-256 `1b9bda58e1520147d4079be93c563a2b8ef5501acf92ac387afbf3c66deeece6` และ ELF สำหรับตรวจ SHA-256 `2687703c9a877da8ee7384224903136355e8e7369a2bb427151bb8b5cb28e4a4` บิลด์ซ้ำได้ผลตรงกันทุกไบต์ [รายงานแพตช์](evidence/2026-12-08-hiscore-input-c/patch.json)

ใน ELF ที่แมป LE object 1 ฐาน `0x10000` REA/Ghidra 12.2 decompile ลูปฉากที่ `0x55B0F` ได้ แต่บัญชีอัตโนมัติยังไม่รู้จัก `0x107B0`, `0x10826` และ `0x1086A` เป็นจุดเข้าฟังก์ชัน จึงตรวจไบต์ IRQ1 ด้วย REA `read_bytes` (`ev_8e93baa80598d3f181f5d918f03c71175e11a40ca581bc83952229cd318e553d`) และถอดด้วย `objdump` ผลบิลด์ decompile ทาง C ที่ `0x160383` ได้ และอ่านไบต์ยืนยัน JMP กับตัวเชื่อม IRQ1 ที่ `0x15F9AA` [หลักฐาน REA](evidence/2026-12-08-hiscore-input-c/input.rea.json) · [assembly](evidence/2026-12-08-hiscore-input-c/keyboard-sites.asm)

| LE object 1 | สัญญา |
| --- | --- |
| `0x0826` และ `0x086A` | ติดตั้งและคืนเวกเตอร์ IRQ1 ผ่าน DPMI จุดเข้าที่ติดตั้งคือ `0x07B0` |
| `0x07B0` | เปลี่ยน `60 E4 60 80 3D` เป็น `E9 F5 F1 14 00` ที่ file offset อ้างอิง `0x6BB0` และของผลบิลด์ `0x6DB0` ช่วงแพตช์จบก่อน fixup แรกที่ `0x07B5` |
| ตัวเชื่อม `0x14F9AA` | เก็บรีจิสเตอร์ อ่านพอร์ต `60h` คำนวณฐาน LE แล้วส่งฐานและ scan code ให้ C กลับเข้าท้าย IRQ ที่ `0x081E` เพื่อส่ง EOI ไป PIC คืนรีจิสเตอร์และออกด้วย `IRET` |
| `0x0824` | สถานะ prefix เมื่อเจอ `E0`, `E0 2A` หรือ `E0 2A E0` จะรอไบต์ถัดไปโดยเว้นตัว Shift ที่แทรกมากับ Print Screen |
| `0x14518` และ `0x0902` | หลังรับ scan code ที่ใช้จริง เก็บไบต์ล่าสุดและตั้ง `key_down[scan & 0x7F]` เป็น `80h` เมื่อกดหรือ `00h` เมื่อปล่อย |

ตัวอัปเดตฉากอ่านคีย์ผ่าน `volatile` เพื่อเห็นค่าที่ IRQ เขียน Escape ที่ `0x0903` มีผลก่อนทางเลื่อนหน้า เมื่ออยู่ที่ต้นหน้าและ scan ล่าสุดเป็น make ลูปตั้งเวลาค้างเป็นศูนย์ แล้วเริ่มเลื่อนในรอบถัดไป ทางจอยสติ๊กยังใช้สถานะจากโค้ดอ่านอุปกรณ์ที่เกมใช้อยู่ การถอดลำดับ Print Screen อ้างอิงจากคำสั่ง LE ส่วนชุดรันนี้จับ scan code ที่ตัวอ่านรับแล้วของ Right และ Escape จาก DOSBox

## ผลตรวจใน DOSBox

| กรณี | ผล |
| --- | --- |
| เลื่อนเอง | ปล่อยเวลาค้างหน้าหมด เกมเลื่อนจาก Rookie ไป Amateur และจับ Escape ได้ก่อนเฟดกลับ START [ผลตามเวลา](evidence/2026-12-08-hiscore-input-c/natural-report.json) |
| กดลูกศรขวา | โพรบจับ `4Dh` ตอนกดและ `CDh` ตอนปล่อย สถานะคีย์เปลี่ยน `80h → 00h` ตอนกดอยู่ที่แถว 0 และตัวนับค้างหน้ายังเป็นบวก ลูปตั้งตัวนับเป็น 0 แล้วเลื่อนไปแถว 200 ก่อนจุดตรวจเฟรม 350 [ผลกดปุ่ม](evidence/2026-12-08-hiscore-input-c/keyboard-report.json) |
| Escape | โพรบเห็น `01h` และสถานะ `80h` บิลด์ใช้งานจริงคืน DOS 0 ให้ RALLY แล้วเปิด START [ผลบิลด์จริง](evidence/2026-12-08-hiscore-input-c/release-report.json) |
| ตรวจการถดถอย | ตารางเดิม ตารางทดสอบ และสร้างไฟล์ใหม่ให้ภาพทั้งสี่หน้าและพาเลตตรงกัน พร้อมทวนผล RAM → VGA และเฟดจากงานก่อนหน้า [ตารางเดิม](evidence/2026-12-08-hiscore-input-c/existing-report.json) · [ตารางทดสอบ](evidence/2026-12-08-hiscore-input-c/varied-report.json) · [สร้างไฟล์ใหม่](evidence/2026-12-08-hiscore-input-c/missing-report.json) |

ตัวตรวจเทียบ VGA 320×200 และ DAC ที่เฟรม 40 ก่อนกด Right และเฟรม 350 ที่หน้า Amateur รูปกลางทางและรูปก่อนเฟดมาจาก VGA ของ DOSBox ในรอบกดปุ่มเดียวกัน [หน้า Amateur หลังกด Right](evidence/2026-12-08-hiscore-input-c/after-right.png) · [ก่อนเฟดกลับ START](evidence/2026-12-08-hiscore-input-c/before-escape-fade.png) · [ข้อมูลจับดิบ](evidence/2026-12-08-hiscore-input-c/captures.tar.gz)

## ทำซ้ำ

ใช้ชุดเกม WAV GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow และ DOSBox Staging 0.83.1 (8888e) โพรบอ่านตัวนับก่อนและหลังเรียกอัปเดตฉาก ส่วน DOSBox `AUTOTYPE` ส่ง Down, Down, Enter เพื่อเข้า High Scores ตามด้วย Right และ Escape [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_dosbox.py) · [โพรบ](../tools/decomp/tests/hiscore_probe.S)

```sh
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE build/hiscore/input-repro
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/hiscore/input-repro/HISCORE.EXE build/hiscore/input-repro-check
```

ผลคือ `HISCORE.EXE`, `patch.json` และ `PASS` หกกรณี เพิ่ม `--case keyboard` เพื่อรันเฉพาะ Right กับ Escape `KEYS.OUT` มีสามระเบียนแบบ little-endian ระเบียนละ 24 ไบต์ ตามลำดับเป็นเฟรม scan code สถานะคีย์ แถวบน ตัวนับก่อน และตัวนับหลังอัปเดตฉาก ส่วน `SCROLL.OUT` กับ `ESCAPE.OUT` เก็บเฟรมที่ถึงหน้าที่สองและเฟรมที่อ่าน Escape ได้
