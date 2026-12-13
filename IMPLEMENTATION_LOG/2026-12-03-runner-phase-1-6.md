# เฟส 1.6 · รัน PMODE/W ถึงคำสั่งแรกใน protected mode

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md) · [ผลโหลด MZ จากขั้น 1.5](2026-12-03-runner-phase-1-5.md)

## วิธีสร้างและทดสอบซ้ำ

ใช้ Bash, C++17, Python 3 และ `libx86emu` พร้อมหัว `x86emu.h` รุ่นที่ตรวจคือ 3.7 ใช้ `WorldRal/RALLY.EXE`, `WorldRal/ROOTS.DIR` และ `WorldRal/SETUP/SETUP.EXE` จากชุดพร้อมเล่น

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 1.6
```

คำสั่งตรงคือ `./build/rally --step 1.6 WorldRal/RALLY.EXE` สคริปต์ทดสอบทำสำเนาอินพุตก่อนเปลี่ยนตำแหน่งโหลดหรือไบต์คำสั่ง [สคริปต์ build](../scripts/build_runner.sh) · [สคริปต์ตรวจ](../scripts/verify_runner.py)

## วิธีที่ใช้และขอบเขต

- ใช้ `libx86emu` เป็นแกนประมวลผลฝั่ง SETUP ตั้งแต่ MZ entry เพราะ stub ต้องคลายโค้ดในหน่วยความจำและใช้คำสั่งระบบ x86 ต่อเนื่อง ตัวรันส่งสถานะเริ่มต้นจากตัวโหลด MZ ต่อให้ไลบรารีและแมป RAM เดิมเข้ากับ CPU โดยตรง ขยาย RAM เป็น 16 MiB สำหรับขั้นนี้ และเริ่มด้วย A20 เปิดอยู่ DOS, PSP, การเปิดไฟล์ และหน่วยความจำยังเป็นของตัวรัน [ตัวเชื่อม CPU](../src/runner/protected_mode.cpp) · [ซอร์สและ API ของ libx86emu 3.7](https://github.com/wfeldt/libx86emu/tree/3.7)
- เพิ่ม environment ของลูกซึ่งมีสตริงพาธ DOS ที่มาจาก EXEC ตามหลัง double NUL และ word จำนวนสตริง ตั้ง PSP:2Ch ให้ชี้บล็อกนี้ก่อนเริ่ม SETUP จองบล็อกไว้ด้านบนของ RAM ส่วน conventional การอ่านพาธจาก environment ทำให้ stub เปิด EXE ของตัวเองต่อได้ เพิ่ม `INT 21h / AH=51h` เพื่อคืน PSP ปัจจุบัน บริการ DOS เดิมจัดการการเปิดและอ่านไฟล์ [บริการ DOS และ environment](../src/runner/dos.cpp) · [รูทีนเปิด EXE ในซอร์ส PMODE/W อ้างอิง](https://github.com/amindlost/pmodew/blob/master/src/pmodewe.asm)
- ให้ `INT 2Fh` ตอบว่าระบบไม่มี XMS driver และ DPMI โดย `4300h` คืน AL=0 และ `1687h` คง AX ให้เป็นค่าที่ระบุว่าไม่มี host คืนขนาด extended RAM จาก `INT 15h / AH=88h` และให้พอร์ต `21h` กับ `A1h` อ่านและเขียนค่า PIC mask ได้ PMODE/W จึงเลือกทางสลับโหมดด้วยโค้ดของมันเอง [กลไกตรวจสภาพแวดล้อมและสลับโหมดใน PMODE/W](https://github.com/amindlost/pmodew/blob/master/src/pmodewk.asm)
- `libx86emu` 3.7 ไม่รวม IOPL และ NT ใน mask ของ `PUSHF/PUSHFD` รอบแรก stub จบด้วยข้อความ `[PMODE/W]: 80386+ Not Detected!` ตัวเชื่อมจึงเติมบิต `7000h` จาก FLAGS ตอนก่อนคำสั่งกลับเข้า word ที่คำสั่งเพิ่ง push เฉพาะใน real mode วิธีนี้ทำให้การลองเปลี่ยนบิตของ stub เห็นพฤติกรรมบน x86 386 ขึ้นไป จากนั้นรอบถัดไปพบ `Error Loading EXE!` และผ่านเมื่อเพิ่ม environment ตามด้านบน [ซอร์สการใช้ mask ใน PUSHF](https://github.com/wfeldt/libx86emu/blob/3.7/ops.c) · [ตัวเชื่อมและการทดสอบ descriptor](../src/runner/protected_mode.cpp)

## หลักฐานจากไบนารีและผลรัน

ตรวจ `SETUP.EXE` SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` โดยโหลดจากชุดที่ใช้ `RALLY.EXE` SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` คำสั่ง `objdump` ที่ file offset `9Eh` แสดง `FC` (`CLD`) ตามด้วยการย้ายและคลายโค้ด ที่อยู่ `1283:09E6` และ selector `0008:09EE` ด้านล่างเป็นพิกัดขณะรันหลัง stub คลายโค้ดแล้ว

```sh
sha256sum WorldRal/RALLY.EXE WorldRal/SETUP/SETUP.EXE
objdump -D -b binary -m i8086 -M intel --start-address=0x9e --stop-address=0xc2 WorldRal/SETUP/SETUP.EXE
```

| จุดตรวจ | ค่าจากการรันไฟล์จริง |
| --- | --- |
| จุดตั้ง PE | `1283:09E6` อ่านไบต์ `0F 22 C0` (`MOV CR0,EAX`) แล้ว `CR0=00000001h` |
| ตารางและ descriptor | GDT อยู่ที่ linear address `1DF30h` limit `086Fh` ตัวเชื่อมอ่าน descriptor ของ CS=`0008h` จากตาราง ตรวจบิต present และ executable แล้วเทียบ base `12830h` และ limit `FFFFh` กับค่าที่ CPU โหลดเข้า CS |
| คำสั่งหลังโหลด CS | ที่ `0008:09EE` อ่าน `1F` (`POP DS`) จากหน่วยความจำ ปล่อยให้ CPU ทำหนึ่งคำสั่ง แล้วเห็น IP เป็น `09EFh`, DS จาก `0000h` เป็น `0008h` และ SP จาก `03D4h` เป็น `03D6h` ขณะ CR0.PE ยังเป็น 1 |

รอบควบคุมเปลี่ยนขนาดบล็อกแม่ในสำเนา RALLY จาก `0282h` เป็น `0290h` โดยแก้ `82 02` เป็น `90 02` ที่ file offset `0BFDh` จุดโหลด SETUP ขยับจาก `1283h` เป็น `1291h` และฐาน GDT ขยับจาก `1DF30h` เป็น `1E010h` ผล `POP DS` ตรงเดิม เมื่อเปลี่ยนคำสั่งแรกของ SETUP ที่ file offset `009Eh` จาก `FC` เป็น `F4` (`HLT`) ตัวตรวจจบด้วยสถานะล้มเหลวโดยไม่มีผล protected mode

ขั้นนี้หยุดหลังคำสั่ง `POP DS` ในโค้ด protected mode แบบ 16 บิตของ stub ส่วนทางเข้าสู่โค้ด SETUP แบบ 32 บิตใน LE อยู่ในขั้น 1.7 สคริปต์ตรวจขั้น 1.1–1.5 ผ่านการตรวจย้อนหลัง
