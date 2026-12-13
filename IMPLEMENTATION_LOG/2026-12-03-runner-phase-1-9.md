# เฟส 1.9 · SETUP คืนการควบคุมให้ RALLY จนถึงคำขอเปิด FADE

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md) · [ผลเขียนไฟล์ตั้งค่าในขั้น 1.8](2026-12-03-runner-phase-1-8.md)

## สร้างและตรวจซ้ำ

ใช้ Linux x86-64, Bash, C++17, `libx86emu` 3.7 และ Python 3 สคริปต์คัดลอก `WorldRal/RALLY.EXE`, `WorldRal/ROOTS.DIR`, `WorldRal/SETUP/SETUP.EXE` และ `WorldRal/SETUP/SETUP.CFG` ลงสำเนาชั่วคราว เคสหลักใช้ทั้งสี่ไฟล์จากชุดเล่นเดิม ตรวจ SHA-256 ได้ตามตารางของขั้น 1.8 การเรียกตัวรันโดยตรงด้วย `--step 1.9` จะให้ SETUP เขียน CFG ในโฟลเดอร์ชุดเกมที่ระบุ [ลายนิ้วมือไฟล์ตั้งต้น](2026-12-03-runner-phase-1-8.md#สร้างและตรวจซ้ำ) · [สคริปต์ทดสอบ](../scripts/verify_runner.py)

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 1.9
```

## สิ่งที่เปลี่ยนในตัวรัน

- `--step 1.9` รันลูกผ่าน MZ และ PMODE/W ต่อจากจุดเขียน CFG แล้วส่ง DOS `INT 21h / AH=4Ch` ไปตามทางปกติของ guest รวมถึงการผ่าน protected-mode handler เข้าสู่ real mode เมื่อบริการ DOS ได้คำขอออกจริง ตัวรันส่งค่า `AL` คืนให้ผู้เรียก C++ [ตัวรัน SETUP](../src/runner/protected_mode.cpp)
- เมื่อ SETUP ออก บริการ DOS ปิด handle ของลูกที่ยังเปิดอยู่ คืนรีจิสเตอร์ สแตก ตำแหน่งหลัง EXEC เขตหน่วยความจำและ DTA ของแม่ เก็บรหัสจบไว้ให้ `AH=4Dh` อ่านครั้งถัดไปโดย `AH=0` แสดงการจบปกติและ `AL` เป็นรหัสของลูก ตัวรันคงหน่วยความจำเดิมให้ RALLY คัดบล็อก 219 ไบต์จาก `A000:FA00` เข้าสู่ `DS:0610h` ด้วยคำสั่งของเกม [บริการ DOS](../src/runner/dos.cpp) · [ทางเดินของ RALLY](../src/runner/main.cpp)
- ตัวประมวลผล real mode เพิ่ม `PUSH DS`, `POP DS`, `CMP AL,imm8` และ `JMP rel8` ให้แม่เดินต่อได้ ฝั่งข้อผิดพลาดต้องใช้ `SUB r8,r/m8`, `ADD AX,imm16` และ `MOV AL,moffs8` ตัวรันหยุดที่คำขอ EXEC ครั้งถัดไปก่อนโหลดลูก [ประมวลผลคำสั่ง real mode](../src/runner/real_mode.cpp)

```diff
  --step 1.8: SETUP → เขียนและปิด SETUP.CFG → หยุดที่ 0860:2F1C1h
+ --step 1.9: SETUP → เขียนและปิด SETUP.CFG → ออกผ่าน DOS AH=4Ch
+             → คืน RALLY ที่ 1000:0A19h → คัดสถานะ VGA → อ่านรหัสออกผ่าน AH=4Dh
+             → เลือกขั้น 10 → หยุดที่คำขอ EXEC ของ LOGO/FADE.EXE
```

## หลักฐานจากการแกะไฟล์และรันจริง

ตรวจคำขอ EXEC, รูทีนคัดบล็อก และลูป dispatch จากหลักฐาน REA เดิมของ RALLY แล้วใช้ GNU objdump ดูคำสั่งรอบจุดกลับและท้าย SETUP เพิ่ม ไฟล์เป้าหมายคือ RALLY SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` และ SETUP SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` [บันทึก REA และตาราง dispatch](2026-12-02-rally-dispatch.md) · [หลักฐาน REA ของลูปและทางเรียก DOS](logs/roots-dir-analysis.json)

| คำถาม | ผลตรวจ |
| --- | --- |
| SETUP ออกจริงที่ไหน | รูทีนที่ file offset `18E4Dh` ตั้ง `AH=4Ch` แล้วสั่ง `INT 21h` ที่ `18E4Fh` ตรงกับ `0860:2F24Fh` ใน protected mode ตอนรัน ต่อมาเจอคำขอ DOS ใน real mode ที่ `1283:0D7Ch` พร้อม `AL=0` ใช้พิกัด runtime ตรงนี้เป็นหลัก การอ่านไฟล์ดิบที่ `0DBCh` โดยเอา `IP+40h` ไม่พบคำสั่ง DOS |
| เมื่อคืนแม่แล้วติดตรงไหน | การลองครั้งแรกถึง `1000:0A19h` แล้วไปติด opcode `1Eh` ที่ `1000:08FFh` ในรูทีนคัด VGA ที่ file offset `AFDh` เมื่อเติมคำสั่งฝั่งแม่แล้วเห็น `REP MOVSB` ที่ file offset `B19h` ทำงานก่อนตรวจผลที่ `1000:091Bh` |
| RALLY ใช้อะไรเลือกคำขอที่สอง | handler ขั้น 2 เปรียบเทียบ dword ที่ `DS:06DBh` กับ 1 ที่ file offset `DFBh` ทางปกติเขียน 0 กลับเข้า dword และเขียนขั้น 10 ลง `DS:04F1h` ที่ `E1Ch` จากนั้นลูปเข้า `INT 21h / AH=4Dh` ที่ file offset `CA4h` ได้ `AL=0` แล้วจึงวนไปคำขอถัดไป |
| เปลี่ยนรหัสจบเพื่อยืนยันว่าแม่อ่านค่าจริงได้อย่างไร | ทางออกปกติของ SETUP ใช้ `CMP EAX,0` และ `JE` ที่ file offset `4181Eh` ไปยังรูทีนจบ `18E4Dh` ทดลองเปลี่ยนตัวรูทีนจบโดยตรงก่อนแล้วเห็น `AL=7` แต่กินพื้นที่ต้นฟังก์ชันถัดไป กรณีในสคริปต์จึงแก้เฉพาะเงื่อนไขก่อนกระโดดให้ตั้ง `AL=7` แล้วไปใช้รูทีนจบเดิมในสำเนาทดสอบ |

```sh
objdump -D -b binary -m i8086 -M intel --start-address=0xafd --stop-address=0xb1f WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --start-address=0xc0c --stop-address=0xca7 WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --start-address=0xddf --stop-address=0xe24 WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --start-address=0x11e7 --stop-address=0x124e WorldRal/RALLY.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x18e4d --stop-address=0x18e51 WorldRal/SETUP/SETUP.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x4181e --stop-address=0x4183b WorldRal/SETUP/SETUP.EXE
```

## ผลทดสอบ

| กรณี | สิ่งที่ตรวจได้ |
| --- | --- |
| ชุดเกมปกติ | SETUP เขียน CFG 68 ไบต์แล้วส่ง `AX=4C00h` แม่กลับมาที่ `1000:0A19h` ด้วยสแตก `1106:01DCh` และ `CF=0` บล็อกที่แม่คัดกลับตรงกับบล็อกจากลูกทั้ง 219 ไบต์ แม่อ่าน `AH=4Dh` ได้ `AL=0` แล้วส่ง `AX=4B00h` ที่ `1000:0A17h` ในขั้น 10 เพื่อขอ `C:\WorldRal\logo\fade.exe` |
| เปลี่ยนเงื่อนไขของ RALLY ในสำเนา | เปลี่ยน immediate ที่ `DFFh` จาก `01` เป็น `02` เพื่อให้การเทียบ dword เดิมเป็นเท็จ SETUP ทำงานและออกด้วยรหัส 0 ตามเดิม แม่เลือกขั้น 1 แล้วขอ `START\START.EXE` |
| เปลี่ยนรหัสจบของ SETUP ในสำเนา | เปลี่ยนไบต์ที่ `4181Eh` จาก `83 F8 00 0F 84 26 76 FD FF` เป็น `B0 07 E9 28 76 FD FF 90 90` ผลคือ SETUP ส่ง `AX=4C07h` แล้วแม่ได้ `AL=7` ผ่าน `AH=4Dh` แสดง `(child error #7)` และออกด้วยรหัส 18 โดยไม่ส่งคำขอ EXEC อีก |

ทั้งสามกรณีใช้สำเนาที่ไม่มีไฟล์ FADE หรือ START เพื่อยืนยันว่าจุดหยุดอยู่ที่คำขอของ RALLY จุดเริ่มรันโค้ดของ FADE อยู่ในขอบเขตเฟส 2 ชุดทดสอบ 1.1–1.9 ผ่านครบ และขั้น 1.9 ผ่านซ้ำด้วยตัวรันที่บิลด์พร้อม `-Werror` และ UndefinedBehaviorSanitizer

การลองเปลี่ยนค่าเริ่มต้นของบล็อกควบคุมที่ `11DEh` จาก 1 เป็น 2 เป็นการทดลองคนละแบบกับการเปลี่ยนเงื่อนไขของ RALLY ข้างต้น SETUP เดินเข้าทางที่ขอ `setup\english.lng` ซึ่งสำเนาทดสอบสี่ไฟล์ไม่มี จึงออกด้วย `AX=4C02h` ตั้งแต่ก่อนเขียน CFG ในตัวรันสุดท้าย RALLY ได้ `AL=2` แสดง `(child error #2)` และออกด้วยรหัส 13 ผลนี้ยืนยันการส่งต่อข้อผิดพลาดจาก SETUP ในสำเนาทดสอบ ขอบเขต 1.9 ใช้ทางเริ่มเกมที่มี CFG พร้อมแล้ว
