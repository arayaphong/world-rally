# Modern OS Port 1.3 · รูทีนอ่านและเขียนหน่วยความจำแบบ far ของ FADE

5 ธันวาคม 2026 · `modern-os-port` · คำค้น FADE, Watcom, far fill, far copy, `REP STOSW`, `REP MOVSW`, `RETF 2` · [บัญชี FADE](2026-12-05-modern-os-port-1-3-fade.md) · [แผนขั้น 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน)

ตรวจรูทีนทั่วไปสองตัวของ `WorldRal/LOGO/FADE.EXE` SHA-256 `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` ไฟล์ MZ มีหัวยาว `0x240` และ relocation 136 รายการ ไม่มี relocation ซ้อนกับรูทีนทั้งสอง ที่พิกัดต่อไปนี้ address ของ Ghidra คือ image offset บวก `0x10000` [หลักฐานรูทีน](evidence/2026-12-05-modern-os-port-1-3-far-memory/original-far-memory.asm) · [หลักฐานผู้เรียก](evidence/2026-12-05-modern-os-port-1-3-far-memory/original-caller.asm)

| รูทีน | ตำแหน่ง | อินพุตและการคืนค่า |
| --- | --- | --- |
| เติมไบต์ | image `0x0309`, file `0x0549–0x0561` | ปลายทาง `DX:AX` ค่าไบต์ใน `BL` และจำนวนไบต์ใน `CX` คืนด้วย `RETF` |
| คัดลอกไบต์ | image `0x0322`, file `0x0562–0x0587` | ปลายทาง `DX:AX` ต้นทาง `CX:BX` และจำนวนไบต์ที่ `SS:[SP+4]` เมื่อเข้ารูทีน คืนด้วย `RETF 2` |

assembly ของผู้เรียกที่ file `0x0361` ส่งจำนวน `0xFA00` ให้รูทีนเติมและใช้ VGA segment `0xA000` ในทางคัดลอกที่ file `0x0389` ผู้เรียกส่งจำนวนไบต์ทางสแตกและใช้ segment เดียวกันเป็นปลายทาง สองตำแหน่งนี้แสดงวิธีส่งพารามิเตอร์จากผู้เรียกจริง ส่วนการยืนยันพฤติกรรมรายรูทีนมาจาก fixture ด้านล่าง

ทั้งสองรูทีนทำงานทีละ word ก่อนแล้วจึงจัดการไบต์สุดท้ายเมื่อจำนวนเป็นคี่ ค่า DF เลือกให้ offset เพิ่มหรือลดทีละสองหลังจัดการแต่ละ word โดย offset วนที่ขอบ 16 บิต รูทีนคัดลอกอ่าน word ทั้งก้อนก่อนเขียน จึงต้องคงลำดับนี้เมื่อช่วงต้นทางและปลายทางเหลื่อมกัน หลังกลับ `CX=0` และรีจิสเตอร์อื่นที่ตรวจคงค่าเดิม รวมทั้ง `ESP` เต็ม 32 บิต คำสั่ง `ADC CX,CX` หลังคำสั่งทำซ้ำให้ `ZF=PF=1` เมื่อจำนวนเป็นคู่ หรือล้างทั้งสองบิตเมื่อจำนวนเป็นคี่ และล้าง `CF`, `AF`, `SF`, `OF` ส่วน `DF` กับ `IF` คงค่าเดิม

ฉบับ GCC `-m16` ใช้ C วน word และไบต์ท้ายโดยเข้าถึงปลายทางผ่าน ES และต้นทางผ่าน FS ตัวเชื่อม assembly รับ Watcom far ABI เก็บสถานะเดิม เปลี่ยน DF เป็นระยะเดินสำหรับ C และสร้างแฟล็กตามผลของ `ADC` ก่อนคืน ฝังโค้ด 452 ไบต์ใน COM ทดสอบ โดยจุดเข้าของ fill อยู่ที่ `0x00` และ copy ที่ `0x61` [ซอร์ส C](../tools/decomp/src/dos/far_memory.c) · [ตัวเชื่อม assembly](../tools/decomp/src/dos/far_memory_entry.S)

## ผลที่ตรวจได้

ผ่าน 16 กรณีใน libx86emu 3.7 และ DOSBox Staging 0.83.1 ทั้งไบต์ต้นฉบับและฉบับ C ใช้ข้อมูลตั้งต้นเดียวกัน ตรวจรีจิสเตอร์ สแตก แฟล็ก และ RAM ครบสอง segment รวม 128 KiB เทียบกับผลคำนวณใน Python กรณีทดสอบครอบคลุมจำนวนศูนย์ หนึ่ง คู่ คี่ การเดินย้อนเมื่อ `DF=1` การวน offset ที่ `0xFFFE → 0x0000` การเติม `0xFA00` ไบต์ และการคัดลอกใน segment เดียวที่ช่วงเหลื่อมกันทั้งสองทิศ [ผล JSON พร้อมแฮชช่วงหน่วยความจำ](evidence/2026-12-05-modern-os-port-1-3-far-memory/far-memory-tests.json) · [บันทึก DOSBox](evidence/2026-12-05-modern-os-port-1-3-far-memory/dosbox.log)

จุดตรวจของรอบนี้คือการกลับจาก far call และ snapshot RAM จึงไม่มีเฟรมภาพ ตัวตรวจใช้ RAM ทั่วไปจำลองบัฟเฟอร์ขนาดเดียวกับ VGA กรณี word ที่เริ่มตรง `0xFFFF` ซึ่งคร่อมขอบ segment และการทำงานกับหน่วยความจำอุปกรณ์เป็นกรณีที่ยังต้องตรวจแยก [ตัวตรวจ COM](../tools/decomp/tests/far_memory_driver.S) · [ตัวตรวจ libx86emu](../tools/decomp/tests/far_memory_trace.c)

## ทำซ้ำ

ใช้ FADE จากชุดตาม [ขั้น 1.2](2026-12-05-modern-os-port-1-2.md#ทำซ้ำ), GCC 16.2.1, GNU Binutils 2.47, Python 3, libx86emu 3.7 และ DOSBox Staging 0.83.1 คำสั่งรายงาน `PASS` 16 บรรทัดและสร้าง `far-memory-tests.json` กับ `dosbox.log` ในไดเรกทอรีผลลัพธ์ใหม่

```sh
wrf_game=/tmp/wrf-prepared
wrf_dosbox="$PWD/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox"
python3 tools/decomp/tools/run_far_memory_tests.py \
    "$wrf_game/WorldRal/LOGO/FADE.EXE" "$wrf_dosbox" /tmp/wrf-far-memory-results
wrf_log=IMPLEMENTATION_LOG/evidence
python3 tools/decomp/tools/index_fade_procedures.py \
    "$wrf_game/WorldRal/LOGO/FADE.EXE" "$wrf_log/2026-12-05-modern-os-port-1-3/fade.rea.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-2/palette-tests.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-3/retrace-tests.json" /tmp/wrf-fade-procedures.csv \
    --far-memory-report /tmp/wrf-far-memory-results/far-memory-tests.json
```

คำสั่งทำบัญชีตรวจแฮชของไบต์ที่ตำแหน่งรูทีนทั้งสองก่อนเพิ่มสถานะ `verified` ผลคือ 4 รูทีนที่ผ่านการทดสอบจาก 93 จุดเข้าที่ Ghidra พบ [บัญชี FADE ล่าสุด](evidence/2026-12-05-modern-os-port-1-3-far-memory/fade-procedures.csv)

ตรวจหลักฐาน assembly ด้วย `objdump -D -b binary -m i8086 -M intel` กำหนด `--start-address=0x549 --stop-address=0x588` สำหรับสองรูทีน และ `--start-address=0x32c --stop-address=0x395` สำหรับผู้เรียก สคริปต์ทดสอบตรวจแฮช FADE และตรวจ relocation ก่อนใช้ไบต์ต้นฉบับใน COM [สคริปต์บิลด์และทดสอบ](../tools/decomp/tools/run_far_memory_tests.py)
