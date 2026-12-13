# ย้ายสถานะความสูง การลงพื้น และการกลับสู่ทางของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, height, landing, bounce, recovery, LE, DOSBox

งาน 6 ครอบคลุมส่วนอัปเดตความสูงรถและสถานะยกตัว ลงพื้น และคืนรถสู่ทางทั้งหกช่วงที่ระบุในผังการขับ ใช้ `ROAD.EXE` รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` เป็นฐาน บิลด์ใช้งานรวม C จากงาน 1–5 [รายการงาน](ROAD_SCOTLAND_C_PLAN.md) · [ผังความครอบคลุม](2026-12-07-road-scotland-audit.md)

## สัญญาในลูปแข่ง

ตรวจไบต์ต้นทางของทั้งหกช่วงด้วย REA 6.10.1 กับ Ghidra 12.2 เปิดเป็น raw 32 บิตฐาน 0 แล้วเทียบกับคำสั่งจาก GNU objdump และพิกัดของตัวอ่าน LE จุดอ่านในไฟล์อ้างอิงคือ `0x5E0B7`, `0x5E6F7`, `0x5EB58`, `0x5EB93`, `0x5F341` และ `0x5FBBD` โค้ด C ใช้ค่าฟิลด์และลำดับการคำนวณตามรอยต่อดังนี้ [หลักฐาน REA](evidence/2026-12-07-road-height-c/rea-height-bundle.json) · [คำสั่งและผู้เรียก](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

| ช่วง LE | อินพุต ผล และจุดคืน |
| --- | --- |
| `0x502B7 → 0x50579` | รับพื้นจากงาน 4 ผ่าน `EDI` ใช้ความสูงจริง `รถ+0x60`, ค่าเลื่อน `+0x78/+0x7C`, สิ่งกีดขวาง `+0xEC` และโค้งสันเนินจากตารางสนาม เลือกยึดพื้น ลงบนสิ่งกีดขวาง หรือเข้าสถานะตก จุดคืนใช้ `POPAD; RET` เดิมของลูป |
| `0x508F7 → 0x50C32` | ปรับความสูงจาก descriptor และจัดการคืนรถ เมื่อเริ่มคืนรถให้ตรวจรหัสพื้นของแถวถัดไปเพื่อกำหนดระยะคืน ตั้ง `W รถ+0xAE=0x50` ก่อนหัก delta และล้างความเร็วกับค่าพวงมาลัย เมื่อหมดเวลาจึงเลื่อนพิกัดหน้าและข้างแบบมีเศษจนเข้าเกณฑ์กลับสู่ทาง |
| `0x50D58 → 0x50D73` | ตั้งจำนวนครั้งเด้งเริ่มต้นและสถานะตกเมื่อบิตสถานะที่กั้นทางเป็นศูนย์ ทางตอบสนองต่อการชนที่เริ่มหลังจุดคืนใช้ผลต่อ |
| `0x50D93 → 0x510D6 / 0x5124F / 0x514E5` | อัปเดตส่วนสูงจากกำลังสองแบบ 16.16 และ delta จัดการถึงยอด ลงพื้น เด้งซ้ำ หรือเริ่มยกตัว ตัวเชื่อมส่งคืน `EBP` และเลือกต่อที่บล็อกก่อนความเร็ว ทางเข้าพวงมาลัยที่ข้ามการตรวจความเร็วศูนย์ หรือหลังการเลี้ยวตามสถานะเดิม |
| `0x51541 → 0x5156E` | เพิ่ม word `รถ+0xA6` เมื่อบิต 17 มีอยู่ทั้ง tick ปัจจุบันและก่อนหน้า ทางอื่นล้างตัวนับ ตัวเชื่อมรักษาค่า `AX` ตามผลเดิม |
| `0x51DBD → 0x51DD8` | สะสม `รถ+0x64 × delta` เข้าความสูง `+0x60` ด้วยเลข 32 บิต แล้วหนีบ signed ที่ศูนย์ |

ตัวช่วยส่งเอฟเฟกต์เดิมอยู่ที่ LE `0x23B54` สำหรับคืนรถ, `0x23AFE` สำหรับลงพื้น และ `0x23B84` สำหรับยกตัว C เรียกผ่านตัวเชื่อมที่ตั้ง `ESI` ตาม ABI เดิมและรักษารีจิสเตอร์ของ GCC คิวเหตุการณ์ที่ `0x684D8` เขียนจากเงื่อนไขเดิมทั้งกรณีสัมผัสพื้น คืนรถ และยกตัว [ซอร์ส C](../tools/decomp/src/dos/road_height.c) · [ซอร์สตัวเชื่อม](../tools/decomp/src/dos/road_height_abi.S)

## บิลด์และตำแหน่งที่แก้

GCC i386 แบบ freestanding กับ GNU Binutils สร้าง payload 2,873 ไบต์ที่ LE `0x19A490` ต่อหลังงาน 5 ในหน้าเดิม รักษาฐานสแตกและตาราง fixup บิลด์ใช้งาน SHA-256 `d2cc11d008745182d3587f49633e9e2e56a552e37a383ca9706d17ce34e28fda` [ตัวบิลด์](../tools/decomp/tools/build_road_height.py) · [รายงานแพตช์](evidence/2026-12-07-road-height-c/release-patch.json) · [assembly หลังบิลด์](evidence/2026-12-07-road-height-c/height-c-payload.asm)

| พิกัด LE · file บิลด์รวม | ก่อน → หลัง |
| --- | --- |
| `0x502B7` · `0x5E2B7` | `0F BA A6 D0 00 00 00 14` → `E9 D4 A1 14 00 90 90 90` |
| `0x508F7` · `0x5E8F7` | `66 83 7F 12 00` → `E9 AF 9B 14 00` |
| `0x50D58` · `0x5ED58` | `F7 C5 00 00 90 0F` → `E9 70 97 14 00 90` |
| `0x50D93` · `0x5ED93` | `0F BA E5 1A 0F 83 D2 00 00 00` → `E9 46 97 14 00 90 90 90 90 90` |
| `0x51541` · `0x5F541` | `66 8B 86 A6 00 00 00` → `E9 D0 8F 14 00 90 90` |
| `0x51DBD` · `0x5FDBD` | `8B 46 64 8B 1D` → `E9 69 87 14 00` |
| file `0x2D24` และ `0x2DBC` | ขนาดหน้าสุดท้าย `0x490 → 0xFC9` และขนาดออบเจ็กต์ `0x19A490 → 0x19AFC9` |

แขนงสะสมความสูงเขียน JMP ห้าไบต์ก่อน operand ตำแหน่ง `0x51DC2` พอดี ตาราง LE จึงยังประมวลผล fixup นั้นได้และทางใหม่ข้ามพื้นที่คำสั่งเดิมจนถึงจุดคืน

## ผลตรวจใน DOSBox

โพรบเข้าเมื่อเกมโหลด Scotland และเรียกอัปเดตรถ เปลี่ยนเป็นระเบียนทดสอบเต็ม 328 ไบต์และตารางสนามแปดแถวในหน่วยความจำ อินพุต `HEIGHT.IN` ยาว 476 ไบต์ต่อกรณี เก็บ `HEIGHT.OUT` ยาว 340 ไบต์ต่อกรณี ประกอบด้วยพิกัดที่รูทีนเลือกไปต่อ, flags ใน `EBP`, offset ของคิวเหตุการณ์ และระเบียนรถเต็ม ทางสัมผัสพื้นวัดหลัง `RET` ของรูทีนเดิมเพื่อยืนยันกรอบสแตกและการส่งค่าจาก ground sampler [ซอร์สโพรบ](../tools/decomp/tests/road_height_contract_probe.S) · [ตัวทดสอบ](../tools/decomp/tools/check_road_height_dosbox.py)

เมื่อรันรุ่น C แยกเฉพาะงาน 6 และรุ่น LE ใน DOSBox ทั้งคู่ผ่าน **35 จาก 35 กรณี** ผลตรงกันทุกไบต์รวม 11,900 ไบต์ SHA-256 `32142dcbc74b49a4fb182f7e74502dcb8360ec3018bd591e3e706ebc5f847048` และคืนสถานะ DOS กับ DOSBox เป็นศูนย์ ครอบคลุมการยึดพื้นหรือสิ่งกีดขวาง ตกจากสันเนิน ยกตัวผ่านทางลาด ลงพื้นและเด้ง คืนรถข้ามรอยต่อสนาม และจบการคืนรถ [ผล C](evidence/2026-12-07-road-height-c/height-c-report.json) · [ผล LE](evidence/2026-12-07-road-height-c/height-le-report.json) · [อินพุต](evidence/2026-12-07-road-height-c/height.in) · [ไบต์ผลลัพธ์](evidence/2026-12-07-road-height-c/height-c.out)

รอบแรกพบการเข้าถึงผิดในบิลด์ขับ การเปิดจุดแพตช์ทีละช่วงแยกอาการเหลือช่วงอัปเดตการลอยตัว `0x50D93` โพรบ LE ยืนยันว่า mask `FEFFFFFFh` ใช้ล้างบิตสัมผัสพื้น `0x01000000` และรักษาบิตคนขับ ค่าคาดหวังกับ C จึงปรับตามไบต์ที่วัดได้ โพรบ C ครั้งแรกยังเข้าจุดจับคลาดเพราะ linker จัดแนวโค้ดที่ต่อท้าย จึงจัด offset ให้หารด้วย 4 ลงตัวก่อนลิงก์ ทั้งรอบโพรบและรอบขับหลังแก้ผ่านโดยไม่มี illegal read/write [การแยกจุดแพตช์](evidence/2026-12-07-road-height-c/initial-hook-isolation.json) · [log ชุดแรก](evidence/2026-12-07-road-height-c/initial-illegal-writes.log) · [ผลโพรบ LE ชุดแรก](evidence/2026-12-07-road-height-c/initial-le-report.json) · [ผลโพรบ C ชุดแรก](evidence/2026-12-07-road-height-c/initial-c-report.json)

## ผลรอบขับและ QUIT

บิลด์ใช้งานและบิลด์มีโพรบโหลด Scotland และข้ามเส้นเริ่มเข้ารอบ 1/4 ได้ทั้งคู่ รอบใช้งานมาตรวัดขึ้นจาก 0 เป็น 130 กม./ชม. แล้วลดเป็น 0 หลังเบรก รอบมีโพรบบันทึกการตอบสนองต่อคีย์ 97 ตัวอย่าง ภาพ VGA จริง 320×200 พิกเซลมาจาก AVI บิลด์ใช้งาน เฟรมเร่งเลข 1133 และเฟรมเบรกเลข 1278 โดยนับจากศูนย์ [รายงานรอบขับ](evidence/2026-12-07-road-height-c/height-driving-report.json) · [trace การขับ](evidence/2026-12-07-road-height-c/driving-motion.bin) · [ภาพเร่ง](evidence/2026-12-07-road-height-c/scotland-accelerate.png) · [ภาพหลังเบรก](evidence/2026-12-07-road-height-c/scotland-brake.png)

บิลด์ใช้งานแฮชเดียวกันออกจากการแข่งขันด้วย `QUIT` ได้ รหัสเปลี่ยนฉากเป็น `1` ข้อมูล 219 ไบต์ตรงกับบัฟเฟอร์ที่ RALLY อ่านทั้งหมด และเรียก `START.EXE` อีกครั้ง [รายงาน QUIT](evidence/2026-12-07-road-height-c/quit-report.json) · [บล็อก ROAD](evidence/2026-12-07-road-height-c/quit-road.out) · [บล็อก RALLY](evidence/2026-12-07-road-height-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับและ QUIT ใช้ X11 และ FFmpeg รอบอ่านมาตรวัดใช้ Pillow กำหนดไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/height-c/recheck

python3 -B tools/decomp/tools/build_road_height.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_height_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_height_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/HEIGHT.OUT" "$out/cases-le/dosbox/HEIGHT.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --height
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือบิลด์ `ROAD.EXE` และรายงานแพตช์ รายงาน `height-report.json` สองชุดที่ผ่าน 35 กรณีและตรงกันทุกไบต์ รายงานขับพร้อมภาพและ trace และรายงาน QUIT พร้อมบล็อกขาออกและขารับของ ROAD กับ RALLY
