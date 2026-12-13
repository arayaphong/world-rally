# ฝุ่นและเอฟเฟกต์น้ำใน Scotland ฝั่ง native

ตรวจว่าต้นฉบับเลือกเอฟเฟกต์ประกอบล้อจากผิวสนามอย่างไร และการวาด native ปัจจุบันมีส่วนไหนแล้ว ใช้ `game/dosbox/WorldRal/ROAD.EXE` จาก ZIP ต้นทาง และ `LEVEL00.MAP` กับ `BLOX00.RAW` จากชุดติดตั้ง native [แฮชของอินพุตและค่าที่อ่านได้](evidence/2026-12-13-native-surface-effects/surfaces.txt)

คำสั่งที่ LE object 1 `+0x5077B–0x50785` อ่าน word ที่ `+0x1e` จาก descriptor พื้นผิวแล้วใช้เป็นชนิดภาพประกอบรถผู้เล่นที่ `+0x24334` ตัววาดเลือกเฟรมตามท่ารถและภาพสลับสองจังหวะ ส่วนชนิดหรือเฟรมที่เป็น −1 จะข้ามการวาด คลังภาพสามชนิดแรกมาจาก `DUST.COD`, `DUST2.COD` และ `DUST3.COD` ตัวเลือก Graphics ในเกมเดิมมีสวิตช์ Dust [คำสั่งเลือกชนิด](evidence/2026-12-06-road-drive-call-map/call-sites.asm#L301) · [รูทีนวาด](2026-12-08-road-conditional-render-c.md) · [ตัวเลือก Graphics](2026-12-12-setup-config.md)

ใช้ `tools/decomp/tools/le_image.py` อ่าน image ของ EXE ต้นฉบับ รอบสำรวจแรกอ่าน `+0x4d296` ซึ่งเป็นตารางทำงานก่อนโหลดสนาม เมื่อตรวจทางเข้า `+0x59473` พบว่า Scotland (`0xffffffff`) ใช้ pointer ตัวแรกที่ `+0x5b87f` คัดข้อมูลจาก `+0x4d436` ไปทับตารางทำงาน ค่าชนิดภาพที่สำรวจไว้ยังตรงกัน ส่วนสัมประสิทธิ์หญ้า หัวตลิ่ง และทางขึ้นจากน้ำต่างจากค่าเริ่มต้น นับรหัสซ้าย กลาง ขวาจาก word ที่ `+4/+6/+8` ของระเบียน MAP ขนาด 14 ไบต์ และถอด `BLOX00.RAW` เป็นแถบภาพ 640×32 พิกเซลจากข้อมูลที่ `+800` โดยใช้พาเลตที่ `+32` [ตาราง Scotland ที่ตรวจแล้ว](evidence/2026-12-13-native-surface-effects/scotland-descriptors.json) · [ภาพไทล์](evidence/2026-12-13-native-surface-effects/tiles.png)

| พื้นที่เห็นในแผนที่ Scotland | รหัสไทล์ | ภาพประกอบล้อ | ตัวคูณอัตราเร่งและความเร็ว | ระดับจม |
| --- | --- | --- | --- | --- |
| หญ้าข้างทาง | 0–1 | `DUST.COD` | 0.625 | 0 |
| พื้นทางแห้งและหัวตลิ่ง | 2–11 | `DUST.COD` | 1 | 0 |
| ผิวน้ำ | 12–13 | `DUST2.COD` | 0.6875 | 14 |
| ทางขึ้นจากน้ำ | 14–15 | `DUST2.COD` | 1 | 0 |

## การแก้

- ให้สคริปต์เตรียมและบิลด์ native คัด `DUST.COD` กับ `DUST2.COD` จากแทร็กข้อมูลเดิม ชุดละ 18 เฟรม ฝุ่นมีขนาด 176×51 และน้ำ 152×40 พิกเซล ตัวอ่าน COD แปลคำสั่งข้ามพิกเซลแบบตัวเลข 32 บิตเพิ่มจากที่ใช้อ่านฟอนต์ ผลเป็นภาพดัชนีสีในหน่วยความจำพร้อมใช้เมื่อเข้าสนาม [รายการไฟล์](../scripts/package_road.py) · [ตัวอ่าน COD](../src/native/scenes/common/front_font.c)
- ใช้ตาราง Scotland ในฟิสิกส์ native ระดับจมจาก word `+0x12` เพิ่มตามความเร็วจนถึง 14 หน่วยบนผิวน้ำ แล้วลดครั้งละหนึ่งหน่วยต่อ tick เมื่อขึ้นฝั่ง ตาม LE `+0x508f7` นับจังหวะฝุ่นและน้ำขณะรถเคลื่อนที่ 16 tick แสดงและ 4 tick พัก สลับภาพทุก 5 tick และใช้ค่า Dust ที่ไบต์ `64` ของ `SETUP.CFG` คุมการแสดงโดยยังใช้ระดับจมตามพื้นผิว [ฟิสิกส์และจังหวะ](../src/native/scenes/road/road.cpp) · [การโหลดค่าตั้งต้น](../src/native/scenes/road/road_assets.cpp)
- ใช้ออฟเซ็ตของภาพตามท่ารถทั้ง 27 ท่าจาก LE `+0x24342` วาดรอบรถผู้เล่นและคู่แข่งก่อนฉายเฟรมสุดท้าย ตัวรถลดระดับตามความลึกของน้ำ ส่วนภาพน้ำอิงระดับพื้นเดิม การใช้มุมกล้องและระยะเอาต์พุตยังอิงระบบฉายภาพของ native [ตัววาด](../src/native/scenes/road/road_render.cpp) · [ตารางออฟเซ็ต](../src/native/scenes/road/road_spray_offsets.inc)

ทางเลือกชนิดพื้นในชุดคำสั่งที่ตรวจได้ตั้งสถานะภาพและระดับจม รายการ `ENGLAND.MOD` มีเสียงเบรกและเสียงเข้าโค้งแรง แต่ไม่พบตัวอย่างเสียงชื่อกระเซ็นน้ำหรือฝุ่น จึงใช้เสียงเครื่องยนต์เดิมที่ตอบสนองผ่านความเร็วรถ [รายการคลังเสียง](evidence/2026-12-13-native-surface-effects/scotland-descriptors.json)

## ผลตรวจ

- ตรวจสไปรต์ที่ติดตั้งทั้งสองไฟล์ตรงกับไบต์บน CD และออฟเซ็ต 108 คู่ตรงกับ ROAD ชุดทดสอบฟิสิกส์และภาพผ่าน AddressSanitizer กับ UndefinedBehaviorSanitizer ครอบคลุมผิวหญ้า จังหวะการแสดง รถหยุด ระดับจม การขึ้นฝั่ง ตัวเลือก Dust และคู่แข่งระยะใกล้ [ผลตัวตรวจข้อมูล](evidence/2026-12-13-native-surface-effects/scotland-descriptors.json) · [ผลตัวทดสอบเฟรม](evidence/2026-12-13-native-surface-effects/checks.txt) · [ภาพทดสอบฝุ่นบนหญ้า](evidence/2026-12-13-native-surface-effects/grass.png)
- การตรวจเส้นทางรอบแรกพบตัววาดค้างเมื่อคู่แข่งเข้ามาใกล้จนตัววาดขยายภาพเกินขนาดต้นฉบับ ตัวสร้างดัชนีตัวอย่างรองรับการย่อ จึงจำกัดขนาดภาพประกอบล้อเท่าต้นฉบับในระยะใกล้และเพิ่มกรณีทดสอบที่ระยะ 52 หน่วย
- ขับผ่าน executable native บน XWayland ถึงช่วงน้ำจริงใน Scotland เฟรม 320×200 จากพื้นที่เกมจับหลังเหตุการณ์ฝุ่น tick 426 และน้ำกระเซ็น tick 1393 จากนั้นหยุดชั่วคราวและออกกลับเมนูสำเร็จ [ฝุ่นขณะขับ](evidence/2026-12-13-native-surface-effects/dust.png) · [น้ำขณะขับ](evidence/2026-12-13-native-surface-effects/water.png) · [ตำแหน่งจับภาพ](evidence/2026-12-13-native-surface-effects/drive.json)
- ชุดทดสอบการชนเดิมผ่านครบ 13 ข้อ การตรวจชุดติดตั้งที่ย้ายพาธผ่านทั้ง High Scores, การเข้าสนามจากเมนู, การขับและออกจาก Scotland และการเปิด Scotland โดยตรง รอบก่อนหน้าจบด้วย SIGTERM ระหว่าง High Scores ส่วนรอบรันซ้ำผ่านและ ALSA รายงานว่าไม่มีตัวอย่างเสียงตกหล่น [ผลรอบรันซ้ำ](evidence/2026-12-13-native-surface-effects/routes.json)

ทำซ้ำจากรากโปรเจกต์โดยมี ZIP เดิมใน `game/` การตรวจกรอบจากต้นฉบับใช้ชุดเกมที่ DOSBox แตกไว้ การขับจริงใช้ XWayland, ALSA และ Pillow

```sh
evidence=IMPLEMENTATION_LOG/evidence/2026-12-13-native-surface-effects
out=$(mktemp -d "$PWD/build/surface-spray.XXXXXX")
./run_native.py --version
python3 -B "$evidence/audit_spray.py" game/dosbox/WorldRal build/native-game
bash "$evidence/check_spray.sh" build/native-game "$out/fixture"
python3 -B "$evidence/drive_spray.py" build/native-game "$out/drive"
python3 -B scripts/verify_native_routes.py build/native-game "$out/routes"
```
