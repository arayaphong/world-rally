# 1.4.4 · คืนจังหวะภาพพร้อมออกตัว Scotland ใน ROAD

ROAD จากชุด WAV อ้างอิงคือ SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` บิลด์ก่อนแก้คือ `f7cbbcf47965947cdd2658f1f19d6d9596b9631ec5d8ee53231cc679aba8d888` ผลบิลด์หลังแก้คือ `3944f6fdcbd8cd46d61cd93e9a4113f40f8ab273e4142be0fae4dd5da4c977c7` [ผลตรวจครั้งก่อน](2026-12-11-modern-os-port-1-4-4-scotland.md)

**ผ่านข้อ 1.4.4** ตัวตรวจชุดรวมคืน `0` ภาพพร้อมออกตัวเฟรม 2710 ตรงกับอ้างอิงครบ 64,000 พิกเซล และมีเฟรมพร้อมออกตัวตรงร่วมกัน 105 เฟรม (นับภาพที่ซ้ำครั้งเดียว) เมนู START และ BOINK ก่อนเรียก ROAD ตรงกันทุกพิกเซล ลำดับและสถานะส่งต่อ 219 ไบต์ตรงครบ 15 จุด ฉากที่จบทั้งเจ็ดคืน DOS `0` ชุดบิลด์ใช้ `LEVEL00.MAP` และ `TRACK05.WAV` แฮชเดียวกับอ้างอิง ขับขึ้น `LAP 1/4` ที่ 124 กม./ชม. [ผลเทียบชุดรวม](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/scotland/comparison.json) · [trace](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/scotland/handoff.json) · [ภาพพร้อมออกตัว](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/scotland/candidate-ready.png) · [ภาพขณะขับ](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/scotland/candidate-lap-one.png)

เทียบ PCM สนามจากห้าหน้าต่างเดิม มีสัญญาณทั้งสองฝั่ง ที่ +3 วินาทีจากเฟรม HUD พร้อมออกตัวแรก ชุดบิลด์เลื่อน −342.5 มิลลิวินาทีเพื่อได้ค่าสหสัมพันธ์สูงสุด หลักฐานยังยืนยันความตรงกันของจังหวะ PCM แบบมิกซ์ไม่ได้ [PCM รอบชุดบิลด์และฉากเปิด](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/scotland/pcm.tar.gz) · [PCM อ้างอิง](evidence/2026-12-11-modern-os-port-1-4-6/scotland/pcm.tar.gz)

High Scores ผ่านซ้ำในชุดเดียวกัน ภาพตารางตรงกับอ้างอิงและสถานะส่งต่อ 13 จุดตรงทั้งหมด รอบตรวจเสียงแรกมีเพียงหนึ่งหน้าต่างผ่านเกณฑ์ `0.99` แม้เทียบอ้างอิงกับอ้างอิงรันซ้ำ จึงรันตัวตรวจ PCM เดิมซ้ำเฉพาะขั้นเสียง ผลรอบนั้นทั้งสองฝั่งมีสหสัมพันธ์ผ่านครบสี่หน้าต่างและเครื่องหมาย VGA ต่างไม่เกินหนึ่งเฟรม จากนั้นนำผลเสียงใหม่มาตรวจร่วมกับผลภาพ พาเลต และ trace จากรอบชุดรวม ได้ครบ 11 จุดตรวจ [ผลเสียงรอบแรก](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/high-scores/initial-audio.json) · [ผลเสียงรันซ้ำ](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/high-scores/audio-detail/report.json) · [ผลเทียบ High Scores](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/high-scores/comparison.json)

## สาเหตุและหลักฐาน

ในเฟรม VGA ที่ใกล้ที่สุด ทั้ง 49 พิกเซลของอ้างอิงมี RGB `(49,36,36)` ซึ่งเป็นสี DAC ของดัชนี `0x3F` ที่รูทีนเงาเขียนลงบัฟเฟอร์ก่อนวาดรถ โพรบเก็บทั้งภาพหลังพื้นถนน หลังเงา และหลังวาดสไปรต์ จุดจับในโหมดกราฟิก 1 แสดงว่าบิลด์เก่าทั้งสองฝั่งวาดเงารูปร่างเดียวกันที่เฟรมซึ่งเงาทำงาน ใน AVI จากเมนูพบเงาสองตำแหน่งสลับกันและเฟรมที่ไม่มีเงาทั้งสองรุ่น เฟรมใกล้ที่สุดของชุดบิลด์เดิมตรงกันเฉพาะเมื่อเงาหาย ส่วนเฟรมที่มีเงาตรงตำแหน่งกับอ้างอิงยังมีพิกเซลส่วนอื่นต่างกัน 128 จุด

ตรวจคำสั่งของ LE ออบเจ็กต์ 1 ด้วย REA 6.10.1 และ Ghidra 12.2 จากอิมเมจที่ `load_le` ใช้ fixup ที่ฐาน `0x10000` SHA-256 `b8e2b7d0d5ddb63b19ae65b4a666061131239058f654099822ffe7fa5477ca94` การอ่านข้ามอ้างอิงด้วยค่า offset ดิบอย่างเดียวหา operand เดิมไม่พบ จึงตรวจตาราง fixup ซึ่งแสดงที่อ่านเฟสเงา `0x45BB3` จุดเขียนคาบที่ `0x5252C` และผลของฟิลด์ที่ `0x45BBD` ฟังก์ชัน `0x45A90` เพิ่มตัวนับเงาตามรอบวาดและสลับเฟสเมื่อวาด ส่วน `0x56E` รอติ๊กฮาร์ดแวร์และนำจำนวนติ๊กจริงจาก `0x141FE` ไปใส่ `0x14200` เพื่อใช้กับการจำลอง รอบเรียกจาก `0x22AFA` อยู่ก่อนลูปฉาก [REA เงาและตัวนับติ๊ก](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/road-shadow-ticks.rea.json) · [บัญชีการวาดเดิม](2026-12-08-road-render-inventory.md)

โพรบใหม่จับก่อน CALL ส่งภาพที่ LE `0x64683` โดยใช้ handoff 219 ไบต์จากการรันชุดรวมจริง ในเฟรมแรกที่แสดง (หมายเลข 2) อ้างอิงมี `1` ติ๊ก ส่วนบิลด์เดิมมี `2` ตั้งแต่เฟรมถัดไปทั้งสองชุดมี `2` ติ๊ก เฟสและตัวนับแอนิเมชันรถจึงคลาดตลอด 312 เฟรมที่ตรวจ ตัวนับถอยหลังและระยะของรถคันหนึ่งคลาดด้วย ขณะที่เฟสและตัวนับของเงาตรงกันตามเลขเฟรม ความต่างในการใช้เวลาวาดจึงเปลี่ยนการจับคู่ระหว่างเงาที่สลับตามเฟรมกับภาพรถและสนามที่ขยับตามติ๊ก [โพรบก่อนแก้](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/timing-before.json) · [โพรบหลังแก้](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/timing-fixed.json)

| การรันจากเมนูใน DOSBox | พิกเซลต่างจากเฟรมพร้อมออกตัวที่ใกล้ที่สุด |
| --- | --- |
| บิลด์เก่าแบบครบชุด | 49 |
| คืนเฉพาะทางฉายแถว / คัดฉากหลัง / วาดผิวถนน | 49 / 291 / 49 |
| คืนคู่ฉายแถวกับฉากหลัง / ฉายแถวกับผิวถนน | 49 / 49 |
| คืนคู่ฉากหลังกับผิวถนน | 0 |
| เปิด `-O3 -minline-all-stringops` ให้ C ฉากหลังและพื้นถนนทั้งหน่วย | 291 |
| บิลด์แก้จังหวะด้วยหน่วยคัดและวาดพิกเซล | 0 |

รอบบิลด์ระหว่างทางบางขั้นให้ภาพต่างจากอ้างอิงด้วยจำนวนอื่น เช่น บิลด์หลังย้าย HUD เวลาและความเร็วให้ 320 พิกเซล ผลนี้ใช้ระบุความไวต่อเวลาของลูปรวม หลักฐาน A/B ที่ใช้เลือกแพตช์คือรุ่นรวมเดียวกันที่คืน CALL เฉพาะจุด บันทึก hash และ before/after แยกสำหรับสำเนาทดลอง [ผลบิลด์ระหว่างทาง](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/replay-intermediates.json) · [ผลคืนทีละจุด](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/replay-restorations.json) · [ผลคืนเป็นคู่และลอง `-O3`](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/replay-pairs.json) · [ไบต์ CALL ที่คืน](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/reverted-calls.json)

## การแก้และตรวจเฉพาะส่วน

- ฉากหลังใช้ `REP MOVSD` สำหรับช่วงเต็ม DWORD และคัดไบต์ที่เหลือ โดยใช้ตัวบอกช่วงโปร่งใสและทึบจาก C เหมือนเดิม
- ถนนแบบมีพื้นผิวเรียกใช้ชุดคำสั่งวาดพิกเซลแบบคลี่ลูปของเกมที่ LE `0x537C6` ตัว C ยังคำนวณว่าจะวาดแถวไหน เลื่อนพื้นผิวเท่าไร และตัดขอบที่ไหน จุดเข้าคือ `0x537C6 + 9 × (320 − จำนวนพิกเซล)` ค่าเดียวกันใน EAX เป็นเศษเริ่มต้นของการเดินพื้นผิว ตัวเชื่อมส่งตัวชี้ปลายทางและต้นทางผ่าน EDI/ESI ส่งระยะเลื่อนผ่าน EBX/ECX แล้วคืน EAX พร้อมค่าเศษล่าสุด ทางออกเดิมที่ `0x54306` ดึง EDI/EBX จากสแตกของชุดคำสั่ง ตัวเชื่อมจึงวางสองค่านี้ก่อนกระโดดเข้า
- บิลด์ต่อ payload คัดฉากและพื้นถนนผ่านจุดเรียกเดิม รายงาน JSON บันทึกไบต์ CALL ก่อนและหลัง ออฟเซ็ตไฟล์ ชื่อสัญลักษณ์ และ SHA-256 ของ payload กับไฟล์ผลลัพธ์ [ซอร์สฉากหลัง](../tools/decomp/src/dos/road_sky.c) · [ซอร์สพื้นถนน](../tools/decomp/src/dos/road_ground_render.c) · [ตัวเชื่อม i386](../tools/decomp/src/dos/road_ground_render_abi.S) · [assembly ช่องวาดพิกเซล](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/raster-le.asm) · [diff CALL ของบิลด์ใช้งาน](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/release-call-diff.json) · [รายงานแพตช์ตัววาด](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/ground-patch.json) · [แพตช์บิลด์ ROAD สุดท้าย](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/road-patch.json)

หลังแก้ ตัวตรวจเวลาตรงทั้ง 11 ฟิลด์ครบ 312 เฟรม รวมติ๊กสะสม 623 ตรงกับอ้างอิง เทียบกับบิลด์เดิมที่ได้ 624 การตรวจฉายถนน ฉากหลัง ดัชนีพิกเซลและพาเลตผ่านครบ 20 กรณีจากโหมด 0–3 ครอบคลุมทางตรงพร้อมออกตัว ทางโค้ง สีพื้นแบบเรียบ พื้นผิวสะพาน และการวนแถวสนาม [โหมด 0](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/ground-mode0.json) · [โหมด 1](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/ground-mode1.json) · [โหมด 2](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/ground-mode2.json) · [โหมด 3](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/ground-mode3.json)

## ทำซ้ำ

ใช้ `prepare-world-rally.pyz` จาก checkout, ZIP เกมเดิม, Python 3.14.10 พร้อม Pillow, GCC 16.2.1, GNU Binutils 2.47, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 (8888e) รอบผ่านเมนูใช้ X11 ที่ส่งคีย์ได้ ผลประกอบจากไดเรกทอรีใหม่ตรงกับบัญชี SHA-256 ทั้งสิบพาธ และ DOSBox อ่าน manifest ตรงครบ 20 รายการ [รายงานบิลด์สองรอบ](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/build-report.json) · [manifest ชุดบิลด์](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/candidate.manifest.json) · [ตรวจการอ่านผ่าน DOSBox](evidence/2026-12-11-modern-os-port-1-4-4-road-fix/mounts.json)

```bash
out=build/scotland-road-repro
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
python3 -B tools/decomp/tools/assemble_phase_1_4.py prepare-world-rally.pyz \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip "$out/assembly"
python3 -B tools/decomp/tools/check_road_ready_timing.py "$out/assembly/reference" "$dosbox" \
  IMPLEMENTATION_LOG/evidence/2026-12-11-modern-os-port-1-4-6/scotland/reference-handoff.json \
  "$out/assembly/candidate/WorldRal/ROAD.EXE" "$out/timing"
python3 -B tools/decomp/tools/check_phase_1_4_scotland.py "$out/assembly" build/phase-1-4-6/baseline \
  "$dosbox" "$out/scotland"
```

ตัวโพรบอ่านสถานะก่อนนำภาพขึ้นจอทุกเฟรมตั้งแต่ 2 ถึง 313 เก็บลงหน่วยความจำก่อนเขียน `CLOCK.OUT` ทีเดียว ระเบียนละ 32 ไบต์ little-endian โดยเรียง dword ติ๊ก, signed dword นับถอยหลัง, word เฟสและตัวนับแอนิเมชันรถ, signed word เฟสเงาและ word หมายเลขเงา, signed word คาบเงาและ word ตัวนับเงา แล้วตามด้วย dword ระยะรถสองคันและค่าซูม จะได้ `ready-timing.json` และข้อมูลดิบ ฝั่งก่อนแก้ใช้ไฟล์ ROAD hash `f7cbbcf…` ซึ่งช่วงพื้นผิวทำทีละพิกเซลด้วยการแทน byte ต่ำในตัวสะสมด้วยค่า texture บวก step ใช้ carry เลื่อน texture แล้วเขียน byte ต่ำ ส่วนฉากหลังคัดช่วง DWORD ในลูป C และคัดเศษทีละไบต์ [ซอร์สโพรบ](../tools/decomp/tests/road_ready_timing_probe.S) · [ตัวตรวจเวลา](../tools/decomp/tools/check_road_ready_timing.py) · [ตัวตรวจชุดรวม](../tools/decomp/tools/check_phase_1_4_scotland.py)

สำหรับรอบตั้งแต่ ZIP ถึงผลเทียบทั้งสองเส้นทางในคำสั่งเดียว ให้เรียก `verify_phase_1_4.py` ตามข้อ 1.4.6 สคริปต์ใช้บัญชีของบิลด์ ROAD ที่แก้แล้วและเก็บอ้างอิงใหม่ [คำสั่งรันเต็ม](2026-12-11-modern-os-port-1-4-6-verification.md#ทำซ้ำ)
