# เฟส 1 ข้อ 1.4 · ตรวจ High Scores และ Scotland จากบิลด์เดียวกัน

ใช้เกม C ทั้ง 10 EXE ที่ประกอบใหม่จาก ZIP และผ่านการเทียบแฮชของข้อ 1.3 ตารางคะแนนและ SETUP.CFG ตรงกับชุดอ้างอิง ตรวจทั้งสองเส้นทางจาก RALLY ด้วย `--play` ในชุดทำงานที่รวมตัววาดสนามแบบแยกเธรด [อินพุตและบัญชีแฮช EXE](evidence/2026-12-13-detach-high-scores/candidate.manifest.json) · [การเตรียมรากเกม](2026-12-13-detach-high-scores.md#ทำซ้ำจาก-checkout) · [ที่มาของตัววาด](2026-12-13-road-sprite-threads.md)

## เก็บ PCM ระหว่างการเล่นจริง

ก่อนรอบนี้ `WRF_ROAD_PCM` เปิดไฟล์เฉพาะจุดตรวจเสียงของ ROAD ตัวเลือก `--play` ส่ง PCM ไป ALSA และรายงานจำนวนตัวอย่างอยู่แล้ว จึงเพิ่มเงื่อนไขใน `run_road` ให้ฉากขับบันทึก PCM ลงพาธที่ระบุเมื่อเล่นผ่านหน้าต่าง `drain_audio` เขียนบล็อกเดียวกับที่ส่งเข้า `AudioOutput::submit` ก่อนส่งให้ ALSA ตัวอย่างที่บันทึกเป็น U8 โมโน 22,222 Hz ตัวตรวจยังบันทึกเสียงจาก default monitor ที่ 48,000 Hz เป็น S16LE โมโน [แพตช์](evidence/2026-12-13-detach-joint-check/interactive-pcm.patch) · [ทางส่ง PCM](../runner/protected_mode.cpp) · [ตัวตรวจการขับ](evidence/2026-12-12-road-driving-speed/verify_drive.py)

อัตราเฟรมใช้จำนวนเฟรมสนามที่ส่งออกหารด้วยเวลาจริง วัดหลังจุดพร้อมออกตัวจนจบช่วงขับ ตัวนับใน trace เป็นยอดสะสม จึงใช้ผลต่างของจำนวนเฟรมและเวลาระหว่างสองบรรทัดเพื่อคำนวณแต่ละช่วง เกณฑ์ข้อ 1.2 คือเฉลี่ย 30 FPS ขึ้นไป รับเร่ง เลี้ยว ปล่อยปุ่มได้และเสียงต่อเนื่องตลอดการขับอย่างน้อย 30 วินาทีของเกม

## วิธีทดสอบซ้ำ

เตรียม `out/play/candidate` จาก ZIP และไฟล์คะแนนตาม [ขั้นตอนของข้อ 1.3](2026-12-13-detach-high-scores.md#ทำซ้ำจาก-checkout) ติดตั้งไลบรารีบิลด์และเครื่องมือหน้าต่างกับเสียงตามที่ระบุในหน้านั้น ใช้ Python 3.11 ขึ้นไปที่มี NumPy และ default audio monitor ที่จับเสียงเกมได้ จากนั้นรันจาก checkout ของ `detach-dos` ที่มีการแก้ตัววาดตามบันทึก

```sh
py=${WRF_TEST_PYTHON:-python3}
bash scripts/build_runner.sh "$out/joint-runner"
"$py" -B IMPLEMENTATION_LOG/evidence/2026-12-13-detach-joint-check/verify_joint.py \
    "$out/joint-runner" "$out/play/candidate" "$out/joint"
```

ตัวตรวจทำสำเนาข้อมูลเกมสำหรับการเล่น เก็บแฮชของไฟล์ตั้งต้น แล้วเปิด High Scores และ Scotland ทีละเส้นทางด้วย runner ตัวเดียว เมื่อจบให้ดู `joint.json` สำหรับผลรวมและ FPS รายช่วง ดู `high-scores/result.json` สำหรับการอ่าน Esc ดู `scotland/drive-report.json` สำหรับปุ่ม เวลา และเสียง ตัวตรวจคืนรหัส 1 เมื่อเกณฑ์ข้อใดข้อหนึ่งไม่ผ่าน เก็บทั้ง `scotland/road-guest.u8` และ `scotland/road-monitor.s16` ไว้ในรอบนั้น [สคริปต์ตรวจร่วม](evidence/2026-12-13-detach-joint-check/verify_joint.py)

## การขับรอบแรก

ก่อนเปิดทางบันทึก PCM ให้โหมดเล่นจริง ได้ 944 เฟรมในเวลาเครื่อง 41.022 วินาที เฉลี่ย 23.01 FPS เวลาเกมเดิน 41.024 วินาที กดเร่ง เลี้ยว และปล่อยได้ ตรวจพบ TRACK05 และเครื่องยนต์บนอุปกรณ์ ALSA รายงาน underrun และ dropped เป็นศูนย์ [รายงานรอบแรก](evidence/2026-12-13-detach-joint-check/first-drive.json)

## ผลจากบิลด์เดียวกัน

runner SHA-256 `2a37d01efd6440cb65668c580a8ba0abc9a81625d17d2ce7a6f8cad2e6f0058a` ผ่าน High Scores สามครั้ง แล้วเปิดผ่าน Rookie นักขับ และชื่อไปถึง Scotland การคืนสถานะ 1 ของตัวตรวจมาจากเกณฑ์ FPS ข้อเดียว [บัญชีไฟล์อินพุต](evidence/2026-12-13-detach-joint-check/game-inputs.json) · [ผลรวมและเฟรมรายช่วง](evidence/2026-12-13-detach-joint-check/joint.json) · [ข้อความจากตัวตรวจ Scotland](evidence/2026-12-13-detach-joint-check/scotland.log)

| จุดตรวจ | ผล |
| --- | --- |
| High Scores | กด Esc 250.3, 250.2 และ 250.3 ms รอบแรกกับรอบสามปล่อยก่อนเกมอ่าน ทั้งสามรอบกลับเมนูหนึ่งครั้งและเลื่อนลงขึ้นได้ ภาพเมนูตรงกับก่อนเข้า [ผล](evidence/2026-12-13-detach-joint-check/scores.json) · [trace](evidence/2026-12-13-detach-joint-check/scores.trace.gz) |
| การขับ | 948 เฟรมใน 41.006 วินาทีจริง เฉลี่ย **23.12 FPS** ช่วงวัดรายวินาทีอยู่ที่ 18.00–24.13 FPS เวลาเกมเดิน 41.009 วินาที รับเร่ง เลี้ยว และปล่อย [รายงาน](evidence/2026-12-13-detach-joint-check/scotland.json) · [ปุ่มจาก X11](evidence/2026-12-13-detach-joint-check/race-keys.json) · [trace ของเกม](evidence/2026-12-13-detach-joint-check/scotland.trace.gz) |
| เสียง | พบ TRACK05 กับเครื่องยนต์พร้อมกันในเสียงที่จับจากอุปกรณ์ มี underrun และ dropped เป็นศูนย์ในช่วงขับ PCM ดิบ 1,052,488 ไบต์ โดยแฮชของ 1,043,780 ไบต์แรกตรงกับยอดที่ ALSA รับ ณ จุดตรวจสุดท้าย (`823b5fc5`) เก็บความละเอียดเดิมทั้งสองทางพร้อมหัว WAV สำหรับฟังซ้ำ [DMA จากเกม](evidence/2026-12-13-detach-joint-check/road-dma.wav) · [เสียงจากอุปกรณ์](evidence/2026-12-13-detach-joint-check/road-speaker.wav) |

ภาพ 320×200 จาก X11 จับที่ตารางคะแนน Rookie ก่อนกด Esc ครั้งแรก ที่เมนูหลังกลับครั้งแรก และที่ Scotland หลังเริ่มเร่งราวหกวินาทีขณะขึ้น LAP 1/4 ข้อ 1.4 ยังเปิดอยู่จนกว่าการขับผ่าน 30 FPS ตามแผน [High Scores](evidence/2026-12-13-detach-joint-check/high-scores.png) · [เมนูหลังกลับ](evidence/2026-12-13-detach-joint-check/returned-menu.png) · [Scotland](evidence/2026-12-13-detach-joint-check/scotland.png)
