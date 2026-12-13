# ROAD.EXE · จุดเริ่มเฟส 1.3.9

พิกัด LE และไบต์ต้นทางของรูทีนรับสถานะจากการอ่าน EXE โดยตรงอยู่ใน [บันทึกโครงสร้าง ROAD แบบ MZ+LE](2026-12-06-road-le.md)

ใช้ไบนารี ROAD ของเกมชุด WAV ที่เตรียมด้วย `prepare-world-rally.pyz` (SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a`) และ BOINK จากเฟส 1.3.8 เก็บหลักฐานจุดรับสถานะ โหลด Scotland และขับบน DOSBox Staging 0.83.1 (8888e) [ผลทดสอบเส้นทางก่อนหน้า](2026-12-05-boink-dosbox-validation.md) · [รูปแบบสนามและลูปแข่ง](2026-12-02-road-race-flow.md)

## จุดรับสถานะและประกอบชื่อไฟล์

| พิกัด ELF | File offset ใน ROAD ชุด WAV | สิ่งที่ตรวจได้ |
| --- | --- | --- |
| `0x693E6` | `0x671E6` | ข้ามข้อมูลรถ 8 ระเบียน ระเบียนละ 24 ไบต์จาก `A000:FA00` ไปยังส่วนควบคุม อ่าน magic `12345678h` ที่ offset `0xD3` จากต้นบล็อก แล้วอ่าน selector ที่ `0xC7` ถ้า magic ต่างกัน รูทีนตั้งค่าเริ่มต้น `FFFFFEFFh` |
| `0x6A112` | `0x67F12` | กลับบิตของ selector เพื่อเลือกแถว และเขียนตัวเลขของชื่อทรัพยากรจากสองไบต์ต่ำ สำหรับ `FFFFFFFFh` ได้คู่เลข `00` |

ผลโพรบรุ่นก่อนอ่านบล็อก 219 ไบต์ก่อน RALLY เรียก ROAD ได้ magic และ selector ตามกรณี Scotland ทั้งสองค่า เส้นทาง magic ผิดเป็นผลจากการอ่านคำสั่ง [บล็อกที่ DOSBox จับได้](evidence/2026-12-05-boink-dosbox/scotland-handoff.json) · [REA ของรูทีนทั้งสอง](evidence/2026-12-05-road-dosbox-baseline/rea-road-selector.json)

รอบแรกใช้ raw snapshot แล้วถามที่ `0x689E6` ซึ่งเป็นพิกัดที่คำนวณคลาดไป `0xA00` และ provider รายงาน image base เป็นศูนย์ รอบถัดไปใช้ `load_le()` กับ `write_analysis_elf()` ที่มีอยู่ ตั้งฐาน ELF `0x10000` และเลือกที่อยู่จากบัญชี ROAD ไฟล์โหลดจริงของชุด WAV เริ่มที่ `0xDE00` ใน EXE เทียบกับ `0xD400` ของรุ่นใน ZIP บัญชีและผล REA ของการเปิด ELF ใช้ SHA-256 ของไฟล์วิเคราะห์ `f32cd5a3d2d52908f3ffd1a016c650ab2b8141271dc7dcc737d2b8010c5ea486` เก็บผลค้นหา raw ที่ไม่สำเร็จไว้ในรายงานเดียวกัน [ขนาดและ fixup](evidence/2026-12-05-road-dosbox-baseline/road-le-layout.json) · [บัญชีพิกัด ROAD](evidence/2026-12-05-modern-os-port-1-3-le/ROAD-procedures.csv)

## ทำซ้ำ

ใช้เกมที่เตรียมไว้แล้ว DOSBox Staging, Python, Pillow และ FFmpeg รอบกดค้างใช้ X11 หรือ XWayland ที่เปิดผ่าน `DISPLAY` และ `xprop` ระบุไดเรกทอรีผลลัพธ์ชื่อใหม่

```sh
python3 -B tools/decomp/tools/check_road_dosbox_baseline.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/dosbox-1-3-8/verified/BOINK.EXE \
  build/road/phase-1-3-9/held-key-baseline
```

สคริปต์เปิดจากเมนูเกมจริง เฝ้าการเปิดและอ่าน `LEVEL00.MAP` กับ `.COD`, `.POS`, `.OBJ` และเพลง WAV รอบจอดใช้ SDL offscreen รอบขับใช้หน้าต่าง X11 ของ DOSBox ที่เทียบ PID ได้ ส่ง `KP_Up` ค้าง 7 วินาทีหลัง DOSBox อ่านเพลงไป 8 วินาที เก็บ AVI และภาพ VGA 320×200 พร้อมแฮชภาพ ตัวนับรอบ และค่า RMS ของ PCM ใช้เวลาอ่านไฟล์บนโฮสต์ประมาณตำแหน่งภาพที่ต้องการตรวจ [สคริปต์ baseline](../tools/decomp/tools/check_road_dosbox_baseline.py)

## ทดลองอินพุต

การส่งปุ่ม `up` และ `kp_8` แบบแตะผ่าน `AUTOTYPE` หลังเมนูยังได้แฮชพื้นที่มาตรวัดเดียวกับรอบจอด การทดสอบแยกให้ DOS parent เขียนบล็อก 219 ไบต์เดิมลง VGA แล้วเรียก ROAD โดยตรง เมื่อส่งปุ่มแบบกดค้างด้วย X11 ภาพถนนเคลื่อนและตัวนับรอบขึ้น `1/4` ใน ELF ตัวจัดการคีย์บอร์ดเขียนสถานะกด/ปล่อยที่ `0x104F9` และลูปรถอ่านตารางสถานะที่ `0x60119–0x60143` หลักฐานชุดนี้ยืนยันผลของการกดค้าง ส่วนสาเหตุที่รอบแตะไม่ได้ผลยังต้องตรวจแยก [ผลแตะ up](evidence/2026-12-05-road-dosbox-baseline/autotype-up.json) · [ผลแตะ kp_8](evidence/2026-12-05-road-dosbox-baseline/autotype-keypad.json) · [ภาพกดค้างในรอบเรียก ROAD โดยตรง](evidence/2026-12-05-road-dosbox-baseline/direct-held-key.png) · [assembly ทางคีย์บอร์ด](evidence/2026-12-05-road-dosbox-baseline/keyboard-input.asm)

## ผลรันจากเมนูใน DOSBox

ทั้งสองรอบใช้ BOINK SHA-256 `cf06358fbf91310badfb076e69e43a399a45e5a792e288a7d463293c97c539d7` และอ่านทรัพยากร `LEVEL00.MAP → LEVEL00.COD → LEVEL00.POS → LEVEL00.OBJ → TRACK05.WAV` ตามลำดับ รอบจอดอยู่ที่ `0/4` ส่วนรอบขับผ่านเส้นเริ่มต้นไปถึง `1/4` และออกจากช่วงอาคารแรก ตัวอย่าง PCM signed 16-bit ช่วงสองวินาทีของรอบจอดและรอบขับมี RMS 1,070.3 และ 1,198.3 ตามลำดับ รายงาน DOSBox ให้จำนวน illegal read และ write เท่ากับ 0 ทั้งสองรอบ ภาพขับจับจาก AVI ที่วินาที 50.256 งานเฟส 1.3.9 อยู่ที่จุดตรวจฐานของไบนารีเดิม [ผลรันพร้อมแฮชและลำดับไฟล์](evidence/2026-12-05-road-dosbox-baseline/scotland-baseline.json) · [ภาพจอด](evidence/2026-12-05-road-dosbox-baseline/scotland-idle.png) · [ภาพขับ](evidence/2026-12-05-road-dosbox-baseline/scotland-driving.png)
