# การทดสอบ Native

ใช้ `python3 scripts/run_native_tests.py --list` จากรากโปรเจกต์เพื่อดูชื่อชุด หมวด รหัสกรณี และไฟล์ที่รันได้ โดยไม่ต้องบิลด์เกมก่อน

[ตารางกรณีทดสอบ](cases.csv) มี 31 หัวข้อ รหัส R และ T ใช้ระบุพฤติกรรมของเกม หนึ่งหัวข้อทดสอบได้หลายระดับ และชุดเดียวตรวจได้หลายหัวข้อ เช่น R08 ครอบคลุมทั้งกติกาการนับรอบ ภาพเมื่อจบการแข่ง และการส่งผลไปหน้าสรุป

## เลือกตามสิ่งที่ต้องการตรวจ

| หมวด | ขอบเขต | จำนวนชุด | ตัวอย่าง |
| --- | --- | ---: | --- |
| `check` | ตรวจรหัส พาธ และความตรงกันระหว่างตารางกับตัวรัน | 1 | `cases_csv_check` |
| `unit` | เรียกโค้ดส่วนเดียวด้วยข้อมูลที่กำหนดในเทสต์ ไม่ต้องติดตั้งเกม | 13 | `race_progress` ตรวจการนับรอบและอันดับเมื่อเข้าเส้นชัยพร้อมกัน |
| `integration` | ตรวจหลายส่วนร่วมกันในโปรแกรมทดสอบ เช่น การอ่านไฟล์ การโหลดโมดูล หรือฟิสิกส์ร่วมกับภาพ | 16 | `road_lifecycle_headless` ตรวจการหยุดเกม ภาพ และผลแข่ง |
| `e2e` | เปิดโปรเซส `rally` แล้วส่งปุ่มและตรวจผลจากเกมจริง | 6 | `native_routes_x11` เล่นเส้นทาง Scotland |

ชื่อที่ลงท้ายด้วย `_headless` หรือ `_x11` เป็นชื่อเดิมของชุดทดสอบ ดูระดับการทดสอบจากคอลัมน์ CATEGORY ได้โดยตรง E2E ใช้หน้าต่างจำลองและอุปกรณ์เสียง null เป็นค่าเริ่มต้น ใช้ `--heady` เมื่อต้องการทดสอบกับ X11 และ ALSA จริง

## คำสั่งที่ใช้บ่อย

| ต้องการ | คำสั่ง |
| --- | --- |
| ดูเฉพาะรายการ Unit Test | `python3 scripts/run_native_tests.py --list --category unit` |
| ตรวจตารางและรัน Unit Test | `python3 scripts/run_native_tests.py --category check --category unit` |
| รันเฉพาะ Integration | `python3 scripts/run_native_tests.py --category integration` |
| รันเฉพาะ Scotland ผ่านตัวเกม | `python3 scripts/run_native_tests.py --suite native_routes_x11` |
| รันเฉพาะ E2E | `python3 scripts/run_native_tests.py --category e2e` |
| รันชุดเร็ว 25 รายการ | `python3 scripts/run_native_tests.py --fast` |
| รันครบ 36 รายการ | `python3 scripts/run_native_tests.py` |

ก่อนรันชุดที่ใช้เกม ให้ [บิลด์เกม](../../README.md) ด้วย `./run_native.py --build all --version` ในครั้งแรก หรือ `./run_native.py --build code --version` เมื่อแก้เฉพาะโค้ด ตัวรันทำงานบนสำเนาชั่วคราวของ `build/native-game/` ระบุโฟลเดอร์อื่นเป็นอาร์กิวเมนต์ได้ ใช้ `--skip-gameplay` เพื่อเว้นชุดขับห้าสนาม ส่วนเส้นทาง High Scores ของ `native_routes_x11` จะทำงานเมื่อเพิ่ม `--with-hiscore` เท่านั้น

## Unit Test ที่รันแยกได้

| ชุด | สิ่งที่ตรวจ |
| --- | --- |
| [resource_cache](unit/resource_cache.cpp) | การเลือกไฟล์ออกจากแคช LRU เพดานจำนวนไฟล์และขนาดข้อมูล |
| [race_progress](unit/race_progress.cpp) | เวลาแต่ละรอบ รอบที่ดีที่สุด อันดับ เงื่อนไขหมดเวลา ลำดับรถ และระยะรอบสนาม |
| [road_input](unit/road_input.cpp) | การกดค้างข้ามฉาก การกดซ้ำ โฮสต์ที่ส่งเฉพาะเหตุการณ์ และการขับด้วยจอยที่เปลี่ยนผังปุ่มแยกจากคีย์บอร์ด |
| [controller_input](unit/controller_input.cpp) | ปุ่มบนจอ จอย และแถบเลี้ยว ในเมนูและตอนขับด้วยปุ่มที่เปลี่ยนใน SETUP |
| [touch_layout](unit/touch_layout.cpp) | ตำแหน่งปุ่มสัมผัสแนวนอนและแนวตั้ง แผงลอยที่ไหล ดัน และกวาด เบรก และแถบเลี้ยว |
| [weapon_specs](unit/weapon_specs.cpp) | ตารางอาวุธ ไอคอน จำนวนครั้งที่ใช้ และผลของกับดัก |
| [simd_blit](unit/simd_blit.cpp) | เปรียบเทียบผล SIMD กับการคำนวณทีละพิกเซลที่ขนาดและตำแหน่งเริ่มต้นต่างกัน |
| [scene_module](unit/scene_module.cpp) | การเข้าและออกจากฉากผ่าน ABI รหัสเมื่อผิดพลาด ทรัพยากรที่เก็บข้ามฉาก และการวาดแยกจาก tick |
| [scene_host](unit/scene_host.cpp) | การอ่านไฟล์เป็นช่วง ไฟล์ที่หายหรืออ่านไม่ได้ และโฮสต์เก่าที่บริการไม่ครบ |
| [image](unit/image.cpp) | การวาดภาพ ย่อขยาย ปูพื้น และข้อความ เทียบกับการคำนวณทีละพิกเซล และการหยุดเมื่อเขียนออกนอกภาพ |
| [setup](unit/setup.cpp) | SETUP.CFG 20,000 แบบเทียบกับตัวอ่านเดิม คะแนนที่เสีย และเลขในไฟล์ |

ทุกชุดที่เขียนด้วย C++ คอมไพล์ด้วย `-D_GLIBCXX_ASSERTIONS` เทสต์จึงหยุดเมื่ออ่านหรือเขียนนอก `std::span`, `std::array` หรือภาพ

เมื่อเพิ่มชุดใหม่ ให้ลงทะเบียนใน `collect_suites()` ของ [ตัวรัน](../../scripts/run_native_tests.py) และใส่พาธในช่อง `native_test` ของทุกหัวข้อที่เกี่ยวข้องใน [cases.csv](cases.csv) จากนั้นใช้ `--category check` ตรวจความสอดคล้อง
