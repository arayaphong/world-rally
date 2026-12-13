# 1.3.10 · วาดตัวอักษรและตัวเลขของ HISCORE ด้วย C

8 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, `FONT8X82.COD`, `FON16X16.COD`, `FONT8X16.COD`, glyph, VGA, DAC, decimal · [บิลด์หน้าคะแนนก่อนหน้านี้](2026-12-08-hiscore-c.md) · [แผนข้อ 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน)

`HISCORE.EXE` เรียก C เพื่อวาดหัวถ้วย ชื่อสนาม ชื่อผู้เล่น และตัวเลขเวลาโดยอ่านฟอนต์ COD ที่เกมโหลดเข้าหน่วยความจำ ตัวเชื่อมสองจุดส่งผู้เรียกแบบรีจิสเตอร์ของเกมไปยัง C เช่นกัน [ซอร์ส C](../tools/decomp/src/dos/hiscore.c) · [ตัวเชื่อม](../tools/decomp/src/dos/hiscore_abi.S)

## หลักฐานและสัญญาของรูทีน

ไบนารีอ้างอิงคือ `WorldRal/HISCORE/HISCORE.EXE` รุ่น WAV SHA-256 `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` ใช้ ELF ฐาน `0x10000` จากตัวแมป MZ+LE ของโครงการ ผลบิลด์รอบนี้ SHA-256 `59d078e6cbb1a83d1157ae12204f469b0327ece8d7aff13c41b1ce232403f8de` และ ELF สำหรับตรวจ SHA-256 `bfc78bed4cfd38f01f458689fc8e37d26b581ea3ce724e2a842b90f3fa97c96b` GCC 16.2.1 กับ GNU Binutils 2.47 บิลด์สองรอบได้ไบนารีตรงกัน [รายงานแพตช์](evidence/2026-12-08-hiscore-glyph-c/patch.json) · [ตัวแมป LE](../tools/decomp/tools/audit_le_procedures.py)

REA/Ghidra 12.2 ตรวจตัวแปลงเลขที่ ELF `0x245C1` ตัววาดข้อความ `0x24649` ตัวเตรียมตารางอักขระ `0x24626` และตัวโหลด COD `0x24818` ใน Evidence `ev_f533f16cb7602a0468b1214e0a99d3851fb5978500f83e87c2a826ca874e96e2` ส่วน Evidence `ev_0ec27e4942c39d75e4743ffafd51a3c989a000831b15fcad85a00c97e93d2a13` ตรวจทางเข้าหลังแพตช์และ C ที่ ELF `0x15FA2E` กับ `0x15FC71` [REA](evidence/2026-12-08-hiscore-glyph-c/font.rea.json) · [assembly](evidence/2026-12-08-hiscore-glyph-c/font-sites.asm)

| LE object 1 | ไบต์เดิม → ไบต์ใหม่ | การส่งอาร์กิวเมนต์ |
| --- | --- | --- |
| `0x145C1` | `B9 30 30 30 30` → `E9 3A B3 13 00` | EAX เป็นเลข signed 32 บิต EBX เป็นจำนวนหลัก และ EDI ชี้ปลายทาง |
| `0x14653` | `60 57 50 0F B6 00` → `E9 8B B2 13 00 90` | EAX ชี้ข้อความและ EDI ชี้ปลายทาง จุดความกว้างฟอนต์และตารางเลือกตัวอักษรเหมือนทางเรียก LE เดิม |

ช่วง `0x14649` เริ่มด้วย `CMP` ที่มี LE fixup ในอาร์กิวเมนต์ จึงวาง JMP หลังคำสั่งนั้น ตัวแพตช์ตรวจไบต์ก่อนเขียนและปฏิเสธช่วงที่ทับ fixup โค้ด C ของหน้าคะแนนเรียกรูทีนวาดโดยตรง ส่วนจุดเรียกเดิมรวมถึงตัวแสดงเลขจับเวลาวิ่งผ่านตัวเชื่อมที่คำนวณฐานจริงด้วย `call/pop` [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ไบต์ก่อนและหลัง](evidence/2026-12-08-hiscore-glyph-c/patch.json)

รูทีนใช้ตัวชี้ฟอนต์ที่ `+0x146A5`, ความกว้างที่ `+0x146A9`, จำนวนรายการที่ `+0x146AD` และตารางแปลงไบต์เป็นดัชนีที่ `+0x146B1` แต่ละรายการ COD มีสอง DWORD แบบ little-endian ชี้ไปยังพิกเซลและคำสั่งโดยนับจากท้ายตาราง ตัววาด C ตีความ `47` และ `83 C7 n` เป็นพิกเซลที่เว้น `A4` และ `A5` เป็นการคัดหนึ่งและสี่ไบต์ `03 FA` เป็นการลงแถว และ `C3` เป็นจุดจบ พิกเซลที่เว้นคงค่าจากพื้นหลังในบัฟเฟอร์ปลายทาง ข้อความวาดไบต์แรกแล้วหยุดเมื่อไบต์ถัดไปเป็นศูนย์หรือมีบิตสูง รูทีนเลขเติมศูนย์ตามจำนวนหลัก คงเครื่องหมายลบ และใช้อักขระ `FFh` จบข้อความ

การตรวจไฟล์จริงยืนยันฟอนต์ 8×8 จำนวน 99 รายการและ 16×16 จำนวน 43 รายการที่ใช้ในหน้าคะแนน รวมฟอนต์ 8×16 จำนวน 11 รายการที่ตัวโหลดอ่านและโพรบเรียกทดสอบ รอบสำรวจแรกใช้สมมติฐานว่าฟอนต์ 8×16 มี 99 รายการและอ่านเลยบัฟเฟอร์เมื่อถอดคำสั่ง หลังแก้ขนาดตารางเป็น 11 รายการ ทุกแถวมีความกว้าง 8 พิกเซลและจบที่ 16 แถวครบ [ขนาด แฮช และจำนวนคำสั่งของฟอนต์](evidence/2026-12-08-hiscore-glyph-c/font-assets.json)

## ผลตรวจใน DOSBox

- ตารางคะแนนเดิม ตารางเวลาทดสอบ และกรณีสร้างไฟล์คะแนนใหม่ ให้ดัชนีพิกเซลใน RAM ตรงทั้งสี่หน้า และ VGA 320×200 กับ DAC ตรงทุกไบต์ในจุดตรวจที่ตรึงหน้า หน้าทดสอบทั้งสี่คือ Rookie, Amateur, Pro Am และ Pro [ข้อมูลเดิม](evidence/2026-12-08-hiscore-glyph-c/existing-report.json) · [ตารางทดสอบ](evidence/2026-12-08-hiscore-glyph-c/varied-report.json) · [สร้างไฟล์ใหม่](evidence/2026-12-08-hiscore-glyph-c/missing-report.json)
- โพรบเรียกจุดเข้า LE ของตัววาดโดยตรง ทดสอบ 153 ช่องตัวอักษรและเลข 9 กรณีบนพื้นหลัง `7Dh` ครอบคลุมศูนย์ เลขติดลบ เลขเกินจำนวนหลัก และขอบเขต signed 32 บิต บัฟเฟอร์ RAM ขนาด 64,000 ไบต์ตรงกับอ้างอิงทุกพิกเซล [รายงานผล](evidence/2026-12-08-hiscore-glyph-c/existing-report.json) · [ข้อมูลจับและบัฟเฟอร์ทดสอบ](evidence/2026-12-08-hiscore-glyph-c/captures.tar.gz)
- รอบปล่อยเลื่อนหน้าตามเวลาจริงยืนยันการเปลี่ยนหน้าและรับ Escape รอบเปิดเกมเต็มเส้นทางใช้ `HISCORE.EXE` ผลบิลด์จริง ตรวจไฟล์คะแนนและสถานะ DOS 0 ก่อน `RALLY` เปิด `START` [เลื่อนหน้าตามเวลา](evidence/2026-12-08-hiscore-glyph-c/natural-report.json) · [บิลด์ใช้งานจริง](evidence/2026-12-08-hiscore-glyph-c/release-report.json)

ภาพ VGA ออกหลังคัดลอกเข้าหน่วยความจำวิดีโอที่จุดตรวจเฟรม 40–43 เก็บ DAC พร้อมดัชนีพิกเซล ภาพก่อนเฟดถูกจับเมื่อโพรบพบ Escape ในรอบเลื่อนตามเวลาจริง [Rookie](evidence/2026-12-08-hiscore-glyph-c/rookie.png) · [Amateur](evidence/2026-12-08-hiscore-glyph-c/amateur.png) · [Pro Am](evidence/2026-12-08-hiscore-glyph-c/pro-am.png) · [Pro](evidence/2026-12-08-hiscore-glyph-c/pro.png) · [ก่อนเฟดกลับ START](evidence/2026-12-08-hiscore-glyph-c/before-escape-fade.png)

## ทำซ้ำ

ใช้ชุดเกม WAV ที่เตรียมแล้ว GCC, GNU Binutils, Python 3 พร้อม Pillow และ DOSBox Staging 0.83.1 (8888e) อินพุตหลักคือ `WorldRal/HISCORE/HISCORE.EXE` กับฟอนต์ใน `wrf/DATA` ตัวตรวจสร้างสำเนาชุดเกมและผลแต่ละกรณีโดยใช้ `SETUP.CFG` และฮาร์ดแวร์ DOSBox เดียวกันทั้งสองฝั่ง [ตัวตรวจ](../tools/decomp/tools/check_hiscore_dosbox.py) · [โพรบใน DOS](../tools/decomp/tests/hiscore_probe.S)

```sh
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE build/hiscore/glyph-repro
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/hiscore/glyph-repro/HISCORE.EXE build/hiscore/glyph-repro-check
```

ผลคือ `HISCORE.EXE` และ `patch.json` พร้อมรายงาน `PASS` ห้ากรณี แต่ละกรณีที่มีโพรบเก็บ `GLYPHS.OUT`, `PAGES.OUT` และเฟรม `PAGE*.VGA` โดย `GLYPHS.OUT` คือดัชนีพิกเซล 64,000 ไบต์ ส่วน `PAGE*.VGA` เก็บ DAC 768 ไบต์ตามด้วยดัชนีพิกเซล 64,000 ไบต์
