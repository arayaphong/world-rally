# ย้ายการประมาณความสูงพื้นสนามของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, ground height, slope, track row, LE, DOSBox

งาน 4 คำนวณความชันและความสูงพื้นหลังรถขยับแล้ว โดยอ่านตารางสนามที่ลูปแข่งโหลดเข้ามา ใช้ `ROAD.EXE` รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` เป็นฐาน บิลด์ใช้งานรวมโค้ด C ของตัวอ่านคีย์ ความเร็ว และการเลือกพื้นผิวเข้าด้วยกัน [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [งานพื้นผิวและเพดาน](2026-12-07-road-surface-c.md)

## รอยต่อและการคำนวณ

REA 6.10.1 กับ Ghidra 12.2 อ่าน EXE รุ่นอ้างอิงเป็น raw 32 บิตที่ฐาน 0 ยืนยันไบต์ 216 ไบต์ตั้งแต่ file `0x5DFE7` และอีก 7 ไบต์ที่ `0x5E374` เทียบกับตาราง LE และคำสั่งจาก objdump หลักฐานแรกครอบคลุมบล็อกความสูงและคำสั่ง `BT` ที่จุดกลับ ส่วนหลักฐานหลังแสดงแขนงที่คัดลอก `EDI` ลง `รถ+0x60` ก่อน `POPAD; RET` การอ่าน raw ยืนยันไบต์และพิกัดไฟล์ ส่วนตำแหน่งออบเจ็กต์และการโหลดใช้ตัวอ่าน LE [หลักฐาน REA](evidence/2026-12-07-road-ground-c/rea-ground-bundle.json) · [คำสั่ง LE](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

- รับตำแหน่งตามสนามแบบ signed จาก `รถ+0x24` เลือกแถวขนาด 14 ไบต์โดยหารด้วย 64 แบบปัดเข้าหาศูนย์ และใช้เศษเป็นน้ำหนักระหว่างแถว อ่านความสูง signed 16 บิตที่ `แถว+0x02` ตารางเริ่มที่ `0x684FE` และตัวชี้ถัดจากแถวสุดท้ายอยู่ที่ `0x684F6` เมื่ออยู่แถวแรกให้ใช้แถวสุดท้ายเป็นแถวก่อน เมื่ออยู่แถวสุดท้ายให้ใช้แถวแรกเป็นแถวถัดไป
- คำนวณความชันลง `รถ+0x6C` จากผลต่างระดับก่อนและหลังแถวปัจจุบัน คงลำดับเลื่อน คูณ และหารของ LE โดยทางคูณเพื่อปรับความชันใช้เฉพาะ 32 บิตล่าง ทางเลือกแถวถัดไปของความชันวนเมื่อที่อยู่ถึงหรือเกินตัวชี้ท้าย
- คำนวณความสูงแบบ 16.16 ลง `รถ+0x70` โดยใช้ผลต่าง 32 บิตและผลคูณ signed 64 บิตก่อนหาร ทางนี้วนเมื่อที่อยู่แถวถัดไปเท่าตัวชี้ท้าย การส่งค่ากลับใช้ `EDI` ตามรอยต่อ `0x502B7` และคงกรอบ `PUSHAD` ให้คำสั่ง `POPAD` ของรูทีนลงพื้นเดิมคืนรีจิสเตอร์ให้ลูป

[ซอร์ส C](../tools/decomp/src/dos/road_ground.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_ground_abi.S) · [คำสั่งของบิลด์](evidence/2026-12-07-road-ground-c/ground-c-payload.asm)

## บิลด์

ใช้ GCC i386 แบบ freestanding และ GNU Binutils โค้ดใหม่ 202 ไบต์เริ่มที่ `0x19A0B6` ในออบเจ็กต์ LE และฟังก์ชัน C อยู่ที่ `0x19A0D3` บิลด์ต่อท้ายออบเจ็กต์ 1 ของงาน 3 ในหน้าเดิมที่มีพื้นที่พอ ตรวจว่าตาราง fixup เดิมและฐานสแตกตรงกับไฟล์อ้างอิง แฮช SHA-256 ของบิลด์ใช้งานคือ `314cc0636851e6d7d91ff7fa4c68b9e457a565d30b7619409d936a064e1a63b2` [ตัวบิลด์](../tools/decomp/tools/build_road_ground.py) · [รายงานแฮชและแพตช์](evidence/2026-12-07-road-ground-c/release-patch.json)

| จุดแก้ | ก่อน → หลังในบิลด์รวม | หน้าที่ |
| --- | --- | --- |
| LE `0x501E7` · file เดิม `0x5DFE7` · file บิลด์รวม `0x5E1E7` | `60 8B 46 24 99` → `E9 CA 9E 14 00` | กระโดดเข้าตัวเชื่อม C และไปต่อที่ `0x502B7` |
| file `0x2D24` | `B6 00 00 00` → `80 01 00 00` | เพิ่มขนาดข้อมูลในหน้าสุดท้าย |
| file `0x2DBC` | `B6 A0 19 00` → `80 A1 19 00` | เพิ่มขนาดออบเจ็กต์ 1 |

## ผลตรวจค่าดิบด้วย DOSBox

โพรบเข้าในลูปรถผู้เล่นผ่าน `CALL` ที่ LE `0x501CC` หลังโหลด Scotland ใช้ตารางทดสอบ 3 แถว โดยแต่ละกรณีใน `GROUND.IN` มีตำแหน่ง signed dword และความสูง signed word สามค่า หลังเรียกรูทีนจริงและคืนจากส่วนลงพื้น โพรบเก็บความชัน `รถ+0x6C` ความสูงที่คำนวณ `+0x70` และความสูงที่รูทีน LE เขียนจาก `EDI` ลง `+0x60` เป็น signed dword สามค่าใน `GROUND.OUT` โพรบค่าดิบใช้บิลด์ C เฉพาะงาน 4 และส่งทางจบไปที่รูทีนปิดเสียงก่อนคืน DOS [ซอร์สโพรบ](../tools/decomp/tests/road_ground_contract_probe.S) · [อินพุตทดสอบ](evidence/2026-12-07-road-ground-c/ground.in)

**C และ LE ผ่าน 12 จาก 12 กรณี** ผลตรงกันครบ 144 ไบต์ SHA-256 `045ddb6ca8d39f10875abe0889d6014916106201c200182ae258fad62be50f49` ทั้งสองรอบคืน DOS และ DOSBox เป็น 0 และไม่มี illegal read/write ครอบคลุมพื้นราบ ขาขึ้น ขาลง การเปลี่ยนเครื่องหมายความชัน ขอบช่วง 64 หน่วย การวนทั้งสองขอบตาราง เศษตำแหน่งติดลบ และการวนค่าตามขนาดรีจิสเตอร์ ตัวอย่างค่าความสูง `−8, 0, 8` ที่ตำแหน่งกึ่งกลางแถวให้ความชัน `0x2000` และความสูง `0x40000` ซึ่งรูทีนลงพื้นรับไปเขียนลง `รถ+0x60` ด้วย [ผล C](evidence/2026-12-07-road-ground-c/ground-c-report.json) · [ผล LE](evidence/2026-12-07-road-ground-c/ground-le-report.json) · [ไบต์ผลลัพธ์](evidence/2026-12-07-road-ground-c/ground-c.out)

## ผลรอบขับบน Scotland

DOSBox โหลดแฮชของบิลด์รวมตรงกับที่ตัวบิลด์สร้าง ทั้งรุ่นใช้งานและรุ่นมีโพรบข้ามเส้นเริ่มเข้ารอบ 1/4 มาตรวัดของรุ่นใช้งานขึ้นจาก 0 เป็น 133 แล้วลดเป็น 0 กม./ชม. หลังเบรก โพรบบันทึก 91 ตัวอย่างและยืนยันการเคลื่อนด้านข้างในทิศที่กด ภาพ VGA จริง 320×200 พิกเซลมาจากเฟรม 1134 ตอนเร่งและเฟรม 1277 หลังเบรก นับจากศูนย์ [รายงานรอบขับ](evidence/2026-12-07-road-ground-c/ground-driving-report.json) · [สัญญาณจากโพรบ](evidence/2026-12-07-road-ground-c/driving-motion.bin) · [ภาพเร่ง](evidence/2026-12-07-road-ground-c/scotland-accelerate.png) · [ภาพหลังเบรก](evidence/2026-12-07-road-ground-c/scotland-brake.png)

รอบเข้าแข่งจากเมนูและออกด้วย `QUIT` ใช้บิลด์รวมแฮชเดียวกัน ROAD คืน transition `1` บล็อก 219 ไบต์ตรงกับที่ RALLY อ่าน และ DOSBox เปิด `START.EXE` รอบใหม่โดยไม่มี illegal read/write [รายงาน QUIT](evidence/2026-12-07-road-ground-c/quit-report.json) · [บล็อกของ ROAD](evidence/2026-12-07-road-ground-c/quit-road.out) · [บล็อกขารับ RALLY](evidence/2026-12-07-road-ground-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับใช้ X11, FFmpeg และ Pillow กำหนดโฟลเดอร์ผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/ground-c/recheck

python3 -B tools/decomp/tools/build_road_ground.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_ground_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_ground_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/GROUND.OUT" "$out/cases-le/dosbox/GROUND.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --ground
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือ `release/ROAD.EXE` และรายงานแพตช์ รายงานทดสอบค่าดิบสองชุดที่ผ่าน 12 กรณีพร้อมไบต์ผลที่ตรงกัน `ground-driving-report.json` พร้อมภาพและ trace การขับ และ `quit-report.json` พร้อมบล็อกคืนผลจากทั้งสองฝั่ง [ตัวตรวจค่าดิบ](../tools/decomp/tools/check_road_ground_dosbox.py) · [ตัวตรวจรอบขับ](../tools/decomp/tools/check_road_keyboard_dosbox.py) · [ตัวตรวจ QUIT](../tools/decomp/tools/check_road_quit_dosbox.py)
