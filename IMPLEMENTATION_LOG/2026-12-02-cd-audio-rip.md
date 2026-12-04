# แยก CD Audio เป็น WAV และเทียบเสียงกับ DOSBox

2 ธันวาคม 2026 · [แผน CD → WAV](CD_AUDIO_TO_WAV_PLAN.md) · คำค้น BIN, CUE, INDEX 1, CD-DA, PCM, endianness, stereo

แยกแทร็กเสียง 2–19 ของ WorldRal/WRF.bin ตาม WorldRal/WRF.cue เป็น wrf/MUSIC/TRACK02.WAV ถึง TRACK19.WAV รวม 18 ไฟล์ แต่ละไฟล์เป็น PCM 44100 Hz 16-bit stereo ตามต้นฉบับ เก็บค่า INDEX 0 (ถ้ามี), INDEX 1, จำนวนเซกเตอร์, stereo frames, SHA-256 ของ PCM และของ WAV ใน [ตารางแทร็ก](../wrf/MUSIC/TRACKS.CSV) แทร็ก 1 เป็นข้อมูลเกม

## สร้างซ้ำจากรากโปรเจกต์

```sh
./scripts/rip_wrf_audio.py
./tools/cd-trace/check_wav.py
```

[สคริปต์ rip](../scripts/rip_wrf_audio.py) ใช้ Python 3.11 ขึ้นไป ตรวจ SHA-256 ของ BIN และ CUE ตามค่าในแผน จากนั้นอ่าน INDEX 1 ถึง INDEX 1 ถัดไปหรือ EOF หนึ่งเซกเตอร์ขนาด 2352 ไบต์เท่ากับ 588 เฟรมสเตอริโอ ใช้ข้อมูล little-endian ของอิมเมจนี้โดยตรง เขียน RIFF/WAVE แล้วเปิดอ่านกลับตรวจรูปแบบ จำนวนเฟรมและ hash ทุกไบต์ของ PCM ก่อนเผยแพร่ผลต่อแทร็ก ช่วง pregap 150 เซกเตอร์ก่อนแทร็ก 2 อยู่ก่อน INDEX 1 จึงไม่เป็นส่วนของ TRACK02.WAV เก็บปลายแทร็กเต็มแม้บางฉากของเกมจะสั่งเล่นสั้นกว่าขนาดไฟล์

[การตรวจเสียงอิสระ](../tools/cd-trace/check_wav.py) ใช้ GNU Binutils ประกอบ [SAMPLE.COM](../tools/cd-trace/cd_sample.s) เปิด DOSBox และสั่ง MSCDEX เล่นจาก BIN ที่ INDEX 1 ของแทร็ก 2 + 750 เซกเตอร์ เป็นเวลา 225 เซกเตอร์ จับ float32 stereo 48 kHz ผ่าน SDL disk backend จากนั้นจัดแนวหน้าต่างเสียงใน WAV ช่วง 10.5 วินาที ความสัมพันธ์เทียบช่องซ้าย 0.9668 ขวา 0.9751 และผลต่างซ้ายลบขวา 0.9535 การลองกลับลำดับไบต์ให้ 0.0767 เกณฑ์คือซ้ายและขวาต้องมากกว่า 0.93 ผลต่างมากกว่า 0.85 และค่ากลับไบต์ต่ำกว่า 0.45 ตัวเลขรอบถัดไปอาจต่างเล็กน้อยตามการจัดแนว การเทียบคลื่นผ่าน DOSBox นี้ทำบนแทร็ก 2 ส่วนการตรวจ PCM ตรงกับช่วง BIN ทำครบทุกแทร็ก
