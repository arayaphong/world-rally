# ย้ายการรับค่าตั้งและอ่านไฟล์สนามของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, SETUP.CFG, ROOTS.DIR, LEVEL00, MAP, COD, POS, OBJ, Scotland, LE, DOSBox

บิลด์รวมเพิ่ม C สำหรับอ่านและนำค่าจาก `SETUP.CFG` ไปใช้ รับตัวเลือกสนามจาก RALLY และอ่านไฟล์ `MAP, COD, POS, OBJ` ลงบัฟเฟอร์เดิม ตัวแยกพาธจาก `ROOTS.DIR` ตัวประกอบชื่อไฟล์จากตัวเลือกสนาม และตัวประมวลผลระเบียนหลังอ่านเป็นรอยต่อ LE ของช่วงนี้ [แผน ROAD](ROAD_PHASE_1_3_9_PLAN.md) · [ผังการโหลดสนาม](2026-12-02-road-race-flow.md) · [ดัชนี LE](2026-12-06-road-le-functions.md)

## หลักฐานและรอยต่อ

ตรวจ ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 ฐาน 0 และ GNU objdump หักตำแหน่งเริ่มข้อมูล `0xDE00` จากพิกัดไฟล์เพื่อได้ LE ออบเจ็กต์ 1 [assembly](evidence/2026-12-07-road-track-input-c/track-input-sites.asm) · [หลักฐาน REA](evidence/2026-12-07-road-track-input-c/rea-track-input-bundle.json)

| จุดตรวจ | ตำแหน่งไฟล์ จำนวนไบต์ และ Evidence ID |
| --- | --- |
| ธงเวอร์ชันและทางรับตัวเลือกสนาม | `0x306BD` · 104 · `ev_d508d11935703976a81882027f1cf66f38f7d6d087eeb5d2fa67ff3483d047e9` |
| เปิดและนำค่าตั้งไปใช้ | `0x311BB` · 722 · `ev_a9b349a366dffaa598e51a5cabd9793c30f43e0e36435399916eb1666132585a` |
| เช็กสิทธิ์ DOS เปิดแบบอ่าน/เขียน | `0xE3CB` · 24 · `ev_ee91132aad4ae69b5aa8aef316512890cb13c8530cc23c92323993aba3a551fd` |
| อ่านตัวเลือกสนามจาก VGA | `0x671E6` · 66 · `ev_e96908516f4dc57486ad15d08108450fa80359542ddbd0b2138ff0fe725d2c09` |
| ขอบการประกอบชื่อและการเรียกตัวโหลด | `0x7237A` · 210 · `ev_4b6eb1cef50c05c7b4bc532c4f4f9b5049bf831f73c4bd6078cc804e43811fe7` |
| โหลดสี่ไฟล์และทางออกเมื่ออ่านผิด | `0x75CA8` · 280 · `ev_0521653a0a0df3a2ebed2993b929777f7ff9572ebce99f3177009525199deaa1` |
| จุดเลือกข้อความผิดพลาดของแต่ละไฟล์ | `0x75FA5` · 58 · `ev_4cbda019d2a545aaeae7d30dc4d34fa59b96f0678699646a7b78d9f2820d4816` |

ตัวอ่าน CFG อยู่หลังตัวแยก `ROOTS.DIR` ที่ `0x2336B` ใช้พาธที่ `0x22F3D` ผ่านการเช็กเปิดแบบอ่าน/เขียนของ DOS ที่ `0x5CB` ก่อนเปิดอ่านจริง ขอ 68 ไบต์ลงที่ `0x22EF9` แล้วปิดไฟล์ กรณีอ่านสั้นเก็บค่าเดิมในส่วนที่ DOS ยังไม่เขียน รูทีนเวอร์ชันเดิมที่ `0x228D2` ต้องเห็น `0Bh` และคืน DOS 1 พร้อม `bad setup version` เมื่อเวอร์ชันผิดหรือไม่มีข้อมูล CFG [พฤติกรรมของตัวช่วยไฟล์](2026-12-06-road-le-dos-helpers.md)

ตัวนำ CFG ไปใช้ทดสอบ carry จากการเปลี่ยนไดเรกทอรีที่ `0x23413` ก่อนเข้าฟังก์ชัน C ใช้ไบต์ 1–12 ของไฟล์อัปเดตอุปกรณ์ ช่องผสม และระดับเสียง เขียนระดับแต่ละช่องเมื่ออยู่ในช่วง 0–64 ตั้งอุปกรณ์เสียงเป็นศูนย์เมื่อไม่มีทั้งช่องเพลงและช่องเอฟเฟกต์ คัดคีย์จากไบต์ 13–18 ไป `0x52914` ถ้าตรวจพบ joystick ให้คัดคีย์จาก 21–32 ไป `0x21A20` อีกทางอัปเดตอุปกรณ์ควบคุมและค่าแกนจาก 20–28 กับ 33–44 ใช้ไบต์ 59–65 สำหรับฟิลด์กราฟิกและค่าตั้งเพิ่มเติม

C อ่าน magic ที่ `A000:FA00 + 0xD3` โดยคำนวณ data segment จาก `0xAFA00 − D LE[0x155]` ถ้าตรง `0x12345678` ใช้ตัวเลือกที่ `+0xC7` มิฉะนั้นใช้ `FFFFFEFFh` เก็บผลที่ `LE 0x593DA` และล้างธง QUIT `0x59E77` ตัวประกอบชื่อ LE `0x5A112` ใช้ผลนี้ก่อนเรียกตัวโหลด `0x67EA8` [บล็อก RALLY → ROAD](2026-12-06-road-c-entry.md)

| ลำดับไฟล์ | พาธใน LE | บัฟเฟอร์ใน LE | ขนาดสูงสุดที่ผ่าน | ทาง LE เมื่อเกิน |
| --- | --- | --- | ---: | --- |
| MAP | `0x68452` | `0x684FE` | `0x20CF` | `0x681AC` |
| COD | `0x68472` | `0x4A31E` | `0x11FF` | `0x681B3` |
| POS | `0x68462` | `0x4B51E` | `0x07CF` | `0x681BA` |
| OBJ | `0x68482` | `0x6A5CE` | `0x3800` | `0x681C1` |

C เรียกตัวช่วย LE สำหรับเปิด หาขนาด อ่าน และปิดตามลำดับเดิม ถ้า helper อ่านคืน carry ให้ไป `0x681A5` ถ้าเปิดไม่สำเร็จทั้งพาธเดิมและชื่อสำรอง helper แสดงข้อความแล้วคืน DOS 2 เมื่ออ่านครบให้ไป `0x67FC0` ซึ่งเริ่มหาระเบียนจบของ MAP และคำนวณจำนวนแถว

## บิลด์และผลทดสอบ

GCC i386 แบบ freestanding กับ GNU Binutils ต่อท้าย 975 ไบต์รวม padding 1 ไบต์ที่ `0x19D89B` รักษา 414 หน้าและ fixup 4,613 จุด บิลด์ใช้งาน SHA-256 `39829363dfeab4d1509de8791807ddc53818fef24f7f93e2b4190aa08aa99b11` [ซอร์ส C](../tools/decomp/src/dos/road_track_input.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_track_input_abi.S) · [บิลด์](../tools/decomp/tools/build_road_track_input.py) · [แพตช์](evidence/2026-12-07-road-track-input-c/release-patch.json)

| รอยต่อใน LE | ไบต์ก่อน → หลัง |
| --- | --- |
| `0x233C6` อ่าน CFG | `e800d2fdff` → `e9d1a41700` |
| `0x23413` เช็ก carry และนำค่าตั้งไปใช้ | `0f8271020000` → `e99ea4170090` |
| `0x228EB` รับสนาม | `e8f66a0300` → `e8e5af1700` |
| `0x67EE9` เริ่มอ่านสี่ไฟล์ | `e8cc82f9ff` → `e9025a1300` |

- **14 กรณีใน DOSBox ผ่านทั้ง C และ LE** จับผล CFG 164 ไบต์หลังผ่านเงื่อนไขเวอร์ชันที่ `0x228E6` และบัฟเฟอร์สนามก่อนแปรรูปที่ `0x67FC0` ข้อมูลจับดิบทั้งสองฝั่งตรงกัน 90,040 ไบต์ SHA-256 `af1b97054405d062a89885f27537f8a5c43d1623c1db37a905b5509750f64227` ตัวเลือก `FFFFFFFFh` โหลด LEVEL00 ตัวเลือก `FFFFFFFEh` โหลด LEVEL01 และ magic ผิดใช้ตัวเลือกสำรองซึ่งโหลด LEVEL10 ไฟล์ข้อมูลทั้งสี่ในแต่ละกรณีตรงกับไฟล์เกมบนดิสก์ [รายงาน C](evidence/2026-12-07-road-track-input-c/track-input-c-report.json) · [รายงาน LE](evidence/2026-12-07-road-track-input-c/track-input-le-report.json) · [แผนที่ข้อมูลจับดิบ](evidence/2026-12-07-road-track-input-c/snapshot-comparison.json) · [ข้อมูลจับดิบ](evidence/2026-12-07-road-track-input-c/snapshots.bin.gz)
- **ค่าตั้งและทางผิดพลาด** ตรวจค่าที่แก้แล้วและปิดเสียง บังคับธงตรวจพบ joystick ก่อนทางนำค่าไปใช้เพื่อตรวจแป้นที่คัดลอกและค่า gain นอกช่วง และตรวจ CFG สั้นที่ยังมีเวอร์ชันถูกต้อง CFG ผิดเวอร์ชัน ว่าง และหายได้ DOS 1 ส่วน MAP หายได้ DOS 2 กรณีขนาดเกินทั้งสี่ให้โพรบอ่านพิกัดเลือกข้อความที่ `0x681C8` แล้วคืนรหัส `0x4B/0x65/0x83/0xA3` เพื่อแยกแต่ละทาง รหัสสี่ค่านี้มาจากโพรบ ส่วนเกมจริงแสดงข้อความผ่านรูทีนเดิม [โพรบ](../tools/decomp/tests/road_track_input_probe.S) · [ชุดกรณี](../tools/decomp/tools/check_road_track_input_dosbox.py)
- **เปิดจากเมนูจริงถึง Scotland** บิลด์รวมให้เฟรม VGA พร้อมออกตัว 320×200 ตรงกับภาพอ้างอิงทุกพิกเซลที่เฟรม 2565 เวลา 36.598 วินาทีในการจับจากเมนูจริง จากสถานะใกล้เส้นชัยที่โพรบเตรียมไว้ รถจบครบ 8 คัน RALLY รับผล 219 ไบต์และเปิด `HISORT.EXE` ตามด้วย `GOV.EXE` เฟรมจบก่อนเปลี่ยนฉากคือ 3519 เวลา 50.210 วินาที [ภาพพร้อมออกตัว](evidence/2026-12-07-road-track-input-c/scotland-ready.png) · [ภาพจบ](evidence/2026-12-07-road-track-input-c/scotland-finished.png) · [พิกัดและแฮชเฟรม](evidence/2026-12-07-road-track-input-c/scotland-frames.json) · [ผลทดสอบจบ](evidence/2026-12-07-road-track-input-c/finish-report.json)
- **ออกกลางคัน** บิลด์ใช้งานออกจากสนามด้วย QUIT แล้วได้ transition 1 กลับ `START.EXE` RALLY ได้บล็อก 219 ไบต์ตรงกับ ROAD [ผลทดสอบ QUIT](evidence/2026-12-07-road-track-input-c/quit-report.json)

## ทำซ้ำ

ใช้ชุดเกม WAV, Python 3, GCC i386, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` ใช้ X11 ส่งปุ่มในรอบผ่านเมนู ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/track-input-c/recheck

python3 -B tools/decomp/tools/build_road_track_input.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_track_input_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-c" --implementation c
python3 -B tools/decomp/tools/check_road_track_input_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-le" --implementation le
for snapshot in "$out/exact-c"/*/{CONFIG,TRACK}.OUT
do
  test -f "$snapshot" || continue
  cmp "$snapshot" "$out/exact-le/${snapshot#"$out/exact-c/"}" || exit 1
done
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือรายงานผ่าน 14 กรณีทั้งสองฝั่ง `cmp` คืนศูนย์ และรอบผ่านเมนูสามารถจบปกติหรือ QUIT ตามสคริปต์ ชุดทดสอบแผนที่บันทึกบัฟเฟอร์ที่อ่านครบก่อนสร้างตารางสนาม และตรวจขนาดเกินที่ทางกระโดดไปแสดงข้อผิดพลาด
