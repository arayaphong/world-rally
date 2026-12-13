# 1.3.10.8 · ย้ายทางอินพุต Gravis GrIP ของ HISCORE เป็น C

11 ธันวาคม 2026 · `HISCORE.EXE`, `GRIP.GLL`, optional input driver, DPMI, far call, IRQ0 · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ตัวอ่าน SETUP](2026-12-10-hiscore-setup-c.md) · [ทางสำรอง IRQ0](2026-12-10-hiscore-irq0-fallback-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ของข้อ 1.3.10.7 | `99e47f51c4ddaa21d1d8f0c2bb075bae924a2a16c73b1ca63e43b02347d0ca41` |
| บิลด์ C ของข้อ 1.3.10.8 | `f324b2cebcadd1a47bd5b8a132d5100cf2d3edaf576a520b784e35d6ae0d35bc` |

## หลักฐานและเส้นทางใช้งาน

ชื่อไฟล์ที่ offset `0x21cb9` คือ `grip.gll` และ README ของเกมระบุ Gravis Multiport (GrIP) ค้นพาธทั้ง `WorldRal/` กับ `wrf/` และรายการสมาชิกใน ZIP ต้นทางแล้วไม่พบไฟล์ `GRIP.GLL` จึงใช้ไดรเวอร์จำลองสำหรับ DOSBox ทดสอบผ่าน loader และ ABI จริงของเกม [ซอร์สไดรเวอร์จำลอง](../tools/decomp/tests/hiscore_grip_fixture.S)

ใช้ REA 6.10.1 กับ Ghidra 12.2 ตรวจ ELF อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` พิกัดใน ELF อ้างอิงบวก `0x10000` จาก LE object 1 ส่วน ELF payload C ใช้พิกัด LE โดยตรงและมี SHA-256 `80588de903302e09b457aefdea41b4120681ad87e21b670bad5f355428df1e3d` ตรวจ assembly โดยเฉพาะอาร์กิวเมนต์ far call, ขนาด selector และเกณฑ์แกน X เพราะ pseudocode กู้ค่าเริ่มต้นของตัวแปรบางตัวคลาดเคลื่อน [หลักฐาน REA](evidence/2026-12-11-hiscore-grip/grip.rea.json.gz) · [assembly อ้างอิง](evidence/2026-12-11-hiscore-grip/reference-grip.asm) · [assembly ของ C](evidence/2026-12-11-hiscore-grip/candidate-grip.asm)

| งาน | Evidence ID |
| --- | --- |
| เปิดไดรเวอร์ LE `0x21d08` / C `0x15154e` | `ev_226d694866f2a5afe87039da5836fff64095d71ffd7808930c8f2f9fa71ea0ee`, `ev_7e311093405da4e08f838583ea5b4c2c490ad65062c9926abfb9f50b69bc85cd` |
| ปิดไดรเวอร์ LE `0x21e3d` / C `0x15171c` | `ev_0ef9db1743d97c5b0309bd106e7ce3ae40118b757e44fa4a50d9eff8544f4012`, `ev_f69b9c8020ab5790db528ccd8975c5be81d8d993c0457b458d1d5f3eeef0f023` |
| อ่านอินพุต LE `0x21e58` / C `0x151756` | `ev_8cd1772ba2906b330dd99acf0ab1fed7ae22b4d5848eb4eac830e95efbb481f2`, `ev_b23e56d10aff63e566679b73bed5db9164a972655fe8d6ac413e0517c96d4c87` |
| ตัวเชื่อม DOS/DPMI ที่ LE `0x21a0a` และ `0x21c37` | `ev_1c6d36399a8ab331d8bb392937da66281caa04b7b3b531b59ad051125706ad4f`, `ev_d388600f38aaf68965592052be361ca31d23fcc5b6424a93212af2804e10ac5e` |
| ตัวเชื่อม far call ที่ `0x14f89f` | `ev_99377dd36a1eeae30ef55f6f0536f343caaf5f6eaee2802944b5050c0d5d8803` |

- เปิด `GRIP.GLL` เมื่อไบต์ SETUP `+0x13` เป็น 1 ใช้ DOS เปิดอ่านเขียนและอ่านผ่าน handle เดียวเข้าต้น arena ที่ `0x491` ปิด handle หลังอ่าน ช่วงที่ C ส่งให้ตัวเชื่อมเท่ากับ 16 ถึง 65,535 ไบต์ ตัวเชื่อม LE ตรวจส่วนหัวและ checksum จองหน่วยความจำ DOS กับ code selector ผ่าน DPMI แล้ววาง far pointer ที่ `0x21caf` หากเปิดไฟล์ไม่ได้ให้ล้างค่า joystick ที่ SETUP `+0x14` ตามทางเดิม
- C เรียก `84A1h` เพื่อเริ่ม แล้วอ่านแผนที่อุปกรณ์ด้วย `84B0h` และเลือกพอร์ตแรกจากบิต 1–4 ถ้าไม่มีอุปกรณ์ใช้ `FFh` เป็นตัวระบุและให้การอ่าน IRQ0 คืนทันที สำหรับพอร์ตที่พบ `84B4h` คืนค่าสูงสุดของแกน กำหนดเกณฑ์ X และ Y รอบกึ่งกลางที่ `(max >> 1) ± (max >> 2)` หากไดรเวอร์ปฏิเสธการเริ่ม C ถอดตัวเชื่อม DOS ทันที
- IRQ0 ผ่านตัวเชื่อม C ไป `84A0h` เพื่อรีเฟรช `84C1h` เพื่ออ่านปุ่ม และ `84C0h` เพื่ออ่าน X/Y จากนั้นเก็บปุ่มดิบ แกน และสถานะทิศทางที่ `0x21cd0` ถึง `0x21cdc` แมปสถานะลงบิต 0 ของคีย์ตามตาราง 12 ไบต์ที่ `0x21cfc` โดยคงบิตอื่นและจำกัดคีย์ให้อยู่ในตาราง 128 ช่อง ทางออก C เรียก `84A2h` ถอด code selector และหน่วยความจำผ่านตัวเชื่อม DOS แล้วล้างสถานะทำงาน [ซอร์ส C](../tools/decomp/src/dos/hiscore_grip.c) · [ตัวเชื่อม](../tools/decomp/src/dos/hiscore_abi.S)
- CALL ที่ `0x22eac` เปลี่ยนจาก `E8 A7 EF FF FF` ไป LE `0x21e58` เป็น `E8 0E CA 12 00` ไปตัวเชื่อม C `0x14f8bf` ทางอ่าน SETUP เรียก C ที่ `0x151261` ด้วย `E8 E8 02 00 00` และทางออกเรียก C ที่ `0x1514a2` ด้วย `E8 75 02 00 00` LE fixup 1,327 รายการตรงกัน [รายงานแพตช์](evidence/2026-12-11-hiscore-grip/patch.json) · [บัญชีรูทีน](evidence/2026-12-11-hiscore-grip/procedures.csv)

## ทำซ้ำและตรวจผล DOSBox

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากโครงการที่มีชุดเกม WAV ใน `WorldRal/` และ `wrf/` ใช้ไดเรกทอรีผลลัพธ์ใหม่ สคริปต์ประกอบไดรเวอร์จำลองให้เอง [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```sh
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/grip-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

- ทดสอบการเปิดไฟล์ที่หาย การพบหลายพอร์ตและเลือกพอร์ตแรก แผนที่ไม่มีอุปกรณ์ การที่ไดรเวอร์ปฏิเสธ init และ checksum ที่ผิด โพรบตรวจสถานะ PIC การเขียนคีย์ 128 ช่องและการล้าง DPMI เมื่อปิดไดรเวอร์ ทาง init ล้มเหลวของ C คืน DPMI เร็วกว่าทางอ้างอิงจากหลักฐานสถานะ link หลังออกจากตัวอ่าน ส่วนผลคอนโซลและรหัส DOS ตรงกัน [โพรบ SETUP](../tools/decomp/tests/hiscore_setup_probe.S) · [ตัวตรวจและตัวสร้างไฟล์](../tools/decomp/tools/check_hiscore_runtime_dosbox.py) · [รายงาน DOSBox](evidence/2026-12-11-hiscore-grip/runtime-report.json)
- การรันร่วมกับ RALLY เริ่มที่ stage 12 โดยตรง ตัวจัดการ IRQ0 อ่านไดรเวอร์จำลองได้ปุ่ม `A5h` แกน X=50/Y=90 และสถานะ `04A5h` ณ เฟรม 40 ดัชนีภาพและ DAC ณ จุดนี้ตรงกับชุดอ้างอิง อินพุตจำลองทำให้ตารางเลื่อนไปถึงเฟดอัตโนมัติและ RALLY เปิด START หลังได้รับ DOS 0 ภาพจุดตรวจจับจาก framebuffer VGA 320×200 เมื่อฉากขอเฟดออกที่เฟรม 152 ใช้ `cmp` กับ `runtime/grip-scene/{reference,candidate}/PAGE6.VGA` ในไดเรกทอรีผลลัพธ์แล้วได้ภาพและ DAC ตรงกันทุกไบต์ [โพรบ IRQ0 และเฟรม](../tools/decomp/tests/hiscore_probe.S) · [ภาพก่อนเฟด](evidence/2026-12-11-hiscore-grip/before-fade.png)
- บิลด์ซ้ำได้ไฟล์ตรงกัน ผ่านชุดเริ่มเกม 28 กรณี ทางเมนูปกติ สถานะร่วม 219 ไบต์ ภาพ พาเลต เสียง PCM รวม PIT และทางสำรอง IRQ0 ตัวเชื่อม GrIP ชั้น DOS/DPMI ใช้ LE ที่ตรวจผ่านไดรเวอร์จำลอง การตรวจอุปกรณ์จริงต้องมีไดรเวอร์ผู้ผลิตและอุปกรณ์ที่ตรงกัน [ทางเมนู](evidence/2026-12-11-hiscore-grip/release-report.json) · [ภาพและสถานะ](evidence/2026-12-11-hiscore-grip/lifecycle-report.json) · [ทางสำรอง IRQ0](evidence/2026-12-11-hiscore-grip/irq0-faults-report.json) · [ผลเสียง](evidence/2026-12-11-hiscore-grip/audio-report.json)

รอบทดลองแรกใช้โค้ดจำลองแบบ 32 บิตกับ selector ที่ตัวโหลดสร้างเป็น 16 บิต ทำให้ DOSBox หยุดที่ far return แก้ fixture เป็น `.code16` กับ `data32 retf` รอบถัดมาพบว่าเกณฑ์ X ใน C ต่างจากอ้างอิง จึงแก้ให้เริ่มทั้งสองขอบจาก midpoint ตามคำสั่งเดิม การตรวจเมนูรอบแรกยังคาดว่าต้องมีประวัติ START ก่อน HISCORE และเฟรมจาก Escape แต่โพรบเริ่มที่ HISCORE โดยตรงและฉากจบด้วยเฟดอัตโนมัติ จึงแก้ตำแหน่งจับภาพและเงื่อนไขอ่านสถานะ [ผลรอบทดลอง](evidence/2026-12-11-hiscore-grip/attempts.json)
