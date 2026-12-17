# สำรวจเฟส 1 ของ detach-dos · การเล่นจริงและเฟรมเรตบน rally

12 ธันวาคม 2026 (Asia/Bangkok) · คำถามคือผลบิลด์จาก LE2C เล่นผ่านตัวรันเดิมได้เพียงใด และทำไมการเคลื่อนไหวในหลายฉากจึงช้ากว่าหน้าเลือกนักขับกับฉากรถกระโดด ใช้ runner จากซอร์สที่คอมมิตไว้ที่ `b147d0e2` บิลด์ด้วย `scripts/build_runner.sh` บน Linux x86-64, XWayland, ALSA และ libx86emu รุ่น ELF ของชุดสะอาดมี SHA-256 `bcdf645595c2352977fe4165fc745ba0c9946d909a7841cbb7104f0dc6cef72f` แยกบิลด์จากไฟล์ที่แก้ค้างในเครื่องด้วย ชุดหลังให้ผลล้มเหลวที่จุดตรวจ START 2.11 เหมือนกัน การวัดหลักใช้ชุดสะอาด [แผนของสาขา](DETACH_DOS_PLAN.md) · [วิธีบิลด์ runner](../scripts/build_runner.sh)

## ชุดที่ใช้และผลเส้นทางปกติ

ใช้รากเกมสองชุดจากรอบปิดเฟส DOS ตรวจ SHA-256 ของทั้ง 20 EXE กับ manifest แล้วบิลด์เป้าหมายทั้ง 10 จาก C/assembly ซ้ำอีกสองรอบ ผลตรงกับชุดที่นำมารันทั้งหมด ทำสำเนารากเกมสำหรับการทดลอง ตัวตรวจเดิมหยุดก่อนเปิดเกมหากไม่มี `WorldRal/HISCORE/HISCORE.DAT` จึงเติมไฟล์คะแนนอ้างอิง 512 ไบต์จากชุด baseline ให้ทั้งคู่ แฮช `31b3508515226ba2d22a8cc3ce87c085bc84808e6615797461c42dd1c2fa1073` ส่วน `SETUP.CFG` ตรงกันอยู่แล้ว [ผลบิลด์ใหม่](evidence/2026-12-12-detach-phase1-survey/build-report.json) · [รายการอินพุต](evidence/2026-12-12-modern-os-port-phase-1-closure/inputs.json)

| การทดลอง | ผลที่สังเกต |
| --- | --- |
| ชุดอ้างอิง + runner เดิม + ตัวตรวจ 3.12 | ผ่าน High Scores และกลับเมนู ผ่าน Scotland 30.18 วินาทีตามเวลาของเกม ยืนยันเสียงจากอุปกรณ์ตรงกับข้อมูล DMA และพบเพลงพร้อมเครื่องยนต์ |
| ชุด C + runner เดิม + ตัวตรวจ 3.12 | ผ่านถึงการแสดงเมนู START แล้วตัวตรวจหยุดรอ `menu_turn` ที่ไม่มีใน loop C จุดตรวจ 2.11 ได้เฟรมดัชนีสี FNV-1a `141b4ec8` ตรงกับอ้างอิง แต่ไม่เห็น idle สองรอบ สลับเฉพาะ START.EXE ทั้งสองทิศแล้วปัญหาตาม START ของชุด C |
| ชุด C + runner เดิม + `--play` | เมนูรับ Down และ Enter กดเลือก Rookie นักขับ และชื่อ AAA ผ่าน INTRO2/BOINK ถึง ROAD แสดง `LAP 1/4` รับคันเร่งและปุ่มเลี้ยว การบันทึกจากอุปกรณ์เสียงในรอบวัดความเร็วที่ตั้งค่าเดิมพบ TRACK05 ใน 26 ช่วง และพบเสียง Engine ร่วมกัน (NCC 0.958) รอบชุด C นี้วัดการขับช่วงสั้น ส่วนการตรวจ 30 วินาทีทั้งชุดยังเปิด |
| High Scores ของชุด C | หน้าจออ่านคะแนน 512 ไบต์และวาดตารางได้ แต่ runner เดิมรอจุดจบการวาดของโค้ดเก่าก่อนเปิดคีย์ให้ฉาก จึงไม่ส่ง Esc ให้ guest และจบด้วย instruction limit จากตัวรัน มีผลแยกของการเปิดคีย์และระยะกดในหัวข้อถัดไป |

[ผลชุดอ้างอิง](evidence/2026-12-12-detach-phase1-survey/reference-3.12.json) · [ลำดับคีย์ ฉากและผลทางหน้าต่าง](evidence/2026-12-12-detach-phase1-survey/play.json) · [ผลตรวจเมนูแบบไม่มีหน้าต่าง](evidence/2026-12-12-detach-phase1-survey/start-checkpoints.txt) · [หน้าคะแนนจาก runner เดิม](evidence/2026-12-12-detach-phase1-survey/high-scores.png) · [ขณะขับ Scotland](evidence/2026-12-12-detach-phase1-survey/scotland.png) · [ผลระบุเพลงและเครื่องยนต์ในชุด C](evidence/2026-12-12-detach-phase1-survey/fps-1/monitor.json)

## ทำไม Esc และตัวตรวจจึงให้ผลต่างกัน

runner เดิมดู START idle ที่ LE object offset `0x231e1` โค้ด C ปัจจุบันเรียก tick ผ่าน `0x4fe70` ส่วนจุดสังเกต HISCORE หลังวาดได้ย้ายจาก `0x4e5d7` เป็น `0x150fcb` แพตช์ทดลองที่สองจุดนี้กับจุดรายงานการออกทำให้ START ผ่าน idle และทำให้ HISCORE อ่าน make/break ของ Esc ได้ การกด 250 ms ยังพลาดได้เพราะ loop คะแนนตรวจปุ่มหนึ่งครั้งต่อเฟรม ในการทดลองคุมเวลาที่ใช้บล็อกสถานะ 219 ไบต์เดียวกัน การกดสั้นเกิดและจบก่อนเฟรมตรวจถัดไป ค้าง 2.5 วินาทีแล้ว guest รับ Esc เฟดออก คืน DOS 0 และ RALLY เรียก START ได้ เมื่อใช้แพตช์จุดสังเกตกับหน้าต่างจริง กด Esc ค้าง 2.5 วินาทีแล้วภาพเมนูกลับมาตรงทุกพิกเซล กด Down และ Up ได้อีกครั้ง ส่วนการกดสั้นยังต้องทดสอบหลายจังหวะก่อนปิดเส้นทางคะแนน [แพตช์ทดลอง](evidence/2026-12-12-detach-phase1-survey/survey-hooks.patch) · [ผลแยกระยะกด](evidence/2026-12-12-detach-phase1-survey/hiscore-input.json) · [ตัวทดลองปุ่มแบบกำหนดเวลา](evidence/2026-12-12-detach-phase1-survey/hiscore-input.patch)

## วิธีวัดความเร็ว

วัด `--play` ที่ปิด `WRF_TRACE` ใช้ตัวนับทดลองซึ่งเพิ่มสถิติทุกหนึ่งวินาทีที่ฝั่งโฮสต์ แยกจำนวนครั้งที่เข้าโค้ดวาดเฟรมเกม จำนวน RGB ที่เปลี่ยนจริง จำนวนครั้งที่ frontend ถูกเรียก และเวลาที่โปรแกรมหลับ จับเมนูหลังแสดงแล้วประมาณ 7 วินาทีและสนามนับตั้งแต่พร้อมออกตัวจนเร่ง/เลี้ยว/ปล่อยปุ่ม สำหรับ BIGI และ BOINK ใช้ช่วงตั้งแต่วินาทีแรกถึงวินาทีสุดท้ายที่พบการวาด สำหรับ INTRO2 ใช้เฉพาะช่วงหน้าเลือกนักขับ ฟังก์ชันวัด BIGI/START นับรอบวาด ส่วน ROAD นับการเรียกนำเฟรมขึ้นจอใน guest การวัด FADE เก็บการเปลี่ยน RGB กับขอบ retrace เพราะตัวนับเฟรมเกมไม่ได้ติดตั้งในฉากนั้น [แพตช์วัด](evidence/2026-12-12-detach-phase1-survey/fps-all.patch) · [สคริปต์กดปุ่มและจับเวลา](evidence/2026-12-12-detach-phase1-survey/probe_fps.py) · [วิธีสรุปช่วงวัด](evidence/2026-12-12-detach-phase1-survey/measure_fps.py)

ตัวรันเดิมใช้ตัวนับคำสั่ง x86 เป็นฐานเวลาอุปกรณ์ เดิน 17,045 tick ต่อหนึ่งรอบจอ และหน่วง frontend ประมาณ 14.285 ms ขณะรับอินพุตหรือเล่นเสียง ช่วงทำมิกเซอร์ IRQ7 ของ ROAD มีการหักคำสั่งของ handler ออกจากเวลาอุปกรณ์ จึงเป็นอัตราคำสั่งที่มีผลต่อนาฬิกาเกม เมื่องานวาดเฟรมหนึ่งต้องใช้คำสั่งมากขึ้น เกมจึงผ่านหลายรอบจอกว่าจะสร้างภาพถัดไปได้ แม้เวลาบนโฮสต์ยังเหลือ ตัวอย่าง START ใช้ 4.91 ล้านคำสั่งต่อ 48 เฟรม เทียบกับ 1.64 ล้านของ START อ้างอิง ซอร์สฟังก์ชันวาดข้อความเป็นตำแหน่งที่พบอย่างน้อย 78% ของตัวอย่าง instruction pointer ในการทดสอบเมนูของชุด C ตัวเลขนี้วัดเฉพาะเมนู [ผลทดลองสลับเฉพาะ START สามรอบ](evidence/2026-12-12-detach-phase1-survey/start-offscreen.json) · [แพตช์ตัวนับแบบไม่มีหน้าต่าง](evidence/2026-12-12-detach-phase1-survey/start-offscreen.patch) · [ส่วนเวลา guest](../runner/protected_mode.cpp) · [ส่วนแสดงผลและหน่วงจังหวะ](../runner/frontend.cpp)

## เฟรมที่วัดได้จากการเล่น

ตัวเลขเป็นครั้งต่อวินาทีของการวาดในเกมช่วงเดียวกันบนเครื่องนี้ การอ้างอิงใช้ EXE จากชุดเตรียมเกมเดิมบน runner ตัวเดียวกัน คอลัมน์ 4× เป็นชุด C ที่เพิ่มจำนวนคำสั่งต่อหนึ่ง tick ใน BIGI และ START และเปลี่ยนใน ROAD หลังรถพร้อมออกตัว ส่วน INTRO2 กับ BOINK รันที่ค่าเดิมตลอด

| จุดที่วัด | EXE อ้างอิง | EXE จาก C | EXE จาก C ทดลอง 4× |
| --- | ---: | ---: | ---: |
| BIGI ฉากเปิด ช่วงที่มีการวาด | 2.22 | 2.22 | 40.39 |
| START เมนูว่าง รอบวาดข้อความซ้ำ | 35.20 | 11.90 | 34.99 |
| INTRO2 หน้าเลือกนักขับ | 24.59 | 14.83 | 12.86 |
| BOINK รถกระโดด | 38.74 | 61.83 | 60.11 |
| ROAD Scotland หลังพร้อมออกตัว | 1.53 | 1.14 | 4.43 |

ช่วงขับชุด C ค่าเดิมเรียกตัวส่งเฟรมสนาม 15 ครั้งใน 13.13 วินาที ฝั่ง X11 รับการเรียกรีเฟรช 70.01 ครั้ง/วินาที และเห็น RGB เปลี่ยน 24.53 ครั้ง/วินาที รวมการเขียนภาพระหว่างประกอบเฟรมด้วย ตัวรันใช้เวลา 67.8% รอจังหวะจอ ส่วนเมนูวาดใหม่ได้แม้อยู่นิ่งและ RGB คงเดิม สำหรับ BIGI และ START นับการเข้า frame driver ที่ LE `0x6c684` และ `0x4fe70` สำหรับ INTRO2 และ BOINK นับหลังคัดลอกเฟรม (INTRO2 `0x2eda2` และ BOINK `0x3dbcf` ในชุดอ้างอิงหรือ `0x72c` จากข้อมูล WBO1 ของชุด C) ใน ROAD นับก่อนคำสั่ง CALL ที่ `0x64683` ซึ่งส่งภาพสนามที่ประกอบแล้ว บางโหมดข้ามการคัดลอกได้ การวัดไม่ได้ตรวจที่สัญญาณจอภาพจริง ตารางใช้การรันหนึ่งครั้งต่อคอลัมน์ ระยะหยุดและจังหวะรับปุ่มระหว่างฉากอาจต่างกัน [ข้อมูลชุดอ้างอิง](evidence/2026-12-12-detach-phase1-survey/fps-stock-1/summary.json) · [ชุด C เดิม](evidence/2026-12-12-detach-phase1-survey/fps-1/summary.json) · [ชุด C ทดลอง](evidence/2026-12-12-detach-phase1-survey/fps-epoch-4/summary.json) · [ตำแหน่งส่งภาพ ROAD ในแต่ละชุด](2026-12-08-road-present-c.md)

ทดลองเพิ่มเป็น 4× ตั้งแต่เริ่ม BIGI, START และ ROAD ทำให้สองฉากแรกวาดได้ 40.57 กับ 35.11 ครั้ง/วินาที แต่ ROAD หยุดระหว่างโหลดด้วย `unsupported port a0 type=400 value=20 at 8:146c` การตั้งเพียงตัวคูณเดียวตั้งแต่โหลดจึงใช้กับเส้นทางนี้ไม่ได้ รอบถัดไปรักษาตัวนับ PIT ต่อเนื่องขณะเปลี่ยนความเร็วตรงพร้อมออกตัว และหักเวลาที่ใช้มิกซ์เสียงใน IRQ7 เหมือนเดิม ได้ 58 รอบส่งภาพใน 13.09 วินาที เวลาเกมเดิน 0.998 วินาทีต่อเวลาจริง 1 วินาที ยังตรวจพบ TRACK05 และเสียงเครื่องยนต์จากอุปกรณ์ (NCC 0.975) ผลนี้บอกว่าการจำกัดจำนวนคำสั่งเป็นปัจจัยหนึ่ง ส่วนผลจากราคาการแปลคำสั่งและงานวาดพิกเซลต้องวัดแยก [รอบที่หยุดโหลดสนาม](evidence/2026-12-12-detach-phase1-survey/fps-4/fps.trace) · [ต้นแบบเปลี่ยนหลังพร้อมออกตัว](evidence/2026-12-12-detach-phase1-survey/fps-road-epoch.patch) · [ผลเสียง 4×](evidence/2026-12-12-detach-phase1-survey/fps-epoch-4/monitor.json)
รอบ 8× ที่เพิ่มเฉพาะ ROAD หลังพร้อมออกตัว วัด 289 รอบส่งภาพใน 34.23 วินาที (8.44 ครั้ง/วินาที) เวลาเกมเดิน 0.934 วินาทีต่อหนึ่งวินาทีจริง ตรวจพบ TRACK05 พร้อมเครื่องยนต์ ผลรอบสำรวจนี้นำไปสู่การวัดต้นทุนของตัววาดเมื่อผู้ใช้เลือกทำฉากขับรถก่อน [ผลเฟรม 8×](evidence/2026-12-12-detach-phase1-survey/fps-epoch-8/summary.json) · [ผลเสียง](evidence/2026-12-12-detach-phase1-survey/fps-epoch-8/monitor.json) · [การแก้ฉากขับรถ](2026-12-12-road-driving-speed.md)

## ทำซ้ำจากรากโปรเจกต์

ใช้ Linux x86-64, Python 3 ที่มี NumPy, GCC/G++ และ GNU binutils ที่บิลด์ i386 ได้, ไลบรารีพัฒนา libx86emu, X11 และ ALSA สำหรับรอบเปิดหน้าต่างให้ใช้ X11/XWayland ที่มี window manager, `xprop`, `parec` และ default output ที่มี monitor ให้บันทึกเสียง เปิดครั้งละหนึ่งเกมขณะวัด Bootstrap ตัวเกมจาก ZIP อาศัยเครื่องมือที่ระบุในชุด prepare เดิม

เริ่มใน shell ที่รากโปรเจกต์ กำหนด `PY` เป็น Python ที่มี NumPy หากต่างจาก `python3` คำสั่งสร้างพื้นที่ใหม่ทุกครั้งเพื่อให้ไฟล์ตั้งค่าและหลักฐานจากรอบก่อนแยกกัน

```bash
E="$PWD/IMPLEMENTATION_LOG/evidence/2026-12-12-detach-phase1-survey"
F="$PWD/IMPLEMENTATION_LOG/evidence/2026-12-11-modern-os-port-1-4-3/inputs"
mkdir -p "$PWD/build"
R=$(mktemp -d "$PWD/build/detach-phase1-replay.XXXXXX")
PY=${PY:-python3}
"$PY" -c 'import numpy; print(numpy.__version__)'
A="$PWD/build/phase-1-final/assembly"
```

ใช้ `A` ที่มี `assembly.json` และราก `candidate`/`reference` ที่ปิดเฟสไว้ หรือสร้างชุดใหม่ด้วยสองบรรทัดต่อไปนี้ ชุดเตรียมและ ZIP มี SHA-256 `a57ab9ff777cadb63e8b4316683ed501ab0d4436b28c62488681428601ed369e` และ `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374` ตามลำดับ ตัวประกอบรันตัวสร้างทั้ง 10 รายการสองรอบ ตรวจแฮชที่อนุมัติ แล้วตรวจว่าทั้งสองรากมี 473 ไฟล์ตรงกัน 463 ไฟล์

```bash
A="$R/assembly"
python3 -B decomp/tools/assemble_phase_1_4.py prepare-world-rally.pyz World_Rally_Fever_-_Born_on_the_Road_1996.zip "$A"
```

สร้างรากเล่นที่เขียนได้แยกจากรากมาตรฐาน ใช้ข้อมูลคะแนน 512 ไบต์ชุดเดียวกับหลักฐาน และยืนยัน config ที่ได้จากตัวเตรียม

```bash
for role in reference candidate; do
    mkdir -p "$R/$role"
    cp -a --reflink=auto "$A/$role/WorldRal" "$R/$role/WorldRal"
    ln -s "$A/$role/wrf" "$R/$role/wrf"
    cp "$F/HISCORE.DAT" "$R/$role/WorldRal/HISCORE/HISCORE.DAT"
    cmp "$F/SETUP.CFG" "$R/$role/WorldRal/SETUP/SETUP.CFG"
done
sha256sum "$F/HISCORE.DAT" "$F/SETUP.CFG"
```

บิลด์จาก `runner/` และ `scripts/build_runner.sh` ของชุดที่ใช้อ้างอิง (ต้นไม้ `b147d0e2`) ถ้ามีซอร์สสะอาดในดิสก์อยู่แล้ว คัดลอกสองพาธนี้ด้วยโครงสร้างเดิมลง `$R/base` ได้ คำสั่งต่อไปอ่าน snapshot จาก Git แล้วสร้างทุกไบนารีในพื้นที่ทดลอง

```bash
mkdir -p "$R/base"
git archive b147d0e2 runner scripts/build_runner.sh | tar -x -C "$R/base"
bash "$R/base/scripts/build_runner.sh" "$R/rally"
cp -a "$R/base" "$R/hooks"
patch --fuzz=0 -d "$R/hooks" -p1 < "$E/survey-hooks.patch"
bash "$R/hooks/scripts/build_runner.sh" "$R/wrf-hooks"
```

เปิด 3.12 บนแต่ละรากเพื่อเทียบกับเกณฑ์เดิม ชุดอ้างอิงผ่านทั้งคะแนน การคืนเมนู การขับและเสียง ชุด C กับ runner เดิมหยุดขณะตัวตรวจรอ START จากนั้นใช้ `probe_play.py` ซึ่งเปิด `--play` และส่งปุ่มให้หน้าต่างเกมจริงเอง เก็บ `play.trace` ภาพ 320×200 และ `observations.json` ต่อรอบ

```bash
"$PY" scripts/verify_runner.py --runner "$R/rally" --game-root "$R/reference" --step 3.12 --output "$R/ref-3.12"
"$PY" scripts/verify_runner.py --runner "$R/rally" --game-root "$R/candidate" --step 3.12 --output "$R/candidate-3.12"
"$PY" "$E/probe_play.py" "$R/rally" "$R/candidate" race "$R/base-race"
"$PY" "$E/probe_play.py" "$R/rally" "$R/candidate" scores "$R/base-score"
"$PY" "$E/probe_play.py" "$R/wrf-hooks" "$R/candidate" scores "$R/score-short" --escape-hold 0.25
"$PY" "$E/probe_play.py" "$R/wrf-hooks" "$R/candidate" scores "$R/score-long" --escape-hold 2.5
```

ในรอบกดยาวที่เก็บไว้พบ `hiscore_exit_at=… al=0`, `parent_restored_after_hiscore` และ `x11_menu_presented=1` ครั้งที่สอง ภาพหลัง Esc เหมือนภาพเมนูก่อนเข้าคะแนนครบ 64,000 พิกเซล กด Down แล้วได้ภาพเดียวกับ Down ครั้งแรก กด Up แล้วกลับภาพเมนูอีกครั้ง SHA-256 ของภาพและ trace อยู่ใน `play.json` ที่รายการ `hook-candidate-scores-long` การบีบอัด PNG ต่างเวอร์ชันอาจให้แฮชของตัวไฟล์ต่างกัน ใช้แฮช RGB24 เทียบพิกเซลข้ามเครื่อง

### วัด Esc ตามเวลาอุปกรณ์

ต่อแพตช์ตามลำดับนี้เฉพาะสำเนา runner บล็อกสถานะ START 219 ไบต์ที่บันทึกจากเส้นทางคะแนนอยู่ใน `hiscore-input.patch` ตัวทดลองใช้บล็อกนี้ตอน START ครั้งแรก จากนั้นรัน RALLY และ HISCORE จริง อ่านพอร์ตแป้นพิมพ์ ทดสอบการเฟด/คืน DOS และจับ RALLY ขอ START ครั้งที่สอง ใช้ `--step 3.4` พร้อม frontend แบบปิดหน้าต่างในแพตช์

```bash
cp -a "$R/hooks" "$R/keys"
patch --fuzz=0 -d "$R/keys" -p1 < "$E/hiscore-input.patch"
bash "$R/keys/scripts/build_runner.sh" "$R/wrf-keys"
for hold in 250 2500; do
    env -u DISPLAY WRF_SURVEY_HOLD_MS="$hold" "$R/wrf-keys" --step 3.4 "$R/candidate/WorldRal/RALLY.EXE" >"$R/key-$hold.log" 2>&1
    echo "hold=$hold status=$?"
done
cp -a "$R/keys" "$R/score-clock"
patch --fuzz=0 -d "$R/score-clock" -p1 < "$E/hiscore-input-clock.patch"
bash "$R/score-clock/scripts/build_runner.sh" "$R/wrf-score-clock"
for scale in 1 4 8; do
    env -u DISPLAY WRF_SURVEY_HOLD_MS=250 WRF_SURVEY_SCORE_SCALE="$scale" "$R/wrf-score-clock" --step 3.4 "$R/candidate/WorldRal/RALLY.EXE" >"$R/clock-$scale.log" 2>&1
    echo "scale=$scale status=$?"
    rg '^survey_(clock_scale|make_at|break_at|returned_to_start)|^hiscore_exit_at' "$R/clock-$scale.log"
done
```

ใช้ shell ที่ยอมให้แต่ละเคสคืนสถานะก่อนทำเคสถัดไป ที่ 1× และ 250 ms คาดสถานะ 1 เมื่อถึงเพดานที่กำหนด ที่ 1× และ 2,500 ms คาดสถานะ 0 เมื่อ RALLY ขอ START รอบแปรอัตราเริ่มที่เฟรมคะแนนแรกซึ่งมีพิกเซลสว่าง โดยให้เวลาของอุปกรณ์ ณ จุดเปลี่ยนเท่าเดิม เมื่อกด 250 ms ที่ 4× หรือ 8× คาดสถานะ 0 ทั้งสองเคส ร่องรอยเต็มที่บีบอัดไว้ตรวจได้ด้วย `gzip -dc "$E/hiscore-clock-4.log.gz" | sha256sum` และ `sha256sum "$R/clock-4.log"` รอบตรวจคำสั่งจากรากโปรเจกต์ด้วย runner ที่บิลด์ใหม่และ fixture สดให้ SHA เดียวกัน `416f69e7f5eea7fd6abc3e71f4916aed9f844fa978156e8d222b14741d7055b5` ผลเปรียบเทียบครอบคลุมตำแหน่งเริ่ม pulse หนึ่งตำแหน่งในฉากคะแนน

### วัด FPS และส่วนผสมเสียงในเส้นทางแข่ง

แพตช์วัด FPS แต่ละชุดเริ่มจาก `$R/base` โดยตรง `probe_fps.py` เปิด `--play` ปิด `WRF_TRACE` บันทึกตัวนับแยกจาก stdout ของเกม แล้วส่งอินพุตผ่านหน้าต่างจริง เก็บเวลาเริ่มและจบช่วง START/ROAD สำหรับตัดข้อมูล ขณะเร่งและเลี้ยวจะบันทึกเสียงจาก default monitor เป็น PCM mono signed 16-bit LE ที่ 48 kHz

```bash
for variant in fps-all fps-road-epoch; do
    cp -a "$R/base" "$R/$variant"
    patch --fuzz=0 -d "$R/$variant" -p1 < "$E/$variant.patch"
    bash "$R/$variant/scripts/build_runner.sh" "$R/wrf-$variant"
done
WRF_SURVEY_INSTR_PER_PIT=1 "$PY" "$E/probe_fps.py" "$R/wrf-fps-all" "$R/reference" "$R/fps-stock-1"
WRF_SURVEY_INSTR_PER_PIT=1 "$PY" "$E/probe_fps.py" "$R/wrf-fps-all" "$R/candidate" "$R/fps-1"
WRF_SURVEY_INSTR_PER_PIT=4 "$PY" "$E/probe_fps.py" "$R/wrf-fps-all" "$R/candidate" "$R/fps-4"
WRF_SURVEY_INSTR_PER_PIT=4 WRF_SURVEY_ROAD_AFTER_READY=1 "$PY" "$E/probe_fps.py" "$R/wrf-fps-road-epoch" "$R/candidate" "$R/fps-epoch-4"
WRF_SURVEY_INSTR_PER_PIT=8 WRF_SURVEY_CLOCK_SCENE=ROAD WRF_SURVEY_ROAD_AFTER_READY=1 "$PY" "$E/probe_fps.py" "$R/wrf-fps-road-epoch" "$R/candidate" "$R/fps-epoch-8" --after-steer 26
for variant in fps-stock-1 fps-1 fps-4 fps-epoch-4 fps-epoch-8; do
    "$PY" "$E/measure_fps.py" "$R/$variant" > "$R/$variant/summary.json"
    if test -f "$R/$variant/road-monitor.s16"; then
        "$PY" "$E/check_monitor.py" "$R/$variant/road-monitor.s16" "$R/candidate" > "$R/$variant/monitor.json"
    fi
done
```

กรณี 4× ตั้งแต่เริ่มฉากอาจหยุดก่อน ROAD พร้อมขับ ใช้ log ที่มีถึงฉากนั้นสรุปได้ ตัวสรุปให้ `ROAD: null` เมื่อขาดขอบเขตช่วงขับ รอบที่เลื่อนจุดเปลี่ยนเวลาจึงแยกออกมาทดสอบตั้งแต่ ROAD พร้อมขับ การเทียบเฟรมเรตให้อ่าน `game_hz` ประกอบ `rgb_hz`, `refresh_hz`, `sleep_percent` และ `sim_seconds_per_wall_second` สำหรับเสียงใช้ `check_monitor.py` เทียบ PCM กับ TRACK05 และตัวอย่าง Engine จาก ENGLAND.MOD โดยตรง
