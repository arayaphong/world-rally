# เปิดโหลดและเล่นครบทั้ง 16 สนามในตัวเกม Native

- วันที่: 2026-12-15
- ขอบเขต: งานข้อ (1) จากแผนปลดล็อกทั้ง 16 สนาม (`LEVEL00..LEVEL33`, 4 Cups × 4 Stages) และเพิ่มตัวเลือกสนามในหน้าจอ Cup Selection / Prerace

## 1. ข้อมูลอ้างอิงจากตัวเกมต้นฉบับ (`ROAD.EXE`, `BOINK.EXE`, `WRF.GOG`)

ตรวจสอบจากไฟล์ต้นฉบับใน `game/World_Rally_Fever_-_Born_on_the_Road_1996.zip` (`ROAD.EXE` object 1 file delta = `+0xd400`):

- **ตารางกำแพง 20 ช่อง (`idx = cup * 5 + stage`)**: `ROAD.EXE` LE offset `0x5b82f` (ระเบียนละ 34 ไบต์ `<ii12hH`, ปิดท้ายด้วย `-1`)
- **ตารางพื้นผิว 20 ช่อง**: `ROAD.EXE` LE offset `0x5b87f` (สนามละ 8 surface แรก × 32 ไบต์: `speed_factor = u32[0] / 65536.0`, `water_depth = u16[9]`, `spray = u16[15]`)
- **ตารางแทร็กดนตรี CD**: `ROAD.EXE` LE offset `0x5b8cf` (ใช้ `TRACK02.ogg` ถึง `TRACK11.ogg`)
- **จำนวนรอบต่อสนาม (`lap_limit`)**: `ROAD.EXE` LE offset `0x5cb15` (`4` รอบสำหรับ `00, 01, 10`; `5` รอบสำหรับสนามที่เหลือ)
- **ฉาก Prerace (`GO/INT*.RAW` และข้อความกำกับ)**: `BOINK.EXE` `@0x30fa6` และ `@0x3106a` (ใช้ 10 ภาพพื้นหลัง: `INTENGL`, `INTBRAZ`, `INTFRAN`, `INTNY`, `INTTOKY`, `INTUTAH`, `INTHAWA`, `INTKYOT`, `INTITAL`, `INTHIMA`)

### ข้อค้นพบพิเศษของข้อมูลแต่ละสนาม (Observed)

1. **`OBJS{cc}.MAW`**: จำนวนวัตถุในไฟล์เก็บอยู่ที่ไบต์แรก (`objs[0]`, uint8) ส่วนไบต์บนของคำแรกมีข้อมูลอื่นปะปนในสนามนอกจาก Scotland
2. **`OBJS21.MAW` / `OBJS31.MAW` (Kyoto 3.2 / 4.2)**: วัตถุหมายเลข 3 มีกรอบสัมผัส `top=5, bottom=-10` (`top > bottom`) ซึ่งเป็นช่วงแนวตั้งที่ใช้งานได้จริงใน DOS collision (`car_bottom >= top && car_bottom - kCarHeight <= bottom` เมื่อ `kCarHeight = 46`, ช่วง `[5, 36]`) จึงผ่อนปรนเงื่อนไข `top <= bottom` ใน `scripts/indexed_png.py` และ `src/scenes/road/road_track.cpp` เฉพาะ `left <= right`
3. **`LEVEL01.MAP` (Rio) และ `LEVEL10.MAP` (Tokyo)**: ปิดท้ายข้อมูลแผนที่ด้วย sentinel `0xffff` ขนาด 14 ไบต์ (มี 12 ไบต์ตามหลัง `0xffff`) แทนที่จะมีแค่ 2 ไบต์เหมือนสนามอื่น จึงปรับตัวโหลดใน `road_track.cpp` ให้หยุดอ่านทันทีที่พบ `0xffff` ณ ต้นแถว 14 ไบต์
4. **`LEVEL03.MAP` / `LEVEL32.MAP` (New York) และ `LEVEL33.MAP` (Himalayas)**: ใช้ค่า surface ID `24` และ `25` สำหรับขอบสะพาน/หน้าผาเปิดโล่งที่อาศัยพื้นหลัง `SKY*` ขนาด `320×200` (สนามอื่น `320×100`) จึงขยายขอบเขตตรวจ `s.surface < 32` ใน `road_track.cpp` (`paint_ground_row` ข้าม tile นอก `tiles.h / 32` อยู่แล้ว)
5. **`LEVEL01` (Rio) กำแพง 26 และ 29**: เป็นกำแพงลาดเอียง (`v[0].z == v[1].z == 0`) ที่ต้นฉบับใช้โหมดวาด `mode == 2` จึงเพิ่มฟิลด์ `int mode;` ใน `struct Wall` และให้ `draw_wall()` ตรวจ `wall.mode == 2` แทนการดูเฉพาะ `v[0].z != v[1].z`

## 2. การเปลี่ยนแปลงที่ทำ

- `scripts/indexed_png.py`: ปรับ `maw_object_contacts_text` ให้รองรับกรอบสัมผัสของ Kyoto (`OBJS21`/`OBJS31`)
- `scripts/package_selection.py`: เพิ่มพื้นหลัง Prerace ครบทั้ง 10 ภาพ (`INTBRAZ` .. `INTHIMA`)
- `scripts/package_road.py`: ขยายรายการติดตั้งเป็นทั้ง 16 สนาม (`COURSES`) พร้อม `BLOX`, `SKY`, `OBJS`, `TEXT`, `MAP/OBJ/POS/png`, และ `TRACK02..11.ogg`
- `scripts/prepare_native_resources.py`: แปลงไฟล์ทั้ง 16 สนามจาก disc track 1 โดยใช้จานสีของ `BLOX{cc}.RAW` ประจำสนามนั้น ๆ
- `src/abi/module_abi.h`: ขยาย `enum wrf_course` ครบ 16 สนาม (`WRF_COURSE_SCOTLAND = 1` .. `WRF_COURSE_HIMALAYAS = 16`, `WRF_COURSE_COUNT = 16`)
- `src/scenes/road/road_walls.h`, `src/scenes/road/road_walls.inc`, `src/scenes/road/road_render.cpp`: เพิ่ม `mode` ให้กำแพงครบทั้ง 16 สนามจาก `ROAD.EXE`
- `src/scenes/road/road_course_config.cpp`: เพิ่ม `CourseConfig` และตาราง `surfaces_00..33` ครบ 16 สนาม
- `src/scenes/road/road_track.cpp`: รองรับ `0xffff` row sentinel ใน `LEVEL01`/`LEVEL10`, `top > bottom` contact bounds, และ `surface < 32`
- `src/scenes/selection/selection.c`: ปลดล็อกทั้ง 4 Cups (ซ้าย/ขวา), เพิ่มการเลือก Stage 1..4 ภายใน Cup (ขึ้น/ลง) โดยคงค่าเริ่มต้น Cup 1 Stage 1 (`1.1 scotland`, `lap_limit=4`) และให้ `WRF_SCENE_PRERACE` โหลดพื้นหลังและข้อความตาม `state->course`

## 3. ผลทดสอบและการทำซ้ำ

1. **เตรียมทรัพยากรและบิลด์ `build/native-game`** (ผ่านแบบ zero warnings):
   ```bash
   python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip /tmp/wrf-all16-res
   bash scripts/build_native_game.sh /tmp/wrf-all16-res build/native-game
   ```
2. **ทดสอบโหลด + จำลองการขับ (countdown + 180 ticks) + เรนเดอร์ 320×200 ครบทั้ง 16 สนาม** (ผ่านทั้ง 16/16 สนาม, ความเร็วเดินหน้า 19–48 km/h, ความหลากหลายสี 118–180 สี, ไฟล์ `.ogg` ประจำสนามครบ):
   - ภาพจุดตรวจ 320×200 ทั้ง 16 สนาม: `IMPLEMENTATION_LOG/evidence/2026-12-15-enable-all-16-courses/course_*.png`
   - ตรวจสายตาแล้วทั้ง Rio (`01`), New York (`03`), Tokyo (`10`), Kyoto (`21`), Italy (`23`), Himalayas (`33`) แสดงพื้นหลัง กำแพง วัตถุข้างทาง และจานสีถูกต้อง
3. **ตรวจ boundary และเส้นทางเริ่มต้น Scotland (`verify_source_layout.py` ค่าเริ่มต้นตาม `AGENTS.md`)**:
   ```bash
   python3 -B scripts/verify_source_layout.py /tmp/wrf-all16-res IMPLEMENTATION_LOG/evidence/2026-12-15-enable-all-16-courses/layout
   ```
   - `native-boundary.json`: `file_count: 1452`, `isolated_build_matches_install: true`
   - `routes/report.json`: `pass: true`, `handoffs: 15`, `exit: 0`, `prerace.changed_vga6_pixels: 0`, `alsa_samples_accepted: 568859`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`
   - ภาพ Cup selector พร้อมตัวเลือก stage: `IMPLEMENTATION_LOG/evidence/2026-12-15-enable-all-16-courses/layout/routes/cup.png`
