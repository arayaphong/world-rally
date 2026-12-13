# เฟส 1.4 · จับคำขอ EXEC ของ SETUP และตรวจบล็อกใน VGA

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md) · [ผลขั้น 1.3](2026-12-03-runner-phase-1-3.md)

## วิธีสร้างและตรวจซ้ำ

ใช้ Bash, C++17 และ Python 3 กับ `WorldRal/RALLY.EXE` รุ่น SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` และ `WorldRal/ROOTS.DIR` รุ่น SHA-256 `1641f75281e9f35fe8b6bfe2ec3208283de2b135d00908b3ce5209097bd52327` จากชุดพร้อมเล่น

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 1.4
```

คำสั่งตรง `./build/rally --step 1.4 WorldRal/RALLY.EXE` แสดงคำขอ EXEC และข้อมูลฐานสิบหกของบล็อกต้นทางกับปลายทาง สคริปต์ตรวจสร้างไดรฟ์ C ชั่วคราวโดยมี RALLY กับ ROOTS เป็นอินพุต [ตัวรัน](../src/runner/main.cpp) · [สคริปต์ตรวจ](../scripts/verify_runner.py)

## พฤติกรรมที่เพิ่ม

- ตัวประมวลผลเดินต่อจาก `CALL BX` รองรับ near CALL ทางอ้อม เงื่อนไข `JLE` จาก ZF, SF และ OF การเลื่อนบิตด้วย immediate และคำนำหน้า CS override รองรับ `REP MOVSB` จาก DS:SI ไป ES:DI และ `REP STOSB` จาก AL ไป ES:DI โดยใช้ตัวนับ CX และเดินหน้าในเส้นทางนี้ [ตัวประมวลผล](../src/runner/real_mode.cpp)
- ชั้น DOS จัดให้โฟลเดอร์เหนือไฟล์ EXE หนึ่งระดับเป็นรากไดรฟ์ C และตั้งโฟลเดอร์ที่มี EXE เป็นไดเรกทอรีปัจจุบัน เพิ่ม `INT 21h / AH=0Eh` สำหรับการเลือกไดรฟ์ในระบบที่มี C เพียงไดรฟ์เดียว และ `AH=3Bh` สำหรับเปลี่ยนโฟลเดอร์จริงตามพาธใน ROOTS ทั้งการเปลี่ยนโฟลเดอร์และเปิดไฟล์ใช้ชื่อแบบไม่สนตัวพิมพ์ [บริการ DOS](../src/runner/dos.cpp) · [ตัวจัดการ INT 21h อ้างอิง](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/dos/dos.cpp)
- จุดหยุดขั้น 1.4 อยู่ที่คำสั่ง `CD 21` เมื่อ AX เท่ากับ `4B00h` หลังตัวประมวลผลอ่าน opcode แล้ว ตัวรันบันทึก DS:DX, ES:BX และบล็อกสถานะ จากนั้นคืนสถานะทดสอบก่อนเรียกบริการ DOS โดยประกอบพาธจากไดเรกทอรีปัจจุบันและชื่อที่เกมส่งมา [จุดหยุดก่อนบริการ EXEC](../src/runner/main.cpp)

## หลักฐานจากไบนารี

ใช้ GNU objdump กับฐานวิเคราะห์ `10000h` ตัวจัดการขั้น 2 เริ่มที่ `10BDFh` และเรียกรูทีน `10974h` เพื่อเปลี่ยนไดรฟ์และโฟลเดอร์ ต่อด้วยรูทีน `1091Fh` ซึ่งตั้ง ES:DI เป็น `A000:FA00` และคำนวณ CX ได้ `24 × 8 + 27 = 219` แล้วคัดจาก `DS:0610h` ด้วยคำสั่ง `F3 A4` ที่ `1093Bh` รูทีนที่ `109EBh` ใช้ `F3 AA` ล้างพารามิเตอร์ 14 ไบต์ ลดบล็อก DOS เหลือ `0282h` พารากราฟ แล้วถึงคำขอ `CD 21` ที่ `10A17h` [บันทึก dispatch](2026-12-02-rally-dispatch.md) · [บล็อกสถานะของ RALLY](IMPLEMENTATION_LOG/docs/architecture/game-runtime.md#shared-state)

ระเบียน REA เดิมที่ใช้เทียบคือ `ev_2e8ee70a82d9f8f576401416b6c4249e2b142df7477d3202afa8d5e0b0b9720b` สำหรับรูทีนคัดบล็อก `ev_b25691cb8cd766b68aba8c9fd6eb0b1c14baaadc45ac96ba8f0cbdba1bf49a21` สำหรับรูทีน EXEC และ `ev_e7961e55b909c424aa48179ea6dc1658b4361562c6e6444c48d1cde7f8abdb57` สำหรับ handler ขั้น 2 [ระเบียนการคัดบล็อก](logs/rally-dispatch-rea.json) · [ระเบียน handler และ EXEC](logs/roots-dir-analysis.json)

```sh
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x1091f --stop-address=0x10a19 WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x10bdf --stop-address=0x10c24 WorldRal/RALLY.EXE
```

## ผลทดสอบ

- **ไฟล์เดิม** คำขอเกิดที่ `1000:0A17` ด้วย AX=`4B00h` และขั้น 2 DS:DX=`1000:0531` ชี้ไปยัง `setup\setup.exe` ภายใต้ `C:\WorldRal` ES:BX=`1000:0A94` ชี้พารามิเตอร์ศูนย์ครบ 14 ไบต์ บล็อกที่ `A000:FA00–FADA` ตรงกับ `DS:0610h` ครบ **219 ไบต์** ค่าควบคุม dword ที่ `+CBh` เท่ากับ 1 และไบต์ถัดจากบล็อกที่ `A000:FADB` ยังเป็นศูนย์
- **สำเนาใส่ข้อมูลควบคุม** เขียนลำดับไบต์ `01h–DBh` ลงที่ file offset `0810h` ขนาด 219 ไบต์ในสำเนา EXE ตัวทดสอบคาดว่าเกมจะเขียน `01 00 00 00` ทับที่ `+CBh` ตามคำสั่งของมัน จากนั้นตรวจทุกไบต์ทั้งต้นทางและปลายทาง รวมไบต์ที่อยู่นอกช่วง ในรอบเดียวกันเปลี่ยนพาธบรรทัดแรกของ ROOTS เป็น `C:\EXTRA` และสร้างไดเรกทอรี `Extra` ไว้ ตัวรันรายงานคำขอเป็น `C:\Extra\setup\setup.exe` ตามที่เกมเปลี่ยนไดเรกทอรี
- ทั้งสองกรณีหยุดที่คำขอได้ในชุดทดสอบที่มีเพียงไฟล์แม่กับ ROOTS ซึ่งยังไม่มี SETUP ขั้น 1.1 ถึง 1.3 ผ่านการตรวจย้อนหลัง
