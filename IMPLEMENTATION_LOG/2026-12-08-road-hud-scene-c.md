# ย้ายแผนที่ย่อและข้อความในฉากของ ROAD เป็น C

งานที่ 3 ของเช็กลิสต์วาดภาพย้าย `0x4A20D` และ `0x4A0C2` ไปเป็น C โค้ด C เลือกปลายทาง เรียกตัววาดเส้นทางจากไฟล์สนาม วางจุดรถทั้งแปดคัน วาดข้อความตามคิว และเลื่อนตัวชี้คิวกลับไปยังจุดเริ่ม [เช็กลิสต์](ROAD_RENDER_C_PLAN.md) · [ดัชนีการวาด](2026-12-08-road-render-inventory.md) · [งาน HUD ก่อนหน้า](2026-12-08-road-hud-race-c.md)

## หลักฐานจาก LE

ใช้ ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` อ่านด้วย REA/Ghidra แบบ raw x86 และ GNU objdump ออฟเซ็ตในไฟล์รอบนี้ลบ `0xDE00` เพื่อเทียบกับ LE ออบเจ็กต์ 1 หลักฐาน REA เป็นการอ่านแบบสถิต ส่วนผลการทำงานบันทึกแยกจาก DOSBox [ชุดข้อมูล REA](evidence/2026-12-08-road-hud-scene-c/rea-hud-scene-bundle.json) · [คำสั่ง LE](evidence/2026-12-08-road-hud-scene-c/hud-scene-sites.asm)

| ส่วนที่ตรวจ | ออฟเซ็ตไฟล์ | Evidence ID |
| --- | --- | --- |
| เลือกฟอนต์ วาด และล้างคิวข้อความ | `0x57EC2` | `ev_075314399340c5f9b127378a2b93966246061f1b0934a450f5d013e08b5e6e82` |
| ตัวชี้ท้ายคิวและช่องเก็บตัวชี้ | `0x57F89` | `ev_f58442af1760b235b4c48e507c11e4a934b49fe24320c5c9896b1ec234a5ce5a` |
| วาดเส้นทางและจุดรถ | `0x5800D` | `ev_b2294e7761c5fe9b7f5f5ee7cab7b04f2c697e21fedfa87663904a2014eb170d` |
| รหัส glyph ของจุดรถและต้นบัฟเฟอร์ COD | `0x5810A` | `ev_b24b9b47ab22b7aa12250803d2671638a6e2cbd7a6c35ec6bdeb4f504fe607c3` |
| ผู้เรียกทั้งสองช่วงต่อจากเลขรอบ | `0x57CC1` | `ev_dfe8c0f124ab2ac57dc76a59f6c1ab47a1a3eaa89572d02eaa4469178b7e7568` |
| ทางส่งภาพโหมด RAM และ CALL แผนที่สำรอง | `0x5760B` | `ev_572ef8f00fc64a8792894bafaf16736eafdbfcb856c138ad9f27d7c2201990c2` |
| ทางส่งภาพโหมด VGA | `0x56711` | `ev_3f9cc3fc868f4d433b5a680379cea528778b6fa86478ac8d36cccd15b814cf93` |
| เพิ่มข้อความ Final Lap และ Waiting | `0x57528` | `ev_b06b3f53577e61928eb435a9f539b1d6bcbb26a9139025d107093c8e9c25d426` |
| เพิ่มข้อความตัวเลขจากตัวนับในระเบียนรถ | `0x60E07` | `ev_ed79f4235d8a82188c5ffec18bf876866a2edf8a9af2de1a829eb7e7fa380bd0` |
| เพิ่มไอคอนไฟนับถอยหลังสี่แบบ | `0x679FB` | `ev_5eeff63d1b219a65166f7fa711b144076c4a1cfd9a821929c6648a9ee0a65be7` |
| เพิ่มผลชนะ โพเดียม และแพ้ | `0x67E1E` | `ev_7706dfe608950f9337a7ed25c507339e81a954367292f985c32bf21528a69cb8` |

## รอยต่อและพฤติกรรม

- **เส้นทางบนแผนที่** อ่าน word ผ่านตัวชี้ `[0x684D8]` คูณ 4 เก็บที่ `0x4A0B8` และคืนผ่าน EDX ปลายทางเริ่มที่ `(224,60)` จากบัฟเฟอร์ `[0x665]` ที่มี pitch 320 ไบต์ โหมด RAM เลื่อนปลายทางวาดจริงลง 2 แถว ส่วน VGA ใช้พิกัดนี้ตรง ๆ ไฟล์ `COD` ที่โหลดลง `0x4A31E` เริ่มด้วย dword offset ข้อมูลสีและ dword offset โค้ด ทั้งคู่เทียบกับ `0x4A326` ตัวเชื่อม i386 ให้โค้ดจากไฟล์วาดด้วย ESI เป็นข้อมูลสี EDI เป็นปลายทาง และ EDX เป็นระยะข้ามแถว 224 ไบต์ หรือ `320 - 96` [ส่วนต้นคำสั่ง COD ของ Scotland](evidence/2026-12-08-road-hud-scene-c/scotland-cod-outline.asm)
- **จุดรถ** อ่านระยะ signed dword ที่ `+0x24` ของระเบียนรถทั้งแปด เริ่ม `0x4F698` ระเบียนละ `0x148` ไบต์ หาร 64 แบบตัดเศษเข้าหาศูนย์ แล้วคูณ 2 เพื่ออ่านคู่ byte `x,y` จาก `POS` ที่ `0x4B51E` วาด glyph ที่ `(x-2,y-2)` เทียบกับจุดเริ่มแผนที่ ฟอนต์ `0x14628` กว้าง 8 variant `0x63` รหัสคู่แข่งใช้ตามช่องเริ่มที่ `0x4A30E` รถที่มีบิต 0 ใน flags ที่ `+0xCC` ใช้ glyph `0x4A30C` หลังวนครบทุกช่อง เกมเก็บตำแหน่งของรถที่มีบิตนี้ตัวสุดท้ายไว้ใน EBP
- **คิวข้อความ** อ่านจำนวนจากผลต่างระหว่าง dword ตัวชี้ท้ายคิว `0x4A189` กับช่องแรก `0x4A18D` หาร 4 แต่ละช่องเป็นตัวชี้ไปยังระเบียนที่มี word รูปแบบ x และ y แล้วตามด้วยไบต์ข้อความที่ตัววาดของเกมอ่านจนจบ รูปแบบ 0 ใช้ฟอนต์ `0x174BC` กว้าง 16 variant `0x2B` รูปแบบ 1 ใช้ `0x14628` กว้าง 8 variant `0x63` รูปแบบ 2 ใช้ `0x1B938` กว้าง 32 variant `0x16` รูปแบบอื่นคงฟอนต์ปัจจุบันเหมือน LE วาดจากช่องแรกไปช่องท้ายแล้วตั้งตัวชี้ท้ายกลับมาช่องแรก คิวว่างคงฟอนต์และพิกเซล

CALL ที่ `0x49EC7` และ `0x49ECC` อยู่ต่อจากตัววาดเลขรอบ จึงเข้าถึงได้ทั้งโหมด RAM และ VGA บิลด์เปลี่ยน CALL แผนที่สำรองที่ `0x4982F` ด้วย ในทางส่งภาพ WAV ที่อ่านไว้ เงื่อนไขเฟรม 0 ไปยัง RET และเฟรมอื่นกระโดดข้าม CALL นี้ จึงใช้ CALL หลังเลขรอบเป็นจุดตรวจ runtime [ซอร์ส C](../tools/decomp/src/dos/road_hud_scene.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_hud_scene_abi.S)

ตรวจหัวไฟล์ COD/POS ทั้ง 16 คู่จากชุดเกม พบรูปแบบ offset เดียวกัน คำสั่งคัดลอกจากโค้ด COD ใช้ ESI, EDI, EDX ตามรอยต่อที่ระบุ สิบสนามใช้ `inc edi` เพิ่มจากกลุ่มคำสั่งที่เห็นใน Scotland ผลตรวจพิกเซลใน DOSBox ของงานนี้ใช้ Scotland [รายการไฟล์และแฮช](evidence/2026-12-08-road-hud-scene-c/minimap-assets.json)

## บิลด์ MZ+LE

ต่อจากบิลด์ HUD อันดับและความเร็ว SHA-256 `5c90ad4d22436d97a7fa4d658452486759b5345576d93a8958c131c8559ebad7` ใช้ GCC i386 แบบ freestanding และ GNU Binutils ต่อ payload 642 ไบต์รวม padding 1 ที่ LE `0x19EEA7` เป็น 416 หน้า คง fixup เดิม 4,613 จุด บิลด์ผลลัพธ์ SHA-256 `1f7e0e943a75e2bb93ecac256b411244ef5dd43b47804cddcc9941e771d37e4c` ตัววาดข้อความและ ABI ของโค้ดคัดพิกเซลใช้ตัวเชื่อมจากบิลด์ HUD ก่อนหน้า [ตัวสร้าง](../tools/decomp/tools/build_road_hud_scene.py) · [รายงานการแพตช์](evidence/2026-12-08-road-hud-scene-c/release-patch.json) · [คำสั่งจากบิลด์ C](evidence/2026-12-08-road-hud-scene-c/hud-scene-payload.asm)

| CALL ใน LE | ไบต์เดิม → ไบต์บิลด์ C |
| --- | --- |
| `0x49EC7` แผนที่ต่อจากเลขรอบ | `e841030000` → `e8dc4f1500` |
| `0x4982F` แผนที่ทางสำรอง | `e8d9090000` → `e874561500` |
| `0x49ECC` ข้อความและไอคอน | `e8f1010000` → `e8f24f1500` |

## ผลตรวจรับใน DOSBox

- **พิกเซล พาเลต และสถานะตรงกัน 26 คู่** เทียบกับรูทีน LE ที่ใช้ในบิลด์ข้อ 2 จำนวน 13 กรณีต่อทาง RAM และ VGA รวมข้อมูลจับ 6,689,280 ไบต์ต่อบิลด์ เปลี่ยนระยะรถทั้งแปดคันแล้วพิกเซลเปลี่ยนเฉพาะบริเวณจุดเดิมและจุดใหม่ เมื่อจุดทั้งแปดคันซ้อนกัน จุดผู้เล่นอยู่บนสุด ค่าเศษระยะและค่า `-1` ถูกตัดเศษตาม LE [รายงานตรวจรับ](evidence/2026-12-08-road-hud-scene-c/hud-scene-report.json) · [ข้อมูลจับบีบอัด](evidence/2026-12-08-road-hud-scene-c/hud-scene-captures.bin.gz) · [ดัชนีข้อมูลจับ](evidence/2026-12-08-road-hud-scene-c/hud-scene-capture-index.json)
- **ข้อความตรงตามคิว** ครอบคลุมคิวว่าง ไฟนับถอยหลังสี่แบบ `Final Lap` กับข้อความรอจบ ผลชนะ โพเดียม และแพ้ สลับลำดับข้อความผลที่ทับกันแล้วพิกเซลเปลี่ยนตามลำดับ คิวเลื่อนกลับมาช่องแรกหลังวาดทุกกรณี
- **บิลด์รวมผ่านกราฟิกครบ 4 โหมด** เก็บ 120 จุดจาก 8 รอบ DOSBox เปิด Scotland จากเมนูและจับเฟรม 320×200 ขณะรอออกตัว ไฟเขียว ระหว่างขับ และผล `YOU LOSE!` ที่รอบ `4/4` ก่อนส่งต่อ จบปกติส่งผลรถครบแปดคันและไป `HISORT → GOV` ส่วน QUIT กลับ `START` ทั้งสองรอบ `ROAD.OUT` ตรงกับ `RALLY.OUT` 219 ไบต์ [รายงานเรนเดอร์](evidence/2026-12-08-road-hud-scene-c/render-regression.json) · [ผลจบ](evidence/2026-12-08-road-hud-scene-c/finish-report.json) · [ผล QUIT](evidence/2026-12-08-road-hud-scene-c/quit-report.json)

รอบทดสอบเบื้องต้นหนึ่งรอบ บิลด์อ้างอิงโหมด VGA จบด้วยรหัส DOS 32 และข้อความอ่านหน่วยความจำผิดก่อนถึงโพรบ กรณีเดียวกันในชุดทดสอบเต็มรอบถัดไปผ่านและให้ข้อมูลตรงกับ C สาเหตุของเหตุการณ์ครั้งแรกยังระบุไม่ได้ [บันทึกรอบทดลอง](evidence/2026-12-08-road-hud-scene-c/probe-attempts.json)

## ทำซ้ำ

ใช้ชุดเกม WAV, GCC, GNU Binutils, Python ที่มี Pillow และ DOSBox Staging รอบจากเมนูใช้งานผ่าน X11

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/render-scene-c/recheck

python3 -B tools/decomp/tools/build_road_hud_scene.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_hud_scene_dosbox.py "$game" "$dosbox" "$handoff" "$out/acceptance"
python3 -B tools/decomp/tools/check_road_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/render" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

โพรบใช้บล็อก Scotland 219 ไบต์จาก RALLY เมื่อถึงเฟรมลูป 65 กำหนดระยะรถและรายการคิว แล้วตั้งพื้นหลังลาย `c3 3c a5 5a` ชุดเดียวกันก่อนแผนที่และก่อนวาดคิว เก็บพิกเซลและสถานะจากรูทีนจริงทั้งสองช่วง ฟิกซ์เจอร์ใช้ไฟล์ `LEVEL00.COD` SHA-256 `ace53f6915194ef335aa5adc621d4f085976f8f31d58856b9f83e4193fbd59ab` และ `LEVEL00.POS` SHA-256 `3d3da373750a63b085ceadf3f1e26a60ce9c7a2c66226b7ba1c033cebb4548da` สำหรับตรวจตำแหน่งจากข้อมูลสนาม [โพรบ](../tools/decomp/tests/road_hud_scene_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_road_hud_scene_dosbox.py)

ไฟล์ `SCENEHUD.OUT` มีสี่ระเบียนตามลำดับ ก่อนแผนที่ หลังแผนที่ ก่อนข้อความ หลังข้อความ แต่ละระเบียนมีหัว 128 ไบต์กับดัชนีสี 64,000 ไบต์ ตามด้วย DAC 768 ไบต์ต่อไฟล์ รวม 257,280 ไบต์ อ่านลำดับฟิลด์จาก `FIELDS` ในตัวตรวจ

เฟรมพร้อมออกตัวอยู่ที่หมายเลข 2566 ไฟเขียวที่ 2772 และภาพขณะขับที่ 3340 ใน AVI รอบ QUIT ส่วนภาพผลอยู่ที่เฟรม 3325 ใน AVI รอบจบ เวลาเริ่มจับภาพอาจต่างกันเมื่อรันใหม่ ให้เลือกเฟรมที่เห็นเหตุการณ์เดียวกัน [ภาพพร้อมออกตัว](evidence/2026-12-08-road-hud-scene-c/scotland-ready.png) · [ภาพไฟเขียว](evidence/2026-12-08-road-hud-scene-c/scotland-countdown-green.png) · [ภาพขณะขับ](evidence/2026-12-08-road-hud-scene-c/scotland-driving.png) · [ภาพผล](evidence/2026-12-08-road-hud-scene-c/scotland-finished.png) · [พิกัดภาพและแฮช](evidence/2026-12-08-road-hud-scene-c/scotland-frames.json)
