# ย้ายการเลือกพื้นผิวและเตรียมความเร็วของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, surface, descriptor, speed ceiling, slope, LE, DOSBox

งาน 3 รับระเบียนรถและตารางสนาม Scotland แล้วเลือก descriptor เพื่อส่งอัตราเร่ง เพดานความเร็ว สถานะพื้น และ flags กลับเข้าลูปแข่ง ใช้ `ROAD.EXE` รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` เป็นฐาน และรวมตัวอ่านคีย์กับตัวคำนวณความเร็ว C ในบิลด์ใช้งาน [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [งานความเร็ว C](2026-12-07-road-speed-c.md)

## รอยต่อและพฤติกรรมที่ย้าย

GNU objdump อ่านคำสั่งที่ file `0x5E37B` ถึงก่อน `0x5E539` จากผัง LE ของโปรเจกต์ REA 6.10.1 กับ Ghidra 12.2 เปิด EXE เป็น raw 32 บิตที่ฐาน 0 แล้วอ่านไบต์จาก `0x5E37B` จำนวน 456 ไบต์ตรงกับไฟล์ พิกัดดังกล่าวใน LE object 1 คือ `0x5057B` ถึงจุดกลับ `0x50739` การอ่าน raw ใช้ยืนยันไบต์ ส่วนพิกัดและผลของ relocation มาจากตาราง LE [หลักฐาน REA `ev_799788e8…`](evidence/2026-12-07-road-surface-c/rea-surface-bundle.json) · [คำสั่ง LE](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

- จุดเข้ารับ `ESI` เป็นระเบียนรถ เลือกแถวขนาด 14 ไบต์จากตำแหน่งตามสนามหาร 64 แล้วเลือก word ซ้าย กลาง หรือขวาตามตำแหน่งข้างที่ขอบ `−400` กับ `400` รวมขอบทั้งสองในทางกลาง เลื่อนรหัสขวาหนึ่งบิตเพื่อใช้เป็นดัชนี descriptor ขนาด 32 ไบต์
- ประมวลผลตัวนับขอบถนนและค่า `รถ+0xC4` จาก descriptor ของพื้นก่อน ถ้าความสูงเหนือพื้นถึง `0x20000` จึงเลือก descriptor ลอยตัวที่ `0x4D276` และเขียนสถานะพื้นลง `0x50685` ฟิลด์นี้อยู่ในไบต์ข้อมูลระหว่างช่วงคำสั่งเดิม ผลค้น fixup พบการอ้างอิงสี่ตำแหน่งในบล็อกนี้
- คูณค่าอัตราและเพดานตั้งต้นกับตัวคูณ signed 16.16 แล้วเก็บบิตที่ 16–47 ปรับตาม boost ความชัน และเงื่อนไขลดเพดานเป็น 90% ซึ่งปัดเข้าหาศูนย์ ท้ายบล็อก ถ้าความเร็วเกินเพดานให้ลบอัตราหนึ่งครั้งและล้างบิตเร่งก่อนบล็อกความเร็ว ค่าที่เขียนอยู่ที่ `รถ+0x30`, `+0x3C`, `+0x2C` และ `+0xCC`
- ตัวเชื่อมส่ง descriptor กลับผ่าน `EDI` และ flags ผ่าน `EBP` แล้วกระโดดที่ `0x50739` ซึ่งเป็นช่วงคำนวณการเลี้ยว งานเดิมที่รับค่าเหล่านี้และเส้นทางคืนจาก `CALL` ของลูปรถจึงใช้ ABI เดิม

[ซอร์ส C](../tools/decomp/src/dos/road_surface.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_surface_abi.S) · [คำสั่งหลังบิลด์](evidence/2026-12-07-road-surface-c/surface-c-payload.asm)

## บิลด์

บิลด์ด้วย GCC i386 แบบ freestanding และ GNU Binutils โค้ดพื้นผิว 472 ไบต์เริ่มที่ออบเจ็กต์ `0x199EDE` และฟังก์ชัน C ที่ `0x199F07` ใช้ตัวขยาย LE ที่ใช้กับแพตช์ WAV อยู่แล้วเพื่อเพิ่มหน้า file-backed หนึ่งหน้า เลื่อนจุดเริ่มข้อมูลในไฟล์จาก `0xDE00` เป็น `0xE000` พิกัดภายในออบเจ็กต์ทั้งโค้ดเดิมและ payload ก่อนหน้าจึงอยู่ตรงเดิม ตัวบิลด์ตรวจว่า fixup เดิมทั้ง 4,613 จุด ช่องซ้ำข้ามหน้า 4 ช่อง และฐานสแตกตรงกัน [ตัวบิลด์](../tools/decomp/tools/build_road_surface.py) · [ตัวขยาย LE](../scripts/apply_wav_patch.py) · [แฮชและไบต์ที่เปลี่ยน](evidence/2026-12-07-road-surface-c/release-patch.json)

| จุดแก้ | ก่อน → หลัง | ผล |
| --- | --- | --- |
| LE `0x5057B` · file เดิม `0x5E37B` · file ใหม่ `0x5E57B` | `8B AE CC 00 00 00` → `E9 5E 99 14 00 90` | กระโดดเข้าตัวเชื่อมพื้นผิว |
| file `0x2D0C` | `9A 01 00 00` → `9B 01 00 00` | จำนวนหน้าจาก 410 เป็น 411 |
| file `0x2D78` | `00 DE 00 00` → `00 E0 00 00` | จุดเริ่มข้อมูลในไฟล์หลังขยายตารางหน้าและ fixup |

SHA-256 ของบิลด์ใช้งานคือ `04e68f7a0427e6581dc69cd2d71760bd9a7dc1d021afc5a295eca3d4842bac51`

## ผลตรวจค่าดิบด้วย DOSBox

โพรบเริ่มจาก `CALL` ในลูปรถที่ `0x501C7` หลังโหลด Scotland ตั้งระเบียนรถกับแถวทดสอบก่อนเข้า `0x5057B` แล้วเก็บค่าที่ `0x50739` ใช้ `SURFACE.IN` ขนาด 68 ไบต์ต่อกรณี และออก `SURFACE.OUT` ขนาด 48 ไบต์ต่อกรณี ทั้งหมดเป็น dword little-endian ผลเก็บ descriptor, flags ใน `EBP` และในระเบียนรถ, ความเร็ว อัตรา เพดาน ค่า `+0xC4`, ID พื้นผิว สถานะพื้น และตัวนับขอบถนน [ซอร์สโพรบ](../tools/decomp/tests/road_surface_contract_probe.S) · [อินพุต](evidence/2026-12-07-road-surface-c/surface.in) · [ไบต์ผล](evidence/2026-12-07-road-surface-c/surface-c.out)

C และ LE ผ่าน **19 จาก 19 กรณี** และให้ผลตรงกันครบ 912 ไบต์ SHA-256 `87559a4d67fe456637fdcb955f3f3ea6b13867a2def48c3b4b07a8acb5d61c57` เช่น ขอบซ้าย `−401` เลือกเพดาน `0x60000` จาก descriptor ทดสอบ ขอบขวา `401` เลือก `0x40000` ที่ `±400` ใช้ค่าทางกลาง `0x80000` และเมื่อทางกลางมีความเร็ว `0x90000` จะลดเหลือ `0x8F000` พร้อมล้างบิตเร่ง ทั้งสองรอบคืน DOS และ DOSBox เป็น 0 โดยไม่มี illegal read/write [ผล C](evidence/2026-12-07-road-surface-c/surface-c-report.json) · [ผลอ้างอิง LE](evidence/2026-12-07-road-surface-c/surface-le-report.json)

โพรบที่ต่อหลังบิลด์รวมส่งค่าดิบครบและตรงกับ LE แต่ระหว่างคืนจาก DOS EXEC พบ illegal read และผู้เรียกได้รหัส 34 การเปลี่ยนให้โพรบปิดไฟล์และผ่านทางปิดเสียงเดิมยืนยันว่าอาการยังเกิดกับโพรบขนาดนั้น การเติมไบต์ให้ LE อ้างอิงมีขนาดเดียวกัน หรือคืนคำสั่งเข้าพื้นผิวเดิมในสำเนาทดสอบ ก็ทำให้เกิด illegal read ระหว่างจบได้ จึงใช้บิลด์ C เฉพาะพื้นผิวสำหรับโพรบค่าดิบ และตรวจบิลด์รวมในรอบขับตามปกติ สาเหตุภายในตัวโหลดสำหรับกรณีทดสอบนี้ยังไม่ได้ยืนยัน [รอบแรก](evidence/2026-12-07-road-surface-c/first-integrated-probe.json) · [รอบผ่านทางปิดเสียง](evidence/2026-12-07-road-surface-c/shutdown-integrated-probe.json) · [ตัวแยกสาเหตุ](evidence/2026-12-07-road-surface-c/probe-isolation.json) · [ข้อความ DOSBox](evidence/2026-12-07-road-surface-c/integrated-probe-errors.log)

## ขับ Scotland และออกผ่าน QUIT

- บิลด์ใช้งานและบิลด์มีโพรบโหลดผ่าน DOS EXEC ด้วยแฮชที่ตรงกับตัวบิลด์ ทั้งคู่ข้ามเส้นเริ่มเข้ารอบ 1/4 มาตรวัดของบิลด์ใช้งานขึ้นจาก 0 เป็น 131 และลดเป็น 0 กม./ชม. ภาพ VGA 320×200 จาก AVI ของบิลด์ใช้งานอยู่ที่เฟรม 1134 ตอนเร่งและเฟรม 1278 หลังเบรก นับจากศูนย์ [รายงานขับ](evidence/2026-12-07-road-surface-c/surface-driving-report.json) · [ภาพเร่ง](evidence/2026-12-07-road-surface-c/scotland-accelerate.png) · [ภาพหลังเบรก](evidence/2026-12-07-road-surface-c/scotland-brake.png)
- โพรบบันทึก 94 ตัวอย่าง การเลี้ยวมีระยะเคลื่อนต่อหลังปล่อยคีย์ รอบแรกที่ตัดการวัดตรงปล่อยคีย์ขวาจึงวัดทิศไม่ผ่าน ทดลองเพิ่มเวลาค้างขวาแล้วการขับไม่ถึงรอบแรก กลับมาใช้จังหวะคีย์เดิมและวัดต่อถึงตัวอย่างสุดท้ายภายใน 12 tick หลังตัวอย่างที่ยังถือคีย์ โดยยังไม่ได้กดเลี้ยวทิศใหม่ รอบยืนยันได้ −32.95 หน่วยทางซ้าย และ +29.17 หน่วยทางขวา [รอบแรก](evidence/2026-12-07-road-surface-c/first-driving-report.json) · [รอบค้างขวา](evidence/2026-12-07-road-surface-c/long-steering-report.json) · [ข้อมูลโพรบรอบยืนยัน](evidence/2026-12-07-road-surface-c/driving-motion.bin)
- บิลด์ใช้งานออกผ่านเมนู `QUIT` และ RALLY รับ transition `1` แล้วเปิด `START.EXE` อีกครั้ง บล็อกขาออกและขารับตรงกันทั้ง 219 ไบต์ ไม่มี illegal read/write ในรอบนี้ [รายงาน QUIT](evidence/2026-12-07-road-surface-c/quit-report.json) · [ผล ROAD](evidence/2026-12-07-road-surface-c/quit-road.out) · [ผลที่ RALLY อ่าน](evidence/2026-12-07-road-surface-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` การขับอัตโนมัติใช้ X11, FFmpeg และ Pillow กำหนดโฟลเดอร์ผลลัพธ์ใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/surface-c/recheck

python3 -B tools/decomp/tools/build_road_surface.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_surface_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_surface_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/SURFACE.OUT" "$out/cases-le/dosbox/SURFACE.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --surface
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือ DOS EXE พร้อม `patch.json`, `surface-report.json` สองชุดที่ผ่าน 19 กรณี, `surface-driving-report.json` และภาพ VGA 320×200 กับ trace และ `quit-report.json` ที่บันทึกการส่งผลกลับเมนู [ตัวตรวจค่าดิบ](../tools/decomp/tools/check_road_surface_dosbox.py) · [ตัวตรวจรอบขับ](../tools/decomp/tools/check_road_keyboard_dosbox.py) · [ตัวตรวจ QUIT](../tools/decomp/tools/check_road_quit_dosbox.py)
