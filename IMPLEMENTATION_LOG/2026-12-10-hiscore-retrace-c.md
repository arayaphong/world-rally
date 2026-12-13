# 1.3.10.6 · ย้ายการวัดและตั้งจังหวะ VGA retrace ของ HISCORE เป็น C

10 ธันวาคม 2026 · `HISCORE.EXE`, VGA retrace, split retrace, PIT channel 0, PIC · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [การตรวจโหมด VGA](2026-12-10-hiscore-vga-mode-c.md) · [PIT และ IRQ0](2026-12-10-hiscore-timer-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ของข้อ 1.3.10.5 | `438a042e29e2412db4e3e73b71221516edd2eafc27905c708f14b2143094cdf6` |
| บิลด์ C ของข้อ 1.3.10.6 | `d50d8593f4b8419dba24ddb0245c12b6532dc69789a26bb1857236c04ccc110f` |

## พฤติกรรมและตำแหน่งในไบนารี

REA 6.10.1 กับ Ghidra 12.2 ตรวจ ELF อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` พิกัดอ้างอิงใน ELF บวก `0x10000` จาก LE object 1 ส่วน ELF payload ที่บิลด์จาก C ใช้พิกัด LE โดยตรงและมี SHA-256 `bf0c259b1f57fb101f0587b86c8759c425be2a09dcb7233a16e78380413ea1c0` Ghidra มองขอบเขตบางส่วนหลังลูปพอร์ตในตัววัด C ว่าเข้าไม่ถึง จึงตรวจคำสั่งจริงผ่าน `objdump` และยืนยันด้วย DOSBox [หลักฐาน REA](evidence/2026-12-10-hiscore-retrace/retrace.rea.json.gz) · [assembly อ้างอิง](evidence/2026-12-10-hiscore-retrace/reference-sites.asm) · [assembly บิลด์ C](evidence/2026-12-10-hiscore-retrace/candidate-retrace.asm)

| รูทีน | Evidence ID |
| --- | --- |
| LE `0x233fe` วัดคาบภาพและเวลาคัดลอก | `ev_992ce957adfa1bed224598b7e98a060e02b68f58d330f2abca8beb6581ce5d48` |
| LE `0x237c6` คำนวณ split delay | `ev_e6eea6069ec6ee3aff9ea2cb9198ccb687a7247fa9410450e75328f378826679` |
| LE `0x697` รอ retrace สำหรับทางเฟดเพลง | `ev_7861ed37f67fc5ff0259a13081669435c370cf341e1d099cb67e3fd1368b6b6b` |
| C `0x1505b0` วัดคาบภาพและเวลาคัดลอก | `ev_aa33966ce6a82bd3b79fd1c26a75d7f4753cd647c482fee0243bec472722b965` |
| C `0x1506b5` คำนวณ split delay | `ev_28fc3b926b805846bf25994202fbd25b3236cb8dedd55747ea4f4d77c6708a19` |

- รูทีนวัดทำงานเมื่อธงที่ `0x22` เป็นค่าที่ไม่ใช่ศูนย์ ปิด virtual interrupts ผ่าน DPMI `0900h` เก็บ PIC mask ที่พอร์ต `21h` แล้วเขียน `FEh` ล้างบัฟเฟอร์ RAM 65,536 ไบต์ที่ตัวชี้ `0x984` จากนั้นวัดสองรอบด้วย PIT channel 0 mode 0 พอร์ต `43h` และ `40h` และขอบขาขึ้นของบิต 3 จาก VGA status พอร์ต `3DAh` แต่ละรอบวัดหนึ่งคาบภาพ และวัดเวลาของ `rep movsd` จาก RAM ไปที่ VGA `A0000h` หลังปรับฐานด้วย `0x49d` เก็บจำนวน tick รอบสุดท้ายที่ `0x233f2` และ `0x233f6` ใช้ `(frame_ticks << 16) / copy_ticks` จำกัดผลเป็น `10000h…E1000h` ที่ `0x233fa` แล้วล้าง VGA 65,536 ไบต์ คืน PIC mask และสถานะ interrupt บิลด์ C ใช้ขีดบนหากอ่านเวลาคัดลอกได้ศูนย์ ซึ่งเป็นกรณีป้องกันการหารศูนย์ที่ไม่ได้เกิดขึ้นในชุดตรวจรับ
- รูทีนคำนวณหลังตั้ง PIT ใช้ `slice = period >> 1` จากค่า 16 บิตที่ `0x14510` หากเปิด joystick และเวลาอุปกรณ์ที่ `0x213a9` มากกว่า slice ให้ใช้ `period - joystick_ticks` ตามเลข 16 บิต จากนั้นเขียน `slice - floor(slice * (ratio - 10000h) / D3800h)` เป็นคำ 16 บิตที่ `0x22f45` บิลด์ C ใช้คำสั่ง x86 คูณให้ได้ผลลัพธ์ 64 บิตแล้วหารใน payload แบบ freestanding
- ทางเข้า WAV ของเกมเขียนศูนย์ที่ธง `0x22` ที่ `0x4e6a1` ระหว่างเตรียมฉาก C ทำตามลำดับเดิม และเรียกตัววัดก่อนเริ่มเพลงกับตัวคำนวณหลังติดตั้งตัวจับเวลา ทั้งคู่คืนทันทีเมื่อธงเป็นศูนย์ [ซอร์สรูทีน](../tools/decomp/src/dos/hiscore.c) · [ลำดับการเรียก](../tools/decomp/src/dos/hiscore_scene.c)

| ทางเรียก | บิลด์ 1.3.10.5 | บิลด์ 1.3.10.6 |
| --- | --- | --- |
| วัด display | `0x150cb7 E8 42 27 ED FF` ไป LE `0x233fe` | `0x150e18 E8 93 F7 FF FF` ไป C `0x1505b0` |
| คำนวณ split delay | `0x150d31 E8 90 2A ED FF` ไป LE `0x237c6` | `0x150e8e E8 22 F8 FF FF` ไป C `0x1506b5` |

จำนวน LE fixup เท่ากัน 1,327 รายการ [จุดเรียกใน payload](evidence/2026-12-10-hiscore-retrace/payload-call-sites.asm) · [รายงานแพตช์](evidence/2026-12-10-hiscore-retrace/patch.json) · [บัญชีรูทีน](evidence/2026-12-10-hiscore-retrace/procedures.csv)

## ทำซ้ำและตรวจผล DOSBox

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากโครงการที่มีชุดเกม WAV ใน `WorldRal/` และ `wrf/` ใช้ไดเรกทอรีผลลัพธ์ใหม่ [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```sh
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/retrace-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

- กรณี `retrace` เปิดธงเฉพาะระหว่างเรียกตัววัดและตัวคำนวณจากทางเข้าฉากจริง โพรบเติม RAM และ VGA ก่อนวัด และตรวจว่าบัฟเฟอร์ทั้งสองเป็นศูนย์ครบ 65,536 ไบต์ PIC mask และสถานะ virtual interrupts คืนค่าเดิม ตรวจอัตราส่วนและ split delay จากข้อมูลที่ DOSBox วัดได้อิสระทั้งสองบิลด์ โพรบปิดธงก่อนปล่อยให้เกมเดินต่อ จึงครอบคลุมสองรูทีนบนทางคีย์บอร์ดและการกลับเมนู ส่วนการเดิน IRQ0 แบบ split ต่อเนื่องกับทาง joystick ยังอยู่นอกขอบเขตของกรณีนี้ [โพรบ DOS](../tools/decomp/tests/hiscore_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_dosbox.py) · [ผลวัดและภาพ](evidence/2026-12-10-hiscore-retrace/retrace-report.json)
- ทั้งสองบิลด์วัดคาบภาพได้ 17,024 tick ใช้ 327 tick คัดลอก 64 KiB และคำนวณ split delay ได้ 100 tick จาก PIT period 16,832 tick และอัตราส่วนที่ชนขีดบน `E1000h` ค่า PIC mask ที่อ่านก่อนและหลังเป็น `FAh` และ virtual interrupts เปิดอยู่ทั้งสองจุด
- บิลด์ซ้ำได้ไบนารีตรงกัน ชุดเริ่มเกมผ่าน 25 กรณี และบิลด์ปกติเปิด High Scores จาก START แล้วคืน DOS 0 เมื่อกด Escape ตรงกับชุดอ้างอิง ภาพ VGA กับ DAC ตรงกันครบหกจุดในแต่ละชุดตรวจภาพ มีผลตรวจสถานะ 219 ไบต์ การสร้างตารางคะแนน และเสียง PCM ภาพจุดตรวจเป็น framebuffer 320×200 ตอนพบ Escape ในกรณี `retrace` [ผลเริ่มเกม](evidence/2026-12-10-hiscore-retrace/runtime-report.json) · [เส้นทางเมนู](evidence/2026-12-10-hiscore-retrace/release-report.json) · [ภาพและสถานะ](evidence/2026-12-10-hiscore-retrace/lifecycle-report.json) · [สร้างตารางคะแนน](evidence/2026-12-10-hiscore-retrace/missing-score-report.json) · [ผลเสียง](evidence/2026-12-10-hiscore-retrace/audio-report.json) · [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-retrace/before-escape-fade.png)
