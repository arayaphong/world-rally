# 1.3.6 · ตรวจ START ด้วยภาพเมนูต้นฉบับ

ฉบับปัจจุบันใช้การวาดเมนู การรับคีย์ และจังหวะเฟดจาก `WorldRal/START/START.EXE` อ้างอิง โค้ด C รับผิดชอบการเขียนผลเลือกรายการก่อนคืนสถานะให้ RALLY การบิลด์เป็น C ทั้งไฟล์ยังอยู่ระหว่างดำเนินการ [แผนงาน](MODERN_OS_PORT_PLAN.md) · [ผลทดลองเลย์เอาต์ C ชุดแรก](2026-12-05-modern-os-port-1-3-6-start.md)

## ตำแหน่งและสัญญาที่ใช้

| รายการ | ค่า |
| --- | --- |
| SHA-256 ของ START อ้างอิง | `3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a` |
| SHA-256 ของ START หลังแพตช์ | `dd75aa9fb75d91d1069a2f97835087526193b3f49854c4f6ea9adf243403fa21` |
| ช่วงแพตช์ | file offset `0x2BDD3–0x2BDDC` ขนาด 10 ไบต์ |
| ไบต์เดิม | `89 43 0B C7 43 0F FE FF FF FF` |
| ไบต์ใหม่ | `C7 43 0F FE FF FF FF 89 43 0B` |

หลักฐาน REA เดิมแสดงว่าช่วง `0x34FC3–0x34FDD` ใน ELF ที่แมปฐาน `0x10000` รับรหัสรายการใน EAX และชี้ EBX ไปที่สถานะ `+C0h` โค้ดอ้างอิงเขียนรหัสรายการที่ `+CBh` และธง `FFFFFFFEh` ที่ `+CFh` จากนั้นกระโดดไป `0x34FE0` เพื่อเรียกรูทีนคัดสถานะ 219 ไบต์ไป `A000:FA00` [assembly อ้างอิง](evidence/2026-12-05-start-rebuild/reference-handoff.asm) · [REA อ้างอิง](evidence/2026-12-05-start-rebuild/reference.rea.json)

C ใช้ EAX ผ่าน `regparm(1)` และผูกตัวชี้กับ EBX ตามสัญญาเดิม เขียนธงก่อนรหัสรายการและปล่อยให้คำสั่งเดิมคัดบล็อกหลังเขียนครบทั้งสอง DWORD ตัวบิลด์ตรวจว่าคอมไพเลอร์สร้างเพียงคำสั่งเขียนสองคำสั่งและ `RET` ไม่มี relocation ในช่วงแพตช์ แล้วนำเฉพาะสองคำสั่งเขียนไปวางในที่เดิม ก่อนคำสั่งกระโดดที่ file offset `0x2BDDD` ไฟล์ทั้งสองยาว 1,408,288 ไบต์ [ซอร์ส C](../tools/decomp/src/dos/start.c) · [ตัวบิลด์](../tools/decomp/tools/build_start.py) · [assembly หลังแพตช์](evidence/2026-12-05-start-frame-parity/handoff-patch.asm)

ใช้ REA 6.10.1 กับ Ghidra 12.2 ตรวจที่ `0x34FC3` หลังแมปผลบิลด์เป็น ELF i386 ด้วย `le_image.py` และ `audit_le_procedures.py` SHA-256 ของ ELF คือ `158826f3bb00186ccbdfddec8db76e6480d1eddb04a129499bb3531ad7763bd8` Evidence `ev_7247b9ae6c874502b71236c09e0cd6d742b1699f6e2ef61207fe07a013aea8ae` ตัวรันบันทึกเหตุการณ์ `start_handoff_c` เมื่อ guest เข้าโค้ด C ที่ object offset `0x24FD3` [REA หลังแพตช์](evidence/2026-12-05-start-frame-parity/handoff-patch.rea.json)

## ทำซ้ำ

ใช้ GCC 16.2.1, Binutils 2.47, X11 ผ่าน `DISPLAY` และ DOSBox Staging 0.83.1 ตัวตรวจรันคู่เทียบจาก ZIP เดียวกัน สลับเฉพาะ `START.EXE` ในชุดทดสอบ

```sh
work=$(mktemp -d)
tools/decomp/tools/run_start_checks.sh \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox "$work/start"
```

ผลคือ `$work/start/START.EXE` สำหรับใช้ในสำเนาชุดเกม พร้อม `game-check/comparison.json`, trace, PPM และ `dosbox.json` ตัวรันจับ VGA 320×200 หลัง blit ที่ object offset `0x2494F` ผ่าน `WRF_START_FRAME_PREFIX` ตัวตรวจเทียบ RGB ครบ 192,000 ไบต์ต่อเฟรม

## ผลตรวจ

- เส้นทางเริ่มแข่งกด Up, Down, Down, Up ได้รายการ `0 → 3 → 0 → 1 → 0` ครอบคลุมการวนจาก START ไป QUIT และกลับ กด Enter แล้วโค้ด C รับค่า 3 คืน DOS 0 พร้อมสถานะ 219 ไบต์ตรงกัน RALLY ขอเปิด INTRO2 [รายงานเทียบ](evidence/2026-12-05-start-frame-parity/comparison.json) · [trace](evidence/2026-12-05-start-frame-parity/intro2-candidate.trace)
- เส้นทาง High Scores กด Down สองครั้งแล้ว Enter โค้ด C รับค่า 12 ทั้งสองชุดเปิด HISCORE จริง อ่านตาราง 512 ไบต์ และกด Esc เพื่อกลับเมนูที่รายการ START ทั้ง 9 เฟรมจุดตรวจจากสองเส้นทางตรงกันทุกพิกเซล และไฟล์ VGA PPM ที่เก็บได้ 24 เฟรมตรงกันทุกพิกเซลเช่นกัน รวมเฟรมระหว่างเฟด [trace](evidence/2026-12-05-start-frame-parity/hiscore-candidate.trace) · [เฟรม High Scores ก่อนกด Enter](evidence/2026-12-05-start-frame-parity/high-scores-selected.png)
- รอบ DOSBox ปล่อยให้หมดเวลา ตัวรับ ROLLING ทดสอบเห็น `+CBh = 5`, `+CFh = FFFFFFFEh` และ `+D3h = 12345678h` ทั้งคู่ ส่วนรอบ X11 ที่ใช้ผลบิลด์ RALLY, SETUP, FADE, SPLIT และ BIGI ใน repo ผ่านทั้งสองเส้นทางด้วย [ผล DOSBox](evidence/2026-12-05-start-frame-parity/dosbox.json)

แทนที่ตัวบิลด์เมนู C ชุดแรกด้วยสคริปต์แพตช์จากไฟล์อ้างอิงและผลบิลด์ในไดเรกทอรีท้องถิ่น บันทึกชุดแรกยังเก็บผลที่พื้นหลัง 120 แถวตรงกันและเฟรมเต็มต่างกัน ใช้เป็นหลักฐานว่าตัวตรวจเดิมครอบคลุมภาพส่วนใด [ผลเทียบตัวบิลด์เมนูชุดแรก](evidence/2026-12-05-start-rebuild/game-comparison.json)
