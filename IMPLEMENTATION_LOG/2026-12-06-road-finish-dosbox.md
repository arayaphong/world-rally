# ROAD.EXE · จบการแข่งขัน Scotland และคืนผลให้ RALLY ใน DOSBox

รันจากเมนูของ `RALLY.EXE` ผ่าน BOINK ฉบับ C แล้วให้ DOSBox ส่งปุ่มคันเร่งอัตโนมัติ ตัวทดสอบใช้ไบนารี ROAD ชุด WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` และ RALLY ชุดเดียวกัน SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` แพตช์เฉพาะสำเนาทดสอบ ใช้ DOSBox Staging 0.83.1 (8888e) [โครงสร้าง ROAD แบบ LE](2026-12-06-road-le.md) · [เส้นทางคืนผลเดิม](2026-12-02-road-race-flow.md)

## สถานะเริ่มต้นและจุดตรวจ

| จุด | LE object 1 offset | ตำแหน่งไฟล์ | สิ่งที่ทำหรือสังเกต |
| --- | --- | --- | --- |
| จุดหลังไฟเขียว | `0x59C32` | `0x67A32` | โปรแกรมโหลดสนามและจัดรถแล้ว โพรบยืนยันว่ารถทั้งแปดคันอยู่รอบ 0 และยังไม่มีอันดับจบ แล้วนำค่ารอบสุดท้ายจาก `[0x5954E]` ไปใส่ตัวนับรอบ `car+0xA2` ของแต่ละคันหนึ่งครั้ง |
| นับเส้นและลงอันดับ | `0x51BC3` | `0x5F9C3` | โพรบทำคำสั่งเขียนอันดับเดิมก่อนบันทึกเหตุการณ์ ROAD ใช้ระยะบนสนามเพิ่มเลขรอบเอง และเข้าจุดนี้เมื่อจำนวนรอบเกินค่ารอบสุดท้าย เก็บสล็อตรถ เลขรอบ อันดับ แฟล็ก เวลารวม และเวลารอบดีที่สุด |
| เขียนผลก่อนออก | `0x59583` | `0x67383` | เรียกรูทีนสรุปผลเดิมที่ file offset `0x3251D` ก่อนบันทึกเหตุการณ์ไปยัง `FINISH.BIN` รูทีนเดิมเป็นผู้เรียงผล เขียนบล็อก VGA และตั้งค่าทางออก |
| RALLY อ่านผล | — | `0x0E99` ใน RALLY | โพรบเรียกตัวคัดลอกเดิมที่ MZ image offset `0x08FD` แล้วจับทั้ง `A000:FA00` และบัฟเฟอร์ของ RALLY ที่ `DS:0610` ก่อนให้ RALLY เลือกสถานะถัดไป |

ตัวเตรียมเพิ่มโพรบ ROAD ในเพจสุดท้ายของ LE ตรวจไบต์ก่อนแพตช์และตรวจว่า hook ไม่ทับ fixup ส่วนโพรบ RALLY อยู่ต่อท้าย MZ ภายในหน่วยความจำที่ตัวเรียกคงไว้ อินพุตคือ Scotland จากเมนูเดิม เมื่อ DOSBox อ่าน `TRACK05.WAV` แล้วรอ 8 วินาทีจึงส่ง `KP_Up` ไปยังหน้าต่างของโปรเซสทดสอบ [จุดคำสั่ง ROAD](evidence/2026-12-06-road-finish-dosbox/road-finish-sites.asm) · [จุดอ่านคืนของ RALLY](evidence/2026-12-06-road-finish-dosbox/rally-readback.asm) · [โพรบ ROAD](../tools/decomp/tests/road_finish_probe.S) · [โพรบ RALLY](../tools/decomp/tests/rally_road_result_probe.S)

## ผลรอบแรก

- ROAD ตั้งต้นจากรอบ 4 แล้วบันทึกทางจบเดิมให้รถทั้งแปดคันเมื่อผ่านเส้นและนับเป็นรอบ 5 ภายใน ผู้เล่นจบอันดับ 8 เวลารวมและเวลารอบดีที่สุดเป็น 576 tick ทั้งคู่ ค่าจากเหตุการณ์ลงอันดับตรงกับระเบียนผู้เล่นในบล็อกที่ RALLY รับ [เหตุการณ์และผลเรียงอันดับ](evidence/2026-12-06-road-finish-dosbox/first.json) · [ข้อมูลดิบจากโพรบ ROAD](evidence/2026-12-06-road-finish-dosbox/first-trace.bin)
- บล็อก 219 ไบต์จาก VGA ตรงทุกไบต์กับบัฟเฟอร์หลัง RALLY คัดลอก มี selector `FFFFFFFFh`, magic `12345678h` และ transition `6` ที่ offset `0xCB` จากนั้น DOSBox อ่าน `HISCORE\HISORT.EXE` แล้ว `GO\GOV.EXE` ตามลำดับ [บล็อก VGA](evidence/2026-12-06-road-finish-dosbox/first-road.out) · [บัฟเฟอร์ RALLY](evidence/2026-12-06-road-finish-dosbox/first-rally.out)
- เฟรม `YOU LOSE!` มาจาก frame index `3470` นับจากศูนย์ของ `initial/capture/video0001.avi` เป็น VGA RGB 320×200 SHA-256 `cdfdb0fe2cc55573c9c3b841dca351f833dcb000712528d7583963ad559b24ef` จับก่อนเปลี่ยนไปฉากถัดไป [ภาพขณะ ROAD แสดงผล](evidence/2026-12-06-road-finish-dosbox/scotland-finished.png)

เวลาที่วัดเป็นช่วงขับจากสภาพทดสอบในรอบสุดท้าย ขอบเขตของผลชุดนี้คือทางจบปกติกรณีได้อันดับ 8 และการส่งผลต่อให้ RALLY

รอบทำซ้ำครั้งแรกได้แฟ้มผลครบจากทั้งสองโปรแกรมและข้อมูลตรงกัน 219 ไบต์ ผู้เล่นได้อันดับ 8 ด้วยเวลา 570 tick ตัวรันจบด้วยสถานะ 143 ก่อนออกไฟล์สรุป และ log มีรายงาน illegal read หลังแฟ้มผลถูกเขียน ระบุตำแหน่งโปรแกรมที่อ่านผิดจากบันทึกรอบนี้ไม่ได้ จึงแยกจุดจบหลักของชุดตรวจไว้ที่การอ่าน `HISORT.EXE` หลังได้รับบล็อกผล ส่วนการเฝ้าต่อถึง `GOV.EXE` เรียกด้วย `--verify-gov` [ผลที่เก็บได้จากรอบที่หยุดกลางทาง](evidence/2026-12-06-road-finish-dosbox/interrupted-recheck.json)

รอบยืนยันจุดคืนผลผ่าน ตัวทดสอบเห็นเหตุการณ์ข้ามเส้นครบแปดคัน ผู้เล่นอันดับ 8 และ 562 tick ทั้งเวลารวมและรอบดีที่สุด ตำแหน่งกับเวลาตรงกันระหว่างที่ ROAD ลงอันดับและระเบียนที่ RALLY รับ บล็อกสองฝั่งตรงกันครบ 219 ไบต์ พร้อม transition `6` ในรอบเดียวกัน DOSBox อ่าน `HISORT.EXE` และพบ `GOV.EXE` ถัดมาในช่วงตรวจเดียวกัน log ช่วงที่ตรวจไม่มีรายงาน illegal read หรือ write [ผลยืนยัน](evidence/2026-12-06-road-finish-dosbox/hisort-recheck.json) · [บล็อก VGA](evidence/2026-12-06-road-finish-dosbox/recheck-road.out) · [บัฟเฟอร์ RALLY](evidence/2026-12-06-road-finish-dosbox/recheck-rally.out)

## ทำซ้ำ

ใช้ชุดเกม WAV ที่เตรียมแล้ว, BOINK ฉบับ C ที่ผ่านเฟส 1.3.8, GNU Binutils, Python และ DOSBox ที่เปิดหน้าต่างภายใต้ X11/XWayland ระบุไดเรกทอรีผลลัพธ์ชื่อใหม่ สคริปต์ตรวจแฮช สร้างสำเนาเกม ตั้งอินพุต และรายงานเหตุการณ์ลงอันดับ บล็อกผล และลำดับไฟล์ที่ DOSBox อ่าน [สคริปต์รัน](../tools/decomp/tools/check_road_finish_dosbox.py)

```sh
mkdir -p build/road/phase-1-3-9/finish
python3 -B tools/decomp/tools/check_road_finish_dosbox.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/dosbox-1-3-8/verified/BOINK.EXE \
  build/road/phase-1-3-9/finish/hisort-recheck
```
