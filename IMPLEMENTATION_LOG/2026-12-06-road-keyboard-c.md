# ย้ายตัวอ่านคีย์ของ ROAD.EXE เป็น C

6 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, keyboard, scan code, steering, LE object 1, DOSBox

ย้ายส่วนอ่านคีย์ของรถผู้เล่นในลูปอัปเดตรถมาเป็น C แล้วผูกกับ `ROAD.EXE` รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` เป้าหมายคือให้บิลด์จับคีย์จากเกมจริงและให้ลูปแข่งใช้ผล C เพื่อเร่ง เบรก และเลี้ยวใน Scotland [สัญญาขาเข้าของสนาม](2026-12-06-road-c-entry.md) · [แผนผังลูป](2026-12-06-road-loop-call-count.md)

## พิกัดและสัญญาของรูทีน

อ่านคำสั่งด้วย GNU objdump 2.47 จากพิกัดใน MZ+LE ตามผังเพจของโปรเจกต์ การเปิด MZ+LE แฮชเดียวกันตรง ๆ ด้วย REA/Ghidra เคยได้ `unsupported LE executable in MZ image` จึงใช้ผล `objdump` เป็นหลักฐานสถิติกับ DOSBox สำหรับพฤติกรรมขณะรัน [ผล REA เดิม](evidence/2026-12-05-modern-os-port-1-3-coverage/road-le-open.json) · [คำสั่งต้นทาง](evidence/2026-12-06-road-keyboard-c/keyboard-sites.asm)

| ตำแหน่ง | พฤติกรรม |
| --- | --- |
| LE object 1 `0x500FA` / file `0x5DEFA` | โหลด flags จากรถที่ `ESI+0xCC` เคลียร์ 4 บิตบน และตรวจบิต 0 กับบิต 1 เพื่อเลือกแขนงอ่านคีย์ |
| LE object 1 `0x50113` / file `0x5DF13` | ย้ายการตัดสิน `JNC` ครั้งที่สองไปที่ตัวเชื่อม แขนงที่เข้าเงื่อนไขเรียก C โดยใช้ตำแหน่งโหลด LE จริงเพื่อเข้าถึงตารางและค่าที่ตั้งไว้ |
| LE object 1 `0x50119`–`0x501B0` / file `0x5DF19`–`0x5DFB0` | บล็อกอ่านคีย์เดิม ใช้ 6 scan code จาก object offset `0x52914` เป็นดัชนีในตารางคีย์ที่ `0x5E3` แยกบิตเร่ง `0x20000000` เบรก `0x10000000` ซ้าย `0x80000000` และขวา `0x40000000` |
| LE object 1 `0x501B1` / file `0x5DFB1` | รับ flags กลับใน `EAX` และเก็บที่รถก่อนเรียกชุดอัปเดตเดิม ตัวเชื่อมคืน steering masks ใน `ECX` และ `EDX` และ scan code ตัวสุดท้ายใน `EBX` ให้ตรงกับทางเดิม |

โค้ด C รับ flags, scan code 6 ค่า, ตารางคีย์จาก IRQ, ตัวบอกทิศที่ `ESI+0x11A` และตัวล็อกการกดคีย์ที่ object offset `0x59550` ถ้าตัวบอกทิศแบบ signed มากกว่า 0 ให้สลับบิตซ้ายกับขวา คีย์ช่องที่ห้าตั้งบิต `0x08000000` เมื่อค่า word ที่ `0x59550` เป็นศูนย์ และช่องที่หกตั้งบิต `0x00010000` การทดสอบครั้งนี้ใช้ค่าคีย์ปกติใน `SETUP.CFG` และครอบคลุมคีย์ขับรถสี่ช่องแรก เงื่อนไขกลับทิศและคีย์สองช่องท้ายอ้างจากคำสั่งใน LE [ซอร์ส C](../tools/decomp/src/dos/road_keyboard.c) · [ตัวเชื่อม i386](../tools/decomp/src/dos/road_keyboard_abi.S)

## บิลด์ DOS EXE

ใช้ GCC แบบ freestanding i386 32 บิต แล้วลิงก์เฉพาะโค้ดใหม่เป็น payload ขนาด 238 ไบต์ลงหน้า LE สุดท้ายที่ file `0x1A7B20` ตัวเชื่อมเริ่มที่ object offset `0x199D20` และฟังก์ชัน C ที่ `0x199D71` ตัวบิลด์อ่านและตรวจ LE fixup ก่อนเปลี่ยนคำสั่ง `0F 83 98 00 00 00` เป็น `E9 08 9C 14 00 90` ที่ `0x5DF13` ขนาด object 1 ที่ `0x2DBC` เปลี่ยนจาก `20 9D 19 00` เป็น `0E 9E 19 00` และขนาดหน้าสุดท้ายที่ `0x2D24` จาก `20 0D 00 00` เป็น `0E 0E 00 00` ไบนารีที่ได้เป็น MZ+LE และมี SHA-256 `6e598c154a05195b2176cb604b50285dad0fccf6341c32ed2caf57b495a74f02` [ตัวบิลด์](../tools/decomp/tools/build_road_keyboard.py) · [แพตช์พร้อมไบต์ก่อนและหลัง](evidence/2026-12-06-road-keyboard-c/road-c-patch.json) · [คำสั่งที่คอมไพล์จาก C และตัวเชื่อม](evidence/2026-12-06-road-keyboard-c/road-c-payload.asm)

## ผลทดสอบ Scotland

DOSBox Staging `0.83.1 (8888e)` เรียก `ROAD.EXE` ด้วย DOS EXEC และบล็อก Scotland 219 ไบต์ที่จับไว้จากการส่งต่อเดิม จากนั้นกดคีย์อัตโนมัติหลังอ่าน `TRACK05.WAV` ทั้งบิลด์ใช้งานและบิลด์มีโพรบโหลด `LEVEL00.MAP` ข้ามเส้นออกตัวเข้ารอบ 1/4 และแสดงมาตรวัด 0 → 130 → 0 กม./ชม. ช่วงจอด เร่ง และเบรก ตามลำดับ ตัวทดสอบยืนยันแฮชของ `ROAD.EXE` ที่ DOSBox โหลดและไม่พบ illegal read หรือ write [รายงานทดสอบทั้งสองบิลด์](evidence/2026-12-06-road-keyboard-c/keyboard-report.json)

บิลด์มีโพรบเก็บ flags ที่ฟังก์ชัน C คืนก่อนอัปเดตรถ และอ่านตำแหน่งกับความเร็วหลังอัปเดตรถของ tick เดียวกัน ที่ file offset `0x5DFD6` เปลี่ยน `81 C6 48 01 00 00` เป็น `E8 39 9C 14 00 90` แล้วทำ `ADD ESI, 0x148` ที่ปลายโพรบ ระเบียน `ROADKEY.BIN` เป็น little-endian ขนาด 28 ไบต์ต่อแถวตามรูปแบบ `IIiiIIHh` มี scene tick, mask, ความเร็วดิบที่ `ESI+0x2C`, ตำแหน่งด้านข้างส่วน signed ที่ `+0x44` กับเศษที่ `+0x48`, ตำแหน่งตามทางที่ `+0x24`, รอบที่ `+0xA2` และตัวบอกทิศที่ `+0x11A` โพรบเก็บเมื่อ mask เปลี่ยนหรือทุก 8 scene tick เฉพาะรถผู้เล่น [ซอร์สโพรบ](../tools/decomp/tests/road_keyboard_observer.S) · [ไบต์แพตช์ของบิลด์วัดผล](evidence/2026-12-06-road-keyboard-c/road-c-observed-patch.json) · [ข้อมูลดิบ 94 ระเบียน](evidence/2026-12-06-road-keyboard-c/roadkey-motion.bin)

| คีย์ | บิตที่ C คืน | การตอบสนองที่วัดได้ |
| --- | --- | --- |
| ขึ้น | `0x20000000` | รถเริ่มจากความเร็ว 0 และเร่งจน HUD แสดง 130 กม./ชม. ในรอบแรก |
| ขึ้นพร้อมซ้าย | `0xA0000000` | ตำแหน่งด้านข้างเปลี่ยน −10.32 หน่วยของสนามระหว่างกด |
| ขึ้นพร้อมขวา | `0x60000000` | ตำแหน่งด้านข้างเปลี่ยน +2.45 หน่วยของสนามระหว่างกด |
| ลง | `0x10000000` | ความเร็วดิบลดต่อเนื่องจาก 455,382 จนเป็น 0 และบิตเบรกหายเมื่อปล่อยปุ่ม |

เฟรม VGA 320×200 มาจาก `build/road/phase-1-3-9/keyboard/verify/road-c/dosbox/capture/video0001.avi` ของบิลด์ใช้งาน เลขเฟรมนับจากศูนย์ จุดเร่งคือเฟรม 1132 ที่ 16.152 วินาทีของ AVI และจุดเบรกคือเฟรม 1276 ที่ 18.206 วินาที ส่วนเฟรม 881 และ 983 อยู่ในช่วงกดซ้ายและขวาตามลำดับ [เร่ง](evidence/2026-12-06-road-keyboard-c/accelerate.png) · [เบรก](evidence/2026-12-06-road-keyboard-c/brake.png) · [ซ้าย](evidence/2026-12-06-road-keyboard-c/left.png) · [ขวา](evidence/2026-12-06-road-keyboard-c/right.png)

รอบหาจังหวะแรกกดเลี้ยวหลังความเร็วขึ้นแล้ว ผล C มีบิตขวาแต่ตำแหน่งยังไหลไปซ้ายตลอดหน้าต่างคีย์ จึงยังใช้รอบนั้นยืนยันการเลี้ยวขวาไม่ได้ ย้ายจังหวะเลี้ยวเข้าใกล้จุดเริ่มและเว้นช่วงเปลี่ยนปุ่มตามสคริปต์ รอบตรวจเบื้องต้นด้วยจังหวะใหม่วัดได้ −21.18 หน่วยทางซ้ายและ +36.26 หน่วยทางขวา ระยะเคลื่อนต่างกันระหว่างรอบจึงตรวจเครื่องหมายของการขยับพร้อมบิตที่คืนแทนการบังคับให้ขนาดเท่ากัน [คีย์รอบแรก](evidence/2026-12-06-road-keyboard-c/late-turn-capture.json) · [ข้อมูลรอบแรก](evidence/2026-12-06-road-keyboard-c/late-turn-motion.bin) · [คีย์รอบจังหวะใหม่](evidence/2026-12-06-road-keyboard-c/early-turn-capture.json) · [ข้อมูลรอบจังหวะใหม่](evidence/2026-12-06-road-keyboard-c/early-turn-motion.bin)

## ทำซ้ำ

ใช้ Python 3 พร้อม Pillow, GNU GCC และ Binutils, FFmpeg, X11 และ DOSBox Staging ให้ระบุโฟลเดอร์ผลลัพธ์ใหม่ คำสั่งแรกบิลด์ `ROAD.EXE` สำหรับใช้งาน คำสั่งถัดไปบิลด์ทั้งสองรุ่นและรัน DOSBox โดยส่งคีย์ตามชุดเดียวกัน

```sh
python3 tools/decomp/tools/build_road_keyboard.py \
  build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE \
  build/road/phase-1-3-9/keyboard/build-again
python3 tools/decomp/tools/check_road_keyboard_dosbox.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json \
  build/road/phase-1-3-9/keyboard/recheck
```

ผลที่คาดคือ `keyboard-report.json` มีผลของ `road-c` และ `road-c-observed` ทั้งคู่ พร้อม `capture.json`, ไฟล์ AVI, ภาพ 320×200 และบล็อกตัวอย่างการเคลื่อนที่ในรุ่นโพรบ สคริปต์คืนสถานะล้มเหลวถ้าโหลดไบนารีผิดตัว ค่า HUD มีผลไม่สัมพันธ์กับการเร่งและเบรก หรือตัวอย่างการเลี้ยวขยับผิดทิศ
