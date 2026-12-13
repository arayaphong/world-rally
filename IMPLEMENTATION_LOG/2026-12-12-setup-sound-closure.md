# 1.3.3 · ปิดทางรับทราบคำเตือน Sound ใน SETUP

เมื่อกด Accept ตัวตรวจอุปกรณ์เสียงใน C จะยืนยันการตั้งค่าหรือเปิดคำเตือนแล้วรอให้ปล่อยคีย์เดิม กดคีย์รับทราบ และปล่อยคีย์นั้นก่อนกลับเข้าเมนู Sound ตัวควบคุมคำเตือนใช้ C เรียกตัววาดหนึ่งเฟรมของเกม ด้วยฟอนต์และข้อความจากไฟล์ภาษาที่ SETUP โหลดไว้ [งานตรวจอุปกรณ์ก่อนหน้า](2026-12-12-setup-sound-platform.md) · [ซอร์ส](../tools/decomp/src/dos/setup_sound_platform.c)

## หลักฐานและข้อสัญญา

อินพุตคือ Prepared `WorldRal/SETUP/SETUP.EXE` SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` ใช้ ELF i386 ฐาน `0x10000` ที่บันทึก CFG และภาษาระบุไว้ SHA-256 `317e211f5fb9bbe5da7e9416dd2b009b6cabbf7acbeb5028e6d5e1f9d4ebf7e2` เพิ่มซิมโบลด้วย `objcopy --add-symbol setup_sound_accept_ref=.text:0x3381c,global,function` ผลได้ ELF SHA-256 `6c13a422856d59e133594bde0616ec238bef43e0f5842678357bbb7f75d3c9f5` ใช้ REA 6.10.1 / Ghidra 12.2 ด้วย `rea decompile sound.elf ram:0x4381c --provider ghidra --json` ได้หลักฐาน `ev_2c61b5b5c355e40cd839fb639248de21f00299d44f263828abf639e8858fc3c1` ตรวจรีจิสเตอร์ การอ้างอิงหน่วยความจำ และทิศทางเงื่อนไขซ้ำจาก objdump 2.47 [วิธีเตรียม ELF](2026-12-12-setup-config.md#อินพุตและหลักฐาน-rea) · [REA](evidence/2026-12-12-setup-sound-closure/accept.rea.json) · [Assembly](evidence/2026-12-12-setup-sound-closure/reference.asm)

| ออฟเซ็ต LE | สิ่งที่สังเกตจากไบนารีอ้างอิง |
| --- | --- |
| `0x3381c–0x33889` | กรณีตรวจอุปกรณ์ผ่านตั้ง DWORD ที่ `0x42f6` และ `0x42fa` เป็น 1 คืน EAX เดิมพร้อม CF=0 และ ZF=1 |
| `0x3388a–0x33980` | รอจังหวะเฟรม ส่งเฟรมก่อนหน้า วาดพื้นหลัง และเตรียมเฟรมคำเตือนจากข้อความสองรายการที่ `0x3c2f`, `0x3c58` ด้วยตัววาดฟอนต์เดิม |
| `0x33981`, `0x33a87`, `0x33b8d` | อ่านไบต์คีย์ล่าสุดจาก `0x2416c` หลังเตรียมเฟรม ในสามเฟสตามลำดับต้องเห็น bit 7 เป็น 1, 0, 1 เฟสใดที่ค่ายังต่างจากที่รอจะวนเตรียมเฟรมต่อ |
| `0x33b96–0x33b9d` | เมื่อปล่อยคีย์ครบจึงคืน EAX เดิม พร้อม CF=1 จาก `BT` ตัวสุดท้าย ธงเมนูยังอยู่ตามค่าก่อนกด Accept จึงกลับเข้าหน้า Sound เพื่อแก้ค่าตั้งหรือยกเลิกได้ |

โค้ด C ใช้การอ่านแบบ volatile เพื่อรับ scan code ที่ IRQ อัปเดตในแต่ละเฟรม วงรอบทั้งสามเฟสเรียกจุดเริ่ม `0x3388a` เดียวกัน แพตช์เปลี่ยน opcode `a0` เป็น `c3` ที่ `0x33981` ให้คืนกลับทันทีหลังเตรียมเฟรม ตัวโหลด LE ยังเขียน fixup หลัง opcode ตำแหน่งเดิม ตัวเชื่อม i386 รักษารีจิสเตอร์ของผู้เรียกและคืน carry ตามผลตรวจ [แพตช์และออฟเซ็ตไฟล์](evidence/2026-12-12-setup-sound-closure/patch.json) · [ตัวเชื่อม](../tools/decomp/src/dos/setup_sound_platform_abi.S) · [สเปกแพตช์](../tools/decomp/tools/setup_sound_platform_patch.py)

## ตรวจซ้ำใน DOSBox

บิลด์จากรากโปรเจกต์ด้วย GCC 16.2.1 และ GNU Binutils 2.47 ใช้ DOSBox Staging 0.83.1 และไดเรกทอรีผลใหม่

```sh
python3 -B tools/decomp/tools/build_setup_menu.py WorldRal/SETUP/SETUP.EXE build/setup-sound-final
python3 -B tools/decomp/tools/check_setup_sound_platform_dosbox.py \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  WorldRal/SETUP/SETUP.EXE build/setup-sound-final/SETUP.EXE build/setup-sound-final-check
```

ตัวตรวจเรียก Accept จริงใน EXE สำเนา เปลี่ยนเฉพาะคำสั่งรอเฟรมให้ป้อนคีย์คงที่และข้ามการส่งพิกเซลของโพรบแบบ offscreen ลำดับคีย์ `1c 30 9c 80 01 50 d0` ครอบคลุมการรอค้างในแต่ละเฟส ตรวจ EAX, CF/ZF ทางสำเร็จ, CF ทางคำเตือน, ค่า Leave/Redraw, จำนวนเฟรม, คีย์สุดท้าย และ CFG ครบ 68 ไบต์ก่อนและหลังเรียก ทางแจ้งข้อผิดพลาดรวมกรณีชนิดการ์ดนอกตาราง พอร์ตผิด และการเลือก Sound Blaster หรือ UltraSound เมื่อ DOSBox ปิดอุปกรณ์ [ตัวตรวจ](../tools/decomp/tools/check_setup_sound_platform_dosbox.py) · [โพรบ](../tools/decomp/tests/setup_sound_platform_probe.S)

บิลด์รวมระหว่างตรวจ SHA-256 `ec3eba854e0d7d11af1fc9f53f411efa80d671daf6d08b863d6f0834dfce4df9` ผ่าน 33 คู่บนโปรไฟล์ไม่มีฮาร์ดแวร์, SB16 และ UltraSound ทั้ง 7 กรณีสำเร็จไม่เปิดคำเตือน ทั้ง 26 กรณีคำเตือนรอครบ 7 เฟรม คีย์สุดท้ายเท่ากับ `d0h` และค่าตั้งบนเมนูอยู่ตามเดิม ระเบียนรวม 528 ไบต์ต่อฝั่งได้ SHA-256 `0816373bdffcef22ecf327dd35108a48b58507340b6159a80bc3debddb5a205e` ตรงกัน [ผล DOSBox](evidence/2026-12-12-setup-sound-closure/dosbox.json)

โพรบรอบแรกบันทึกฝั่งอ้างอิงได้ 176 ไบต์ในโปรไฟล์ไม่มีฮาร์ดแวร์ แต่ฝั่ง C หยุดหลังระเบียนแรก 16 ไบต์ ตัวสังเกตสมมติว่า EBP ยังเป็นฐานของโพรบ ขณะที่ C ใช้ EBP ทำ stack frame แก้โพรบให้หาฐาน LE ด้วย EIP ที่จุดสังเกตและรักษา EAX/ECX/EDX แล้วผ่านทั้ง 33 กรณี [ผลรอบแรกและสาเหตุ](evidence/2026-12-12-setup-sound-closure/initial-trial.json)
