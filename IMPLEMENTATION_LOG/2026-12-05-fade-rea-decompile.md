# ทดลองถอด FADE.EXE เป็น pseudo-C ด้วย REA

5 ธันวาคม 2026 · `modern-os-port` · คำค้น FADE.EXE, DOS MZ, VGA DAC, retrace, software floating point, `__cdecl16far`

[ผลทดสอบการเชื่อมต่อ REA และการถอดรูทีนรอ VGA vertical retrace](2026-12-05-rea-smoke-test.md)

เปิด `WorldRal/LOGO/FADE.EXE` ที่คลาย LZEXE แล้ว SHA-256 `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` ด้วย REA 6.10.1 และ Ghidra 12.2 โหมด `x86:LE:16:Real Mode` ตัวตรวจการโหลดของ REA ยืนยันหัว MZ ยาว `0x240` ไบต์ relocation 136 รายการ และจุดเข้า `0x10CC8` ที่ load segment วิเคราะห์ `0x1000` สำหรับช่วงโค้ดที่ดู file offset เท่ากับ offset ใน image บวก `0x240` [หลักฐานของไฟล์หลังคลาย](2026-12-04-remove-lzexe.md) · [ชุดหลักฐาน REA](evidence/2026-12-05-fade-rea/fade.rea.json)

| รูทีน | ตำแหน่ง | ผลที่ตรวจจาก assembly |
| --- | --- | --- |
| เขียนพาเลต VGA | `1000:026Dh` · file `0x04AD` | `LDS SI,[BP+6]` รับพอยน์เตอร์ `segment:offset` ของ RGB ใช้ `BL` เป็นดัชนีแรกจาก word ที่ `[BP+0Ah]` และ `CX` เป็นจำนวนสีจาก `[BP+0Ch]` เขียน mask `FFh` ไป `3C6h` แล้วส่งดัชนีไป `3C8h` และค่า R, G, B ที่เลื่อนขวา 2 บิตไป `3C9h` ทีละสี ลูปจบด้วย `DEC CX` และ `JNZ` |
| รอ VGA vertical retrace | `1000:02A0h` · file `0x04E0` | อ่านฐานพอร์ต CRT จาก `0040:0063h` บวก 6 กับไบต์ต่ำ แล้วอ่าน bit 3 ของพอร์ตที่ได้จนขึ้นและลง ตัวเลขในชุดรันคือพอร์ต `3DAh` |
| สร้างและส่งพาเลตของแต่ละขั้น | `1000:01A8h` · file `0x03E8` | โค้ดมีขอบเขตลูปไบต์ `0x300` และเรียกรูทีนรอ retrace ก่อนส่ง 256 สีให้รูทีนเขียน DAC ผลถอดยังมี `swi(0x34)`, `swi(0x35)`, `swi(0x3B)`, `swi(0x3D)` และนิพจน์สแตกที่ยังตีความไม่ครบ |

ตัวอย่างเขียน DAC อ่านเป็น C ได้ชัดเจน ส่วน `byte *` กับตัวแปร `uVar3` ในผลถอดต้องเทียบกับ `LDS` เพื่อรักษาการใช้ segment ใน DOS รูทีนรอ retrace ถูกอนุมานเหมือนมีค่าคืน `in_AX` แต่ assembly เก็บและกู้ AX เดิมก่อน `RETF` รูทีนสร้างพาเลตต้องแยกความหมายของ interrupt สำหรับเลขลอยตัวตามหลักฐานเดิมก่อนสรุปสูตร ผลรอบนี้มาจาก static analysis [หลักฐานเลขลอยตัวจากการรัน](2026-12-03-runner-phase-2-3-5.md) · [ผล REA และ assembly ของสามรูทีน](evidence/2026-12-05-fade-rea/functions.txt)

ทำซ้ำโดยใช้ `open_binary` กับ provider `ghidra` ตามด้วย `inspect_native_load_image` และ `procedure_pseudo_code` ที่ `file-offset:0x4b6` กับ `file-offset:0x4e8` ซึ่งคืนฟังก์ชันที่ครอบตำแหน่งเหล่านั้น จากนั้นดู `procedure_assembly` ที่ `0x1026d`, `0x102a0` และ `0x101a8` ตัว caller `0x101a8` มาจาก `procedure_callers(0x1026d)` เทียบไบต์ของสองรูทีนแรกด้วย GNU objdump `-D -b binary -m i8086 -M intel --start-address=0x4ad --stop-address=0x4fe` แล้วดูคำสั่ง `LDS`, `OUT`, `IN` และ `RETF` ตรงกับ REA

## ส่งออกทุกฟังก์ชันที่ตรวจพบ

เปิดไฟล์แฮชเดิมและใช้ `list_procedures` แบบ `complete` ได้ 93 entry address ที่ไม่ซ้ำกัน จากนั้นใช้ `decompile_all` แบบ `layout: "address"` ตั้ง `output_directory` เป็นโฟลเดอร์ใหม่และละเว้นตัวเลือกกรองชื่อ ช่วง address และ limit รายงานเลือกและเขียนครบ 93 รายการ ผลล้มเหลว รายการ external และรายการคงเหลือเป็น 0 ตรวจ SHA-256 ของไฟล์ `.c` ทั้ง 93 ไฟล์กับ index ตรงทั้งหมด [ดัชนีผลการส่งออก](evidence/2026-12-05-fade-rea/all-functions/decompile-index.json) · [ชุดหลักฐาน REA](evidence/2026-12-05-fade-rea/all-functions.rea.json)

Ghidra ระบุ thunk หรือทางกระโดดต่อ 3 จุด คือ `0x10304 → 0x10FBD`, `0x10CC8 → 0x10D6F` และ `0x11884 → 0x14CED` รวมอยู่ใน 93 รายการ จึงเหลือ 90 entry ที่ตัววิเคราะห์ไม่ได้ติดป้ายว่าเป็น thunk การค้น `\bswi\s*\(` พบใน 24 ไฟล์ การค้น `\b(?:in|out)\s*\(` พบใน 4 ไฟล์ และ `WARNING:` พบใน 7 ไฟล์ ตัวเลขจากการค้นข้อความใช้ชี้ว่าควรดูจุดใดก่อน แต่ละกลุ่มอาจซ้อนกัน

จำนวน 93 เป็นรายการที่ตัววิเคราะห์ตรวจพบแบบ static ของไฟล์รุ่นนี้ ชุดผลลัพธ์มีทั้งโค้ดฉากและทางเริ่มโปรแกรมที่คอมไพเลอร์ลิงก์ไว้ การส่งออกสำเร็จหมายถึงได้ข้อความ pseudo-C ของทุกรายการในบัญชี การคอมไพล์และการตรวจพฤติกรรมเทียบกับรูทีนเดิมยังเป็นขั้นแยก Evidence ของ inventory คือ `ev_8fb2be92dc2b68ef369f35234fc9ac108f90aa1a0199b5ad3cc03c9df113a8cd` และของการส่งออกคือ `ev_fc595ef4bb721d28614b1617f133955e9acf893ef319c3aa7a820533f2efd31e`
