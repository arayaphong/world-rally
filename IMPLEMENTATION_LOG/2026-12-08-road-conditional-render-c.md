# ย้ายการวาดเงา ภาพชน และฝุ่นประกอบรถผู้เล่นของ ROAD เป็น C

งานที่ 6 ของเช็กลิสต์วาดภาพเฟส 1.3.9 เปลี่ยน CALL สามจุดในลูปฉากของ `ROAD.EXE` ให้ใช้ C เลือกเงา เอฟเฟกต์ชน และฝุ่นประกอบรถผู้เล่น เขียนพิกเซลลงเฟรม RAM 320×200 ก่อนส่งขึ้น VGA [เช็กลิสต์](ROAD_RENDER_C_PLAN.md) · [ดัชนีทางวาด](2026-12-08-road-render-inventory.md) · [ซอร์ส C](../tools/decomp/src/dos/road_conditional_render.c)

## หลักฐาน LE และรอยต่อ

ตัวอ้างอิงสำหรับอ่านคำสั่งคือ `ROAD.EXE` รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` เปิดเป็น raw x86 ใน REA/Ghidra และอ่านคำสั่งด้วย GNU objdump ออฟเซ็ตไฟล์รุ่นนี้ลบ `0xDE00` เป็นพิกัด LE ออบเจ็กต์ 1 ค้น `E8 rel32` ทั้งออบเจ็กต์แล้วพบทางเรียกตรงเพียงจุดละหนึ่งตำแหน่งสำหรับปลายทางทั้งสาม ผลค้นนี้ครอบคลุม CALL ตรง [คำสั่งและทางโหลดไฟล์](evidence/2026-12-08-road-conditional-render-c/conditional-render-sites.asm) · [บันทึก REA](evidence/2026-12-08-road-conditional-render-c/rea-bundle.json)

| จุดที่อ่าน | ออฟเซ็ตไฟล์ | Evidence ID |
| --- | --- | --- |
| เงาตามตัวนับ | `0x53890` | `ev_074ba6d64ace62a1d1af75e2bb05a10b5f11f198b394c6f5764f29f5ee72411f` |
| เอฟเฟกต์ชน | `0x72548` | `ev_d4a2b4bf38e5a55083fb8496fe22a84e17bceeffebf6ea693dc64f1371930623` |
| ฝุ่นประกอบรถผู้เล่น | `0x32007` | `ev_fcac2619ab9ed842cb436a293d81c20ea51da1f6e96ddb0bcc025e8c49c32f68` |
| จุดเรียกจากลูปฉาก | `0x72500` | `ev_ea5743af65a84be5e31c88a1e4475c1bdcd8180a9a99ca2c5c6dc1f211031b8d` |

| CALL ใน LE | ปลายทางเดิม → จุดเข้า C | ไบต์เดิม → ไบต์ใหม่ |
| --- | --- | --- |
| `0x6470B` | `0x45A90` → `0x1A01E8` | `E8 80 13 FE FF` → `E8 D8 BA 13 00` |
| `0x6471C` | `0x64748` → `0x1A0200` | `E8 27 00 00 00` → `E8 DF BA 13 00` |
| `0x64721` | `0x24207` → `0x1A0218` | `E8 E1 FA FB FF` → `E8 F2 BA 13 00` |

ต่อโค้ด 821 ไบต์รวม padding ในเพจท้ายของ LE ออบเจ็กต์ 1 บนบิลด์ข้อ 5 SHA-256 `20749f0fa5d003abc5f7b61a690cf7526e50fd13544ce2962b5efc6951e58245` ทางเข้าหาฐานออบเจ็กต์จาก return address ของ `CALL` ภายในและส่งให้ C ตัวเชื่อมเรียกโค้ดในไฟล์ COD ด้วย `ESI` ชี้ข้อมูลพิกเซล `EDI` ชี้ปลายทาง และ `EDX` เป็นระยะจากท้ายแถวไปต้นแถวถัดไป บิลด์ข้อ 6 SHA-256 `c7e7695f97533b85cf5082ec89df9f5af3e2bf4cee06532621b7c67816ab8b6d` [แพตช์และพิกัดซอร์ส](evidence/2026-12-08-road-conditional-render-c/patch.json) · [ตัวเชื่อม](../tools/decomp/src/dos/road_conditional_render_abi.S)

## ข้อมูลที่ C อ่านและเขียน

- **เงา** `W 0x45BBD` ค่า `FFFFh` ปิดการวาด ถ้าเปิดให้เพิ่มตัวนับ `W 0x45BBF` แบบ signed 16 บิตและวนเป็นศูนย์เมื่อเกินคาบ วาดเมื่อผลเท่ากับศูนย์ กลับเครื่องหมายค่าขยับแนวนอน `W 0x45BB3` และนำ offset signed สองไบต์ของเฟรม `W 0x45BB5` จาก `0x45BC5` ไปบวกพิกัด จุดเริ่ม y คือ `camera_y + 108 - height - shadow_y + frame_y` และ x คือ `164 - width/2 + shadow_x + x_phase + frame_x` ทุกแถวอ่านคู่ word ตำแหน่งเริ่มกับจำนวนพิกเซลจาก `SHADOWS.DAT` ที่ `D 0x64552` เริ่มที่ `frame × height × 4` เติมดัชนี `0x3F` ในเฟรม RAM ที่ `D 0x665` เมื่อ y เริ่มในช่วง 0–198 และตัดให้จบที่แถว 198 เขียน `FFFFh` ที่คาบทั้งเมื่อวาดและเมื่อข้ามเพราะ y พ้นจอหลังตัวนับครบ
- **ภาพชน** `D 0x64814` ค่า `FFFFFFFFh` ปิดการวาด จำกัด x จาก `D 0x64818` ไว้ที่ −160 ถึง 160 และ y จาก `D 0x6481C + 87` ไว้ที่ 2 ถึง 199 ปลายทางคือ `buffer + 320*y + x + 148` คู่ DWORD ของเฟรมอยู่ที่ `8 × frame` ใน `IMPACT1.COD` ตัวชี้ข้อมูลกับตัวชี้โค้ดเป็น offset จากจุดหลังหัว 32 ไบต์ ส่งระยะข้ามแถว 296 ให้ตัววาด เมื่อเรียกตัววาดแล้วจึงบวก `D 0x14200` เข้า `D 0x64810` ถ้าผลแบบ signed ถึง 4 ให้ล้างตัวนับ เพิ่มเฟรม และปิดหลังเฟรม 3 [จุดเข้าโค้ดทั้งสี่เฟรม](2026-12-06-road-drive-call-map.md#ปลายทางผ่านตาราง)
- **ฝุ่นประกอบรถผู้เล่น** `D 0x24334` เลือกชนิด `W 0x2433E` เลือกเฟรม และ `W 0x24340` เลือกด้าน ชนิดหรือเฟรมที่มีค่า −1 ปิดการวาด เช่นเดียวกับ x นอกช่วง −160 ถึง 160 ตาราง offset ที่ `0x24342` ใช้ `216 × kind + 8 × frame + 4 × side` อ่าน x/y signed แล้วบวกพิกัดรถ `0x241FD/0x24201` และ y ของท่ารถ `W 0x2433C` ได้ตำแหน่ง `320 × (y + pose_y + dy + 93) + x + dx + 72` ข้ามเมื่อถึง offset 59,200 เลือกคู่ DWORD ที่ `16 × (frame % 9) + (side ? 8 : 0)` จากไฟล์ที่โหลดไว้ในตาราง `0x64556` บวกฐานหลังหัว 144 ไบต์ และส่ง `320 - width[kind]` จากตาราง `0x24310` หลักฐานทางโหลดเชื่อมสามชนิดแรกกับ `DUST.COD`, `DUST2.COD` และ `DUST3.COD` จึงระบุหน้าที่ของภาพประกอบนี้ว่าเป็นฝุ่น [คำสั่งโหลดและชื่อไฟล์](evidence/2026-12-08-road-conditional-render-c/conditional-render-sites.asm)

## ผลตรวจใน DOSBox

ตรงกันครบ **40 คู่ LE/C** จาก 20 กรณีในกราฟิกโหมด 0 และ 1 เปรียบเทียบไบต์สถานะ ดัชนีพิกเซลทั้งเฟรมก่อนและหลัง และพาเลต โพรบตั้งตัวนับ รหัสเฟรม และพิกัดเพื่อให้เข้าทั้งทางวาดและทางข้าม เคสเอฟเฟกต์จึงวัดการวาดจากสถานะที่กำหนดในฉากแข่งจริง [โหมด 0](evidence/2026-12-08-road-conditional-render-c/graphics-0.json) · [โหมด 1](evidence/2026-12-08-road-conditional-render-c/graphics-1.json)

| จุดตรวจ | สิ่งที่ยืนยัน |
| --- | --- |
| เงา | ปิดเงา รอตัวนับ วาด 1,707 พิกเซล ตัดท้ายที่แถว 198 เหลือ 8 พิกเซล และข้ามเมื่อเริ่มเหนือจอ ค่าเขียนทุกพิกเซลที่เปลี่ยนคือ `0x3F` [ก่อน](evidence/2026-12-08-road-conditional-render-c/shadow-before.png) · [หลัง](evidence/2026-12-08-road-conditional-render-c/shadow-after.png) |
| ภาพชน | วาดครบเฟรม 0–3 เฟรม 0 สะสม 2 ติ๊ก เฟรม 1–2 เลื่อนไปเฟรมถัดไป เฟรม 3 วาด 205 พิกเซลแล้วปิดเอฟเฟกต์ ทดสอบข้ามจากรหัสปิดและพิกัด x/y นอกจอ [ก่อน](evidence/2026-12-08-road-conditional-render-c/impact-before.png) · [หลัง](evidence/2026-12-08-road-conditional-render-c/impact-after.png) |
| ฝุ่น | ตรวจชนิด `DUST`, `DUST2`, `DUST3` ทั้งสองด้านและเฟรม 10 ที่เลือกภาพในวงรอบ ถ้าชนิดหรือเฟรมปิดหรือพิกัดหลุดขอบ เฟรมคงเดิม [ก่อน](evidence/2026-12-08-road-conditional-render-c/dust-before.png) · [หลัง](evidence/2026-12-08-road-conditional-render-c/dust-after.png) |

รอบแรกตั้งค่าคาดหมายว่าเงาต่อถึงแถว 111 เพราะมีระเบียน 32 แถว ผลจริงของทั้ง LE และ C จบที่แถว 103 แปดระเบียนท้ายใน `SHADOWS.DAT` ยาวศูนย์ แก้ค่าคาดหมายแล้วรันใหม่ครบสองโหมด เก็บตัวอย่างข้อมูลดิบของทางวาดและทางข้ามอย่างละหนึ่งกรณีต่อรูทีนจากโหมด 1 [ผลรอบแรก](evidence/2026-12-08-road-conditional-render-c/probe-attempts.json) · [ข้อมูลจับดิบ](evidence/2026-12-08-road-conditional-render-c/mode-1-captures.tar.gz) · [ดัชนีแฮชข้อมูลจับและทรัพยากร](evidence/2026-12-08-road-conditional-render-c/capture-index.json)

ทดสอบบิลด์รวมโดยเดินฉากปกติที่เฟรม 64 และ 292 ครบสี่โหมด เท่ากับบิลด์ข้อ 5 ทั้ง 120 จุดและพาเลตทั้ง 8 ชุด จากเมนูถึงผลแข่ง Scotland ผู้เล่นจบอันดับ 8 และเกมส่งผลครบแปดคันไป `HISORT → GOV` ส่วนการเลือก `QUIT` กลับ `START` ทั้งสองทาง `ROAD.OUT` และ `RALLY.OUT` ตรงกันครบ 219 ไบต์ [ผลวาดรวม](evidence/2026-12-08-road-conditional-render-c/render-regression.json) · [ผลเทียบภาพ](evidence/2026-12-08-road-conditional-render-c/render-comparison.json) · [จบการแข่งขัน](evidence/2026-12-08-road-conditional-render-c/finish-report.json) · [QUIT](evidence/2026-12-08-road-conditional-render-c/quit-report.json) · [แฮชเฟรมและบล็อกผล](evidence/2026-12-08-road-conditional-render-c/scotland-frames.json)

## ทำซ้ำ

ใช้ชุดเกม WAV, GCC, GNU Binutils, Python 3 ที่มี Pillow และ DOSBox Staging ตัวทดสอบตั้งไบต์โหมดกราฟิกที่ `SETUP.CFG[59]` และส่งบล็อก Scotland 219 ไบต์จาก RALLY ผ่าน VGA ให้ ROAD โพรบแก้สถานะเฉพาะรูทีนเป้าหมายเมื่อถึงเฟรม 64 ทางเข้าจริง แล้วเก็บ `COND.OUT` ก่อนและหลัง CALL ไฟล์ประกอบด้วยระเบียนละ 64,020 ไบต์สองระเบียน หัวระเบียนมี DWORD เลขเฟรม โหมด และสถานะ 3 ค่า ตามด้วยพิกเซลดัชนี 64,000 ไบต์ ท้ายไฟล์มีพาเลต DAC 768 ไบต์ เลือกทาง LE โดยคืน CALL ทั้งสามจุดในสำเนาของบิลด์เดียวกัน จึงใช้ส่วนขับ ฉาก และทรัพยากรชุดเดียวกับทาง C [สคริปต์บิลด์](../tools/decomp/tools/build_road_conditional_render.py) · [โพรบ](../tools/decomp/tests/road_conditional_render_probe.S) · [ตัวตรวจรับ](../tools/decomp/tools/check_road_conditional_render_dosbox.py)

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/render-conditional-c/recheck

python3 -B tools/decomp/tools/build_road_conditional_render.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_conditional_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/graphics-0" --mode 0 --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_conditional_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/graphics-1" --mode 1 --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/render" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

รอบจบและ QUIT ใช้ DOSBox ผ่าน X11 โพรบจบการแข่งขันตั้งรถใกล้เส้นในรอบสุดท้าย จากนั้นให้เกมอัปเดตผ่านเส้นและเขียนผลเอง ภาพ VGA ในผลจบและผล QUIT มาจาก `capture/video0001.avi` เฟรม 3500 ขนาด 320×200 เวลาเริ่มจับของรอบใหม่อาจต่างกัน ให้ใช้เหตุการณ์บนหน้าจอระบุจุดเดิม [ภาพผลการแข่งขันก่อนส่งต่อ](evidence/2026-12-08-road-conditional-render-c/scotland-finished.png) · [ภาพ QUIT ก่อนกลับเมนู](evidence/2026-12-08-road-conditional-render-c/scotland-quit.png)
