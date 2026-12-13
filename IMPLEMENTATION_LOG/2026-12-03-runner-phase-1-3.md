# เฟส 1.3 · ตรวจหน่วยความจำ ตั้งโหมด 13h และเลือก SETUP

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md) · [ผลขั้น 1.2](2026-12-03-runner-phase-1-2.md)

## วิธีสร้างและตรวจซ้ำ

ใช้ Bash, C++17 และ Python 3 กับ `WorldRal/RALLY.EXE` รุ่น SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` และ `WorldRal/ROOTS.DIR` จากชุดพร้อมเล่น สคริปต์คัดลอกสองไฟล์ไปไว้ในไดเรกทอรีชั่วคราว

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 1.3
```

รันตรงได้ด้วย `./build/rally --step 1.3 WorldRal/RALLY.EXE` จากโฟลเดอร์โครงการ ตัวรันใช้ไดเรกทอรีที่มี EXE เป็นไดเรกทอรีปัจจุบันของ DOS [สคริปต์ตรวจ](../scripts/verify_runner.py)

## พฤติกรรมที่เพิ่ม

- DOS `INT 21h / AH=4Ah` ปรับขนาดบล็อกเดียวของโปรแกรมโดยใช้ ES ตรวจ segment ของบล็อก เริ่มที่ PSP `0FF0h` และมีขอบเขตบนที่ segment `A000h` ก่อนพื้นที่ VGA จึงคำนวณขนาดสูงสุดได้ `9010h` พารากราฟ เมื่อขอมากกว่าที่มี บล็อกได้ขนาดสูงสุดและ DOS ส่ง CF=1, AX=8 และ BX เป็นขนาดสูงสุด เมื่อคำขออยู่ในขอบเขต บล็อกได้ขนาดตามคำขอและ DOS คืน CF=0 ค่า `9010h` มาจากผังหน่วยความจำของต้นแบบ [ซอร์สบริการ DOS](../src/runner/dos.cpp) · [แบบอ้างอิงการคืนรีจิสเตอร์](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/dos/dos.cpp) · [แบบอ้างอิงการปรับบล็อก](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/dos/dos_memory.cpp)
- BIOS `INT 10h / AH=0Fh` คืนโหมดปัจจุบันใน AL เริ่มที่ `03h` และ `AH=00h` ตั้งโหมดจาก AL สำหรับโหมด `03h` และ `13h` การทดสอบขั้นนี้ตรวจสถานะโหมด โหมดจอและค่า BX ที่รายงานมาจากบริการที่คำสั่งเกมเรียกจริง [บริการ BIOS และจุดตรวจ](../src/runner/main.cpp)
- ตัวประมวลผลเพิ่ม `JA`, `CMP r/m8,imm8`, `AND r/m,imm`, การเขียน AL ไปยังตำแหน่งหน่วยความจำที่ระบุในคำสั่ง และตัวถูกดำเนินการแบบ `[SI+disp8]` เพื่อรันถึงจุดที่ RALLY อ่าน handler จากตาราง dispatch [ซอร์สตัวประมวลผล](../src/runner/real_mode.cpp)

## หลักฐานและผลทดสอบ

พิกัดด้านล่างใช้ฐานวิเคราะห์ `10000h` และตรวจด้วย GNU objdump คำสั่ง `INT 21h` ที่ `10FB3h` รับคำขอ `BX=FFFFh` จาก RALLY ที่ `10FB6h` เกมเปรียบเทียบ BX ที่ได้กับ `6400h` แล้วใช้ `JA` จึงผ่านเมื่อค่ามากกว่าอย่างเคร่งครัด ที่ `10FCBh` เกมเก็บโหมดเดิมไว้ใน `DS:060Eh` และตั้ง `13h` ผ่าน `INT 10h` ที่ `10FD1h` จากนั้นเขียน 2 ลง `DS:04F1h` แล้วคำนวณปลายทางจากตารางที่ `DS:04F3h` ก่อนหยุดที่ `1000:0FFEh` ตรงคำสั่ง `CALL BX` ปลายทางที่เกมโหลดเข้า BX คือ `0BDFh` ซึ่งเป็น handler ของ SETUP [ลำดับ RALLY และตาราง](2026-12-02-rally-dispatch.md) · [หลักฐาน dispatch](IMPLEMENTATION_LOG/docs/evidence.md#dispatch)

```sh
sha256sum WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x10fa3 --stop-address=0x11000 WorldRal/RALLY.EXE
```

| กรณี | ผลรัน |
| --- | --- |
| ไบนารีจริง | ขอ `FFFFh` ได้ AX=8, BX=`9010h`, CF=1 เกมผ่านการเปรียบเทียบ ตั้งโหมดจาก `03h` เป็น `13h` และเลือกขั้น 2 กับปลายทาง `1000:0BDFh` |
| สำเนาทดสอบแก้ค่า immediate | เขียน `01 64` ที่ file offset `11B1h` แทน `FF FF` โปรแกรมจึงขอ `6401h` และได้ AX=`0FF0h`, BX=`6401h`, CF=0 เขียน `03` ที่ `11CFh` แทน `13` และ `01` ที่ `11E6h` แทน `02` ตัวรันรายงานโหมด `03h` ขั้น 1 และปลายทาง `1000:0AF8h` ตามตาราง |
| ตรวจย้อนหลัง | ขั้น 1.1 และ 1.2 ผ่าน รวมกรณี `ROOTS.DIR` หายและโปรเซสคืนรหัส 9 |

ขั้นนี้หยุดตรง `CALL BX` หลังเลือกปลายทางแล้ว ขั้น 1.4 จะประมวลผล handler ต่อจนจับคำขอ DOS EXEC ของ SETUP
