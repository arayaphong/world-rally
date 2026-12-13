# ย้ายการวาด HUD อันดับ เวลา ความเร็ว เครดิต และไอคอนของ ROAD เป็น C

งานที่ 2 ของเช็กลิสต์วาดภาพย้ายรูทีน `0x49881` และ `0x49ED2` ทั้งทาง RAM และ VGA ไปเป็น C ตัววาดเลขและตัวอักษรกับโค้ดวาด glyph ของเกมรับค่าที่ C เตรียมให้ [เช็กลิสต์](ROAD_RENDER_C_PLAN.md) · [ดัชนีการวาด](2026-12-08-road-render-inventory.md) · [งานเลขรอบ](2026-12-08-road-hud-lap-c.md)

## รอยต่อใน LE

ตรวจไบนารีจากชุด WAV ที่เตรียมไว้ SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra แบบ raw x86 และ GNU objdump จุดอ่านในหลักฐาน REA เป็นออฟเซ็ตไฟล์ เมื่อแปลงเป็นพิกัด LE ออบเจ็กต์ 1 ให้ลบ `0xDE00` หลักฐานนี้แสดงคำสั่งและทางเลือกแบบสถิต ส่วนผลการรันอยู่ในรายงาน DOSBox [ชุดข้อมูล REA](evidence/2026-12-08-road-hud-race-c/rea-hud-race-bundle.json) · [คำสั่งของ LE](evidence/2026-12-08-road-hud-race-c/hud-race-sites.asm)

| ส่วนที่อ่าน | ออฟเซ็ตไฟล์ | Evidence ID |
| --- | --- | --- |
| อันดับ ไอคอน และป้ายเวลา | `0x57681` | `ev_cc7fbd55f34ebee6b0d442be057afaf1e8a66b69a1caaf8177250adffb2c8c0a` |
| เวลารวมและป้ายเวลารอบ | `0x577F6` | `ev_98012353dbb23340a057ba40c1164f36979bdc28f45b4d6325b8a2f31c77cec2` |
| เวลารอบและตัวนับกระพริบ | `0x57952` | `ev_71cc349ec1868c3211231af43131bf757ad3966b915b1fc70072ae4f704b6f6b` |
| เวลา Best Lap | `0x57A9D` | `ev_ddc3552d26dba8f3268d90e30263e6ab0aac236c84d6bb6d8271b0f1296f951e` |
| ความเร็ว เครดิต และสถานะจบของผู้เล่น | `0x57CD2` | `ev_5e97648549b61f18f721f0cb55c8c58916edc5b21e3cc0887b3804f3533cbf08` |
| ทางเลือกและตำแหน่งป้ายรถคันถัดไป | `0x57DE5` | `ev_69bb7dde9a911eb5bd2d90d72e11166353ab7755f14a8189b90763ae92c947da` |
| ผู้เรียก VGA | `0x56716` | `ev_722faf874db215e107300224800239e763eccc6b803219ed4f25f3a08e2b3ca2` |
| ผู้เรียก RAM | `0x57614` | `ev_65bb2d4c74576e97d42f312ce94b0b6cd9a273398a248e494b414ff6ef8e24b3` |
| ตัวช่วยวาดเลขและข้อความ | `0x220A5` | `ev_c013255659bdb3228f38f55fb5789182b1f20fb8b8c060ff785b264a7190fffc` |

## พฤติกรรมที่ย้าย

- **อันดับและไอคอน** เขียนค่าตำแหน่งแผนที่ย่อจาก word ที่ตัวชี้ `[0x684D8]` คูณ 4 ลง `0x4A0B8` อันดับคือ word `0x6806C` ดัชนี 0–7 ซึ่งฟอนต์ `0x1B938` กว้าง 32 variant `0x16` แสดงเป็นอันดับ 1–8 ที่ `(269,6)` ไอคอนที่ `(144,3)` ใช้ byte `0x4A0C0` เลือกคู่ offset ข้อมูลและโค้ดในตารางฟอนต์เดียวกัน บวก `0x16 * 8` ทั้งคู่ ตัวเชื่อมเรียก glyph พร้อมแถวข้าม 288 ไบต์และคืนรีจิสเตอร์ให้ผู้เรียกตามที่ glyph ส่งออก
- **เวลา** อ่าน signed dword `0x6806E`, `0x68072`, `0x68076` ในหน่วย 70 ติ๊กต่อวินาที แสดงที่แถว 16, 34, 52 ป้ายอยู่ที่แถว 6, 25, 43 ตามลำดับ วาดตัวคั่นก่อนแล้วใช้ตัวช่วยวาดเลขสองหลักที่ x52 สำหรับเศษร้อยวินาที `((uint32_t)(ticks % 70) * 0x16DB6u) >> 16` ตามด้วยวินาทีที่ x28 และนาทีที่ x4 ถ้า signed dword `0x49DC5` เป็นบวก ให้หักติ๊กจาก `0x14200` แล้วซ่อนเฉพาะตัวเลข Best Lap เมื่อ signed word `0x5BC13 <= -4` ป้ายยังอยู่ การเลือกใช้ตัวนับก่อนหักติ๊กรักษาเฟรมสุดท้ายของช่วงกระพริบ
- **ความเร็วและเครดิต** อ่าน dword `0x68068` แล้ววาดสามหลักที่ `(248,176)` ใช้ฟอนต์ `0x1AA74` กว้าง 16 variant `0x0B` และ glyph หน่วยที่ `(298,176)` เครดิตคำนวณจาก `~[0x2499C]` แสดงหนึ่งหลักที่ `(44,180)` พร้อมป้ายที่ `(8,181)` ป้ายเครดิตและเวลาทั้งหมดใช้ฟอนต์ `0x14628` กว้าง 8 variant `0x63`
- **ป้ายรถคันถัดไป** งดวาดเมื่อรถผู้เล่นมีผลจบแล้ว มิฉะนั้นอ่านระเบียนจากอันดับถัดจากผู้เล่นในตาราง `0x5C364` ทีละแถวจนสุดแปดคันหรือจนช่องว่างมากกว่า 128 วาดเฉพาะช่วง 10–128 เมื่อ signed word `0x5BC11` ไม่ติดลบ ตำแหน่ง x คือพิกัดด้านข้างของรถบวกค่ากล้องและ 140 จำกัดไว้ที่ 0–280 ชื่อเลือกจาก word ในระเบียนรถที่ `+0xB6` คูณ 6 แล้วบวก `0x470F1` วาดที่แถว 182 เครื่องหมายจาก `0x470EE` วาดเยื้อง `(+12,+8)` ซอร์ส C ตรวจดัชนีก่อนเข้าตารางเพื่อกันการอ่านเลยแปดคันหากสถานะเสียหาย ขอบเขตนี้ครอบคลุมอันดับแข่งปกติ 0–7

พิกัดข้างต้นนับจากปลายทางที่ `[0x665]` แถวละ 320 ไบต์ โหมด 0 ตั้งปลายทางชั่วคราวลึกลงไปสองแถวใน RAM ก่อนเรียก HUD ส่วนโหมด 1–3 ใช้ VGA โดยตรง [ซอร์ส C](../tools/decomp/src/dos/road_hud_race.c) · [ตัวเชื่อม i386](../tools/decomp/src/dos/road_hud_race_abi.S)

## บิลด์

บิลด์ต่อจาก ROAD ที่ย้ายเลขรอบแล้ว SHA-256 `c5088d7bb330f030671aa1b88e464346bcadbd3a4503a581d11fb0576e06ce18` ใช้ GCC i386 แบบ freestanding และ GNU Binutils ต่อ payload 1,135 ไบต์ที่ LE `0x19EA38` โดยใช้ 415 หน้าและ fixup 4,613 จุด ตัวช่วยวาดข้อความเชื่อมกับตัวเชื่อมที่บิลด์เลขรอบสร้างไว้ และตัวช่วยตัวเลขรับจำนวนหลัก 1–3 บิลด์รวม SHA-256 `5c90ad4d22436d97a7fa4d658452486759b5345576d93a8958c131c8559ebad7` [ตัวสร้าง DOS EXE](../tools/decomp/tools/build_road_hud_race.py) · [รายงานแพตช์และหัว LE](evidence/2026-12-08-road-hud-race-c/release-patch.json) · [assembly ฝั่ง C](evidence/2026-12-08-road-hud-race-c/hud-race-payload.asm)

| CALL ใน LE | ไบต์ก่อน → หลัง |
| --- | --- |
| `0x4981E` อันดับและเวลาทาง RAM | `e85e000000` → `e815521500` |
| `0x4892D` อันดับและเวลาทาง VGA | `e84f0f0000` → `e806611500` |
| `0x49828` ความเร็วและเครดิตทาง RAM | `e8a5060000` → `e826521500` |
| `0x4899D` ความเร็วและเครดิตทาง VGA | `e830150000` → `e8b1601500` |

## ผลตรวจรับใน DOSBox

- **24 คู่ตรงทุกไบต์** โหมด 0 และ 1 เทียบ 12 กรณีต่อโหมด ทั้งหัวรีจิสเตอร์และข้อมูล HUD พิกเซลก่อนและหลังวาดทั้งสองช่วง และพาเลต DAC เทียบรูทีน LE ที่ใช้อยู่ในบิลด์ข้อ 1 กับบิลด์ C ข้อ 2 รวม 6,173,952 ไบต์ต่อบิลด์ ครอบคลุมอันดับ 1 และ 8 สลับไอคอน เวลาเปลี่ยนหลักวินาทีและนาทีรวมถึงเวลาติดลบ ซ่อนและแสดง Best Lap ความเร็ว 0 และ 124 กม./ชม. เครดิต 0 และ 3 ป้ายรถคันถัดไปที่ขอบซ้ายและขวา ช่องว่าง 9, 10, 128 และ 129 รวมกรณีห้ามแสดงและกรณีแข่งจบ [รายงานตรวจรับ](evidence/2026-12-08-road-hud-race-c/hud-race-draw-report.json) · [ดัชนีข้อมูลจับ](evidence/2026-12-08-road-hud-race-c/hud-race-capture-index.json) · [ข้อมูลจับบีบอัด](evidence/2026-12-08-road-hud-race-c/hud-race-captures.bin.gz)
- **ผ่านการตรวจเรนเดอร์ครบทั้ง 4 โหมด** จับ 15 จุดต่อรอบ ที่เฟรมลูป 64 และ 292 รวม 8 รอบและ 120 จุด ตรวจปลายทาง HUD และทางคัดเฟรมขึ้น VGA ตามตัวเลือกจริงของเกม [รายงานเรนเดอร์](evidence/2026-12-08-road-hud-race-c/render-regression.json)
- **เข้า Scotland จากเมนู ขับ จบ และ QUIT ได้** ภาพพร้อมออกตัว 320×200 ตรงกับภาพอ้างอิงข้อ 1 ทุกพิกเซล เฟรม 2566 ของรอบ QUIT ภาพระหว่างขับแสดงเลขรอบ `1/4` ที่เฟรม 3340 ของรอบเดียวกัน ภาพผลที่เฟรม 3325 ของรอบจบแสดงอันดับ 8 และ `4/4` ก่อนส่งต่อ จบปกติส่งผลรถครบแปดคันไป `HISORT → GOV` ส่วน QUIT กลับ `START` ทั้งสองรอบ `ROAD.OUT` ตรงกับ `RALLY.OUT` ทั้ง 219 ไบต์ [ภาพพร้อมออกตัว](evidence/2026-12-08-road-hud-race-c/scotland-ready.png) · [ภาพขณะขับ](evidence/2026-12-08-road-hud-race-c/scotland-driving.png) · [ภาพผลก่อนส่งต่อ](evidence/2026-12-08-road-hud-race-c/scotland-finished.png) · [พิกัดภาพใน AVI](evidence/2026-12-08-road-hud-race-c/scotland-frames.json) · [ผลจบ](evidence/2026-12-08-road-hud-race-c/finish-report.json) · [ผล QUIT](evidence/2026-12-08-road-hud-race-c/quit-report.json)

## ทำซ้ำ

ทดสอบจากรากโปรเจกต์ด้วยชุดเกม WAV, GCC, GNU Binutils, Python ที่มี Pillow และ DOSBox Staging รอบเปิดจากเมนูใช้ X11

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/render-race-c/recheck

python3 -B tools/decomp/tools/build_road_hud_race.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_hud_race_draw_dosbox.py "$game" "$dosbox" "$handoff" "$out/acceptance"
python3 -B tools/decomp/tools/check_road_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/render" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ตัวตรวจรับใช้สถานะ Scotland 219 ไบต์จาก RALLY ตั้งฟิลด์ HUD ที่เฟรมลูป 65 แล้วจับก่อนและหลังวาดที่ CALL จริงทั้งสองช่วง กำหนดพื้นหลังลาย `c3 3c a5 5a` และ EAX ขาเข้าให้เท่ากัน ตัวทดสอบแรกพบ EAX ขาเข้าคลาดหนึ่งติ๊กในกรณีหนึ่ง พิกเซล พาเลต และสถานะหลังวาดเหมือนกัน ทั้งสองรูทีนกำหนด EAX ใหม่ก่อนใช้วาด [ซอร์สโพรบ](../tools/decomp/tests/road_hud_race_draw_probe.S) · [ชุดทดสอบ](../tools/decomp/tools/check_road_hud_race_draw_dosbox.py) · [รอบทดลอง](evidence/2026-12-08-road-hud-race-c/probe-attempts.json)

แต่ละไฟล์ `RACEHUD.OUT` มีสี่ระเบียนตามลำดับ ก่อนอันดับ หลังอันดับ ก่อนความเร็ว หลังความเร็ว แต่ละระเบียนมีหัว 120 ไบต์กับดัชนีสี 64,000 ไบต์ และต่อท้ายชุดด้วยพาเลต DAC 768 ไบต์ รวม 257,248 ไบต์ ใช้ดัชนีผลเปรียบเทียบสำหรับค้นออฟเซ็ตในไฟล์บีบอัด

แยกเฟรมขนาดจริงจาก AVI ด้วย FFmpeg เช่น เฟรมผลในรอบจบที่บันทึกไว้ใช้คำสั่งด้านล่าง เลือกเฟรมที่ข้อความผลยังอ่านได้หากเวลาเริ่มจับภาพในรอบใหม่ต่างออกไป

```sh
ffmpeg -i "$out/finish/capture/video0001.avi" -vf "select='eq(n,3325)'" -frames:v 1 "$out/scotland-finished.png"
```
