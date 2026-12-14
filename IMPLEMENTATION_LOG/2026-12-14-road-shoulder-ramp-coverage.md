# ทดสอบทางลาดในไหล่ทางครบตามข้อมูลสนาม DOSBox

14 ธันวาคม 2026 (Asia/Bangkok) · `gameplay` · ข้อ 3 การควบคุมรถ · คำค้น `ROAD.EXE`, shoulder ramp, airborne descriptor, MAP animation, `0x50739`, `0x64820`, `0x648D6`

รันทางลาดในไหล่ทางที่ค้างอยู่ **15 ช่วง ผ่านทั้งสองรอบ** รวมกับผลก่อนหน้าเป็น **22 จาก 22 ช่วงแยกตามเลน** ที่พบจากข้อมูลหลังโหลด 16 สนาม แต่ละเคสยืนยันว่ารถสะสมค่าความสูงทางลาดในไหล่ทางที่กำหนด กดกระโดดหนึ่งครั้ง เลือกผิวรถลอย ลงพื้น และกลับสู่สถานะขับบนพื้น ข้อมูลตำแหน่งและเฟรมของแต่ละเคสอยู่ในตาราง [15 เคสใหม่](evidence/2026-12-14-road-shoulder-ramps/case-catalog.csv) · [ความครอบคลุมรวม 22 ช่วง](evidence/2026-12-14-road-shoulder-ramps/ramp-coverage.csv) · [ผลรันซ้ำ](evidence/2026-12-14-road-shoulder-ramps/replay-comparison.json)

| สนาม | ไหล่ทางที่ยืนยันเพิ่ม |
| --- | --- |
| `LEVEL00` Scotland | ซ้ายและขวา แถว 112–119 และ 184–191 |
| `LEVEL12` | ซ้ายแถว 0–39 ขวาแถว 0–87 และทั้งสองฝั่งที่ 148–229 กับ 240–285 |
| `LEVEL13` | ซ้ายแถว 0–261 |
| `LEVEL22` | ซ้ายแถว 0–269 |
| `LEVEL31` | ขวาแถว 0–15, 180–203 และ 294–317 |

ตัวขับตั้งตำแหน่งและความเร็วครั้งเดียวหลังไฟเขียว บางช่วงยาวใช้จุดเริ่มภายในช่วงเพื่อให้รถหลบสิ่งกีดขวางแล้วมีทางสะสมค่าความสูงพอ ชุดนี้จึงครอบคลุมตัวแทนแต่ละช่วงจากข้อมูลสนาม เส้นทางเริ่มจากกริดและตำแหน่งย่อยทั้งหมดในแต่ละช่วงยังอยู่นอกเกณฑ์ของรอบนี้ [จุดเริ่มที่ใช้ซ้ำ](evidence/2026-12-14-road-shoulder-ramps/poses.json)

งานต่อมาขับจากกริดจริงและยืนยันการกระโดดครบเงื่อนไขใน 19 จาก 22 ช่วง พร้อมหลักฐานแยกของสามช่วงที่ยังเข้าได้เพียงบางเงื่อนไข [ผลเดินทางจากกริด](2026-12-15-road-grid-reachability.md)

จับภาพ VGA 320×200 หลัง ROAD นำเสนอเฟรม สำหรับ `LEVEL13` รถเริ่มลงหลังจุดสูงสุดที่เฟรม 434 และแตะพื้นครั้งแรกที่เฟรม 468 ตัวตรวจเทียบไฟล์ PNG กับไบต์ VGA และ palette ของแต่ละเฟรม [ภาพรถลอย](evidence/2026-12-14-road-shoulder-ramps/recorded/shoulder-13-left-0/apex.png) · [ภาพแตะพื้น](evidence/2026-12-14-road-shoulder-ramps/recorded/shoulder-13-left-0/land.png)

**กระโดดเตี้ยโดยยังเลือกผิวรถบนพื้น** ที่ `LEVEL12` ไหล่ขวาช่วงแถว 240–285 พบว่าการเริ่มอีกจุดทำให้รถขึ้นและลงตามบิตสถานะ แต่จุดสูงสุดเหนือพื้น MAP มีค่า 79,392 หน่วยดิบแบบ 16.16 ซึ่งต่ำกว่าเกณฑ์เลือกผิวรถลอย 131,072 รถแตะพื้นเฟรม 502 และกลับสู่สถานะขับบนพื้นเฟรม 503 รันซ้ำได้ค่าเดิมทั้งสองครั้ง จึงบันทึกเป็นเคสแยกจากการกระโดดที่สูงถึงเกณฑ์ [เคสกระโดดเตี้ย](evidence/2026-12-14-road-shoulder-ramps/brief/shoulder-12-right-240-brief/report.json) · [ผลรันซ้ำ](evidence/2026-12-14-road-shoulder-ramps/brief-flight-comparison.json)

## เกมเขียนรหัสพื้นผิวใหม่ระหว่างแข่ง

รอบแรกที่อ้างรหัส MAP จาก snapshot หลังโหลดอย่างเดียวพบตำแหน่ง descriptor ต่างกันใน `LEVEL13` และ `LEVEL22` เมื่ออ่านรหัสซ้าย กลาง ขวาจากแถวเดียวกันในลูปแข่ง พบว่ารหัสซ้ายสลับ 12 ↔ 14 และ 13 ↔ 15 ส่วนกลางสลับ 6 ↔ 8 และ 7 ↔ 9 โดยค่าตัวคูณ ID พื้นผิว และความสูงเป้าหมายของคู่ที่ตรวจตรงกัน หลังโหลด descriptor คู่ดังกล่าวมีไบต์ต่างกันตรงช่อง `+0x18` ซึ่งเป็นดัชนีปลายทางที่รูทีนใช้สลับ [trace อ่านรหัสสด](evidence/2026-12-14-road-shoulder-ramps/recorded/shoulder-13-left-0/ROWSURF.OUT.gz) · [บันทึกการตรวจด้วย snapshot](evidence/2026-12-14-road-shoulder-ramps/diagnostics.json)

ลูปแข่งเรียก `0x646C8 → 0x64820` หลังอัปเดตรถและตรวจวัตถุ รูทีนอัปเดตตัวนับที่ descriptor `+0x16` และในชุด 21 คู่แถวใกล้จุดที่กำลังวาด จะอ่านดัชนีถัดไปจาก `+0x18` แล้วเขียน `ดัชนี×2` ที่ `0x648D6` และ `ดัชนี×2+1` ที่ `0x648DC` ไปยังช่องเลนของแถวคู่ ตัวอ่านผิวของรถเห็นรหัสที่อัปเดตในเฟรมถัดไป โพรบที่ดักจุดเขียนยืนยันการเปลี่ยนรหัสของแถวเดิม **62 ครั้ง** จากสองสนาม ตัวอย่าง `LEVEL13` แถว 2 ที่เฟรม 357 เขียนซ้าย 12 → 14 และกลาง 6 → 8 เกมอ่านรหัสใหม่ในเฟรม 358 [ไบต์คำสั่ง](evidence/2026-12-14-road-shoulder-ramps/disassembly.txt) · [ผลจับคู่การเขียนกับเฟรมถัดไป](evidence/2026-12-14-road-shoulder-ramps/observed-writes.json)

การตรวจเลือก descriptor ในชุดนี้ใช้รหัสดิบจากแถวสนามในเฟรมเดียวกับตำแหน่งก่อนอัปเดตรถ แล้วเทียบตำแหน่ง descriptor ตัวคูณ ID และความสูงเป้าหมายกับตารางหลังโหลด ตัวหาร 22 ช่วงยังมาจาก MAP หลังโหลด เพราะคู่รหัสที่สลับกันในรอบที่วัดให้ความสูงเป้าหมาย 14 เหมือนกันทั้งคู่ [ตัวตรวจและบัญชีสนาม](evidence/2026-12-14-road-shoulder-ramps/verify_shoulder_ramps.py)

## ทำซ้ำและตรวจหลักฐาน

ใช้ `ROAD.EXE` รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` และ DOSBox Staging `0.83.1 (8888e)` เริ่มจากบล็อกส่งต่อ Scotland 219 ไบต์ SHA-256 `1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a` ตัวดักอ่านรหัสเพิ่มที่จุดจับผิวเดิม `0x50739` ส่วนรอบดักการเขียนสลับรหัสเก็บไบต์ก่อน–หลังที่ `0x648D6` และให้คำสั่งเดิมรันต่อในสำเนาทดลอง [วิธีเตรียม WAV](2026-12-14-road-live-bonus.md#ทำซ้ำ) · [manifest โพรบหลัก](evidence/2026-12-14-road-shoulder-ramps/recorded/probe-binary.json) · [manifest โพรบการเขียน](evidence/2026-12-14-road-shoulder-ramps/writers/probe-binary.json)

```sh
evidence=IMPLEMENTATION_LOG/evidence/2026-12-14-road-shoulder-ramps
game=build/live-bonus-clean-repro.qEzwl9/reference
dosbox=game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
out=$(mktemp -d "$PWD/build/road-shoulder-replay.XXXXXX")
python3 -B "$evidence/check_shoulder_ramps.py" "$game" "$dosbox" "$handoff" "$out/run" --poses "$evidence/poses.json"
python3 -B "$evidence/check_shoulder_ramps.py" "$game" "$dosbox" "$handoff" "$out/writers" \
  --poses "$evidence/poses.json" --writes --cases shoulder-13-left-0 shoulder-22-left-0
python3 -B "$evidence/check_shoulder_ramps.py" "$game" "$dosbox" "$handoff" "$out/brief" --brief-flight
python3 -B "$evidence/verify_shoulder_ramps.py" "$out/run" --writers "$out/writers" --brief "$out/brief" --catalog "$out/tables"
python3 -B "$evidence/verify_shoulder_ramps.py" --writers "$evidence/writers" --brief "$evidence/brief" --catalog "$out/from-git"
```

ใช้ Python 3, Pillow และ GNU Binutils ผลหลักควรผ่าน 15 เคส จำนวนการเขียนหรือเฟรมที่พบอาจเปลี่ยนตาม delta ของการรัน ตัวตรวจโพรบเสริมยืนยันการเขียนที่ตรงกับทุกครั้งที่รหัสในแถวเดิมเปลี่ยนข้ามเฟรมคู่ติดกัน `ROWSURF.OUT` เก็บ 20 ไบต์ต่อเฟรม ได้แก่ เลขเฟรม ระยะ และรหัสซ้าย กลาง ขวา `SURFWR.OUT` เก็บ 24 ไบต์ต่อการเขียน ได้แก่ เฟรม ออฟเซ็ตของช่องแถวคู่ รหัสเดิมและรหัสใหม่ของแถวคู่ และคู่ค่าของแถวถัดไป [ซอร์สโพรบ](evidence/2026-12-14-road-shoulder-ramps/shoulder_map_probe.S) · [สคริปต์รัน](evidence/2026-12-14-road-shoulder-ramps/check_shoulder_ramps.py)

รอบสำรวจที่เริ่มใกล้ฉากด้านข้างบางจุดยังขับไปไม่ถึงช่วงกระโดดหรือยังไม่กลับสู่พื้นก่อนหมดเฟรม หนึ่งรอบ Scotland รายงาน illegal read จาก DOSBox จึงเก็บ log และใช้ตำแหน่งเริ่มอื่นที่ผ่านเกณฑ์ทั้งสองรอบ การทดลองดักการเขียนครั้งแรกคอมไพล์ไม่ผ่านจากตำแหน่งประกาศค่าขนาดระเบียน จัดการประกาศก่อนใช้แล้วประกอบและตรวจผ่าน [บันทึกจุดเริ่มที่ลองและการวัดที่เก็บไว้](evidence/2026-12-14-road-shoulder-ramps/diagnostics.json)
