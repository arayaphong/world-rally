# Modern OS Port 1.1 · บัญชี EXE และชุดอ้างอิงถึง Scotland

5 ธันวาคม 2026 · `modern-os-port` · คำค้น DOS MZ, LE, EXE inventory, SHA-256, A000:FA00, `LEVEL00.MAP`, BIGI DMA · [แผนขั้น 1.1](MODERN_OS_PORT_PLAN.md#11-ทำบัญชีไฟล์และกำหนดไบนารีอ้างอิง)

## อินพุตและขอบเขต

ใช้สำเนา `prepare-world-rally.pyz` SHA-256 `7ce3657b09b644affe070af60615ed7ee67f0c399e742e17e2477bd5179145ac` สร้างชุดใหม่จาก ZIP รุ่นที่ manifest ระบุ SHA-256 `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374` บัญชีอ่าน EXE เฉพาะใต้ `WorldRal/` กับ `wrf/` หลัง `.pyz` ทำงานสำเร็จและตรวจแฮช FADE ที่คลายแล้วกับ EXE แพตช์ WAV ทั้งเก้าโมดูลจาก manifest ของตัวเตรียมเกม [ผลเตรียมชุด](evidence/2026-12-05-modern-os-port-1-1/prepare.log)

ตัวรัน Linux และ `libx86emu.so.3` มาจากชุดผลลัพธ์ ตรวจ SHA-256 ของไฟล์ runtime กับ manifest โดยตรง X11 รับอินพุตทดสอบและแสดง framebuffer ส่วน ALSA คือทางออกเสียงของตัวรันในโหมดเล่น DOSBox เป็นเครื่องมืออ้างอิงภายนอกชุดติดตั้ง รอบนี้ใช้ `run.sh` จากชุดใหม่เพื่อเก็บ trace ของเกม DOS จริงผ่าน `rally` [บัญชีแฮชและบทบาท runtime](evidence/2026-12-05-modern-os-port-1-1/inventory.json)

## บัญชี EXE

พบ **30 พาธ รวม 15 ไบนารีที่มี SHA-256 ไม่ซ้ำ** ทุกตัวมีสำเนาใน `WorldRal/` และ `wrf/` ที่ตรงกันทั้งไฟล์ มี DOS MZ 16 บิต 2 ตัวและ DOS MZ ที่มีส่วน LE 32 บิต 13 ตัว สำหรับ LE จุดเข้าในตารางคือ `object:offset` และทุกไฟล์ในกลุ่มเริ่ม stub MZ ที่ `0000:005Eh` บัญชี JSON เก็บพาธทุกสำเนา แฮช จำนวน relocation จุดเข้า MZ ในไฟล์ ตำแหน่งหัว LE และทรัพยากรพร้อมที่มาของข้อมูล [บัญชีฉบับเต็ม](evidence/2026-12-05-modern-os-port-1-1/inventory.json)

| EXE ใต้ `WorldRal/` | จุดเข้าโค้ดหลัก | ผู้เรียกและสิ่งที่ใช้ |
| --- | --- | --- |
| `RALLY.EXE` | MZ `0000:0000h` | `run.sh` ผ่าน `rally` อ่าน `ROOTS.DIR` |
| `SETUP/SETUP.EXE` | LE `1:FF70h` | RALLY ขั้น 2 อ่านและเขียน `SETUP.CFG` |
| `LOGO/FADE.EXE` | MZ `0000:0CC8h` | RALLY ขั้น 10 ในรอบนี้ เปิด `LOGO.DAT` ขั้น 9 ใช้ EXE ชื่อเดียวกันตามหลักฐานตัวควบคุม |
| `LOGO/SPLIT.EXE` | LE `1:067Bh` | RALLY ขั้น 8 อ่าน `SPLIT.RAW` |
| `BIGI/BIGI.EXE` | LE `1:0343h` | RALLY ขั้น 5 อ่าน `INTROBCK.RAW`, `TITLE.RAW` และ `TRACK19.WAV` |
| `START/START.EXE` | LE `1:0708h` | RALLY ขั้น 1 อ่าน `BG_LOGO.RAW`, `EXTRA.MOD` และ `SETUP.CFG` |
| `GO/INTRO2.EXE` | LE `1:0649h` | RALLY ขั้น 3 อ่านภาพถ้วยและนักขับ รวมถึง `TRACK12.WAV` |
| `GO/BOINK.EXE` | LE `1:063Ch` | RALLY ขั้น 4 อ่าน `INTENGL.RAW` ภาพรถกับควัน และ `TRACK15.WAV` |
| `ROAD.EXE` | LE `1:0000h` | RALLY ขั้น 0 อ่านชุด `LEVEL00`, `CARS.MAW`, `ENGLAND.MOD` และ `TRACK05.WAV` |
| `ROLLING.EXE` | LE `1:0000h` | RALLY ขั้น 13 ตามตารางเดิม การอ่าน `TRACK03.WAV` มาจากการทดสอบเดโมก่อนหน้า |
| `HISCORE/HISCORE.EXE` | LE `1:0348h` | RALLY ขั้น 12 การอ่าน `HISCORE.DAT` มาจากการทดสอบหน้าคะแนนก่อนหน้า |
| `HISCORE/HISORT.EXE` | LE `1:0327h` | RALLY ขั้น 11 ตามไบนารี การทดสอบแยกก่อนหน้าพบการสร้าง `HISCORE.DAT` |
| `GO/GOV.EXE` | LE `1:0369h` | RALLY ขั้น 6 ตามไบนารี พบข้อความ `go\rankbck.raw` ใน EXE ที่ file offset `0x2D1CF` |
| `CREDITS/CREDITS.EXE` | LE `1:0BBDh` | RALLY ขั้น 7 ตามไบนารี พบข้อความ `credits\endingf.raw` ที่ file offset `0x5E45` |
| `LOGO/POST.EXE` | LE `1:067Ah` | ผู้เรียกในชุดพร้อมเล่นยังไม่ยืนยัน พบ `logo\post.raw` ที่ `0x3A48` และข้อความให้เรียก `loader.exe` ที่ `0x25177` ซึ่งเป็นข้อมูลข้อความในไฟล์ |

ตรวจบัญชีผู้เรียกกับ REA/Ghidra 12.2 โดยเปิด `RALLY.EXE` จากชุดที่เพิ่งเตรียมและยืนยันหัว MZ กับจุดเข้า `0x10000` ในฐานวิเคราะห์ REA Evidence ID `ev_1bb0d573031da7b23b6dcb967c8ad039296ad9c7f5e6ebc327c0b2d451584ee7` ผลค้นสตริง REA ID `ev_f1cb2e42eac93ad8b8065b229ff98497dc459dca0c59c5b4c17a25ede4302546` ประกอบกับการอ่านตารางชื่อ 16 รายการที่ file offset `0x713` รวมชื่อ FADE ซ้ำและชื่อ TRACKER สองชื่อ ค้นไบต์ชื่อ `post.exe` แบบไม่แยกตัวเล็กตัวใหญ่ใน EXE หลังแพตช์ทั้ง 15 ตัวได้ศูนย์รายการ ข้อสังเกตนี้ครอบคลุมชื่อที่เก็บเป็นข้อความตรง ๆ รายการทรัพยากรที่ได้จากสตริงของ EXE แยกจากรายการที่เห็นจริงใน trace และรายการจากผลทดสอบก่อนหน้า [หลักฐาน REA](evidence/2026-12-05-modern-os-port-1-1/dispatch.rea.json) · [การวิเคราะห์ตัวควบคุมเดิม](2026-12-02-rally-dispatch.md) · [เดโมและเพลง](2026-12-02-wav-solo.md) · [หน้าคะแนน](2026-12-03-runner-phase-3B.md) · [ทางหลังแข่ง](IMPLEMENTATION_LOG/docs/scenes/README.md#after-race)

## ผลรันอ้างอิงจาก RALLY ถึง Scotland

- ลำดับ EXEC คือ `SETUP → FADE → SPLIT → BIGI → START → INTRO2 → BOINK → ROAD` รหัสที่ RALLY อ่านจากลูกที่จบทั้งเจ็ดตัวเป็น `0` รันเก็บ `ROOTS.DIR` แยกที่จุดตรวจ `1.2` เพื่อยืนยันรากโปรแกรมและทรัพยากร [trace หลัก](evidence/2026-12-05-modern-os-port-1-1/race/boot-to-scotland.trace) · [trace ROOTS.DIR](evidence/2026-12-05-modern-os-port-1-1/race/rally-roots.trace)
- เลือก START จากนั้นถ้วย Rookie นักขับเริ่มต้น และชื่อ `AAA` ตรวจบล็อก 219 ไบต์ของ START, INTRO2 และ BOINK ตรงกับที่ RALLY อ่านกลับ ที่ `+0xC0` ของบล็อก INTRO2 พบ `aaa` และที่ `+0xC7` ได้ `FFFFFFFFh` ซึ่งไปถึง ROAD และโหลด `MAP/LEVEL00.MAP` [รายงานสถานะและจุดตรวจ](evidence/2026-12-05-modern-os-port-1-1/race/reference.json)
- BIGI มีการส่งผ่าน DMA ช่อง 1 จำนวน 6,059 ไบต์ที่ 22,222 Hz ค่า FNV-1a ของตัวอย่าง PCM 1,024 ไบต์แรกคือ `30ED5923h` ตรงกับตัวอย่างที่คำนวณจาก `TRACK19.WAV` โดยใช้วิธีของตัวตรวจเดิม ไฟล์ WAV หลักฐานเป็น PCM ที่คำนวณเพื่อเทียบกับค่าใน trace [ตัวอย่าง PCM ที่คาดไว้](evidence/2026-12-05-modern-os-port-1-1/race/bigi-expected-mono.wav)
- เฟรมจาก X11 ทั้งหมดขนาด 320×200 จับ MicroProse และ Team17 หลังพาเลตสว่างถึงเกณฑ์เดิม จับ START ตอนแสดงเมนู และจับ Scotland ที่ `x11_road_presented=1` ก่อนส่งปุ่มเร่ง สคริปต์ตรวจ RGB FNV-1a ของ PNG เมนูและสนามเทียบกับค่าจุดตรวจของตัวรัน รอบทดสอบใช้ขั้น `3.10` เพื่อให้หน้าต่างอยู่ต่อหลังจับภาพและจบด้วยอินพุตสั้นตามตัวตรวจเดิม [MicroProse](evidence/2026-12-05-modern-os-port-1-1/race/microprose.png) · [Team17](evidence/2026-12-05-modern-os-port-1-1/race/team17.png) · [START](evidence/2026-12-05-modern-os-port-1-1/race/start-menu.png) · [Scotland พร้อมออกตัว](evidence/2026-12-05-modern-os-port-1-1/race/scotland-ready.png)

## วิธีทำซ้ำ

รันจากรากโปรเจกต์ด้วย Python 3, Bash และ X11 หรือ XWayland ที่เปิดหน้าต่างตัวรันได้ ใช้พาธโฟลเดอร์หลักฐานใหม่ สคริปต์ติดตั้งชุดไว้ในไดเรกทอรีชั่วคราว รันจาก `run.sh` ตรวจบล็อกสถานะและเฟรม แล้วเขียน `inventory.json`, `prepare.log` และหลักฐานการรันใต้ `race/`

```sh
bash tools/decomp/tools/run_reference.sh \
    prepare-world-rally.pyz World_Rally_Fever_-_Born_on_the_Road_1996.zip \
    /tmp/wrf-scotland-reference
```

เพิ่ม `menu_frame` และ `road_ready_frame` ในตัวตรวจ X11 เพื่ออ่านพื้นที่วาดทันทีที่เห็น checkpoint และใช้ตัวช่วยเดินเมนูเดิม รันสำเร็จจากชุดเตรียมใหม่สองชุดและ SHA-256 ของ EXE ทั้ง 30 พาธตรงกัน เฟรมเมนูที่เก็บได้มี RGB FNV-1a `9F7E9FA9h` และเฟรม Scotland `8088069Ah` ตรงกับ trace ขั้น 1.1 ใช้การอ่านหัวไฟล์ หลักฐาน static และผลรันอ้างอิง งานแปลฟังก์ชันเป็น C อยู่ในขั้นต่อไป [diff ของตัวตรวจ X11](evidence/2026-12-05-modern-os-port-1-1/verify-runner-frames.patch) · [สคริปต์ทำซ้ำ](../tools/decomp/tools/run_reference.sh) · [ตัวทำบัญชี](../tools/decomp/tools/inventory.py) · [ตัวเก็บ trace ภาพและ PCM](../tools/decomp/tools/capture_reference.py)
