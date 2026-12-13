# เฟส 1.7 · ให้ PMODE/W โหลด LE และรัน JMP 32 บิตของ SETUP

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md) · [ผลเข้า protected mode ในขั้น 1.6](2026-12-03-runner-phase-1-6.md)

## สร้างและตรวจซ้ำ

ใช้ Bash, C++17, Python 3 และ `libx86emu` 3.7 พร้อมชุดเล่นหลังแพตช์ ใช้ `RALLY.EXE` และ `ROOTS.DIR` เพื่อเรียก `SETUP/SETUP.EXE` ตามเส้นทางเดิม ไฟล์ SETUP ที่ตรวจมี SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` และ RALLY มี SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b`

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 1.7
```

คำสั่งตรง `./build/rally --step 1.7 WorldRal/RALLY.EXE` แสดงผลการเข้า protected mode จากขั้นเดิม ลำดับโหลด LE และตำแหน่งก่อนกับหลัง JMP [สคริปต์ตรวจ](../scripts/verify_runner.py) · [โค้ดทดสอบที่จุดเข้า](../src/runner/protected_mode.cpp)

## สิ่งที่ตัวรันเพิ่มให้ PMODE/W

- ส่ง software interrupt ใน protected mode ไปยัง IDT ของ guest ด้วยความกว้างของ gate และสแตกของ guest รุ่น 3.7 เดิมเลือกขนาดเฟรมจาก CS ของผู้เรียก ลองส่งต่อ `INT 31h / AX=0303h` จาก `0008:082Fh` พบ gate `8F00h` แบบ 32 บิต แต่เดิมได้เฟรม 16 บิต แล้ว `IRET` ที่ `0008:0F4Ah` เกิด `#GP` ด้วย error `3246h` ทางแก้เก็บ EFLAGS, CS และ EIP ตามชนิด gate ที่ PMODE/W สร้างไว้ แล้ว CPU จึงรัน handler ของ PMODE/W ต่อได้ [ตัวส่ง interrupt](../src/runner/protected_mode.cpp) · [พฤติกรรมเดิมของ libx86emu](https://github.com/wfeldt/libx86emu/blob/3.7/decode.c)
- รองรับ `LAR` แบบ register operand เพราะ `libx86emu` ส่ง `#UD` ที่ไบต์ `0F 02` ตรง `0008:03A9h` ตัวเชื่อมอ่าน access rights จาก descriptor table ตาม selector และคืนผลพร้อม ZF ตามคำสั่ง [ตัวประมวลผล LAR](../src/runner/protected_mode.cpp) · [คู่มือ Intel x86](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- วาง real-mode vector 21h ให้ PMODE/W เรียก DOS ผ่านจุดเชื่อม เมื่อบริการสิ้นสุด ฝั่งตัวรันส่ง carry กลับในเฟรม IRET ก่อนคืนการควบคุม การทดลองก่อนวาง vector เห็น CPU ไปที่ segment ศูนย์แล้วไหลถึง `INT 20h` ที่ `0000:FF00h` หลังวาง vector พบคำขอ `AH=1Ah` จึงเพิ่มการตั้ง DTA ใช้ `AH=42h` สำหรับ seek ไฟล์ LE และส่ง `INT 10h / AH=0Fh` ให้ BIOS ตัวเดียวกับที่ RALLY ตั้งโหมดไว้ [บริการ DOS](../src/runner/dos.cpp) · [BIOS ที่ใช้ร่วมกัน](../src/runner/video_bios.h)
- ให้ PMODE/W อ่านหัว LE และคัดหน้าเอง ตัวตรวจสังเกตการอ่านหัวจากไฟล์และคำสั่งที่คัดหน้าแรกจากบัฟเฟอร์ DOS ไปยังหน่วยความจำ guest เพื่อหาฐานจริงของ object 1 จากนั้นรอการส่งต่อครั้งแรกที่ CR0.PE=1 และ descriptor ของ CS มี D=1 แล้วตรวจว่าที่อยู่ตรงกับฐานนั้นบวก entry จากหัว LE [ตัวตรวจการโหลดและ JMP](../src/runner/protected_mode.cpp) · [กลไกโหลด object และ fixup ใน PMODE/W อ้างอิง](https://github.com/amindlost/pmodew/blob/main/src/pmodewe.asm)

## หลักฐานจากไฟล์และผลรัน

หัว LE อยู่ที่ file offset `2728h` entry คือ object 1 offset `FF70h` และ stack คือ object 2 offset `1000h` หน้าแรกของ object 1 อยู่ที่ file offset `8C00h` จุดเข้าอยู่ที่ file offset `18B70h` คำสั่ง `E9 EF 87 02 00` ใช้ displacement `287EFh` บวกกับ offset หลังคำสั่ง `FF75h` ได้ `38764h` ค่าจาก objdump ด้านล่างใช้พิกัดในไฟล์ ส่วน `le_next` ใช้พิกัด runtime และ offset ภายใน object

```sh
od -An -tx4 -j 0x2740 -N 16 WorldRal/SETUP/SETUP.EXE
od -An -tx1 -j 0x2b4a -N 7 WorldRal/SETUP/SETUP.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x18b70 --stop-address=0x18b75 WorldRal/SETUP/SETUP.EXE
```

| สิ่งที่ตรวจ | ผลจาก SETUP จริง |
| --- | --- |
| การคัดหน้าแรก | DOS อ่านจาก file offset `8C00h` เข้าบัฟเฟอร์ แล้วสังเกตการคัดไป linear address `1F000h` ซึ่งเป็นฐานของ object 1 |
| Fixup แรก | ระเบียน `07 00 CC 0E 01 C0 0F` ที่ file offset `2B4Ah` เป็น offset fixup ขนาด 32 บิต จาก object 1 + `0ECCh` ไป object 1 + `0FC0h` หลังโหลดอ่านค่าได้ `1FFC0h` ตามฐานจริง |
| Entry 32 บิต | `CS:EIP=0860:0002EF70h`, CS base=0, PE=1 และ D=1 จึงเท่ากับ object 1 + `FF70h` stack ตอนเข้า `SS:ESP=0858:00084000h` โดย SS base=0 และหัว LE ระบุ object 2 offset `1000h` |
| ประมวลผล JMP | CPU อ่าน opcode `E9` และ rel32 `287EFh` จาก guest RAM ทำหนึ่งคำสั่งแล้วหยุดที่ `0860:00057764h` หรือ object 1 + `38764h` |

ในสำเนาทดสอบ เปลี่ยนจำนวนพารากราฟของ RALLY จาก `0282h` เป็น `0382h` ที่ file offset `0BFDh` และเปลี่ยน displacement ที่ file offset `18B71h` จาก `EF 87 02 00` เป็น `F7 87 02 00` PMODE/W โหลด object 1 ที่ `20000h` ค่า fixup ขยับเป็น `20FC0h` และ JMP ไป object 1 + `3876Ch` ตามข้อมูลใหม่ เมื่อเปลี่ยน opcode ที่ `18B70h` เป็น `90h` ตัวตรวจรายงานว่า entry ต้องเป็น JMP และหยุดพร้อมสถานะล้มเหลว

เฟสนี้จบหลังรัน JMP หนึ่งคำสั่ง งานอ่านและเขียน `SETUP.CFG` เป็นจุดตรวจของขั้น 1.8 สคริปต์ขั้น 1.1–1.6 ผ่านการตรวจย้อนหลัง
