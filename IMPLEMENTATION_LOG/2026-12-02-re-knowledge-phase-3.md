# เฟส 3 · จากไฟล์สนาม Scotland ถึงจอภาพและลำโพง

2 ธันวาคม 2026 · คำค้น ROOTS.DIR, SKY00AP1, framebuffer, VGA DAC, DMA, TRACK05, ENGLAND.MOD, Engine

## ผลส่งมอบ

[การโหลดทรัพยากร](IMPLEMENTATION_LOG/docs/subsystems/resource-loading.md) อธิบายว่าฉากได้ชื่อไฟล์จากที่ใด [การวาดภาพสนาม](IMPLEMENTATION_LOG/docs/scenes/road/rendering.md) ตามดัชนีพิกเซลและพาเลตถึง VGA ส่วน [ระบบเสียง](IMPLEMENTATION_LOG/docs/subsystems/sound.md) ตามเพลงและเสียงรถถึงบัฟเฟอร์ Sound Blaster ทั้งสามบทอยู่ในสาขาท้องถิ่น `re-knowledge` ที่ `6c2c247`

## รุ่นเกมและหลักฐาน

ตรวจ SHA-256 ของ EXE ที่แพตช์ทั้งเก้าตัวใน `WorldRal/` เทียบ `manifest.json` ใน `prepare-world-rally.pyz` และเทียบไบต์ของส่วนที่เพิ่มในแต่ละ EXE กับสมาชิก `patches/*.bin` ใน zipapp โดยใช้ `new_data_pages_offset + payload_object_offset` เป็นตำแหน่งเริ่ม ทุกไฟล์ตรงกัน สำหรับ `ROAD.EXE` เลขทั้งสองคือ `0xDE00` กับ `0x98C00` และ hash ของไฟล์คือ `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ตรงกับรุ่นที่ใช้จับเสียง

| คำถาม | วิธีตรวจและสิ่งที่พบ |
| --- | --- |
| ชื่อไฟล์มาจากที่ไหน | ตรวจ `mount c ..` ใน config ของชุดพร้อมเล่น, ข้อความ CRLF 22 ไบต์ใน `WorldRal/ROOTS.DIR` และ `ROAD.EXE` ที่ `0x67F12` กับ `0x680D8` สำหรับชื่อทรัพยากรสนามและเลขเพลงตามลำดับ ชื่อแม่แบบ `C:\wrf\MUSIC\TRACK00.WAV` อยู่ในไบนารีที่ file offset `0xA7670` โค้ด `wav_start` แทนเลขสองหลักก่อนส่งพาธเต็มให้ DOS เปิด [ตัวอ่าน WAV](../tools/wav-patch/wav.c) |
| Scotland เปิดอะไร | จาก [trace ชุดแพตช์](logs/re-knowledge-phase-1-open.trace) พบ `ROAD.EXE` ที่บรรทัด 119, `LEVEL00.MAP` ที่ 129, `SKY00AP1.RAW` และ `SKY00AP2.RAW` ที่ 145–146, `CARS.MAW` ที่ 148, `ENGLAND.MOD` ที่ 158 และ `TRACK05.WAV` ที่ 159 |
| ภาพฉากหลังเป็นอะไร | อ่านความกว้าง ความสูง และจำนวนสีที่ไบต์ 8–13 แบบ big-endian ได้ 320×100 และ 256 สีทั้งสองไฟล์ ใช้ Pillow `Image.frombytes("P", (320, 100), data[800:])` แล้ว `putpalette(data[32:800])` ภาพแรกเป็นปราสาทกับแนวไม้ (SHA-256 `818d5f2e9e5af133fdb946f9a51a5510cf37b365a3d6627cd362e47566b66d49`) ภาพที่สองเป็นแนวเขาไกล (`52b2d699a4287b15425cf2fad8307c832ee970570dc72ecf968487a9a5360df0`) หลักฐานนี้ให้ตัวตนของภาพ ส่วนลำดับที่เกมซ้อนสองภาพไว้หลังถนนยังเป็นข้อเปิด |
| ส่งพิกเซลและสีอย่างไร | จุดเรียกงานจอ `0x72483 → 0x57529` มีเงื่อนไข แขนงที่ `0x57644` เริ่มปลายทางที่ framebuffer บวก 320 ไบต์ ใช้ `REP MOVSD` ที่ `0x57670` และ `REP STOSD` ที่ `0x57676` รวม `0x3DE0` dword หรือ 198 แถว อีกแขนงหนึ่งกระโดดไป `0x56067` การเขียนพาเลตกำหนดสีเริ่มต้นด้วย OUT ที่ `0x6733D` แล้วส่ง RGB รวม 768 ไบต์ผ่าน OUT ที่ `0x67348` จำนวน 198 แถวเป็นขนาดที่ตรวจได้ในแขนงแรก |
| วางเพลงทับเสียงรถที่ใด | IRQ เรียกตัวเชื่อมที่ `0x96CB8 → 0xA6A75` ภายในตัวเชื่อม `CALL 0x97A08` ให้เกมเขียนเสียงเอฟเฟกต์ก่อน แล้วที่ `0xA6AA8` จึง `CALL 0xA7177` โดยส่งบัฟเฟอร์ DMA เดียวกัน ไฟล์เพลงถูกอ่านใน foreground ของฉากที่ `0x308FF → 0xA6A62` ส่วนฉากที่ใช้ทางอิสระให้ตัวส่งเสียงดูแล DMA เอง [ตัวเชื่อมใน EXE](../tools/wav-patch/hooks.S) · [ตัวส่งเสียงอิสระ](../tools/wav-patch/solo.c) |

[ไบต์และคำสั่งที่ใช้](logs/re-knowledge-phase-3-media.asm) ระบุช่วงแบบ `[เริ่ม, จบ)` ในไฟล์หลังแพตช์ ใช้ GNU objdump กับ `-D -b binary -m i386 -M intel --insn-width=16 --start-address=... --stop-address=... WorldRal/ROAD.EXE` เพื่ออ่านซ้ำ การตรวจกราฟิกครอบคลุมช่วง `0xE13A–0xE195`, `0x34643–0x34666`, `0x56067–0x560F7`, `0x57529–0x57719`, `0x67292–0x673CD` และ `0x7247A–0x7249B` ตรวจการเข้าถึงรูทีนด้วยการค้น E8/E9 ใน `0xDE00–0x9F000` และตามคำสั่งที่ถอดได้จริง ตัวอย่าง `0x67331` เข้าถึงได้ต่อจาก CALL ที่ `0x6732C` การกวาด byte pattern อย่างเดียวบอกขอบเขตฟังก์ชันไม่ได้ ช่วงเริ่มถอดกลางคำสั่ง เช่น `0x57620` และ `0x67292` ใช้สำหรับหาบริบท แล้วตรวจจากต้นคำสั่งอีกครั้ง ส่วนเสียงตรวจทางเรียกทั้งสามจุดและตัวเชื่อมในช่วง `0xA6A00–0xA6ABB`

## ตรวจเสียงสองแหล่งจากคลิปที่เก็บไว้

[รายงานจากชุดพร้อมเล่น](logs/zip-to-playable/no-cd-race.json) ใช้เสียง 21 วินาทีหลังตรวจพบการเปิดเพลง ในรอบเพลงจริงจับคู่กับ TRACK05 ได้ 27 หน้าต่างกินช่วงเวลา 15 วินาที รอบควบคุมที่ป้อนความเงียบแทนเพลงยังพบเครื่องยนต์ (NCC 0.9825) และไม่พบแนวเวลาของเพลง

รอบเอกสารนี้ใช้ [คลิปที่ตัดจากรอบเพลงจริง](logs/zip-to-playable/no-cd-race.wav) ตรวจผลเดิมซ้ำจากตัวอย่างเสียงโดยตรง คลิปยาว 10 วินาที เป็น PCM สเตอริโอ 16 บิต 48 kHz เมื่อจัดแนวหน้าต่างที่ยังอยู่ในคลิป พบเพลง 15 หน้าต่าง ในช่วง 73.33 มิลลิวินาทีที่ตำแหน่ง 4 วินาทีของคลิป ค่าสหสัมพันธ์กับตัวอย่าง Engine หลังหักส่วนเพลงได้ 0.96509 และส่วนเบี่ยงเบนมาตรฐานของสัญญาณเพลงที่ประมาณได้มีค่า 0.005807 การเทียบนี้ใช้รายงานเดิมเพื่อระบุตำแหน่งกับอัตราการเล่นของ sample ส่วนค่าความตรงกันคำนวณใหม่จาก PCM

รันจากโฟลเดอร์งานด้วย Python ที่มี NumPy และ [ฟังก์ชันเทียบสัญญาณจากการทดสอบเกม](../scripts/verify_no_cd.py)

```python
from pathlib import Path
import json, sys, wave
import numpy as np

sys.path.insert(0, "scripts")
import verify_no_cd as audio

base = Path("logs/zip-to-playable")
report = json.loads((base / "no-cd-race.json").read_text())
with wave.open(str(base / report["excerpt_file"]), "rb") as f:
    pcm = np.frombuffer(f.readframes(f.getnframes()), dtype="<i2").reshape(-1, 2)
    clip = audio.mono_3khz(pcm / 32767, f.getframerate())
inside = report["joint_window_seconds_into_excerpt"]
start = round(3000 * (report["joint_window_seconds_after_race_open"] - inside))
mix = np.r_[np.zeros(start), clip]
ref = audio.wave_reference(Path("."))
anchors = audio.align_music(mix, ref)
residual, music = audio.fit_sources(mix, ref, anchors)
at = start + round(inside * 3000)
window = slice(at, at + 220)
bank = audio.engine_sample(Path("."))
indexes = report["engine_sample_source_offset"] + np.arange(220) * report["engine_pitch_hz"] / 3000
engine = np.interp(indexes, np.arange(len(bank)), bank)
print(len(anchors), np.corrcoef(residual[window], engine)[0, 1], np.std(music[window]))
```

## ตรวจเอกสารและสร้างกลับ

[สคริปต์ตรวจเอกสาร](../scripts/verify_re_knowledge_docs.py) รองรับฉบับเฟส 1–3 ตรวจลิงก์ภายในและ anchor ก่อนคัดลอกเฉพาะหน้าของฉบับที่ระบุ โฟลเดอร์งานและ checkout เฟส 3 ผ่าน **8 หน้า 39 ลิงก์** ผังเสียงในบท Sound Blaster เรนเดอร์เป็น SVG ได้ 6 โหนด 5 ลูกศร สคริปต์ตรวจพบหน้าที่หาย จุดอ้างอิงที่หาย และลิงก์ที่ชี้ข้ามไปเฟส 4 ในสำเนาทดสอบ

```sh
python3 scripts/verify_re_knowledge_docs.py --phase 3
python3 scripts/verify_re_knowledge_docs.py --phase 3 --copy-to /path/to/re-knowledge/docs
```

[Unified diff เฟส 3](2026-12-02-re-knowledge-phase-3.patch) ต่อจาก [เฟส 2](2026-12-02-re-knowledge-phase-2.patch) และ [เฟส 1](2026-12-02-re-knowledge-phase-1.patch) ทดสอบจากโฟลเดอร์ว่างแล้ว ได้เอกสารทั้งแปดหน้าและสคริปต์ตรงกับชุดส่งมอบทุกไบต์

```sh
phase_dir=$(mktemp -d)
for phase in 1 2 3; do
    patch --batch -s -d "$phase_dir" -p1 < "IMPLEMENTATION_LOG/2026-12-02-re-knowledge-phase-$phase.patch"
done
python3 "$phase_dir/scripts/verify_re_knowledge_docs.py" --phase 3
```
