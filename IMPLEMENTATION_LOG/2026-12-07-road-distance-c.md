# ย้ายการสะสมระยะเดินหน้าตามสนามของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, longitudinal distance, ranking, fixed point, LE, DOSBox

งาน 10 รับความเร็วหลังตอบสนองต่อการชนแล้วคำนวณระยะเดินหน้าและบันทึกพิกัดก่อนเข้าช่วงวนสนาม บิลด์ใช้งานรวมโค้ด C จากงาน 1–10 [รายการงาน](ROAD_SCOTLAND_C_PLAN.md) · [งานตอบสนองต่อการชน](2026-12-07-road-impact-c.md)

## สัญญาในลูปรถ

ตรวจ 166 ไบต์ตั้งแต่ file `0x5F820` ถึงก่อน `0x5F8C6` ใน ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 32 บิตฐาน 0 หลักฐาน `ev_faffd358c7aca867b7062102d91306918f26fea47188a35d0583170f2111793f` และ assembly ในผังลูปแสดงจุดเข้า LE `0x51A20` รับ `ESI` ชี้ระเบียนรถ `EBP` ถือ flags และกลับที่ `0x51AC6` ก่อนคำนวณความยาวสนาม [หลักฐาน REA](evidence/2026-12-07-road-distance-c/rea-distance-bundle.json) · [assembly และผังลูป](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

| ช่วง | ข้อมูลและผลที่สังเกตจาก LE |
| --- | --- |
| `0x51A20`–`0x51A50` | ใช้ความเร็วสุทธิ `รถ+0x2C − รถ+0x40` และ delta ที่ LE `0x14200` หาค่าสัมบูรณ์จาก `รถ+0x10 − (รถ+0x74 + รถ+0x8C + รถ+0x4C) × delta` คูณด้วย 16 บิตบนของความเร็วสุทธิที่เลื่อนแบบ logical แล้วใช้ผลคูณ 32 บิตล่างเลื่อนขวาแบบ logical 5 บิตเป็นค่าหัก |
| `0x51A51`–`0x51A6A` | คูณความเร็วสุทธิ signed กับ delta แบบ signed ใช้ผลคูณ 32 บิตล่างหักค่าที่คำนวณได้ แล้วหนีบที่ศูนย์เมื่อผล 32 บิตเป็นค่าติดลบ |
| `0x51A6B`–`0x51AA9` | เมื่อบิต 0 ใน `EBP` ถูกตั้งและช่องท้ายตารางที่ LE `0x5C39C` ชี้รถคันนี้ ให้อ่านระยะจาก `0x5C398` ลบระยะที่ `0x5C3A0` หนีบผล signed ระหว่าง 0 กับ `0x680` แล้วคูณ 32 คูณความเร็วดิบที่ `รถ+0x2C` เป็นผลคูณ signed 64 บิตก่อนหารด้วยเพดานที่ `รถ+0x3C` เพิ่มผลหารเข้าระยะเดินหน้า ทางนี้ทำหลังการหนีบค่าพื้นฐาน |
| `0x51AAA`–ก่อน `0x51AC6` | แยกส่วนจำนวนเต็มด้วย `SAR 16` และเลื่อนเศษด้วย `SHL 16` บวกเศษกับ `รถ+0x28` แล้วบวกจำนวนเต็มและ carry เข้าพิกัด `+0x24` ตัวนับระยะ `+0xC8` เพิ่มตามส่วนจำนวนเต็มก่อน carry เท่านั้น |

ตัวเชื่อมส่งรถ flags และฐานโหลดให้ C พร้อมช่องคืนรีจิสเตอร์ในเฟรม `PUSHAD` ขาออก `EAX` เป็นค่าตัวนับระยะใหม่ `EBX` เป็นส่วนจำนวนเต็ม `ECX` เป็น delta และ `EDX` เป็นผลคูณส่วนบน เว้นทางปรับอันดับที่ `ECX` เก็บผลหารและ `EDX` เก็บเศษ ใช้ `IDIV` ของ i386 ผ่านตัวเชื่อมเพื่อรักษาทั้งคู่ รวมถึงเงื่อนไข CPU สำหรับตัวหารและช่วงผลหารแบบเดิม [ซอร์ส C](../tools/decomp/src/dos/road_distance.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_distance_abi.S)

## บิลด์และไบต์ที่แก้

บิลด์ด้วย GCC i386 แบบ freestanding และ GNU Binutils เปลี่ยนเก้าไบต์ที่ LE `0x51A20` (file `0x5FE20` ในบิลด์รวม) จาก `8B 46 74 03 86 8C 00 00 00` เป็น `E9 D3 A6 14 00 90 90 90 90` ไปตัวเชื่อมที่ `0x19C0F8` ตัว C เริ่มที่ `0x19C127` ใช้พื้นที่ต่อท้าย 283 ไบต์ในหน้า LE เดิม ขนาดออบเจ็กต์โค้ด `0x19C0F8 → 0x19C213` และ fixup เดิมคงอยู่ครบ 4,613 จุด บิลด์ใช้งาน SHA-256 `3f5a2a8d0ec39f4f1cb97490be606e7c8404ad02b09d2ddc584f5bbf4dc9a46e` [ตัวบิลด์](../tools/decomp/tools/build_road_distance.py) · [diff ไบต์และแฮช](evidence/2026-12-07-road-distance-c/release-patch.json) · [assembly หลังบิลด์](evidence/2026-12-07-road-distance-c/distance-payload.asm)

## ผล DOSBox

หลังโหลด Scotland โพรบใช้ call site ที่ LE `0x646C3` เรียกช่วงสะสมระยะด้วยระเบียนรถเต็ม 328 ไบต์และ header 20 ไบต์จาก `DISTANCE.IN` ซึ่งเก็บ flags, delta, เงื่อนไขรถอยู่ท้ายตาราง และระยะสองช่องท้าย สำเนาทดสอบเปลี่ยนไบต์แรกที่ `0x51AC6` จาก `A1` เป็น `C3` เพื่อเก็บค่าก่อนวนสนามและให้ fixup ที่ `0x51AC7` ทำงานตามเดิม ผล `DISTANCE.OUT` มี `EAX`, `EBX`, `ECX`, `EDX`, `EBP` และระเบียนรถเต็ม รวม 348 ไบต์ต่อกรณี [โพรบ](../tools/decomp/tests/road_distance_probe.S) · [ตัวทดสอบ](../tools/decomp/tools/check_road_distance_dosbox.py) · [อินพุต](evidence/2026-12-07-road-distance-c/distance.in)

ชุดบิลด์รวม C และบิลด์ LE อ้างอิงผ่าน **29/29 กรณี** ทั้งคู่ ผลตรงกันครบ 10,092 ไบต์ SHA-256 `9f3378c9606177fc8fb9ad5594066af792173bd9bc8872b341930ec7a8693d11` ครอบคลุมรถหยุด รถเคลื่อนที่ แรงหน่วง การหักระยะจากการเลี้ยว การทดเศษ การล้น 32 บิต การใช้ตารางอันดับและเพดาน `0x680` กรณีหลักเริ่มพิกัด `100:E0000000h` และตัวนับ `10` ใช้ความเร็ว `0x18000` กับ delta 1 แล้วได้พิกัด `102:60000000h` และตัวนับ `11` [ผล C](evidence/2026-12-07-road-distance-c/distance-c-report.json) · [ผล LE](evidence/2026-12-07-road-distance-c/distance-le-report.json) · [ผลดิบ](evidence/2026-12-07-road-distance-c/distance.out)

บิลด์รวมผ่านการขับ Scotland ถึงรอบ 1/4 มาตรวัดขึ้นจาก 0 เป็น 133 กม./ชม. และเบรกจนหยุด โพรบการขับบันทึก 101 ตัวอย่างและตรวจการเลี้ยวทั้งสองด้าน ภาพ VGA 320×200 เป็นเฟรม 1138 ที่ 16.237 วินาทีจาก AVI ของบิลด์ใช้งาน นับเฟรมจากศูนย์ การทดสอบ `QUIT` ส่ง transition `1` และสถานะ 219 ไบต์ให้ RALLY ตรงกับข้อมูลที่ ROAD เขียนก่อนเปิด `START.EXE` [รายงานขับ](evidence/2026-12-07-road-distance-c/distance-driving-report.json) · [trace](evidence/2026-12-07-road-distance-c/driving-motion.bin) · [ภาพขณะเร่ง](evidence/2026-12-07-road-distance-c/scotland-accelerate.png) · [รายงาน QUIT](evidence/2026-12-07-road-distance-c/quit-report.json) · [บล็อก ROAD](evidence/2026-12-07-road-distance-c/quit-road.out) · [บล็อก RALLY](evidence/2026-12-07-road-distance-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับและ QUIT ใช้ X11 การตรวจเฟรมใช้ FFmpeg กับ Pillow ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/distance-c/recheck

python3 -B tools/decomp/tools/build_road_distance.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_distance_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_distance_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/DISTANCE.OUT" "$out/cases-le/dosbox/DISTANCE.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --distance
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือบิลด์ `ROAD.EXE` กับ `patch.json` รายงาน `distance-report.json` ผ่าน 29 กรณีทั้งสองชุดและ `cmp` คืนศูนย์ รายงานขับมีเฟรมและ trace ส่วนรายงาน QUIT ยืนยันบล็อก ROAD/RALLY ตรงกัน 219 ไบต์
