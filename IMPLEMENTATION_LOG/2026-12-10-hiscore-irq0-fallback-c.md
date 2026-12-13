# 1.3.10.7 · ย้ายทางสำรอง PIT/IRQ0 ของ HISCORE เป็น C

10 ธันวาคม 2026 · `HISCORE.EXE`, DPMI `0204h/0205h`, IRQ0, PIT channel 0 · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ตัวจับเวลาเดิมและบิลด์ C](2026-12-10-hiscore-timer-c.md) · [การวัด VGA retrace](2026-12-10-hiscore-retrace-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ของข้อ 1.3.10.6 | `d50d8593f4b8419dba24ddb0245c12b6532dc69789a26bb1857236c04ccc110f` |
| บิลด์ C ของข้อ 1.3.10.7 | `99e47f51c4ddaa21d1d8f0c2bb075bae924a2a16c73b1ca63e43b02347d0ca41` |

## หลักฐานและการเปลี่ยนทางเรียก

ใช้ REA 6.10.1 กับ Ghidra 12.2 ตรวจ ELF อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` พิกัดอ้างอิงใน ELF บวก `0x10000` จาก LE object 1 และตรวจ ELF payload C SHA-256 `24b039e42a5195b1650e6b869abfc07b8bceebaf0a3ee4d4a517952dd64d9068` ด้วยพิกัดของ LE โดยตรง ผล decompile ของ C กู้พารามิเตอร์ภายในและผลขากลับจาก DPMI ได้บางส่วน จึงตรวจ assembly ของการเรียก เก็บเวกเตอร์ และเทียบ carry ใน DOSBox ประกอบ [หลักฐาน REA](evidence/2026-12-10-hiscore-irq0-fallback/irq0-fallback.rea.json.gz) · [assembly อ้างอิง](evidence/2026-12-10-hiscore-irq0-fallback/reference-sites.asm) · [assembly ของบิลด์ C](evidence/2026-12-10-hiscore-irq0-fallback/candidate-irq0.asm)

| รูทีน | Evidence ID |
| --- | --- |
| LE `0x6e0` ตั้ง IRQ0 และ PIT | `ev_17113df7bd1f437e20e182861e38a9ed08c6b5347484f60927aefd109980366e` |
| LE `0x72c` คืน IRQ0 และ PIT | `ev_dd0e05724937079519a860ed2e85bc94b58cb7ace5cb1da2ea99628fc6b4550f` |
| LE `0x5d8` / `0x5ea` เรียก DPMI | `ev_5b4a641bf3ac1f05d2120e00d11f90f6dfc12274c178de60a3390d16ce0a58c7`, `ev_a5555a4504c1bb7f34e1e435abb5613a46cd4ed92894a08be60e3fa9edf8ffa2` |
| C `0x1507cb` เริ่มตัวจับเวลาและลองซ้ำ | `ev_757e8d610a21613196a6ac56a2671b3ca9d65dfbeaeacce85289633434e2aa36` |
| C `0x14f9e1` ติดตั้งเวกเตอร์และเก็บค่าเดิม | `ev_15b51feaa9fa43e9126629fa7727f7a977816cd4f6d586e8d5bde4e2b90cee33` |
| C `0x14f9bd` เรียก DPMI และอ่าน carry | `ev_8fbc47095d5a21296c7072ead42d82114261aeb1ff707039eb5faa4946d112de` |

- ทางสำรองของบิลด์ 1.3.10.6 เรียก LE `0x6e0` ซึ่งสั่ง DPMI อ่านเวกเตอร์ protected-mode 8 ด้วย `0204h` และติดตั้งตัวจัดการ `0x22db1` ด้วย `0205h` แล้วปรับ PIT ที่พอร์ต `43h` และ `40h` พร้อมเปิด IRQ0 ใน PIC ที่พอร์ต `21h` คำสั่งเดิมเดินต่อหลังทั้งสองบริการโดยไม่มีทางแยกเมื่อ carry ถูกตั้ง จึงมีความเสี่ยงที่จะเข้าลูปรอ tick โดยไม่ได้ติดตั้งตัวจัดการ
- C ปิด virtual interrupts ระหว่างติดตั้ง เริ่มจากตัวจัดการ C แล้วลองอีกครั้งด้วยพิกัด LE `0x22db1` เมื่อการอ่านเวกเตอร์หรือการติดตั้งรอบแรกคืน carry เก็บ offset และ selector เดิมที่ `0x1450a` และ `0x1450e` หลังติดตั้งสำเร็จเท่านั้น จากนั้นจึงตั้ง PIT mode 0 วัดคาบ และเปิด IRQ0 เมื่อจบฉาก คืนเวกเตอร์และตั้ง PIT mode 3 ตามเดิม
- เมื่อทั้งสองครั้งล้มเหลว ฟังก์ชันคืนสถานะ virtual interrupts ก่อนกลับ โค้ดฉากหยุด WAV ที่เริ่มไว้ คืนข้อมูลร่วมลง VGA และจบผ่านทางออก DOS เดิมด้วยรหัส 10 พร้อมข้อความ `HISCORE: unable to install IRQ0 timer.` เลือกใช้รหัส 10 เพราะตารางข้อความเดิมของ HISCORE สำรองตำแหน่งนี้ไว้เป็น `no error` ทางออกนี้ข้ามเฟดเสียงซึ่งต้องรอจังหวะภาพ [ซอร์สตัวจับเวลา](../tools/decomp/src/dos/hiscore.c) · [ซอร์สฉาก](../tools/decomp/src/dos/hiscore_scene.c) · [ทางออก DOS](../tools/decomp/src/dos/hiscore_runtime.c)
- จุดเรียกสำรองเดิม `0x150e73 E8 13 EA FF FF` ใน payload ไปตัวเชื่อม `0x14f88b` บิลด์ใหม่เรียก `hiscore_timer_start` ที่ `0x150f18 E8 AE F8 FF FF` ซึ่งลองติดตั้งภายในฟังก์ชัน ทางเข้าตัวจัดลำดับที่ `0x22bc2` ยังใช้ `E9 59 CC 12 00` และ LE fixup เท่ากัน 1,327 รายการ บิลด์ทดลองแรก SHA-256 `baac0e5154f34e83ba633accb7912e25e56beaba355f6adada7e103a3496c883` มีทางเรียกตัวหยุดเพลงปกติเพิ่มอีกจุด จึงใช้คำสั่งหยุด WAV โดยตรงในทางล้มเหลวก่อนตรวจรับ [จุดเรียกใน payload](evidence/2026-12-10-hiscore-irq0-fallback/payload-call-sites.asm) · [รายงานแพตช์](evidence/2026-12-10-hiscore-irq0-fallback/patch.json) · [บัญชีรูทีน](evidence/2026-12-10-hiscore-irq0-fallback/procedures.csv)

## ทำซ้ำและตรวจผล DOSBox

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากโครงการที่มี `WorldRal/` และ `wrf/` จากชุดเกม WAV เลือกไดเรกทอรีเอาต์พุตใหม่ [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```sh
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/irq0-fallback-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

โพรบแพตช์เฉพาะ EXE ทดสอบที่ `0x14f9d0` จาก `CD 31 0F 93 C0` เป็น CALL ไปตัวจำลอง โดยตั้ง carry เมื่อเจอหมายเลขบริการที่กำหนดตามจำนวนครั้งที่กำหนด การเรียกครั้งอื่นผ่านไปยัง DOSBox แล้วแปลง carry เหมือนเดิม `TIMER.OUT` บันทึกเวกเตอร์ PIT mode, IRQ0 mask, virtual interrupts, BIOS tick และจำนวนครั้งที่ปฏิเสธ [โพรบ DOS](../tools/decomp/tests/hiscore_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_dosbox.py) · [ผลทั้งสี่กรณี](evidence/2026-12-10-hiscore-irq0-fallback/irq0-faults-report.json)

| กรณีจำลอง | ผลตรวจ |
| --- | --- |
| ปฏิเสธ `0204h` หนึ่งครั้ง | ลองอ่านเวกเตอร์อีกครั้ง ติดตั้ง `0x22db1` เลื่อนหน้าโดยใช้ tick และคืน DOS 0 ให้ START |
| ปฏิเสธ `0205h` หนึ่งครั้ง | การเรียกสามครั้งคือปฏิเสธ ติดตั้งทางสำรอง และคืนเวกเตอร์ เลื่อนหน้าคะแนนแล้ว Escape กลับ START |
| ปฏิเสธ `0204h` ทั้งสองครั้ง | เวกเตอร์และสถานะ PIT/PIC ตรงกับก่อนลอง สถานะ virtual interrupts คืนค่าเดิม แล้วคืน DOS 10 |
| ปฏิเสธ `0205h` ทั้งสองครั้ง | เวกเตอร์และสถานะ PIT/PIC ตรงกับก่อนลอง สถานะ virtual interrupts คืนค่าเดิม แล้วคืน DOS 10 |

สองกรณีที่ลองสำเร็จตรวจว่า IRQ0 เดิมกลับมา PIT เปลี่ยนจาก mode 3 เป็น mode 0 ระหว่างเล่นแล้วคืน mode 3 และนาฬิกา BIOS เดิน ชุดตรวจปกติยืนยันการเลื่อนหน้า ภาพ พาเลต ข้อมูลส่งต่อ 219 ไบต์ เสียง และการสร้างไฟล์คะแนน การจำลองจำกัดที่การปฏิเสธตอนติดตั้ง IRQ0 บนทางคีย์บอร์ด ภาพจุดตรวจจับจาก framebuffer 320×200 เมื่อพบ Escape ในกรณี `install-retry` [ผลเริ่มเกม](evidence/2026-12-10-hiscore-irq0-fallback/runtime-report.json) · [ผลเมนู](evidence/2026-12-10-hiscore-irq0-fallback/release-report.json) · [ผลตัวจับเวลาปกติ](evidence/2026-12-10-hiscore-irq0-fallback/timer-report.json) · [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-irq0-fallback/before-escape-fade.png) · [ผลเสียง](evidence/2026-12-10-hiscore-irq0-fallback/audio-report.json)

ตรวจตัวจับเส้นทางออกก่อนเริ่มฉากซ้ำด้วย `check_hiscore_dosbox.py . DOSBOX CANDIDATE OUTPUT --asset-errors` โดยใช้พาธ DOSBox และ `bin/HISCORE.EXE` จากคำสั่งด้านบน กรณีทรัพยากรหาย ไฟล์สั้น และไฟล์ยาวเกินคืน DOS 2 พร้อมชื่อไฟล์ [ผลตรวจไฟล์ทรัพยากรผิดปกติ](evidence/2026-12-10-hiscore-irq0-fallback/asset-errors-report.json)
