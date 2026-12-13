# BOINK · ตัวเล่น MOD และผลเทียบใน DOSBox

ตรวจ `WorldRal/GO/BOINK.EXE` จากชุดพร้อมเล่น SHA-256 `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` ด้วย REA 6.10.1 และ GNU objdump บน ELF ที่แปลงจาก LE ฐาน `0x10000` SHA-256 `0dd1322c808be0ab45022b069beb787f36c6b38fda4bf111a40a9180f7747c32` ใช้ผล REA เดิม `ev_2d3803e71dcb5c92967b8a6d9b9fcd7f7d90b839fe57792569a7ed1240453b99` สำหรับการอ่านแถวและ `ev_d903ecca61e82f2821afa4ad4aed4f9b9f6447072fa517cca3232bffbc7a0ca9` กับ `ev_28b5b56d09d87bbda8b2fedcc4a8f6420a53c6465629b7ade884ef83de0cc7e9` สำหรับ dispatch แต่ละ tick ตำแหน่งใน EXE ของ LE object offset ที่อ้างถึงได้จาก ELF address ลบ `0x10000` และบวก `0x6600` [หลักฐาน REA เดิม](../2026-12-05-boink-coverage/indirect-transfers.rea.json) · [ตารางคำสั่ง](tracker-dispatch.csv) · [assembly จุดสำคัญ](tracker-control-points.asm)

## สิ่งที่ยืนยันจากไบนารี

- ภายใต้ `C:\WRF` ต้นฉบับเปิด `..\spl\coffee2.mod` จึงใช้ `C:\SPL\COFFEE2.MOD` ในชุดทดสอบ โฟลเดอร์ `wrf/SPL` จากแทร็กข้อมูลในชุดพร้อมเล่นไม่มีไฟล์นี้ ไฟล์ `.MOD` 11 ไฟล์ในนั้นมี header `M.K.` แต่แถวแพตเทิร์นว่าง ใช้เก็บ sample เสียงของเกม [หลักฐานพาธและโหมดเสียงเดิม](../2026-12-05-boink-coverage/audio-modes.md)
- `0x68ADA–0x68AE3` อ่าน finetune สี่บิตล่างเป็นค่ามีเครื่องหมายและ `0x69467–0x6946D` คัดลอกไปยังสถานะช่องเสียง แหล่งคาบที่ `0x693ED` และแหล่งความถี่ของตัวผสมทั้งสองแบบอ่านจากคาบตัวโน้ตและผลเอฟเฟกต์ ไม่พบการนำค่า finetune ในช่องมาใช้ในทางเหล่านั้น กรณีสังเคราะห์ตั้ง finetune `7` แล้ววัดได้ประมาณ 264 Hz ทั้งสองฝั่งสำหรับคาบ 428
- ตาราง tick แรกอยู่ที่ `0x69595` และ tick ถัดไปที่ `0x69615` ตารางย่อยคำสั่ง `E` อยู่ที่ `0x695D5` และ `0x69655` ปลายทางของ `8`, `E0`, `E3–E5`, `E7–E8`, `ED–EF` เป็น `RET` ทั้งสองช่วง ที่ `0x69972`, `0x69A40` และ `0x69A78` มีคำสั่งหลัง `RET` สำหรับ E5, ED และ EE ตารางกระโดดส่งไปที่ `RET` ก่อนบล็อกเหล่านั้น
- `0x6947E–0x69487` เก็บพารามิเตอร์ล่าสุดที่มีค่า และ `0x69715` กับ `0x6973A` ใช้พารามิเตอร์ที่จำไว้เลื่อนคาบลงถึง 28 หรือขึ้นถึง 856 ตามทิศทาง `0x69760` และ `0x69771` แยกความเร็วกับคาบเป้าหมายของ tone portamento การตั้งโน้ตใหม่ของเอฟเฟกต์ 3 ข้ามการรีเซ็ตตำแหน่ง sample ตามแขนง `0x69423–0x69426`

## การเปลี่ยนแปลงและผล

ตัวเล่น C ยอมรับ metadata finetune ของเครื่องดนตรีและข้ามคำสั่งที่ dispatch ไปยัง `RET` ตามข้อมูลข้างต้น แล้วเติม arpeggio, tone portamento, vibrato, tremolo, FX ผสม, fine slides, pattern loop และ note cut ให้ใช้สถานะรายช่องและพารามิเตอร์เดิมที่จำไว้ ครอบคลุม handler ที่ตารางเดิมเข้าถึงได้ ข้อมูล sample และ index ยังตรวจขอบเขตตามขนาดไฟล์และบัฟเฟอร์ C [ซอร์สตัวเล่น MOD](../../../tools/decomp/src/dos/boink_tracker.c)

ทดสอบบน DOSBox Staging `0.83.1-8888e` SHA-256 `95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24` เทียบกับ C รุ่นทดลอง SHA-256 `e97ca01938ac526209b22859be54ab3c43ba4eff86e7965370945c767a840fcd` โพรบ DOS ใช้ Mode 13h และบล็อก Scotland 219 ไบต์ เปิด GF1 ที่ `240h` IRQ 7 DMA 3 ปิด Sound Blaster ฝั่ง emulator และตั้งจำนวนช่องเอฟเฟกต์เป็นศูนย์ จึงวัดเสียงจากโน้ตสังเคราะห์ได้โดยตรง วัด pitch ของสัญญาณช่องซ้ายจากระยะระหว่างขอบขึ้นหลังเริ่มโน้ต และใช้ RMS ตรวจ tremolo กับ note cut

ทดสอบผ่าน 10 คู่ ได้แก่ finetune, arpeggio, tone portamento, vibrato กับ tremolo, คำสั่ง no-op, fine slides, note cut กับ retrigger และ offset, pattern loop, pattern delay ที่ปลายทางเป็น `RET`, และการข้ามลำดับกับเปลี่ยน tempo ทุกรอบจบ DOS 0 และเทียบภาพ VGA ตอนคืนกับบล็อกส่งต่อได้ตรงกัน การวัดเสียงครอบคลุมช่วงที่ระบุในรายงานตามเอฟเฟกต์ แต่ละคู่ยังเก็บหน้าต่างสัญญาณให้ตรวจซ้ำได้ [รายงานคู่ทดสอบ](tracker-cases-v2.json)

ฉบับ C ก่อนแก้ SHA-256 `b0e208bad07d5c18d79fca512186d22af9454a09563b6668fd01f6a9525c8319` คืน DOS 3 สำหรับ finetune, arpeggio และคำสั่ง no-op ขณะที่ต้นฉบับคืน 0 รอบพัฒนารุ่นแรกที่ทำ EE เป็น pattern delay ค้างโน้ต 264 Hz ใน C ส่วนต้นฉบับเปลี่ยนเป็น 296 Hz จึงตรวจปลายทางตารางซ้ำและแก้ให้ข้าม EE รอบวัดถัดมาพบช่องว่างในบาง buffer ของ DOSBox จึงใช้ค่ากลางจากหลายหน้าต่างในช่วงโน้ตคงที่ เก็บรอบเหล่านั้นแยกไว้ [ก่อนแก้](tracker-old-baseline.json) · [ผล EE ก่อนแก้](tracker-initial.json) · [ผลเลือกหน้าต่างเดี่ยว](tracker-window-recheck.json)

ผลทดสอบระดับเสียงรวมของช่อง MOD ที่ 0%, 50% และ 100% และผลตรวจรูปคลื่น SB16 เมื่อเปลี่ยนจำนวนช่องเอฟเฟกต์อยู่ในบันทึกแยก [ระดับเสียง MOD และ SB16 HDMA5](sb16-tracker.md)

## ทำซ้ำ

ใช้ DOSBox Staging และเกมจากชุดที่เตรียมไว้แล้ว ระบุไดเรกทอรีผลลัพธ์ใหม่ โพรบสร้าง MOD สี่ช่องจากโน้ตทดสอบและเขียนไปยัง `SPL/COFFEE2.MOD` ในแต่ละสำเนา ใช้ `--case` เพื่อเลือกกรณีเดียว ผลที่คาดคือ `tracker-cases.json` พร้อมสถานะและผลวัดเสียงครบทุกรอบ [ตัวสร้าง fixture และสคริปต์ทดสอบ](../../../tools/decomp/tools/check_boink_dosbox_tracker.py)

```sh
python3 -B tools/decomp/tools/check_boink_dosbox_tracker.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/dosbox-tracker/BOINK-v2.EXE \
  build/boink/dosbox-tracker/recheck
```
