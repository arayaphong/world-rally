# 1.4.6 · รันตรวจชุดรวมซ้ำและประเมินเกณฑ์จบเฟส 1

[แผนข้อ 1.4](MODERN_OS_PORT_1_4_PLAN.md) · [เกณฑ์ข้อ 1.5](MODERN_OS_PORT_PLAN.md#15-เกณฑ์จบเฟส-1)

**รันตรวจซ้ำครบทั้งสองเส้นทางแล้ว** ตัวสั่งรันคืน `1` เพราะผลภาพพร้อมออกตัว Scotland ต่าง ข้อ 1.4 ยังเปิดที่ข้อ 1.4.4 ส่วน High Scores ผ่านซ้ำตามข้อ 1.4.5 [รายงานรวม](evidence/2026-12-11-modern-os-port-1-4-6/summary.json)

ผลข้างต้นเป็นรอบก่อนแก้ ROAD บิลด์ล่าสุดผ่านจุดตรวจ Scotland และใช้ manifest รุ่นที่บันทึกในผลแก้ข้อ 1.4.4 [ผลตรวจล่าสุดหลังแก้ ROAD](2026-12-11-modern-os-port-1-4-4-road-fix.md)

## ประกอบจาก checkout ใหม่

ทดสอบใน worktree แยกจาก `1c2270d` พร้อมตัวสั่งรันและตัวเก็บผลอ้างอิงของข้อ 1.4.6 ใช้ `prepare-world-rally.pyz` จาก checkout และ ZIP เกมต้นฉบับเป็นอินพุต ผลทั้งหมดลงใน `build/phase-1-4-6/` สร้างรากอ้างอิง WAV ใหม่และบิลด์ EXE ทั้ง 10 ไฟล์สองรอบ SHA-256 ตรงกันทั้งสองรอบและตรงกับบัญชีข้อ 1.4.1 ครบ ทุกรากมี 473 พาธ ไฟล์ข้อมูลตรงกัน 463 พาธ ส่วนต่างคือ EXE ทั้ง 10 พาธตามบัญชี

สอง manifest ตรงกับข้อ 1.4.2 ทุกไบต์ และคัดไฟล์จากสองรากที่ mount แบบอ่านอย่างเดียวผ่าน DOSBox ออกมาได้ SHA-256 ตรงกับ manifest ครบ 20 ไฟล์ [รายงานบิลด์](evidence/2026-12-11-modern-os-port-1-4-6/build-report.json) · [manifest อ้างอิง](evidence/2026-12-11-modern-os-port-1-4-6/reference.manifest.json) · [manifest ชุดบิลด์](evidence/2026-12-11-modern-os-port-1-4-6/candidate.manifest.json) · [ตรวจพาธและไบต์จาก DOSBox](evidence/2026-12-11-modern-os-port-1-4-6/mounts/report.json)

## Scotland

ลำดับ `SETUP → FADE → SPLIT → BIGI → START → INTRO2 → BOINK → ROAD` ตรงทั้งสองชุด ฉากที่จบทั้ง 7 คืน DOS `0` และบล็อกสถานะ 219 ไบต์ตรงที่แต่ละจุดทั้ง 15 จุด เมนู START กับเฟรม BOINK ก่อนส่งต่อ ROAD ตรงทุกพิกเซล ชุดบิลด์เปิด `LEVEL00.MAP` และ `TRACK05.WAV` แฮชตรงกับอ้างอิง และขึ้น `LAP 1/4` ที่ 124 กม./ชม. ประมาณ 13.224 วินาทีหลังอ่านเพลง [ผลเทียบฉาก](evidence/2026-12-11-modern-os-port-1-4-6/scotland/comparison.json) · [trace ชุดบิลด์](evidence/2026-12-11-modern-os-port-1-4-6/scotland/candidate-handoff.json) · [trace อ้างอิง](evidence/2026-12-11-modern-os-port-1-4-6/scotland/reference-handoff.json)

ภาพพร้อมออกตัวเฟรม 2708 ของชุดบิลด์ต่างอย่างน้อย **49 พิกเซล** ในกรอบครึ่งเปิด `(96,185,225,193)` และไม่มีเฟรมที่ตรงกับอ้างอิงในชุดเฟรมที่ HUD วาดครบ รอบอ้างอิงซ้ำพบเฟรมตรงกัน 97 เฟรม เมื่อสลับเฉพาะ `ROAD.EXE` เป็นไฟล์อ้างอิงในสำเนาชุดบิลด์ พบ 105 เฟรมตรงกัน และเฟรม 2700 ตรงกับภาพจุดตรวจอ้างอิงทุกพิกเซล ผลรอบนี้ยืนยันความต่างที่ขึ้นกับบิลด์ ROAD ตามข้อ 1.4.4 ขณะขับมี PCM ทั้งสองชุด หน้าต่างเพลงที่ +3 วินาทีได้ค่าขยับเวลา −353.5 มิลลิวินาทีในชุดบิลด์ และ −47.0 มิลลิวินาทีในรอบอ้างอิงซ้ำ จังหวะเสียงสนามยังยืนยันความเท่ากันไม่ได้ [ภาพเมนู START](evidence/2026-12-11-modern-os-port-1-4-6/scotland/start-menu.png) · [ภาพพร้อมออกตัว](evidence/2026-12-11-modern-os-port-1-4-6/scotland/candidate-ready.png) · [ภาพหลังสลับ ROAD](evidence/2026-12-11-modern-os-port-1-4-6/scotland/road-swap-ready.png) · [ภาพระหว่างขับ](evidence/2026-12-11-modern-os-port-1-4-6/scotland/candidate-lap-one.png) · [PCM ฉากเปิดและสนาม](evidence/2026-12-11-modern-os-port-1-4-6/scotland/pcm.tar.gz)

## High Scores

ผ่านทั้ง 11 จุดตรวจ ใช้ไฟล์คะแนน 64 ระเบียน 512 ไบต์ตรงกันตั้งแต่บนดิสก์ถึงหลังประกอบตารางในหน่วยความจำ พบภาพ VGA ร่วมกับรอบอ้างอิง 182 เฟรม เฟรม 1341 ของชุดบิลด์ตรงทุกพิกเซลกับภาพจุดตรวจอ้างอิงที่เฟรม 1557 พาเลตตรงทั้ง 36 การเขียนในโพรบ รหัสคืนและสถานะ 219 ไบต์ตรงครบ 13 จุด เมื่อกด Escape, HISCORE คืน DOS `0` และ RALLY เปิด START ซ้ำ เมนูรับ Down ไปที่ SETUP และรับ Up กลับ START [ผลเทียบ](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/comparison.json) · [trace ชุดบิลด์](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/candidate-handoff.json) · [trace อ้างอิง](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/reference-handoff.json)

โพรบตรวจเพลงพบว่าจังหวะเริ่มเทียบกับภาพสว่างต่างหนึ่งเฟรม และช่วงจากเฟดเสียงถึงหยุดเสียงเท่ากันที่ 9 เฟรม ทั้งสี่หน้าต่างมีค่าสหสัมพันธ์มากกว่า 0.999999 หลังจัดแนว 13 มิลลิวินาที กรณีไฟล์เพลงหายได้ค่า PCM peak 0 [ภาพตารางจากชุดบิลด์](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/candidate-high-scores.png) · [ภาพตารางอ้างอิง](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/reference-high-scores.png) · [เมนูหลัง Escape และ Down](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/after-down.png) · [ผลเทียบเพลง](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/audio-detail/report.json) · [PCM จากสองชุด](evidence/2026-12-11-modern-os-port-1-4-6/high-scores/pcm.tar.gz)

## ตรวจเกณฑ์ข้อ 1.5

| เกณฑ์ | สถานะจากหลักฐาน |
| --- | --- |
| บิลด์ EXE จาก checkout ใหม่และมีบัญชีแมป | ยืนยันการบิลด์ครบ 10 พาธจากชุดเกมที่สร้างด้วย `.pyz` ได้รายงานอินพุต คำสั่งและแฮชตรงกันทั้งสองรอบ ส่วนความครบของบัญชีฟังก์ชันอยู่ในเกณฑ์ถัดไป |
| ปิดบัญชีความครอบคลุมข้อ 1.3 และผลเทียบระดับฟังก์ชัน | ยังเปิดสำหรับ **SETUP, BIGI, START และ INTRO2** ผลชุดรวมยืนยันเส้นทางที่รันได้ บัญชีรายไฟล์ยังระบุส่วนที่ใช้ LE และกรณี DOSBox ที่ต้องเติมตามขอบเขตข้อ 1.3 |
| RALLY ถึง Scotland พร้อมออกตัวและมีหลักฐาน | มี trace รหัสคืน สถานะส่งต่อ และภาพจากชุดที่บิลด์ใหม่ สถานะผลเทียบภาพพร้อมออกตัวอยู่ในข้อ 1.4.4 |
| High Scores จากเมนู กลับ START ด้วย Escape | ผ่านการตรวจคะแนน ภาพ พาเลต รหัสคืน และการรับคีย์เมื่อกลับเมนู |
| คำสั่ง เครื่องมือ และหลักฐานทำซ้ำ | มีคำสั่งรันตั้งแต่ ZIP และ `.pyz` ถึงรายงานรวม สถานะของการทดลองแต่ละรอบอยู่ในบันทึกและไฟล์ JSON |

[บัญชีบิลด์และรายการที่ยังเปิดในข้อ 1.3](2026-12-11-modern-os-port-1-4-1-build-audit.md#งานที่ยังค้างตามเกณฑ์ข้อ-13) · [เกณฑ์ข้อ 1.5 ฉบับเต็ม](MODERN_OS_PORT_PLAN.md#15-เกณฑ์จบเฟส-1)

## ทำซ้ำ

รันจากราก checkout ใหม่ที่มี `prepare-world-rally.pyz` ระบุ ZIP เกมและไบนารี DOSBox ผ่านพาธในคำสั่ง ใช้ไดเรกทอรีผลลัพธ์ใหม่และหน้าต่าง X11 ที่ DOSBox รับคีย์ได้ รุ่นที่ทดสอบคือ Python 3.14.10, Pillow 13.0.0, GCC 16.2.1, GNU Binutils 2.47, FFmpeg/ffprobe n9.1 และ DOSBox Staging 0.83.1 (8888e) รายงานรวมเก็บ SHA-256 ของอินพุตทั้งหมด [สคริปต์รันตั้งแต่ประกอบชุด](../tools/decomp/tools/verify_phase_1_4.py) · [ค่าตั้งและอินพุตอ้างอิง](evidence/2026-12-11-modern-os-port-1-4-6/inputs.json)

```bash
python3 -B tools/decomp/tools/verify_phase_1_4.py \
  prepare-world-rally.pyz World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/phase-1-4-6-repro
```

สคริปต์สร้าง `assembly/` และ `mounts/` แล้วเก็บอินพุตอ้างอิงและจับสองเส้นทางใหม่ใน `baseline/` สำหรับ High Scores ใช้คีย์ที่ผูกกับการอ่านไฟล์ตามข้อ 1.4.5 ทั้งสองชุด จากนั้นสั่งตัวเทียบเส้นทางใน `scotland/` และ `high-scores/` ผลทดสอบเส้นทางหนึ่งต่างได้โดยสคริปต์ยังรันอีกเส้นทางให้ครบ `summary.json` ชี้ไปยังรายงานและบันทึกของแต่ละขั้น รหัสคืน `0` คือทั้งสองเส้นทางผ่าน `1` คือรันตรวจครบและพบผลต่าง และ `2` คือรันตรวจไม่ครบ
