# ตารางรายเคสของ ROAD สำหรับรถกับวัตถุ

14 ธันวาคม 2026 · `gameplay` · โค้ดเกม native เดียวกับ `dc08e7dc` · คำค้น `ROAD.EXE`, การตรวจสัมผัส, กรอบชน, ลำดับวัตถุ, `LEVEL00`, `LEVEL21`, `0x4C26E`, `0x5A2F4`

รอบนี้ทำตารางหลักจากพฤติกรรมของ `ROAD.EXE` รุ่น WAV ที่รันใน DOSBox Staging `0.83.1 (8888e)` ไบนารีอ้างอิง SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` โพรบเข้าที่คำสั่งเรียก `LE 0x646C3` เพื่อเรียกรูทีนตรวจสัมผัสเดิม `0x4C26E` เวอร์ชัน native ที่ใช้ทดสอบคอมไพล์จาก `src/native/` โดยไฟล์ `src/native/scenes/road/road.cpp` มี SHA-256 `6b894e4976e97f47c4836bcb237fa05081663e42f708f052896d8018cbdb1e73` [สัญญาตรวจสัมผัสของ ROAD](2026-12-07-road-object-contact-c.md#รอยต่อในลูปแข่ง) · [ค่ากำกับการตรวจซ้ำ](evidence/2026-12-14-road-object-cases/recheck.json)

## ตารางและขอบเขตที่ยืนยัน

| ตาราง | ผลที่เก็บ | ขอบเขตของผล |
| --- | --- | --- |
| [ตาราง 177 เคส](evidence/2026-12-14-road-object-cases/case-catalog.csv) | ผล DOSBox ผ่าน 177 เคส แบ่งเป็นตรวจสัมผัสเดิม 50 เงื่อนไขขอบและลำดับเพิ่ม 20 ใช้ข้อมูลสนามจริงเพิ่ม 11 สัมผัสวัตถุที่สร้างจากไอเท็ม 5 ตอบสนองหลังชน 32 อัปเดตวัตถุเคลื่อนที่ 30 และตรวจรถคู่ 29 | แต่ละเคสมีสรุปสถานะตั้งต้น ช่วงไบต์ของข้อมูลทดสอบและผลลัพธ์ ค่าคาดและค่าที่วัดได้ ค่าออฟเซ็ตของไฟล์ `.gz` นับหลังคลายไฟล์ ผล native ที่รวมในตารางตรวจว่ารถกระแทกหรือไม่ 6 เคส |
| [สถานะตำแหน่งวางรายสนาม](evidence/2026-12-14-road-object-cases/placement-coverage.csv) | 71 แถว แยกสนามกับชนิดวัตถุ รวม 55,269 ตำแหน่งใน 16 สนาม ผลโหลด `MAP`, กลุ่ม `OBJ`, ข้อมูลหลังปรับรายการ และรายการวัตถุเคลื่อนที่เริ่มต้นตรงกับข้อมูลตรวจสอบครบ 16 สนาม | `dos_loader=PASS` หมายถึงผลโหลดข้อมูลทุกตำแหน่งผ่านการตรวจ `candidate_dos_cases` เป็นเคสที่ทดสอบกติกาชนิดเดียวกัน `selected_dos_course_fixtures` แสดงเคสตัวอย่างที่นำกรอบและตำแหน่งจริงไปใช้ในโพรบ |
| [ตัวตรวจ native แยกตามพฤติกรรม](evidence/2026-12-14-road-object-cases/native-checks.txt) | ผ่าน 23 ข้อยืนยันของชุดคอมไพล์ทดสอบ รวมกำแพง ป้ายเหนือเส้นเริ่ม รถสองคัน และภาพชน | ข้อกำแพงชุดเดิมเมื่อคอมไพล์กับ `f468a443` ล้มเหลวที่การกันรถทะลุ เมื่อคอมไพล์กับซอร์สปัจจุบันผ่าน 13 ข้อยืนยันของ fixture รุ่นเดียวกัน [ผลรุ่นก่อน](evidence/2026-12-14-road-object-cases/native-wall-before.txt) · [ผลซอร์สปัจจุบัน](evidence/2026-12-14-road-object-cases/native-wall-current.txt) |

วิธีสร้างตารางคืออ่านอินพุตและรายงานเดิมของแต่ละโพรบ เรียงตามลำดับรันจริง และเชื่อมชนิดกับรายการจากข้อมูลแผ่น เมื่อรันใหม่ สคริปต์เทียบไบต์อินพุต เอาต์พุต และรายงานกับหลักฐานที่เก็บไว้ก่อนส่งออกตาราง เคสที่ใช้ข้อมูลจากสนามจริงอ่านจาก snapshot หลังตัวโหลดทำงานแล้ว ย่อเฉพาะช่วงแผนที่และระเบียนที่ต้องตรวจ และคงกรอบ ความสูงกับลำดับของวัตถุที่เลือก [ซอร์สส่งออกตาราง](evidence/2026-12-14-road-object-cases/export_object_case_tables.py) · [ซอร์สโพรบตำแหน่งจริง](evidence/2026-12-14-road-object-cases/probe_course_contacts.py)

ตัวโหลด native อ่าน Scotland ได้ 4,612 ตำแหน่ง รวม 44 ID จำนวนราย ID ตรงกับทะเบียนแผ่นทุกค่า มีกรอบสัมผัสรวม 4,571 กรอบ โดยวัตถุโบนัส `0x001B` โหลดครบ 2 ตำแหน่งและมีกรอบสัมผัส 0 กรอบ ผลนี้บันทึกสถานะของตัวโหลดและกรอบสัมผัสแยกจากผลการรับโบนัสของผู้เล่น [บัญชีหลังโหลด native](evidence/2026-12-14-road-object-cases/native-placement-inventory.csv) · [กลไกสร้างกรอบ native](../src/native/scenes/road/road_assets.cpp#L109)

## ความต่างที่รันพบใน Scotland

วัตถุ `0x0009` ชนิด 2 อยู่ที่ `LEVEL00` แถว 4 ระยะตามทาง 256 และด้านข้าง 820 ในพิกัดข้อมูลสนาม กลางวัตถุในพิกัดรถคือ 420 กรอบขวา 14 หน่วย และครึ่งความกว้างรถ 41 หน่วย ขอบที่ตรวจจึงอยู่ที่ 475 ใน DOSBox ป้อนรถที่ความเร็วดิบ `0x28000` แล้วอ่านธงกระแทก ใน native ใช้กรอบที่ตัวโหลดอ่านจากวัตถุชิ้นเดียวกัน แยกกรอบนั้นออกมาวัดการขับตรงหนึ่งอัปเดต เทียบความเร็วกับรอบควบคุมที่เอากรอบออก ความเร็วหลังคำนวณคันเร่งก่อนสัมผัสคือ 165,376 [ผล DOSBox](evidence/2026-12-14-road-object-cases/course-contacts-report.json) · [ผล native](evidence/2026-12-14-road-object-cases/native-course-contact.csv)

| เคส | ตำแหน่งด้านข้าง | DOSBox | native |
| --- | ---: | --- | --- |
| `REAL-011` | 474 | ตั้งธงกระแทก | ชะลอจาก 165,376 เหลือ 144,704 |
| `REAL-001` | 475 | ตั้งธงกระแทก | ความเร็วเท่ารอบควบคุม 165,376 |
| `REAL-002` | 476 | ไม่มีธงกระแทก | ความเร็วเท่ารอบควบคุม 165,376 |

ผลยืนยันต่างกันเฉพาะพิกัดที่ทดสอบตรงขอบ ใน DOSBox ตัวเปรียบเทียบแนวข้างรวมค่าขอบ ส่วน `clip_axis()` ใน native ใช้ช่วงเปิดเมื่อรถไม่มีการขยับด้านข้าง แถว `REAL-001` จึงเป็น `FAIL` ฝั่ง native โดยเกณฑ์ว่าขับผ่านขอบเดียวกันต้องเกิดเหตุการณ์กระแทก [เงื่อนไขแนวข้างที่เทียบกับ LE](../tools/decomp/src/dos/road_object_contact.c#L125) · [เงื่อนไข native](../src/native/scenes/road/road.cpp#L55)

เมื่อย้ายรถเข้าด้านในหนึ่งหน่วยแล้วเปลี่ยนเฉพาะความเร็ว ทั้งสองฝั่งให้ผลกระแทกที่ `0x28000` และ `0x28001` และไม่มีแรงกระแทกที่ `0x27FFF` เคส `EDGE-001`, `OBJ-023` และ `EDGE-002` จึงผ่านเกณฑ์การตอบสนองที่วัด ผลนี้ครอบคลุมการลดความเร็วและธงกระแทก ส่วนคำขอเสียงมาจากการวัด DOSBox แยกไว้ [ความเร็วที่วัดใน native](evidence/2026-12-14-road-object-cases/native-contact-speed.csv) · [รายการเคส DOSBox](evidence/2026-12-14-road-object-cases/case-catalog.csv)

## ผลจากเงื่อนไขที่เพิ่ม

- วัตถุชนิด 2 ที่ความเร็ว `0x27FFF` ส่งเสียงแต่ยังไม่ตั้งธงกระแทก ที่ `0x28000` และ `0x28001` ตั้งธง เมื่อรถลอยธงกระแทกหายแต่ยังส่งเสียง และเมื่อ `surface_state=1` ไม่มีทั้งธงและคำขอเสียง [เคสเดิมและเคสขอบใหม่](evidence/2026-12-14-road-object-cases/case-catalog.csv) · [ผล EDGE](evidence/2026-12-14-road-object-cases/edges-report.json)
- เมื่อวัตถุสองชิ้นอยู่ในกรอบเดียวกัน การสลับลำดับชนิด 2 กับสิ่งกีดขวางชนิด 1 เปลี่ยนผลจากธงกระแทกเป็นธงผลักด้านข้าง กรณี `surface_state=1` วัตถุชนิด 2 ที่มาก่อนระงับตัวเองและจบการตรวจรอบนั้น เมื่อเอากำแพงมาไว้ก่อนจึงได้ธงผลักและเสียงกำแพง กรณีนี้ใช้กรอบจำลองเพื่อแยกเงื่อนไขลำดับ [ผล EDGE-005 ถึง EDGE-008](evidence/2026-12-14-road-object-cases/edges-report.json)
- ข้อมูลจริงใน `LEVEL21` แถว 204 ทำให้รถได้ความชัน `0x12000` และความสูง `0xB0000` ที่กึ่งกลางวัตถุคู่ เมื่ออยู่นอกกรอบด้านข้างได้ค่าความสูงว่าง `0x7FFFFFFF` ตัวอย่างวัตถุเคลื่อนที่ชนิด 4 ใน `LEVEL01` และชนิด 5 ใน `LEVEL32` เปลี่ยนสถานะและความเร็วของวัตถุเมื่อสัมผัส แต่ระเบียนเดิมคงอยู่เมื่อใส่ตำแหน่งรถนอกขอบ ชนิด 9 จุดเดียวใน `LEVEL12` ตั้งธงที่ขอบความเร็ว และจะไม่ตั้งเมื่อใช้ค่าต่ำกว่าหนึ่งหน่วย [ผล REAL-003 ถึง REAL-010](evidence/2026-12-14-road-object-cases/course-contacts-report.json)
- โพรบที่จุดหลังโหลด `LE 0x6460A` อ่านค่า ID ฐานจาก `0x5A2F4` กับ descriptor ที่ `0x4BCEE` ครบ 16 สนาม ค่า ID ฐานเปลี่ยนตามสนาม โดย Scotland ใช้ 19 เมื่อบวก `0`, `4`, `9` ได้ ID 19, 23, 28 ทั้ง 16 สนามพบ tag `0x7090`, `0x7100`, `0x73B0` ตามลำดับ นำฐานที่อ่านได้มาป้อนรูทีนใช้ไอเท็มบน DOSBox แล้วส่งระเบียนที่คำสั่ง `0`, `1`, `3` สร้างจริงเข้าสู่โพรบตรวจสัมผัส วัตถุคำสั่ง `0` ตั้งธงคืนรถ ส่วนคำสั่ง `3` สลับทิศควบคุมเป็นเวลา 315 tick หรือเปลี่ยน pitch เมื่อรถมีสถานะป้องกัน [snapshot 16 สนาม](evidence/2026-12-14-road-object-cases/effect-base-report.json) · [ผลตัวสร้าง](evidence/2026-12-14-road-object-cases/spawned-chain-init-report.json) · [ผลสัมผัส](evidence/2026-12-14-road-object-cases/spawned-contacts-report.json)
- การทดลองของคำสั่ง `1` รอบแรกคาดธงคืนรถทันทีหลังสร้าง แต่ระเบียนที่เพิ่งสร้างมีระยะเหลือ 800 จึงยังไม่เข้าเงื่อนไข หลังส่งระเบียนเดียวกันผ่านรูทีนอัปเดตวัตถุ 100 ครั้ง ครั้งละหนึ่ง tick ระยะลดเป็น 400 แล้วตั้งธงคืนรถเมื่อเข้ากรอบ ผลยืนยันจากระเบียนจริงที่ส่งต่อระหว่างโพรบ โดยจัดพิกัดรถและวัตถุให้อยู่ในกรอบทดลอง [รอบแรก](evidence/2026-12-14-road-object-cases/spawn-first-contact-attempt.json) · [ผลอัปเดตวัตถุ](evidence/2026-12-14-road-object-cases/spawned-chain-advance-report.json) · [แฮชข้อมูลที่ส่งต่อ](evidence/2026-12-14-road-object-cases/spawned-chain-provenance.json)
- เครื่องหมายชนหน้าตรงของวัตถุชนิด 0 เปลี่ยนเป็นคืนรถเมื่อความเร็วสองเท่ามากกว่า `raw_rate` อย่างเคร่งครัด ค่าเท่ากันยังใช้ทางชนด้านข้าง ทดสอบขอบตัวนับค้างที่ 15 เทียบกับ 16 และขอบความเร็วของวัตถุเคลื่อนที่ชนิด 4 ที่ `0x17FFF` กับ `0x18000` ด้วย รถที่กำลังคืนรถระงับการชนแต่ยังอ่านความสูงจากวัตถุคู่ ระยะห่าง 31 ให้ความชัน ส่วนระยะ 32 คืนค่าความสูงว่าง สลับลำดับวัตถุเคลื่อนที่ชนิด 4 และ 5 ที่ทับกันให้เหตุการณ์ต่างกันตามตัวที่ตรวจพบก่อน [ผล RULE 12 กรณี](evidence/2026-12-14-road-object-cases/rules-report.json)

ตรวจ snapshot หลังโหลดครบ 16 สนามแล้วพบ descriptor ชนิด 6 จำนวนศูนย์ในกลุ่ม descriptor ปกติ 39 ช่องของแต่ละสนาม และพบตัวกระตุ้นประตูเริ่มต้นศูนย์ทุกรายการ ตัวโหลดสร้างรายการได้ครบ 16 ช่องในเคส `trigger_table_full` เมื่อโพรบ reclassify วัตถุเป็นชนิด 6 โดยตรง หลักฐานนี้จำกัดอยู่ที่สถานะหลังโหลด จึงเก็บทางเข้าของประตูชนิด 6 ในชุดขายจริงเป็น `UNTESTED` [รายงานโพรบโหลดและกรณีสังเคราะห์](evidence/2026-12-07-road-track-tables-c/track-tables-le-report.json)

การยืนยันเส้นทางเก็บโบนัสในสนามจริงทำต่อแล้วที่ Scotland ใน DOSBox ครอบคลุมห้าค่าที่กล่องแจกและบันทึกผู้รับผลจากไอเท็มไว้ งานถัดไปคือขยายการเทียบ native จากหกเคสที่จับคู่ไว้ ขอบเขตการรัน native สำหรับสนามอื่นอยู่ที่ `UNSUPPORTED` ตามตัวโหลดปัจจุบัน [ผลรับและใช้โบนัสในสนามจริง](2026-12-14-road-live-bonus.md) · [ชุดงานในแผน](DOSBOX_NATIVE_PARITY_PLAN.md#ลำดับการทำตารางรายเคส)

## ทำซ้ำ

ใช้ Python 3, GCC, GNU Binutils และตัว DOSBox ที่อยู่ใน `game/runtime/` เตรียมชุด WAV ลงพาธทดลองจาก ZIP เพื่อให้รุ่นไบนารีตรงกับรายงานชุดเดิม ตัวเตรียมชุดลบสำเนา `.pyz` ที่ใช้รันเมื่อสำเร็จ จึงคัดลอกเครื่องมือไปในโฟลเดอร์ทดลองก่อน

```sh
out=$(mktemp -d "$PWD/build/object-cases.XXXXXX")
archive=World_Rally_Fever_-_Born_on_the_Road_1996.zip
ln -s "$PWD/game/$archive" "$out/$archive"
cp tools/prepare-world-rally/prepare-world-rally.pyz "$out/prepare-world-rally.pyz"
python3 -B "$out/prepare-world-rally.pyz" --output "$out/reference"

audit=IMPLEMENTATION_LOG/evidence/2026-12-14-road-object-cases
dosbox=game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
bash "$audit/run_reference_cases.sh" "$out/reference" "$dosbox" "$handoff" "$out/actual"
cmp "$out/actual/tables/case-catalog.csv" "$audit/case-catalog.csv"
cmp "$out/actual/tables/placement-coverage.csv" "$audit/placement-coverage.csv"
python3 -B "$audit/check_effect_base.py" "$out/reference" "$dosbox" "$handoff" "$out/bases"
cmp "$out/bases/effect-base-report.json" "$audit/effect-base-report.json"

bash "$audit/run_native_course_contact.sh" build/native-game > "$out/native-course-contact.csv"
cmp "$out/native-course-contact.csv" "$audit/native-course-contact.csv"
bash "$audit/run_native_course_contact.sh" build/native-game --speed > "$out/native-contact-speed.csv"
cmp "$out/native-contact-speed.csv" "$audit/native-contact-speed.csv"
bash "$audit/run_native_course_contact.sh" build/native-game --inventory > "$out/native-placement-inventory.csv"
cmp "$out/native-placement-inventory.csv" "$audit/native-placement-inventory.csv"
bash IMPLEMENTATION_LOG/evidence/2026-12-13-native-road-contact/check_contact.sh build/native-game
```

การตรวจ wall regression ใช้ fixture จาก `418cc0f4` กับสำเนาซอร์ส native จาก `f468a443` และกับซอร์สปัจจุบัน ตัวก่อนแก้คืนรหัส `1` พร้อมข้อความ `FAIL: side wall blocks sideways motion and lets the car slide` ตัวปัจจุบันคืน `0` การอ่านไฟล์ track snapshot ครั้งแรกเลือกพาธ `LEVEL00/dosbox/TABLES.OUT` แล้วพบว่าไฟล์อยู่ที่ `LEVEL00/TABLES.OUT` เครื่องมือสำหรับเคสจริงจึงอ้าง snapshot `.gz` กับดัชนีที่ตรวจแฮชได้โดยตรง [ดัชนี track snapshot](evidence/2026-12-07-road-track-tables-c/table-comparison.json)
