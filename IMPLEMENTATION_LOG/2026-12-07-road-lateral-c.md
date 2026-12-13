# ย้ายการสะสมตำแหน่งด้านข้างและชดเชยความโค้งของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, lateral position, curvature, steering history, LE, DOSBox

งาน 12 รับพิกัดตามสนามจากช่วงนับรอบแล้วอัปเดตตำแหน่งข้างรถและมุมกล้อง ก่อนส่งต่อไปสะสมความสูง บิลด์ใช้งานรวม C จากงาน 1–12 [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [งานวนสนามและนับรอบ](2026-12-07-road-lap-c.md)

## พิกัดและสัญญาข้อมูล

ตรวจ ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 32 บิตฐาน 0 หลักฐาน `ev_1df2371e445b1a9e596a67398908e6900c00ce3837cd210b753d9de231b2a683` เก็บ 500 ไบต์จาก file `0x5F9C9` ถึงก่อน `0x5FBBD` ตรงกับ LE `0x51BC9 → 0x51DBD` ขาเข้า `ESI` ชี้รถและ `EBP` ถือ flags ของลูป [หลักฐาน REA](evidence/2026-12-07-road-lateral-c/rea-lateral-bundle.json) · [assembly อ้างอิง](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

| ช่วง | ข้อมูลและพฤติกรรมที่สังเกตจาก LE |
| --- | --- |
| ประวัติการเลี้ยว `0x51BC9 → 0x51C4A` | เมื่อบิตผู้เล่นใน `EBP` เปิด เก็บ `รถ+0x4C` ที่ `0x31028 + delta × 4` ใช้ผลต่างกับช่องก่อนหน้าหาร signed ด้วย delta แล้วเติมค่าระหว่างช่องจากท้ายไปต้น เพิ่ม `ค่าเดิมที่ 0x30FFC × (12 × byte ที่ 0x481CF)` ให้ `0x30FEC` และเลื่อนประวัติ 12 dword จาก `0x30FFC + delta × 4` มาที่ `0x30FFC` |
| การขยับตามพวงมาลัย `0x51C4A → 0x51C66` | เมื่อบิต 0 ใน `EBP` เปิด ใช้ 32 บิตล่างของ `(รถ+0x74 + รถ+0x8C + รถ+0x4C) × delta` แยกเลข signed 16 บิตบนไปบวก `รถ+0x44` และเลื่อน 16 บิตล่างมาบวกเศษ `รถ+0x48` แล้วทด carry กลับไปยังส่วนจำนวนเต็ม |
| ความโค้ง `0x51C66 → 0x51D69` | ใช้พิกัดเดิม `รถ+0x00` กับพิกัดหลังวน `รถ+0x24` ถ้าค่าใหม่ต่ำกว่าค่าเดิมแบบ signed ให้เพิ่มระยะสนาม `((ท้าย − ต้น) / 14) × 64` ใช้แถวเริ่มที่ `พิกัดเดิม >> 6` และช่วงแรก `(~พิกัดเดิม & 0x63) + 1` ตาม immediate ที่อ่านจากไบนารี ช่วงถัดไปยาว 64 หน่วย วนตัวชี้กลับแถวแรกเมื่อถึง `0x684F6` |
| การชดเชยความโค้ง | หันมุมแต่ละแถวด้วย `−(signed word แถว+0x0A SAR 2)` คำนวณมุมถัดไปลบมุมเดิม ถ้าผล `>= 1440` ให้ลบ `2880` ถ้าผล `<= −1440` ให้บวก `2880` สะสมผลคูณของมุมต่าง ระยะช่วง และ 1024 ลง `รถ+0x10` เมื่อบิต 0 ใน `รถ+0xCC` เปิด ให้ลบความโค้งออกจากพิกัดข้างโดยให้เศษยืมจากส่วนจำนวนเต็ม |
| ขอบตำแหน่งและกล้อง `0x51D69 → 0x51DBD` | จำกัดพิกัด signed ตั้งแต่ `−800` ถึง `800` และล้างเศษที่ขอบทั้งสองรวมกรณีเท่าขอบ เมื่อเป็นผู้เล่น เลื่อน `0x30FF4` เข้าหา `−(รถ+0x44)` ด้วยครึ่งหนึ่งของผลต่างแบบ `SAR 1` และล้าง `0x30FE0` |

โค้ด C คำนวณแบบ modulo 32 บิตในจุดที่ LE เขียน dword และรักษาการแยกธงระหว่างการบวกจากพวงมาลัยใน `EBP` กับการลบความโค้งในระเบียนรถ โพรบใช้ delta บวกสำหรับผู้เล่นเพื่อให้ตรงกับเงื่อนไขของตัวหารในประวัติพวงมาลัย และใช้ delta ศูนย์ทดสอบแขนงรถอื่นด้วย ตัวเชื่อมใช้เฟรม `PUSHAD` คืนค่ารีจิสเตอร์ที่ช่วงนี้เขียนก่อนส่งต่อไปที่ `0x51DBD` [ซอร์ส C](../tools/decomp/src/dos/road_lateral.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_lateral_abi.S)

## บิลด์และแพตช์

GCC i386 แบบ freestanding และ GNU Binutils ต่อ payload 636 ไบต์รวมไบต์จัดแนว 3 ไบต์ในหน้า LE เดิม จุดแพตช์ LE `0x51BC9` (file `0x5FFC9` ในบิลด์รวม) เปลี่ยนจาก `8B 46 74 03 86 8C 00 00 00` เป็น `E9 42 A9 14 00 90 90 90 90` ไปยังตัวเชื่อมที่ `0x19C510` และตัว C ที่ `0x19C52F` ขนาดออบเจ็กต์เพิ่มจาก `0x19C50D` เป็น `0x19C789` และคง fixup 4,613 จุด บิลด์ใช้งาน SHA-256 `0c02893b7a81a57ea9ba88da688a835de582902a39c25039fd45567cfae74d49` [ตัวบิลด์](../tools/decomp/tools/build_road_lateral.py) · [diff ไบต์และแฮช](evidence/2026-12-07-road-lateral-c/release-patch.json) · [assembly หลังบิลด์](evidence/2026-12-07-road-lateral-c/lateral-payload.asm)

## ผล DOSBox

โพรบเข้าจาก call site ของฉากหลังโหลด Scotland และเรียกรูทีนที่ `0x51BC9` ใช้ `LATERAL.IN` กรณีละ 488 ไบต์ ตั้ง flags, delta, สถานะกล้อง, ระเบียนสนามสี่แถว, ประวัติการเลี้ยว 20 dword และระเบียนรถเต็ม เปลี่ยนไบต์แรกที่ `0x51DBD` เป็น `RET` ในสำเนาทดสอบเพื่อจับผลก่อนสะสมความสูง ผล `LATERAL.OUT` กรณีละ 444 ไบต์มีระเบียนรถ ประวัติกล้อง และรีจิสเตอร์ที่จุดคืน โดยแปลงตัวชี้แถวจาก `EDI` เป็นออฟเซ็ต LE [โพรบ](../tools/decomp/tests/road_lateral_probe.S) · [ตัวทดสอบ](../tools/decomp/tools/check_road_lateral_dosbox.py) · [อินพุต](evidence/2026-12-07-road-lateral-c/lateral.in)

ชุด C รวมและ LE ผ่าน **31/31 กรณี** ผลตรงกันครบ 13,764 ไบต์ SHA-256 `04acf8aab11761a0b7644b2091e06687d12c0173408a1d5feda36b4d90ad2d53` ครอบคลุมทางตรง การทดเศษทั้งสองเครื่องหมาย ความโค้งหลายแถว การวนผ่านเส้น ขอบ `±800` และประวัติการเลี้ยวกับการปรับกล้องของผู้เล่น ตัวอย่างพิกัด `10:E0000000h` กับการขยับ `0x8000` และ delta 1 ให้ `11:60000000h` [ผล C](evidence/2026-12-07-road-lateral-c/lateral-c-report.json) · [ผล LE](evidence/2026-12-07-road-lateral-c/lateral-le-report.json) · [ผลดิบ](evidence/2026-12-07-road-lateral-c/lateral.out)

บิลด์รวมผ่านรอบขับ Scotland ถึงรอบ 1/4 เร่งถึง 130 กม./ชม. เบรกจนหยุด และเลี้ยวซ้ายขวาจาก trace 94 ตัวอย่าง ภาพขณะเลี้ยวเก็บเฟรม 889 เวลา 12.684 วินาทีใน AVI ของบิลด์ใช้งาน ขนาด 320×200 พิกเซล [รายงานขับ](evidence/2026-12-07-road-lateral-c/lateral-driving-report.json) · [trace](evidence/2026-12-07-road-lateral-c/driving-motion.bin) · [ภาพขณะเลี้ยว](evidence/2026-12-07-road-lateral-c/scotland-steering.png)

ตัวทดสอบจบย้ายจุดสังเกตของบิลด์ที่ใช้โค้ดด้านข้างเป็น C ไปที่ LE `0x51DD8` หลังการสะสมความสูงและก่อนล้าง flags รถ เพื่อให้ทาง `0x51BC9` เรียก C ตามปกติ สำเนาทดสอบจบสำหรับบิลด์เดิมและบิลด์งาน 11 ให้แฮชเท่าเดิมของทั้งสองชุด [สคริปต์ทดสอบทางจบ](../tools/decomp/tools/check_road_finish_dosbox.py) · [โพรบทางจบ](../tools/decomp/tests/road_finish_probe.S)

การทดสอบต่อจากรอบ 4 พบรถจบครบแปดคัน ผู้เล่นได้อันดับ 8 และเวลา 562 tick RALLY รับบล็อก 219 ไบต์ตรงกับ ROAD และไปต่อ `HISORT.EXE` ด้วย transition 6 ภาพ VGA 320×200 ที่เฟรม 3517 เวลา 50.181 วินาทีใน AVI จับขณะขึ้น `YOU LOSE!` ก่อนเปลี่ยนฉาก รอบ `QUIT` ได้ transition 1 และบล็อก 219 ไบต์ตรงกันก่อนกลับ `START.EXE` [รายงานจบ](evidence/2026-12-07-road-lateral-c/finish-report.json) · [trace จบ](evidence/2026-12-07-road-lateral-c/finish-trace.bin) · [ภาพจบ](evidence/2026-12-07-road-lateral-c/scotland-finished.png) · [พิกัดเฟรม](evidence/2026-12-07-road-lateral-c/finish-frame.json) · [รายงาน QUIT](evidence/2026-12-07-road-lateral-c/quit-report.json)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมแล้ว, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับและรอบจบใช้ X11 และการอ่านเฟรมใช้ FFmpeg กับ Pillow ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/lateral-c/recheck

python3 -B tools/decomp/tools/build_road_lateral.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_lateral_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_lateral_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/LATERAL.OUT" "$out/cases-le/dosbox/LATERAL.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --lateral
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือไฟล์ `ROAD.EXE` พร้อมรายงานแพตช์ ผลโพรบผ่านทั้ง 31 กรณีและ `cmp` คืนศูนย์ รายงานขับมีเฟรมและ trace และทั้งทางจบกับทาง QUIT ส่งผลจาก ROAD ให้ RALLY ตรงกันครบ 219 ไบต์
