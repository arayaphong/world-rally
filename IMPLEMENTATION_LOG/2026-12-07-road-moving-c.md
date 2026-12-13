# ย้ายลูปอัปเดตวัตถุเคลื่อนที่ของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, moving object, drag, fragment, animation, LE, DOSBox

งาน 16 ย้ายการอัปเดตวัตถุชนิด 0–6 ในลูปแข่งก่อนส่งรายการไปตรวจการสัมผัส บิลด์ DOS `ROAD.EXE` รวม C ครบ 16 งานในเช็กลิสต์ส่วนขับ Scotland งาน 13 สร้างวัตถุ งาน 16 เดินและอัปเดตรายการ และงาน 8 อ่านผลไปตรวจสัมผัส [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [งาน 13](2026-12-07-road-powerup-c.md) · [งาน 8](2026-12-07-road-object-contact-c.md)

## ที่มาของสัญญาข้อมูล

ตรวจ ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 32 บิตฐาน 0 และ GNU objdump ใช้พิกัด LE ของออบเจ็กต์ 1 โดยลบออฟเซ็ตข้อมูล `0xDE00` จากตำแหน่งไฟล์ เดินคำสั่งจากจุดเข้ากับปลายทางที่ไปถึงได้ บริเวณ file `0x648BB`–`0x648F0` เป็นข้อมูลเฟรมของเอฟเฟกต์และถูกข้ามในลูป [หลักฐาน REA](evidence/2026-12-07-road-moving-c/rea-moving-bundle.json) · [assembly อ้างอิง](evidence/2026-12-07-road-moving-c/moving-sites.asm) · [ผลตรวจขอบเขตเดิม](2026-12-07-road-scotland-audit.md)

| ช่วง | ออฟเซ็ตไฟล์ ไบต์ และ Evidence ID |
| --- | --- |
| อัปเดตทั้งเจ็ดชนิด | `0x64394` · 1,382 · `ev_8bfb6801f13c785cd00957de5eccbf9d57e810d2614e44a32df78fdc5810e2fe` |
| จอง ลบ วนตำแหน่ง และจัดลำดับ | `0x6491C` · 354 · `ev_82de2e4a7a7183c80adb858babbadf35a4f663b4c9aa519ac19d886d13bf4fc9` |
| CALL จากลูปฉาก | `0x724B4` · 20 · `ev_fd56d9361be42c535f0926cf79a7f5754a80bcb3abdc138ffdb53257056456ac` |
| รูปแบบการแตกและออฟเซ็ตชิ้นส่วน | `0x64334` · 96 · `ev_9d31c0e302635fac0ac2896b2abff59a53e9194fc33d5d6aa1f4e7a73d027c88` |

ลูป LE เริ่มที่ `0x56594` อ่านรายการจาก `0x570B4` ขนาด 256 ระเบียน ระเบียนละ 32 ไบต์ ใช้ `W +0x00=FFFFh` เป็นตัวจบรายการ ส่วนตัวจัดลำดับใช้ค่า `D +0x06=FFFFFFFFh` ในระเบียนขอบด้วย `W +0x02` กับ `W +0x04` เป็นตำแหน่งข้างและความสูง `D +0x06` เป็นระยะตามสนาม `B +0x0A/+0x0B` เป็นชนิดกับพารามิเตอร์ ส่วน `+0x0C` ถึง `+0x1F` ใช้ตามชนิด Delta คือ `D LE 0x14200`

| ชนิดและจุดเริ่มแขนงใน LE | ผลที่ต้องรักษา |
| --- | --- |
| 0 ที่ `0x565A3` | หักผล signed `SAR 5` จากความเร็วข้างและความเร็วตามสนามทุก tick แล้วใช้ผลหักเป็นระยะ 16 บิตเศษที่ `W +0x14/+0x16` พิกัดข้างทดเข้า word ระยะตามสนามทดเข้า dword ถ้าความเร็วตามสนามเดิม signed ต่ำกว่า `0x8000` ตั้งชนิดและพารามิเตอร์เป็น `FFh` แล้วอัปเดตพิกัดตามเดิม |
| 1 ที่ `0x56601` | อ่านแถวรูปแบบจาก `0x56534` ตามพารามิเตอร์และจองช่องตาม byte ที่ตามหลังตัวแรกก่อนเจอศูนย์ คัดลอกระเบียนแม่ไป scratch `0x56AFC` แล้วสร้างชิ้นชนิด 2 จำนวน 1–8 ชิ้น ใช้ค่าเยื้องแบบ signed สำหรับข้างและสูงจากแถว `+0x20/+0x40` เติมขนาดจาก descriptor และใช้บิตของที่อยู่โหลดของช่องสร้างส่วนต่างความเร็วข้างกับช่วงโค้ง |
| 2 ที่ `0x5674C` | เมื่อเข้าด้วยพารามิเตอร์ศูนย์ ลบระเบียนจากรายการ หากยังอยู่ให้ขยับแบบชนิด 0 โดยจำกัดผลหักความเร็วตามสนามที่ `0x80000` คำนวณแนวสูงจากเฟรมโค้ง เมื่อตัดถึงระดับกระทบ ลดตัวนับเด้งและย่อโค้ง เมื่อช่วงแสดงหมดให้ตั้งความสูง `0x4000` และอัปเดตตัวนับซ่อน |
| 3 ที่ `0x56836` | ปรับตำแหน่งข้างเข้าหา `W +0x12` โดยหักส่วนต่างแบบ word แล้ว `SAR 4` ต่อ tick เพิ่มอัตราขึ้นตาม delta อ่าน descriptor ซ้าย กลาง ขวาของแถวสนามตามพิกัดข้าง หาก descriptor signed ถึง 24 แล้วความสูงถึง 50 ให้เปลี่ยนเป็นชนิด 1 ทางพื้นทั่วไปจำกัดระดับตามครึ่งความสูง |
| 4 ที่ `0x568EE` | ลดระยะห่างตาม `delta × 4` ถ้าผูกกับรถให้อ่านระยะรถที่ `+0x24` แล้วหักระยะห่าง รักษาสูตรปรับค่าติดลบเดิม `((end − track) >> 6) / 14` ก่อนส่งเข้าตัววนพิกัด คำนวณแนวสูงจากระยะห่าง เมื่อเข้าด้วยระยะห่างหมดแล้วจองเพิ่มห้าช่องและสร้างเอฟเฟกต์ชนิด 6 หกชิ้นจากข้อมูลที่ `0x56ABB` |
| 5 ที่ `0x569F1` | คำนวณความสูงแบบคลื่นจากเฟส word ที่ `+0x0E` ใช้ `delta << 6` แล้วลบ `0x800` หนึ่งครั้งเมื่อถึงขอบ ลบระเบียนเมื่อพารามิเตอร์ต่างจากศูนย์ |
| 6 ที่ `0x56A56` | หักตัวนับเฟรมแบบ byte เมื่อค่าที่ได้มีบิตเครื่องหมาย ให้สลับครึ่งเฟรมและตั้งเวลาตามพารามิเตอร์ เมื่อสลับกลับครึ่งแรกเลื่อนไปคู่พิกัด signed ถัดไปและหักจำนวนเฟรม เมื่อเฟรมหมดให้ลบระเบียน มิฉะนั้นเลือก ID จากค่าฐานที่ `0x5A2F4` |

C ใช้ตัวช่วย LE เดิม `0x56B1C` จองช่อง `0x56B4A` ลบระเบียน และ `0x56B6F` วนพิกัดกับจัดลำดับ ตัวช่วยคงหมายเลขช่องที่ลูปกำลังอ่าน การเลื่อนวัตถุไปช่องถัดไปจึงอาจทำให้อัปเดตวัตถุเดิมอีกครั้ง การลบอาจเลื่อนวัตถุถัดไปมาที่ช่องเดิมแล้วข้ามวัตถุนั้นไปในรอบปัจจุบัน C คงลำดับนี้ไว้ ตรวจขอบเขตก่อนจองเพื่อรักษาสองตัวจบรายการ และเมื่อตั้ง delta เป็นศูนย์ในโพรบ ลูป C ทำศูนย์ tick ในช่วงที่คำสั่ง `LOOP` ของ LE จะวนหลังตัวนับล้น [ตัวอย่างผล DOSBox](evidence/2026-12-07-road-moving-c/moving-c-report.json) · [ผลขอบเขต C](evidence/2026-12-07-road-moving-c/moving-limits-report.json)

## บิลด์และหลักฐานทดสอบ

GCC i386 แบบ freestanding กับ GNU Binutils ต่อโค้ด 1,639 ไบต์รวม padding 2 ไบต์ที่ LE `0x19CFF2` เพิ่มหนึ่งหน้าเป็น 414 หน้าและคง fixup เดิม 4,613 จุด ดัก CALL ที่ LE `0x646B4` ของลูปฉาก จากไบต์ `e8db1effff` ที่ file `0x72AB4` เป็น `e83b891300` ที่ file `0x72CB4` ซึ่งชี้ ABI ใหม่ `0x19CFF4` ตัวเชื่อมคำนวณฐานโหลดและเรียก C ที่ `0x19D0CF` หลังคืนรีจิสเตอร์ลูปไปทางเดิมก่อนตรวจสัมผัส บิลด์ใช้งาน SHA-256 `b15409bc5806de1e91cd24ed99decdb7670514718f5219c79802a11c928166b9` [ซอร์ส C](../tools/decomp/src/dos/road_moving.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_moving_abi.S) · [สคริปต์บิลด์](../tools/decomp/tools/build_road_moving.py) · [รายละเอียดไบต์](evidence/2026-12-07-road-moving-c/release-patch.json)

- **DOSBox C และ LE ผ่าน 30 กรณีต่อฝั่ง ตรงกันครบ 246,840 ไบต์** โพรบเข้าหลังโหลด Scotland ที่ LE `0x646C3` อ่านปลายทางจาก CALL จริงของแต่ละบิลด์ ตั้งค่า delta ความยาวสนาม แถวสนาม รถเป้าหมาย และรายการตามกรณี อินพุตแต่ละรายการมีหัว 32 ไบต์กับพูล 8,192 ไบต์ เอาต์พุตมีตำแหน่ง cursor แบบหมายเลขช่อง 4 ไบต์ พูล และระเบียนขอบ 32 ไบต์ แปลงตัวชี้รถและเฟรมในระเบียนกลับเป็นพิกัด LE ก่อนเทียบ ผล SHA-256 `12c105fbc592791f9f5b8a2277bfd57eb3ab3ef7b5ffc0d12e7a7ea64ab1c793` ครอบคลุมทั้งเจ็ดชนิด ขอบสนามสองทิศ การจัดลำดับ การสร้างและลบในรายการ [โพรบ](../tools/decomp/tests/road_moving_probe.S) · [รายงาน C](evidence/2026-12-07-road-moving-c/moving-c-report.json) · [รายงาน LE](evidence/2026-12-07-road-moving-c/moving-le-report.json) · [อินพุตดิบ](evidence/2026-12-07-road-moving-c/moving.in.gz) · [ผลดิบ](evidence/2026-12-07-road-moving-c/moving.out.gz)
- **ขอบเขต C ผ่านอีก 3 กรณี** ครอบคลุมรายการเต็มขณะขอแตกชิ้นและสร้างเอฟเฟกต์ กับการอัปเดตชนิด 0 เมื่อ delta เป็นศูนย์ ทุกกรณีรักษาระเบียนจบสองช่องและไบต์ที่ขอบ [รายงานขอบเขต](evidence/2026-12-07-road-moving-c/moving-limits-report.json)
- **ขับจริงบน Scotland และทางออก** บิลด์รวมผ่านรอบ 1/4 เร่งถึง 130 กม./ชม. เบรกจนหยุด และบันทึก trace การเลี้ยว 89 ตัวอย่าง ภาพขับ 320×200 คือเฟรม 1133 ที่ 16.166 วินาทีใน `driving/road-c/dosbox/capture/video0001.avi` การทดสอบจบจากใกล้เส้นชัยได้อันดับ 8 และเวลา 566 tick ส่งข้อมูลให้ RALLY ตรงกัน 219 ไบต์และอ่าน `HISORT.EXE` ด้วย transition 6 ภาพ VGA 320×200 ก่อนเปลี่ยนฉากคือเฟรม 3519 ที่ 50.210 วินาที [รายงานขับ](evidence/2026-12-07-road-moving-c/moving-driving-report.json) · [ภาพขับ](evidence/2026-12-07-road-moving-c/scotland-driving.png) · [รายงานจบ](evidence/2026-12-07-road-moving-c/finish-report.json) · [จุดจับเฟรมจบ](evidence/2026-12-07-road-moving-c/finish-frame.json) · [ภาพจบ](evidence/2026-12-07-road-moving-c/scotland-finished.png)

- **ออกจากการแข่งขันด้วย QUIT** DOSBox ยืนยันว่า ROAD และ RALLY ได้บล็อก 219 ไบต์ตรงกันและกลับ `START.EXE` ด้วย transition 1 [รายงาน QUIT](evidence/2026-12-07-road-moving-c/quit-report.json)

โพรบรอบแรกเก็บข้อมูลทั้งฝั่ง C และ LE ได้เท่ากันแต่ไม่ผ่านเกณฑ์ของแต่ละกรณี พบว่าคำสั่ง `ADD` แบบ Intel อ่านตำแหน่งบัฟเฟอร์เป็นหน่วยความจำแทนการคำนวณที่อยู่ จึงใช้ `LEA` และแก้ค่าคาดหวังชิ้นเดียวจากค่าเยื้องจริง `−2/−5` แล้วรันซ้ำผ่านทั้งสองฝั่งกับชุดขอบเขต [หลักฐานรอบแรก](evidence/2026-12-07-road-moving-c/probe-initial-attempt.json)

## ทำซ้ำ

ใช้ชุดเกม WAV, Python 3, GCC i386, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` ใช้ X11 สำหรับการส่งปุ่มในรอบขับและทางออก แล้วรันจากรากโปรเจกต์ในไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/moving-c/recheck

python3 -B tools/decomp/tools/build_road_moving.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_moving_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-c" --implementation c
python3 -B tools/decomp/tools/check_road_moving_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-le" --implementation le
cmp "$out/exact-c/dosbox/MOVING.OUT" "$out/exact-le/dosbox/MOVING.OUT"
python3 -B tools/decomp/tools/check_road_moving_dosbox.py "$game" "$dosbox" "$handoff" "$out/limits" --limits
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --moving
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
cmp "$out/finish/ROAD.OUT" "$out/finish/RALLY.OUT"
cmp "$out/quit/ROAD.OUT" "$out/quit/RALLY.OUT"
```

ผลที่คาดคือกรณีวัตถุผ่าน 30 กรณีต่อฝั่งและผ่านขอบเขต C อีก 3 กรณี `cmp` คืนศูนย์ทุกคู่ ภาพจากการขับแสดง HUD ทำงาน รายงานจบและออกยืนยัน transition และค่าในบล็อกที่ RALLY รับ ใช้ `gzip -dc` อ่านไฟล์ดิบในหลักฐาน
