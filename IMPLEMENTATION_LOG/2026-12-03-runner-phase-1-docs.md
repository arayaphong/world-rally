# เติมผลจากเฟส 1 ในเอกสารสถาปัตยกรรมเกม

3 ธันวาคม 2026 · คำค้น SETUP.EXE, PMODE/W, SETUP.CFG, A000:FA00, FADE.EXE

## สิ่งที่เพิ่ม

- บทตัวควบคุมอธิบายเกณฑ์ตรวจหน่วยความจำ DOS และการเลือก FADE เมื่อ RALLY อ่านบล็อก VGA กลับหลัง SETUP จบ [บทตัวควบคุม](IMPLEMENTATION_LOG/docs/architecture/game-runtime.md#shared-state) · [หลักฐานขั้น 1.3](2026-12-03-runner-phase-1-3.md) · [หลักฐานขั้น 1.9](2026-12-03-runner-phase-1-9.md)
- บทฉากเปิดอธิบายว่า PMODE/W เริ่มโค้ด SETUP อย่างไร และ SETUP ใช้จังหวะ PIT/VGA ก่อนอ่าน ล้าง และเขียนไฟล์ตั้งค่า [บทฉากเปิด](IMPLEMENTATION_LOG/docs/scenes/README.md#opening) · [หลักฐานขั้น 1.7](2026-12-03-runner-phase-1-7.md) · [หลักฐานขั้น 1.8](2026-12-03-runner-phase-1-8.md)
- ภาคผนวกผูกคำอธิบายกับ SHA-256, พิกัด MZ/LE, คำสั่งที่อ่านจากไบนารี และเหตุการณ์ที่สังเกตจากการรัน แยกจุดขอ EXEC ของ FADE ออกจากผลเปิดฉากต่อจากการรันเดิม [หลักฐาน SETUP](IMPLEMENTATION_LOG/docs/evidence.md#setup) · [หลักฐานการส่งต่อ](IMPLEMENTATION_LOG/docs/evidence.md#dispatch)

## ตรวจและทำซ้ำ

รันคำสั่ง `od` และ `objdump` ในภาคผนวกกับ `RALLY.EXE` และ `SETUP.EXE` รุ่นที่ระบุในตาราง SHA-256 แล้วพบค่า LE `00000001 0000ff70`, ไบต์ `E9 EF 87 02 00`, การเทียบ `BX` กับ `6400h` และคำสั่งเขียนขั้น `0Ah` ตามเอกสาร ชุดไฟล์อ้างอิงผ่านการตรวจ SHA-256 ทั้ง 13 รายการ

```sh
python3 scripts/verify_re_knowledge_docs.py --phase 4
./scripts/build_runner.sh
python3 scripts/verify_runner.py --step 1.8
python3 scripts/verify_runner.py --step 1.9
```

ตัวตรวจเอกสารผ่าน 9 หน้า 72 ลิงก์ ขั้น 1.8 และ 1.9 ผ่านทั้งคู่ จึงตรวจซ้ำได้ทั้งการเขียนไฟล์จริงกับคำขอเปิด FADE เมื่อใช้ชุดเล่นอ้างอิง

[Unified diff ของเอกสารทั้งสามไฟล์](2026-12-03-runner-phase-1-docs.patch) ใช้กับเอกสารก่อนปรับครั้งนี้ได้ด้วย `patch -p1 < IMPLEMENTATION_LOG/2026-12-03-runner-phase-1-docs.patch` จากรากโฟลเดอร์โปรเจกต์
