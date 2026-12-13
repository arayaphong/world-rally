# 1.3.10 · ย้ายการควบคุม TRACK16.WAV ของ HISCORE เป็น C

8 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, `TRACK16.WAV`, `Sound Blaster Pro 2`, DOSBox, PCM, retrace · [แผนหลัก](MODERN_OS_PORT_PLAN.md) · [บันทึกหน้าคะแนน](2026-12-08-hiscore-c.md)

## อินพุตและผลจากการอ่านไบนารี

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` อ้างอิงจากชุดที่เตรียมด้วย `prepare-world-rally.pyz` | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| `wrf/MUSIC/TRACK16.WAV` · PCM 44,100 Hz สเตอริโอ 16 บิต | `ee29ea3a8c03c03564a6d062d9821a70fc613b6dec4525116353f99bdafdc965` |
| `HISCORE.elf` สำหรับ REA · LE object 1 mapped ที่ `0x10000` | `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` |
| `build/hiscore/wav-bin/HISCORE.EXE` จาก C | `a1c506532204ca67cabe55541a3faa66dce8d03feb702d1ef823abff6b1c7b02` |

ตรวจ ELF ด้วย REA และตรวจไบต์ซ้ำด้วย `objdump -D -Mintel -b binary -m i386` บนภาพ LE ที่ผ่าน fixup ชุด MZ+LE ต้องแปลงเป็น ELF ก่อนตามข้อจำกัดที่พบในงานหน้าคะแนน ค่าในตารางเป็น offset ของ LE object 1 เพิ่ม `0x10000` เพื่อหา address ใน REA และเพิ่ม `0x6400` เพื่อหา file offset ใน EXE อ้างอิง หลักฐานถอดโค้ดชุด `ev_18a8b44d217838c3091382af903cc85fc4a48867b77c167bbea5528c7e72b6bc` ระบุสองตำแหน่งที่ระบุขอบเขตรูทีนไม่ได้ จึงยืนยันจุดเรียกและการรอ VGA จาก assembly โดยตรง [ผล REA](evidence/2026-12-08-hiscore-wav-c/wav.rea.json) · [assembly อ้างอิง](evidence/2026-12-08-hiscore-wav-c/audio-sites.asm)

| ตำแหน่ง | พฤติกรรมจาก assembly |
| --- | --- |
| `0x4e6d3`, `0x22c2d`, `0x22075` | ฉากตั้งแทร็ก 16 ก่อนเปิดเพลง ตัวเชื่อมเดิมอ่านระดับเสียงจาก `0x223b6` และส่ง card/rate เป็น 0 ให้ `wav_start` เลือกโหมด Sound Blaster standalone |
| `0x22cd6`, `0x4e796` | เติมบัฟเฟอร์ผ่าน `wav_poll` ก่อนอัปเดตเฟรมที่ `0x4e701` ทุกครั้งที่ลูปฉากพร้อมทำงาน |
| `0x22d09`, `0x22d87`, `0x697` | เมื่อเฟดภาพจบแล้ว อ่านระดับเสียงปัจจุบัน รอขอบเริ่ม VGA retrace หนึ่งครั้งต่อรอบ เขียนระดับเสียงครั้งแรกเท่าค่าตั้งต้น ลดทีละ 3 จนรอบถัดไปติดลบ แล้วคืนค่าระดับเสียงในหน่วยความจำ |
| `0x22d0e`, `0x22d13`, `0x22092`, `0x222f9` | หยุดเพลงหลังเฟดเสียง จากนั้นตั้งค่าระดับเสียงเดิมคืนให้ตัวเล่นก่อนออกจากฉาก |
| `0x4eb50`, `0x4edcc`, `0x4ee22`, `0x4eafb` | จุดเข้า C ของ `wav_start`, `wav_poll`, `wav_volume`, `wav_stop` ตามลำดับ |

## งานที่บิลด์

`hiscore_music_start` เลือกแทร็ก 16 และส่งค่าระดับเสียงของเกมให้ C WAV engine ที่ฝังอยู่แล้ว `hiscore_music_fade` ควบคุมระดับเสียงและจังหวะ retrace จาก C ส่วนตัวเชื่อมส่งการเติมบัฟเฟอร์และหยุดไปยังฟังก์ชัน C ของเอนจินเดิม วิธีนี้ใช้ DMA ring และการคืนค่าฮาร์ดแวร์ชุดเดียว ตำแหน่งฟังก์ชันถูกตรวจด้วย SHA-256 ของ EXE ก่อนลิงก์ `wav.c` ยังอ่านส่วนหัว RIFF, ข้าม 88,200 เฟรมแรกของแทร็ก 16 ตามค่าของแพตช์เดิม, เติมวงแหวน PCM และปิดไฟล์ ตัวเชื่อมคง ES รีจิสเตอร์ และธงตามเส้นทางเดิม [ซอร์ส HISCORE](../tools/decomp/src/dos/hiscore.c) · [ตัวเชื่อม](../tools/decomp/src/dos/hiscore_abi.S) · [WAV engine](../tools/wav-patch/wav.c) · [Sound Blaster DMA](../tools/wav-patch/solo.c) · [บันทึก WAV เดิม](2026-12-02-wav-in-game.md) · [ไบต์ก่อนและหลังแก้](evidence/2026-12-08-hiscore-wav-c/patch.json)

## ทำซ้ำใน DOSBox

ใช้ GCC 16.2.1, GNU Binutils, Python 3 กับ Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากชุดเกม WAV ที่มี `WorldRal` กับ `wrf` ใช้ไดเรกทอรีผลทดสอบใหม่ในคำสั่งทั้งสองชุด

```bash
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE build/hiscore/wav-repro
python3 -B tools/decomp/tools/check_hiscore_dosbox_audio.py . "$dosbox" \
  build/hiscore/wav-repro/HISCORE.EXE build/hiscore/wav-repro-audio
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" \
  build/hiscore/wav-repro/HISCORE.EXE build/hiscore/wav-repro-regression
```

ตัวบิลด์สร้าง EXE, `patch.json` และ `payload.asm` ตัวตรวจเสียงใช้ Sound Blaster Pro 2 พอร์ต 220, IRQ 7, DMA 1, protected 60,000 cycles, dynamic core, mixer block 1,024 samples กับ prebuffer 40 ms จับ native AVI ที่มี VGA 320×200 และ PCM สเตอริโอ 48,000 Hz ตัวตรวจเก็บ `report.json`, `capture/video0001.avi`, `sdl-audio.f32` และภาพ `hiscore.png` ในแต่ละรอบ [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ตัวตรวจเสียง](../tools/decomp/tools/check_hiscore_dosbox_audio.py)

RALLY ในชุดตรวจเสียงเข้าขั้น 12 โดยตรงเพื่อกันเสียง START ปน โพรบตั้งธง Escape ในอัปเดตเฟรมเกมครั้งที่ 175 และใช้ 8 พิกเซลล่างขวาแต้มสีม่วงหลังเรียกเริ่มเพลง สีฟ้าก่อนเฟดเสียง และสีเหลืองหลังเรียกหยุดเพลง ตัวอ่านจับเฟรมแรกของแต่ละสีและตัดพิกเซลเหล่านี้ออกจากการตรวจความมืดของภาพ การแสดงผลอาจเปลี่ยนกลางสแกนจึงใช้ความละเอียดหนึ่งคาบ VGA ประมาณ 14.27 ms หลัง HISCORE คืน DOS 0 สู่ RALLY ขั้น 1 โพรบรออีก 100 retrace ก่อนปิด AVI เพื่อบันทึกช่วงเงียบ [โพรบเสียง](../tools/decomp/tests/hiscore_music_probe.S) · [โพรบ RALLY](../tools/decomp/tests/rally_hiscore_probe.S)

ตัวตรวจอ่าน PCM 16 บิตและจับจุดเริ่มกับจุดสิ้นสุดเมื่อช่องใดช่องหนึ่งมีแอมพลิจูดเกิน 32 หน่วย จากนั้นเทียบรูปคลื่น 100 ms ที่ระยะ 200, 600, 1,000 และ 1,400 ms จากจุดมีเสียงหลังจัดตำแหน่ง ระบุแฮช PCM และระดับ RMS รอบเฟดไว้ในรายงาน เกณฑ์ตรวจรูปคลื่นคือ correlation อย่างน้อย 0.99 ในอย่างน้อยสองช่วง และหลังจุดสิ้นสุดต้องบันทึกช่วงต่ำกว่าเกณฑ์อย่างน้อย 200 ms ตัวตรวจภาพและเมนูเดิมใช้การกด Escape จริงผ่าน IRQ1 และตรวจว่า RALLY เปิด START กลับมา [ตัวตรวจภาพและเมนู](../tools/decomp/tools/check_hiscore_dosbox.py)

## รอบทดลองระหว่างพัฒนา

- `capture_dir` แบบ relative ทำให้ DOSBox เลือกโฟลเดอร์ config ของโฮสต์ที่เขียนไม่ได้ จึงเปลี่ยนเป็น absolute path ในสำเนาทดสอบ รอบที่เก็บหลังจบฉากเพียง 24 retrace ยังจับได้ถึงช่วงมีเสียง จึงเพิ่มช่วงท้ายเป็น 100 retrace
- Native AVI รอบแรกที่ใช้ normal core กับ SDL dummy มีตำแหน่ง PCM สุดท้ายเทียบเฟรมใกล้จบต่างกันประมาณ 855 ms ระหว่างรัน EXE อ้างอิงไฟล์เดียวกันสองรอบ จึงเพิ่มการจับจุดเริ่มและหยุดในนาฬิกา VGA ของเกม และเก็บตำแหน่ง PCM แยกไว้ตรวจความแปรผัน [รายงานรอบแรก](evidence/2026-12-08-hiscore-wav-c/initial-pcm-calibration.json)
- ลด CPU protected เป็น 24,000 cycles ชั่วคราวเพื่อดูผลต่อการจับเสียง จำนวนเฟรม VGA ระหว่างเริ่มกับเฟดในบิลด์ C เพิ่มเป็น 364 เทียบกับประมาณ 194 ในไบนารีอ้างอิง จึงใช้ 60,000 cycles ตามชุดตรวจเดิม

## ผลที่ตรวจได้

- ทั้งสองบิลด์เรียกเริ่มเพลงเสร็จก่อนเฟรมที่เห็นหน้าคะแนน 7 เฟรมหรือประมาณ 100 ms จากจุดเริ่มเฟดเสียงถึงจุดหยุดใช้ 9 เฟรมหรือประมาณ 128 ms เท่ากัน การเริ่มเฟดเสียงอยู่ที่รอยต่อภาพมืดและคลาดหนึ่งเฟรมในบิลด์ C [รายงานเทียบ VGA และ PCM](evidence/2026-12-08-hiscore-wav-c/audio-report.json)
- PCM ทั้งสี่ช่วงมี correlation มากกว่า 0.999999 หลังจัดแนว 13.33 ms จับค่าสูงสุดได้ 2,660 หน่วยทั้งสองบิลด์ รอบไม่มี `TRACK16.WAV` มี PCM ศูนย์ทั้งคลิปและคืน DOS 0 ตำแหน่ง PCM แรกและสุดท้ายใน AVI ของบิลด์ C ต่างจากอ้างอิงราว 99 และ 71 ms ส่วนอ้างอิงเทียบกับตัวเองต่าง 63 และ 72 ms จึงใช้จุดใน VGA เพื่อสรุปจังหวะของเกม ผล PCM ยืนยันรูปคลื่นและการกลับสู่ความเงียบหลังหยุด [รายละเอียดรายตัวอย่าง](evidence/2026-12-08-hiscore-wav-c/audio-report.json)
- ชุดเดิมผ่านครบหกกรณี รวม 22 จุดตรวจภาพที่ดัชนีพิกเซลกับ DAC ตรงกัน และทางเปิดจากเมนูจริงที่กด Escape คืน DOS 0 แล้วเปิด START [ผลตรวจรวม](evidence/2026-12-08-hiscore-wav-c/regression-summary.json) · [ผลทางเมนู](evidence/2026-12-08-hiscore-wav-c/release-report.json)
- ภาพจุดตรวจเป็นเฟรม 111 ของ AVI บิลด์ C ระหว่างหน้าคะแนนแสดงเต็มและ TRACK16 เล่น ขนาด VGA จริง 320×200 [ภาพหน้าคะแนน](evidence/2026-12-08-hiscore-wav-c/hiscore-track16.png)
