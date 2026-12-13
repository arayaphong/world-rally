# ROAD.EXE · จุดเข้า DOS จาก C

ขั้นต่อจากการเก็บฐานอ้างอิง 1.3.9 บิลด์ `road_entry.c` เป็น DOS MZ เพื่อให้ RALLY เรียก `ROAD.EXE` แล้วให้ DOS EXEC ไบนารีเกมชุด WAV ที่วางติดกันชื่อ `ROADREF.EXE` การแข่งและการโหลดทรัพยากรทำงานในไบนารีเกมชุด WAV ตัวเดิม [บันทึกฐานอ้างอิง ROAD](2026-12-05-road-dosbox-baseline.md) · [ซอร์สจุดเข้า C](../tools/decomp/src/dos/road_entry.c)

จุดเข้าใช้รันไทม์ DOS ร่วมกับ RALLY ซึ่งย่อพื้นที่ของโปรแกรมแม่ก่อน `INT 21h AX=4B00h` และเก็บ SS:SP ข้าม EXEC ใช้ชื่อไฟล์สั้นแบบ relative เพราะ RALLY ตั้งไดเรกทอรีปัจจุบันเป็นไดเรกทอรีเกมก่อนเรียก `ROAD.EXE` เมื่อโปรแกรมลูกคืน DOS ให้ส่งไบต์ต่ำของผล `AH=4Dh` กลับไปยัง RALLY และส่งรหัสข้อผิดพลาดจาก EXEC เมื่อ DOS ตั้ง carry บล็อกที่ `A000:FA00` เป็นพื้นที่แชร์โดยตรง โปรแกรมลูกอ่านและอัปเดตบล็อกนี้ที่ตำแหน่งเดิม [รันไทม์ DOS](../tools/decomp/src/dos/rally_runtime.S#L123)

## บิลด์และรันซ้ำ

ใช้ชุดเกมหลังแพตช์จากขั้น 1.3.8, บิลด์ BOINK ที่ปิดเฟสแล้ว, GCC และ GNU Binutils ใช้ DOSBox Staging 0.83.1, Python, Pillow, FFmpeg และ X11/XWayland ผ่าน `DISPLAY` เพื่อส่งปุ่มไปยังหน้าต่าง DOSBox ของรอบทดสอบ กำหนดพาธผลลัพธ์ใหม่สำหรับแต่ละรอบ

```sh
mkdir -p build/road/phase-1-3-9/c-entry
python3 -B tools/decomp/tools/build_road_entry.py \
  build/road/phase-1-3-9/c-entry/ROAD.EXE
python3 -B tools/decomp/tools/check_road_entry_dosbox.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/dosbox-1-3-8/verified/BOINK.EXE \
  build/road/phase-1-3-9/c-entry/ROAD.EXE \
  build/road/phase-1-3-9/c-entry/recheck
```

สคริปต์สร้างสำเนาเกมแยกสำหรับ DOSBox รอบอ้างอิงเรียกไบนารี ROAD ที่แพตช์แล้วโดยตรง รอบ C ย้ายไฟล์นั้นเป็น `ROADREF.EXE` ในสำเนาและวางผลบิลด์เป็น `ROAD.EXE` ทั้งสองรอบใช้สำเนา RALLY ที่เก็บบล็อกก่อน EXEC จากเมนูจริง และใช้ BOINK SHA-256 `cf06358fbf91310badfb076e69e43a399a45e5a792e288a7d463293c97c539d7` ส่งปุ่มคันเร่งค้างด้วยขั้นตอนเดียวกันในแต่ละรอบ [สคริปต์เปรียบเทียบ](../tools/decomp/tools/check_road_entry_dosbox.py) · [ค่าอินพุตขับจากฐานอ้างอิง](2026-12-05-road-dosbox-baseline.md#ทำซ้ำ)

## จุดตรวจ

- จุดเข้า C บิลด์ซ้ำได้ตรงกันทุกไบต์ SHA-256 `012bd5dc4777ce0ccddd714fd87285526106b7281a53b896a284761daf011d6e` ไบนารีเกมที่ถูกเรียกเป็น SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ตรงกับรอบเรียกโดยตรง
- โพรบ DOS ตรวจรหัสคืน `37` จากโปรแกรมลูกที่สังเคราะห์ขึ้น โปรแกรมลูกตรวจและเขียนกลับให้ครบทั้ง 219 ไบต์ รอบที่ขาด `ROADREF.EXE` ได้ DOS `2` และบล็อกก่อน/หลัง EXEC ตรงกัน [ซอร์สโพรบ](../tools/decomp/tests/road_entry_probe.c) · [ซอร์สโปรแกรมลูกทดสอบ](../tools/decomp/tests/road_entry_test_engine.c)
- รอบเกมจริงได้บล็อกก่อนเรียก ROAD ตรงกันครบ 219 ไบต์ โดยมี selector `FFFFFFFFh` การ์ดเสียงและข้อมูลสนามใช้ค่าตั้งเดียวกัน เปิด `LEVEL00.MAP`, `.COD`, `.POS`, `.OBJ` และ `TRACK05.WAV` ตามลำดับ ชุดผ่านจุดเข้า C เปิด `ROADREF.EXE` เพิ่มหนึ่งรายการก่อนอ่านสนาม เฟรม VGA พร้อมออกตัวตรงกันทุกพิกเซล SHA-256 `f61652a7663c4571f5b02cd9e22b57354199fe4f2fc6c5b4e28c2b991fd5b942` [ลำดับไฟล์และบล็อก](evidence/2026-12-06-road-c-entry/comparison.json) · [ผลเทียบเฟรม](evidence/2026-12-06-road-c-entry/ready-compare.json)
- หลังส่งอินพุตกดค้าง ทั้งสองรอบแสดงรอบ `1/4` มีสัญญาณ PCM และ DOSBox รายงาน illegal read/write เท่ากับศูนย์ ตัวตรวจใช้ mask สีของตัวเลขในพื้นที่ `x=24..29, y=84..97` เพราะกรอบที่กว้างขึ้นรวมฉากหลังสีขาวและทำให้คะแนนเทียบเลขรอบผิด แฮชภาพระหว่างขับและค่า RMS เป็นข้อมูลรอบจับแต่ละครั้ง เกณฑ์ที่ใช้ตรงจุดนี้คือเลขรอบและการมีสัญญาณเสียง [ภาพขับผ่านจุดเข้า C](evidence/2026-12-06-road-c-entry/scotland-driving.png)

## จังหวะเริ่มเสียง

วัดเพิ่มจาก AVI ของ DOSBox ที่บันทึกไว้สองคู่ ใช้เฟรม Scotland แรกหลังจอดำเป็นจุดอ้างอิง และหา PCM สเตอริโอ 48 kHz ที่เริ่มมีสัญญาณต่อเนื่องหลังช่วงเงียบ ผลต่างคิดจากเวลาเสียงเริ่มลบเวลาเฟรมแรกในแต่ละไฟล์ จากนั้นนำเวลาของรอบผ่านจุดเข้า C ลบด้วยรอบที่เรียก ROAD โดยตรง

| คู่ที่บันทึก | เรียก ROAD โดยตรง | ผ่านจุดเข้า C | ผลต่าง |
| --- | ---: | ---: | ---: |
| `dosbox` | 921.7 ms | 926.1 ms | +4.4 ms |
| `recheck` | 903.4 ms | 913.5 ms | +10.1 ms |

ผลต่างทั้งสองคู่อยู่ภายในหนึ่งช่วงรีเฟรช VGA ของไฟล์จับภาพ (14.27 ms) ค่านี้วัดจุดเริ่มของเสียงรวมที่ DOSBox บันทึก เพลง เอฟเฟกต์รายตัว และเสียงตลอดการแข่งยังอยู่นอกจุดตรวจนี้ [ผลวัดและแฮชไฟล์ AVI](evidence/2026-12-06-road-c-entry/audio-onset.json) · [ตัววัดเวลา](../tools/decomp/tools/measure_road_audio_onset.py)

```sh
python3 -B tools/decomp/tools/measure_road_audio_onset.py \
  build/road/phase-1-3-9/c-entry/dosbox \
  build/road/phase-1-3-9/c-entry/recheck
```

รอบตรวจเพิ่มเติมมีการแยกเสียงเพลงกับเสียงไฟนับถอยหลังและวัดการเบรกจาก HUD [ผลทดสอบขณะขับ](2026-12-06-road-dosbox-replay.md)
