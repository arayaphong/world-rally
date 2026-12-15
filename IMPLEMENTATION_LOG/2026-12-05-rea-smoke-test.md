# ตรวจการทำงานของ REA กับ FADE.EXE

5 ธันวาคม 2026 · คำค้น REA MCP, Ghidra, smoke test, DOS MZ, FADE.EXE, VGA vertical retrace

ทดสอบว่า Codex เรียก REA ผ่าน MCP และถอดรูทีนจากไฟล์เกมได้ โดยใช้ `WorldRal/LOGO/FADE.EXE` ที่คลาย LZEXE แล้ว SHA-256 `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` เลือกรูทีนรอ VGA vertical retrace ที่มีผลอ้างอิงเดิมเพื่อให้เทียบผลได้ทันที [ผลถอดและ assembly รอบก่อน](2026-12-05-fade-rea-decompile.md)

## วิธีทำซ้ำและผลที่ตรวจได้

1. เรียก `binary_session({})` ผลยืนยันว่า MCP ตอบสนองด้วย REA `6.10.1` และรายงานว่า Ghidra พร้อมใช้งาน ขณะเริ่มทดสอบยังไม่มีเป้าหมายเปิดอยู่
2. เรียก `open_binary` ด้วยพาธเต็มของไฟล์และ `provider_id: "ghidra"` ผลระบุ `dos-mz` และ `x86` ค่า SHA-256 ตรงกับ `sha256sum WorldRal/LOGO/FADE.EXE`
3. เรียก `procedure_pseudo_code({procedure: "file-offset:0x4e8"})` ผลจาก Ghidra `12.2` โหมด `x86:LE:16:Real Mode` แปลงตำแหน่งเป็น `0x102a8` และคืน pseudo-C ของ `FUN_1000_02a0` ที่เริ่ม `0x102a0` หรือ file offset `0x4e0` ตัวถอดแสดงลูปอ่าน bit 3 ของพอร์ตจนขึ้นแล้วลง ตรงกับผลอ้างอิง Evidence ID `ev_1a6d4170f2540455c408cad18083538fd9796f0ec4e9843cd80187a78a9b9bbf`
4. เรียก `close_binary({})` แล้วใช้ `reset_investigation` พร้อม `save_path` เพื่อเก็บหลักฐาน ผลระบุว่าบันทึก 1 รายการและไม่มีเป้าหมายค้าง [ชุดหลักฐาน REA](evidence/2026-12-05-rea-smoke-test.rea.json)

ผลนี้ยืนยันเส้นทางจาก Codex ผ่าน REA MCP ไปถึง Ghidra สำหรับการถอดโค้ด DOS MZ แบบ static หนึ่งรูทีน จุดตรวจของรอบนี้คือ pseudo-C และชุดหลักฐาน JSON การทดสอบพฤติกรรมขณะเกมรันอยู่นอกขอบเขตของรอบนี้
