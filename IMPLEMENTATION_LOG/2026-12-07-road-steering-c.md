# ย้ายการคำนวณอัตราเลี้ยวของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, steering, turn drag, LE, DOSBox

งาน 5 ครอบคลุมการตั้งสัมประสิทธิ์เลี้ยว จำกัดแรงหน่วงตามความเร็ว ปรับค่าที่ค้างจากการเปลี่ยนทิศหรือต่างพื้นผิว และคำนวณสถานะเมื่อกดหรือปล่อยปุ่มเลี้ยว ใช้ `ROAD.EXE` รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` เป็นฐาน บิลด์ใช้งานรวม C จากงาน 1–4 [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [การตรวจขอบเขต](2026-12-07-road-scotland-audit.md)

## รอยต่อและพฤติกรรมที่ย้าย

REA 6.10.1 กับ Ghidra 12.2 อ่าน EXE อ้างอิงเป็น raw 32 บิตฐาน 0 ตรวจช่วง file `0x5E539` 66 ไบต์, `0x5E6EC` 11 ไบต์, `0x5EA5F` 249 ไบต์ และ `0x5F03D` 688 ไบต์ เทียบกับคำสั่งจาก GNU objdump และตัวอ่าน LE ช่วงท้ายรวมไบต์ต้นของทางคืน ส่วนทางเรียกช่วง `0x5124F` มาจากสามแขนงที่ file `0x5EC5A`, `0x5ED76` และ `0x5ED8F` ซึ่งข้ามการตรวจความเร็วศูนย์ [หลักฐาน REA](evidence/2026-12-07-road-steering-c/rea-steering-bundle.json) · [assembly และจุดเรียก](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

| ช่วง LE | อินพุตและผลที่ส่งต่อ |
| --- | --- |
| `0x50739 → 0x5077B` | คำนวณอัตราส่วนความเร็ว `รถ+0x2C` ต่อความเร็วตั้งต้น `+0x34` แบบ signed 16.16 แล้วคูณอัตราเลี้ยวตั้งต้น `+0x58` และจำกัดผลที่ `+0x50` เมื่อ flags มีบิต 0 ให้ตั้งเพดานเลี้ยว `+0x5C` จาก `+0x54` โดยเพิ่มหนึ่งในสี่แบบ signed เมื่อปล่อยคันเร่ง |
| `0x508EC → 0x508F7` | หนีบค่าแรงหน่วง `รถ+0x40` ที่ความเร็วแบบ signed แล้วส่งความเร็วใน `EAX` ตามทางคืนเดิม |
| `0x50C5F → 0x50D58` | เมื่อ descriptor ที่ `EDI` เปลี่ยน ให้ล้างค่าเคลื่อนข้าง `+0x8C/+0x90/+0x94` แล้วบันทึก descriptor ที่ `+0x14` ถ้ายังมีตัวนับ ให้เดินเข้าใกล้ศูนย์ด้วย `delta << 16` และคำนวณ `+0x8C` จากเป้าหมายลบอัตราเลี้ยว เมื่อตัวนับเป็นศูนย์จึงลดค่าค้างด้วยก้าวคงที่ `0x2000` |
| `0x5123D` หรือ `0x5124F → 0x514E5` | ทางหลักล้าง `รถ+0x4C` เมื่อความเร็วศูนย์ ทางเข้าที่สองเริ่มจากแยกบิตทิศทันที กดซ้ายหรือขวาคำนวณอัตราด้วย delta และหนีบที่เพดาน เมื่อค้างถึงเงื่อนไข ใช้ตัวจับเวลาที่ `+0x98` และตัวคูณจาก descriptor ปรับแรงหน่วงและฟิลด์เอฟเฟกต์ กดสองทิศพร้อมกันล้างบิตเลี้ยวทั้งใน `EBP` และ `+0xCC` โดยรักษาบิตอื่นของแต่ละค่า |

ทางปล่อยปุ่มคำนวณค่าที่เข้าใกล้ศูนย์ใน `EAX` ที่ file `0x5F096–0x5F0D6` แล้วผ่านตัวเลือกทิศทั้งสองไป `0x514E5` ทางนี้ล้างแรงหน่วง ตัวนับ และแรงเลี้ยว แต่คงค่าอัตราเลี้ยว `+0x4C` การทดสอบ LE ครั้งแรกจึงผ่าน 25 จาก 29 กรณี เพราะสี่กรณีตั้งความคาดหวังว่าจะเขียนค่าที่คำนวณลงระเบียนรถ ตรวจคำสั่งและแก้ C กับเกณฑ์ให้ตรงกับค่าที่สังเกตได้ [รายงาน LE ครั้งแรก](evidence/2026-12-07-road-steering-c/initial-le-report.json)

ตรรกะและข้อมูลของงานอยู่ใน C ส่วนตัวเชื่อมรับตัวชี้รถ `ESI` พื้นผิว `EDI` และ flags `EBP` แล้วส่ง flags กลับแยกจากค่าที่เก็บในรถ การหาร 64 ต่อ 32 บิตเรียกคำสั่ง i386 `IDIV` ผ่านตัวช่วย cdecl เพื่อคงขนาดผลหารและการตีความตัวตั้งแบบ signed หรือ zero-extended ตามแต่ละจุด การตรวจ `_divdi3.o` ใน libgcc i386 ของเครื่องพบคำสั่ง BMI2 จึงเลือกใช้ตัวช่วยคำสั่งเดียวสำหรับเลขหาร [ซอร์ส C](../tools/decomp/src/dos/road_steering.c) · [ตัวเชื่อมและ IDIV](../tools/decomp/src/dos/road_steering_abi.S) · [คำสั่งใน libgcc](evidence/2026-12-07-road-steering-c/libgcc-division-isa.txt)

## บิลด์และไบต์ที่แก้

GCC แบบ freestanding i386 และ GNU Binutils สร้างโค้ด 784 ไบต์ที่ออบเจ็กต์ `0x19A180` ต่อท้ายบิลด์งาน 4 ภายในหน้า LE เดิม รักษา fixup และฐานสแตก บิลด์ใช้งานมี SHA-256 `c29e8457b6e731143eb04d83e1adb217664768b4f61c19d2c2278aaf4785d1a7` [ตัวบิลด์](../tools/decomp/tools/build_road_steering.py) · [ข้อมูลแพตช์](evidence/2026-12-07-road-steering-c/release-patch.json) · [คำสั่งหลังบิลด์](evidence/2026-12-07-road-steering-c/steering-c-payload.asm)

| จุดแก้ LE · file บิลด์รวม | ก่อน → หลัง |
| --- | --- |
| `0x50739` · `0x5E739` | `8B 46 2C C1 C8 10` → `E9 42 9A 14 00 90` |
| `0x508EC` · `0x5E8EC` | `8B 46 2C 3B 46 40` → `E9 A0 98 14 00 90` |
| `0x50C5F` · `0x5EC5F` | `39 7E 14 74 1E` → `E9 40 95 14 00` |
| `0x5123D` · `0x5F23D` | `83 7E 2C 00 75 0C` → `E9 84 8F 14 00 90` |
| `0x5124F` · `0x5F24F` | `8B C5 25 00 00 00 C0` → `E9 77 8F 14 00 90 90` |
| file `0x2D24` และ `0x2DBC` | ขนาดหน้าสุดท้าย `0x180 → 0x490` และขนาดออบเจ็กต์ 1 `0x19A180 → 0x19A490` |

## ผลตรวจค่าดิบใน DOSBox

โพรบเข้าหลังโหลด Scotland ที่คำสั่งเรียกอัปเดตรถ `0x501C7` อ่าน `STEERING.IN` กรณีละ 288 ไบต์ มีตัวเลือกจุดเข้า flags ใน `EBP`, delta, ค่าสองตัวใน descriptor และข้อมูลจำลองของระเบียนรถ 268 ไบต์ เก็บ `STEERING.OUT` จากรอยต่อก่อนส่วนถัดไป กรณีละ 272 ไบต์ รวม flags ที่คืนกับระเบียนรถ และแปลงตัวชี้ descriptor ที่บันทึกในรถเป็น LE offset เพื่อเทียบแบบไม่ขึ้นกับฐานโหลด [โพรบ DOS](../tools/decomp/tests/road_steering_contract_probe.S) · [กรณีและค่าคาดหวัง](../tools/decomp/tools/check_road_steering_dosbox.py) · [อินพุต](evidence/2026-12-07-road-steering-c/steering.in)

เทียบโพรบบิลด์ C เฉพาะงานนี้กับ LE แล้วผ่าน **30 จาก 30 กรณี** ทั้งสองฝั่งได้ผลเหมือนกันครบ 8,160 ไบต์ SHA-256 `08e4a6e56052e6f18e09cca08347b01e84d4d873de11d83e95262101ae48e4c5` และคืนรหัส DOS กับ DOSBox เป็นศูนย์ ครอบคลุมกดสองทิศ ปล่อยปุ่ม ความเร็วศูนย์ที่สองทางเข้า จำกัดอัตรา ค้างเลี้ยวจนเกิดแรงหน่วง และเปลี่ยนพื้นผิว [ผล C](evidence/2026-12-07-road-steering-c/steering-c-report.json) · [ผล LE](evidence/2026-12-07-road-steering-c/steering-le-report.json) · [ไบต์ผล C](evidence/2026-12-07-road-steering-c/steering-c.out)

## ผลรอบขับและ QUIT ใน DOSBox

ทั้งบิลด์ใช้งานและบิลด์มีโพรบโหลดสนาม Scotland เข้ารอบ 1/4 และชะลอจนหยุด มาตรวัดของบิลด์ใช้งานขึ้นจาก 0 เป็น 131 กม./ชม. ระหว่างเร่ง บิลด์มีโพรบเก็บ 108 ตัวอย่าง ตรวจพบการเคลื่อนข้าง −63.02 หน่วยหลังคำสั่งซ้าย และ +61.00 หน่วยหลังคำสั่งขวา ด้วยเกณฑ์ช่วงเก็บตัวอย่างไม่เกิน 12 tick หลังปล่อยปุ่ม ภาพ VGA จริง 320×200 พิกเซลมาจากเฟรม 887 และ 988 ของ AVI บิลด์ใช้งาน นับจากศูนย์ [รายงานขับ](evidence/2026-12-07-road-steering-c/steering-driving-report.json) · [trace การเคลื่อนที่](evidence/2026-12-07-road-steering-c/driving-motion.bin) · [ภาพเลี้ยวซ้าย](evidence/2026-12-07-road-steering-c/scotland-left.png) · [ภาพเลี้ยวขวา](evidence/2026-12-07-road-steering-c/scotland-right.png)

บิลด์ใช้งานแฮชเดียวกันผ่านการเข้าแข่งและออกด้วย `QUIT` ทาง RALLY รับ transition `1` และบล็อกตรงกับที่ ROAD ส่งทั้ง 219 ไบต์ ก่อนเปิด `START.EXE` รอบใหม่ DOSBox ไม่พบ illegal read/write [ผล QUIT](evidence/2026-12-07-road-steering-c/quit-report.json) · [บล็อก ROAD](evidence/2026-12-07-road-steering-c/quit-road.out) · [บล็อกขารับ RALLY](evidence/2026-12-07-road-steering-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับและ QUIT ใช้ X11 และ FFmpeg รอบอ่านมาตรวัดใช้ Pillow กำหนดโฟลเดอร์ผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/steering-c/recheck

python3 -B tools/decomp/tools/build_road_steering.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_steering_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_steering_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/STEERING.OUT" "$out/cases-le/dosbox/STEERING.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --steering
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือบิลด์ `ROAD.EXE` พร้อมรายงานแพตช์ รายงานค่าดิบ `steering-report.json` ผ่าน 30 กรณีทั้งสองฝั่ง รายงานการขับ `steering-driving-report.json` พร้อมภาพ VGA และ trace และรายงาน `quit-report.json` พร้อมบล็อกคืนผลของ ROAD และ RALLY
