# ย้ายการวาดฉากหลังและพื้นถนนของ ROAD เป็น C

งานที่ 4 ของเช็กลิสต์วาดภาพย้ายการฉายภาพของถนน การประกอบฉากหลัง และการวาดพื้นผิวลงบัฟเฟอร์ RAM ของ `ROAD.EXE` เป็น C ตัวโหลดและตัวเตรียมข้อมูลสนามเดิมยังเป็นแหล่งข้อมูล MAP ผิวถนน และฉากหลัง RAW [เช็กลิสต์](ROAD_RENDER_C_PLAN.md) · [ดัชนีการวาด](2026-12-08-road-render-inventory.md)

## หลักฐานจาก LE

อ่าน ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra แบบ raw x86 และ GNU objdump พิกัดไฟล์ลบ `0xDE00` ได้ offset ใน LE ออบเจ็กต์ 1 [ชุดข้อมูล REA](evidence/2026-12-08-road-ground-render-c/rea-ground-render-bundle.json) · [คำสั่ง LE และผู้เรียก](evidence/2026-12-08-road-ground-render-c/ground-render-sites.asm)

| ส่วนที่ตรวจ | ออฟเซ็ตไฟล์ | Evidence ID |
| --- | --- | --- |
| เตรียมกล้องและสถานะฉากหลัง | `0x3DCC4` | `ev_0e863a19008978784246b695e6cb3566c0ace395514d28bbcb0b43478cab6b64` |
| ฉากหลัง เลือกพิกัดแนวตั้งและการวนแนวนอน | `0x3DE7C` | `ev_0f4c64dda2efff1ad4697080d8b9a341cea120369db87ad9d675586812c2e7d7` |
| ฉากหลัง เลื่อนตัวชี้ช่วงพิกเซลภายในแถว | `0x3DF6D` | `ev_b812e548c85f9acb7d5a4b744a977bde85bfcdaefa86d84628f03865fedb698f` |
| ฉากหลัง วาดช่วงโปร่งใสและทึบ | `0x3E06C`, `0x3E150` | `ev_c5fe23077b56f4dfea4c49142064e8ed487e31fbcd8781a91f7e39436506487b` · `ev_afdc374f2dd1161e57da557ee14e99fd8dda434fa21ab8b214b1e8f2d4b37f27` |
| ฉากหลัง เลื่อนไปแถวถัดไป | `0x3E250` | `ev_82a27bac1660c7ba3e7eb046814d94e538a10b4dfe781af997a5092b531b7fac` |
| ฉากหลัง รูปแบบข้อมูลช่วงพิกเซลที่สร้างตอนโหลด | `0x3E2AA` | `ev_566b2c3f7dc5d03d9b46e09b898e2cdd2bbcc939132849d75504bf26d6c26dbd` |
| ตารางระยะข้างของทางโค้ง | `0x3E8FC` | `ev_ad5eb7cc9dc319f05478f99461d9c0c4f8c68145d86a18145bff63e8c996b22c` |
| เดินแถว MAP และตั้งตารางฉายภาพ | `0x60FFF` | `ev_37e753e950412be6bda4ffce93d612aa460d6c3cfacfe3fd9e3755e623e2f8f1` |
| ฉายจุดใกล้และไกล | `0x610D4` | `ev_6da24deda7adb8ef1f3f657486782661588edc8f1c1f24e2c093aa4857fae885` |
| คำนวณความกว้างและจุดกึ่งกลาง | `0x611B2` | `ev_75c2b3ca2cff026ee3918fbb2ac3211ef19031ba5cf7302719fd0d15dfcb40b0` |
| แปลงความลึกเป็นแถวพื้นผิวและค่าสี | `0x61240` | `ev_19ff196e9d6f08e55b224fe225dfcae906ab7cc121729af1b768667f93b0c530` |
| วาดผิวซ้าย กลาง และขวาของถนน | `0x61344` | `ev_8ec22afedadec01060a14ef7ff2d2fac85ac0dd8d7a9a19787963fb51c5b6c33` |
| ตัดขอบและเลือกวาดพื้นผิวหรือวาดสีเรียบ | `0x61498`, `0x60FB9` | `ev_f98f2bf35a9231d67eeec2044ce458c193cccb37f7c22dcb96ac93713bd0b4eb` · `ev_df29d00c58d1e8ae02d185c49f5dc22de8aed2191dd5b66c95b7e4c5dc3ab9c2` |
| ลูปคำนวณพิกเซลและจุดคืนกลับ | `0x615C6`, `0x62102` | `ev_6e170fcef6f541ab52609ebedfc379f52069c8cd7c55d0799497417948369caa` · `ev_98bf7e1d06c7c4cb2d14a9efadebe1c40216d604367dcde07b04798a87b4f0a8` |
| จุดเรียกจากเฟรมแข่ง | `0x724BE` | `ev_a95f6ba9d04eb247ce4fe0710f441f88903f824f06fc307dec59a25b9bdc28db` |

## สัญญาของแต่ละช่วง

- **ฉายภาพถนน** ตั้ง word ผิวแรกเป็น `FFFFh` สำหรับ 199 แถวที่ `0x54F38` เดินจากตัวชี้แถว MAP `[0x684F2]` ทีละ 14 ไบต์และวนกลับต้นเมื่อถึงตัวจบ ช่วงแรกใช้ระยะ `64 - [0x30FCE]` ช่วงถัดไปใช้ 64 ความสูงใกล้และไกลจาก MAP เทียบกับกล้อง `0x30FF8` และความเอียง `0x53534` แล้วฉายลงจอด้วยสูตร `(height * 64) / distance` เก็บขอบล่าง signed word และระยะ capped word ที่ `0x54338` ขอบล่างของแต่ละคู่เท่ากับค่าต่ำกว่าระหว่างคู่ก่อนหน้ากับ y ไกลบวก 101
- **ระเบียนพื้นผิว 14 ไบต์** เมื่อพิกัด y ของปลายใกล้มากกว่าปลายไกล ให้เดินจากแถว `near_y + 100` ย้อนขึ้นตามจำนวนแถว เติมเฉพาะระเบียนที่ยังว่าง ระเบียนเก็บ word ผิวซ้าย กลาง ขวา แถวพื้นผิว ความกว้าง ขอบซ้าย signed และค่าสีเพิ่ม ความกว้างเริ่มจาก `51200 / near_distance` และเปลี่ยนด้วย fixed point 16 บิต ตัวอ่านทางโค้งอ่านตาราง word `0x31228` ที่เกมเตรียมจากมุมของสนาม ค่าสีเริ่มจาก `max(0, 3 + (depth - 64) / -160)` ตัวช่วยส่งตัวชี้ขอบภาพที่ `0x54318` ให้รูทีนวาดวัตถุอ่านต่อ
- **ฉากหลัง** คำนวณ y ของภาพซ้อนและภาพรองจากกล้องและความเอียงโดยใช้ตัวหาร 2368 และ 2048 ตามลำดับ อัปเดต x แบบมีเศษจากค่าการเลื่อน 32 บิตสองส่วน ภาพซ้อนแต่ละแถวมีหัว 20 ไบต์ ตามด้วยช่วงใสและทึบสลับกัน ความยาวอยู่ใน word สูงของหัวช่วง ส่วน word ต่ำเก็บความยาวช่วงก่อนหน้าสำหรับเลื่อนถอย ตัวจบช่วงใสเพิ่ม `0x3FFF` และวนกลับต้นแถว C เลื่อนตัวชี้ที่แถวเก็บไว้ตามตำแหน่งกล้อง และเลือกคัดลอกพิกเซลจากช่วงทึบหรือภาพรองที่วนแนวนอน วาดเฉพาะแถวที่ผิวแรกว่างหรือเป็นชนิด 24 ขึ้นไป
- **พื้นถนน** พื้นผิวแต่ละชนิดเริ่มที่ `[0x64546] + surface * 0x5000` และเลือกแถวจาก `texture_row * 640` ทำซ้ำผิวซ้ายและขวาจนสุดจอ วาดผิวกลางหนึ่งช่วง ผิว 24 ขึ้นไปแสดงฉากหลังแทน ตัดช่วงแต่ละช่วงเข้าขอบ `0–319` ทางพื้นผิวใช้ step `0x2800000 / width` และ carry แบบเดิมเพื่อเลือก texel ค่าเริ่มเศษคำนวณจากที่อยู่ของชุดคำสั่งเดิม `0x537C6 + 9 * (320 - clipped_width)` ตามวิธีที่ LE เข้าลูป ทางสีเรียบที่เลือกจาก `SETUP.CFG[63]` ใช้สีแรกของผิวบวกค่าสีของแถว

ปัญหาที่พบหลังผ่านเฟรมแรกเกิดจากกล้องเลื่อน x มากจนภาพรองเหลือความกว้างของช่วงวนเป็นค่าติดลบ รูทีน LE ใช้ signed compare ข้ามการคัดลอก dword แล้วคัดลอกเพียงจำนวนไบต์ในสองบิตล่าง C รุ่นแรกตีความค่านั้นเป็น unsigned ทำให้ข้อมูลหลุดช่วง รุ่นตรวจรับทำตามการคำนวณ signed และผล DOSBox ตรงกันอีกครั้ง [ซอร์สตารางและพื้นผิว](../tools/decomp/src/dos/road_ground_render.c) · [ซอร์สฉากหลัง](../tools/decomp/src/dos/road_sky.c) · [บันทึกการทดลอง](evidence/2026-12-08-road-ground-render-c/probe-attempts.json)

## บิลด์และแพตช์

บิลด์ต่อจาก HUD ข้อ 3 SHA-256 `1f7e0e943a75e2bb93ecac256b411244ef5dd43b47804cddcc9941e771d37e4c` ด้วย GCC i386 freestanding และ GNU Binutils ต่อ payload 2,937 ไบต์รวม padding 3 ที่ LE `0x19F129` บิลด์ใช้งาน SHA-256 `fd0f2b3fc6ffd57126b0ce8f9cd0671c0d9ca73a445ef33f4b959a0e021d52de` มี 416 หน้าและ fixup 4,613 จุด ตัวโพรบที่ใช้พื้นที่ข้ามฐานสแตกจึงให้ตัวต่อ LE เลื่อนฐานออบเจ็กต์สแตกจาก `0x1B0000` ไป `0x1C0000` ตามแนวเขต 64 KiB และตรวจขนาดสแตก ที่อยู่ code object กับรายการ fixup หลังต่อ [ตัวสร้าง](../tools/decomp/tools/build_road_ground_render.py) · [ตัวเชื่อม](../tools/decomp/src/dos/road_ground_render_abi.S) · [รายงานไบต์](evidence/2026-12-08-road-ground-render-c/release-patch.json) · [คำสั่ง C](evidence/2026-12-08-road-ground-render-c/ground-render-payload.asm)

| CALL ใน LE | ไบต์ก่อน → หลัง |
| --- | --- |
| `0x646CD` เตรียมระเบียน | `e82debfeff` → `e85aaa1300` |
| `0x646F5` วาดฉากหลัง | `e8cab7fcff` → `e84daa1300` |
| `0x64706` วาดพื้นผิวถนน | `e839eefeff` → `e857aa1300` |

## ผลตรวจรับใน DOSBox

- **11 คู่ตรงทุกไบต์** รวม 2,860,374 ไบต์ต่อบิลด์ ทั้งระเบียนถนน ตารางขอบ ดัชนีสีก่อนและหลังของฉากหลังและพื้นถนน และพาเลต DAC ทดสอบ Scotland 5 กรณีต่อโหมดกราฟิก 0 และ 1 ได้แก่ พร้อมออกตัว ทางโค้ง ทางโค้งแบบสีเรียบ พื้นผิวสะพาน 12–15 และการวนจากท้ายกลับต้น MAP กรณีสุดท้ายใช้สนาม `LEVEL03` ซึ่งผิว 24 และ 25 เผยฉากหลัง ทางโค้งแบบสีเรียบสร้างตารางแถวเดียวกับทางพื้นผิวและให้ดัชนีสีที่ต่างกันตามการตั้งค่า [โหมด 0](evidence/2026-12-08-road-ground-render-c/acceptance-0.json) · [โหมด 1](evidence/2026-12-08-road-ground-render-c/acceptance-1.json) · [LEVEL03](evidence/2026-12-08-road-ground-render-c/acceptance-level03.json) · [ข้อมูลจับบีบอัด](evidence/2026-12-08-road-ground-render-c/ground-render-captures.bin.gz) · [ดัชนีออฟเซ็ต](evidence/2026-12-08-road-ground-render-c/ground-render-capture-index.json) · [ไฟล์สนามและแฮช](evidence/2026-12-08-road-ground-render-c/assets.json)
- **ผ่านเรนเดอร์ทั้ง 4 โหมด** จับ 120 จุดจาก 8 รอบ DOSBox เฟรมลูป 64 โหมด 1 แสดงภาพใน RAM หลังวาดฉากหลัง หลังวัตถุรอบแรกแต่ก่อนถนน และหลังวาดถนน [รายงานเรนเดอร์](evidence/2026-12-08-road-ground-render-c/render-regression.json) · [ฉากหลัง](evidence/2026-12-08-road-ground-render-c/sky.png) · [ก่อนวาดถนน](evidence/2026-12-08-road-ground-render-c/first_sprites.png) · [หลังวาดถนน](evidence/2026-12-08-road-ground-render-c/road.png)
- **เปิด Scotland จากเมนูและส่งผลกลับได้** จบปกติส่งรถครบแปดคันไป `HISORT → GOV` ตอน `QUIT` กลับ `START` ทั้งสองทาง `ROAD.OUT` ตรงกับ `RALLY.OUT` 219 ไบต์ จับภาพจาก DOSBox ขนาด 320×200 ขณะพร้อมออกตัว ขับเข้าโค้ง และแสดงผล `YOU LOSE!` ก่อนส่งต่อ [ผลจบ](evidence/2026-12-08-road-ground-render-c/finish-report.json) · [ผล QUIT](evidence/2026-12-08-road-ground-render-c/quit-report.json) · [ภาพพร้อมออกตัว](evidence/2026-12-08-road-ground-render-c/scotland-ready.png) · [ภาพเข้าโค้ง](evidence/2026-12-08-road-ground-render-c/scotland-corner.png) · [ภาพก่อนส่งผล](evidence/2026-12-08-road-ground-render-c/scotland-finished.png) · [จุดจับใน AVI](evidence/2026-12-08-road-ground-render-c/scotland-frames.json)

วิดีโอรอบจบมีบางเฟรมที่ HUD ขาดบางแถวทั้งในบิลด์อ้างอิงและบิลด์ C ตัวตรวจเรนเดอร์จับบัฟเฟอร์ที่จุดหลังวาดเสร็จ ส่วนภาพผลเลือกเฟรมที่อ่านข้อมูลได้ครบ [ตัวอย่างบิลด์อ้างอิง](evidence/2026-12-08-road-ground-render-c/reference-partial-vga.png) · [ตัวอย่างบิลด์ C](evidence/2026-12-08-road-ground-render-c/candidate-partial-vga.png)

## ทำซ้ำ

ใช้ชุดเกม WAV, GCC, GNU Binutils, Python ที่มี Pillow และ DOSBox Staging รอบเปิดจากเมนูใช้งานผ่าน X11

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/render-ground-c/recheck

python3 -B tools/decomp/tools/build_road_ground_render.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_ground_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/ram" --mode 0
python3 -B tools/decomp/tools/check_road_ground_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/graphics-1" --mode 1
python3 -B tools/decomp/tools/check_road_ground_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/level03" --mode 1 --course 03 --case ready
python3 -B tools/decomp/tools/check_road_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/render" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

โพรบใช้ทางเรียกจริงที่เฟรม 1 กำหนด MAP แถวเริ่ม ระยะในแถว ความสูงและตำแหน่งข้างของกล้อง ความเอียง และการเลื่อนฉากหลังสำหรับกรณีที่กำหนดไว้ กรณีพร้อมออกตัวใช้ค่ากล้องจากเกมเอง ตั้งพื้นหลังลายเดียวกันก่อนวาดแต่ละช่วง แฟ้ม `GROUND.OUT` เริ่มจากหัวข้อมูล 64 ไบต์ ตารางแถว 2,786 ไบต์ และตารางขอบภาพขนาดตามฟิลด์ `edge_bytes` จากนั้นมีสี่คู่หัว 64 ไบต์กับดัชนีสี 64,000 ไบต์ และปิดท้ายพาเลต DAC 768 ไบต์ [โพรบ](../tools/decomp/tests/road_ground_render_probe.S) · [ตัวตรวจ DOSBox](../tools/decomp/tools/check_road_ground_render_dosbox.py)
