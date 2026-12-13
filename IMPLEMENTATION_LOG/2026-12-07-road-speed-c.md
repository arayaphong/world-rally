# ย้ายบล็อกเร่ง ผ่อนคันเร่ง และเบรกของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, speed, countdown, brake effect, LE, DOSBox

ปิดงาน 2 ของเช็กลิสต์ส่วนขับบน Scotland โดยต่อ C เข้ากับ `ROAD.EXE` รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ร่วมกับตัวอ่านคีย์ C ของงาน 1 บล็อกอ่าน flags ที่ลูปเตรียมใน `EBP` และระเบียนรถใน `ESI` แล้วเขียนความเร็วรถหรือค่าความเร็วแสดงช่วงนับถอยหลังตามสถานะ หลังคืนที่ `LE 0x5123D` ลูปจึงคำนวณการเลี้ยวและการเคลื่อนที่ต่อ [รายการงาน](ROAD_SCOTLAND_C_PLAN.md) · [สัญญาข้อมูล](ROAD_SCOTLAND_C_CONTRACTS_PLAN.md#งาน-2--เร่ง-ผ่อนคันเร่ง-และเบรก)

## หลักฐานและรอยต่อ

ยืนยันคำสั่งและจุดเริ่มด้วย GNU objdump และผัง LE เดิม REA 6.10.1 กับ Ghidra 12.2 อ่านไบนารีเดิมในรูปแบบ raw 32 บิต การเลือก `rizin` ถูกปฏิเสธเพราะผู้ให้บริการนี้ไม่อยู่ในตัวเลือก `open_binary` ภายใต้ Ghidra ตัวนำเข้า raw ใช้ `0x5EF77` เป็นฐาน RAM จึงอ่านคำสั่งคนละตำแหน่งเมื่อขอพิกัดไฟล์เป็นพิกัด RAM การค้นลำดับไบต์ยืนยันว่า file `0x5EF77` อยู่ที่ RAM `0xBDEEE` จากนั้นอ่าน 204 ไบต์ของช่วงคำนวณและคำสั่งต้นทางกลับ และอ่าน 44 ไบต์ของตัวช่วยเบรกที่ RAM `0x90975` ผลทั้งสองช่วงตรงกับไบนารี ไฟล์หลักฐานเก็บผลที่อ่านผิดพิกัดกับผลค้นที่แก้แล้วไว้ในชุดเดียวกัน [หลักฐาน REA](evidence/2026-12-07-road-speed-c/rea-speed-bundle.json) · [assembly จากผัง LE](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

ตัวเชื่อมเก็บรีจิสเตอร์ทั่วไป คำนวณฐานโหลด object 1 จากที่อยู่ของตัวเอง ส่งระเบียนรถ flags ตัวจับเวลา และ delta เข้า `road_speed_update` แบบ cdecl เงื่อนไขและตัวคำนวณอยู่ใน C ใช้ผลคูณและผลบวกหรือลบ 32 บิต การเปรียบเทียบแบบ signed และการเลื่อนแบบ logical สำหรับตัวลดอัตรา เวลาเข้าทางเบรก C ล้าง `รถ+0xF0` แล้วเรียกตัวช่วย LE `0x23BFE` ผ่านตัวเชื่อมเมื่อความเร็วรถจริงเป็นบวก ก่อนเก็บความเร็วใหม่ [ซอร์ส C](../tools/decomp/src/dos/road_speed.c) · [ตัวเชื่อม LE](../tools/decomp/src/dos/road_speed_abi.S) · [คำสั่งที่บิลด์ได้](evidence/2026-12-07-road-speed-c/speed-c-payload.asm)

บิลด์ใช้ GCC i386 แบบ freestanding และ GNU Binutils ต่อโค้ดความเร็ว 208 ไบต์หลัง payload คีย์ C ในหน้า LE สุดท้ายของ DOS EXE บิลด์ใช้งานมี SHA-256 `32073c48a120ba31bfd4850d31bc0756b671169e001dd64c2e0eb40059180dd5` และ `road_speed_update` อยู่ที่ LE `0x199E49` [ตัวบิลด์](../tools/decomp/tools/build_road_speed.py) · [แฮชและไบต์ที่แก้](evidence/2026-12-07-road-speed-c/release-patch.json)

| พิกัดไฟล์ | ก่อน → หลังในบิลด์ใช้งาน | หน้าที่ |
| --- | --- | --- |
| `0x5EF77` | `0F BA E5 1D 73 69` → `E9 92 8C 14 00 90` | กระโดดเข้า ABI ความเร็วที่ file `0x1A7C0E` |
| `0x2DBC` | `0E 9E 19 00` → `DE 9E 19 00` | ปรับขนาด LE object 1 หลังต่อโค้ดความเร็ว |
| `0x2D24` | `0E 0E 00 00` → `DE 0E 00 00` | ปรับขนาดหน้าสุดท้ายหลังต่อโค้ดความเร็ว |

## ผลใน DOSBox

- **ค่าดิบ 15 จาก 15 กรณีผ่าน** บิลด์ทดสอบ C ติดโพรบก่อนเข้าและที่จุดคืน `0x5123D` ผล 300 ไบต์ตรงกับรอบอ้างอิง LE ทั้งรอบที่รันซ้ำและรอบเดิม SHA-256 `48f87af39389a9f466cf72ec0286a7fcc026a24037eebf4c2621bc557233b6ac` ทั้งสองรอบคืน DOS และ DOSBox เป็น 0 และไม่มี illegal read/write ตัวอย่างเร่งจาก 0 เป็น 36 ผ่อนจาก 80 เป็น 74 เบรกจาก 80 เป็น 56 พร้อมฟิลด์เอฟเฟกต์ที่คาดไว้ และเร่งระหว่างนับถอยหลังเปลี่ยนค่าแสดงจาก 40 เป็น 46 โดยความเร็วจริงอยู่ที่ 80 [ผล C](evidence/2026-12-07-road-speed-c/speed-c-report.json) · [ผล LE](evidence/2026-12-07-road-speed-c/speed-le-recheck.json) · [ไบต์ผล C](evidence/2026-12-07-road-speed-c/speed-c.out)
- **ขับ Scotland ผ่านทั้งบิลด์ใช้งานและบิลด์มีโพรบ** DOSBox โหลดไบนารีตรงกับแฮชที่บิลด์ โหลดสนามจากบล็อกขาเข้า 219 ไบต์เดิม แล้ววิ่งผ่านเส้นเริ่มเข้ารอบ 1/4 มาตรวัดขึ้นจาก 0 เป็น 130 และลงเป็น 0 กม./ชม. หลังเบรก โพรบบันทึก 89 ตัวอย่าง วัดการเปลี่ยนตำแหน่งข้างได้ −17.22 หน่วยตอนกดซ้าย และ +11.37 หน่วยตอนกดขวา ส่วนช่วงเบรกความเร็วดิบลดจาก 450,976 เป็น 0 [รายงานขับ](evidence/2026-12-07-road-speed-c/speed-driving-report.json) · [ข้อมูลจากโพรบ](evidence/2026-12-07-road-speed-c/driving-motion.bin)

เฟรมจาก AVI ของบิลด์ใช้งานเป็น VGA 320×200 พิกเซล เฟรมเร่งเลข 1134 ที่เวลา 16.180 วินาที และเฟรมหลังเบรกเลข 1278 ที่ 18.235 วินาที นับหมายเลขจากศูนย์ [ภาพเร่ง](evidence/2026-12-07-road-speed-c/scotland-accelerate.png) · [ภาพหลังเบรก](evidence/2026-12-07-road-speed-c/scotland-brake.png)

การต่อโพรบครั้งแรกเกินพื้นที่หน้า LE สุดท้าย จึงเปลี่ยนให้โพรบอ่านแต่ละฟิลด์ด้วยออฟเซ็ตสั้นจากจุดเริ่มระเบียนอินพุต และลดขนาดลงเหลือ 520 ไบต์ การทดสอบค่าดิบจึงต่อ C ความเร็วกับโพรบในหน้าเดียวกัน ส่วนรอบขับใช้ตัวอ่านคีย์และความเร็ว C ร่วมกัน งานที่ตรวจรับแล้วเป็น **2 จาก 16 งาน หรือ 12.5%** ของส่วนขับบน Scotland ขั้นถัดไปคือการเลือกพื้นผิวและตั้งอัตรากับเพดานความเร็ว [แผนทดสอบ](ROAD_SCOTLAND_DOSBOX_TEST_PLAN.md) · [เช็กลิสต์ล่าสุด](ROAD_SCOTLAND_C_PLAN.md)

## ทำซ้ำ

รันจากรากโปรเจกต์โดยใช้โฟลเดอร์ผลลัพธ์ใหม่ ต้องมีชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับใช้ X11, FFmpeg และ Pillow เพื่อส่งคีย์และอ่านภาพ

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
out=build/road/phase-1-3-9/speed-c/recheck

python3 -B tools/decomp/tools/build_road_speed.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_speed_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_speed_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/SPEED.OUT" "$out/cases-le/dosbox/SPEED.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --speed
```

ผลที่คาดคือ `release/ROAD.EXE` กับ `patch.json` ชุดกรณีทั้งสองให้ `speed-report.json` ที่ผ่าน 15 กรณีและ `SPEED.OUT` ตรงกัน รอบขับให้ `speed-driving-report.json` พร้อมเฟรมและ trace การเคลื่อนที่ของรุ่นที่มีโพรบ [ตัวตรวจค่าดิบ](../tools/decomp/tools/check_road_speed_dosbox.py) · [ตัวตรวจรอบขับ](../tools/decomp/tools/check_road_keyboard_dosbox.py)
