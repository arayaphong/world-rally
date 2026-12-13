# 1.3.5 · หลักฐานภาพและการทดสอบ WAV ของ BIGI

[ผลตรวจล่าสุดของ BIGI.EXE จาก C](2026-12-05-modern-os-port-1-3-5-bigi-rebuild.md)

**ตรวจได้บางส่วน** เก็บเฟรมจริงและตัวอย่าง PCM จาก BIGI ที่เตรียมแล้ว และบิลด์ชุดทดสอบฝั่ง WAV/Sound Blaster จาก C รันบน DOSBox เกณฑ์บิลด์ `BIGI.EXE` ทั้งตัวเป็น C ยังไม่ผ่าน การตรวจภาพและการส่งต่อถึง START ใช้ฉากเฉพาะของเกมจากไบนารีอ้างอิง [แผน 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ตัวตรวจ BIGI](../tools/decomp/tools/check_bigi_game.py) · [ตัวตรวจ WAV จาก C](../tools/decomp/tools/check_wav_dma.py)

การตรวจรอบถัดมาครอบคลุมตัวอ่านภาพ RAW และ PAR จาก C บน Linux และ DOS [ผลและวิธีทำซ้ำ](2026-12-05-modern-os-port-1-3-5-media-readers.md)

| ไฟล์จากชุดที่เตรียมแล้ว | SHA-256 |
| --- | --- |
| `WorldRal/BIGI/BIGI.EXE` | `6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb` |
| `wrf/BIGI/INTROBCK.RAW` | `bc11135c6fb619f2ac7a8e9ccc3eb62b0496721ba0cbf23af4400279494664f2` |
| `wrf/BIGI/TITLE.RAW` | `e6a04d3cc870b4ea0d8c59d782393e0109a810b9cc74503604d3f98a598496c2` |
| `wrf/MUSIC/TRACK19.WAV` | `b150fe04900e26e62fae90550e060bdfe2d2c38b1c14af4db8920a87b618761a` |

## จาก REA ถึงจุดตรวจ

REA 6.10.1 ปฏิเสธการเปิด MZ+LE โดยตรงด้วย `target_unavailable` จึงแมป object 1 ที่ฐาน `0x10000` ด้วยตัวอ่าน LE ของโครงการ แล้วเปิด ELF ชั่วคราวด้วย Ghidra 12.2 จุดเข้า LE `0x10343` กระโดดไป `0x32B75` ตำแหน่งที่ระบุใช้ linear address ใน ELF และแปลงเป็น file offset โดยลบ `0x7C00` REA ส่ง pseudo-C กลับสำหรับ `0x32B75`, `0x337C2`, `0x7B974` และ `0x7C676` จาก evidence ID `ev_8917fbcd7c15bd6da02f76bcc9945283f2b0968dec127219166517b2cfcf6304` [ข้อมูลการแมป](evidence/2026-12-05-bigi-checkpoint/reference-le.json) · [REA](evidence/2026-12-05-bigi-checkpoint/entry.rea.json)

- จากการอ่านไฟล์ `INTROBCK.RAW` เก็บภาพ indexed 640×200 และ `TITLE.RAW` ขนาด 300×112 รูปแบบมี word แบบ big-endian ที่ไบต์ 8–13 และตาราง RGB เริ่มที่ไบต์ 32 ตามด้วยพิกเซลที่ไบต์ 800 ชุดเปิดฉากยังใช้ PAR แบบ scanline ซึ่ง dword แบบ little-endian ตัวแรกของระเบียนชี้ไปยังระเบียนถัดไป
- จาก assembly ที่ `0x7B974` โปรแกรมล้าง VGA และ DAC ก่อนโหลดทรัพยากร ที่ `0x344E5` มีการเตรียมและปรับขนาดภาพจาก ASIZ9 โดยเขียนไปยัง VGA ก่อนขอเปิด WAV ดัชนีพิกเซลสองเฟรมแรกจึงต่างกันแม้ DAC ยังดำทั้งชุด ลำดับภาพเปิดประกอบจากหลายแหล่งและเปลี่ยนตามสถานะในโปรแกรมบริเวณ `0x7BB2A–0x7BC27` [trace ตัวอ้างอิง](evidence/2026-12-05-bigi-checkpoint/reference.trace)
- จากรอบ headless ปกติ BIGI อ่านไฟล์ภาพทั้งสองครบก่อนเปิด `C:\wrf\MUSIC\TRACK19.WAV` มี VGA index hash `16b53fd4` และ `22f45128` ออก DOS 0 แล้วส่งบล็อก 219 ไบต์ให้ RALLY เรียก START เฟรมเมนูได้ RGB FNV-1a `9f7e9fa9` โปรแกรมอ่านพอร์ตคีย์บอร์ดแล้วเลือกทางจบเร็วใน runner ชุดปกติ ทางออกนี้มี DWORD `1` ที่ offset `CBh` และคงค่า `FFFFFFFFh` ที่ `CFh` [ผลตรวจชุดเกม](evidence/2026-12-05-bigi-checkpoint/reference.json)
- รอบบันทึกภาพตั้งค่าพอร์ตคีย์บอร์ดทดสอบให้เริ่มจาก `80h` แล้วจึงกด Enter เมื่อ DSP ส่ง PCM ครบอย่างน้อย 45,000 ไบต์ เฟรม 320×200 ที่ runner เก็บมี RGB FNV-1a `af2d666f` และ PPM SHA-256 `bf30e1c6eb751c1e34d98669f7feadbd81eb6d8194508d37fc52af0d7fde7b36` ค่าที่เปลี่ยนเป็นการป้อนอินพุตของ runner สำเนาทดสอบ [เฟรม](evidence/2026-12-05-bigi-checkpoint/opening.png) · [trace](evidence/2026-12-05-bigi-checkpoint/key.trace) · [แพตช์ทดสอบ](evidence/2026-12-05-bigi-checkpoint/keyboard-capture.patch)

## PCM จากตัวอ้างอิงและโปรแกรม C

runner ส่งออกตัวอย่างต้นทาง 1,024 ไบต์ที่ DMA อ่านจริงผ่าน `WRF_BIGI_PCM` ใช้ `WRF_BIGI_FRAME` เพื่อบันทึก RGB ของเฟรมที่สว่างที่สุดตามจุดสังเกตเป็น PPM ทั้งสองตัวเลือกเก็บข้อมูลจากอุปกรณ์จำลองโดยไม่แก้จังหวะคีย์บอร์ดของ runner ปกติ

BIGI ใช้ DMA ช่อง 1, PCM โมโน 8 บิต 22,222 Hz และวงแหวน 16,384 ไบต์ ในรอบ headless DMA อ่าน 6,059 ไบต์ ตัวอย่าง 1,024 ไบต์ตรงทุกไบต์กับผลแปลงจาก WAV ต้นทางสเตอริโอ 16 บิต 44,100 Hz ได้ SHA-256 `b93585cb87623772f425a153750e64840d42a57de6db668a5d9c5a4da291d9a9` และ FNV-1a `30ed5923`

ชุด C แยกใช้ `wav.c` และ `solo.c` ที่เป็นซอร์สในโครงการ บิลด์เป็น LE ด้วย GCC 16.2.1 i386 และ GNU Binutils 2.47 ใช้ MZ extender จาก SETUP ในชุดพร้อมเล่น กำหนด sbpro2 ที่ 220h, IRQ 7, DMA 1 แล้วรอให้ตัวนับ DMA ยืนยันว่าอ่านอย่างน้อย 1,024 ไบต์ จากนั้นหยุดช่องชั่วคราวเพื่ออ่านตำแหน่งและเทียบข้อมูลวงแหวนส่วนที่ส่งไปแล้ว DOSBox Staging 0.83.1 ให้ค่า SHA-256 และ FNV-1a ตรงกับตัวอ้างอิง การทดสอบวัดข้อมูลดิจิทัลฝั่ง DMA [ซอร์สชุดทดสอบ](../tools/decomp/tests/wav_dma_probe.c) · [ผล DOSBox](evidence/2026-12-05-bigi-checkpoint/dosbox-audio.json)

## ทำซ้ำ

ใช้ ZIP ต้นทางและ `prepare-world-rally.pyz` จากราก repository สคริปต์แรกเปิดเกมอ้างอิงผ่าน `run.sh --step 3.1` และตรวจภาพ เสียงดิจิทัล และการส่งต่อถึง START สคริปต์ที่สองบิลด์และรันชุด WAV จาก C ใน DOSBox

```sh
work=$(mktemp -d)
python3 tools/decomp/tools/check_bigi_game.py prepare-world-rally.pyz \
  "World_Rally_Fever_-_Born_on_the_Road_1996.zip" "$work/reference" --require-captures
python3 prepare-world-rally.pyz --output "$work/game"
python3 tools/decomp/tools/check_wav_dma.py "$work/game/WorldRal/SETUP/SETUP.EXE" \
  "$work/game/wrf/MUSIC/TRACK19.WAV" \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox "$work/dosbox-audio.json"
```

สำหรับเฟรมสว่าง ให้ใช้ runner สำเนาทดสอบที่ป้อนคีย์ตาม PCM ดังนี้

```sh
mkdir -p "$work/capture-src/scripts"
cp -a runner "$work/capture-src/"
cp scripts/build_runner.sh "$work/capture-src/scripts/"
patch -d "$work/capture-src" -p1 \
  < IMPLEMENTATION_LOG/evidence/2026-12-05-bigi-checkpoint/keyboard-capture.patch
"$work/capture-src/scripts/build_runner.sh" "$work/key-runner"
WRF_BIGI_FRAME="$work/opening.ppm" WRF_BIGI_PCM="$work/dma.u8" \
  "$work/key-runner" --step 2.11 "$work/game/WorldRal/RALLY.EXE"
```
