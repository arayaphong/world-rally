# 1.3.10 · ตรวจไฟล์คะแนนผิดรูปแบบและทางเรียกของ HISCORE

9 ธันวาคม 2026 · คำค้น `HISCORE.DAT`, `HISCORE.EXE`, short read, score records, LE, IRQ0, IRQ1, VGA shared state · [แผนหลัก](MODERN_OS_PORT_PLAN.md) · [ซอร์สและหลักฐาน HISCORE](2026-12-08-hiscore-c.md)

## ตัวอ่านคะแนน

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` อ้างอิงจากชุด WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| `HISCORE.EXE` บิลด์ C ก่อนแก้ตัวอ่าน | `a1c506532204ca67cabe55541a3faa66dce8d03feb702d1ef823abff6b1c7b02` |
| `HISCORE.EXE` บิลด์ C หลังแก้ตัวอ่าน | `f855a36928ad8e8e565ef048189384a8a80916794d08d605b21c1528a356a616` |
| ELF สำหรับ REA อ้างอิง | `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` |
| ELF สำหรับ REA บิลด์ C | `e0a3d0f125354e4c18659e838c83e105262a38911d4c16fa21438e855fd46d14` |

ตารางมี 64 ระเบียน ระเบียนละ 8 ไบต์ ได้แก่ดัชนีธงประเทศ ชื่อ 3 ไบต์ และเวลา little-endian 32 บิต รอบทดลองไฟล์ว่างบน EXE อ้างอิงและบิลด์ C ก่อนแก้พบคำเตือน `Illegal read` ทั้งคู่และได้ภาพที่บางจุดต่างกัน ใน LE ตัวอ่าน `0x449c3` เลื่อนตัวชี้จองหน่วยความจำตามความยาวไฟล์ ก่อนที่ `0x4492d` จะจองพื้นที่ต่อกันให้ `PORT16.RAW` ขณะที่ตัววาดอ่านตารางครบ 64 ระเบียน การอ่านส่วนท้ายของตารางสั้นจึงทับช่วงข้อมูลทรัพยากร [ผลทดลองครั้งแรก](evidence/2026-12-09-hiscore-score-audit/initial-empty.json) · [REA อ้างอิง](evidence/2026-12-09-hiscore-score-audit/reference.rea.json)

ตัวอ่าน C ที่ `0x14fada` จองพื้นที่ 512 ไบต์และใช้จำนวนไบต์ที่ DOS อ่านได้จริง เก็บข้อมูลของแต่ละระเบียนเมื่อครบ 8 ไบต์และดัชนีประเทศอยู่ในช่วง 0–7 ส่วนที่เหลือใช้ระเบียนตำแหน่งเดียวกันจากตารางเริ่มต้นที่ `0x24335` อ่านสูงสุด 512 ไบต์และเก็บไฟล์คะแนนที่เปิดได้ตามเดิม การสร้างไฟล์ใหม่เมื่อไฟล์หายใช้ DOS `INT 21h AH=5Bh` ซึ่งสร้างได้เมื่อชื่อไฟล์ยังไม่มีอยู่ เลิกเรียกตัวเชื่อม DOS open และ seek เดิมในตัวอ่านคะแนน ส่วนรูทีนโหลดทรัพยากรยังใช้ ABI ของ LE จุดเข้า `0x45a4b` เรียก C ผ่าน `0x14f820` และ LE fixup ทั้ง 1,327 รายการเท่ากันก่อนและหลังแพตช์ [C](../tools/decomp/src/dos/hiscore.c) · [ตัวเชื่อม](../tools/decomp/src/dos/hiscore_abi.S) · [ไบต์แพตช์และสัญลักษณ์](evidence/2026-12-09-hiscore-score-audit/patch.json) · [REA บิลด์ C](evidence/2026-12-09-hiscore-score-audit/candidate.rea.json)

## ผล DOSBox

ในการเทียบกรณีผิดรูปแบบ บิลด์ C อ่านไฟล์ทดสอบตามที่ระบุ ส่วน EXE อ้างอิงอ่านตาราง 512 ไบต์ที่มีระเบียนตรงกับผลที่ต้องการ ตรวจไบต์ในหน่วยความจำทั้งหลังอ่านและหลังวาด ตรวจดัชนีพิกเซล VGA และ DAC 6 จุดต่อกรณี และตรวจบล็อกสถานะ 219 ไบต์ก่อนเริ่มฉากกับหลังคืนให้ RALLY โพรบเฝ้าดู RALLY เปิด START อีกครั้งหลัง HISCORE คืน DOS 0 [รายงานชุดไฟล์ผิดรูปแบบ](evidence/2026-12-09-hiscore-score-audit/malformed-report.json)

| อินพุต | ผลในบิลด์ C |
| --- | --- |
| ไฟล์ว่าง 0 ไบต์ | แสดงคะแนนเริ่มต้นทั้ง 64 ระเบียน |
| ไฟล์ 19 ไบต์ | แสดง 2 ระเบียนแรกจากไฟล์ เติม 62 ระเบียนเริ่มต้น |
| ไฟล์ 511 ไบต์ | แสดง 63 ระเบียนแรกจากไฟล์ เติมระเบียนสุดท้าย |
| ชื่อมีอักขระควบคุมหรือไบต์จบชื่อก่อนกำหนด | รูทีนตัวอักษรแสดงผลตรงกับ EXE อ้างอิง |
| ระเบียนที่มีดัชนีประเทศนอกช่วง | แทนระเบียนนั้นด้วยค่าเริ่มต้น |
| ไฟล์ 519 ไบต์ | แสดง 64 ระเบียนจาก 512 ไบต์แรก |

ผ่านทั้งหกกรณี ไฟล์ทดสอบคงค่าเดิม และภาพตรงกับตารางอ้างอิงทั้ง 36 จุด ทั้งสองบิลด์คืนบล็อกสถานะ 219 ไบต์ตรงกับขาเข้าและกลับ START ทุกกรณี ชุดถดถอยเดิมผ่านครบหกกรณี และตรวจเสียง `TRACK16.WAV` ผ่านซ้ำกับบิลด์ใหม่ รอบทดสอบเมนูจริงที่รันพร้อมชุดอื่นเปิด START ช้าจนพลาดจังหวะกด Down อัตโนมัติ ผลยืนยันเส้นทางเมนูมาจากการรัน `--case release` แยกซึ่งเข้าหน้าคะแนนและกลับ START ได้ทั้งสองบิลด์ [ผลถดถอย](evidence/2026-12-09-hiscore-score-audit/regression-summary.json) · [ผลทางเมนูจริง](evidence/2026-12-09-hiscore-score-audit/release-report.json) · [ผลตรวจเสียง](evidence/2026-12-09-hiscore-score-audit/audio-regression.json)

## บัญชีทางเรียก

ใช้ REA บน ELF i386 ที่โหลด LE object 1 ที่ฐาน `0x10000` แล้วเทียบสายอ้างอิงจากบัญชี Ghidra เดิมกับ `objdump` โดย `0x10000 + object offset` คือ address ใน REA ผลวิเคราะห์ที่ใช้คือ `ev_d776bbb112dd9c47bb09ae86c9c58a3abe924dff95d328bc5f55b91f08f18a2e` สำหรับอ้างอิงและ `ev_7fcd6d69ab2b9bd693f88d2f3bcc552e4eeab9e87f0eaa0a23e064de162f867b` สำหรับบิลด์ C บัญชีมี 107 รายการจาก Ghidra และเพิ่ม 6 จุดเข้าที่ตรวจจาก assembly ซึ่งรวมตัวจัดการ IRQ ที่ติดตั้งขณะรัน สคริปต์ยืนยันจุดเข้า 9 จุดและจุดเรียก 10 จุดที่เปลี่ยนไป C การตรวจคำสั่งถ่ายการควบคุมทางอ้อม 68 ตำแหน่งรวม software interrupt ที่ Ghidra นับเป็น call, จุดเรียก glyph แบบ `CALL EBX`, ตาราง IRQ0 และการส่งต่อไปยัง IRQ0 vector ที่ DOSBox ให้มา การระบุ operand หรือตารางจากไบนารีอธิบายรูปแบบการส่งต่อ ส่วนเงื่อนไขรันจริงของแต่ละแขนงยังต้องอาศัยกรณีทดสอบ [บัญชีรายจุด](evidence/2026-12-09-hiscore-score-audit/procedures.csv) · [รายการ indirect](evidence/2026-12-09-hiscore-score-audit/indirect.csv) · [ผลตรวจไบนารี](evidence/2026-12-09-hiscore-score-audit/coverage.json) · [assembly รูทีนที่เหลือ](evidence/2026-12-09-hiscore-score-audit/retained-sites.asm)

| งานที่ยังอยู่ใน LE | จุดและหลักฐาน |
| --- | --- |
| เริ่มและจบฉาก | `0x4e69c` เตรียม Mode 13h, arena และตัวชี้ภาพ `0x22b79` คุมลูปกับสถานะคืน DOS `0x4e701` จัดลำดับเฟรมและไปทางจบเมื่อ carry ถูกตั้ง |
| โหลดทรัพยากร | `0x1461c` สร้างตารางแปลงอักขระ และ `0x14818` โหลดไฟล์ COD ห้าไฟล์ `0x45bca` โหลด `FLG_TILE.RAW` และตั้งตัวชี้ฉากหลัง `0x4492d` โหลด `PORT16.RAW` แล้วสร้างตัวชี้ธงและ tile ทั้งสองไฟล์ RAW เปิดจริงใน DOSBox |
| ล้างภาพและคัดสถานะ | `0x4e5db` ล้างภาพ RAM 64,000 ไบต์ `0x242e9` กับ `0x2430f` รับและคืนสถานะ 219 ไบต์หลังบริเวณ VGA หลัก โพรบตรวจไบต์ขาเข้าและขาออกครบ |
| บริการ DOS และฮาร์ดแวร์ | `0x6e0`, `0x72c`, `0x757`, `0x22db1` ยังจัดการ PIT และ IRQ0 ส่วน IRQ1 แปล scan code ใน C และคืนผ่าน PIC/IRET เดิมที่ `0x81e` การเปลี่ยนโฟลเดอร์จากตัวอ่าน C ยังผ่าน `0x2352d` |

สถานะ 1.3.10 ยังเปิดอยู่ บัญชีพบ 15 จุดที่มีงานระดับฉากใน LE และ 22 รายการที่ยังต้องยืนยันความครอบคลุม รวมเส้นทางอุปกรณ์เสริมและโค้ดเดิมที่ผู้เรียกหลักเปลี่ยนไป C แล้ว จุดโหลดทรัพยากรและการจัดสถานะช่วงเข้า–ออกยังเป็นงานย้าย C ที่ตรวจสอบจากทาง High Scores ปกติได้โดยตรง

## ทำซ้ำ

จากรากชุดเกมที่เตรียมแล้ว ใช้ GCC/Binutils, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 เส้นทางปกติใช้ Sound Blaster Pro 2 พอร์ต 220, IRQ 7, DMA 1, protected 60,000 cycles และป้อน Down, Down, Enter และ Escape ให้ DOSBox ใช้ไดเรกทอรีผลลัพธ์ใหม่ทุกครั้ง

```bash
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
out=build/hiscore/score-repro
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE "$out/bin"
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$out/bin/HISCORE.EXE" "$out/malformed" --malformed
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$out/bin/HISCORE.EXE" "$out/regression"
python3 -B tools/decomp/tools/check_hiscore_dosbox_audio.py . "$dosbox" "$out/bin/HISCORE.EXE" "$out/audio"
python3 -B tools/decomp/tools/audit_hiscore_coverage.py WorldRal/HISCORE/HISCORE.EXE \
  "$out/bin/HISCORE.EXE" "$out/bin/patch.json" "$out/coverage"
```

จุดจับภาพสำหรับกรณีไฟล์คะแนน 19 ไบต์อยู่ที่พาเลตและ framebuffer จริงทันทีเมื่อโพรบเห็น Escape ก่อนเริ่มเฟดออก ภาพเป็น VGA 320×200 และอ่านตารางที่เติมจากค่าเริ่มต้นได้ [ภาพก่อนกลับ START](evidence/2026-12-09-hiscore-score-audit/partial-before-escape.png)
