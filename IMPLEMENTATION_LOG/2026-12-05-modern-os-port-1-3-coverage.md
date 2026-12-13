# Modern OS Port 1.3 · ตรวจความครอบคลุมของบัญชีฟังก์ชัน

5 ธันวาคม 2026 · `modern-os-port` · คำค้น DOS MZ, PMODE/W, LE, RALLY dispatch, FADE, Ghidra, procedure inventory · [แผนขั้น 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน)

ตัวตรวจอ่านบัญชีขั้น 1.1 และยืนยันขนาดกับ SHA-256 ของเกมที่เตรียมแล้วครบ 30 พาธ รวม 15 ไบนารี จากนั้นเชื่อมข้อมูลหัวไฟล์กับหลักฐานที่ตรงแฮช รายงานระบุที่อยู่จาก Ghidra และเป้าหมายที่พบในตารางจริงแยกกัน การนับ C ที่ทดสอบผ่านใช้รายงานซึ่งยืนยันแฮชและ offset ของรูทีน [บัญชีขั้น 1.1](evidence/2026-12-05-modern-os-port-1-1/inventory.json) · [ตัวตรวจ](../tools/decomp/tools/audit_procedures.py) · [รายงาน JSON](evidence/2026-12-05-modern-os-port-1-3-coverage/coverage.json)

| ไบนารี | หลักฐานที่ตรวจได้ |
| --- | --- |
| `FADE.EXE` | Ghidra พบ 93 จุดเข้า รวม thunk 3 จุด ชุดทดสอบรับรอง C สองรูทีน คือเขียนพาเลตและรอ VGA retrace |
| `RALLY.EXE` | Ghidra พบ 10 จุดเข้า ตาราง dispatch มี 16 ช่อง โดย 15 เป้าหมายไม่มีชื่อฟังก์ชันในบัญชีของ Ghidra |
| EXE แบบ MZ + LE อีก 13 ตัว | ตรวจหัว MZ และตำแหน่ง object/offset ของ protected-mode entry ตรงกับบัญชีขั้น 1.1 แต่ยังขาดบัญชีฟังก์ชัน 32 บิต |

## RALLY.EXE

แฮช `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` ใช้ REA 6.10.1, Ghidra 12.2 และ load segment `0x1000` รายการ `list_procedures` อยู่ที่ `ev_28415cf02946a57588eb13453552ac362b36919c56d2908c71d51bbb2dd5c29c` อ่าน 32 ไบต์ที่ `0x104F3` หรือ file offset `0x06F3` ได้ตาราง 16 word ตรงกับไฟล์จริงและหลักฐานเดิม `ev_09a157e968f065024f876078cd29968cd1df6f8e9fdff21cf070bb3f76520f6c` มีเพียง handler `0x10BDF` ที่ปรากฏทั้งในตารางและบัญชีอัตโนมัติ ตำแหน่งจากตารางเป็นจุดรับการเรียกแบบ indirect ส่วนขอบเขตฟังก์ชันและทางออกยังต้องตรวจเพิ่ม [ชุดหลักฐาน REA](evidence/2026-12-05-modern-os-port-1-3-coverage/rally.rea.json) · [ลูป dispatch เดิม](2026-12-02-rally-dispatch.md)

เก็บ assembly ของตัวคัดลอกสถานะ `0x1091F` และ `0x108FD` จาก `ev_2e8ee70a82d9f8f576401416b6c4249e2b142df7477d3202afa8d5e0b0b9720b` และ `ev_c191c0d8bb1e7cf742c4df45f6bd0d6329332ceaea7ef9d086a1c130abf6648f` ทั้งคู่คำนวณ 219 ไบต์แล้วใช้ `REP MOVSB` ขาไปตั้งปลายทาง `ES=A000h, DI=FA00h` และอ่านจาก `DS:0610h` ขากลับอ่านจาก `A000:FA00h` และเขียนไปที่ `ES:0610h` ทิศทางตาม DF ที่ caller ส่งมา ยังต้องตรวจค่าของ DS/ES และ DF ที่จุดเรียกจริงก่อนทำสัญญา ABI [ชุดหลักฐาน REA](evidence/2026-12-05-modern-os-port-1-3-coverage/rally.rea.json)

## FADE.EXE และข้อจำกัดของตัวโหลด LE

- `FADE.EXE` แฮช `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` ใช้ `objdump -D -b binary -m i8086 --start-address=0x549 --stop-address=0x588` ตรวจรูทีนที่ `0x10309` และ `0x10322` พบ `REP STOSW/STOSB` และ `REP MOVSW/MOVSB` ตามลำดับ ตัวแรกจบด้วย `RETF` ตัวที่สองจบด้วย `RETF 2` และอ่านจำนวนจาก `[BP+0Eh]` หลักฐานชี้ว่าเป็นตัวช่วยเติมและคัดลอกหน่วยความจำแบบแบ่ง segment แหล่งที่มาของรูทีนและ ABI จาก caller ยังไม่ได้ยืนยันในรอบนี้ [assembly](evidence/2026-12-05-modern-os-port-1-3-coverage/fade-memory.asm) · [บัญชี FADE](2026-12-05-modern-os-port-1-3-fade.md)
- `ROAD.EXE` หลังแพตช์ แฮช `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ใช้ `open_binary` กับ provider `ghidra` แล้ว REA ตอบ `target_unavailable` พร้อมเหตุผล `unsupported LE executable in MZ image` ไม่มี session 32 บิตจากคำขอนี้ การตรวจขั้นถัดไปต้องใช้เครื่องมือที่เข้าใจการจัดวาง object/page และ fixup ของ LE หรือเก็บ image หลัง PMODE/W map แล้ว [ผลเปิดไฟล์](evidence/2026-12-05-modern-os-port-1-3-coverage/road-le-open.json) · [ผลการโหลด LE ของ ROAD](2026-12-03-runner-phase-3D.md)

## ทำซ้ำและผลทดสอบ

ใช้ Python 3 และรากชุดเกมที่เตรียมตาม [บันทึกขั้น 1.1](2026-12-05-modern-os-port-1-1.md#วิธีทำซ้ำ) ใช้ REA `list_procedures` แบบ `complete`, `read_bytes` 32 ไบต์จาก `0x104F3` และ `procedure_assembly` ตามที่อยู่ข้างต้นเพื่อสร้างชุดหลักฐาน RALLY ใหม่

```sh
wrf_game=/tmp/wrf-prepared
wrf_log=IMPLEMENTATION_LOG/evidence
python3 -B tools/decomp/tools/audit_procedures.py "$wrf_game" \
    "$wrf_log/2026-12-05-modern-os-port-1-1/inventory.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-3/fade.rea.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-3-coverage/rally.rea.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-2/palette-tests.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-3/retrace-tests.json" \
    /tmp/wrf-procedure-coverage.json
```

- ชุดเกมจากขั้น 1.1 และชุดในโฟลเดอร์งานให้รายงานตรงกันทุกไบต์ สคริปต์พิมพ์ `Checked 30 paths for 15 executables`
- สำเนาทดสอบที่เปลี่ยนไบต์สุดท้ายของ `BIGI.EXE` ถูกปฏิเสธที่การตรวจ SHA-256 รายงาน retrace ที่เพิ่ม file offset ทีละหนึ่งก็ถูกปฏิเสธ ทั้งสองกรณีจบโดยยังไม่ได้สร้างไฟล์รายงาน
- รันชุดตรวจพาเลต 7 กรณีและชุดตรวจ retrace 8 กรณีซ้ำ ผ่านทั้งตัวตรวจ libx86emu และกรณีที่รันบน DOSBox จุดตรวจรอบนี้คือการกลับจากรูทีน การอ่านค่า VGA DAC และรายงานบัญชี ยังไม่มีจุดจับภาพใหม่
