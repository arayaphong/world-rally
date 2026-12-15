# วัดคอขวดเฟรมเรตของ Scotland บน rally

12 ธันวาคม 2026 (Asia/Bangkok) · ข้อ 1.2 ของสาขา `detach-dos` · ต้องการแยกต้นทุนการสร้างเฟรมใน ROAD, IRQ7, การส่งภาพ X11, การส่ง PCM ไปอุปกรณ์ และการรอรอบจอ ก่อนเลือกวิธีแก้ [แผนข้อ 1.2](DETACH_DOS_PLAN.md#12-ทำให้ฉากขับ-scotland-เล่นได้ที่-30-fps) · [ผล 11.60 FPS ก่อนรับช่วง](2026-12-12-road-driving-speed.md) · [ผลสำรวจเฟส 1](2026-12-12-detach-phase1-survey.md)

## รุ่นและวิธีวัด

- บิลด์จาก working tree บน HEAD `b147d0e2` พร้อมงานปรับ ROAD ที่ยังอยู่ใน working tree ได้ ELF SHA-256 `37a934adb0d2985fcee4682d5a2c7bb299b254784eb7cfea063ffa826fd5cb2d` ตรงกับบิลด์รอบส่งต่อ ใช้ Intel Core Ultra 7 255H, Linux x86-64, XWayland, ALSA ผ่าน PipeWire และ libx86emu 3.7-2.1 ใช้ `ROAD.EXE` ชุด LE2C SHA-256 `3944f6fdcbd8cd46d61cd93e9a4113f40f8ab273e4142be0fae4dd5da4c977c7` [แฮชซอร์ส อินพุต และไลบรารี](evidence/2026-12-12-scotland-fps-diagnosis/inputs.sha256)
- ใช้ `verify_drive.py` และอินพุต X11 ที่มีอยู่ รอบฐานเปิด RALLY ผ่าน `--play` เลือก Rookie นักขับ ชื่อ AAA และเข้า Scotland เริ่มวัดตอนพร้อมออกตัว นับคำสั่ง CALL ก่อนส่งเฟรมสนามที่ LE object 1 `0x64683` แยกจากจำนวนคำขอ `XPutImage` เก็บ PCM จาก default monitor และตรวจ TRACK05 กับเครื่องยนต์ [ตัวตรวจ](evidence/2026-12-12-road-driving-speed/verify_drive.py) · [ปุ่มรอบฐาน](evidence/2026-12-12-scotland-fps-diagnosis/baseline.keys.json)
- โพรบบิลด์จากสำเนา `runner/` แยกเวลาบนนาฬิกา monotonic และ CPU time ของเธรดเกม เวลาฝั่ง guest แบ่งตามจุดเรียกในลูป ROAD และคั่น IRQ7 ออกจากช่วงที่โดนขัดจังหวะ ฝั่งโฮสต์แยก VGA เป็น RGB การเติม XImage, XPutImage/XFlush, รับเหตุการณ์ X11, ส่ง PCM และ sleep ตัวนับ `rate2/4/8` คือจำนวนครั้งที่ frontend refresh ที่อัตรานั้นก่อนตัดสินใจรอบต่อไป [โพรบ](evidence/2026-12-12-scotland-fps-diagnosis/road_timing.h) · [ตำแหน่งที่ติดโพรบและคำสั่งบิลด์](evidence/2026-12-12-scotland-fps-diagnosis/build_probe.py)
- เทียบแบบปรับอัตรากับแบบตรึง 8 คำสั่งต่อ PIT tick ด้วยไบนารีโพรบเดียวกันบน logical CPU 4 เริ่มด้วยข้อมูลส่งต่อ BOINK 219 ไบต์ชุดเดียวกัน โหมดตรึงข้ามเฉพาะการลดหรือเพิ่มอัตราเมื่อจอช้า ทั้งสองรันยังใช้ frontend, ALSA และจังหวะชดเชยเดิม การตรึงอัตราอยู่ในไฟล์บิลด์ทดลอง [โปรแกรมเข้าสนามตรง](evidence/2026-12-12-road-driving-speed/scotland_parent.cpp) · [ข้อมูล BOINK](evidence/2026-12-12-road-driving-speed/scotland-handoff.bin)

## จุดวัดและหลักฐานเดิม

| สิ่งที่วัด | จุดและบริบท |
| --- | --- |
| รอ tick ของสนาม | LE `0x22AFA–0x22AFF` เรียก `0x56E` วนอ่านตัวนับแข่งและเก็บจำนวน tick ต่อเฟรม [หลักฐานเดิม](evidence/2026-12-06-road-drive-call-map/call-sites.asm) |
| HUD, อัปเดตเกม, เตรียมฉาก | LE `0x64683`, `0x64688`, `0x646C8` ติดขอบที่ caller เพื่อใช้กับ CALL ที่ถูกเปลี่ยนปลายทางในชุด C [ดัชนีการวาด](2026-12-08-road-render-inventory.md) |
| ฉากหลัง พื้นถนน สไปรต์ และเอฟเฟกต์ | LE `0x646F5`, `0x64706`, `0x64701/0x64717`, `0x6470B/0x6471C` ตามลำดับ สองช่วงสไปรต์รวมทั้งตัวเดินรายการและรูทีนวาดที่เรียกต่อ [หลักฐานการย้ายตัวเดินรายการเป็น C](2026-12-08-road-sprite-render-c.md) |
| IRQ7 | เริ่มตรง `deliver_pic_interrupt` และจบเมื่อกลับจาก IRQ7 ไปที่อยู่เดิม เวลาส่วนนี้ถูกหักจากจำนวนคำสั่งที่นาฬิกาอุปกรณ์ใช้ แต่ยังใช้เวลาจริงบนเธรดเกม [runner](../runner/protected_mode.cpp#L2064) |
| รีเฟรชและเสียง | frontend วัดเวลารอบจอ 14.285 ms หลังแปลงและส่งภาพ เสียง host วัด `drain_audio` รวมเก็บ DMA ที่พร้อมและส่ง PCM ผ่าน ALSA [frontend](../runner/frontend.cpp#L207) · [ตัวส่งเสียง](../runner/protected_mode.cpp#L528) |

การนับ CALL ของ ROAD วัดการผลิตเฟรมสนามตามจุดตรวจเดิม `XPutImage` อาจเกิดจากเฟรมที่เขียน VGA ไปบางส่วนหรือการ redraw จึงใช้ตัวนับ X11 เพื่ออธิบายต้นทุนเท่านั้น ส่วนเวลา X11 วัดในโปรเซส runner ถึง `XFlush` การวัดแบบนี้ครอบคลุมเวลาที่เส้นทาง X11 ใช้บนเธรดเกมโดยตรง

รอบเทียบเข้าสนามตรงส่งปุ่มรูปแบบเดียวกันตามเวลาจริง รถอยู่คนละตำแหน่งตอนเลี้ยวและปล่อยปุ่ม จึงใช้ผลยืนยันว่า 8× ก็ยังต่ำกว่า 30 FPS และยืนยันลำดับคอขวด ส่วนส่วนต่าง 16.48 กับ 17.61 FPS มีตัวแปรเรื่องภาระของฉากตามตำแหน่งรถร่วมด้วย ตัวนับ `late` ใช้เกณฑ์ของ frontend คือช้ากว่ากำหนดเต็มหนึ่งรอบ VGA (14.285 ms) [ปุ่มแบบปรับอัตรา](evidence/2026-12-12-scotland-fps-diagnosis/adaptive-direct.keys.json) · [ปุ่มแบบตรึง 8×](evidence/2026-12-12-scotland-fps-diagnosis/fixed8-direct.keys.json)

## ผลที่วัด

| รอบ | เฟรม / วินาทีจริง | FPS เฉลี่ย | วินาทีในเกม | ALSA underrun / ไบต์ที่ทิ้ง |
| --- | ---: | ---: | ---: | ---: |
| บิลด์ปกติ เปิดจากเมนู | 489 / 41.036 | 11.92 | 41.038 | 0 / 0 |
| โพรบ เปิดจากเมนู | 492 / 41.022 | 11.99 | 41.024 | 0 / 0 |
| โพรบ เข้าสนามตรง CPU 4 ปรับอัตรา | 676 / 41.021 | 16.48 | 41.024 | 0 / 0 |
| โพรบ เข้าสนามตรง CPU 4 ตรึง 8× | 723 / 41.050 | 17.61 | 41.052 | 0 / 0 |

ทั้งสี่รอบมีเร่ง เลี้ยว และปล่อยปุ่มใน trace และตรวจพบ TRACK05 กับ Engine ในเสียงจากอุปกรณ์ ตัวตรวจคืนสถานะ 1 เพราะทุกชุดยังต่ำกว่า 30 FPS รอบจริงสองชุดได้ผลใกล้กัน ค่า FPS รายช่วงในรอบฐานอยู่ระหว่าง 7.21–23.33 [รายงานรวมพร้อมแฮชไบนารีและผลเสียง](evidence/2026-12-12-scotland-fps-diagnosis/report.json) · [trace เล่นจริงของโพรบ](evidence/2026-12-12-scotland-fps-diagnosis/profile-full.game.trace.gz) · [เวลารายช่วงของโพรบ](evidence/2026-12-12-scotland-fps-diagnosis/profile-full.fps.trace.gz)

| ส่วนที่ทำงานในรอบโพรบที่เปิดจากเมนู | เวลาจริง | สัดส่วนเวลาขับ | CPU ของเธรดเกม |
| --- | ---: | ---: | ---: |
| ตัวจำลอง x86 รวมทุกช่วง | 30.412 s | 74.13% | 30.259 s |
| วาดและเตรียมภาพสนามรวม HUD ในตัวจำลอง | 17.708 s | 43.17% | 17.620 s |
| ในช่วงวาดภาพ เฉพาะสองรอบสไปรต์ | 10.117 s | 24.66% | 10.066 s |
| มิกเซอร์ใน IRQ7 ของตัวจำลอง | 7.602 s | 18.53% | 7.562 s |
| รอ tick แข่งในตัวจำลอง | 1.829 s | 4.46% | 1.821 s |
| รอจังหวะ VGA ใน frontend | 9.493 s | 23.14% | 0.020 s |
| จัดการหน้าต่าง แปลงพิกเซล และส่ง X11 | 1.045 s | 2.55% | 0.934 s |
| ส่ง PCM ไปอุปกรณ์ | 0.018 s | 0.04% | 0.018 s |

รอบโพรบที่เปิดจากเมนูมี 1,108 refresh ที่ 8×, 1,059 ที่ 4× และ 704 ที่ 2× รวมประมาณ 61% ของรอบ refresh ที่ใช้งบต่ำกว่า 8× เมื่อ frontend มาสายเต็มหนึ่งรอบจอสองครั้งติด ตัวรันลดคำสั่งต่อ PIT tick เพื่อให้เวลาของอุปกรณ์ตามเวลาจริงได้ และต้องทันกำหนด 35 รอบจึงเพิ่มอัตราคืนทีละขั้น เมื่อใช้งบต่ำกว่า 8× เกมมีคำสั่งสำหรับสร้างภาพน้อยลงต่อวินาทีของเกม ส่วนรอบตรึง 8× ที่เข้าสนามตรงยังใช้ CPU ของเธรดเกม 11.247 วินาทีในงานสไปรต์ และวิ่งได้ 17.61 FPS [ตัวปรับอัตรา](../runner/protected_mode.cpp#L388) · [เวลาแบบปรับอัตรา](evidence/2026-12-12-scotland-fps-diagnosis/adaptive-direct.fps.trace.gz) · [เวลาแบบตรึง 8×](evidence/2026-12-12-scotland-fps-diagnosis/fixed8-direct.fps.trace.gz)

ข้อสรุปจากการจับเวลาโดยตรงคือจุดที่ใช้ CPU มากที่สุดอยู่ในงานสร้างภาพผ่านตัวจำลอง โดยเฉพาะสไปรต์ และ IRQ7 เป็นงานรองลงมา การลดงบเมื่อรอบจอมาสายเพิ่มข้อจำกัดให้การสร้างเฟรม การแก้ที่ X11 หรือทางออก ALSA มีส่วนของเวลาบนเธรดเกมให้ลดน้อยกว่างานวาดและมิกเซอร์ในตัวจำลอง ข้อมูลรอบตรงยังแยกต้นทุนภายในตัววาดสไปรต์แต่ละกลุ่มไม่ได้

## ทำซ้ำ

Linux x86-64 พร้อม C++17, libx86emu, X11, ALSA, `taskset`, `xprop`, `parec` และ Python ที่มี NumPy เลือก logical CPU เดียวกันสำหรับสองรอบตรง หากเครื่องอื่นไม่มี CPU 4 ให้เลือกหมายเลขที่ใช้ได้แล้วบันทึกไว้ `verify_drive.py` ส่งคีย์เข้าเฉพาะหน้าต่างใหม่ของเกมและปิดเกมเมื่อจับข้อมูลครบ

```bash
timing_e=IMPLEMENTATION_LOG/evidence/2026-12-12-scotland-fps-diagnosis
driving_e=IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed
fps_python=${WRF_TEST_PYTHON:-python3}
candidate="$PWD/build/detach-phase1-survey/play/candidate"
mkdir -p "$PWD/build"
work=$(mktemp -d "$PWD/build/detach-phase1-fps-diagnosis.XXXXXX")
mkdir "$work/game"
cp -a --reflink=auto "$candidate/WorldRal" "$work/game/"
ln -s "$candidate/wrf" "$work/game/wrf"

bash scripts/build_runner.sh "$work/rally"
sha256sum "$work/rally"
"$fps_python" -B "$driving_e/verify_drive.py" "$work/rally" "$work/game" "$work/baseline" --min-fps 30

python3 -B "$timing_e/build_probe.py" "$work/probe" --direct-driver
env -u WRF_DIAG_FIXED_8 taskset -c 4 "$fps_python" -B "$driving_e/verify_drive.py" \
    "$work/probe/scotland-parent" "$work/game" "$work/adaptive-direct" --direct --min-fps 30
WRF_DIAG_FIXED_8=1 taskset -c 4 "$fps_python" -B "$driving_e/verify_drive.py" \
    "$work/probe/scotland-parent" "$work/game" "$work/fixed8-direct" --direct --min-fps 30
env -u WRF_DIAG_FIXED_8 "$fps_python" -B "$driving_e/verify_drive.py" \
    "$work/probe/rally" "$work/game" "$work/profile-full" --min-fps 30
python3 -B "$timing_e/summarize.py" "$work/baseline" "$work/adaptive-direct" \
    "$work/fixed8-direct" "$work/profile-full"
```

ตัวตรวจเขียน `drive-report.json` ก่อนคืนสถานะผิดพลาดเมื่อค่าต่ำกว่า 30 FPS หรือมีปัญหาเสียง จึงรันแต่ละคำสั่งและอ่านรายงานต่อได้ จุดจับภาพรอบฐานอยู่ประมาณ 6 วินาทีหลังส่ง Up ขณะเร่ง ก่อนส่ง Right จับจาก drawable X11 ขนาด 320×200 [ภาพขณะเร่ง](evidence/2026-12-12-scotland-fps-diagnosis/scotland-accelerating.png) · [trace รอบฐาน](evidence/2026-12-12-scotland-fps-diagnosis/baseline.game.trace.gz)

## ทางแก้ที่ควรคุยก่อนลงมือ

1. วัดแยกรอบสไปรต์และตัววาดสี่กลุ่มของ ROAD ได้แก่ วัตถุ ผนัง ตัวถังรถ และ HERO/เอฟเฟกต์ แล้วเลือกตัวที่ใช้ CPU มากที่สุดมารันบนโฮสต์ก่อน ชุด LE2C ย้ายการเตรียมรายการและเลือกตัววาดเป็น C แล้ว ส่วนสี่รูทีนปลายทางยังถูกเรียกผ่านตัวเชื่อม i386 มีชุดจับพิกเซลสำหรับตรวจลำดับซ้อนและการตัดขอบ ใช้เทียบพิกเซลกับชุดเดิมและทดสอบ FPS เกม และเสียงผ่าน `--play` หลังเปลี่ยน [ตัวเดินรายการและจุดเข้าตัววาดสี่กลุ่ม](2026-12-08-road-sprite-render-c.md#รายการวาดและลำดับ) · [ชุดตรวจพิกเซล](2026-12-08-road-sprite-render-c.md#ผลตรวจรับใน-dosbox)
2. แยกเวลา PIT ภาพ และเสียงจากจำนวนคำสั่ง x86 ถ้าต้องการแก้การพึ่งกันของระบบเวลาไว้รองรับเฟส 2 ด้วย แนวนี้ต้องตรวจเวลาจริงของเกม การรับปุ่ม และจังหวะ PCM หลังเปลี่ยน และยังต้องลดต้นทุนสร้างภาพต่อเฟรมเพื่อให้ถึง 30 FPS [จุดเชื่อมปัจจุบัน](../runner/protected_mode.cpp#L545) · [แนวทางในแผน](DETACH_DOS_PLAN.md#12-ทำให้ฉากขับ-scotland-เล่นได้ที่-30-fps)

งานรอบนี้จบที่การวัดและวิเคราะห์ โพรบกับตัวเลือกตรึง 8× อยู่ในบิลด์ทดลอง เตรียมไว้ใช้ซ้ำหลังเลือกวิธีแก้
