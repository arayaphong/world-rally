# เฟส 1 · สถาปัตยกรรมของเกมหลังแพตช์และลำดับฉาก

2 ธันวาคม 2026 · คำค้น RALLY.EXE, DOS EXEC, A000:FA00, FADE, SPLIT, BIGI, Scotland, re-knowledge

## ผลส่งมอบ

[หน้าเปิด](IMPLEMENTATION_LOG/docs/README.md) มีผังจากตัวเปิดเกมไปถึงตัวควบคุม โปรแกรมฉาก หน่วยความจำร่วม ทรัพยากร และอุปกรณ์ [บทตัวควบคุม](IMPLEMENTATION_LOG/docs/architecture/game-runtime.md) ระบุวิธีเรียก DOS และถอดตารางสถานะจากไฟล์ [บทโปรแกรมฉาก](IMPLEMENTATION_LOG/docs/scenes/README.md) อธิบายหน้าที่ของโปรแกรมแต่ละตัวพร้อมไฟล์ที่ใช้และทางส่งต่อ ทั้งสามหน้าอ่านได้จาก checkout ของ `re-knowledge` โดยตรง บันทึกในสาขาท้องถิ่นที่ `41141aa` ดู [แผนและเกณฑ์ของเฟส](RE_KNOWLEDGE_DOCS_PLAN.md)

## หลักฐานที่ใช้และวิธีตรวจซ้ำ

- **รุ่นเกม** SHA-256 ของ `prepare-world-rally.pyz` คือ `4d58dcc4f91da4291befc806870f38a57ffe8e3001f73c504351800078aff12f` อ่าน `manifest.json` ใน zipapp แล้วเทียบค่า `patches[name].patched_sha256` กับไฟล์ `WorldRal/<name>` ทั้ง 9 ตัว ตรงกันทุกไฟล์ รวมถึง `ROAD.EXE` ที่ใช้จับเสียง Scotland ตัวควบคุม `RALLY.EXE` มี SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b`
- **ลำดับขณะรัน** เก็บสำเนา [trace ของชุดแพตช์](logs/re-knowledge-phase-1-open.trace) จากการทดลองก่อนหน้า มี 159 บรรทัด SHA-256 `c52549dfe327ebbac708966b5286a27de40c0cb87d4eb805862bb0c1776f7e2f` หา `WorldRal/.*\.EXE` ตามลำดับแล้วรวมการเปิด EXE เดิมที่ติดกัน จะได้ RALLY → SETUP → FADE → SPLIT → BIGI → START → INTRO2 → BOINK → ROAD ไฟล์ที่เปิดระหว่าง EXE แต่ละคู่ระบุทรัพยากรของฉากนั้น ในการเข้า Scotland พบ TRACK12, TRACK15 และ TRACK05 ตามลำดับ ผลการได้ยินเพลงใน BIGI มี [การทดสอบต้นเพลงด้วยโทน](2026-12-02-wav-solo.md) ส่วนเพลงกับเสียงเครื่องยนต์ในสนามมี [ผลจับเสียงของชุดพร้อมเล่น](logs/zip-to-playable/no-cd-race.json)
- **ภาพโลโก้** ใช้รูปแบบและตำแหน่งในบทโปรแกรมฉากถอดสองระเบียนจาก `WorldRal/LOGO/LOGO.DAT` และหนึ่งภาพจาก `wrf/LOGO/SPLIT.RAW` การอ่านพิกเซลระบุตัวตนของภาพ ส่วน trace ระบุว่าโปรแกรมเปิดไฟล์เมื่อใด หลักฐานชุดนี้ยังบอกวิธีเฟดสีของ FADE ไม่ได้
- **ตัวควบคุม** จากโฟลเดอร์เกม ใช้ `objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00` กับ `WorldRal/RALLY.EXE` แล้วจำกัดช่วงด้วย `--start-address` และ `--stop-address` ตรวจช่วง `0x108FD–0x1093F` สำหรับการคัดลอกสถานะ, `0x109EB–0x10AAE` สำหรับ DOS EXEC และรหัสออก, `0x10C87–0x10CBE` สำหรับการเปลี่ยนค่า 6 ไปขั้นจัดอันดับ 11 และ `0x10F7F–0x1105D` สำหรับลูปตัวควบคุม ดู [หลักฐาน REA เดิม](logs/rally-dispatch-rea.json) และ [คำอธิบายทางออกของ ROAD](2026-12-02-road-race-flow.md) การคืนผลหลังเข้าเส้นชัยมีหลักฐานจากโค้ด รอบ Scotland ที่บันทึกครอบคลุมช่วงเข้าแข่งและขับ
- **จำนวนขั้นกับจำนวน EXE** อ่านตาราง 16 word ที่ file offset `0x6F3` เทียบกับโค้ดช่วง `0x10E72–0x10F7F` และชื่อ ASCII ที่ file offset `0x793`, `0x7A1`, `0x7E2`, `0x7F5` ขั้น 9 กับ 10 เรียก FADE เหมือนกันแต่เลือกขั้นต่อไปต่างกัน ส่วน 14 กับ 15 อ้างชื่อ SCINIT และ SCUNINIT ตามลำดับ ตรวจรายการ `installed` ใน manifest แล้วไม่มีไฟล์สองตัวนี้

## ตรวจและนำสามหน้าไปใช้ซ้ำ

ใช้ Python 3.9 ขึ้นไปและ [สคริปต์ตรวจเฟส 1](../scripts/verify_re_knowledge_docs.py) คำสั่งแรกอ่าน `IMPLEMENTATION_LOG/docs/` ในโฟลเดอร์งาน คำสั่งที่สองคัดลอกสามหน้าที่ผ่านการตรวจไปยังโฟลเดอร์เอกสารที่ระบุแล้วตรวจอีกครั้ง เปลี่ยนพาธปลายทางให้ตรงกับ checkout ที่ต้องการ

```sh
python3 scripts/verify_re_knowledge_docs.py --phase 1
python3 scripts/verify_re_knowledge_docs.py --phase 1 --copy-to /path/to/re-knowledge/docs
```

สคริปต์อ่าน UTF-8 ตรวจลิงก์ภายในและชื่อจุดอ้างอิง ตรวจว่าเดินจากสารบัญไปถึงครบสามหน้า และคัดเฉพาะสามพาธของเฟส ทดสอบเอกสารจริงผ่านทั้งในโฟลเดอร์งานและ checkout ได้ **3 หน้า 11 ลิงก์** ทดสอบเปลี่ยนลิงก์ในสำเนาครั้งหนึ่งให้ชี้ anchor ที่ไม่มี และอีกครั้งให้ชี้ไปร่างของเฟสถัดไป สคริปต์แจ้งข้อผิดพลาดทั้งสองครั้ง ผัง Mermaid ผ่านการเรนเดอร์เป็น SVG 8 โหนดด้วย Chromium headless

## สร้างไฟล์กลับจากบันทึก

[Unified diff ของสามหน้าและสคริปต์](2026-12-02-re-knowledge-phase-1.patch) เก็บข้อความเต็มเทียบกับชุดส่งมอบก่อนเริ่มเฟสที่ยังไม่มีทั้งสี่ไฟล์ ใช้คำสั่งจากรากโฟลเดอร์งานเพื่อสร้างกลับในโฟลเดอร์ว่างด้วย GNU patch และตรวจผลได้โดยไม่ต้องมีประวัติ Git

```sh
phase_dir=$(mktemp -d)
patch --batch -s -d "$phase_dir" -p1 < IMPLEMENTATION_LOG/2026-12-02-re-knowledge-phase-1.patch
python3 "$phase_dir/scripts/verify_re_knowledge_docs.py" --phase 1
```

ทดสอบสร้างกลับด้วยวิธีนี้แล้ว ทั้งสี่ไฟล์ตรงกับไฟล์ส่งมอบทุกไบต์ และสคริปต์ตรวจสารบัญกับลิงก์ผ่าน
