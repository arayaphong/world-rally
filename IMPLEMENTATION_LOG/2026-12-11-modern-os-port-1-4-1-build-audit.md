# 1.4.1 · ยืนยันบิลด์ EXE ทั้ง 10 ไฟล์

[แผนข้อ 1.4](MODERN_OS_PORT_1_4_PLAN.md) · [บัญชีอินพุตอ้างอิงข้อ 1.1](evidence/2026-12-05-modern-os-port-1-1/inventory.json)

ตรวจไฟล์อ้างอิงใน `WorldRal/` ครบ 10 พาธ แล้วเรียกตัวบิลด์เดิมสองรอบในไดเรกทอรีผลลัพธ์แยกกัน SHA-256 ของผลบิลด์ทั้ง 10 ไฟล์ตรงกันสองรอบและตรงกับหลักฐานที่เลือกไว้ในข้อ 1.3 ทุกไฟล์ บัญชีเก็บ SHA-256 เต็มและพาธของไฟล์อ้างอิง อินพุต และผลบิลด์ทั้งสองรอบ [รายการที่เลือก](evidence/2026-12-11-modern-os-port-1-4-1/targets.json) · [ผลตรวจ SHA-256](evidence/2026-12-11-modern-os-port-1-4-1/build-report.json)

## บิลด์ที่จะใช้

พาธแต่ละแถวอยู่ใต้ `C:\WorldRal\` คำสั่งเรียก `python3 -B tools/decomp/tools/<ตัวบิลด์>` ตามด้วยอาร์กิวเมนต์ในตาราง `EXE` และ `DIR` เป็นพาธปลายทางใหม่ ส่วน `REF` คือไฟล์ของแถวนั้นในชุดเกม WAV อ้างอิง และ `REF-SETUP` คือ `WorldRal/SETUP/SETUP.EXE` จากชุดอ้างอิงที่ใช้ตัวโหลด PMODE/W ร่วมกัน

| พาธ DOS ใต้ `WorldRal` | ตัวบิลด์และอาร์กิวเมนต์ | SHA-256 ผลบิลด์ | หลักฐานที่รองรับ |
| --- | --- | --- | --- |
| `LOGO\FADE.EXE` | `build_fade.py EXE` | `aba3596d00af…` | บิลด์ MZ จาก C ผ่านภาพจากทรัพยากรจริง รหัสคืน และกรณีทรัพยากรผิดพลาดใน DOSBox [ผลตรวจ FADE](2026-12-05-modern-os-port-1-3-1-fade.md) |
| `RALLY.EXE` | `build_rally.py EXE` | `50f4ceef079c5…` | บิลด์ MZ จาก C ผ่านการเรียกลูกและรหัสคืนใน DOSBox ด้วยลูกทดสอบ และทดสอบเส้นทางจากเมนูด้วยตัวรันโปรเจกต์ [ผลตรวจ RALLY](2026-12-05-modern-os-port-1-3-rally.md) |
| `SETUP\SETUP.EXE` | `build_setup.py REF EXE` | `5dfe739c4dd3…` | เลือกฉบับที่เปิดเมนูตั้งค่าได้และเรียกตัวเขียน config จาก C ทางอัตโนมัติผ่าน DOSBox ส่วนกราฟิกและการจัดการเมนูยังใช้ LE [ผลตรวจ SETUP](2026-12-05-setup-original-menu-parity.md) |
| `LOGO\SPLIT.EXE` | `build_split.py REF-SETUP EXE` | `9cb9d4e3cc0d…` | บิลด์ C กับ PMODE/W ผ่านการเทียบ VGA และตรวจการส่งต่อไป BIGI ใน DOSBox [ผลตรวจ SPLIT](2026-12-05-modern-os-port-1-3-4-split.md) |
| `BIGI\BIGI.EXE` | `build_bigi.py REF EXE` | `1836daff4b1d…` | ฉบับที่เทียบภาพและเสียงตลอดฉากพร้อมส่งต่อสถานะไป START ตัวคัดสถานะใช้ C ส่วนลำดับฉาก ภาพ และการเล่นเพลงยังเรียกโค้ดใน LE อ้างอิง [ผลตรวจ BIGI](2026-12-05-bigi-original-timing.md) |
| `START\START.EXE` | `build_start.py REF EXE` | `dd75aa9fb75d…` | ฉบับเมนูที่เทียบเส้นทาง START และ High Scores บนตัวรันโปรเจกต์ ตรวจทางหมดเวลาใน DOSBox ตัวเขียนผลเลือกรายการใช้ C ส่วนวาด อินพุต และเฟดยังอยู่ใน LE [ผลตรวจ START](2026-12-05-start-original-frame-parity.md) |
| `GO\INTRO2.EXE` | `build_intro2.py REF EXE` | `028ddea3f6a0…` | ฉบับที่เทียบภาพบนตัวรันโปรเจกต์และตรวจการส่งต่อจากเมนูใน DOSBox รอบนี้ ตัวจัดลำดับรถใช้ C ส่วนเมนูเลือกถ้วย นักขับ ชื่อ และการวาดยังใช้ LE [ผลตรวจ INTRO2 เดิม](2026-12-05-intro2-original-frame-parity.md) · [ผล DOSBox](evidence/2026-12-11-modern-os-port-1-4-1/intro2-handoff.json) |
| `GO\BOINK.EXE` | `build_boink_c.py REF-SETUP EXE` | `cf06358fbf91…` | บิลด์ที่ปิดข้อ 1.3.8 และผ่านเส้นทางเมนูไป ROAD บน Scotland ใน DOSBox [ผลตรวจ BOINK](2026-12-05-boink-dosbox-validation.md) |
| `ROAD.EXE` | `build_road_palette.py REF DIR` | `f7cbbcf47965…` | บิลด์รวมของ Scotland รุ่นใช้งานที่ผ่านขับ เฟดและ QUIT เลือก `DIR/ROAD.EXE` จากบิลด์พาเลต [ผลตรวจ ROAD](2026-12-08-road-palette-c.md) |
| `HISCORE\HISCORE.EXE` | `build_hiscore.py REF DIR` | `f324b2cebcad…` | บิลด์ที่ปิดข้อ 1.3.10 สำหรับคีย์บอร์ดและ GrIP จำลอง เลือก `DIR/HISCORE.EXE` [ผลตรวจ HISCORE](2026-12-11-hiscore-closure.md) |

## ทำซ้ำ

รันจากรากโครงการด้วย Python 3.14.10, GCC 16.2.1 และ GNU Binutils 2.47 อินพุตคือรากชุดเกม WAV ที่มี `WorldRal/` ตามข้อ 1.1 ใช้ไดเรกทอรีผลลัพธ์ใหม่ ผลลัพธ์คือ `first/`, `repeat/`, log ของแต่ละตัวบิลด์ และ `report.json` ที่บันทึก SHA-256 กับผลตรวจทั้ง 10 รายการ สคริปต์คืนสถานะสำเร็จเมื่อบิลด์ทั้งสองรอบตรงกันและตรงกับหลักฐานข้อ 1.3 [สคริปต์ตรวจบิลด์](../tools/decomp/tools/audit_phase_1_4_builds.py)

```bash
python3 -B tools/decomp/tools/audit_phase_1_4_builds.py . build/phase-1-4-1-repro
```

## ตรวจเพิ่มใน DOSBox สำหรับ INTRO2

ใช้ DOSBox Staging 0.83.1 (8888e) กับโพรบ RALLY เดิมที่ DOS EXEC `0x0a14` และ Sound Blaster Pro 2 รอบอ้างอิงกับรอบทดสอบเปลี่ยนเฉพาะ `INTRO2.EXE` บนสำเนาชุดเกม โพรบคัดสถานะจาก `A000:FA00` 219 ไบต์ก่อนเรียก BOINK และ ROAD พร้อมเก็บ VGA Mode 13h ที่ `A000:0000` 64,000 ไบต์กับ DAC 768 ไบต์ก่อนเรียก ROAD [โพรบ RALLY](../tools/decomp/tests/boink_dosbox_handoff_observer.S)

ทั้งคู่เปิด INTRO2 → BOINK → ROAD → `MAP\LEVEL00.MAP` → `TRACK05.WAV` ตามลำดับ สถานะที่ส่งเข้า BOINK และ ROAD ตรงกันครบ 219 ไบต์ มีชื่อ `AAA` และตัวเลือก Scotland `FFFFFFFFh` เฟรม 320×200 ที่อ่านจาก VGA หลัง BOINK จบตรงกันทุกพิกเซล DOSBox ไม่รายงานการเข้าถึงหน่วยความจำผิดพลาด หลักฐานนี้ยืนยันผลของตัวจัดลำดับรถในบิลด์ `028ddea3f6a0…` บนเส้นทาง Rookie [รายงาน DOSBox](evidence/2026-12-11-modern-os-port-1-4-1/intro2-handoff.json) · [ภาพ VGA ก่อนเรียก ROAD](evidence/2026-12-11-modern-os-port-1-4-1/before-road.png)

```bash
python3 -B tools/decomp/tools/check_intro2_handoff_dosbox.py . \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/phase-1-4-1-repro/first/intro2/INTRO2.EXE \
  build/phase-1-4-1-intro2-repro
```

## งานที่ยังค้างตามเกณฑ์ข้อ 1.3

บัญชีระบุบิลด์ที่ใช้ทดลองชุดรวมได้ครบแล้ว หลักฐานปัจจุบันของ **SETUP, BIGI, START และ INTRO2** ยังยืนยันการย้ายเป็น C เพียงตามส่วนที่ระบุในตาราง ต้องปิดบัญชีทางเรียกและเพิ่มผลเทียบ DOSBox ในส่วนที่อยู่ในขอบเขตของข้อ 1.3 ก่อนนับว่าตรวจรับ EXE ครบทั้ง 10 ไฟล์ โดยเฉพาะหน้าตั้งค่า SETUP ทางเมนูจริงของ START และส่วนที่ยังใช้ LE ใน BIGI กับ INTRO2 ส่วน ROAD ใช้ผลตรวจรับขอบเขต Scotland ตามแผน [เกณฑ์ข้อ 1.3](MODERN_OS_PORT_PLAN.md#13-ถอด-บิลด์-และตรวจรับทีละ-exe) · [รายการขอบเขต Scotland](ROAD_PHASE_1_3_9_PLAN.md)
