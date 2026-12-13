# เฟส 3E · จากมิกเซอร์ ROAD ถึงลำโพง

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` · คำค้น ROAD.EXE, Sound Blaster Pro, DMA1, IRQ7, PIC, TRACK05.WAV, Engine, ENGLAND.MOD, ALSA, PipeWire [แผนเฟส 3](LEAN_GAME_RUNNER_PHASE_3_PLAN.md) · [ทางเข้าฉากจากเฟส 3D](2026-12-03-runner-phase-3D.md)

## สร้างและตรวจซ้ำ

ใช้ Linux x86-64, C++17, libx86emu, X11 และ ALSA headers/runtime สำหรับบิลด์ ตัวตรวจใช้ Python 3 พร้อม NumPy และ `DISPLAY` ขั้น 3.11 ใช้ `parec` เพื่อบันทึก monitor ของอุปกรณ์เริ่มต้นระหว่างที่ ALSA เล่นจริง รอบตรวจบนเครื่องนี้ใช้ Python ที่ `/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3`

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 3.10 --output /tmp/wrf-3e
python3 scripts/verify_runner.py --game-root . --step 3.11 --output /tmp/wrf-3e
./build/rally --play WorldRal/RALLY.EXE
```

ตัวตรวจใช้สำเนาเกมแพตช์ WAV ตามรายการจาก 3D และเริ่มจาก RALLY เลือก Rookie นักขับเริ่มต้น และ AAA แล้วเข้า Scotland ส่ง Up และ Right ผ่านหน้าต่าง X11 รอเห็นเกมเร่งและเลี้ยว ปล่อย Right แล้วค้าง Up จนผ่านจุดตัวอย่างเสียงประมาณสี่วินาทีหลังไฟเขียว จากนั้นปล่อย Up และหยุดในลูป ROAD เมื่อเก็บ PCM หลังออกตัวครบอย่างน้อย 12 วินาที ที่ object 1 + `6469Bh` มีไฟล์ WAV, trace, ภาพ X11 ขนาด 320×200 ที่จุด `road_audio_driving` และรายงาน JSON ในไดเรกทอรีที่กำหนด [สคริปต์ทดสอบ](../scripts/verify_runner.py) · [สคริปต์เทียบคลื่นเสียง](../scripts/runner_race_audio.py)

| อินพุต | SHA-256 |
| --- | --- |
| `WorldRal/ROAD.EXE` | `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` |
| `wrf/SPL/ENGLAND.MOD` | `3bddb20155749f2ae6be0a9a8ac5e700bd4bf4e43b06a0aa2a2e16a47164ca3d` |
| `wrf/MUSIC/TRACK05.WAV` | `85fc7900f43a440e935a6850519eb7dfb1b6e56d1eb78e8b8afd2ac8957cf5a9` |

## 3.10 · การเติมบัฟเฟอร์และอ่านจาก DMA

```diff
- หลังโปรแกรมตั้ง DMA แล้ว ตัวจำลองเดินตำแหน่งอ่านตามเวลาและเก็บตัวอย่างต้นบัฟเฟอร์
+ ตัวจำลอง Sound Blaster ของ ROAD ยก IRQ7 หลังอ่านครบทุกบล็อก
+ PIC ส่ง interrupt 0Fh ให้โค้ดเกม ตัวเกมตอบรับ DSP และ PIC แล้วสลับครึ่งบัฟเฟอร์
+ ตัวจำลองส่งออก PCM ตามลำดับเดียวกับที่ DMA อ่านจากหน่วยความจำ DOS
+ สคริปต์เทียบ PCM กับ TRACK05 และ Engine จากคลังจริง แล้วทำรอบควบคุมด้วย TRACK05 ที่เป็นเสียงเงียบ
```

- เกมเปิด Sound Blaster Pro ที่ `220h` ตั้ง DMA ช่อง 1 ที่ `20010h` วงแหวนขนาด 634 ไบต์ แบ่งครึ่งละ 317 ไบต์ PCM โมโน unsigned 8 บิต `22,222 Hz` จาก time constant ของ DSP เกมอ่านสถานะ DSP ที่ `22Eh` เพื่อตอบรับ IRQ และส่ง EOI ที่ `20h` ก่อนให้รูทีนมิกเซอร์เติมครึ่งที่เล่นผ่านไปแล้ว
- ที่ file offset `96BF6h` หรือ object 1 + `88DF6h` คือ handler ของเกม ส่วน `96C24h` หรือ `88E24h` คือ `IRET` การวัดพบว่า `DS:[object+81D38h]` สลับระหว่าง `20010h` กับ `2014Dh` และ `DS:[object+81D3Ch]` เท่ากับ `13Dh` เมื่อถึง `96CB8h` ซึ่งเรียก `hook_mixer` ตัว hook เรียกมิกเซอร์เอฟเฟกต์เดิมก่อนแล้วบวกผลจาก WAV ลงครึ่งเดิม [ตำแหน่งทางเสียงของเกม](IMPLEMENTATION_LOG/docs/subsystems/sound.md) · [ผลศึกษาก่อนหน้า](2026-12-02-wav-mixer-probe.md)
- การวัดเพลงหาแนวเวลาของ `TRACK05.WAV` จากหลายหน้าต่างที่สอดคล้องกัน แล้วลบส่วนเพลงที่ประมาณได้ก่อนเทียบเสียงที่เหลือกับตัวอย่าง `Engine` ใน MOD การตรวจยืนยันว่าช่วงเดียวกันมีส่วนที่วัดได้จากทั้งสอง waveform รอบควบคุมใช้หัว WAV และขนาดเดิมแต่ตั้ง PCM เป็นศูนย์ จึงตรวจการมีอยู่ของ Engine และการหายไปของเพลงในรอบที่ใช้คำสั่งขับชุดเดิมได้
- ทั้งสองรอบจาก RALLY ผ่านด้วย 1,318 IRQ7, 1,318 การเติมบัฟเฟอร์ และ 417,969 ตัวอย่าง PCM ต่อรอบ เพลงตรง 46 หน้าต่างครอบคลุม 17.5 วินาที ที่ตำแหน่ง 16.3323 วินาทีพบเพลงพร้อมเสียงเครื่องยนต์ในช่วง 73.33 มิลลิวินาที วัด normalized cross-correlation ของ Engine ได้ 0.9772 รอบควบคุมไม่มีแนวเวลาเพลง และยังวัด Engine ได้ 0.9945

## 3.11 · ทางออก ALSA

- ตัวรันส่ง PCM จาก DMA ไปยัง ALSA `default` เป็น `U8` โมโนที่อัตราของ DSP และให้ ALSA แปลงตาม format ของอุปกรณ์ คิวรอส่งมีเพดาน 250 มิลลิวินาทีและอัปเดตตามเฟรมของเวลา guest รองรับคืนสภาพเมื่ออุปกรณ์รายงาน underrun รัน `--play` แล้วทางนี้เปิดเมื่อ ROAD เริ่มส่งเสียง
- สคริปต์เทียบขนาดและแฮช FNV-1a ของ PCM ที่ ALSA รับกับบัฟเฟอร์เดียวกันที่บันทึกจาก DMA และจับสัญญาณหลังผ่านระบบเสียงจาก default sink monitor ที่ 48 kHz เทียบหลายช่วง 90 มิลลิวินาทีตามลำดับ การวัดปลายทางเป็นสัญญาณดิจิทัลที่ส่งไปยังลำโพงของเครื่อง [ทางเขียน ALSA](../src/shared/audio_output.cpp) · [การส่งจากเครื่องจำลอง](../src/runner/protected_mode.cpp)
- รอบตรวจจริง ALSA รับครบ 417,969 ตัวอย่าง แฮช `8d5b1827` เท่ากับทาง DMA และรายงาน `underruns=0 dropped=0` คำสั่ง `pactl list sink-inputs` แสดง `PipeWire ALSA [rally]` แบบ `u8 1ch 22222Hz` ไม่ปิดเสียง วิ่งไปยัง sink 66 `HiFi__Speaker__sink` monitor จับได้ 53 หน้าต่างที่ตรงกับ DMA ค่ากลาง normalized cross-correlation 0.9889 ครอบคลุม 17.3333 วินาทีของ DMA
- ไฟล์ตัวอย่าง `world-rally-3e-speaker-excerpt.wav` ตัดจาก monitor ต้นฉบับวินาที 31.7257–36.8640 ครอบคลุมช่วงที่ยืนยันว่ามีทั้งสองแหล่ง ที่ตำแหน่ง 35.7257 วินาทีของ monitor คลื่น 73.33 มิลลิวินาทีตรงกับช่วงร่วมของ DMA ที่อัตราสหสัมพันธ์ 0.99486

## การทดลองและหลักฐาน

- เปิดส่ง IRQ โดยใช้จำนวนคำสั่งแทนเวลาอุปกรณ์ตรง ๆ แล้วหยุดที่ `0868:199F82h` หลังส่ง IRQ7 ได้ 21 ครั้ง โค้ดจริงที่ linear `199F82h` ยังมีไบต์ `83 7D 08 00` แต่ CS มีฐานผิดเป็น `180000h` จึงอ่านไบต์จาก linear `319F82h` รอบที่กันเฉพาะ IRQ7 ซ้อนรันต่อได้ประมาณ 5 วินาทีของ PCM ก่อน `IRET` ของ IRQ0 ที่ `0868:123D7Bh` เจอ #GP สแตกขณะนั้นอยู่ที่ `1EFF4h` ใกล้ข้อมูล GDT ซึ่งอยู่ที่ `1E730h` และสิ้นสุดที่ `1EFA7h`
- ตัวรันนับงานในรูทีน IRQ7 แยกจากเวลาอุปกรณ์ เมื่ออ่านครบครึ่งบัฟเฟอร์ให้เกมทำงานจนถึง `IRET` แล้วจึงเดินเวลา PIT และ DSP ต่อ แบบจำลองนี้ใช้เฉพาะ ROAD เพราะเวลาเดิมคิดหนึ่งคำสั่ง libx86emu เป็นหนึ่ง tick จึงใช้แทนเวลาบริการของ CPU จริงตรง ๆ ไม่ได้ บิลด์ทดลองที่ข้ามเฉพาะ FADE วิ่งครบ 1,318 IRQ และ 1,318 การเติมบัฟเฟอร์พร้อมเสียงจากทั้งสองแหล่ง รอบตรวจรับรัน FADE และทุกฉากตามเดิม
- ใช้ Ghidra ผ่าน REA แบบ raw x86 32 บิต เริ่มที่ file offset 0 ผลอ่าน IRQ `ev_d49383dbf9d98418fbd7fee49935133d03f2d3be9003b1e330317883ba2b86e1` และจุดเรียกมิกเซอร์ `ev_eedad3c3552caba33ea6ebe802d900b6075664cb2cf93feecbd5132707024475` ใช้ objdump อ่าน opcode ช่วงเดียวกันและจับ trace จากตัวรันเพื่อยืนยันจังหวะที่คำสั่งทำงาน [แฟ้มหลักฐาน REA](2026-12-03-runner-phase-3E.rea.json)

```sh
objdump -D -b binary -m i386 -M intel --start-address=0x96bf6 --stop-address=0x96c25 WorldRal/ROAD.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x96c7d --stop-address=0x96cc0 WorldRal/ROAD.EXE
objdump -D -b binary -m i386 -M intel --start-address=0xa6a75 --stop-address=0xa6ab4 WorldRal/ROAD.EXE
```

บิลด์ด้วย `-Werror` และการตรวจย้อนหลัง 2.11 และ 3.9 ผ่าน รอบ 2.11 แสดงเมนูด้วย RGB `141b4ec8` และรอปุ่มสองรอบก่อนสาธิต รอบ 3.9 พบระยะเร่ง `0 → 63` ตำแหน่งด้านข้าง `-135 → -63` และบิตคำสั่งเป็นศูนย์หลังปล่อย จากนั้นหยุดที่ `6469Bh`
