# อัปเดตเอกสารการโหลด FADE.EXE ในชุดพร้อมเล่น

4 ธันวาคม 2026 · คำค้น FADE.EXE, LZEXE 0.91, DOS MZ, relocation, rally, manifest รุ่น 3

หน้าฉากเปิดและภาคผนวกมีข้อมูล MZ ที่คลายแล้ว แต่คำอธิบายการเปิดเกมยังชี้ไปที่ชุด DOSBox ก่อนหน้า จึงปรับสารบัญ แผนผัง และคำอธิบายรากไดรฟ์ `C:` ให้ตรงกับชุดที่ `prepare-world-rally.pyz` ติดตั้งและ `run.sh` เปิดผ่าน `rally` ระบุที่มาของผลวัดเสียง DOSBox ไว้กับรุ่นที่ใช้วัด [สารบัญ](IMPLEMENTATION_LOG/docs/README.md) · [ลำดับเปิดเกม](IMPLEMENTATION_LOG/docs/architecture/game-runtime.md) · [ตำแหน่งไฟล์](IMPLEMENTATION_LOG/docs/subsystems/resource-loading.md)

หน้าฉากเปิดระบุพาธที่ RALLY เรียกและรหัสคืนก่อนส่งต่อไป SPLIT ภาคผนวกระบุจุดเข้า `0000:0CC8h` ตาราง relocation 136 รายการที่ file offset `0x1C` และไบต์ `E9 A4 00` ที่ `0xF08` พร้อมคำสั่งตรวจจากชุดพร้อมเล่นและลิงก์จากสารบัญ [ฉากเปิด](IMPLEMENTATION_LOG/docs/scenes/README.md#opening) · [หัว MZ และ relocation](IMPLEMENTATION_LOG/docs/evidence.md#fade)

เมื่อทบทวนตามแผนเอกสารพบว่าฉบับแรกใส่ขั้นตอนตรวจ manifest รุ่น 3 การอ่าน ZIP และแทร็ก 1 รวมถึงผลลัพธ์สองสำเนาไว้ในภาคผนวก จึงนำรายละเอียดการเตรียมเกมเหล่านี้ออกจาก `IMPLEMENTATION_LOG/docs/` รายละเอียดและคำสั่งทำซ้ำอยู่ในบันทึกการถอด LZEXE ภาคผนวกของ `IMPLEMENTATION_LOG/docs/` ใช้ผลจากตัวคลายเดิมเป็นค่าฐานสำหรับเทียบ RAM ตอนรัน `FADE.EXE` ของชุดพร้อมเล่น [ขอบเขตแผนเอกสาร](RE_KNOWLEDGE_DOCS_PLAN.md#ขอบเขตและจุดจบ) · [หลักฐานและวิธีสร้างซ้ำ](2026-12-04-remove-lzexe.md) · [บันทึกก่อนถอด LZEXE](2026-12-03-fade-lzexe-docs.md)

ตรวจทานการอ้าง `.pyz` อีกครั้งและนำชื่อกับ SHA-256 ของตัวติดตั้งออกจากภาคผนวก รวมถึงชื่อในบทเสียง ภาคผนวกใช้อ้างอิง SHA-256 ของไฟล์เกมโดยตรง ส่วนบทเสียงระบุ DOSBox Staging 0.83.1 ที่ใช้จับเสียง ตรวจทั้งโฟลเดอร์ด้วย `rg -n -F '.pyz' docs` แล้วไม่พบข้อความตรงกัน [รุ่นอ้างอิง](IMPLEMENTATION_LOG/docs/evidence.md#versions) · [ระบบเสียง](IMPLEMENTATION_LOG/docs/subsystems/sound.md)

## วิธีตรวจและผล

- `python3 scripts/verify_re_knowledge_docs.py --phase 4` ผ่าน 9 หน้าและ 88 ลิงก์ภายใน `git diff --check` ผ่าน
- รัน `sha256sum -c` ตามสองชุดคำสั่งในภาคผนวกฉบับสุดท้าย ผ่านครบ 43 รายการ ในรอบตรวจการติดตั้ง โหลด `unpack_fade.py` จากภายใน `.pyz` โดยตรงและตรวจ manifest กับ ZIP ต้นทาง ผลที่คลายตรงทุกไบต์กับ `WorldRal/LOGO/FADE.EXE` และ `wrf/LOGO/FADE.EXE`
- รัน `python3 scripts/verify_runner.py --step` กับ `2.2`, `2.4`, `2.5` และ `2.11` ผ่านครบ ตรวจ relocation ที่ `1283h` และ `1291h` พิกเซลและพาเลต VGA ของทั้งสองโลโก้ รหัสคืนที่ RALLY ใช้เรียก SPLIT และการมาถึงเมนู START ตามลำดับ `2 → 10 → 8 → 5 → 1`
- ตรวจตัวกรอง trace จาก `IMPLEMENTATION_LOG/docs/evidence.md` กับ `logs/re-knowledge-phase-4-open.trace` ได้ 69 บรรทัด แปลงพาธใน trace เป็นพาธสัมบูรณ์เพื่อทดสอบรูปแบบของตัวรันแล้วได้จำนวนเดิม รอบนี้ใช้ trace ที่บันทึกไว้เพราะสภาพแวดล้อมไม่มี `strace`

จุดตรวจของงานเอกสารคือแฮชของไฟล์และผลจากชุดตรวจตัวรัน จุดเก็บเฟรม VGA ของฉากเปิดอยู่ในบันทึกงานถอด LZEXE [จุดเก็บเฟรม](2026-12-03-runner-phase-screenshots.md) · [diff ของเอกสารรอบนี้](2026-12-04-remove-lzexe-docs.patch)
