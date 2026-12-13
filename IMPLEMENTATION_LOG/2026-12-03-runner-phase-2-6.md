# เฟส 2.6 · รัน SPLIT และคืน RALLY จนขอเปิด BIGI

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` · คำค้น SPLIT.EXE, PMODE/W, LE, SPLIT.RAW, VGA, BIGI.EXE [แผนเฟส 2](LEAN_GAME_RUNNER_PHASE_2_PLAN.md) · [คำขอ SPLIT จากขั้น 2.5](2026-12-03-runner-phase-2-3-5.md)

## สร้างและตรวจซ้ำ

ใช้ Linux x86-64, C++17, `libx86emu` 3.7 และ Python 3 ตัวตรวจคัดลอกชุดของขั้น 2.5 แล้วเพิ่ม `WorldRal/LOGO/SPLIT.EXE`, `wrf/LOGO/SPLIT.RAW` และฟอนต์ที่ guest ขอใน `wrf/DATA` ได้แก่ `FONT8X82.COD`, `FONT8X16.COD`, `FON16X16.COD`, `SPD16X16.COD` และ `FNT32X32.COD` สำเนาทดสอบไม่มี `BIGI.EXE` เพราะขั้นนี้จบที่คำขอ EXEC ก่อนโหลด [สคริปต์ทดสอบ](../scripts/verify_runner.py)

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 2.6
```

| ไฟล์เป้าหมาย | SHA-256 |
| --- | --- |
| `WorldRal/LOGO/SPLIT.EXE` | `1bbbe4123680306de2f30171a8ff6abffe86783fb08bd6a1a7be73169f3c7fac` |
| `wrf/LOGO/SPLIT.RAW` | `08fe2346926343d1fc311e0433633e510dde8847787a5610a0a6220582c3f140` |
| `WorldRal/RALLY.EXE` | `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` |

## สิ่งที่เปลี่ยน

```diff
  2.5  RALLY ขอเปิด LOGO/SPLIT.EXE → หยุดก่อนโหลด
+ 2.6  EXEC ของ SPLIT → MZ → PMODE/W → LE และ JMP 32 บิต
+      → เปิดและอ่าน SPLIT.RAW → ตรวจภาพที่เกมเขียนลง VGA
+      → SPLIT ออกด้วย AH=4Ch → RALLY อ่าน AH=4Dh
+      → หยุดที่คำขอ EXEC ของ BIGI/BIGI.EXE ในขั้น 5
```

- ใช้การเตรียมหน่วยความจำ เปิด protected mode ตรวจหัว LE, fixup และคำสั่งกระโดดชุดเดียวกับ SETUP แล้วเดินต่อด้วยบริการ DOS และ VGA ที่ใช้ร่วมกัน SPLIT อ่านคีย์บอร์ดจาก `60h` ในตัวจัดการเวลา ตัวรันคืนค่าเมื่อไม่มี scan code และรองรับ `INT 21h / AX=0CFFh` สำหรับล้างคิวอินพุตที่ว่าง [โค้ด PMODE/W และจุดตรวจภาพ](../src/runner/protected_mode.cpp) · [บริการ DOS](../src/runner/dos.cpp)
- จุดตรวจภาพสะสมไบต์ที่ DOS ส่งเข้า guest และตรวจหน่วยความจำ VGA ใน Mode `13h` เป็นระยะ ภาพผ่านเมื่อค่าดัชนีทั้ง 64,000 ไบต์ตรงกับส่วนพิกเซลของ RAW ตั้งแต่ offset `800` ตัวตรวจคืนผลให้ RALLY เดินตามตารางของเกม [จุดเดินโปรแกรม](../src/runner/main.cpp)

## หลักฐานจากไบนารีและการรัน

| จุดตรวจ | ผลที่ยืนยัน |
| --- | --- |
| MZ → LE | SPLIT เริ่มจาก MZ `0000:005Eh` สัมพัทธ์กับ load segment และ PMODE/W โหลด object 1 ที่ `101000h` ค่า fixup ที่ `object 1 + 0789h` ชี้ไป `object 1 + 07D4h` |
| คำสั่ง 32 บิต | หัว LE ระบุจุดเข้า `object 1 + 067Bh` คำสั่ง `E9 19 1B 02 00` อยู่ที่ file offset `507Bh` รันจริงจาก `0860:10167Bh` ไป `0860:123199h` หรือ `object 1 + 22199h` |
| ไฟล์และภาพ | SPLIT เปลี่ยนไดเรกทอรีไป `C:\wrf\` แล้วเปิด `LOGO\SPLIT.RAW` อ่าน 15 ช่วงขนาด `1000h` และช่วงท้าย `0D20h` รวม 64,800 ไบต์ แต่ละช่วงตรงกับข้อมูลต้นทาง ภาพ 320×200 ใน `A000:0000h` ตรงกับพิกเซลทั้งภาพ ค่าตรวจ FNV-1a ของพิกเซลคือ `396F4320h` |
| การคืน RALLY | SPLIT ส่ง `AX=4C00h` ที่ `0860:101931h` และผ่านสะพาน DOS ไปจบที่ `1283:0D7Ch` RALLY กลับมาที่ `1000:0A19h` อ่าน `AH=4Dh` ที่ `1000:0AA4h` ได้ `AL=0` แล้วส่ง `AX=4B00h` ที่ `1000:0A17h` สำหรับ `C:\WorldRal\bigi\bigi.exe` ในขั้น 5 |

การตรวจไบนารีต่อไปนี้ใช้ file offset สำหรับ SPLIT และฐานวิเคราะห์ `10000h` สำหรับ RALLY

```sh
split_exe=WorldRal/LOGO/SPLIT.EXE
od -An -tx1 -j 0x3152 -N 7 "$split_exe"
objdump -D -b binary -m i386 -M intel --start-address=0x507b --stop-address=0x5080 "$split_exe"
objdump -D -b binary -m i386 -M intel --start-address=0x532f --stop-address=0x533a "$split_exe"
objdump -D -b binary -m i386 -M intel --start-address=0x26e07 --stop-address=0x26e6a "$split_exe"
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x10e72 --stop-address=0x10e9e WorldRal/RALLY.EXE
```

- ที่ `26E0Dh` SPLIT ใช้ `IN AL,60h` หลังเขียน PIT ที่ `40h` ตัวรันลองครั้งแรกแล้วหยุดที่พอร์ตนี้ เมื่อให้สถานะคีย์บอร์ดว่าง โค้ดจึงเดินต่อจนร้องขอ `AX=0CFFh` ที่ file offset `5333h–5337h` จากนั้นจบผ่าน `5331h` ในรอบที่เพิ่มบริการล้างคิวแล้ว
- โปรแกรมทดสอบชั่วคราวข้ามการรัน FADE เพื่อไล่เฉพาะ SPLIT การลองด้วยไฟล์น้อยเกินไปพบทางออก `AL=2` เมื่อเปิดฟอนต์ที่ขาด ผลตรวจรับบนตัวรันจริงเปิดจาก RALLY ผ่าน SETUP และ FADE ครบก่อนถึง SPLIT
- ตัวจัดการของ RALLY ขั้น 8 เริ่มที่ `10E72h` หลัง SPLIT จบจะคัดบล็อก VGA กลับ เขียน `FFFFFFFFh` ที่ `DS:06DFh` และตั้งขั้น `5` ที่ `10E96h` ลำดับที่เห็นจากการรันตรงกับคำสั่งในไบนารี [โครงสร้างบล็อกสถานะ](IMPLEMENTATION_LOG/docs/architecture/game-runtime.md#shared-state) · [ลำดับเปิดไฟล์ชุดพร้อมเล่น](logs/re-knowledge-phase-4-open.trace)

ชุดทดสอบ 1.1–1.9 และ 2.1–2.6 ผ่านครบ ขั้น 2.6 ผ่านซ้ำเมื่อบิลด์ด้วย `-Werror` และ UndefinedBehaviorSanitizer

ขั้นนี้หยุดที่คำขอ BIGI งานโหลด BIGI และตรวจคำขอเปิดเพลงเป็นขั้น 2.7
