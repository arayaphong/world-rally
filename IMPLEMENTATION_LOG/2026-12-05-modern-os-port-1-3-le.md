# Modern OS Port 1.3 · บัญชีฟังก์ชัน 32 บิตของ EXE แบบ LE

5 ธันวาคม 2026 · `modern-os-port` · คำค้น LE, PMODE/W, Ghidra, object table, page map, fixup, indirect call · [แผนขั้น 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน)

Ghidra พบจุดเข้าฟังก์ชัน **1,850 จุดใน 13 ไบนารี LE** รวม thunk 45 จุด และพบคำสั่งเรียกหรือกระโดดแบบ indirect ที่ยังไม่รู้เป้าหมาย 781 จุด รายงานผูกพาธและ SHA-256 ของแต่ละ EXE กับไฟล์ CSV ซึ่งระบุพิกัด Ghidra, offset ภายใน LE object 1, file offset และช่วงคำสั่งที่ Ghidra จัดไว้ในแต่ละฟังก์ชัน บัญชีรวมตรวจแฮชครบ 30 พาธของทั้ง 15 ไบนารี รวมผล FADE ที่มี C ผ่านการทดสอบแล้ว 4 รูทีน [รายงาน LE และชื่อไฟล์ CSV](evidence/2026-12-05-modern-os-port-1-3-le/le-procedures.json) · [บัญชีรวม](evidence/2026-12-05-modern-os-port-1-3-le/coverage.json) · [ผลทดสอบ FADE](2026-12-05-modern-os-port-1-3-far-memory.md)

## การโหลดสำหรับตรวจใน Ghidra

REA ไม่รับ MZ ที่มี LE ต่อท้าย จึงอ่าน header, object table, page map และ fixup โดยตรงจากไฟล์ที่ผ่านการตรวจ SHA-256 แล้ว ทั้ง 13 ไฟล์ใช้ file-backed pages ขนาด 4 KiB แบบเรียงต่อกันสำหรับ object 1 และใช้ object 2 สำหรับสแตก โค้ดโหลดที่ฐานอ้างอิง `0x10000` และรองรับ internal fixup แบบ absolute dword ของ object 1 ที่ใช้ target offset ขนาด 16 หรือ 32 บิต ตรวจทั้งช่วงข้อมูลและชนิด fixup ก่อนอ่าน พบรหัส relocation ที่ไม่ซ้ำกัน 26,824 ตำแหน่ง และรายการข้ามขอบหน้าซึ่งบันทึกซ้ำ 16 รายการ สำหรับ HISORT ส่วนท้าย 31 ไบต์ของ object มีขนาดในหน่วยความจำมากกว่าขนาดข้อมูลบนดิสก์ จึงเติมศูนย์โดยไม่มี file offset [ผลที่ REA ปฏิเสธ ROAD](evidence/2026-12-05-modern-os-port-1-3-coverage/road-le-open.json) · [ตัวอ่าน LE](../tools/decomp/tools/le_image.py) · [ขนาดและ fixup รายไฟล์](evidence/2026-12-05-modern-os-port-1-3-le/le-procedures.json)

ใช้ GNU Binutils 2.47 ทำ ELF ชั่วคราวที่ระบุจุดเข้า x86 32 บิตและช่วงสแตกให้ Ghidra 12.2 DEV วิเคราะห์แบบ headless จัด object 1 เป็นช่วงที่อ่าน เขียน และรันได้เพื่อรองรับโค้ดและข้อมูลที่วางรวมกันใน flat address space ของ PMODE/W พิกัดที่เก็บใน CSV เป็น offset ของ object เดิมหรือพิกัดใน ELF สำหรับตรวจ การโหลดสแตกจริงขึ้นกับ PMODE/W และ DOS [สคริปต์วิเคราะห์](../tools/decomp/tools/audit_le_procedures.py) · [สคริปต์ส่งออกจาก Ghidra](../tools/decomp/tools/ghidra/ExportLeProcedures.java) · [บันทึกผล Ghidra](evidence/2026-12-05-modern-os-port-1-3-le/headless-summary.log)

## ผลตรวจและข้อจำกัด

- ตรวจ `HISCORE.EXE` ต่อจนย้ายทางอ่านคะแนน วาดตารางและฉากหลัง และควบคุมเลื่อนหน้ากับ Escape เป็น C พร้อมผล DOSBox จากเมนู START และแฮชผลบิลด์ [ดัชนีและผลตรวจ HISCORE](2026-12-08-hiscore-c.md)
- เทียบกับ trace เปิดเกมถึง Scotland ได้ตรงทั้ง 7 โมดูลที่ผ่าน protected-mode entry โดยตรวจ entry offset, EIP หลังโหลด, เป้าหมาย JMP แรก และค่า fixup แรกเมื่อคำนวณจาก runtime base ตัวอย่าง ROAD แฮช `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ข้อมูล object เริ่มที่ file offset `0xDE00` จุดเข้า object offset `0` กระโดดไป `0x2289D` และ fixup ที่ `+0x1F` ชี้ไป `+0x159` หรือ `0x101159` ใน trace [trace อ้างอิง](evidence/2026-12-05-modern-os-port-1-1/race/boot-to-scotland.trace) · [รายงาน ROAD](evidence/2026-12-05-modern-os-port-1-3-le/ROAD-procedures.csv)
- ทดสอบ ROAD ฉบับในหน่วยความจำที่แก้ข้อมูล 9 แบบ ตัวอ่านปฏิเสธทั้งลายเซ็นผิด ขนาดเพจผิด ขอบเขตผิด และ fixup ที่ไม่รองรับ ไฟล์เกมจริงใช้เพื่ออ่านและตรวจแฮช [สคริปต์ทดสอบ](../tools/decomp/tests/check_le_image.py) · [ผลทดสอบ](evidence/2026-12-05-modern-os-port-1-3-le/parser-checks.txt)
- รันซ้ำจากชุดที่เตรียมใหม่และจากโฟลเดอร์งาน ได้พิกัดจุดเข้าและคำสั่ง indirect ตรงกันทั้ง 13 ไฟล์ แต่ Ghidra กำหนดช่วงคำสั่งของบางฟังก์ชันต่างกัน รอบ 4 CPU พบที่ GOV `0x31D13` และรอบ 1 CPU ที่ CREDITS `0x32567` กับ START `0x320AF` ใช้คำสั่งแบบ CPU เดียวและส่งไฟล์เข้า Ghidra ตามลำดับชื่อสำหรับรอบที่เก็บใน repo ช่วงคำสั่งที่ต่างกันยังต้องอาศัยการตรวจ control flow เพิ่ม [ผลเทียบการรันซ้ำ](evidence/2026-12-05-modern-os-port-1-3-le/repeatability.json)
- Ghidra รายงานบางคำขออ่านนอกช่วง image ที่ `0x6D73615C` ระหว่าง auto-analysis ข้อมูลนี้และ indirect ที่ยังไม่รู้เป้าหมายจำกัดความครบของบัญชี จุดตรวจรอบนี้เป็นรายงานตำแหน่งและ trace การเข้าโค้ด 32 บิต จึงไม่มีเฟรมภาพใหม่ [ข้อความเตือนของ Ghidra](evidence/2026-12-05-modern-os-port-1-3-le/headless-summary.log)

## ทำซ้ำ

ใช้ชุดเกมที่เตรียมตาม [ขั้น 1.1](2026-12-05-modern-os-port-1-1.md#วิธีทำซ้ำ), Python 3, GNU Binutils และ Ghidra ที่มี headless analyzer คำสั่งสร้าง log, บัญชี CSV รายโมดูลและ `le-procedures.json` ในไดเรกทอรีใหม่

```sh
wrf_game=/tmp/wrf-prepared
wrf_log=IMPLEMENTATION_LOG/evidence
wrf_out=/tmp/wrf-le-audit
python3 -B tools/decomp/tools/audit_le_procedures.py \
    "$wrf_game" "$wrf_log/2026-12-05-modern-os-port-1-1/inventory.json" /opt/ghidra "$wrf_out" \
    --reference-trace "$wrf_log/2026-12-05-modern-os-port-1-1/race/boot-to-scotland.trace"
python3 -B tools/decomp/tests/check_le_image.py "$wrf_game/WorldRal/ROAD.EXE"
python3 -B tools/decomp/tools/audit_procedures.py "$wrf_game" \
    "$wrf_log/2026-12-05-modern-os-port-1-1/inventory.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-3/fade.rea.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-3-coverage/rally.rea.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-2/palette-tests.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-3/retrace-tests.json" "$wrf_out/coverage.json" \
    --le-inventory "$wrf_out/le-procedures.json" \
    --far-memory-report "$wrf_log/2026-12-05-modern-os-port-1-3-far-memory/far-memory-tests.json"
```
