# บันทึก LZEXE และสิ่งที่ FADE ใช้ขณะรัน

3 ธันวาคม 2026 · คำค้น FADE.EXE, LZEXE, LZ91, MZ, LOGO.DAT

เพิ่มคำอธิบายไว้กับ `FADE.EXE` ในหัวข้อฉากเปิด เพราะตำแหน่งนี้อธิบายการโหลดฉากโดยตรง ระบุว่า stub สำหรับคลายข้อมูลมากับ EXE และโปรแกรมฉากเปิด `LOGO.DAT` เป็นไฟล์ภาพแยก ภาคผนวกเก็บพิกัดที่ตรวจได้จากไฟล์และคำสั่งอ่านซ้ำ [หัวข้อฉากเปิด](IMPLEMENTATION_LOG/docs/scenes/README.md#opening) · [หลักฐาน LZEXE](IMPLEMENTATION_LOG/docs/evidence.md#fade)

ตรวจไฟล์ SHA-256 `21812675bf6ccecc6265e24d53bb0f8924b09c2713cc1c28b6390a8e4f9c5abd` ด้วย GNU od และ objdump ตามภาคผนวก ยืนยัน `LZ91` ที่ `0x1C`, ไบต์ `50` ที่ `0x408E`, `STD; REP MOVSB` ที่ `0x40A3–0x40A4` และ far jump ที่ `0x41D5` การเปิด `LOGO.DAT` สองครั้งเป็นหลักฐานจาก trace ของชุดพร้อมเล่น ส่วนจุดเข้าสู่โค้ดที่คลายแล้วบนตัวรันจะตรวจในขั้น 2.2 [trace การเปิดไฟล์ บรรทัด 9–11](logs/re-knowledge-phase-4-open.trace) · [แผนเฟส 2](LEAN_GAME_RUNNER_PHASE_2_PLAN.md)

คำสั่ง `python3 scripts/verify_re_knowledge_docs.py --phase 4` ผ่าน 9 หน้าและ 74 ลิงก์ `git diff --check` ผ่าน [Unified diff ของเอกสารสองไฟล์](2026-12-03-fade-lzexe-docs.patch)
