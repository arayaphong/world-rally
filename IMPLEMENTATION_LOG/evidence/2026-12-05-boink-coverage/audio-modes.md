# BOINK · การตั้งค่าเสียงและตัวเล่น MOD

เทียบ BOINK อ้างอิงในชุด WAV SHA-256 `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` กับบิลด์ C SHA-256 `15fa144db81daa5001991497fe46c99bbe94138062710787c8d4d0e056fcfb32` การทดลองใช้ DOSBox Staging 0.83.1 และ runner สำหรับจับคำสั่ง I/O และ DMA ของโปรแกรม DOS

## สิ่งที่ตรวจพบ

- `SETUP.CFG` เก็บชนิดการ์ดที่ไบต์ 1 และเก็บพอร์ต IRQ DMA อัตราสุ่มเสียง ตัวเลือก MOD ระดับเสียง และจำนวนช่องเอฟเฟกต์ไว้ในไบต์ 2–12 ทางเลือกจาก SETUP คือ Gravis UltraSound (`10h`), Sound Blaster 2 (`20h`), Pro (`21h`), 16/AWE32 (`22h`) และไม่มีการ์ด (`00h`) ต้นฉบับที่ `0x32CD2–0x32D0B` ล้างชนิดการ์ดภายในเมื่อปิด MOD และตั้งช่องเอฟเฟกต์เป็น 0 จึงยังเปิด WAV ผ่าน Sound Blaster แบบ standalone ของชุดพร้อมเล่น [ผล SBPro ปิดเอฟเฟกต์](dosbox-audio-zero-fx.json)
- ทาง Sound Blaster 16 ใช้ DSP `41h` กำหนด sample rate และ `B6h,10h` เปิด signed mono 16 บิต การตรวจ IRQ ใช้พอร์ตฐานบวก `0Fh` ต่างจากการ์ด 8 บิตที่ใช้ `0Eh` ที่ `0x68E02` ตัวแปลง PCM ที่ `0x75C84` และรูทีน DMA ที่ `0x78434`, `0x7848C`, `0x786BA`, `0x787CF` อธิบายการแปลงตัวสะสมและการเลือกตัวควบคุม DMA [ซอร์ส BOINK audio](../../../tools/decomp/src/dos/boink_audio.c)
- ตัวเล่น GF1 อ่าน sample 7 จาก `EXTRA.MOD` แล้วเขียน DRAM ผ่าน `0x78BA3` ในต้นฉบับ ตัวควบคุมเสียงที่ `0x69AC5` และ `0x78AB1` ตั้ง frequency, gain, ตำแหน่งปัจจุบันและช่วงวนของ sample เมื่อเปิดตัวเล่น MOD ต้นฉบับเรียก `0x68E25` จาก PIT IRQ0 ที่ `0x325AB` บิลด์ C ใช้ทาง IRQ0 แบบเดียวกัน การแยก GF1 โดยปิด Sound Blaster ใน DOSBox ยังให้เสียงเอฟเฟกต์และเสียงตัวอย่าง MOD [รายงาน DOSBox](dosbox-audio-modes.json)
- ต้นฉบับเปิด `..\spl\coffee2.mod` จากโฟลเดอร์ `C:\WRF` ที่ `0x32258` ไปยัง `0x689F6` จึงหมายถึง `C:\SPL\COFFEE2.MOD` ชุดพร้อมเล่นไม่มีไฟล์นี้ ตัวเลือก MOD กับการ์ดเสียงที่ตรวจพบคืน DOS 2 และพิมพ์ชื่อไฟล์ตรงกันทั้งสองโปรแกรม เมื่อติดตั้งไฟล์ทดสอบสั้นเพียงหนึ่งไบต์ ทั้งสองคืน DOS 3 พร้อมข้อความ `tune module not found` [รายงาน DOSBox](dosbox-audio-modes.json)
- ฉากที่ใช้ WAV แบบ standalone ลดระดับ DAC ครั้งละสามจากค่าที่ตั้งไว้เมื่อ VGA อยู่ในช่วง retrace ตามรูทีน `0x32482` เรียก `0x1098B` และ `0x318D9` ค่า 255 เกิดการตั้งระดับ 86 ครั้งก่อนหยุด WAV ใน trace ของต้นฉบับ การอ่านสถานะ VGA ในรูทีนนี้รอจนบิต retrace ขึ้นและยอมรับช่วง retrace ที่กำลังเกิดอยู่

## การทดสอบและข้อจำกัด

- ตัวตรวจ DOSBox ใช้โปรแกรมแม่ DOS ตั้ง Mode 13h และใส่บล็อกสนาม Scotland 219 ไบต์ก่อน EXEC จากนั้นตรวจผลคืนและถ่าย VGA พร้อมพาเลต ภาพและข้อมูลคืนตรงกันในทุกกรณีที่สำเร็จ ตรวจข้อความ DOS, รหัสจบ, การมีสัญญาณเสียง และข้อความ WAV error ด้วย จำนวนเฟรมจากตัวผสมเสียง SDL เปลี่ยนได้ตามจังหวะการทำงานของ DOSBox การมีเสียงในรายงานนี้จึงเป็นคนละตัวชี้วัดกับ PCM ตรงทุกตัวอย่าง ในการทดสอบ SB16 DMA1 DOSBox ให้ความเงียบทั้งสองฝั่ง ส่วนการวัด DMA โดยตรงใช้ runner [ตัวตรวจ DOSBox](../../../tools/decomp/tools/check_boink_audio_modes.py) · [รายงาน DOSBox](dosbox-audio-modes.json)
- สร้างตัวอย่าง `M.K.` สังเคราะห์ใช้หนึ่ง sample แบบวน 512 ไบต์, คาบ 428 และคำสั่ง `E91` เพื่อให้ทาง MOD ทำงานจริง ตัวเล่น C รองรับสี่ช่อง การตั้ง sample และระดับเสียง การวน sample การเลื่อนคาบ 1/2, offset 9, เลื่อนระดับเสียง A, กระโดดลำดับ B, ตั้งระดับ C, ตัดแพตเทิร์น D, เริ่ม sample ใหม่ E9 และความเร็ว F โปรแกรมปฏิเสธ fine-tune และคำสั่ง MOD นอกชุดนี้ตามการตรวจข้อมูลก่อนเล่น การทดลอง PCM แบบละเอียดครอบคลุม fixture นี้โดยเฉพาะ [ซอร์สตัวเล่น](../../../tools/decomp/src/dos/boink_tracker.c) · [ตัวสร้าง fixture และตัวเก็บ trace](trace-synthetic-boink-tracker.py)
- Native Sound Blaster Pro กับ fixture นี้และค่า FX 0, 4, 8 ให้ VGA ตรงและ DMA ตรงทุกตัวอย่างในช่วงร่วม 44,947 / 44,945 / 44,945 ตัวอย่างตามลำดับ บิลด์ของการทดลองนี้ SHA-256 `1f99392cafdcdb8955128b886bc9af89ac4e37e3ae3f4daebf32234fc1ec0391` จบ DMA เร็วกว่าอ้างอิง 4 / 6 / 6 ตัวอย่าง รูทีน `0x699CA` ระบุขั้นตอน latch และนับถอยหลังก่อน E9 เริ่ม sample ใหม่ อีกผลจาก `0x74AAA` คือบิตสูงของค่าเริ่มตัวแปลงอาจไหลเข้า PCM 8 บิตเมื่อจำนวนช่องรวมทำให้เลื่อนมากกว่า 8 บิต [FX 0](synthetic-tracker-0fx.json) · [FX 4](synthetic-tracker-4fx.json) · [FX 8](synthetic-tracker-8fx.json)
- เมื่อทดสอบ fixture เดียวกันกับ FX 4 บิลด์ `15fa144d` ให้ภาพ VGA ตรงและ PCM ช่วงร่วมตรงทุกตัวอย่างบน SB2 จำนวน 44,948 ตัวอย่าง, SB16 DMA5 จำนวน 44,603 ตัวอย่าง และ SB16 DMA1 จำนวน 44,590 ตัวอย่าง ส่วนท้ายต่างกัน −3, +1 และ −13 ตัวอย่างตามลำดับ [SB2](synthetic-tracker-sb2.json) · [SB16 DMA5](synthetic-tracker-sb16.json) · [SB16 DMA1](synthetic-tracker-sb16-dma1.json)
- GF1-only ใน DOSBox วัดความถี่ของโน้ตสังเคราะห์ได้ราว 263.736 Hz ทั้งคู่ หน้าต่างตัวอย่าง 1,000–6,199 จากจุดที่สัญญาณช่องซ้ายผ่านค่า 0.001 ครั้งแรกให้ RMS 0.0630381 และ 0.0630376 ตามลำดับ การจับ register แยกพบ voice 0 เล่น sample 512 ไบต์ hash `91a0b5c5` ที่ frequency 196 และ gain 61,888 ตรงกัน ต้นฉบับรอบจับ register หยุดใน runner ที่ `0860:F809841A` ด้วย reason 4 จึงเทียบรายการเหตุการณ์ทั้งหมดใน runner ไม่ได้ คู่ทดสอบเดียวกันจบ DOS 0 บน DOSBox ทั้งสองตัว [trace GF1](synthetic-tracker-gf1.json) · [รายงาน DOSBox](dosbox-audio-modes.json)

## ทำซ้ำ

ใช้ game root ที่เตรียมด้วยสคริปต์ของโปรเจกต์, DOSBox Staging และ BOINK จากตัวบิลด์ `tools/decomp/tools/build_boink_c.py` ระบุโฟลเดอร์ผลลัพธ์ใหม่ในแต่ละคำสั่ง

```sh
python3 -B tools/decomp/tools/check_boink_audio_modes.py \
  build/boink/rebuild/verified-c/game runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/coverage/audio/recheck --rebuilt BOINK.EXE --tracker --valid-tracker

PYTHONPATH=tools/decomp/tools python3 -B \
  IMPLEMENTATION_LOG/evidence/2026-12-05-boink-coverage/trace-synthetic-boink-tracker.py \
  build/boink/rebuild/verified-c/game build/boink/coverage/wrf-final BOINK.EXE \
  build/boink/coverage/audio/recheck-tracker --effects-voices 4 --verify
```
