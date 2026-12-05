# 1.3.6 · บิลด์ START.EXE และตรวจการเลือกเมนู

**ผ่านจุดตรวจ 1.3.6** ให้ RALLY เปิด START ที่บิลด์จาก C ตรวจพื้นหลัง VGA การเลื่อนรายการด้วยปุ่มขึ้นและลง และการส่งสถานะไป INTRO2 หรือ HISCORE บนตัวรันปกติ รอบ HISCORE โหลดตารางจริง กด Esc แล้วกลับ START ได้ ทดสอบทางหมดเวลาเข้าเดโมแยกบน DOSBox [แผน 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ซอร์ส C](../decomp/src/dos/start.c) · [START.EXE](../decomp/bin/START.EXE)

| อินพุตหรือเอาต์พุต | SHA-256 |
| --- | --- |
| `WorldRal/START/START.EXE` อ้างอิง | `3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a` |
| `WorldRal/SETUP/SETUP.EXE` ที่ให้ PMODE/W stub | `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` |
| `wrf/START/BG_LOGO.RAW` | `ffe180b6f66267c674d4a48bf73dbe3cef68e24b2089ab06ea7b1c025fee8cf6` |
| `decomp/bin/START.EXE` จาก C | `cc71a61265208f1454a9cccb4f590488fd6946e10cad0b891df5209ccb9f685c` |

## REA และสัญญาที่ใช้

ใช้ REA 6.10.1 และ Ghidra 12.2 กับ ELF i386 ที่สร้างจาก LE object 1 โดยแมปที่ `0x10000` ข้อมูลหน้าแรกใน EXE อ้างอิงเริ่มที่ `0x6E00` ดังนั้น file offset คือ linear address ลบ `0x9200` ใช้ข้อจำกัดการเปิด MZ+LE โดยตรงที่บันทึกไว้ก่อนหน้า แยกการตีความเงื่อนไขจาก decompiler ออกจากค่าที่ตรวจใน assembly และ trace [บัญชี LE](2026-12-05-modern-os-port-1-3-le.md) · [ข้อมูลแมป START](evidence/2026-12-05-start-rebuild/reference-le.json) · [หลักฐาน REA](evidence/2026-12-05-start-rebuild/reference.rea.json)

| ตำแหน่งใน ELF อ้างอิง | สิ่งที่ยืนยัน |
| --- | --- |
| `0x32F79`, `0x34A14` | ทางเข้ารัน START และเตรียมเมนู คัดภาพ RAW ข้ามหัว 800 ไบต์ และตั้งตัวนับเข้าเดโมที่ 700 Evidence IDs `ev_eb18f409ca107d60b9cab4336eaf9917d32aff517bcb60e72babdf734b7a1d82` และ `ev_e05b583ad13a0c739fc4d918944cfa0c3f760ed792c3757d85480d5e93c35d34` |
| `0x34C38–0x34E6D`, ตาราง `0x106F8` | Up และ Down เลื่อนแบบวนรอบและกันการกดค้าง Enter กับ Space เลือกค่าจากตาราง `3, 2, 12, FFFFFFFFh` ตามรายการ START, SETUP, HIGH SCORES, QUIT ส่วน Esc เลือกออกและหมดเวลาเลือก 5 Evidence ID `ev_6d64011207f152c775daa2d421493130d7458b54bc67571b2939830e562ff44d` |
| `0x34FC3–0x34FE5` | เขียนดัชนีปลายทางเป็น DWORD ที่สถานะ `+CBh` และเขียน `FFFFFFFEh` ที่ `+CFh` ก่อนคัดสถานะกลับ 219 ไบต์ไปยัง `A000:FA00` |
| `0x34934–0x3494F` | คัด 16,000 dwords ลง VGA ตำแหน่งที่ตัวรันใช้สังเกตจบ blit ของตัวอ้างอิง Evidence ID `ev_1d2e59cb907014c2f28f0070c18af3a03c4fa7b894807d29cee8ad5eb67712c0` |

[assembly ตอนส่งสถานะ](evidence/2026-12-05-start-rebuild/reference-handoff.asm) · [ผลวัดเมนูเดิมบนตัวรัน](2026-12-03-runner-phase-2-9-11.md) · [ผลเปิด HISCORE และ INTRO2 เดิม](2026-12-03-runner-phase-3B.md)

รุ่น C อ่าน `SETUP.CFG` 68 ไบต์ รับพาธทรัพยากรจากบรรทัดที่สองของ `ROOTS.DIR` และใช้ตัวอ่าน indexed RAW ในโครงการตรวจพื้นหลัง 320×200 กับพาเลต RGB 256 สี วาดข้อความด้วยอักษร 5×7 และแถบสีในส่วนล่างของจอ อ่านสถานะคิวจากพอร์ต `64h` แล้วดึง make/break จาก `60h` โดย mask IRQ1 ชั่วคราวและคืน mask เมื่อจบ ใช้ VGA retrace คุมจังหวะวาด นับ 700 retraces ขณะไม่มีการเลื่อนรายการ และลดพาเลต 8 ขั้นก่อนส่งสถานะ

ตัวรันรองรับอ่านสถานะคิวคีย์บอร์ดที่ `64h` ผ่านคิว X11 ที่มีอยู่ และสังเกตการเขียน dword สุดท้ายของเฟรม VGA สำหรับ START ที่บิลด์จาก C จุดตรวจ EXE อ้างอิงยังใช้ตำแหน่งคำสั่งเดิม ตั้ง `WRF_START_FRAME_PREFIX` เพื่อเก็บเฟรม 320×200 เมื่อ RGB เปลี่ยน ตัวตรวจนำภาพเฟรมจริงมาตรวจตำแหน่งแถบเลือก [การสังเกต START](../runner/protected_mode.cpp) · [คิวคีย์บอร์ด X11](../runner/frontend.cpp)

ตัวบิลด์ใช้ GCC 16.2.1 i386, GNU Binutils 2.47 และตัวบิลด์ LE ร่วมกับ SETUP จุดเข้า LE `0` กระโดดไป `0x10005` ตอนแมป ELF แล้วเรียก `start_main` ที่ `0x101BB` ก่อนใช้ DOS `INT 21h` คืนรหัส [ข้อมูลแมปตัวบิลด์](evidence/2026-12-05-start-rebuild/candidate-le.json) · [ผลตรวจทางเข้าจาก REA](evidence/2026-12-05-start-rebuild/candidate.rea.json)

## ทำซ้ำและผลตรวจ

รันจากรากโปรเจกต์โดยใช้ ZIP ต้นทาง โปรแกรมเตรียมเกมใน repo, X11 ที่เข้าถึงได้ผ่าน `DISPLAY` และ DOSBox Staging 0.83.1 สคริปต์บิลด์ตัวรันและ START จากไดเรกทอรีว่าง แล้วรันคู่เทียบในสำเนาคนละชุด

```sh
work=$(mktemp -d)
decomp/tools/run_start_checks.sh \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  "$work/start"
cmp decomp/bin/START.EXE "$work/start/START.EXE"
```

- พื้นหลัง 120 แถวแรกตรงกันทุก RGB ไบต์ SHA-256 `d3f44b80688e9854f63b50f93cba1bd96b14cf900720cce53e242c68d9abd18a` พาเลต DAC ให้ FNV-1a `08867f07` ตัวตรวจยืนยันภาพตามหน้าต่าง X11 และเฟรมจาก VGA โดยตรง [รายงานคู่เทียบ](evidence/2026-12-05-start-rebuild/game-comparison.json)
- รอบเริ่มแข่งกด Down แล้ว Up ได้ตัวเลือก `0 → 1 → 0` พร้อมกลับมาเป็นเฟรมตั้งต้น เมื่อกด Enter ทั้งสองคืน DOS 0 และสถานะ 219 ไบต์ตรงกันโดย `+CBh = 3` และ `+CFh = FFFFFFFEh` RALLY ขอเปิด `GO/INTRO2.EXE` ตามจุดตรวจ 3.5 [trace ตัวบิลด์](evidence/2026-12-05-start-rebuild/intro2-candidate.trace)
- รอบตารางคะแนนกด Down สองครั้งได้ `0 → 1 → 2` กด Enter ส่ง `+CBh = 12` พร้อมบล็อก 219 ไบต์และรหัสออก 0 ตรงกัน ทั้งสองโหลด HISCORE และตาราง 512 ไบต์ จากนั้น Esc คืนเมนู START ที่รายการแรก [trace ตัวบิลด์](evidence/2026-12-05-start-rebuild/hiscore-candidate.trace) · [เฟรม VGA 320×200 ก่อนยืนยัน](evidence/2026-12-05-start-rebuild/high-scores-selected.png)
- รอบ DOSBox ปล่อยหมดเวลาโดยไม่มีคีย์ RALLY เรียก ROLLING จำลอง ซึ่งอ่านธง `5` กับเครื่องหมายเดโม `12345678h` แล้วคืน 9 ให้ RALLY จบด้วย 20 ทั้งคู่ ชุดทดสอบ X11 ผ่านซ้ำเมื่อใช้ผลบิลด์ก่อนหน้าทั้งห้าตัวในเส้นทางเปิดเกม [ผลตรวจ DOSBox](evidence/2026-12-05-start-rebuild/dosbox.json)

ส่วนล่างของเฟรมรุ่น C ใช้รูปแบบป้ายและแถบเลือกใหม่ เอฟเฟกต์เสียงจาก `EXTRA.MOD` กับอินพุตจอยสติ๊กเดิมยังเป็นงานค้างของเมนู C จุดตรวจ 1.3.6 ครอบคลุมคีย์บอร์ด ภาพพื้นหลัง การเปลี่ยนแถบเลือก และสถานะส่งต่อของเส้นทางที่ระบุ

## การทดลองก่อนผ่าน

- รอบทดสอบหน้าต่างแรกหมดเวลารอภาพที่ 15 วินาทีระหว่าง FADE ตัวอ้างอิง เปลี่ยนเวลารอเฟรมแรกเป็น 120 วินาทีตามตัวตรวจเปิดเกมเดิม
- ตัวบิลด์แรกเขียนเพียง `+CBh` การเทียบพบไบต์เดียวต่างกันที่ `+CFh` ตัวอ้างอิงส่ง `FEh` แต่ตัวบิลด์ส่ง `FFh` ที่รับมาจาก BIGI ตรวจคำสั่ง `0x34FD6` แล้วแก้ให้เขียน DWORD `FFFFFFFEh` ก่อนคืน DOS 0 ผลเปรียบเทียบรอบถัดมาตรงกันทั้ง 219 ไบต์
