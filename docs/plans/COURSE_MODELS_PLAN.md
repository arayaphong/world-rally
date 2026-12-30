# แผนแปลงสนามที่เหลือเป็นโมเดลทึบที่มีลายจากภาพเดิม

สถานะ: เฟส 1 เสร็จแล้ว เฟสถัดไปคือเฟส 2 · สาขา `3D` · เขียนจาก commit `1db11496` วันที่ 29 ธันวาคม 2026

แผนนี้ต่อจาก `SCOTLAND_TEXTURE_PLAN.md` ผู้ทำต่อใช้ไฟล์นี้ไฟล์เดียวได้ โค้ดทั้งหมดของเฟส 1 อยู่ในภาคผนวกและลองรันครบแล้ว

## เป้าหมาย

ให้แบบทึบ (`3d/solid`) ของอีก 15 สนามมีบ้าน ป้าย ต้นไม้ และของข้างทางเหมือนภาพ sprite โดยสคริปต์เดียวสร้างทุกสนาม คนดูภาพเฉพาะจุดที่สคริปต์ตัดสินเองไม่ได้

## ข้อตกลง

| เรื่อง | ข้อตกลงของผู้ออกแบบ (29 ธันวาคม 2026) |
| --- | --- |
| Scotland (ระดับ `00`) | เก็บโมเดลทำมือไว้ก่อน `make_3d_models.py` สร้างเหมือนเดิม |
| wireframe | สนามอื่นคงเป็นกล่อง ไม่ลงแรงเพิ่ม ถ้าแบบทึบออกมาดีจะเลิกใช้ wireframe |
| เงาใต้ของ | วางเป็นแผ่นเงาบนพื้น ใช้กับ 15 สนามนี้ Scotland คงเดิม |
| เรื่องที่สคริปต์ทำไม่ได้หรือเทียบแล้วไม่แม่น | ทำภาพเปรียบเทียบแล้วถามผู้ออกแบบ ห้ามเดาหรือวาดมือเอง ดูหัวข้อ "เมื่อต้องถามผู้ออกแบบ" |
| รูปทรง | เป็นรูปทรงจริง ไม่ใช้แผ่น quad แปะ sprite ขอบของวัตถุมาจากรูปทรง ไม่ใช่ส่วนโปร่งใสของภาพ |
| ขอบเขต | เฉพาะเว็บ Linux และ APK ใช้ sprite ต่อไป |
| ข้อมูลเกม | repo เป็นสาธารณะ ห้ามคอมมิตโมเดล ภาพลาย หรือภาพเปรียบเทียบ ให้อยู่ใน `build/` เท่านั้น หน้าเว็บที่ให้ลองต้องเป็นหน้าส่วนตัว |

"ผู้ออกแบบ" คือเจ้าของโปรเจกต์ซึ่งเป็นผู้สั่งงานนี้ สื่อสารเป็นภาษาไทย

## เตรียมเครื่อง

1. `git checkout 3D` แล้วอ่าน `AGENTS.md`
2. วาง ZIP เกมใน `game/` ตาม `README.md`
3. ถ้า g++ เก่ากว่า 16 ให้รัน `bash scripts/setup_gcc.sh`
4. ติดตั้งเกมลง `build/native-game` ซึ่งเป็นไฟล์ตั้งต้นของทุกคำสั่งในแผน: `./run_native.py --build all` (คำสั่งนี้เปิดเกมหลังบิลด์ ปิดได้เลย)
5. ต้องมี EGL และ OpenGL ES 3 (ใช้ Mesa llvmpipe แทนการ์ดจอได้) และ Chromium กับ Playwright สำหรับตรวจเว็บ

Python ของสคริปต์แปลงติดตั้งเองครั้งแรกใน `build/3d-python` จาก PyPI ด้วยรุ่นที่ระบุใน `setup_3d_python.sh` ไลบรารี `triangle` ใช้ตอนสร้างไฟล์เท่านั้น ไม่ได้ติดไปกับเกม

## ชื่อสนาม

สคริปต์แปลงใช้ชื่อระดับ ส่วน `verify_3d_gpu.py --course` ใช้หมายเลข

| หมายเลข | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ระดับ | 00 | 01 | 02 | 03 | 10 | 11 | 12 | 13 | 20 | 21 | 22 | 23 | 30 | 31 | 32 | 33 |

หกสนามใช้พิกัดผนังชุดเดียวกับอีกสนามทุกชิ้น และทุกภาพเป็นภาพเดียวกันที่เปลี่ยนสี: 12=00, 20=11, 22=13, 30=02, 31=21, 32=03 จึงดูด้วยตาแค่เก้าสนาม: 01, 02, 03, 10, 11, 13, 21, 23, 33 ข้อยกเว้นที่กรอกให้ภาพหนึ่งมีผลกับทุกสนามที่ใช้ภาพขอบเดียวกัน ระดับ 12 จึงต่างจาก Scotland ตรงที่ใช้โมเดลอัตโนมัติ

## วิธีแปลง

ข้อมูลเข้า: `assets/MAP/LEVELxx.json` (ของที่วางในสนาม), `assets/OBJS/OBJSxx/*.png` (ภาพวัตถุ), `assets/TEXT/TEXTxx/*.png` (ลายผนัง) และ `src/scenes/road/road_walls.inc` (มุมของผนัง)

ผลลัพธ์ต่อระดับ: `object-NN.glb`, `wall-NN.glb`, `textures.png` และ `bodies.txt` (กรอบของแต่ละภาพโดยไม่รวมเงา ใช้โดยตัววัดเท่านั้น)

1. **ผนัง** สี่มุมจากไฟล์เกม ผนังตั้งใช้พิกัดลายแบบหารทีละพิกเซลเหมือน Scotland ผนังที่ไม่มีภาพใช้สีล้วน
2. **ของทั่วไปเป็นทรงโค้ง** หาขอบภาพ ลดจุดโดยไม่ให้ขอบตัดกัน แบ่งเป็นสามเหลี่ยม แล้วพองด้านหน้าด้วยผลเฉลยของ `∇²h = −1` ความลึก = `√(2h)` × 0.3 และไม่เกิน 10 หน่วย เสา ลำต้น และหินจึงหนาตามความกว้างของตัวเอง
3. **ของแบน** ในตาราง `BOARDS` ใช้ขอบเดียวกัน ไม่พอง และหนา 4 หน่วย
4. **เงา** หาพื้นสีเงาสีเดียวที่กว้าง แบน และอยู่ขอบล่างของภาพ ตัดออกจากตัววัตถุ แล้วเพิ่มวงรีกว้างเท่าเดิม `solid.cpp` วางวงรีเหนือพื้น 1 หน่วยตามความชันของถนน ของที่อยู่บนกำแพงเก็บเงาไว้ที่ความสูงเดิม
5. **จำนวนสามเหลี่ยม** ชิ้นที่วางเกิน 400 ครั้งใช้ราว 40 เกิน 100 ครั้งใช้ราว 90 ที่เหลือไม่เกินราว 300
6. **ลำดับของที่ลึกเท่ากัน** ของที่อยู่ก่อนในแถวต้องอยู่หน้า เหมือน ROAD `strip_style.cpp` จึงกลับลำดับก่อนเรียงตามระยะ
7. **ของใกล้กล้อง** ROAD ไม่วาดของที่กึ่งกลางอยู่ใกล้กว่า 54 หน่วย และไม่วาดผนังที่มีมุมอยู่หลังกล้อง `gl_world.cpp` ทำตามด้วยการตัดทั้งชิ้นในตัวประมวลผลจุดมุม จุดมุมของของที่มีลายจึงเก็บแสงในช่องสีแดง ระยะจากกึ่งกลางของชิ้นในช่องสีเขียว และระยะของมุมที่ใกล้ที่สุดในช่องสีน้ำเงิน
8. **ลังและระเบิด** ใช้โมเดลที่ทำไว้แล้วใน `make_3d_models.py`

ค่าที่คนกรอกมีแค่สามตารางหัวไฟล์ `make_3d_courses.py`: `BOARDS`, `WITHOUT_SHADOW` และ `SHAPED` ตรวจกับภาพครบทั้ง 138 ขอบแล้ว ชื่อแบบ `11/14` คือภาพ 14 ของระดับ 11

## สิ่งที่ลองแล้วใช้ไม่ได้

- เดาว่าแบนหรือโค้งจากความตรงของขอบ: เสากลายเป็นแบน ส่วนป้าย OIL และธงกลายเป็นโค้ง จึงใช้ตาราง
- ตัดทุกพิกเซลที่เป็นสีเงา: ต้นไม้ของ 01 โปร่ง เพราะใช้สีเดียวกันในพุ่ม
- ต่อของที่วางเรียงกันเป็นผืนเดียว: รั้ว พุ่มไม้ และกองยางเป็นริ้ว จึงแยกชิ้นเหมือนเกมเดิม
- วางเงาที่ขอบล่างของภาพ: เงาจมใต้พื้น เพราะกึ่งกลางเงาต่างหากที่อยู่ระดับพื้น (คลาดไม่เกิน 10 หน่วยเกือบทุกชิ้น)
- ลดจุดของขอบโดยไม่ยืดกลับ: ของใกล้กล้องคลาดถึง 6.2 พิกเซล สคริปต์จึงยืดขอบให้กว้างและสูงเท่าภาพ
- วาดของใกล้กล้องทุกชิ้น: ป้าย LA PASTA ของ 23 เต็มจอที่จุด 4987 และถ้าตัดทีละจุดมุมโดยไม่ดูกึ่งกลางของชิ้น ชิ้นจะขาดครึ่ง
- ใช้ลำดับวาดเดิม: เสาสะพานของ 03 บังป้าย POP

## ผลที่วัดได้จากโค้ดในภาคผนวก

วัดวันที่ 29 ธันวาคม 2026 ด้วย Mesa llvmpipe ไม่มีการ์ดจอ โดยดึงโค้ดจากภาคผนวกนี้

| เรื่อง | ผล |
| --- | --- |
| เวลาสร้างไฟล์ทุกสนาม | 37 วินาทีบน 4 แกน |
| ขนาดโมเดลและลายทุกสนาม | 7.2 MB หรือ 1.9 MB หลังบีบ |
| ตำแหน่งแบบทึบ 16 สนาม | ผ่านทุกสนาม วัตถุ 98.27–99.89% อยู่ใน 2 พิกเซล ชิ้นที่คลาดที่สุด 2.76 พิกเซล ผนัง 100% อยู่ใน 2 พิกเซล |
| ตำแหน่งแบบเส้น 16 สนาม | ผ่านทุกสนาม |
| สามเหลี่ยมเฉลี่ยต่อภาพ (เกณฑ์ 94,000) | 01: 52,998 · 20: 60,595 · 30: 59,435 |
| ข้อมูลสนามในหน่วยความจำ (เกณฑ์ 32 MB) | 01: 15.5 MB · 20: 21.4 MB · 30: 22.6 MB |
| หน่วยและ check | ผ่าน 30 จาก 30 ชุด |
| ชุดรวม | ผ่าน 18 จาก 18 ชุด |
| ลาย Scotland และภาพรวม Scotland | ผ่าน |
| บิลด์เว็บ และตำแหน่งบน WebGL | ผ่าน |
| เว็บทั้งเกม | ผ่านทั้งแบบเส้นและแบบทึบ ใช้ 28 นาทีเมื่อไม่มีการ์ดจอ ให้รันเบื้องหลัง |
| sprite เทียบบิลด์ก่อนใส่โค้ด | ตรงทั้ง 670,500 บรรทัดและ 275,238 ภาพ |
| ค่ารถ | ตรง 531 ค่าใน 2,100 tick ของ 32 รอบขับ ครบ 16 สนาม |
| หน่วยความจำ | 52 กลุ่ม ไม่มีข้อผิดพลาดหรือรั่ว |

ความต่างสีเฉลี่ยจากภาพ DOS ตาม `compare_3d_courses.py` ใช้หาจุดที่ควรดู ไม่ใช่เกณฑ์ผ่าน

| สนาม | ความต่าง | จุดที่ต่างที่สุด | ภาพที่ขอบตรงไม่ถึง 85% |
| --- | --- | --- | --- |
| 01 | 5.6 | 2024 | 0, 2, 20, 22 |
| 02 | 3.6 | 1102 | 19, 21 |
| 03 | 3.7 | 1809 | 23, 25 |
| 10 | 6.7 | 2425 | 2, 4, 17, 19 |
| 11 | 2.9 | 1984 | 23, 25 |
| 13 | 3.6 | 1396 | 3, 4, 12, 21, 23 |
| 21 | 5.7 | 4398 | 23, 25 |
| 23 | 5.7 | 4987 | 7, 16, 18 |
| 33 | 5.4 | 1782 | 15, 17 |

ยังไม่ได้ทำ: ลองบนการ์ดจอและโทรศัพท์จริง และบิลด์กับทดสอบ APK ทำในเฟส 3

## เฟสงาน

จบแต่ละเฟสให้ติ๊กข้อ คอมมิต ดันขึ้น `origin/3D` ส่งภาพพร้อมบอกจุดจับ แล้วรอผู้ออกแบบสั่งเฟสถัดไป ห้ามดันขึ้น `main` หรือเปิด PR โดยไม่ได้รับคำสั่ง

- [x] **เฟส 1. ใส่โค้ดและวัดทุกสนาม**
  1. ดึงโค้ดออกจากภาคผนวกด้วยคำสั่งด้านล่างของหัวข้อนั้น
  2. สร้างไฟล์: `scripts/make_3d_files.sh build/native-game build/3d-models` ต้องได้ 16 ระดับกับ `car` (ราว 40 วินาทีบน 4 แกน)
  3. ตรวจตามตารางวิธีตรวจทุกแถว ยกเว้นสองแถวสุดท้าย
  4. แก้ `docs/knowledge/scenes/road/rendering.md` หัวข้อที่พูดถึง `make_3d_models.py`: เพิ่มวิธีแปลง ความหมายของกึ่งกลางเงา และลำดับของที่ลึกเท่ากัน
  - รับงาน: ทุกสนามผ่านเกณฑ์ตำแหน่ง และตรวจครบทุกแถวที่ระบุ
- [ ] **เฟส 2. เทียบภาพและถามผู้ออกแบบ**
  1. รัน `build/3d-python/bin/python -B scripts/compare_3d_courses.py build/native-game build/3d-compare 01 02 03 10 11 13 21 23 33`
  2. ดูภาพ `*-things.png` และ `*-course.png` ครบทุกไฟล์ แล้วทำตามหัวข้อ "เมื่อต้องถามผู้ออกแบบ"
  3. แก้ตามคำตอบ แล้วรันคำสั่งเดิมกับ `verify_3d_gpu.py` ซ้ำเฉพาะสนามที่เปลี่ยน รวมสนามคู่
  - รับงาน: ผู้ออกแบบตอบครบทุกข้อที่ถาม และทุกสนามยังผ่านเกณฑ์ตำแหน่ง
- [ ] **เฟส 3. ลองขับจริง**
  1. บิลด์เว็บ: `scripts/build_web.sh build/native-assets build/web` (`build/native-assets` สร้างตามหัวข้อแอนดรอยด์ใน `README.md`)
  2. ตรวจทุกแถวในตารางวิธีตรวจ
  3. ให้ผู้ออกแบบลองบนคอมและโทรศัพท์ ด้วย `./run_web.py` หรือหน้าส่วนตัวที่ผู้ออกแบบเห็นคนเดียว
  - รับงาน: ผู้ออกแบบบอกว่าภาพและความลื่นผ่าน จากนั้นถามว่าจะเลิก wireframe และย้าย Scotland มาวิธีเดียวกันไหม

## เมื่อต้องถามผู้ออกแบบ

ต้องถามเมื่อเจอข้อใดข้อหนึ่ง

- `compare_3d_courses.py` พิมพ์หมายเลขใน "outlines to look at" คือขอบโมเดลตรงกับภาพไม่ถึง 85%
- ภาพ `course` มีของที่รูปทรง สี เงา หรือลำดับหน้าหลังต่างจากภาพ DOS จนเห็นได้ที่ขนาดปกติ สคริปต์เลือกสี่จุดที่สีต่างที่สุดมาให้แล้ว
- เกณฑ์ตำแหน่งไม่ผ่าน และแก้ด้วยการปรับตารางหรือค่าคงที่หัวไฟล์ไม่ได้
- ต้องเลือกแบนหรือโค้งให้ภาพใหม่ หรือต้องปั้นโมเดลด้วยมือ

วิธีถาม

1. ทำภาพเดียวต่อหนึ่งคำถาม: ซ้ายเป็นภาพ DOS ถัดไปเป็นทางเลือก A, B (และ C ถ้าจำเป็น) ที่จุดเดียวกัน ขนาดเดียวกัน ติดตัวอักษรบนภาพ ทำทางเลือกโดยแก้ตารางหรือค่าคงที่ แล้วรัน `compare_3d_courses.py` ลงคนละโฟลเดอร์ จากนั้นครอปจุดเดียวกัน
2. บอกชื่อสนาม หมายเลขภาพ จุดจับ (ตัวเลขบนภาพ) และข้อแตกต่างในหนึ่งประโยค พร้อมทางที่แนะนำ
3. รวมคำถามของทุกสนามถามครั้งเดียว ระหว่างรอให้ทำสนามที่ไม่ติดคำถามต่อ
4. ใช้คำตอบกับสนามคู่ด้วย แล้วบันทึกลงตารางนี้

| วันที่ | สนามและภาพ | คำถาม | คำตอบ | สิ่งที่แก้ |
| --- | --- | --- | --- | --- |

**คำถามที่รู้แล้วว่าต้องถามในเฟส 2**

ข้อ 1–4 เห็นตอนลองโค้ดในภาคผนวก ให้ทำภาพทางเลือกแล้วถามพร้อมกัน ข้อที่ไม่ได้คำตอบให้คงทาง A

| # | เรื่อง | จุดดู | ทาง A (ตอนนี้) | ทางเลือก |
| --- | --- | --- | --- | --- |
| 1 | พุ่มไม้และยอดไม้ใกล้กล้องขอบเหลี่ยม | 02 จุด 1102, 21 จุด 4398, 23 ภาพ `swing` จุด 712 | ราว 40 สามเหลี่ยมต่อชิ้นที่วางบ่อย | B: เปลี่ยน `SIZES` เป็น `(400, 90), (100, 150), (0, 300)` และเปลี่ยน `budget > 150` ใน `thing()` เป็น `budget > 80` แล้ววัดงานต่อภาพของสนาม 2, 9 และ 13 ใหม่ |
| 2 | ผนังด้านหลัง ROAD ไม่วาดผนังที่ความกว้างหรือความสูงบนจอไม่เกินศูนย์ แต่ 3D เห็นทั้งสองด้าน จึงเห็นข้างในลังป้าย LA PASTA ชั่วครู่ตอนรถผ่าน | 23 จุด 4987 | วาดสองด้าน | B: เพิ่มชนิดผิว `WRF_PAINT_WALL` (252) ให้ผนัง แล้วใน `surface_paint_shader` ทิ้งพิกเซลที่ `!gl_FrontFacing` ต้องลองโทรศัพท์ก่อนใช้ เพราะ `discard` อาจทำให้การ์ดจอวาดช้าลง |
| 3 | คู่แข่งที่อยู่ใกล้กล้องกว่ารถเราบังรถเรา ในภาพ DOS รถเราอยู่หน้าเสมอ มีในโค้ดเดิมทุกสนามรวม Scotland | 03 จุด 2613, 3015, 5217 | บังตามระยะจริง | B: ไม่วาดคู่แข่งที่ `depth` น้อยกว่ารถผู้เล่นและซ้อนกับรถเราบนจอ |
| 4 | ตึกไกลจางเป็นหมอก ในภาพ DOS เห็นชัดเต็มที่จนสุดระยะ | 10 จุด 220 และ 2425, 33 จุด 594 | จางเพื่อไม่ให้ของโผล่ทันที | B: ให้เริ่มจางไกลขึ้น โดยเพิ่ม `fade_from` ที่ `strip_renderer.cpp` ส่งให้ |

ชิ้นที่ "outlines to look at" พิมพ์อยู่แล้วแต่ไม่ต้องถาม: เศษที่กระเด็นและประกายไฟ (หมายเลขสูงสุดของแต่ละระดับ), เสารั้ว 01/00 กับ 01/02, เสาไฟ 10/02 กับ 10/04 และคนที่ถูกชน 13/12 ภาพเหล่านี้บางหรือเล็ก การคลาดหนึ่งพิกเซลจึงคิดเป็นหลายเปอร์เซ็นต์ และดูด้วยตาแล้วถูกต้อง ใบปาล์ม 13/03, 13/04 และ 23/07 ให้ดูพร้อมข้อ 1

ปุ่มปรับที่มีให้ใช้ก่อนคิดปั้นมือ

| อาการ | แก้ที่ไหนใน `make_3d_courses.py` |
| --- | --- |
| ป้ายพอง | เพิ่มชื่อใน `BOARDS` |
| ส่วนมืดของวัตถุหาย หรือมีวงเงาที่ไม่ควรมี | เพิ่มชื่อใน `WITHOUT_SHADOW` |
| ขอบเหลี่ยมไป | เพิ่มจำนวนใน `SIZES` หรือลดค่าความคลาดใน `thing()` แล้ววัดงานต่อภาพใหม่ |
| นูนน้อยหรือมากไป | `FLATTER`, `DEEPEST` |
| เงายาวหรือสั้นไปตามแนวลึก | `SHADOW_LENGTH` |

## วิธีตรวจ

ก่อนใส่โค้ดของเฟส 1 ให้เก็บบิลด์เดิมไว้เทียบ: `cp -r build/native-game build/scenes-before` (ถ้ามีอยู่แล้วให้แทนด้วยบิลด์ล่าสุดก่อนแก้) หลังใส่โค้ดให้รัน `bash scripts/build_native_game.sh --code-only build/native-game`

| เรื่อง | คำสั่ง | ผลที่ควรได้ |
| --- | --- | --- |
| หน่วย | `python3 -B scripts/run_native_tests.py --category unit --category check` | ผ่านทุกชุด |
| ชุดรวม | `python3 -B scripts/run_native_tests.py --category integration` | ผ่านทุกชุด |
| ตำแหน่ง | `python3 -B scripts/verify_3d_gpu.py build/native-game build/3d-gpu --only pc --course $(seq 1 16)` | PASS: วัตถุ 97% และรถ 95% อยู่ใน 2 พิกเซล ทุกชิ้นคลาดไม่เกิน 3 |
| ตำแหน่งบน WebGL | `python3 -B scripts/verify_3d_gpu.py build/native-game build/3d-gpu --only web` | PASS |
| งานต่อภาพ | `python3 -B scripts/verify_3d_gpu.py build/native-game build/3d-gpu --only pc --speed --course 2 9 13` | แบบทึบไม่เกิน 94,000 สามเหลี่ยมต่อภาพโดยเฉลี่ย และข้อมูลสนามไม่เกิน 32 MB |
| ลาย Scotland | `python3 -B scripts/verify_3d_textures.py build/native-game` และ `python3 -B scripts/verify_3d_look.py build/native-game build/3d-look` | PASS |
| sprite เหมือนเดิม | `python3 -B scripts/verify_scenes_match.py build/scenes-before build/native-game` | ตรงทุกค่า |
| ค่ารถเหมือนเดิม | `python3 -B scripts/verify_race_values.py 855a38e8 build/native-game` | ตรงทุกค่า |
| หน่วยความจำ | `python3 -B scripts/verify_scenes_memory.py build/native-game` | ไม่มีข้อผิดพลาดหรือรั่ว |
| เอกสาร | `python3 scripts/verify_re_knowledge_docs.py` | ผ่าน |
| เว็บ | `node tests/web/verify_web.js build/verify-web` หลังบิลด์เว็บ | แข่งจนถึงฉากถัดไปได้ทั้งแบบเส้นและแบบทึบ |
| แอนดรอยด์ | บิลด์ตาม `README.md` แล้ว `python3 -B tests/android/verify_android.py build/android/world-rally.apk build/android-tests` | ผ่าน ไม่ต้องลองบนเครื่องจำลองเพิ่ม |

การวัดตำแหน่งครบ 16 สนามใช้เวลาหลายนาทีเมื่อไม่มีการ์ดจอ แบ่งเป็นชุดละสี่สนามได้ ค่าเวลาต่อภาพจากเครื่องที่ไม่มีการ์ดจอใช้ตัดสินความลื่นไม่ได้

## ความเสี่ยง

| เรื่อง | วิธีรับมือ |
| --- | --- |
| โทรศัพท์วาดสนามที่ของเยอะช้าลง | ให้ลอง 01, 20 และ 30 ก่อน แล้วลดตัวเลขใน `SIZES` |
| ข้อมูลที่โหลดก่อนเริ่มเกมโตขึ้น | โมเดลและลายรวมทุกสนาม 7.2 MB หรือ 1.9 MB หลังบีบ ยังไม่ต้องโหลดแยกสนาม |
| วัสดุชื่อใหม่ใน `.glb` | `model.cpp` ปฏิเสธชื่อที่ไม่รู้จัก ต้องใส่โค้ด C++ พร้อมสคริปต์ในคอมมิตเดียว |

## ภาคผนวก: โค้ดของเฟส 1

โค้ดนี้ใส่ลงสาขา `3D` แล้ว ไม่ต้องรันคำสั่งนี้ซ้ำ เก็บไว้เพื่ออ้างอิง

รันคำสั่งนี้จากรากโปรเจกต์บนสาขา `3D` มันเขียนสคริปต์ใหม่สี่ไฟล์และใส่ patch ให้ไฟล์เดิม ถ้า `git apply` แจ้งว่าใส่ไม่ได้เพราะโค้ดเปลี่ยนไปจาก `1db11496` ให้ใช้ `git apply --3way`

```sh
python3 - <<'END'
from pathlib import Path
import re, subprocess
text = Path("docs/plans/COURSE_MODELS_PLAN.md").read_text()
for name, code in re.findall(r"^### `([^`]+)`\n\n````\w+\n(.*?)^````$", text, re.M | re.S):
    if name == "patch":
        subprocess.run(["git", "apply", "-"], input=code, text=True, check=True)
    else:
        Path(name).write_text(code)
        Path(name).chmod(0o755 if name.endswith(".sh") else 0o644)
    print(name)
END
```

### `scripts/setup_3d_python.sh`

````sh
#!/usr/bin/env bash
# Prepare the Python that makes the models of the courses, in build/3d-python or the folder in WRF_3D_PYTHON.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
folder=${WRF_3D_PYTHON:-$root/build/3d-python}
wanted="numpy==2.6.0 pillow==13.0.0 scipy==1.18.1 shapely==2.2.0 triangle==20250106"
[[ -f "$folder/ready" && $(<"$folder/ready") == "$wanted" ]] && exit
rm -f "$folder/ready"
python3 -m venv "$folder"
"$folder/bin/pip" install --quiet --disable-pip-version-check $wanted
echo "$wanted" > "$folder/ready"
````

### `scripts/make_3d_files.sh`

````sh
#!/usr/bin/env bash
# Make all models of the 3D styles: make_3d_files.sh GAME_ROOT OUTPUT_DIR
# Scotland and the cars come from make_3d_models.py, the other courses from make_3d_courses.py, one on each processor.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
python=${WRF_3D_PYTHON:-$root/build/3d-python}/bin/python
"$root/scripts/setup_3d_python.sh"
python3 -B "$root/scripts/make_3d_models.py" "$1" "$2"
printf '%s\n' 01 02 03 10 11 12 13 20 21 22 23 30 31 32 33 |
    OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 xargs -P "$(nproc)" -I{} "$python" -B "$root/scripts/make_3d_courses.py" "$1" "$2" {}
````

### `scripts/make_3d_courses.py`

````python
#!/usr/bin/env python3
"""Make the models of a course from its pictures alone: make_3d_courses.py GAME_ROOT OUTPUT_DIR [LEVEL ...]

It needs the Python of setup_3d_python.sh. make_3d_files.sh runs it for all courses.

Walls take their corners from road_walls.inc. Everything else starts from the outline of its picture: a round body
bulges out of it like a soap film, and a board stays flat. The tables below have all that this file cannot find out.
A name is LEVEL/number of any course that has the picture. It counts for all pictures with the same outline.
"""
from collections import Counter
import json
import math
from pathlib import Path
import re
import sys

import numpy as np
from PIL import Image
from scipy import ndimage, sparse
from scipy.sparse.linalg import spsolve
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
import triangle

import make_3d_models as models

LEVELS = [f"{group}{number}" for group in range(4) for number in range(4) if (group, number) != (0, 0)]  # 00 is made by hand

# Boards, signs and flags.
BOARDS = """00/00 00/01 00/04 00/05 00/06 00/27 00/28 01/01 01/08 02/09 02/10 02/11 02/12 03/06 03/07 03/08 03/09 03/10 10/00 10/05
            11/02 11/09 11/14 21/07 21/08 21/10 21/12 23/01 23/02 23/04 33/02 33/03 33/06 33/07""".split()
# Their dark parts look like a shadow, but are not.
WITHOUT_SHADOW = "01/05 01/06 01/07 21/01 21/06 21/13 21/15".split()
SHAPED = {"00/19": models.crate, "00/23": models.bomb}  # by hand, for all courses

SHADOWS = {(27, 0, 0), (0, 0, 0), (23, 0, 0)}
FLATTER = .3        # than a round body, as ROAD shows things
DEEPEST = 10
BOARD = 4           # units thick
SHADOW_LENGTH = 1.5 # units ahead for each row of the picture
SHADOW_CORNERS = 12
SIZES = (400, 40), (100, 90), (0, 300)  # placed more often than this: about so many triangles


def outline_of(path):
    with Image.open(path) as image:
        return image.size, bytes(pixel != 0 for pixel in image.tobytes())


class Names:
    """The tables above by the outline of the picture."""
    def __init__(self, game):
        def outlines(names):
            return {outline_of(game / f"OBJS/OBJS{name[:2]}/{name[3:]}.png"): name for name in names}
        self.boards, self.without_shadow, self.shaped = map(outlines, (BOARDS, WITHOUT_SHADOW, SHAPED))


def shadow_of(picture):
    """The pixels of the shadow on the ground: of one color, wide, flat and at the bottom. Without them, an empty array."""
    best = np.zeros((picture.height, picture.width), bool)
    for color in SHADOWS:
        dark = np.zeros_like(best)
        for (x, y), found in picture.colors.items():
            dark[y, x] = found == color and y >= picture.height * .55
        dark &= ndimage.binary_dilation(ndimage.binary_opening(dark, np.ones((1, 9))), np.ones((3, 5)))
        parts, count = ndimage.label(dark, np.ones((3, 3)))
        for part in range(1, count + 1):
            rows, columns = np.nonzero(parts == part)
            if rows.max() < picture.height * .93 or np.ptp(rows) + 1 > max(4, .45 * (np.ptp(columns) + 1)):
                dark[parts == part] = False
        if dark.sum() > best.sum():
            best = dark
    return best


def polygon_of(pixels, tolerance):
    """The outline of these pixels with few corners: corners, edges between them and a point in each hole."""
    rows = {}
    for x, y in sorted(pixels, key=lambda at: (at[1], at[0])):
        runs = rows.setdefault(y, [])
        if runs and runs[-1][1] == x:
            runs[-1][1] = x + 1
        else:
            runs.append([x, x + 1])
    whole = unary_union([box(a, y, b, y + 1) for y, runs in rows.items() for a, b in runs]).buffer(.3, join_style=2).buffer(-.3, join_style=2)
    # The small steps back take apart what touches in a single point, which triangle can not take.
    shape = whole.simplify(tolerance, preserve_topology=True).buffer(-.05, join_style=2).simplify(.2).buffer(0)
    corners, edges, holes = [], [], []
    for part in getattr(shape, "geoms", [shape]):
        if part.area < max(12, .004 * len(pixels)):
            continue
        for inner, ring in enumerate((part.exterior, *part.interiors)):
            if inner and Polygon(ring).area < 10:
                continue
            first, points = len(corners), list(ring.coords)[:-1]
            corners += points
            edges += [(first + i, first + (i + 1) % len(points)) for i in range(len(points))]
            if inner:
                holes.append(Polygon(ring).representative_point().coords[0])
    if not corners:
        return corners, edges, holes
    # Fewer corners must not make the thing smaller, since its place is measured at its outermost points.
    limits = whole.bounds
    corners = np.array(corners)
    low, high = corners.min(0), corners.max(0)
    scale = (np.array(limits[2:]) - limits[:2]) / (high - low)
    holes = [tuple((np.array(hole) - low) * scale + limits[:2]) for hole in holes]
    return (corners - low) * scale + limits[:2], edges, holes


def triangles_of(corners, edges, holes, area=None):
    shape = {"vertices": corners, "segments": np.array(edges)}
    if holes:
        shape["holes"] = np.array(holes)
    done = triangle.triangulate(shape, "pQ" if area is None else f"pq20a{max(12, area):.0f}YQ")
    return done["vertices"], done["triangles"], done["vertex_markers"].ravel() != 0


def bulge(picture):
    """How far a soap film over the outline rises at each pixel. It is a half circle over a pole and over a disc alike."""
    inside = np.zeros((picture.height + 2, picture.width + 2), bool)
    for x, y in picture.body:
        inside[y + 1, x + 1] = True
    number = np.full(inside.shape, -1)
    rows, columns = np.nonzero(inside)
    number[rows, columns] = np.arange(len(rows))
    pairs = [(np.nonzero(near >= 0)[0], near[near >= 0]) for near in
             (number[rows + down, columns + across] for down, across in ((0, 1), (1, 0), (0, -1), (-1, 0)))]
    at, near = (np.concatenate(side) for side in zip(*pairs))
    laplace = sparse.csc_matrix((-np.ones(len(at)), (at, near)), (len(rows),) * 2) + 4 * sparse.eye(len(rows), format="csc")
    height = np.zeros(inside.shape)
    height[rows, columns] = np.sqrt(np.maximum(2 * spsolve(laplace, np.ones(len(rows))), 0))
    return ndimage.gaussian_filter(height, 1.5)


def spot(picture, corner):
    x, y = np.clip(corner, 0, (picture.width, picture.height))
    return picture.texture.spot(x / picture.width, y / picture.height)


def thing(picture, count, board):
    model = models.Model()
    budget = next(size for more, size in SIZES if count >= more)
    size = math.sqrt(len(picture.body))
    corners, edges, holes = polygon_of(picture.body, 1.5 if board else max(1.5, size / (22 if budget > 150 else 12)))
    if not len(corners):
        return model
    points, faces, rim = triangles_of(corners, edges, holes, None if board else 2 * len(picture.body) / budget)
    ahead = np.zeros(len(points))
    if not board:
        height = ndimage.map_coordinates(bulge(picture), [points[:, 1] + .5, points[:, 0] + .5], order=1)
        ahead = np.where(rim, 0, -DEEPEST * np.tanh(height * FLATTER / DEEPEST))
    for face in faces:
        model.picture(*((picture.place(points[i], ahead[i]), spot(picture, points[i])) for i in face))
    if board:
        middle = np.array([picture.width / 2, picture.height / 2])
        for a, b in edges:
            near, far = [corners[a], corners[b]], [corners[i] + (middle - corners[i]) * .05 for i in (b, a)]
            model.picture(*((picture.place(at), spot(picture, at)) for at in near),
                          *((picture.place(corners[i], BOARD), spot(picture, at)) for i, at in zip((b, a), far)))
    return model


def add_shadow(model, picture, shadow):
    """An ellipse on the ground as wide as the shadow. The game puts it at the height of the ground."""
    rows, columns = np.nonzero(shadow)
    color = picture.colors[int(columns[0]), int(rows[0])]
    left, top, right, bottom = columns.min(), rows.min(), columns.max() + 1, rows.max() + 1
    middle, up = (left + right) / 2 - picture.width / 2, picture.height / 2 - (top + bottom) / 2
    rim = [(middle + (right - left) / 2 * math.cos(turn), up, (bottom - top) / 2 * SHADOW_LENGTH * math.sin(turn))
           for turn in (2 * math.pi * i / SHADOW_CORNERS for i in range(SHADOW_CORNERS))]
    for a, b in zip(rim[1:], rim[2:]):
        model.face(color, rim[0], a, b, role="shadow")


def wall(line, pictures):
    _, texture, *numbers, _ = map(int, re.findall(r"-?\d+", line))
    corners = [(x, -y, ahead) for x, y, ahead in zip(*[iter(numbers)] * 3)]
    model = models.Model()
    if texture < 0:
        model.paint((60, 60, 70), *corners)  # a bridge without a picture
        return model
    place = pictures[texture].texture
    upright = any(len({corner[axis] for corner in corners}) == 1 for axis in (0, 2))
    if upright:  # ROAD fills the height of each column
        left, right = math.dist(corners[0], corners[3]), math.dist(corners[1], corners[2])
        model.picture(*zip(corners, (place.spot(0, 0, left), place.spot(1, 0, right), place.spot(1, right, right), place.spot(0, left, left))))
    else:
        model.picture(*zip(corners, (place.spot(x, y) for x, y in models.CORNERS)))
    return model


def fit(pictures):
    """All pictures in one, as small as it can be."""
    for size in (1024, 2048):
        models.Textures.size = size
        textures = models.Textures()
        try:
            for picture in sorted(pictures, key=lambda picture: -picture.height):
                picture.texture = textures.add(picture.image)
            return textures
        except SystemExit:
            if size == 2048:
                raise


def make(game, out, level, names):
    course = json.loads((game / f"MAP/LEVEL{level}.json").read_text())
    groups = course["groups"]
    placed = Counter(thing["object"] for row in course["rows"] for thing in groups[row["group"]] if "object" in thing)
    source = (models.ROOT / "src/scenes/road/road_walls.inc").read_text()
    table = source[source.index(f"walls_{level}[]"):]
    lines = table[:table.index("};")].splitlines()[1:]
    used = {int(re.findall(r"-?\d+", line)[1]) for line in lines}
    paths = {int(path.stem): path for path in sorted((game / f"OBJS/OBJS{level}").glob("*.png"))}
    things = {number: models.Picture(path) for number, path in paths.items()}
    houses = {number: models.Picture(game / f"TEXT/TEXT{level}/{number:02}.png") for number in used if number >= 0}
    shadows = {}
    for number, picture in things.items():
        shadow = shadow_of(picture)
        if outline_of(paths[number]) in names.without_shadow:
            shadow[:] = False
        shadows[number] = shadow
        picture.body = {(x, y) for x, y in picture.colors if not shadow[y, x]}
        with Image.open(paths[number]) as image:
            image.load()
            picture.image = picture.filled(image) if picture.body else image
    textures = fit([*things.values(), *houses.values()])
    folder = out / level
    folder.mkdir(parents=True, exist_ok=True)
    total = 0
    for number, picture in things.items():
        outline = outline_of(paths[number])
        if outline in names.shaped:
            model = SHAPED[names.shaped[outline]](picture)
        else:
            model = thing(picture, placed[number], outline in names.boards)
            if shadows[number].any():
                add_shadow(model, picture, shadows[number])
        if model.parts:
            model.save(folder / f"object-{number:02}.glb")
        total += placed[number] * sum(len(points) // 3 for (mode, *_), points in model.parts.items() if mode == "TRIANGLES")
    for number, line in enumerate(lines):
        wall(line, houses).save(folder / f"wall-{number:02}.glb")
    textures.save(folder / "textures.png")
    # What verify_3d_gpu.py measures against: the outermost pixels of each picture without its shadow.
    (folder / "bodies.txt").write_text("".join(
        f"{number} {min(xs)} {min(ys)} {max(xs) + 1} {max(ys) + 1}\n"
        for number, picture in things.items() if picture.body for xs, ys in [tuple(zip(*picture.body))]))
    print(f"{level}: {total} triangles beside the road, pictures of {textures.size}", flush=True)


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    game, out = Path(sys.argv[1]) / "assets", Path(sys.argv[2])
    names = Names(game)
    for level in sys.argv[3:] or LEVELS:
        make(game, out, level, names)


if __name__ == "__main__":
    main()
````

### `scripts/compare_3d_courses.py`

````python
#!/usr/bin/env python3
"""Measure the automatic courses against the DOS pictures, and make the pictures for the designer to judge.

    build/3d-python/bin/python -B scripts/compare_3d_courses.py build/native-game build/3d-compare 01 11

For each LEVEL, or all without one, it saves in OUT_DIR:
  LEVEL-things.png  every picture beside what its model shows from the front, with the ellipse of its shadow. The outline
                    is red if it covers less than ALIKE of the picture, or of what both cover together.
  LEVEL-course.png  the places with the largest difference in color, the DOS picture on the left and the models on the
                    right, and as many spread over the course.
It prints what to ask about. Colors are compared as in verify_3d_look.py, in the upper part, which has no car.
The models come from make_3d_files.sh each time. A course takes about 20 seconds.
"""
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from PIL import Image, ImageDraw

import make_3d_courses as courses
from verify_3d_gpu import build_pc, with_models
from verify_3d_look import BLACK, HIGH, WIDE
from verify_3d_textures import textured_corners

IDS = {f"{group}{number}": 4 * group + number + 1 for group in range(4) for number in range(4)}
ALIKE = .85
WORST = 4
BACK = (150, 170, 190)


def things(game, models, level, names, out):
    """One row of pictures after the other, and the numbers of those that differ."""
    width, x, y, high, asked = 1800, 6, 6, 0, []
    sheet = Image.new("RGB", (width, 6000), BACK)
    draw = ImageDraw.Draw(sheet)
    for path in sorted((game / f"assets/OBJS/OBJS{level}").glob("*.png")):
        number = int(path.stem)
        file = models / level / f"object-{number:02}.glb"
        outline = courses.outline_of(path)
        if not file.exists() or outline in names.shaped:
            continue
        picture = courses.models.Picture(path)
        shadow = courses.shadow_of(picture) & (outline not in names.without_shadow)
        size = picture.width, picture.height
        body, shown = Image.new("1", size), Image.new("1", size)
        for at in picture.colors:
            if not shadow[at[1], at[0]]:
                body.putpixel(at, 1)
        paint = ImageDraw.Draw(shown)
        points = [(across + picture.width / 2, picture.height / 2 - up) for (across, up, _), _ in textured_corners(file).get("paint", [])]
        for i in range(0, len(points), 3):
            paint.polygon([(a - .5, b - .5) for a, b in points[i:i + 3]], fill=1)
        pairs = list(zip(body.tobytes(), shown.tobytes()))
        both, either, all_body = (sum(bin(f(a, b)).count("1") for a, b in pairs) for f in (lambda a, b: a & b, lambda a, b: a | b, lambda a, _: a))
        good = both >= ALIKE * all_body and both >= ALIKE * either
        dos, model = Image.new("RGB", size, BACK), Image.new("RGB", size, BACK)
        filled = Image.new("RGB", size)
        for at, color in picture.colors.items():
            dos.putpixel(at, color)
            filled.putpixel(at, color)
        if shadow.any():
            rows, columns = shadow.nonzero()
            ImageDraw.Draw(model).ellipse((columns.min(), rows.min(), columns.max(), rows.max()), fill=(0, 0, 0))
        model.paste(filled, mask=shown)
        scale = min(1, 150 / picture.height, 200 / picture.width)
        small = max(1, int(picture.width * scale)), max(1, int(picture.height * scale))
        wide = max(2 * small[0] + 4, 90)
        if x + wide > width:
            x, y, high = 6, y + high + 8, 0
        draw.text((x, y), f"{number:02} {'board' if outline in names.boards else 'round'} {both / max(either, 1):.0%}", fill=(0, 0, 0) if good else (200, 0, 0))
        for i, image in enumerate((dos, model)):
            sheet.paste(image.resize(small, Image.Resampling.BOX), (x + i * (small[0] + 4), y + 14))
        x, high = x + wide + 10, max(high, small[1] + 14)
        if not good:
            asked.append(number)
    sheet.crop((0, 0, width, y + high + 6)).save(out / f"{level}-things.png")
    return asked


def upper(picture, left, top):
    parts = picture.crop((left, top, left + WIDE, top + HIGH * 6 // 10)).resize((32, 12), Image.Resampling.BOX)
    return [channel for y in range(12) for x in range(32) for channel in parts.getpixel((x, y))]


def course(program, both, level, work, out):
    folder = work / level
    folder.mkdir()
    subprocess.run([program, both, folder, str(IDS[level]), "sprites"], check=True, stdout=subprocess.DEVNULL)
    paths, off = sorted(folder.glob("drive-*.ppm"), key=lambda path: int(path.stem.rsplit("-", 1)[1])), {}
    for path in paths:
        with Image.open(path) as picture:
            dos, solid = upper(picture, 0, 0), upper(picture, 2 * WIDE, BLACK)
            off[path] = sum(abs(a - b) for a, b in zip(dos, solid)) / len(dos)
    worst = sorted(paths, key=off.get)[-WORST:]
    others = [path for path in paths if path not in worst]
    spread = [others[i * len(others) // WORST] for i in range(min(WORST, len(others)))]
    wide, high = WIDE // 2, HIGH // 2
    sheet = Image.new("RGB", (4 * wide + 12, WORST * (high + 6)))
    for column, chosen in enumerate((worst, spread)):
        for row, path in enumerate(chosen):
            left, top = column * (2 * wide + 12), row * (high + 6)
            with Image.open(path) as picture:
                for i, (x, y) in enumerate(((0, 0), (2 * WIDE, BLACK))):
                    part = picture.crop((x, y, x + WIDE, y + HIGH - BLACK)).resize((wide, high - BLACK // 2), Image.Resampling.BOX)
                    sheet.paste(part, (left + i * wide, top))
            ImageDraw.Draw(sheet).text((left + 6, top + 4), f"{path.stem.rsplit('-', 1)[1]}: {off[path]:.1f}", fill=(255, 0, 0))
    sheet.save(out / f"{level}-course.png")
    return sum(off.values()) / len(off), {path.stem.rsplit("-", 1)[1]: off[path] for path in worst}


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    game, out, levels = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve(), sys.argv[3:] or courses.LEVELS
    out.mkdir(parents=True, exist_ok=True)
    names = courses.Names(game / "assets")
    with TemporaryDirectory(prefix="3d-compare-") as folder:
        work = Path(folder)
        both, program = with_models(game, work), build_pc(work)
        with ThreadPoolExecutor(os.cpu_count()) as pool:
            measured = pool.map(lambda level: course(program, both, level, work, out), levels)
            for level, (mean, worst) in zip(levels, measured):
                asked = things(game, both / "assets/MODELS", level, names, out)
                print(f"{level}: colors differ by {mean:.1f}, most at " + ", ".join(f"{at} ({off:.1f})" for at, off in reversed(worst.items())) +
                      f"; outlines to look at: {', '.join(map(str, asked)) or 'none'}", flush=True)
    print(f"Pictures in {out}")


if __name__ == "__main__":
    main()
````

### `patch`

````diff
diff --git a/scripts/build_web.sh b/scripts/build_web.sh
index c4a9acdd..b7b1c9d2 100755
--- a/scripts/build_web.sh
+++ b/scripts/build_web.sh
@@ -59,7 +59,7 @@ rm -f "$stage/files/defaults/data/profile.ini" # the name of whoever played this
 mv "$stage/files/defaults/data"/* "$stage/files/defaults/" && rmdir "$stage/files/defaults/data"
 python3 -B "$root/scripts/pack_web_assets.py" "$game" "$stage/site"
 tar -C "$game" --exclude=assets/MUSIC --exclude='*.png' --exclude='*.wav' -cf - assets | tar -C "$stage/files" -xf -
-python3 -B "$root/scripts/make_3d_models.py" "$game" "$stage/files/assets/MODELS"
+"$root/scripts/make_3d_files.sh" "$game" "$stage/files/assets/MODELS"
 em++ "${flags[@]}" "$stage"/*.o -lembind -lidbfs.js -sMIN_WEBGL_VERSION=2 -sMAX_WEBGL_VERSION=2 -sDYNAMIC_EXECUTION=0 -sALLOW_MEMORY_GROWTH \
     -sINITIAL_MEMORY=67108864 -sSTACK_SIZE=1048576 -sENVIRONMENT=web -sFORCE_FILESYSTEM \
     -sEXPORTED_RUNTIME_METHODS=FS,IDBFS --preload-file "$stage/files/assets@/assets" \
diff --git a/scripts/run_native_tests.py b/scripts/run_native_tests.py
index 28255ac3..d7fb72ce 100644
--- a/scripts/run_native_tests.py
+++ b/scripts/run_native_tests.py
@@ -254,7 +254,8 @@ def collect_suites(tmp, install, env, with_hiscore):
     unit("road_picture", "src/scenes/road/road_sky.cpp", *(f"src/scenes/road/sprites/{name}.cpp" for name in ("road_canvas", "road_ground", "road_view")),
          runner=run_shared_unit)
     unit("world_view", runner=run_simulation_unit)
-    unit("course_strip", "src/scenes/road/3d/course_strip.cpp", "src/scenes/road/3d/strip_camera.cpp", runner=run_simulation_unit)
+    unit("course_strip", "src/scenes/road/3d/course_strip.cpp", "src/scenes/road/3d/strip_camera.cpp",
+         "src/scenes/road/3d/strip_parts.cpp", "src/scenes/road/3d/car_shape.cpp", runner=run_simulation_unit)
     unit("strip_renderer", "src/scenes/road/road_sky.cpp", *(f"src/scenes/road/3d/{name}.cpp" for name in (
              "car_shape", "course_strip", "detailed_car", "effects", "ground", "light", "model", "solid", "strip_camera", "strip_mesh", "strip_parts",
              "strip_renderer", "strip_style", "thing_sizes", "wireframe")),
diff --git a/scripts/verify_3d_gpu.py b/scripts/verify_3d_gpu.py
index 396761dc..0c1e2f7e 100644
--- a/scripts/verify_3d_gpu.py
+++ b/scripts/verify_3d_gpu.py
@@ -46,7 +46,7 @@ def with_models(game, work):
     for path in (game / "assets").iterdir():
         if path.name != "MODELS":
             (both / "assets" / path.name).symlink_to(path)
-    subprocess.run([sys.executable, "-B", ROOT / "scripts/make_3d_models.py", game, both / "assets/MODELS"], check=True)
+    subprocess.run([ROOT / "scripts/make_3d_files.sh", game, both / "assets/MODELS"], check=True)
     return both
 
 
diff --git a/src/abi/module_abi.h b/src/abi/module_abi.h
index a9295000..95d4f98f 100644
--- a/src/abi/module_abi.h
+++ b/src/abi/module_abi.h
@@ -215,7 +215,9 @@ typedef struct wrf_world_vertex {
 } wrf_world_vertex;
 #define WRF_PAINT_PLAIN 255u  /* the color itself */
 #define WRF_PAINT_GROUND 254u /* a tile of the ground */
-#define WRF_PAINT_THING 253u  /* the picture of the things, where the color 128 leaves it as it is, and 64 makes it half as bright */
+#define WRF_PAINT_THING 253u  /* the picture of the things. A red of 128 leaves it as it is, and 64 makes it half as bright.
+                                 Green is 128 and how far ahead of the middle of its thing the vertex lies, and
+                                 blue the same for the nearest vertex of the thing. */
 
 typedef struct wrf_world_point {
     float place[3];
diff --git a/src/host/gl_world.cpp b/src/host/gl_world.cpp
index 2c35e0dd..b3330864 100644
--- a/src/host/gl_world.cpp
+++ b/src/host/gl_world.cpp
@@ -58,6 +58,13 @@ void main()
     vec3 point = project(place);
     ahead = point.z;
     gl_Position = on_card(point);
+    // ROAD leaves out a thing whose middle is this near, or that reaches behind the eye. A sign that hangs over the road
+    // would fill the whole picture. The card cuts off what lies before the nearest depth, which costs less than a
+    // condition for each pixel.
+    if (int(color.a * 255. + .5) == 253) {
+        float middle = ahead - (color.g * 255. - 128.);
+        if (middle < 53.5 || middle + color.b * 255. - 128. < .5) gl_Position.z = -2. * gl_Position.w;
+    }
 }
 )";
 
@@ -149,7 +156,7 @@ void main()
         color = textureGrad(ground, vec3(place, layer), to_right, up).rgb;
         if (shade > first) color = mix(color, textureGrad(ground, vec3(place, layer + 1.), to_right, up).rgb, shade - first);
     } else if (kind == 253) {
-        color = textureGrad(things, place, to_right, up).rgb * paint.rgb * (255. / 128.);
+        color = textureGrad(things, place, to_right, up).rgb * paint.r * (255. / 128.);
     }
     if (fade_from > 0. && ahead > fade_from) {
         // A hill must hide the mountains behind it as long as it shows. So it turns into a blurred backdrop, which has
diff --git a/src/scenes/road/3d/light.cpp b/src/scenes/road/3d/light.cpp
index a2612fdb..250c21bf 100644
--- a/src/scenes/road/3d/light.cpp
+++ b/src/scenes/road/3d/light.cpp
@@ -37,10 +37,10 @@ void Light::add_quad(Mesh& mesh, const std::array<StripPoint, 4>& corners, MeshC
     mesh.add_quad(corners, shade({corners[0], corners[1], corners[2]}, color));
 }
 
-void Light::add_pictured(Mesh& mesh, const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots) const
+void Light::add_pictured(Mesh& mesh, const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, const std::array<float, 3>& ahead, float nearest) const
 {
     constexpr float weaker = .2f; // the nearest to the colors of the DOS pictures that still shows the shape
-    mesh.add_pictured(corners, spots, Light(viewer_, stretch_, strength_ * weaker).shade(corners, {128, 128, 128}));
+    mesh.add_pictured(corners, spots, Light(viewer_, stretch_, strength_ * weaker).shade(corners, {128, 128, 128})[0], ahead, nearest);
 }
 
 }  // namespace road
diff --git a/src/scenes/road/3d/light.h b/src/scenes/road/3d/light.h
index 7e0399db..c4c0f831 100644
--- a/src/scenes/road/3d/light.h
+++ b/src/scenes/road/3d/light.h
@@ -16,7 +16,7 @@ public:
     // The corners in turn around it.
     void add_quad(Mesh& mesh, const std::array<StripPoint, 4>& corners, MeshColor color) const;
     // With a part of the picture of the things on it, which has shades of its own already.
-    void add_pictured(Mesh& mesh, const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots) const;
+    void add_pictured(Mesh& mesh, const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, const std::array<float, 3>& ahead, float nearest) const;
     MeshColor shade(const std::array<StripPoint, 3>& corners, MeshColor color) const;
 
 private:
diff --git a/src/scenes/road/3d/model.cpp b/src/scenes/road/3d/model.cpp
index c2304b33..a1dd792d 100644
--- a/src/scenes/road/3d/model.cpp
+++ b/src/scenes/road/3d/model.cpp
@@ -15,7 +15,7 @@ namespace road {
 namespace {
 constexpr unsigned most_walls = 100; // a course has 94
 
-constexpr std::array<std::string_view, 9> face_names{"body", "hull", "paint", "along", "shaded", "car", "helmet", "shirt", "lamp"}; // as in ModelFace
+constexpr std::array<std::string_view, 10> face_names{"body", "hull", "paint", "along", "shadow", "shaded", "car", "helmet", "shirt", "lamp"}; // as in ModelFace
 constexpr std::array<std::string_view, 5> line_names{"outline", "near end", "far end", "detail", "fine"}; // as in ModelLine
 
 struct View { std::size_t start{}, size{}; };
diff --git a/src/scenes/road/3d/model.h b/src/scenes/road/3d/model.h
index 95363946..a3592ee5 100644
--- a/src/scenes/road/3d/model.h
+++ b/src/scenes/road/3d/model.h
@@ -16,9 +16,10 @@ namespace road {
 enum class ModelLine { outline, near_end, far_end, detail, fine };
 
 // And of a triangle: for every style, only to hide what lies behind the lines, or only for solid shapes. The picture on
-// "along" goes on along the road from one thing to the next. The kinds from "shaded" on are those of the detailed car: light
-// turns them into one of their shades, or into one of the color that this car or its driver has. A lamp shines by itself.
-enum class ModelFace { body, hull, paint, along, shaded, car, helmet, shirt, lamp };
+// "along" goes on along the road from one thing to the next. A shadow lies on the ground, and light does not change it.
+// The kinds from "shaded" on are those of the detailed car: light turns them into one of their shades, or into one of the
+// color that this car or its driver has. A lamp shines by itself.
+enum class ModelFace { body, hull, paint, along, shadow, shaded, car, helmet, shirt, lamp };
 
 // From dark to light.
 using Shades = std::array<MeshColor, 9>;
diff --git a/src/scenes/road/3d/solid.cpp b/src/scenes/road/3d/solid.cpp
index 30edc0be..f5bf2164 100644
--- a/src/scenes/road/3d/solid.cpp
+++ b/src/scenes/road/3d/solid.cpp
@@ -3,6 +3,7 @@
 #include "light.h"
 #include "strip_parts.h"
 #include "strip_style.h"
+#include <algorithm>
 #include <array>
 #include <cmath>
 #include <cstddef>
@@ -25,6 +26,9 @@ float along_at(float distance)
 template <class Placed>
 void add_model(Mesh& mesh, const Model& model, const Light& light, const Placed& placed, float along = 0)
 {
+    float nearest = 0;
+    for (const Model::Triangles& part : model.triangles)
+        for (const StripPoint& corner : part.corners) nearest = std::min(nearest, corner.distance);
     for (const Model::Triangles& part : model.triangles) {
         const auto& corners = part.corners;
         const auto& spots = part.spots;
@@ -33,11 +37,16 @@ void add_model(Mesh& mesh, const Model& model, const Light& light, const Placed&
         for (std::size_t i = 0; i < spots.size(); i += 3) {
             std::array spot{spots[i], spots[i + 1], spots[i + 2]};
             for (auto& corner : spot) corner[0] += moved;
-            light.add_pictured(mesh, {placed(corners[i]), placed(corners[i + 1]), placed(corners[i + 2])}, spot);
+            light.add_pictured(mesh, {placed(corners[i]), placed(corners[i + 1]), placed(corners[i + 2])}, spot,
+                               {corners[i].distance, corners[i + 1].distance, corners[i + 2].distance}, nearest);
         }
         if (!spots.empty()) continue;
-        for (std::size_t i = 0; i < corners.size(); i += 3)
-            light.add_triangle(mesh, {placed(corners[i]), placed(corners[i + 1]), placed(corners[i + 2])}, part.color);
+        for (std::size_t i = 0; i < corners.size(); i += 3) {
+            const auto face = [&](const auto& at) { return std::array{at(corners[i]), at(corners[i + 1]), at(corners[i + 2])}; };
+            if (part.kind != ModelFace::shadow) light.add_triangle(mesh, face(placed), part.color);
+            else if constexpr (requires { placed.on_ground(corners[i]); }) mesh.add_triangle(face([&](const StripPoint& point) { return placed.on_ground(point); }), part.color);
+            else mesh.add_triangle(face(placed), part.color);
+        }
     }
 }
 
diff --git a/src/scenes/road/3d/strip_mesh.cpp b/src/scenes/road/3d/strip_mesh.cpp
index a56c6b5b..6a6d9357 100644
--- a/src/scenes/road/3d/strip_mesh.cpp
+++ b/src/scenes/road/3d/strip_mesh.cpp
@@ -1,4 +1,6 @@
 #include "strip_mesh.h"
+#include <algorithm>
+#include <cmath>
 
 namespace road {
 namespace {
@@ -38,9 +40,11 @@ void Mesh::add_ground(const std::array<StripPoint, 4>& corners, const std::array
     for (const std::size_t corner : {0, 1, 2, 0, 2, 3}) triangles.push_back(vertex(corners[corner], {255, 255, 255}, WRF_PAINT_GROUND, spots[corner]));
 }
 
-void Mesh::add_pictured(const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, MeshColor color)
+void Mesh::add_pictured(const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, std::uint8_t light, const std::array<float, 3>& ahead, float nearest)
 {
-    for (std::size_t corner = 0; corner < 3; ++corner) triangles.push_back(vertex(corners[corner], color, WRF_PAINT_THING, spots[corner]));
+    const auto from_middle = [](float way) { return static_cast<std::uint8_t>(std::clamp(std::lround(128 + way), 0l, 255l)); };
+    for (std::size_t corner = 0; corner < 3; ++corner)
+        triangles.push_back(vertex(corners[corner], {light, from_middle(ahead[corner]), from_middle(nearest)}, WRF_PAINT_THING, spots[corner]));
 }
 
 void Mesh::add_box(const std::array<StripPoint, 8>& corners, MeshColor color, Pen near, Pen rest)
diff --git a/src/scenes/road/3d/strip_mesh.h b/src/scenes/road/3d/strip_mesh.h
index 632c6316..51d07d88 100644
--- a/src/scenes/road/3d/strip_mesh.h
+++ b/src/scenes/road/3d/strip_mesh.h
@@ -27,9 +27,10 @@ struct Mesh {
     void add_blended(const std::array<StripPoint, 3>& corners, const std::array<MeshColor, 3>& colors); // with a color for each corner
     // Corners in turn around it.
     void add_quad(const std::array<StripPoint, 4>& corners, MeshColor color);
-    // With a tile of the ground on it, or a part of the picture of the things. The color 128 leaves that as it is.
+    // With a tile of the ground on it, or a part of the picture of the things. The light 128 leaves that as it is, and
+    // each corner has how far ahead of the middle of its thing it lies. The nearest corner of the thing has the last number.
     void add_ground(const std::array<StripPoint, 4>& corners, const std::array<TextureSpot, 4>& spots);
-    void add_pictured(const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, MeshColor color);
+    void add_pictured(const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, std::uint8_t light, const std::array<float, 3>& ahead, float nearest);
     // A solid body with its corners in turn around the near end and then around the far one, in the same order.
     // The first four lines go around the near end.
     void add_box(const std::array<StripPoint, 8>& corners, MeshColor color, Pen near, Pen rest);
diff --git a/src/scenes/road/3d/strip_parts.cpp b/src/scenes/road/3d/strip_parts.cpp
index cfafed06..cea977e5 100644
--- a/src/scenes/road/3d/strip_parts.cpp
+++ b/src/scenes/road/3d/strip_parts.cpp
@@ -73,4 +73,12 @@ StripPoint StandingModel::operator()(const StripPoint& point) const
     return {place.lateral + point.lateral, ground_at(strip, distance) + up + point.height, distance};
 }
 
+StripPoint StandingModel::on_ground(const StripPoint& point) const
+{
+    constexpr float near = 16, above = 1;
+    StripPoint shown = (*this)(point);
+    if (const float ground = ground_at(strip, shown.distance); std::abs(shown.height - ground) <= near) shown.height = ground + above;
+    return shown;
+}
+
 }  // namespace road
diff --git a/src/scenes/road/3d/strip_parts.h b/src/scenes/road/3d/strip_parts.h
index ccd69afb..1648fa9d 100644
--- a/src/scenes/road/3d/strip_parts.h
+++ b/src/scenes/road/3d/strip_parts.h
@@ -33,6 +33,9 @@ struct StandingModel {
 
     StandingModel(const CourseStrip& strip, const StripThing& thing);
     StripPoint operator()(const StripPoint& point) const;
+    // For a shadow. The pictures have it at the height of the ground, give or take what the ground of ROAD hides. One on
+    // a wall stays there.
+    StripPoint on_ground(const StripPoint& point) const;
 };
 struct MovingModel {
     StripPoint middle;
diff --git a/src/scenes/road/3d/strip_style.cpp b/src/scenes/road/3d/strip_style.cpp
index b5b5158c..d62cab9a 100644
--- a/src/scenes/road/3d/strip_style.cpp
+++ b/src/scenes/road/3d/strip_style.cpp
@@ -51,6 +51,9 @@ StripMesh StripStyle::course(const CourseStrip& strip, const Shapes& shapes) con
     std::vector<const StripThing*> things;
     for (const StripThing& thing : strip.things) things.push_back(&thing);
     const auto distance = [](const StripThing* thing) { return thing->place.distance; };
+    // Among things at the same distance the first one of a row stays in front, as in ROAD: the card shows the last one of
+    // those with the same depth.
+    if (paints()) std::ranges::reverse(things);
     std::ranges::stable_sort(things, {}, distance);
     const auto joints = joints_of(things);
 
diff --git a/src/scenes/road/3d/wireframe.cpp b/src/scenes/road/3d/wireframe.cpp
index a552654a..21070e73 100644
--- a/src/scenes/road/3d/wireframe.cpp
+++ b/src/scenes/road/3d/wireframe.cpp
@@ -84,7 +84,7 @@ void add_moving_model(Mesh& mesh, const Model& model, const MeshColor* color, co
 void Wireframe::add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const Shapes& shapes) const
 {
     const StripPoint middle = raised(place, -object_drop);
-    if (const Model* model = shapes.models.find_object(object.id))
+    if (const Model* model = shapes.models.find_object(object.id); model && !model->lines.empty())
         add_moving_model(mesh, *model, nullptr, MovingModel{middle});
     else if (const ThingSize* size = shapes.sizes.find(object.id))
         mesh.add_box(box_at(middle, *size, 0, object_length), night, moving_near, moving_rest);
@@ -121,7 +121,7 @@ void Wireframe::add_model(Mesh& mesh, const CourseStrip& strip, const StripThing
 
 void Wireframe::add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints joints, const Shapes& shapes) const
 {
-    if (const Model* model = shapes.models.find(thing)) add_model(mesh, strip, thing, *model, joints);
+    if (const Model* model = shapes.models.find(thing); model && !model->lines.empty()) add_model(mesh, strip, thing, *model, joints);
     else if (thing.wall) add_wall(mesh, strip, thing);
     else if (const ThingSize* size = shapes.sizes.find(thing.id))
         mesh.add_box(box_at(raised(thing.place, -object_drop), *size, 0, object_length), night, object_near, object_rest);
diff --git a/tests/native/unit/course_strip.cpp b/tests/native/unit/course_strip.cpp
index 996741ec..b76e9cd4 100644
--- a/tests/native/unit/course_strip.cpp
+++ b/tests/native/unit/course_strip.cpp
@@ -1,6 +1,7 @@
 // A course laid out as one straight road: its copies on both sides of the start line, and the camera that bends it.
 #include "3d/course_strip.h"
 #include "3d/strip_camera.h"
+#include "3d/strip_parts.h"
 #include "fake_host.h"
 #include "require.h"
 #include "world_view.h"
@@ -53,6 +54,19 @@ void check_copies()
     require(error_of<std::runtime_error>([&] { CourseStrip{small}; }) == "the course has no rows", "no course");
 }
 
+void check_shadows()
+{
+    const CourseStrip strip(hills());
+    const auto shown = [&](float up) {
+        const road::StripThing thing{5, nullptr, {100, strip.elevation_at_row(3) + up, 3 * section}};
+        return road::StandingModel(strip, thing).on_ground({7, -20, 32});
+    };
+    const float ground = strip.elevation_at_row(3) / 2 + strip.elevation_at_row(4) / 2;
+    const auto near = shown(30), high = shown(80);
+    require(near.lateral == 107 && near.distance == 3 * section + 32 && std::abs(near.height - ground - 1) < 1e-3, "a shadow follows the ground");
+    require(std::abs(high.height - ground - (80 - road::object_drop - 20)) < 1e-3, "that of a thing on a wall stays there");
+}
+
 void check_camera()
 {
     const CourseStrip strip(hills());
@@ -89,5 +103,6 @@ void check_camera()
 int main()
 {
     check_copies();
+    check_shadows();
     check_camera();
 }
diff --git a/tests/native/unit/model.cpp b/tests/native/unit/model.cpp
index f4c12ead..b4aef459 100644
--- a/tests/native/unit/model.cpp
+++ b/tests/native/unit/model.cpp
@@ -57,6 +57,7 @@ void check_good()
     require(model.lines[0].kind == road::ModelLine::outline && model.lines[0].ends[0].lateral == 15.5f && model.lines[1].kind == road::ModelLine::fine,
             "the shape comes first");
     require(road::read_model(file_of(with("\"name\": \"body\"", "\"name\": \"along\""))).triangles[0].kind == road::ModelFace::along, "a picture that goes on");
+    require(road::read_model(file_of(with("\"name\": \"body\"", "\"name\": \"shadow\""))).triangles[0].kind == road::ModelFace::shadow, "a shadow");
     require(model.triangles[0].spots.empty(), "no picture");
     const auto pictured = road::read_model(file_of(with(R"({"POSITION": 0})", R"({"POSITION": 0, "_TEXTURE": 0})")));
     require(pictured.triangles[0].spots.size() == 3 && pictured.triangles[0].spots[1] == road::TextureSpot{3.5f, 4.5f, 5.5f}, "a spot in the picture for each corner, as it is");
diff --git a/tests/web/thing_check.h b/tests/web/thing_check.h
index a0f696e8..9160808e 100644
--- a/tests/web/thing_check.h
+++ b/tests/web/thing_check.h
@@ -169,6 +169,14 @@ require(found[i].has_value(), std::format("{} is missing from {:.1f},{:.1f} to {
     }
 };
 
+// The pictures are measured without their shadows, which are the last part of a model.
+inline road::Shapes without_shadows(road::Shapes shapes)
+{
+    for (auto& model : shapes.models.objects)
+        if (model) std::erase_if(model->triangles, [](const auto& part) { return part.kind == road::ModelFace::shadow; });
+    return shapes;
+}
+
 // All rings that stand on the course, in the order of the way.
 class StandingThings {
 public:
@@ -178,21 +186,23 @@ public:
     {
         const std::ptrdiff_t ground = style.paints() ? 100000 : 200; // lines of the rows before the next thing
         for (const auto& thing : strip.things) things_.push_back({&thing, {}});
+        if (style.paints()) std::ranges::reverse(things_); // as StripStyle::course draws them
         std::ranges::stable_sort(things_, {}, [](const Standing& s) { return s.thing->place.distance; });
+        const road::Shapes bodies = without_shadows(shapes);
         auto next = lines.begin();
         for (Standing& standing : things_) {
             const auto& thing = *standing.thing;
             const road::Model* model = shapes.models.find(thing);
             modeled_ += model != nullptr;
             // Without the ends that the mesh leaves out between two pieces of a row.
-            const auto lines_with = [&](road::Joints joints) {
+            const auto lines_with = [&](road::Joints joints, const road::Shapes& shapes) {
                 road::Mesh mesh;
                 style.add_thing(mesh, strip, thing, joints, shapes);
                 return lines_of(mesh.lines, mesh.triangles);
             };
             bool found = false;
             for (const road::Joints joints : {road::Joints{}, {true, false}, {false, true}, {true, true}}) {
-                const auto own = lines_with(joints);
+                const auto own = lines_with(joints, shapes);
                 // The ground of the next rows can come first.
                 const auto at = std::search(next, next + std::min(std::ptrdiff_t(own.size()) + ground, lines.end() - next), own.begin(), own.end(), same_line);
                 if (own.empty() || at == next + std::min(std::ptrdiff_t(own.size()) + ground, lines.end() - next)) continue;
@@ -201,10 +211,10 @@ public:
                 break;
             }
             require(found, "each thing is drawn once");
-            auto all = lines_with({});
+            auto all = lines_with({}, bodies);
             std::size_t shape = 4;
             if (style.paints()) shape = all.size();
-            else if (model) {
+            else if (model && !model->lines.empty()) {
                 shape = 0;
                 for (const auto& part : model->lines) if (part.kind < road::ModelLine::detail) shape += part.ends.size() / 2;
             }
diff --git a/tests/web/world_flight.cpp b/tests/web/world_flight.cpp
index 04aa24d5..f4455ce7 100644
--- a/tests/web/world_flight.cpp
+++ b/tests/web/world_flight.cpp
@@ -15,6 +15,7 @@
 #include <memory>
 #include <format>
 #include <numbers>
+#include <sstream>
 #include <stdexcept>
 
 #ifdef __EMSCRIPTEN__
@@ -272,13 +273,27 @@ void check_road(const std::string& root, const std::string& out, std::uint32_t i
 }
 
 // Without the shadow on the ground, which models do not have.
-std::vector<road::ScaledSprite> load_pictures(const wrf::Host& host, const road::CourseLook& look, const road::Models& models)
+std::vector<road::ScaledSprite> load_pictures(const wrf::Host& host, const road::CourseLook& look, const road::Models& models, const road::StripStyle& style)
 {
     std::vector<road::ScaledSprite> pictures;
+    std::map<unsigned, std::array<unsigned, 4>> bodies; // from make_3d_courses.py. Scotland has no such file.
+    if (const auto file = host.try_read(std::format("assets/MODELS/{}/bodies.txt", look.level))) {
+        std::istringstream text(std::string(file->begin(), file->end()));
+        for (unsigned number; text >> number;) for (auto& side : bodies[number]) text >> side;
+    }
     for (unsigned i = 0; i < look.object_count; ++i) {
         auto image = wrf::load_image(host, std::format("assets/OBJS/OBJS{}/{:02}.png", look.level, i));
         constexpr wrf::Color shadow{27, 0, 0};
-        if (models.objects[i]) for (auto& pixel : image.pixels) if (image.palette[pixel] == shadow) pixel = 0;
+        const auto& model = models.objects[i];
+        if (!model || (!style.paints() && model->lines.empty())) {
+            // A box has the size of the whole picture.
+        } else if (const auto body = bodies.find(i); body != bodies.end()) {
+            const auto [left, top, right, bottom] = body->second;
+            for (std::size_t at = 0; at < image.pixels.size(); ++at) {
+                const auto x = static_cast<unsigned>(at % image.width), y = static_cast<unsigned>(at / image.width);
+                if (x < left || x >= right || y < top || y >= bottom) image.pixels[at] = 0;
+            }
+        } else for (auto& pixel : image.pixels) if (image.palette[pixel] == shadow) pixel = 0;
         pictures.emplace_back(road::Sprite{image.width, image.height, std::move(image.pixels)});
     }
     return pictures;
@@ -295,7 +310,8 @@ void check_things(const std::string& root, const std::string& out, std::uint32_t
     const road::CourseStrip strip(look);
     const auto renderer = road::make_world_renderer(name, host, look, nullptr);
     const road::Shapes shapes{road::load_sizes(host, look.level, look.object_count), road::load_models(host, look.level, look.object_count), {}};
-    const StandingThings standing(style, strip, shapes, lines_of(card.lines, card.triangles), load_pictures(host, look, shapes.models));
+    const road::Shapes bodies = without_shadows(shapes);
+    const StandingThings standing(style, strip, shapes, lines_of(card.lines, card.triangles), load_pictures(host, look, shapes.models, style));
     std::printf("Course %u %s: %zu of %zu things have models, %zu lines, %zu triangles\n", id, std::string(name).c_str(), standing.modeled(), standing.count(), card.lines.size(), card.triangles.size() / 3);
     const auto car_image = wrf::load_image(host, "assets/DATA/CARS/base/13.png");
     Target exact(road::width, road::height, 0), smooth(road::width * large, road::height * large, 4);
@@ -325,13 +341,15 @@ void check_things(const std::string& root, const std::string& out, std::uint32_t
         std::size_t next = 0;
         const auto ring_of = [&](int depth, auto add) {
             const road::StripPoint place{0, 0, camera.distance_of(static_cast<float>(depth))};
-            road::Mesh alone;
-            add(alone, place);
+            road::Mesh alone, body;
+            add(alone, place, shapes);
+            add(body, place, bodies);
+            const std::size_t without_shadow = next + lines_of(body.lines, body.triangles).size();
             Ring ring;
             const Ring own = lines_of(alone.lines, alone.triangles);
             require(!own.empty() && next + own.size() <= sent.size(), "each body is drawn");
             for (const auto& line : own) {
-                if (std::abs(line.from.place[2] - place.distance) < .01 && std::abs(line.to.place[2] - place.distance) < .01) ring.push_back(sent[next]);
+                if (next < without_shadow && std::abs(line.from.place[2] - place.distance) < .01 && std::abs(line.to.place[2] - place.distance) < .01) ring.push_back(sent[next]);
                 ++next;
             }
             require(!ring.empty(), "a body has a shape");
@@ -339,12 +357,12 @@ void check_things(const std::string& root, const std::string& out, std::uint32_t
         };
         for (const road::ViewThing& thing : straight.moving) {
             if (thing.id >= standing.pictures().size()) continue;
-            const Ring ring = ring_of(thing.depth, [&](road::Mesh& mesh, const road::StripPoint& place) { style.add_object(mesh, thing, place, shapes); });
+            const Ring ring = ring_of(thing.depth, [&](road::Mesh& mesh, const road::StripPoint& place, const road::Shapes& shapes) { style.add_object(mesh, thing, place, shapes); });
             if (thing.depth >= road::nearest_object)
                 expected.push_back({ring, standing.box_of(sprites, thing), Expected::middle, &moving, std::format("moving object {} at the depth {}", thing.id, thing.depth)});
         }
         for (const road::ViewCar& car : straight.cars) {
-            const Ring ring = ring_of(car.depth, [&](road::Mesh& mesh, const road::StripPoint& place) { style.add_car(mesh, car, place, shapes, view.ticks); });
+            const Ring ring = ring_of(car.depth, [&](road::Mesh& mesh, const road::StripPoint& place, const road::Shapes& shapes) { style.add_car(mesh, car, place, shapes, view.ticks); });
             if (car.depth < road::nearest_car) continue;
             // As in WorldPainter::draw_car, but the anchors of its poses belong to the pictures.
             const int size_depth = car.depth - 8;
````
