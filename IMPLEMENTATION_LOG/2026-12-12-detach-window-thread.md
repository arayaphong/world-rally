# แยกเธรดหน้าต่าง X11 และคีย์บอร์ดออกจาก rally

12 ธันวาคม 2026 (Asia/Bangkok) · งานทดลองในข้อ 1.2 ของ `detach-dos` บน HEAD `b147d0e2` ต่อจากชุด runner ที่วัดได้ 11.92 FPS เป้าหมายรอบนี้คือให้หน้าต่างรับอินพุตและแสดงเฟรมควบคู่กับเธรดเกม แล้วตรวจเมนูและ Scotland ด้วยตัววาดเดิม [ขอบเขตจากการอ่านโค้ด](2026-12-12-detach-thread-review.md) · [ผลวัดก่อนแยกเธรด](2026-12-12-scotland-fps-diagnosis.md#ผลที่วัด)

## สิ่งที่แก้

- `Frontend` สร้างเธรดที่ถือ Display, XImage และสถานะปุ่มจริง เธรดนี้รอ X11 socket หรือ `eventfd` จากเธรดเกม เธรดเกมถ่ายสำเนาดัชนีพิกเซล 320×200 พร้อม DAC และ pixel mask แล้วส่งผ่านช่องเก็บเฟรมล่าสุด เธรดหน้าต่างแปลง RGB และวาดด้วยทาง XImage เดิม เฟรมที่ใช้ยืนยันจุดตรวจแบบ trace รอ `XSync` ก่อนเกมพิมพ์ `x11_*_presented` [โค้ดหน้าต่าง](../runner/frontend.cpp) · [แพตช์จากซอร์สก่อนรอบนี้](evidence/2026-12-12-detach-window-thread/runner-thread.patch)
- เธรดหน้าต่างจัดการปุ่มซ้ำและปล่อยปุ่มเมื่อเสียโฟกัส คิวรับ make/break และ prefix `E0` ภายใต้ล็อกเดียว เธรดเกมดึงคิวเป็นชุดใน `refresh()` แล้วให้พอร์ตคีย์บอร์ดอ่านคิวของเธรดเกมเอง `pause_input()` ล้างคิวทั้งสองฝั่ง การปิดหน้าต่างหรือ X11 ล้มเหลวส่งเหตุออกมาทางเธรดเกม หลังออกจากเกม RAII ปลุกและรอเธรดหน้าต่างจบ [อินพุตและการส่งต่อข้อผิดพลาด](../runner/frontend.cpp) · [ตัวอ่านคีย์ฝั่ง guest](../runner/protected_mode.cpp)
- เมื่อ Scotland พร้อมออกตัว `ROAD.EXE` ส่งเฟรมหลัง presenter ที่ LE `0x64683` คืนที่ `0x64688` โดยทำเครื่องหมายเมื่อเข้า CALL จริง จุดคืนเดียวกันเป็นปลายทาง branch ข้ามในช่วงต้นฉากด้วย การเปลี่ยน DAC ระหว่างสองเฟรมใช้ดัชนีพิกเซลจากเฟรมสมบูรณ์ล่าสุด จึงแสดงเฟดหรือสีที่เปลี่ยนได้แม้เกมกำลังเขียนเฟรมถัดไป ตัวนับ `road_frames` ยังคงนับที่จุดเรียกเดิมเพื่อเทียบกับผลก่อนหน้า [จุดเข้าและจุดคืนใน LE](evidence/2026-12-08-road-present-c/present-sites.asm#L10) · [การเปลี่ยนพาเลตสนามและเฟด](2026-12-08-road-palette-c.md#ข้อมูลและพฤติกรรม)
- เธรดเกมยังเรียก `drain_audio()` และรักษารอบ VGA/PIT กับจังหวะชดเชยเดิมผ่าน `Frontend::refresh()` การตรวจรอบที่มาสายวัดจากจังหวะฝั่งเกมหลังส่งงานให้เธรดหน้าต่าง `build_runner.sh` บิลด์ด้วย C++17 และ `-pthread` [สคริปต์บิลด์](../scripts/build_runner.sh)

## ผลที่ตรวจได้

| การตรวจ | ผล |
| --- | --- |
| เปิดชุด LE2C ผ่าน `--play` | ถึง Scotland และขับ 41.038 วินาทีจริง ตรงกับ 41.038 วินาทีในเกม มี 724 เฟรมสนาม เฉลี่ย **17.64 FPS** เทียบกับ **11.92 FPS** ของผลวัดก่อนหน้า |
| คีย์และเสียงระหว่างขับ | เกมรายงานเร่ง เลี้ยว และปล่อยคันเร่ง ตรวจพบ TRACK05 กับเสียงเครื่องยนต์ในเสียงจากอุปกรณ์ ALSA รายงาน underrun 0 และทิ้ง 0 ไบต์ |
| หน้าต่างและคีย์ในชุดอ้างอิง | ตอนสร้างหน้าต่างพบ 2 เธรดก่อน ALSA เริ่ม ตรวจเฟดสองโลโก้และเมนู 320×200 ปุ่ม Down/Up ขยับทีละครั้งและคืนสีไฮไลต์เดิม การเสียโฟกัสปล่อยคีย์ค้าง ทดสอบ `WM_DELETE_WINDOW` จบด้วยสถานะ 0 |
| เปลี่ยนพาเลตและปิดเธรด | เฟรมแดงเปลี่ยนเป็นเขียวด้วย DAC อย่างเดียว แม้ VGA ใน RAM เปลี่ยนไปแล้ว และเปลี่ยนเป็นน้ำเงินหลังเผยแพร่เฟรมถัดไป `WM_DELETE_WINDOW` ทำให้ destructor รอจนเธรดจบและโปรแกรมคืน 0 |
| เริ่มรันโดยไม่มี DISPLAY | ส่งข้อผิดพลาดจากเธรดหน้าต่างกลับมาที่เกมและจบด้วยสถานะ 1 ภายในเวลาทดสอบ |

ชุด C ใช้ `ROAD.EXE` SHA-256 `3944f6fdcbd8cd46d61cd93e9a4113f40f8ab273e4142be0fae4dd5da4c977c7` บิลด์สุดท้าย ELF SHA-256 `f27ad864448bbd4a3d520b16bb8997c80517b0d98f60f2dcaea49e872c739c7d` ตัวนับเฟรมอยู่ก่อน CALL ของ presenter ตามวิธีเดิม ค่านี้ใช้เทียบอัตราผลิตเฟรมสนามของสองรอบ การตรวจ 30 FPS ยังเปิด [ผล Scotland](evidence/2026-12-12-detach-window-thread/scotland-drive.json) · [trace Scotland](evidence/2026-12-12-detach-window-thread/scotland.game.trace.gz) · [แฮชบิลด์และ EXE](evidence/2026-12-12-detach-window-thread/inputs.sha256) · [ผลเมนูอ้างอิง](evidence/2026-12-12-detach-window-thread/reference-x11.log) · [trace เมนู](evidence/2026-12-12-detach-window-thread/reference.game.trace.gz) · [ผลเมื่อไม่มี DISPLAY](evidence/2026-12-12-detach-window-thread/no-display.log)

ภาพ Scotland มาจาก drawable ขนาดจริง 320×200 ตัวตรวจจับภาพแรกประมาณหกวินาทีหลังส่ง Up ก่อนส่ง Right และจับภาพหลังปล่อย Up อีกครั้ง จุดจับเมนูอ้างอิงอยู่หลังยืนยัน `x11_menu_presented` ก่อนทดสอบคีย์ [ภาพขณะเร่ง](evidence/2026-12-12-detach-window-thread/scotland-accelerating.png) · [ภาพหลังปล่อยคันเร่ง](evidence/2026-12-12-detach-window-thread/scotland-driving.png) · [ลำดับปุ่ม](evidence/2026-12-12-detach-window-thread/scotland-keys.json) · [ภาพหน้าเมนูอ้างอิง](evidence/2026-12-12-detach-window-thread/reference-menu.png)

บิลด์ทดลองชุดแรกทำได้ 17.65 FPS ผ่านเส้นทาง Scotland หลังเพิ่มทางเปลี่ยนพาเลตและส่งข้อผิดพลาดพ้น callback ของ x86emu จึงเล่นซ้ำกับบิลด์สุดท้าย ตัวตรวจ DAC รอบแรกเรียก `XGetImage` ขณะที่ยังไม่ได้ตรวจว่า drawable เป็น `IsViewable` และพบ `BadMatch` รอบซ้ำให้รอทั้งสถานะ `IsViewable` และการยืนยันเฟรมจากเธรด X11 ก่อนอ่านพิกเซล แล้วผ่านทั้งสามสีและการปิด [ผลบิลด์แรก](evidence/2026-12-12-detach-window-thread/first-thread-drive.json) · [ผลตัวตรวจ DAC รอบแรก](evidence/2026-12-12-detach-window-thread/palette-first-attempt.log) · [ผลตัวตรวจ DAC หลังแก้](evidence/2026-12-12-detach-window-thread/palette-worker.log)

## ทำซ้ำ

ใช้ Linux x86-64 ที่มี X11/XWayland, libx86emu, libX11, ALSA, `xprop`, `parec` และ Python ที่มี NumPy ใช้รากเกมที่จัดไว้ในบันทึกสำรวจ สคริปต์จับภาพและเสียงเปิดหน้าต่างทีละเกม เลือกไดเรกทอรีผลใหม่ทุกครั้ง

```bash
e=IMPLEMENTATION_LOG/evidence/2026-12-12-detach-window-thread
candidate=build/detach-phase1-survey/play/candidate
reference=build/detach-phase1-survey/play/reference
out=build/detach-window-thread-recheck
bash "$e/replay.sh" "$candidate" "$out"
python3 -B "$e/check_palette_worker.py"
python3 -B scripts/verify_runner.py --runner "$out/rally" --game-root "$reference" --step 3.3
```

`replay.sh` สร้างเกมสำเนา บิลด์ runner แล้วเปิด RALLY ผ่าน `--play` ตรวจ Rookie นักขับ ชื่อ AAA เร่ง เลี้ยว ปล่อยคันเร่ง จับเสียงจากอุปกรณ์ และส่ง `WM_DELETE_WINDOW` ผลที่คาดคือภาพ X11 320×200 และรายงานเฟรม เวลาเกม และเสียง ผลต่ำกว่า 30 FPS ยังพิมพ์แยกจากผลการทำงานของเธรด ตัวตรวจพาเลตแสดงแดง แล้วเปลี่ยนเป็นเขียวจาก DAC อย่างเดียวแม้ RAM ถูกเขียนดัชนีสีน้ำเงินไปแล้ว และแสดงน้ำเงินหลังส่งเฟรมถัดไป สุดท้ายตรวจการคืนจากการปิดหน้าต่าง ตัวตรวจเมนูอ้างอิงตรวจสีพื้นหลังและการกดปล่อยลูกศร รวมทั้งกรณีเสียโฟกัส [สคริปต์เล่นซ้ำ](evidence/2026-12-12-detach-window-thread/replay.sh) · [ตัวตรวจพาเลตและการปิดเธรด](evidence/2026-12-12-detach-window-thread/check_palette_worker.py) · [ที่มาของชุดเกม](2026-12-12-detach-phase1-survey.md#ทำซ้ำจากรากโปรเจกต์)
