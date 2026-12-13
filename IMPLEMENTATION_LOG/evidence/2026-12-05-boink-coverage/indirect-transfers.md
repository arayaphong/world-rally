# BOINK.EXE · ปลายทางการเรียกและการกระโดด

ตรวจคำสั่ง 60 จุดจากบัญชี Ghidra เดิมกับเกมที่เตรียมแล้ว `WorldRal/GO/BOINK.EXE` (SHA-256 `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25`) และ ELF สำหรับวิเคราะห์ (SHA-256 `0dd1322c808be0ab45022b069beb787f36c6b38fda4bf111a40a9180f7747c32`) ใช้ REA 6.10.1, Ghidra 12.2, GNU objdump 2.47 และตัวอ่าน LE ของโครงการ ฐาน ELF คือ `0x10000` ให้บวกฐานนี้กับ LE object offset เพื่ออ่าน assembly และบวก `0x6600` กับ object offset เพื่อหาตำแหน่งในไฟล์ EXE ที่มีข้อมูลรองรับ [บัญชีคำสั่งเดิม](../2026-12-05-modern-os-port-1-3-le/BOINK-indirect.csv) · [ตำแหน่งและปลายทางรายคำสั่ง](static-transfers.csv) · [ยอดจำแนก](static-transfer-summary.json)

## หลักฐานจากไบนารี

| จุดใน ELF | ที่มาของปลายทาง |
| --- | --- |
| 51 จุดในบัญชีเดิม | ไบต์ `CD nn` ระบุ vector โดยตรง มี video BIOS `INT 10h` 4 จุด, DOS `INT 21h` 26 จุด และ DPMI `INT 31h` 21 จุด ที่อยู่จริงของตัวจัดการขึ้นกับตาราง vector ตอนรัน |
| `0x3B682` | คำสั่งเรียก glyph สำหรับชื่อสนามอ่าน offset จาก `FON16X16.COD` ที่โหลดที่ `0x27ACC` ชื่อสนามจากตาราง `0x3B356` ใช้ตารางแปลงอักขระที่ `0x24AA5` ฉากที่มีทรัพยากร 16 ช่องอ้างถึง glyph 24 ปลายทาง |
| `0x6953C`, `0x6957C` | ตาราง MOD tick แรกและ tick ถัดไปอยู่ที่ `0x69595` และ `0x69615` ค่า effect จำกัด 16 ช่องจาก `AND 0xF` ที่ `0x69473` |
| `0x69CF3`, `0x6CF79`, `0x70253`, `0x734E8` | เส้นทางมิกเซอร์ใช้ตัวชี้ที่ `0x69BD9` ซึ่งคำนวณจากจำนวน sample ใน block, จนถึงปลาย sample หรือจำนวน sample ที่เหลือตามแต่ละกรณี และกระโดดเข้าลำดับคำสั่งที่เรียงไว้แล้ว ที่ `0x7018B` โปรแกรมตรวจปลายกับต้นช่วง loop ของ sample ก่อนเข้าทาง `0x70253` |
| `0x74AB9`, `0x75CD9` | เลือกจุดเข้าในลำดับแปลง DMA แบบ unsigned 8 บิตหรือ signed 16 บิต คำนวณจากจำนวน sample ที่ `0x61D3C` |

สูตรใน CSV ใช้ช่วง 0–910 ตามความยาวชุดคำสั่งของมิกเซอร์ จึงแสดงขอบเขตตัวคำสั่งที่จัดไว้ การเข้าจริงขึ้นกับค่า DMA, สถานะช่องเสียง และข้อมูล sample เช่น trace แบบ SB16 ที่ DMA 1 เห็น `0x75CD9 → 0x7766D` 141 ครั้ง ตรงกับ 317 sample ต่อ block [assembly ที่ใช้ตรวจสูตรและตาราง](indirect-transfer-assembly.txt) · [ปลายทาง glyph](caption-glyphs.csv)

พบอีก 5 จุดนอกบัญชีเดิม

- `0x24987` เลือก glyph จาก font descriptor ปัจจุบันที่ `0x24999` ผ่านตาราง lookup `0x249A5` ตัวแสดงตัวเลขที่ `0x4DBE9` ตรวจ flag `0x10C31` แล้วตั้ง descriptor เป็น `FONT8X82.COD` ที่ `0x24C38` ก่อนเรียกตัวช่วย `0x248B5` ทางนี้เป็นโค้ดแสดงค่าจับเวลา พบปลายทางเลขฐานสิบ `0x24F8C`, `0x24FDC`, `0x25051`, `0x250B4`, `0x2510E`, `0x25179`, `0x251E0`, `0x2523E`, `0x252A7`, `0x25308` จากตารางไฟล์ ไม่มีรอบในชุดทดสอบที่รันถึงตัวแสดงนี้
- `0x325C1` กระโดดต่อไปยัง IRQ0 เดิมผ่าน far pointer ที่ `0x247FE` โค้ดที่ `0x109D4 → 0x108CC` ขอ vector จาก DPMI ด้วย `AX=0204h` และ `BL=08h`
- `0x33DF5 → 0x33E10` เป็น direct call ไปยังโค้ดวาดสแกนไลน์ที่ `0x34AF4` สร้างใน RAM
- `0x69909` และ `0x69919` ใช้ nibble สูงของ `[EBX+0x2E]` เลือกจากตารางย่อยของ MOD คำสั่ง `E` ที่ `0x695D5` และ `0x69655` ตารางละ 16 ช่อง

REA ส่ง `invalid_request` เมื่อขอ assembly ของรูทีน `0x2493D` และ `0x324B0` เนื่องจากยังไม่มีฟังก์ชันที่ระบุไว้ตรงจุดนั้น แล้วตรวจซ้ำได้ด้วย objdump ที่ขอบคำสั่ง เมื่อกวาดถอดรหัสทั้ง section พบ `0x31996`, `0x31DB4`, `0x3B2CF` และ `0x68834/38/4C/52` ซึ่งอยู่ในข้อมูลหรือคร่อมขอบคำสั่งจริง เช่น `0x31DB4` อยู่ในตารางตัวชี้ข้อความผิดพลาด และ `0x3B2CF` คร่อมจุดเริ่มจริงที่ `0x3B2D0` [หลักฐาน REA ของ caption, MOD, mixer, IRQ และ scanline](indirect-transfers.rea.json) · [ผล objdump รวมจุดที่ REA ยังไม่ระบุ](indirect-transfer-assembly.txt)

## หลักฐานจาก trace

`observed-transfers.csv` ใช้ offset จาก LE ในคอลัมน์ `runtime_targets` ที่ขึ้นต้นด้วย `le+` และใช้ `CS:EIP` สำหรับปลายทางภายนอก image ใน trace ตัวรัน รอบ SB2, SBPro และปิดการ์ดคืน DOS 0 รอบ tracker คืน DOS 2 เมื่อ fixture ชุดนี้ไม่มี `..\spl\coffee2.mod` สองรอบ SB16 ในตารางหยุดก่อน BOINK คืนสถานะ จึงใช้ยืนยันได้เฉพาะปลายทางที่รันถึง

รอบ `address-synthetic-tracker` เพิ่ม MOD ที่สร้างขึ้นเองไว้ที่ `SPL/COFFEE2.MOD` เพราะต้นฉบับเปิด `..\spl\coffee2.mod` ขณะอยู่ที่ `C:\WRF` ไฟล์มี pattern เดียว เล่น sample วน 512 ไบต์และส่งคำสั่ง retrigger `E91` ต้นฉบับคืน DOS 0 บันทึก `0x70253` 7 ครั้ง, `0x69909` 1 ครั้ง และ `0x69919` 5 ครั้ง ตำแหน่งที่ไปถึงตรงกับสูตรหรือตารางทั้งสาม จุดทดสอบฉบับ C ระหว่างพัฒนาแฮช `1d110b3584fc6c19bcd077b2cde1afbbe249a84adee277a0e0de16b9a778bf35` คืน DOS 2 แม้มี MOD อยู่ใน fixture [ผลทดสอบก่อนแก้จุดบกพร่อง](synthetic-tracker-before.json) · [ตัวสร้าง MOD และเก็บ trace](trace-synthetic-boink-tracker.py)

รวมทั้งเจ็ดรอบเห็น 46 จาก 60 จุดเดิม แบ่งเป็น vector 37 จาก 51 จุด และทางคำนวณ 9 จาก 9 จุด ปลายทางใน image ที่บันทึกได้ตรงกับสูตรหรือตารางทุกกรณี เห็น 4 จาก 5 จุดที่ตรวจเพิ่ม โดยตัวช่วย font ทั่วไปยังมีหลักฐานจาก assembly ตารางนี้ครอบคลุมรายการตรวจ 65 จุด รวม direct call ของ scanline ประเภท return และ interrupt return รวมทั้งการทดสอบทุกค่า MOD อยู่นอกขอบเขตรายการนี้ [ปลายทางและจำนวนครั้งแยกตามรอบ](observed-transfers.csv)

## ปลายทางผิดปกติเมื่อใช้ GF1 และ MOD สังเคราะห์

รอบ runner ของต้นฉบับเพิ่มกรณี GF1 ที่เล่น MOD สังเคราะห์ซึ่งเขียน 512 ไบต์เข้า GF1 DRAM สำเร็จ เวลา IRQ0 ที่ tick `2691751` ตัดลำดับวาดชื่อสนามระหว่างคำสั่งที่ `0x3B666` และ `0x3B66C` รูทีนตั้ง vector `0x109F7` ใส่ `0x324AC` ให้ DPMI 0205h สี่ไบต์ที่ `0x324AC–0x324AF` เป็นศูนย์และถูกรันเป็น `ADD [EAX],AL` สองครั้งก่อนเข้าคำสั่ง `PUSHAD` ที่ `0x324B0`

ตัวเฝ้าหน่วยความจำใน runner สำเนาทดลองยืนยันว่าคำสั่งทั้งคู่เขียนค่า `D7` และ `AD` ทับไบต์เดิม `01` ใน lookup ของตัวอักษร `1` ที่ linear `0x1159D6` การเรียก glyph ตัวแรกยังใช้ค่าที่คำนวณไว้ก่อน IRQ การเรียก `1` ครั้งถัดมาใช้ดัชนี `AD` และจุด `0x3B682` กระโดดไป `0860:F809841A` ตัวรันจึงหยุด ฉบับ C มี IRQ0 ที่เริ่มด้วยการเก็บรีจิสเตอร์ ผล DOSBox ของ fixture ทั้งคู่จบ DOS 0 และไม่มีการกระโดดผิดปลายทางที่สังเกตในรอบนั้น หลักฐานนี้ระบุเงื่อนไขจากจังหวะ IRQ ของรอบ runner โดยตรง [assembly การตั้ง IRQ0](gf1-caption-irq.asm) · [ผลเฝ้าคำสั่งเขียน](gf1-caption-watch.trace) · [แพตช์สำหรับตัวรันสำเนาทดลอง](gf1-caption-watch.patch) · [ผล DOSBox](dosbox-audio-verified.json)

## ทำซ้ำ

เรียกจากรากโครงการด้วยเกมและไฟล์ trace จากเครื่องมือเก็บ address ของโครงการ สคริปต์แรกต้องใช้ EXE และ font ที่ตรงกับ SHA-256 ในผลสรุป สคริปต์ที่สองใช้ `coverage.json` ของต้นฉบับ โดยอ่าน `addresses.pc` ข้างกันเพื่อยืนยัน direct call ของสแกนไลน์

```sh
evidence=IMPLEMENTATION_LOG/evidence/2026-12-05-boink-coverage
output=build/boink/coverage/indirect
PYTHONPATH=tools/decomp/tools python3 -B "$evidence/trace-synthetic-boink-tracker.py" \
  build/boink/rebuild/verified-c/game build/boink/coverage/rally \
  build/boink/coverage/BOINK-current.EXE build/boink/coverage/address-synthetic-tracker
PYTHONPATH=tools/decomp/tools python3 -B "$evidence/resolve-boink-transfers.py" \
  build/boink/rebuild/verified-c/game \
  IMPLEMENTATION_LOG/evidence/2026-12-05-modern-os-port-1-3-le/BOINK-indirect.csv \
  "$output"
python3 -B "$evidence/correlate-boink-transfers.py" \
  "$output/transfers.csv" "$output/observed-transfers.csv" \
  build/boink/coverage/address-*/reference/coverage.json
```

ผลที่ได้คือ CSV จำแนก 65 จุด, CSV glyph 24 รายการ, JSON สรุปจำนวน และ CSV ปลายทางที่รันถึงแยกตาม trace ตัวเปรียบเทียบจะคืนสถานะผิดพลาดหากพบปลายทางนอกชุดที่ตรวจได้ [สคริปต์จำแนก](resolve-boink-transfers.py) · [สคริปต์เทียบ trace](correlate-boink-transfers.py) · [เครื่องมือเก็บ trace](../../../tools/decomp/tools/trace_boink_addresses.py)
