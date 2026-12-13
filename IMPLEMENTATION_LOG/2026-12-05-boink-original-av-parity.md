# 1.3.8 · ภาพและเสียง BOINK กับการส่งสนาม Scotland

> ผลบิลด์จาก C และการตรวจรอบล่าสุดอยู่ใน [บันทึก BOINK ฉบับ C](2026-12-05-boink-c-rebuild.md)

ฉบับนี้ใช้รูทีนวาดและมิกเซอร์จาก `BOINK.EXE` อ้างอิงในชุดเกมที่แพตช์ให้อ่าน WAV รูทีนคัดบล็อกสถานะ 219 ไบต์ทั้งขาเข้าและขาออกบิลด์จาก C จุดตรวจภาพ เสียง และการส่งถึง ROAD ผ่านแล้ว การแปล BOINK เป็น C ทั้งไฟล์ยังค้าง [แผนงาน](MODERN_OS_PORT_PLAN.md) · [เฟส INTRO2](2026-12-05-intro2-original-frame-parity.md)

## ตำแหน่งที่ศึกษาและแก้

| รายการ | ค่าที่ตรวจ |
| --- | --- |
| `WorldRal/GO/BOINK.EXE` อ้างอิง | SHA-256 `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` ขนาด 1,508,128 ไบต์ |
| `BOINK.EXE` ที่บิลด์ | SHA-256 `2ffba6413e2436fe1d9a56b153b833c438efaaad8f0eb0dd4f11765bcc45decf` ขนาดเท่าเดิม |
| `wrf/MUSIC/TRACK15.WAV` | SHA-256 `596090c661027a96e642860c2b4fe909b17d7e3bca4830959980dc26282e7c87` |
| PMODE/W LE object 1 | ฐานสำหรับวิเคราะห์ `0x10000` ข้อมูลเริ่มที่ file offset `0x6600` จุดเข้า object offset `0x63C` กระโดดไป `0x22159` |
| จุดแพตช์ขาเข้าและขาออก | ELF `0x338EE` และ `0x33914` ตรงกับ file offsets `0x29EEE` และ `0x29F14` ขนาดจุดละ 13 ไบต์ |
| ก่อนแพตช์ทั้งสองจุด | `B9 18 00 00 00 C1 E1 03 83 C1 1B F3 A4` |
| หลังแพตช์ทั้งสองจุด | `B9 DB 00 00 00 C1 E1 00 83 C1 00 F3 A4` |

ใช้ REA 6.10.1 กับ Ghidra 12.2 บน ELF32 ที่สร้างจาก LE และ apply fixup ด้วย `load_le` และ `write_analysis_elf` ตามขั้น 1.3 สำหรับ MZ+LE แฮช ELF อ้างอิงคือ `0dd1322c808be0ab45022b069beb787f36c6b38fda4bf111a40a9180f7747c32` และหลังแพตช์คือ `01f3e412c4682a5e6a3d84039a0fb1b1e4a1dd8b373e1978e2a3fb40de0d0867` ตารางใช้ address ใน ELF เป็นหลัก ซึ่งลบ `0x9A00` เพื่อหา file offset ของช่วงที่มีข้อมูลใน LE ผล pseudo-C ใช้หาเส้นทางเรียกและตรวจซ้ำจาก assembly เพื่อระบุรีจิสเตอร์และผลข้างเคียง [ตัวอ่าน LE](../tools/decomp/tools/le_image.py) · [ตัวสร้าง ELF](../tools/decomp/tools/audit_le_procedures.py) · [REA อ้างอิง](evidence/2026-12-05-boink-av-parity/reference.rea.json) · [REA หลังแพตช์](evidence/2026-12-05-boink-av-parity/candidate.rea.json)

| จุดตรวจ | สิ่งที่อ่านได้จากไบนารี |
| --- | --- |
| `0x338D7` และ `0x338FD` | คัด `(24 << 3) + 27` ไบต์ระหว่าง `A000:FA00` กับบัฟเฟอร์ `0x337FC` มี `PUSHA` และ `POPA` รอบการคัด |
| `0x4DC94`, `0x3B31A` | เรียกคัดสถานะขาเข้า อ่าน dword ที่ `+C7h` เข้าตัวแปร `0x3B2CC` แล้วกลับบิตเพื่อคำนวณรายการชื่อสนามจากคู่ถ้วยกับสนาม ค่า `FFFFFFFFh` จึงให้ดัชนี 0 สำหรับ Scotland |
| `0x4DD98`–`0x4DDCE` | รันตัวจัดลำดับฉาก ตรวจตัวนับที่ `0x33977` จนถึง `0x190` แล้วเรียกคัดสถานะขาออกและตั้งธงจบ |
| `0x68DF6`–`0x68E24` | ตัวจัดการ Sound Blaster IRQ7 อ่านพอร์ตตอบรับ DSP ส่ง EOI ให้ PIC เรียกมิกเซอร์ แล้วกลับด้วย `IRET` |

ตัวบิลด์คอมไพล์ C ร่วมกับ BIGI ให้กำหนด ECX จาก `8 × 24 + 27` และคัดด้วย `REP MOVSB` โดยใช้ ESI กับ EDI ที่ wrapper เดิมเตรียมไว้ แทนเฉพาะคำสั่งสี่คำสั่งภายในรูทีน `SHL ECX,0` และ `ADD ECX,0` รักษาจำนวนคำสั่งที่นาฬิกา guest นับและผลแฟล็กของการบวกก่อนคัดลอก ตัวบิลด์ตรวจไบต์อ้างอิงและปฏิเสธ LE fixup ที่ทับช่วงแพตช์ ส่วนบิลด์ BIGI หลังใช้ซอร์สร่วมให้ไบนารีเดิมทุกไบต์ SHA-256 `1836daff4b1dce02a4ae7efea6927e46f89ca850c4691844ab1bacf037f04c93` [ซอร์ส C](../tools/decomp/src/dos/scene_state_copy.c) · [ตัวบิลด์ BOINK](../tools/decomp/tools/build_boink.py) · [ตัวเชื่อมช่วงแพตช์](../tools/decomp/tools/patch_scene_copy.py) · [assembly อ้างอิง](evidence/2026-12-05-boink-av-parity/reference.asm) · [assembly หลังแพตช์](evidence/2026-12-05-boink-av-parity/candidate-copy.asm)

## การตรวจเสียงและแก้ตัวรัน

การทดลองแรกเข้า ROAD ได้และพบการอ่าน `TRACK15.WAV` แต่เก็บเสียงได้เพียง `80h` ทั้ง 44,951 ตัวอย่าง ข้อมูลการอ่าน WAV จึงพิสูจน์ได้แค่ว่าเปิดทรัพยากรและเติมบัฟเฟอร์ในเกม จาก assembly พบว่าฉากนี้รอ IRQ7 เรียกมิกเซอร์เพื่อเขียน DMA เหมือน ROAD ตัวรันเดิมส่ง IRQ7 เฉพาะ ROAD ทำให้ BOINK เล่นซ้ำบัฟเฟอร์ค่าตั้งต้น [trace ก่อนแก้](evidence/2026-12-05-boink-av-parity/before-irq7.trace) · [ตำแหน่งมิกเซอร์จากงาน WAV](2026-12-02-wav-executable-layout.md)

เปิดส่ง IRQ7 สำหรับ BOINK และใช้การพักนาฬิกาอุปกรณ์ระหว่าง guest ประมวลผลมิกเซอร์ร่วมกับ ROAD จุดคืน BOINK คือ object offset `0x58E24` และ ROAD คือ `0x88E24` เพื่อไม่ให้เวลาที่ตัวจำลองนับจากจำนวนคำสั่งในมิกเซอร์ไปเร่ง PIT และ DMA โหมด `--play` ส่งเสียงฉากผ่าน ALSA ส่วนการทดสอบเปิดทางส่งเสียงเดียวกันจาก `--step 3.8` ด้วย `WRF_BOINK_PLAYBACK=1` แล้วใช้ ALSA null ตรวจจำนวนไบต์ที่รับได้ [ตัวรันฉาก](../src/runner/protected_mode.cpp) · [การส่ง IRQ ของ Sound Blaster](../src/runner/sound_blaster.h)

## ทำซ้ำ

ใช้ Linux x86-64, libx86emu, X11 ที่เข้าถึงได้ผ่าน `DISPLAY`, ALSA, Python 3, GCC 16.2.1 และ GNU Binutils 2.47 คำสั่งนี้ใช้ ZIP ต้นทาง SHA-256 `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374` และ `prepare-world-rally.pyz` SHA-256 `a57ab9ff777cadb63e8b4316683ed501ab0d4436b28c62488681428601ed369e` เลือกโฟลเดอร์ผลลัพธ์ใหม่ที่มีพื้นที่เตรียมเกมอย่างน้อย 1.55 GB

```sh
mkdir -p build/boink
PYTHONDONTWRITEBYTECODE=1 tools/decomp/tools/run_boink_checks.sh \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip build/boink/verified
```

สคริปต์สร้าง `game/` จาก ZIP, `BOINK.EXE` ฉบับแพตช์ และ `rally` แล้วรันสองครั้งจาก RALLY ตามทางเมนูจริง เลือก Rookie นักขับเริ่มต้น และชื่อ `AAA` แล้วรอกระทั่ง ROAD เปิดสนามและถึงจุดพร้อมออกตัว สำเนาทดสอบที่สองใช้ BOINK ที่บิลด์ใหม่ ส่วนไฟล์เกมร่วมกันมาจากชุดเตรียมเดียวกัน ผลอยู่ใน `game-check/reference/` และ `game-check/candidate/` พร้อม `game-check/comparison.json` [สคริปต์ทำซ้ำ](../tools/decomp/tools/run_boink_checks.sh) · [ตัวตรวจ](../tools/decomp/tools/check_boink_game.py)

`WRF_BOINK_VIDEO` เก็บระเบียนที่เปลี่ยนทุกคาบ 17,045 tick จากนาฬิกา guest 1,193,182 Hz แต่ละระเบียนเป็น little-endian qword สามค่า ได้แก่ tick ตำแหน่งตัวอย่างเสียง และ pixel mask ตามด้วยดัชนี VGA 64,000 ไบต์และพาเลต 768 ไบต์ `WRF_BOINK_PCM` เก็บ PCM แบบ unsigned 8 บิต โมโน แล้วตัวตรวจเทียบข้อมูลทั้งสองไฟล์ทุกไบต์ `WRF_ROAD_READY_FRAME` เก็บ RGB ที่จุด `0x22AF0` ของ ROAD เพื่อเทียบสองรอบบนสภาพทดสอบเดียวกัน

## ผลที่สังเกตได้

- ภาพ VGA ตรงทั้ง 76 จุดที่มีการเปลี่ยนแปลง รวมดัชนี พาเลต pixel mask เวลา และตำแหน่งเสียงของแต่ละจุด ฉากจบที่ tick `3476653` ทั้งสองฉบับ เฟรมที่แนบมาจาก VGA 320×200 ที่ tick `3085145` เป็นจุดเปลี่ยนสุดท้ายของฉาก อ่านป้าย `1.1 SCOTLAND` ได้ก่อน BOINK คืนรหัส DOS 0 [เวลาเปลี่ยนภาพ](evidence/2026-12-05-boink-av-parity/video-timeline.csv) · [ภาพท้าย BOINK](evidence/2026-12-05-boink-av-parity/boink-scotland.png)
- ทั้งสองฉบับอ่าน `TRACK15.WAV` 178 ครั้ง รวม 710,348 ไบต์ มิกเซอร์รับ IRQ7 141 ครั้ง PCM ตรงกันทุกไบต์ทั้ง 44,951 ตัวอย่างที่ 22,222 Hz คิดเป็นประมาณ 2.02 วินาทีของช่วงส่งเสียงในฉาก ALSA null รับครบทั้งสองรอบโดยมี underrun และ dropped อย่างละ 0 การวัดเทียบไบนารีอ้างอิงหลังแพตช์ WAV บนตัวรันเดียวกัน [รายงานเปรียบเทียบ](evidence/2026-12-05-boink-av-parity/comparison.json)
- บล็อก 219 ไบต์ตรงกันตั้งแต่ INTRO2 คืนให้ RALLY ผ่าน BOINK จนถึงขาเข้า ROAD ชื่อ `aaa` อยู่ที่ `+C0h` และรหัสสนาม `FFFFFFFFh` อยู่ที่ `+C7h` ROAD อ่านรหัสนี้และเปิด `LEVEL00.MAP`, `LEVEL00.COD`, `LEVEL00.POS` และ `LEVEL00.OBJ` ครบ ภาพที่จุดพร้อมออกตัวมี RGB SHA-256 `4caf0a0e05b173b2bb7287ceade74ab973963f0528ba7511b21fc1525abfce5f` ตรงกันสองรอบบนชุดเตรียมใหม่ [trace อ้างอิง](evidence/2026-12-05-boink-av-parity/reference-handoff.trace) · [trace ฉบับแพตช์](evidence/2026-12-05-boink-av-parity/candidate-handoff.trace) · [ภาพ ROAD พร้อมออกตัว](evidence/2026-12-05-boink-av-parity/road-scotland-ready.png)
- ตรวจผลกระทบจากการใช้นาฬิกา IRQ ร่วมกันด้วย `verify_x11(..., "3.10", pcm=...)` และ `check_race_dma` ขณะขับใน Scotland ROAD รับ IRQ7 และเรียกมิกเซอร์ 1,282 ครั้ง เก็บ PCM 406,570 ตัวอย่างที่ 22,222 Hz และตรวจการกดเร่ง เลี้ยว และปล่อยคีย์ผ่าน [trace ตรวจ ROAD PCM](evidence/2026-12-05-boink-av-parity/road-pcm-regression.trace)
