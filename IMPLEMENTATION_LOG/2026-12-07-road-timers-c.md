# ย้ายตัวนับเวลาและบิตคำสั่งชั่วคราวของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, race timers, cooldown, target timeout, LE, DOSBox

งาน 14 ย้ายตัวนับและการอัปเดตธงที่กระจายอยู่ห้าช่วงของลูปแข่ง บิลด์ DOS `ROAD.EXE` รวมงาน 1–14 โดยให้ลูป LE เรียก C ตามรอยต่อเดิม คำว่า delta ในบันทึกนี้คือจำนวน tick ที่ `D LE 0x14200` พิกัด LE อ้างออฟเซ็ตออบเจ็กต์ 1 ส่วน `รถ+` อ้างระเบียนขนาด `0x148` ไบต์ [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [สัญญาข้อมูล](ROAD_SCOTLAND_C_CONTRACTS_PLAN.md) · [งานคำสั่งเสริม](2026-12-07-road-powerup-c.md)

## หลักฐานและพฤติกรรม

ตรวจ ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 32 บิตฐาน 0 เพื่อหาผู้เขียนตัวนับและผลที่ช่วงถัดไปอ่าน ไฟล์รุ่นนี้เริ่มข้อมูลออบเจ็กต์ที่ `0xDE00` จึงแปลงพิกัดที่ REA อ่านกลับเป็นพิกัด LE ด้วยการลบ `0xDE00` [ชุดหลักฐาน REA](evidence/2026-12-07-road-timers-c/rea-timers-bundle.json) · [ผลตรวจความครอบคลุมเดิม](2026-12-07-road-scotland-audit.md)

| ช่วง LE | สิ่งที่อ่านได้จากคำสั่ง |
| --- | --- |
| `0x510D6` → `0x51177` | เมื่อ signed countdown ที่ `0x593DE ≤ 0` และบิตล่างสองบิตของ `EBP` เปิด ให้หัก delta จากตัวนับ 32 บิตที่เป็นบวกที่ `0x511DE/0x511E2` จากนั้นใช้ค่า signed ที่ `0x511DA` ถ้าอยู่ในช่วง `0xF000..0x12000` ให้ตั้งตัวนับแรกเป็น 200 ถ้าสูงกว่านั้นให้ตั้งตัวนับที่สองเป็น 200 ทั้งสองทางล้างค่า `0x511DA` แขนงนี้ส่ง delta ใน `EAX` จากนั้นถ้าบิต 0 ของ `EBP` เปิดและอันดับจบที่ `รถ+0xE4` ต่างจาก `−1` ให้ล้างบิตเร่ง `0x20000000` ใน `EBP` กับ `รถ+0xCC` |
| `0x51DD8` → `0x51DF2` | ล้างบิต `0x80000`, `0x8000` และ `0x08000000` ใน `รถ+0xCC` แล้วบันทึกค่า `EBP` เต็ม 32 บิตลง `รถ+0xD0` คำสั่งบันทึกอยู่ที่ LE `0x51DEC` (file `0x5FBEC`) แก้พิกัดที่เคยจดเป็น `0x51BEC` ในบันทึกเดิมแล้ว |
| `0x51E64` → `RET` ที่ `0x51EA5` | เริ่มจาก selector ที่ `รถ+0x114` บวก 9 ถ้าคูลดาวน์ signed ที่ `รถ+0x10C` เป็นบวก ให้หัก delta คำนวณ `((((lateral \| lateral_fraction) ^ distance) + distance_fraction) − height) × D LE 0x6805C` แบบ 32 บิต แล้วส่งผลคูณใน `EBX` ใช้ผลบวกของสองไบต์ล่าง mod 8 บวก 8 เป็นไบต์ล่างของ `EAX` คง 24 บิตบนจาก selector บวก 9 ทั้งสองทางเขียนไบต์ล่างลง `0x4A0C0` |
| `0x52F24` → `RET` ที่ `0x52FEB` | อ่านจำนวนที่ `0x529CA` และช่อง 8 ไบต์จาก `0x529CC` แต่ละช่องเก็บตัวชี้วัตถุกับอัตรา signed 32 บิต เพิ่ม `W วัตถุ+0x02` ด้วย 16 บิตล่างของอัตราคูณ delta เมื่อพิกัด signed อยู่ที่ `≤ −400` หรือ `≥ 1200` และอัตราชี้ออก ให้กลับเครื่องหมายอัตราโดยคงพิกัดที่ไปถึง หัก delta จากตัวนับ signed word ที่เป็นบวกที่ `รถ+0x118/+0x11A/+0x11C` คงผล word แม้เลยศูนย์ ถ้าเวลาเป้าหมาย `W 0x5294E` เป็นบวก ให้ตั้งบิต `0x08000000` สำหรับรถทุกช่องยกเว้นช่อง `W 0x5294C` แล้วล้างบิตขอใช้คำสั่ง `0x10000` ที่ `รถ+0xCC` |
| `0x530BC` → `0x530E5` | ถ้าช่องเป้าหมายต่างจาก `FFFFh` ให้หัก delta แบบ word จากเวลาเป้าหมายและส่ง delta ใน `EAX` ถ้าผล signed `≤ 0` ให้ตั้งช่องเป็น `FFFFh` โดยเก็บค่าเวลาที่หักแล้ว จากนั้นเข้าช่วงอัปเดตจานสีที่ `0x530E5` |

| ช่วง | ออฟเซ็ตไฟล์ จำนวนไบต์ และ Evidence ID |
| --- | --- |
| ก่อนความเร็ว | `0x5EED6` · 161 · `ev_432bff90eb1a398bd1f4ea01cb9000b8c0a5f6e4dc4be442640ec9be1fe230dc` |
| ล้างและบันทึกธง | `0x5FBD8` · 26 · `ev_5f7aacd936796ae0b62c896f63b08a30fd2f18cd64b9363ca0f5c8b40023cebf` |
| คูลดาวน์และไอคอน | `0x5FC64` · 66 · `ev_dd90929a7135ed740c9e9e7b4386fb4f80c99dc2ef0048adf3a66d5ee99861f2` |
| หลังคำสั่งเสริม | `0x60D24` · 200 · `ev_53bce3ddbf54cddca6f650b888cef35663d96318ae92eb8dace70bf7abc1af2d` |
| หมดเวลาเป้าหมาย | `0x60EBC` · 41 · `ev_fc12f44d041cc71a32a83e06f69ef3370fadab8ad9985766e4115301feebf3e1` |

## บิลด์และจุดเรียก

คอมไพล์ C แบบ freestanding ด้วย GCC i386 แล้วลิงก์กับตัวเชื่อมที่เก็บรีจิสเตอร์และคำนวณฐานโหลด LE จากพิกัดของตัวเอง C เขียนค่าที่ LE ต้องรับต่อกลับลงกรอบรีจิสเตอร์ ใช้ JMP กลับจุดต่อสำหรับความเร็ว ธง และจานสี ใช้ RET สำหรับคูลดาวน์และทางหลังคำสั่งเสริม คง CMP ที่มี fixup ก่อน `0x510DD` กับ `0x52F2C` และดัก CALL ของลูปฉากที่ `0x6469B` เพื่อคง fixup ที่ทางเข้าจัดการเป้าหมาย ผลบิลด์เพิ่ม 798 ไบต์ที่ LE `0x19CC40` คง 413 หน้าและ fixup 4,613 จุด SHA-256 ของ EXE คือ `6847d157213f80f9fb7c8e51fbe91f28395734553520a7d63ab5d75194f27700` [C](../tools/decomp/src/dos/road_timers.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_timers_abi.S) · [สคริปต์บิลด์](../tools/decomp/tools/build_road_timers.py) · [assembly หลังลิงก์](evidence/2026-12-07-road-timers-c/timers-payload.asm)

| LE | ออฟเซ็ตไฟล์บิลด์รวม | ไบต์ก่อน → หลัง |
| --- | --- | --- |
| `0x510DD` | `0x5F4DD` | `7f7990909090` → `e95ebb140090` |
| `0x51DD8` | `0x601D8` | `81a6cc000000ff7ff7ff` → `e982ae14009090909090` |
| `0x51E64` | `0x60264` | `8b8614010000` → `e907ae140090` |
| `0x52F2C` | `0x6132C` | `7445` → `eb45` |
| `0x52F73` | `0x61373` | `6683be1801000000` → `e9139d1400909090` |
| `0x6469B` | `0x72A9B` | `e81ceafeff` → `e806861300` |

[ตำแหน่งสัญลักษณ์และการแก้ส่วนหัว LE](evidence/2026-12-07-road-timers-c/release-patch.json)

## ผล DOSBox

- **C และ LE ผ่าน 30/30 กรณีต่อฝั่งและผลตรงกันทุกไบต์** โพรบใช้บล็อก Scotland 219 ไบต์จากการส่งต่อจริง เข้าเมื่อโหลดฉากถึง CALL ที่ LE `0x646C3` แล้วตั้งค่าทดสอบก่อนเรียกทีละช่วง อินพุต 400 ไบต์ต่อกรณีมีหัว 72 ไบต์กับรถหนึ่งระเบียน เอาต์พุต 484 ไบต์ต่อกรณีมีหัว 60 ไบต์ รถหนึ่งระเบียน และวัตถุสามระเบียนขนาด 32 ไบต์ ตัวชี้วัตถุใน `EBX` แปลงเป็นพิกัด LE เพื่อเปรียบเทียบ ผล 14,520 ไบต์มี SHA-256 `3fb2f5ed57d44ebbe363decf4798e37688ea4801435407d4507b7e2c53cf0edc` ครอบคลุมเกณฑ์ก่อนออกตัว ขอบการใช้ตัวนับ การหักเลยศูนย์ ธงเก่า คูลดาวน์ ขอบวัตถุ และเวลาเป้าหมาย [โพรบ](../tools/decomp/tests/road_timers_probe.S) · [รายงาน C](evidence/2026-12-07-road-timers-c/timers-c-report.json) · [รายงาน LE](evidence/2026-12-07-road-timers-c/timers-le-report.json) · [อินพุตดิบ](evidence/2026-12-07-road-timers-c/timers.in) · [ผลดิบ](evidence/2026-12-07-road-timers-c/timers.out)
- **รอบขับ Scotland** บิลด์ใช้งานขึ้นรอบ 1/4 เร่งถึง 130 กม./ชม. และเบรกจนหยุด บิลด์ติดโพรบเก็บ 104 ตัวอย่างและวัดการเลี้ยวซ้ายและขวาได้ [รายงานขับ](evidence/2026-12-07-road-timers-c/timers-driving-report.json) · [trace](evidence/2026-12-07-road-timers-c/driving-motion.bin)
- **จบปกติและ QUIT** โพรบจบที่เคยเกาะจุด `0x51DD8` ย้ายไปสังเกตหลัง CALL อัปเดตรถที่ `0x501C7` เพื่อให้ C รันครบก่อนจดผล ตรวจแฮชบิลด์โพรบเก่าทั้งรุ่น WAV งาน 11 และงาน 13 ตรงกับหลักฐานเดิม จากสถานะใกล้เส้นชัยรอบสุดท้าย รถจบครบแปดคัน ผู้เล่นอันดับ 8 ใช้ 504 tick ผลที่ ROAD เขียนตรงกับ RALLY ทั้ง 219 ไบต์และออกด้วย transition 6 ไป `HISORT.EXE` ทาง `QUIT` ได้บล็อกตรงกันทั้ง 219 ไบต์และ transition 1 กลับ `START.EXE` ภาพจบ VGA 320×200 มาจากเฟรม 3685 ที่ 52.578 วินาทีใน AVI ขณะ ROAD แสดง `YOU LOSE!` [รายงานจบ](evidence/2026-12-07-road-timers-c/finish-report.json) · [trace จบ](evidence/2026-12-07-road-timers-c/finish-trace.bin) · [รายงาน QUIT](evidence/2026-12-07-road-timers-c/quit-report.json) · [พิกัดเฟรม](evidence/2026-12-07-road-timers-c/finish-frame.json) · [ภาพจบ](evidence/2026-12-07-road-timers-c/scotland-finished.png)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV, Python 3, GCC i386, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` ใช้ X11 สำหรับรอบขับและทางออก และ FFmpeg กับ Pillow สำหรับอ่านเฟรม ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/timers-c/recheck

python3 -B tools/decomp/tools/build_road_timers.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_timers_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-c" --implementation c
python3 -B tools/decomp/tools/check_road_timers_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-le" --implementation le
cmp "$out/exact-c/dosbox/TIMERS.OUT" "$out/exact-le/dosbox/TIMERS.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --timers
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
cmp "$out/finish/ROAD.OUT" "$out/finish/RALLY.OUT"
cmp "$out/quit/ROAD.OUT" "$out/quit/RALLY.OUT"
```

ผลที่คาดคือบิลด์ออกที่ `release/ROAD.EXE` รายงานตัวนับผ่าน 30 กรณีทั้งสองฝั่งและ `cmp` คืนศูนย์ทุกคู่ รายงานขับยืนยันการเร่ง เบรก และเลี้ยว ทางจบและ QUIT ยืนยัน transition และขนาดบล็อกที่ RALLY อ่าน เวลาแข่งเป็นผลของการรันใน DOSBox ครั้งนั้น ส่วนผลจากโพรบตัวนับใช้ delta ที่กำหนดตายตัว ชุดทดสอบครอบคลุมอินพุตที่ระบุในรายงานและเส้นทางที่รันบน Scotland
