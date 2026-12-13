# 1.5 · ตรวจชุดรวมและปิดเฟส DOS

ผ่านข้อ 1.5 และปิดเฟส 1 เมื่อ 12 ธันวาคม 2026 ตามเวลา Asia/Bangkok ตรวจ World Rally Fever ใน checkout แยกของ commit `e5b0604ba0c7c8b9f9e5158968e5d8ecb05f97ac` พร้อมส่วนแก้ตัวประกอบและตัวตรวจในรอบนี้ ใช้ EXE ที่รับรองครบ 10 ไฟล์ตามข้อ 1.3 รวม `SETUP.EXE` และ `INTRO2.EXE` รุ่นปิดงาน [เกณฑ์จบเฟส](MODERN_OS_PORT_PLAN.md#15-เกณฑ์จบเฟส-1) · [ผลตรวจรับ SETUP](2026-12-12-setup-closure.md) · [ผลตรวจรับ INTRO2](2026-12-12-intro2-closure.md)

## บิลด์และตรวจไฟล์ที่ DOSBox เห็น

ตัวสั่งชุดรวมเดิมอ้าง `build-report.json` และ manifest จากตำแหน่งเดียวกับบัญชีบิลด์เก่า เมื่อเปลี่ยนไปใช้บัญชีปิด INTRO2 ตำแหน่งนั้นมี `targets.json` และ `build-audit.json` ตัวประกอบและตัวตรวจจึงสร้าง manifest ที่คาดจากแฮชที่อนุมัติใน `targets.json` ขนาดและแฮชใน `build-audit.json` และบัญชี EXE อ้างอิงจากข้อ 1.1 การตรวจประกอบเทียบทั้งพาธ ขนาด และ SHA-256 ส่วนตัวตรวจ mount ให้ DOSBox คัด EXE จากไดรฟ์ C: แบบอ่านอย่างเดียวแล้วตรวจแฮชของไฟล์ที่ DOSBox คัดออกมา [ตัวประกอบ](../tools/decomp/tools/assemble_phase_1_4.py) · [ตัวตรวจชุดรวม](../tools/decomp/tools/verify_phase_1_4.py)

ผลบิลด์จาก ZIP สองรอบตรงตามบัญชี 10 EXE รากอ้างอิงและรากบิลด์มี 473 พาธต่อชุด ข้อมูลตรงกัน 463 พาธ และต่างกันเฉพาะ 10 EXE ตามขอบเขต DOSBox อ่านไฟล์ตรงตาม manifest ทั้ง 20 รายการ ทดสอบตัวตรวจบนโฮสต์ด้วยข้อมูลจำลองเพื่อยืนยันว่าพาธ DOS ที่เปลี่ยนและข้อมูล `INTRO2.EXE` ที่แฮชต่างถูกปฏิเสธ [ผลประกอบ](evidence/2026-12-12-modern-os-port-phase-1-closure/assembly.json) · [ผลบิลด์สองรอบ](evidence/2026-12-12-modern-os-port-phase-1-closure/build-report.json) · [manifest อ้างอิง](evidence/2026-12-12-modern-os-port-phase-1-closure/reference.manifest.json) · [manifest ชุดบิลด์](evidence/2026-12-12-modern-os-port-phase-1-closure/candidate.manifest.json) · [ผลตรวจ mount](evidence/2026-12-12-modern-os-port-phase-1-closure/mounts/report.json)

## Scotland

ตัวตรวจคืน 0 ลำดับ `SETUP → FADE → SPLIT → BIGI → START → INTRO2 → BOINK → ROAD` ตรงกับอ้างอิง EXE ที่จบทั้งเจ็ดคืน DOS 0 และสถานะส่งต่อ 219 ไบต์ตรงทั้ง 15 เหตุการณ์ ไฟล์ `LEVEL00.MAP` และ `TRACK05.WAV` ที่ ROAD เปิดมี SHA-256 ตรงกัน [ผลเทียบ](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/comparison.json) · [trace อ้างอิง](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/reference-observed.json) · [trace ชุดบิลด์](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/candidate-observed.json)

ภาพเมนู START และภาพ BOINK ก่อนเรียก ROAD ตรงทุกพิกเซล เฟรมพร้อมออกตัวของชุดบิลด์ที่เฟรม 2759 ตรงครบ 64,000 พิกเซล และพบเฟรมตรงกัน 111 เฟรมในช่วงพร้อมออกตัว เมื่อกดคันเร่งตามชุดอินพุต รถขึ้น `LAP 1/4` ที่ 124 กม./ชม. และมีเฟรมที่ 125 กม./ชม. [ภาพ START](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/start-menu.png) · [ภาพ BOINK ก่อน ROAD](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/before-road.png) · [ภาพพร้อมออกตัว](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/candidate-ready.png) · [ภาพขณะขับ](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/candidate-lap-one.png)

การเทียบระหว่างขับที่ความเร็ว 125 กม./ชม. พบภาพต่าง 30,959 พิกเซลในชุดบิลด์และ 37,380 พิกเซลในรอบอ้างอิงซ้ำ ทั้งสองชุดมี PCM ช่วงเปิดและช่วงขับ ค่าสหสัมพันธ์ PCM แบบมิกซ์ที่ +3 วินาทีจากเฟรมพร้อมออกตัวแรกเท่ากับ 0.429 ในชุดบิลด์และ 0.422 ในรอบอ้างอิงซ้ำ การวัดนี้จึงยังยืนยันจังหวะ PCM ระหว่างขับไม่ได้ เกณฑ์ปิดเส้นทางใช้เฟรมพร้อมออกตัวที่ตรงกัน การขับต่อได้ และสถานะส่งต่อเป็นหลัก [ผลเปรียบเทียบระหว่างขับและรายงาน PCM](evidence/2026-12-12-modern-os-port-phase-1-closure/scotland/comparison.json)

## High Scores

ผ่านทั้ง 11 จุดตรวจ ลำดับ `SETUP → FADE → SPLIT → BIGI → START → HISCORE → START` และสถานะส่งต่อ 219 ไบต์ตรงกับอ้างอิงทั้ง 13 เหตุการณ์ `HISCORE.EXE` อ่านตาราง 64 รายการจาก `HISCORE.DAT` ขนาด 512 ไบต์ และรักษาไฟล์ไว้ตรงกับอินพุต ช่วงแสดงตารางพบเฟรม RGB ขนาด 320×200 ตรงกัน 186 เฟรม รวมจุดจับภาพก่อนกด Escape การตรวจ VGA ยืนยันข้อมูลหน้าจอและพาเลตก่อนและหลังกด Escape `HISCORE.EXE` คืน DOS 0 และเมนู START รับ Down และ Up หลังเปิดกลับมา [ผลเทียบ](evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/comparison.json) · [trace ชุดบิลด์](evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/candidate-observed.json) · [ภาพตารางก่อนกด Escape](evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/candidate-high-scores.png) · [ภาพก่อนกด Down](evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/before-down.png) · [ภาพหลังกด Down](evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/after-down.png) · [ภาพหลังกด Up](evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/after-up.png)

ตรวจเพลง `TRACK16.WAV` จาก PCM สเตอริโอที่จัดแนวตามสัญญาณ ผลทั้งสี่ช่วงมีค่าสหสัมพันธ์อย่างน้อย 0.999999997 การเฟดเสียงเริ่มตรงเฟรมแรกที่ภาพดำ และหยุดหลังจากนั้น 9 เฟรมทั้งสองชุด เพลงเริ่มก่อนเฟรมสว่าง 6 เฟรมในชุดบิลด์และ 7 เฟรมในชุดอ้างอิง รอบที่เอา WAV ออกให้ PCM เป็นศูนย์ [รายงาน PCM และจังหวะ VGA](evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/audio-detail/report.json)

## ทำซ้ำ

ใช้ `prepare-world-rally.pyz` จาก checkout คู่กับ ZIP เกมต้นฉบับ และ DOSBox Staging 0.83.1 (8888e) รันใน X11 หรือ XWayland ที่ส่งคีย์ให้หน้าต่าง DOSBox ได้ ชุดที่ใช้ตรวจเป็น Python 3.14.10, Pillow 13.0.0, GCC 16.2.1, GNU Binutils 2.47 และ FFmpeg/FFprobe n9.1 รันทีละหน้าต่างเพื่อให้จังหวะการจับภาพและสัญญาณเสียงคงที่ [ค่าตั้ง อินพุต และลำดับปุ่ม](evidence/2026-12-12-modern-os-port-phase-1-closure/inputs.json)

```sh
python3 -B tools/decomp/tools/verify_phase_1_4.py \
  prepare-world-rally.pyz \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/repeat-phase-1-closure
```

ตัวตรวจสร้าง `assembly/` ด้วยบิลด์สองรอบ ตรวจ `mounts/` จับภาพและข้อมูลอ้างอิงใน `baseline/` แล้วเทียบผลใน `scotland/` และ `high-scores/` ใช้รหัสคืน 0 เมื่อทั้งสองทางผ่าน รายงาน `summary.json` ระบุสถานะของแต่ละขั้นและชี้ไปยังผลเทียบ [รายงานรวม](evidence/2026-12-12-modern-os-port-phase-1-closure/summary.json)
