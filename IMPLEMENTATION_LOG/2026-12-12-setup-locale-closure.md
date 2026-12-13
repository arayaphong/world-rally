# 1.3.3 · ปิดตัวจัดการ Language และ Keyboard Layout

ตัวจัดการเลือกภาษากับผังคีย์เขียนค่าลง CFG โหลดทรัพยากร ปิดเมนูย่อย และอัปเดตชื่อค่าที่แสดงในเมนูหลักด้วย C ทั้งตอนเลือกค่าและตอนเปิด SETUP ส่วนตัววาดเมนูใช้ตารางและข้อความที่โหลดจากไฟล์ของเกมเหมือนการตรวจรอบก่อน [ตัวโหลดและผลตรวจเดิม](2026-12-12-setup-config.md) · [ซอร์ส](../tools/decomp/src/dos/setup_locale_finish.c)

## ตรวจจากไบนารีอ้างอิง

ใช้ไฟล์เกมจากชุดที่เตรียมเล่น WAV `WorldRal/SETUP/SETUP.EXE` SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` สร้าง ELF i386 ฐาน `0x10000` ด้วย `le_image.load_le` และ `audit_le_procedures.write_analysis_elf` รูปแบบเดียวกับการตรวจตัวโหลดเดิม เพิ่มซิมโบล `setup_locale_accept_language`, `setup_locale_accept_keys` และ `setup_locale_refresh_reference` ด้วย `objcopy --add-symbol NAME=.text:OFFSET,global,function` ที่ object offset `0x367fd`, `0x37d5f` และ `0x3321f` ตามลำดับ ELF จากขั้นนี้ SHA-256 `91fc29a3022c6a0cd4535863d49e17676aa2a820c29cd7b03415f68972c606bf` จาก ELF วิเคราะห์ที่มีซิมโบล CFG เดิม เรียก `rea decompile setup.elf setup_locale_refresh_reference --provider ghidra --json` ด้วย REA 6.10.1 ได้ Evidence `ev_2a1ea4930ab3c93aa32130689291bcfb2ce45b8459cfe18fa330648aa24b661c` ใช้ `objdump -d -Mintel` ยืนยันรีจิสเตอร์ที่ใช้ส่งค่าและลำดับการเขียนหน่วยความจำ [REA](evidence/2026-12-12-setup-locale-closure/refresh.rea.json) · [Assembly](evidence/2026-12-12-setup-locale-closure/reference.asm)

| Object offset | สัญญาที่ตรวจได้ |
| --- | --- |
| `0x367fd`, `0x37d5f` | ใช้ argument DWORD ที่ `ESI+8` เลือกทรัพยากร ภาษาเขียน CFG `0x42` และผังคีย์เขียน `0x43` ใช้ค่าทั้ง DWORD กับตัวโหลด ตั้ง `0x42f6` กับ `0x42fa` เป็น 1 แล้วรีเฟรชชื่อทั้งสองแถว เขียนรหัสข้อผิดพลาด 3 หรือ 4 ที่ `0xf752` ทั้งกรณีสำเร็จและล้มเหลว คงค่า EAX จากผู้เรียกและใช้ carry จากตัวโหลดเลือกทางออก DOS ที่ `0x38bf0` |
| `0x3321f` | อัปเดตแถวข้อมูลภาษา `0x108` และแถวผังคีย์ `0x128` ด้วยค่าจาก CFG เริ่มค้นรายการที่แถวหลังหัวเมนูย่อยและหยุดที่ sentinel `0x4d456e64` เทียบค่า DWORD ของตัวเลือก แล้วแทนส่วนหลังเครื่องหมายโคลอนกับช่องว่างด้วยชื่อของตัวเลือก หากไม่พบค่าที่เลือก ใช้ข้อความสำรองในเกมที่ `0x2613` |
| `0x38ba0` | ทางเข้าเมนูหลักเรียก refresh เดียวกันหลังโหลดทรัพยากร ทั้งสาม CALL โดยตรงที่พบคือตอนยืนยันภาษากับผังคีย์ และตอนเริ่มเมนูหลัก LE fixup ไม่มีรายการชี้ตรงไปที่ตัว refresh |

บิลด์เปลี่ยน prefix ห้าไบต์ `508b4608a2` ที่ทางเข้าตัวจัดการทั้งสองจุดเป็น JMP ไปที่ตัวเชื่อม C โดย fixup ของ operand เดิมเริ่มถัดจากไบต์ที่ห้า และเปลี่ยน CALL `e87aa6ffff` ที่ `0x38ba0` ให้ชี้ไปตัวเชื่อม refresh ใน C ตัวเชื่อมอ่านตำแหน่งฐาน LE จาก EIP และเรียก C ด้วยฐาน, ตัวเลือกใน ESI และชนิดทรัพยากร จากนั้นคืนรีจิสเตอร์และค่า carry ให้ตัวเรียก ทาง carry ตั้งจะกระโดดเข้า DOS shutdown เดิม ตัว refresh จำกัดการเขียนไว้ในช่องข้อความ 41 ไบต์และคงข้อความเดิมเมื่อคำนำหน้าขาดเครื่องหมายโคลอนหรือไบต์คั่น ตัวเลือกปกติใช้คำนำหน้าและข้อความต่อท้ายจากทรัพยากรที่มากับเกม [สเปกแพตช์](../tools/decomp/tools/setup_locale_finish_patch.py) · [ตัวเชื่อม](../tools/decomp/src/dos/setup_locale_finish_abi.S) · [ไบต์แพตช์จากบิลด์ที่ทดสอบ](evidence/2026-12-12-setup-locale-closure/patch.json)

## ทำซ้ำและผลใน DOSBox

เตรียมโฟลเดอร์เกมจาก ZIP ด้วย `prepare-world-rally.pyz` แล้วเรียกจากรากโปรเจกต์ ตั้ง `game` ให้ชี้รากที่มี `WorldRal/` และ `wrf/` และตั้ง `out` ให้ชี้ไดเรกทอรีผลใหม่ ใช้ GCC i386, GNU Binutils, Python และ DOSBox Staging 0.83.1 [ตัวสั่งโพรบ](../tools/decomp/tools/check_setup_locale_finish_dosbox.py)

```sh
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
python3 -B tools/decomp/tools/build_setup_menu.py "$game/WorldRal/SETUP/SETUP.EXE" "$out/build"
python3 -B tools/decomp/tools/check_setup_locale_finish_dosbox.py \
  "$game" "$dosbox" "$out/build/SETUP.EXE" "$out/locale"
```

โพรบใส่ทางเข้าทดสอบและปลายทางข้อผิดพลาดเฉพาะในสำเนา EXE ใช้ `PROBE.IN` สองไบต์เก็บชนิดงานและค่าที่เลือก โหลดทรัพยากรเริ่มต้นอีกภาษาและอีกผังคีย์ตามกรณี แล้วเรียกตัวจัดการจากแถวจริงทั้งสี่แถว หรือเรียก target ของ CALL ก่อนเข้าเมนูหลักในกรณี startup เก็บ CFG สองไบต์ ค่า argument ของแถวทั้งสอง ธงออกและตำแหน่งเลือก รหัสข้อผิดพลาด carry และบัฟเฟอร์ข้อความสองช่อง ช่องละ 41 ไบต์ รวม 106 ไบต์ต่อกรณี แทนทางจบโปรแกรมกรณีไฟล์เกินขนาดด้วยการบันทึกว่าถึงปลายทางเดิมก่อนคืนมาที่โพรบ [ซอร์สโพรบ](../tools/decomp/tests/setup_locale_finish_probe.S)

บิลด์รวม SHA-256 `ec3eba854e0d7d11af1fc9f53f411efa80d671daf6d08b863d6f0834dfce4df9` ผ่าน 7 คู่ตรงทุกไบต์ ทั้งอังกฤษ ฝรั่งเศส UK Belgian และ startup รวมถึง LNG ขนาด 5,121 ไบต์กับ KB ขนาด 2,049 ไบต์ที่กระโดดไปทางออกข้อผิดพลาดพร้อม carry และรหัส 3 หรือ 4 ตามชนิดไฟล์ [รายงานโพรบ](evidence/2026-12-12-setup-locale-closure/dosbox.json)
