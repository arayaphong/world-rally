# 1.3.8 · บิลด์ BOINK.EXE จาก C และตรวจฉาก Scotland

ซอร์ส C ของ BOINK รับบล็อกสถานะจาก RALLY โหลดทรัพยากรเกม วาดฉาก เล่นเสียงผ่าน Sound Blaster แล้วคืนบล็อกให้ RALLY เรียก ROAD ตัวบิลด์สร้าง LE object ใหม่จากไฟล์ซอร์สและใช้ PMODE/W ส่วนโหลดร่วมจาก `SETUP.EXE` ของชุดพร้อมเล่น คำสั่ง I/O, far copy และ interrupt entry ใช้ assembly ขนาดเล็กตาม ABI ของ DOS และอุปกรณ์ [แผนงาน](MODERN_OS_PORT_PLAN.md) · [ฉบับแพตช์ที่เป็นจุดตั้งต้น](2026-12-05-boink-original-av-parity.md)

| รายการ | SHA-256 หรือค่าที่ตรวจ |
| --- | --- |
| BOINK อ้างอิงในชุดแพตช์ WAV | `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` |
| BOINK บิลด์จาก C | `9351599653a647c9b7df78ef4a3aabc1339991c522b47b9c29a4edc52545f9cf` ขนาด 1,366,995 ไบต์ |
| ส่วนโหลด PMODE/W ที่ตัวบิลด์ตรวจจาก SETUP | `553c9f390ddec2c879ea0031562ab06c471fad9002b70e87ee4f678b3a80c647` ขนาด `0x2728` |
| LE ที่สร้างใหม่ | จุดเข้า object offset `0` ข้อมูล object เริ่มที่ file offset `0x4000` มี 372 fixups และ stack แยกหนึ่ง object |
| ภาพ LE ที่แมปเป็น ELF32 เพื่ออ่านด้วย REA | `0abe1ac613bccb7c94692e04aa80008f9a45aee08427aef40fe1714801d6fc6b` ฐาน `0x10000` |

## ตำแหน่งและพฤติกรรมที่ใช้แปล

- ทางเริ่ม ELF อ้างอิง `0x32159` อ่าน `SETUP.CFG` ขนาด 68 ไบต์จากฝั่งโปรแกรม ตรวจ magic `0x0B` และถามโหมด VGA 13h จาก BIOS คัดบล็อก 219 ไบต์จาก `A000:FA00` ก่อนวาด อ่านรหัสสนามแบบ little-endian ที่ `+0xC7` และเลือกพาธทรัพยากรจากบรรทัดที่สองของ `ROOTS.DIR` เมื่อจบคัดสถานะกลับตำแหน่งเดิมแล้วคืน DOS 0 [ทางเข้า C](../tools/decomp/src/dos/boink_main.c) · [assembly อ้างอิง](evidence/2026-12-05-boink-c-rebuild/reference-startup.asm)
- ตัวเลือกถ้วยและสนามใช้ไบต์ต่ำหลังกลับบิตตาม `0x3B2D0` และ `0x3B31A` ทดสอบโหลดทรัพยากรทั้ง 16 คู่ที่เล่นได้ รูทีนวาดอ่าน RAW รถ ฉากหลังและควันจาก `wrf/GO/` และอ่านตัวอักษรจาก `FON16X16.COD` เป็นข้อมูล run ที่ตรวจขอบเขตก่อนถอด วาดชื่อที่ Y=40 เลื่อนซ้าย `4 × elapsed` จนถึง X=8 พาเลตใช้ของรถและใช้ช่วงสี 192–223 จากฉากหลัง เลื่อนช่องสีขวา 2 บิตก่อนเขียน DAC [รูทีนวาด C](../tools/decomp/src/dos/boink_video.c) · [ตัวตรวจกราฟิก](../tools/decomp/tests/check_boink_video.c)
- หลังคัด back buffer ไป VGA ที่เหตุการณ์อ้างอิง `0x4DBCF` แต่ละรอบคืนฉากหลังในตำแหน่งรถและควันก่อนหน้า รถเริ่ม X=-100 และเพิ่ม `min(4, (500-X)/48)` ต่อ elapsed หนึ่งหน่วย ตำแหน่งกระเด้งใช้ระยะ signed 16.16 กับค่าความเร่ง `0x88B8` ต่อ tick และลดความสูงครั้งละ 1/8 รอบจบเมื่อ X ถึง 400 ฉบับ C ใช้ช่วงพิกเซลทึบที่เตรียมจาก RAW เพื่อลดเวลาวาด ไม่ต้องรันโค้ดวาดที่สร้างขึ้นขณะทำงานแบบรูทีนเดิม `0x34AF4` [trace และผลแยกตามรอบวาด](evidence/2026-12-05-boink-c-rebuild/reference-timing.md)
- PIT IRQ0 ตั้งโหมด 0 ปรับคาบด้วย VGA retrace และส่งต่อ interrupt BIOS เป็นระยะเหมือนโค้ดที่ `0x109D4`, `0x10A4B` และ `0x10B81` ค่า minimum ต่อรอบมาจาก `SETUP.CFG[0x41]` แบบจำลองต้นทุนการวาดนับพื้นที่ตัดขอบ พิกเซลทึบ และเส้นทางอัปเดตของฉาก แล้วปัด `(ต้นทุน + 192)` ขึ้นเป็นคาบ VGA 17,045 tick ฉบับ C รอ PIT จริงตามจำนวนคาบนี้ จึงยังได้ลำดับภาพเดิมแม้คัดพิกเซลได้เร็วขึ้น ช่วงสุดท้ายคงเวลาระดับย่อยของหนึ่งคาบตามต้นทุนก่อนหยุดเสียง การอ่าน PIT ช่วยตั้งจุดเริ่ม DSP ที่เฟส countdown 7,106 tick สำหรับทางที่เทียบนี้ [นาฬิกา C](../tools/decomp/src/dos/boink_timer.c) · [เวลาของต้นฉบับแยกแต่ละงาน](evidence/2026-12-05-boink-c-rebuild/reference-turn-costs.csv)
- มิกเซอร์อ่าน `TRACK15.WAV` และ sample 7 จาก `EXTRA.MOD` ตามทางเสียงที่ `0x4DD06`, `0x68B76` และ `0x33BFA` ค่าคาบเอฟเฟกต์คือ `0x1AC` ที่การตั้งเสียงอ้างอิงได้ก้าว Q16 `24914` เสียงใช้ DMA1 แบบ double buffer ขนาดครึ่งละ 317 ไบต์ที่ 22,222 Hz โดยเริ่มด้วยสองครึ่งค่า `0x80` แล้วเติมทุก IRQ7 ตัวตรวจอิสระเทียบตาราง gain จาก `0x63200`, บัฟเฟอร์ก่อนผสม WAV ที่ `0x78C7A` และหลังผสมที่ `0x78CAD` ผ่านทั้ง 141 บล็อก รูทีน C เริ่มเอฟเฟกต์จากการเปลี่ยนสถานะฟิสิกส์ก่อนวาด caption เพื่อให้มิกเซอร์รับเอฟเฟกต์ในบล็อกเดียวกับต้นฉบับ [มิกเซอร์ C](../tools/decomp/src/dos/boink_audio.c) · [ตัวตรวจมิกเซอร์](../tools/decomp/tools/check_boink_mixer.py) · [ผลเทียบมิกเซอร์](evidence/2026-12-05-boink-c-rebuild/mixer-comparison.json)
- ผลบิลด์เก็บจุดสังเกต LE หลัง JMP ที่ magic `WBO1` ตัวรันใช้จุดคัด VGA เสร็จและ IRET ของ IRQ7 ที่ลิงเกอร์คำนวณให้ จุดสังเกตของบิลด์นี้มี LE offset `0x695` และ `0x179E` ตามลำดับ REA 6.10.1 และ Ghidra 12.2 อ่าน assembly จาก ELF ที่แมปแล้ว พบทางเข้า `0x10000` ถึง `boink_main` ที่ `0x1001E` รูทีนตั้ง PIT อยู่ที่ `0x1036B` รูทีนวาดรอบหนึ่งที่ `0x10E7F` และรูทีนตั้งเสียงที่ `0x1195B` [หลักฐาน REA ต้นฉบับ](evidence/2026-12-05-boink-c-rebuild/reference-timing.rea.json) · [หลักฐาน REA ฉบับบิลด์](evidence/2026-12-05-boink-c-rebuild/rebuilt.rea.json) · [ตัวบิลด์](../tools/decomp/tools/build_boink_c.py)

## ทำซ้ำ

ใช้ ZIP แฮช `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374` กับ `prepare-world-rally.pyz` แฮช `a57ab9ff777cadb63e8b4316683ed501ab0d4436b28c62488681428601ed369e` ต้องมี Python 3, GCC i386 freestanding, GNU Binutils, libx86emu, ALSA และ X11 ผ่าน `DISPLAY` รอบนี้ใช้ GCC 16.2.1, Binutils 2.47 และ DOSBox Staging 0.83.1 (8888e)

```sh
mkdir -p build/boink/rebuild
tools/decomp/tools/run_boink_c_checks.sh \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/rebuild/verified-c
```

ระบุโฟลเดอร์ผลลัพธ์ใหม่ทุกครั้ง สคริปต์สร้าง `game/`, `BOINK.EXE` และ `rally` รวมรายงานและผลจับภาพเสียงแยกเป็น `dosbox-check/` และ `game-check/` ตัวตรวจ DOSBox เรียก BOINK ด้วย DOS EXEC จากโปรแกรมแม่ทดสอบที่ตั้ง VGA และสถานะเดียวกับเส้นทางเมนู ตรวจรหัสคืน บล็อกสถานะ และเฟรม 320×200 หลังลูกคืนการควบคุม พร้อมจับเสียงหลังตัวกรอง SDL เป็นข้อมูลวินิจฉัย ตัวตรวจ `rally` เริ่มจาก RALLY และกดเมนูจริงจนเข้า ROAD ใช้ ALSA null รับ PCM และเทียบไฟล์ DMA ทุกไบต์ การเทียบภาพอ้างเหตุการณ์คัดเฟรมเสร็จ จึงรวมเฟรมซ้ำที่ VGA แสดงด้วย ใช้ขีด 1 มิลลิวินาทีสำหรับการเหลื่อมตำแหน่งตัวอย่างเสียงของเฟรมตรงกัน [ตัวตรวจ DOSBox](../tools/decomp/tools/check_boink_c_dosbox.py) · [ตัวตรวจเกม](../tools/decomp/tools/check_boink_game.py)

```sh
cc -std=c17 -O2 -Wall -Wextra -Werror -I tools/decomp/src/dos \
  tools/decomp/tests/check_boink_video.c src/shared/indexed_media.c \
  -o build/boink/rebuild/check-video
build/boink/rebuild/check-video build/boink/rebuild/verified-c/game/wrf \
  IMPLEMENTATION_LOG/evidence/2026-12-05-boink-c-rebuild/reference-timing.trace
python3 -B tools/decomp/tools/check_boink_mixer.py \
  build/boink/rebuild/verified-c/game build/boink/rebuild/reference-mixer-check
```

## การทดลองและการแก้ไข

- บิลด์รอบแรกพบ relocation ของ GCC ในลูปคัดสถานะรวมค่าที่อยู่ VGA กับ symbol ของบัฟเฟอร์จนเกิด offset ติดลบ ตัวผูก LE ปฏิเสธ span ดังกล่าว ใช้ตัวเชื่อม `REP MOVSB` ที่ส่งพิกัดทั้งสองผ่านรีจิสเตอร์แยกกัน
- รอบ DOSBox แรกได้รหัสคืน 0 แต่เฟรมผิดและมี invalid reads ตอนมิกซ์ รอบตัวรันพบ ES จาก BIOS/DOS ยังชี้คนละ selector เมื่อรัน `REP STOS` ตั้ง DS/ES แบนให้ C และรักษา ES รอบ BIOS รวมกับการ save/restore และโหลด data selector ของโปรแกรมอย่างชัดเจนใน IRQ0/IRQ7 รอบหลังผ่าน DOSBox โดยไม่มี invalid memory access
- ฉบับก่อนชดเชยต้นทุนวาดเดิมจับการเปลี่ยนภาพได้ 65 จุดและ DMA 44,903 ตัวอย่าง เอฟเฟกต์กระแทกครั้งที่สองมาเร็วหนึ่งบล็อกและครั้งที่สี่ช้าหนึ่งบล็อก รอบที่ใช้ต้นทุนเดิมแต่ยังวนทีละพิกเซลทำ VA blit ได้ 89 ครั้งจากเป้าหมาย 92 ครั้ง [ผลวิเคราะห์เสียงฉบับทดลอง](evidence/2026-12-05-boink-c-rebuild/mixer-prototype-timing.json)
- หลังบีบช่วงพิกเซลทึบได้ VGA ตรงทั้ง 92 ครั้ง แต่จังหวะเริ่มเอฟเฟกต์รอบสามข้ามขอบ DMA และ PCM ยาวเกิน แก้ให้ทริกเกอร์เอฟเฟกต์ตามฟิสิกส์ก่อนวาดชื่อสนาม รักษาเวลาของรอบท้ายที่ไม่ต้องวาดจริง และปรับจุดเริ่ม DMA ในคาบ PIT รอบก่อนปรับเฟสสุดท้ายให้ PCM ตรงทุกตัวอย่างในช่วงอ้างอิงแต่เล่นเกิน 12 ตัวอย่าง

ผลตรวจรับครอบคลุมเสียง Sound Blaster Pro 8 บิตกับเอฟเฟกต์ MOD และ WAV ของชุดพร้อมเล่น ทางเลือกการ์ดเสียงแบบอื่นและการเล่นดนตรีจากตัวติดตาม MOD ยังมีขอบเขตการรองรับต่างจากโปรแกรมอ้างอิง

## ผลตรวจเส้นทาง Scotland

ผลด้านล่างเป็นของบิลด์รอบแรก ผลตรวจทางเลือกเสียง ทางผิดพลาด และบัญชีทางเรียกของบิลด์ต่อมาอยู่ในบันทึกตรวจรับ [ผลตรวจ DOSBox](2026-12-05-boink-dosbox-validation.md) · [บัญชีความครอบคลุม BOINK](2026-12-05-boink-coverage-review.md)

- บิลด์จาก ZIP ใหม่ รัน DOSBox ทั้งตัวอ้างอิงและฉบับ C ผ่าน DOS EXEC ทั้งคู่คืน 0 และรักษาสถานะครบ 219 ไบต์ เฟรมท้ายก่อนส่งต่อมีค่า RGB SHA-256 `940ac9afb543b6fbaf7875e5336675fcd07cd4c8c739250dfbefbb575b11e6ff` เหมือนกัน DOSBox จับเสียงได้ทั้งสองรอบ ช่วงที่ SDL ส่งสัญญาณผ่านเกณฑ์ตรวจในรอบนี้ยาวประมาณ 2.13 วินาทีสำหรับฉบับอ้างอิง และ 2.07 วินาทีสำหรับฉบับ C [ผล DOSBox](evidence/2026-12-05-boink-c-rebuild/dosbox.json)
- ในตัวรันที่วัดจาก VGA และ DMA โดยตรง ภาพทั้ง 92 เฟรมที่คัดขึ้นจอตรงกันครบทุกไบต์ทั้งดัชนีสี พาเลต และ pixel mask PCM ทั้ง 44,951 ตัวอย่างที่ 22,222 Hz ตรงทุกไบต์ และ ALSA null รับครบโดยไม่มีตัวอย่างตก ตำแหน่งเสียงเมื่อคัดเฟรมเสร็จเหลื่อมสูงสุด 11 ตัวอย่าง หรือประมาณ 0.50 มิลลิวินาที บันทึกนี้ใช้จุดแสดงผลหลังคัดเฟรมเสร็จ การเริ่มอ่านไฟล์และช่วงเขียน DAC ก่อนเฟรมแรกใช้เวลาต่างกัน [ผลเกม](evidence/2026-12-05-boink-c-rebuild/comparison.json) · [เวลาและแฮชทั้ง 92 เฟรม](evidence/2026-12-05-boink-c-rebuild/completed-blits.csv) · [ผลกราฟิกบนโฮสต์](evidence/2026-12-05-boink-c-rebuild/renderer-check.txt)
- จากเมนูจริง เลือก Rookie นักขับเริ่มต้นและชื่อ AAA บล็อกที่ INTRO2 ส่งถึง BOINK และที่ ROAD รับตรงกันทั้ง 219 ไบต์ ค่า `FFFFFFFFh` ทำให้ ROAD เปิด `LEVEL00.MAP`, `LEVEL00.COD`, `LEVEL00.POS` และ `LEVEL00.OBJ` เฟรมพร้อมออกตัวของ ROAD ตรงทั้งสองรอบ ได้ RGB FNV-1a `8088069a` [trace อ้างอิง](evidence/2026-12-05-boink-c-rebuild/reference-handoff.trace) · [trace ฉบับ C](evidence/2026-12-05-boink-c-rebuild/candidate-handoff.trace) · [เฟรม ROAD](evidence/2026-12-05-boink-c-rebuild/scotland-ready.png)
- เฟรมแนบของ BOINK ดึงจาก VGA 320×200 ของฉบับ C ที่ tick `3272640` เป็นจุดเปลี่ยนภาพสุดท้ายที่ตัวจับคาบ VGA บันทึกไว้ก่อนจบฉาก [ภาพ 1.1 SCOTLAND](evidence/2026-12-05-boink-c-rebuild/boink-final.png)
