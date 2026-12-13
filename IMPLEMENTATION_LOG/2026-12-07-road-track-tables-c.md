# ย้ายการสร้างตารางสนาม MAP และ OBJ ของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, track tables, MAP, OBJ, Scotland, scenery, LE, DOSBox

บิลด์รวมย้ายช่วงเริ่มตาราง MAP และรายการวัตถุห้าช่วงเป็น C ใช้ข้อมูลที่ตัวอ่านไฟล์สนามส่งเข้าบัฟเฟอร์แล้ว ได้จำนวนแถว ตัวชี้กลุ่มวัตถุ และรายการสำหรับส่วนตรวจชน ลูปวัตถุเคลื่อนที่ และตัวอัปเดตวัตถุพิเศษ [แผน ROAD](ROAD_PHASE_1_3_9_PLAN.md) · [งานอ่านไฟล์สนาม](2026-12-07-road-track-input-c.md) · [สัญญาลูปขับ](ROAD_SCOTLAND_C_CONTRACTS_PLAN.md)

## หลักฐานและรอยต่อ

ตรวจ ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 ฐาน 0 และ GNU objdump ใช้ตำแหน่งไฟล์ลบ `0xDE00` เป็นพิกัด LE ออบเจ็กต์ 1 คำสั่งหลังอ่านสี่ไฟล์ใน `0x67EA8` และลำดับที่ลูปตั้งฉาก `0x645F6` ถึง `0x6460A` แสดงตำแหน่งที่เริ่มอ่านแต่ละตาราง [assembly](evidence/2026-12-07-road-track-tables-c/track-tables-sites.asm) · [หลักฐาน REA](evidence/2026-12-07-road-track-tables-c/rea-track-tables-bundle.json) · [ดัชนี LE](2026-12-06-road-le-functions.md)

| จุดตรวจ | ออฟเซ็ตไฟล์ จำนวนไบต์ และ Evidence ID |
| --- | --- |
| ระเบียน MAP และค่าเริ่มต้น | `0x75DC0` · 155 · `ev_7d7397fcca85457d9cd240fa307a319dec6b5481cf05907d59fe912e1a133969` |
| ตัวชี้กลุ่ม OBJ | `0x75823` · 122 · `ev_1381b2c40a17609a613aa488ad15559cd5cb1a54d5d129ebaaff86d22d0f2838` |
| ย้ายวัตถุเคลื่อนที่และเลื่อนระเบียนในกลุ่ม | `0x67095` · 300 · `ev_4bf54b7594e72da644fd1270406c196b1ecdc55680500e8336a0a5236ed02993` |
| รายการวัตถุชนิด 6 | `0x69837` · 186 · `ev_20e89d9109c4e23585552a30cec48bd0493e6c8e8a99af0819b398845e4b64ab` |
| รายการวัตถุชนิด 8 | `0x60754` · 118 · `ev_22aaf845933857a199cc6e9c15e61800eab00873c8196c70ba5cff717272a822` |
| เพิ่มระดับวัตถุชนิด 9 | `0x5ABA4` · 69 · `ev_f3e53563490b1784473771aacf2907d3123344154b85095813cda6a5085a26e4` |
| ลำดับเรียกจากการตั้งฉาก | `0x723B5` · 151 · `ev_5e750ef647c712aa2e4f24f39c508bdd540d8f7aa2b64e3f50d650b0fca39a04` |

| ช่วง LE | อินพุตและผลลัพธ์ |
| --- | --- |
| `0x67FC0` นับแถว | MAP ที่ `0x684FE` ใช้ระเบียน 14 ไบต์ ตัวจบคือ word แรก `FFFFh` เขียนตัวชี้ระเบียนจบที่ `0x684F6` และจำนวนแถวที่ `0x684FA` ระยะสนามในหน่วยพิกัดคือจำนวนแถวคูณ 64 จากนั้นตั้งค่า HUD เริ่มต้นและตัวชี้บัฟเฟอร์ที่รูทีนถัดไปอ่าน |
| `0x67A23` สร้างดัชนี OBJ | เริ่มจาก `0x6A5CE` เดินระเบียนละ 8 ไบต์ `FFFFh` หนึ่ง word ปิดกลุ่ม สอง word ติดกันปิดไฟล์ เขียนตัวชี้กลุ่มลงตาราง `0x67AA4` ตามลำดับ ต่อท้ายด้วย dword `FFFFFFFFh` และเก็บตำแหน่งท้ายตารางที่ `0x67AA0` |
| `0x59295` ตั้งวัตถุเคลื่อนที่ | ค้นกลุ่มด้วย word แรกของแต่ละแถว MAP ใช้เลขสไปรต์ต่ำกว่า `0x1000` อ่าน nibble ชนิดจาก descriptor 36 ไบต์ที่ `0x4BCEE` เลือกชนิด 4 และ 5 ลงระเบียน 32 ไบต์ที่ `0x570B4` โดยคัดเลขสไปรต์ ตำแหน่งข้างและความสูง แล้วเขียนระยะ `64 × ดัชนีแถว + ระยะในแถว` จากนั้นเลื่อนรายการประจำสนามหน้าช่องที่ลบโดยคัดลอกตัวจบกลุ่มมาด้วย จึงใช้ตำแหน่งเริ่มกลุ่มเดิมต่อได้ |
| `0x5BA37` ตั้งรายการวัตถุชนิด 6 | เดินตามแถวและตำแหน่งเดิม เลือกชนิด 6 เมื่อความสูง signed ต่ำกว่า 1,000 เพิ่มความสูง `0x4000` แล้วเก็บคู่ระยะกับตัวชี้ที่ `0x5BB03` สูงสุด 16 ช่อง คงรูปแบบการเติมค่าเริ่มต้นและตัวชี้ของ LE |
| `0x4CDA4` เพิ่มความสูงชนิด 9 | เดินแต่ละกลุ่มเพียงครั้งเดียว เพิ่ม word ความสูง 200 ให้ชนิด 9 |
| `0x52954` ตั้งรายการชนิด 8 | เดินตามแถว MAP เก็บคู่ตัวชี้กับอัตราเริ่มต้นศูนย์ที่ `0x529CC` สูงสุด 16 ช่อง ให้ลูปตัวนับและวัตถุของงาน 14 อ่านต่อ |

C จำกัดการค้นหาตัวจบในช่วงบัฟเฟอร์ MAP `0x20D0` ไบต์และ OBJ `0x3800` ไบต์ ผูกกรณี MAP ไม่พบตัวจบกับทางอ่านข้อมูลสนามผิดพลาดเดิม กรณี OBJ ผิดรูปหรือเต็ม 256 ช่องเข้าทางเดิมที่ `0x67A59` และกรณีตารางวัตถุเคลื่อนที่ครบ 256 ระเบียนเข้าทางเดิมที่ `0x5939F` ศึกษาทุกชนิดจากคำสั่งและใช้ข้อมูลสนามจริงกับกรณีสังเคราะห์ที่ระบุด้านล่าง

## บิลด์และผลทดสอบ

ใช้ GCC i386 แบบ freestanding กับ GNU Binutils ต่อโค้ด 1,153 ไบต์รวม padding 2 ที่ LE `0x19DC6A` เพิ่มเป็น 415 หน้า คง fixup เดิม 4,613 จุด รอยต่อ MAP ดักหลังคำสั่งโหลดตัวชี้ที่มี fixup ส่วนอีกห้าช่วงเปลี่ยนปลายทาง CALL ABI คำนวณฐานโหลดและคืนรีจิสเตอร์ให้ลูป บิลด์ใช้งาน SHA-256 `ce56373cab94c24293d99e466dbed36cacd1daec3fb3ba28eb04577cf590c3f0` [ซอร์ส C](../tools/decomp/src/dos/road_track_tables.c) · [ABI](../tools/decomp/src/dos/road_track_tables_abi.S) · [สคริปต์บิลด์](../tools/decomp/tools/build_road_track_tables.py) · [ไบต์และพิกัด](evidence/2026-12-07-road-track-tables-c/release-patch.json)

| รอยต่อ LE | ไบต์ก่อน → หลัง |
| --- | --- |
| `0x67FC5` นับแถว | `66833eff7405` → `e9a25c130090` |
| `0x645F6` ดัชนีกลุ่ม | `e828340000` → `e890961300` |
| `0x645FB` วัตถุเคลื่อนที่เริ่มต้น | `e8954cffff` → `e8aa961300` |
| `0x64600` วัตถุชนิด 6 | `e83274ffff` → `e8c4961300` |
| `0x64605` วัตถุชนิด 9 | `e89a87feff` → `e8ed961300` |
| `0x52946` วัตถุชนิด 8 | `e809000000` → `e895b31400` |

- **ครบ 16 สนามและกรณีจำลอง 2 กรณีตรงกันทั้ง C และ LE** เทียบกับบิลด์ก่อนหน้าที่ใช้ C อ่านไฟล์และยังใช้ LE สร้างตาราง โพรบเข้าหลัง CALL `0x6460A` ตั้งตารางชนิด 8 เสร็จ ใช้สถานะ RALLY ที่จับไว้แล้วเปลี่ยนสนามตามกรณี เก็บจำนวน รายการ MAP/OBJ ตารางกลุ่ม วัตถุเคลื่อนที่ และตารางชนิด 6/8 โดยทำตัวชี้วัตถุให้เป็นออฟเซ็ตจาก OBJ จับได้ 17 ชุด ชุดละ 33,648 ไบต์ รวม 572,016 ไบต์ SHA-256 `870d8d6e3cb6df4054c194ceffffa970c3ac6a2f75e2602ce6e9f465ed62caa7` Scotland ได้ 296 แถวและ 53 กลุ่ม LEVEL32 ได้วัตถุเคลื่อนที่ 170 ระเบียน [รายงาน C](evidence/2026-12-07-road-track-tables-c/track-tables-c-report.json) · [รายงาน LE](evidence/2026-12-07-road-track-tables-c/track-tables-le-report.json) · [ดัชนีข้อมูลจับ](evidence/2026-12-07-road-track-tables-c/table-comparison.json) · [ข้อมูลจับดิบ](evidence/2026-12-07-road-track-tables-c/tables.bin.gz)
- **ตรวจขอบตารางและข้อมูลไม่ครบ** โพรบเปลี่ยนชนิดของสไปรต์ 9 ในสำเนา Scotland หลังโหลด descriptor เพื่อทดสอบรายการชนิด 6 เต็ม 16 ช่อง และวัตถุเคลื่อนที่ครบ 256 ช่อง ทั้งสองบิลด์เข้าเงื่อนไขเดียวกัน ชุด C ตรวจเพิ่ม MAP ขาดตัวจบ OBJ ขาดตัวจบ และตารางกลุ่มเต็ม รหัส `0x74/0x75/0x76` เป็นผลจากโพรบเมื่อเข้าทางข้อความผิดพลาด [โพรบ](../tools/decomp/tests/road_track_tables_probe.S) · [สคริปต์ตรวจ](../tools/decomp/tools/check_road_track_tables_dosbox.py)
- **เปิด Scotland จากเมนูจริง** ภาพ VGA 320×200 ที่เฟรม 2564 ณ 36.583 วินาทีตรงกับภาพพร้อมออกตัวเดิมทุกพิกเซล จากสถานะใกล้เส้นชัย รถจบครบ 8 คัน RALLY รับ 219 ไบต์ตรงกันและเปิด `HISORT.EXE` ตามด้วย `GOV.EXE` ภาพจบก่อนเปลี่ยนฉากคือเฟรม 3711 ที่ 52.949 วินาที ส่วน `QUIT` กลับ `START.EXE` ด้วย transition 1 และบล็อกตรงกัน 219 ไบต์ [ภาพพร้อมออกตัว](evidence/2026-12-07-road-track-tables-c/scotland-ready.png) · [ภาพจบ](evidence/2026-12-07-road-track-tables-c/scotland-finished.png) · [พิกัดเฟรม](evidence/2026-12-07-road-track-tables-c/scotland-frames.json) · [ผลจบ](evidence/2026-12-07-road-track-tables-c/finish-report.json) · [ผล QUIT](evidence/2026-12-07-road-track-tables-c/quit-report.json)

รอบแรก GNU as แยกช่องว่างในนิพจน์ขนาด descriptor เป็นอาร์กิวเมนต์ของมาโครหลายตัว แก้เป็นนิพจน์เดียวแล้วประกอบผ่าน ตัวตรวจรอบถัดไปอ่านตัวจบของ LEVEL01 และ LEVEL10 เกินขนาดไฟล์ เพราะคาดว่าตัวจบสั้น 2 ไบต์ทุกสนาม แก้ให้หยุดที่ `FFFFh` ตามคำสั่งจริงและรันใหม่ครบทั้งสองฝั่ง [ผลรอบแรก](evidence/2026-12-07-road-track-tables-c/probe-first-attempts.json)

## ทำซ้ำ

ใช้ชุดเกม WAV, Python 3, GCC i386, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` ใช้ X11 ส่งปุ่มสำหรับรอบผ่านเมนู กำหนดพาธผลใหม่แล้วรันจากรากโปรเจกต์

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/track-tables-c/recheck

python3 -B tools/decomp/tools/build_road_track_tables.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_track_tables_dosbox.py "$game" "$dosbox" "$handoff" "$out/c" --implementation c --limits
python3 -B tools/decomp/tools/check_road_track_tables_dosbox.py "$game" "$dosbox" "$handoff" "$out/le" --implementation le
for snapshot in "$out/c"/*/TABLES.OUT
do
  cmp "$snapshot" "$out/le/${snapshot#"$out/c/"}" || exit 1
done
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือผ่านกรณี 21 กรณีฝั่ง C และ 18 กรณีฝั่ง LE รูปแบบข้อมูลจับอธิบายในโพรบและดัชนี `table-comparison.json` ใช้ `gzip -dc` อ่านข้อมูลดิบ การทดสอบขับและส่งผลกลับจากเมนูใช้ Scotland
