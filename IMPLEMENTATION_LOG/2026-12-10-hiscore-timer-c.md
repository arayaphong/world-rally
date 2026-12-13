# 1.3.10 · ย้าย PIT และ IRQ0 ของ HISCORE เป็น C

10 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, PIT, IRQ0, DPMI, VGA retrace, BIOS ticks · [แผนหลัก](MODERN_OS_PORT_PLAN.md) · [งานสถานะเข้า–ออกฉาก](2026-12-10-hiscore-lifecycle-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` อ้างอิงจากชุด WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ก่อนย้ายตัวจับเวลา | `0809198ecdcd3ab3f6c15c4d558bee7b3cb24c57eb6125ed395564b9f25be48e` |
| บิลด์ C หลังย้ายตัวจับเวลา | `b4800c3cec9ef7050178f847dffe7998e07c5c74a13c9431551a57ed11b54791` |
| ELF i386 สำหรับ REA อ้างอิง | `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` |
| ELF i386 สำหรับ REA บิลด์ C | `e2a0546da0348bfacaa21f406ace9b5d6c00ea00636d292fb89c9d97da430659` |

## ทางเดินของตัวจับเวลา

ใช้ REA `batch_decompile` กับ ELF ที่แมป LE object 1 ที่ฐาน `0x10000` แล้วตรวจ assembly ของ `0x6e0`, `0x72c`, `0x757`, `0x88d` และ `0x22db1` ผลถอดโค้ดคือ `ev_8c7bf047e47c05710795480459a4fd4c50ff23bfd6bddac165ee1da51a85c33a` สำหรับอ้างอิง และ `ev_cc37d98634e19f6c3a8e7f68ff885c18ea16b52c41b8db10f19dbcd63a059dfb` สำหรับบิลด์ C พิกัดด้านล่างเป็น LE object offset [REA อ้างอิง](evidence/2026-12-10-hiscore-timer/reference.rea.json) · [REA บิลด์ C](evidence/2026-12-10-hiscore-timer/candidate.rea.json) · [assembly](evidence/2026-12-10-hiscore-timer/reference-sites.asm)

| จุดเรียก | ไบต์ก่อน → หลัง | งานใน C |
| --- | --- | --- |
| `0x22c6f` | `E8 6C DA FD FF` → `E8 46 CD 12 00` | `hiscore_timer_start` เก็บเวกเตอร์ก่อนหน้าโดยใช้ DPMI `0204h` แล้วใช้ `0205h` ติดตั้งตัวเชื่อม IRQ0 ที่ `0x14f9e1` เก็บเวกเตอร์เดิมเป็น offset 32 บิตที่ `0x1450a` และ selector 16 บิตที่ `0x1450e` |
| `0x22c7d` | `E8 0B DC FD FF` → `E8 20 CD 12 00` | `hiscore_timer_wait` รอ tick ใหม่และให้ครบขั้นต่ำจาก `0x14520` เก็บค่าที่ใช้สำหรับเฟรมที่ `0x1451c` แล้วล้างตัวนับ `0x1451a` |
| `0x22cd1` | `E8 B7 DB FD FF` → `E8 CC CC 12 00` | ลูปเฟรมเรียก `hiscore_timer_wait` ก่อน WAV poll และขั้นวาดฉาก |
| `0x22cf2` | `E8 35 DA FD FF` → `E8 93 CC 12 00` | `hiscore_timer_stop` คืนเวกเตอร์เดิมด้วย `0205h` ตั้ง PIT channel 0 กลับ mode 3 พร้อม divisor 0 ซึ่งหมายถึง 65,536 แล้วคืนสถานะ virtual interrupt |

ตั้ง PIT channel 0 เป็น mode 0 ด้วย `30h` ที่พอร์ต `43h` และเขียน divisor ไบต์ต่ำก่อนสูงที่พอร์ต `40h` เริ่มจาก `4100h` จากนั้นจับหนึ่งคาบ VGA ด้วยบิต 3 ของพอร์ต `3DAh` สูตรคาบคือผลลบของ count 16 บิตที่อ่าน ณ retrace ถัดไป ลบ margin `C0h` แล้วจึงสั่งเริ่ม count ที่ขอบท้าย retrace ก่อนเปิด IRQ0 ใน PIC mask พอร์ต `21h` บิลด์ทดลองแรกมีการรอขอบท้ายเพิ่มหนึ่งรอบก่อนเริ่มนับ พบจากการเทียบกับคำสั่งเดิม `0x799`–`0x7a7` จึงนำรอบรอส่วนเกินออกและทดสอบบิลด์ใหม่ บิลด์ทดลองมี SHA-256 `232c49f1e9c8df6d46f8f3321a2bd6d4186f2d85f8f7193ca89d0f683372e7f7` [REA บิลด์ทดลอง](evidence/2026-12-10-hiscore-timer/initial-candidate.rea.json) · [ผลทดสอบบิลด์ทดลอง](evidence/2026-12-10-hiscore-timer/initial-probe-report.json)

ทางคีย์บอร์ดใช้ `hiscore_timer_irq` ปรับคาบเพิ่ม 1 หรือลด 7 ตามสถานะ retrace รอ retrace แล้วเขียนคาบใหม่ อ่าน scan code ที่พอร์ต `60h` ให้ตัวแปลคีย์ C เดิม และเพิ่ม tick ของฉากเมื่อโหมดที่ `0x22dd4` อนุญาต ทุก IRQ สะสม divisor ที่ `0x14508` เมื่อผลบวก 16 บิตล้น ตัวเชื่อมคืนรีจิสเตอร์กับ flags และวิ่งผ่าน far jump เดิมที่ `0x22f06` ไปยังเวกเตอร์ BIOS หากผลบวกยังอยู่ในช่วง C ส่ง EOI ที่พอร์ต `20h` แล้วตัวเชื่อมออกด้วย `IRET` ทาง split retrace, joystick และไดรเวอร์อินพุตเสริมใช้ทางเดิมที่ `0x22db1` การติดตั้งเมื่อ DPMI รายงานข้อผิดพลาดใช้ทางเดิมที่ `0x6e0` การรันใน DOSBox รอบนี้ครอบคลุมคีย์บอร์ดกับ Sound Blaster Pro 2 [ซอร์ส C](../tools/decomp/src/dos/hiscore.c) · [ABI](../tools/decomp/src/dos/hiscore_abi.S) · [ไบต์แพตช์และ fixup](evidence/2026-12-10-hiscore-timer/patch.json)

## ผลตรวจใน DOSBox

โพรบ `--case timer` เก็บ DPMI vector, PIT status และตัวนับ BIOS จาก BDA ก่อนเริ่ม หลังติดตั้ง และหลังคืน IRQ0 อ้างอิงใช้ตัวจัดการ `0x22db1` ส่วนบิลด์ C ใช้ `0x14f9e1` ทั้งสองเริ่มด้วย divisor ที่สอบเทียบแล้ว 16,832, PIT status `30h`, IRQ0 เปิด ระหว่างอยู่ในฉาก BIOS เดินต่อ 279 ticks ทั้งสองฝั่ง หลังออก PIT status กลับเป็น `36h` และเวกเตอร์คืนตรงกับค่าก่อนเริ่มในแต่ละฝั่ง หน้าคะแนนเลื่อนไปหน้าสองที่เฟรมของฉาก 749 ในอ้างอิงและ 748 ในบิลด์ C ต่างกันหนึ่งเฟรมตามเกณฑ์ไม่เกินสองเฟรม ทั้งสองคืน DOS 0 แล้วกลับ START [รายงานเวกเตอร์, PIT และจังหวะ](evidence/2026-12-10-hiscore-timer/timer-report.json)

ชุดถดถอยผ่านครบ 6 กรณี รวมคีย์ลูกศร Escape และทางเลือก High Scores จากเกมที่เปิดตามปกติ รอบเมนูจริงครั้งแรกเก็บการเปิด START ฝั่งอ้างอิงได้เพียงครั้งเดียวและคำสั่ง AUTOTYPE เข้าไม่ถึง HISCORE ทดสอบ `--case release` แยกแล้วผ่านทั้งคู่ เพลง `TRACK16.WAV` ผ่านชุดเทียบ PCM และจังหวะภาพ VGA ด้วยบิลด์เดียวกัน [ผลถดถอย](evidence/2026-12-10-hiscore-timer/regression-summary.json) · [การเปิดไฟล์รอบแรก](evidence/2026-12-10-hiscore-timer/release-initial-opens.json) · [ผลเมนูรอบผ่าน](evidence/2026-12-10-hiscore-timer/release-report.json) · [ผลเสียง](evidence/2026-12-10-hiscore-timer/audio-report.json)

ข้อ 1.3.10 ยังเปิดอยู่ ตัวจัดลำดับฉากและทางตั้งค่าอุปกรณ์เสริมบางส่วนยังใช้ LE บัญชีนี้ระบุพิกัดเวกเตอร์ตัวใหม่และจุดเรียกเดิมทั้งสองจุดของ `0x88d` [บัญชีรายจุด](evidence/2026-12-10-hiscore-timer/procedures.csv) · [ผลตรวจไบนารี](evidence/2026-12-10-hiscore-timer/coverage.json)

## ทำซ้ำ

ใช้ Python 3 พร้อม Pillow, GCC/Binutils, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากชุดเกม WAV ที่เตรียมแล้ว ให้ใช้ไดเรกทอรีเอาต์พุตใหม่ สคริปต์เก็บ `TIMER.OUT` แบบ little-endian สามระเบียน ระเบียนละ 24 ไบต์ พร้อม `report.json` และภาพ ตรวจตัวจับเวลาก่อนเปลี่ยนโหมด VGA หรือส่งต่อไป START [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_dosbox.py) · [โพรบ DOS](../tools/decomp/tests/hiscore_probe.S)

```bash
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
out=build/hiscore/timer-repro
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE "$out/bin"
exe="$out/bin/HISCORE.EXE"
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/timer" --case timer
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/regression"
python3 -B tools/decomp/tools/check_hiscore_dosbox_audio.py . "$dosbox" "$exe" "$out/audio"
python3 -B tools/decomp/tools/audit_hiscore_coverage.py WorldRal/HISCORE/HISCORE.EXE \
  "$exe" "$out/bin/patch.json" "$out/coverage"
```

ภาพจุดตรวจจับจาก VGA จริง 320×200 เมื่อโพรบพบ Escape ก่อนเฟดกลับ START [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-timer/before-escape-fade.png)
