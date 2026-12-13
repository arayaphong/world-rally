# ย้ายการตรวจการสัมผัสระหว่างรถของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, car contact, collision, LE, DOSBox

งาน 7 ย้ายการตรวจคู่รถ การตั้งธงและคิวความเร็ว และการส่งเอฟเฟกต์เมื่อสัมผัสกัน ใช้ `ROAD.EXE` รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` บิลด์ใช้งานรวม C จากงาน 1–6 ส่วนที่นำธงและคิวความเร็วไปปรับการเคลื่อนที่อยู่ในงาน 9 [รายการงาน](ROAD_SCOTLAND_C_PLAN.md) · [สัญญาข้อมูล](ROAD_SCOTLAND_C_CONTRACTS_PLAN.md)

## รอยต่อและลำดับการตรวจ

อ่านคำสั่งด้วย REA และ Ghidra 12.2 เป็น raw x86 32 บิตฐาน 0 แล้วจับคู่กับพิกัดออบเจ็กต์ LE และผังผู้เรียก ลูปฉากเรียกจาก LE `0x646BE` (file `0x724BE`) ไป `0x4CFA6` (file `0x5ADA6`) หลักฐาน `ev_226622eaace4e49fe5ce1b6c22f8223f32d66e8822fae5c2f7e1520c0e5769e2` ครอบคลุมรูทีน 704 ไบต์ ตัวช่วยเอฟเฟกต์ LE `0x23C81` (file `0x31A81`) มีหลักฐาน `ev_cd781d26ef0e9c9e33ed3c02c87ec30dd8f14572d5d2888a40a1f83f744739ba` [หลักฐาน REA](evidence/2026-12-07-road-car-contact-c/rea-car-contact-bundle.json) · [assembly และผู้เรียก](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

| ขั้น | สัญญาที่อ่านได้จาก LE และใช้ใน C |
| --- | --- |
| วนคู่รถ | ตารางที่ LE `0x4F698` มี 8 ระเบียน ขนาด `0x148` ต่อคัน วนตามลำดับเดิมทั้งสองทิศและเขียนผลให้รถวงนอก ข้ามรถตัวเองและคันที่มีบิต `0x800000` ใน flags รอบก่อน `รถ+0xD0` รถคันถัดไปอ่านค่าที่คู่ก่อนหน้าอัปเดตแล้ว |
| ระยะตามทาง | ใช้ `รถ+0x24` และระยะสนามจากจำนวนระเบียน 14 ไบต์คูณ 64 จุดสิ้นสุดเป็นตัวชี้ที่ LE `0x684F6` และข้อมูลเริ่มที่ `0x684FE` ถ้ารถอยู่คนละปลายของช่วง `0xA00` ให้เลื่อนพิกัดคันที่ต้นสนามไปหนึ่งรอบ จากนั้นใช้ขอบเขตแบบ signed ที่ผลต่างต้องน้อยกว่า 20 |
| ระยะด้านข้างและความสูง | ใช้ `รถ+0x44` กับครึ่งความกว้าง 41 ต่อคัน จึงสัมผัสได้ที่ผลต่าง 82 รถผู้เล่นชดเชยตำแหน่งคู่ตรวจด้วย word signed ที่ LE `0x31228 + 2 × (ระยะคู่ตรวจ − ระยะรถ)` หลังผ่านตัวกรองระยะตามทาง ความสูงใช้ `(รถ+0x7C − รถ+0x60 − รถ+0x78) SAR 16` และรับผลต่างถึง 46 พิกัดคู่รถเขียนลง scratch ที่ LE `0x4D266` ถึง `0x4D272` ตามขั้นที่ผ่าน |
| ผลสัมผัส | ตั้ง `0x4000` และธงด้านข้าง `0x200000` หรือ `0x400000` ที่ `รถ+0xCC` ถ้า word signed `รถคู่ตรวจ+0x11C` เป็นบวก ให้เขียน `0x80000` ที่ `รถ+0x100` การคำนวณความเร็วรอใช้ที่ `+0x104` ดูตำแหน่งหน้า/หลัง ตัวนับของทั้งคู่ และความเร็วหลังหักแรงหน่วง โดยรักษาความต่างระหว่าง logical shift และ arithmetic shift หลังตรวจแต่ละคู่ที่เข้าลูป ล้างแรงหน่วงและสถานะเลี้ยวเมื่อ `รถ+0x100` เป็นศูนย์ แม้คู่จะตกเงื่อนไขระยะ |
| เอฟเฟกต์ | ตัวช่วย LE ตั้ง ID `0x2A`, pitch `0x1AC`, pan `0`, level `0x20` ในระเบียนรถ เมื่อรถผู้เล่นกำลังเคลื่อนที่ บันทึกจุดกระแทกที่ LE `0x64818/0x6481C` จากตำแหน่งเฉลี่ยและออฟเซ็ตกล้อง `0x30FF4/0x30FF8` ลดความสูงลง 23 และเริ่มเฟรมที่ `0x64814` เป็นศูนย์เมื่อเดิมเป็น `-1` |

ตัวเชื่อมรับ `ESI` จากคำสั่ง `MOV` ที่ต้นรูทีนซึ่ง loader เติม fixup ที่ LE `0x4CFA7` หาฐานโหลดด้วย `CALL`/`POP` แล้วส่งฐานและตัวชี้ตารางให้ C หลังคืนจาก C ตั้ง `ESI` ให้เลยรถคันสุดท้ายและ `ECX` เป็นศูนย์ก่อน `RET` กลับลูปฉากซึ่งไปตรวจการสัมผัสวัตถุที่ LE `0x4C26E` [ซอร์ส C](../tools/decomp/src/dos/road_car_contact.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_car_contact_abi.S)

## บิลด์และไบต์ที่แก้

GCC i386 แบบ freestanding และ GNU Binutils สร้าง payload 752 ไบต์ที่ LE `0x19AFC9` (file `0x1A91C9`) ตัว C เริ่มที่ LE `0x19AFF8` ในบิลด์รวม จุดแพตช์ LE `0x4CFAB` อยู่ที่ file `0x5AFAB` ก่อนขยายหน้าและ `0x5B1AB` หลังขยายหน้า เปลี่ยน `B9 08 00 00 00` เป็น `E9 19 E0 14 00` เพื่อกระโดดไปตัวเชื่อม จำนวนหน้า LE เพิ่มจาก 411 เป็น 412 ขนาดออบเจ็กต์โค้ดจาก `0x19AFC9` เป็น `0x19B2B9` และตำแหน่งเริ่มข้อมูลที่ file `0x2D78` เปลี่ยน `00 E0 00 00` เป็น `00 E2 00 00` บิลด์ใช้งาน SHA-256 `4e10c621a8b6281f1846da4f44d3779edc4ff49522b3aad264090345a11fbd83` [สคริปต์บิลด์](../tools/decomp/tools/build_road_car_contact.py) · [รายงานแพตช์](evidence/2026-12-07-road-car-contact-c/release-patch.json) · [assembly หลังบิลด์](evidence/2026-12-07-road-car-contact-c/car-contact-c-payload.asm)

## ผลตรวจใน DOSBox

โพรบรับช่วงที่ลูปฉากจะเรียกตัวตรวจคู่รถหลังโหลด Scotland อ่าน `CARPAIR.IN` 2,742 ไบต์ต่อกรณี ประกอบด้วย header 10 dword ตารางชดเชย 39 word และระเบียนรถเต็ม 8 ระเบียน โพรบกำหนดระยะสนามจำลอง 8,192 สำหรับทดสอบข้ามรอยต่อ แล้วเขียน `CARPAIR.OUT` 2,652 ไบต์ต่อกรณี ประกอบด้วย scratch คู่รถ 16 ไบต์ จุดกระแทก 12 ไบต์ และระเบียนรถทั้งหมด [โพรบ](../tools/decomp/tests/road_car_contact_probe.S) · [สคริปต์ทดสอบ](../tools/decomp/tools/check_road_car_contact_dosbox.py) · [อินพุต](evidence/2026-12-07-road-car-contact-c/car-contact.in)

ผลจากบิลด์ C เฉพาะงาน 7 และบิลด์อ้างอิง LE ผ่าน **29 จาก 29 กรณี** ทั้งคู่ ค่าดิบตรงกันทุกไบต์รวม 76,908 ไบต์ SHA-256 `484da38f8ae99353b38d4f7303f26e2c3fd128d392bde3be062da2eff8904c01` ครอบคลุมการชนและผ่านกัน ขอบเขตระยะทั้งสามแกน การชนข้ามรอยต่อสนาม ตารางชดเชยบนโค้ง รถกำลังคืนสู่ทาง รถช่องสุดท้าย ลำดับที่คู่ก่อนหน้ามีผลต่อคู่ถัดไป คิวความเร็ว และคำสั่งเอฟเฟกต์ ผลด้านเสียงของจุดตรวจนี้วัดจากค่าที่เขียนลงระเบียนรถ [รายงาน C](evidence/2026-12-07-road-car-contact-c/car-contact-c-report.json) · [รายงาน LE](evidence/2026-12-07-road-car-contact-c/car-contact-le-report.json) · [ไบต์ผลลัพธ์](evidence/2026-12-07-road-car-contact-c/car-contact-c.out)

บิลด์รวมผ่านรอบขับบน Scotland ถึงรอบ 1/4 มาตรวัดขึ้นจาก 0 เป็น 133 กม./ชม. แล้วกลับเป็น 0 หลังเบรก รอบมีโพรบเก็บการตอบสนองต่อคีย์เลี้ยวซ้ายและขวา 102 ตัวอย่าง ภาพจุดตรวจเป็นเฟรมที่ 1137 (นับจากศูนย์) ที่ 16.223 วินาทีจาก AVI VGA ของบิลด์ใช้งาน ขนาด 320×200 พิกเซล [รายงานรอบขับ](evidence/2026-12-07-road-car-contact-c/car-contact-driving-report.json) · [trace](evidence/2026-12-07-road-car-contact-c/driving-motion.bin) · [ภาพขณะเร่ง](evidence/2026-12-07-road-car-contact-c/scotland-accelerate.png)

บิลด์รวมแฮชเดียวกันผ่าน `QUIT` จาก Scotland รหัสเปลี่ยนฉากเป็น `1` บล็อก 219 ไบต์ที่ ROAD เขียนตรงกับบล็อกที่ RALLY อ่าน และเกมกลับเข้า `START.EXE` [รายงาน QUIT](evidence/2026-12-07-road-car-contact-c/quit-report.json) · [บล็อก ROAD](evidence/2026-12-07-road-car-contact-c/quit-road.out) · [บล็อก RALLY](evidence/2026-12-07-road-car-contact-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับและ QUIT ใช้ X11 และ FFmpeg รอบอ่านมาตรวัดใช้ Pillow ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/car-contact-c/recheck

python3 -B tools/decomp/tools/build_road_car_contact.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_car_contact_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_car_contact_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/CARPAIR.OUT" "$out/cases-le/dosbox/CARPAIR.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --car-contact
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือบิลด์ `ROAD.EXE` พร้อม `patch.json`, ผล `car-contact-report.json` ทั้งสองรุ่นผ่าน 29 กรณี, `cmp` คืนสถานะศูนย์, รายงานรอบขับพร้อมภาพและ trace และรายงาน QUIT ที่บล็อก ROAD/RALLY ตรงกันครบ 219 ไบต์
