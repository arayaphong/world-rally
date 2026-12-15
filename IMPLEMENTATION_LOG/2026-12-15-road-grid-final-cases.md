# ยืนยันค่าขอบความเร็วทั้งสองค่าจากกริด LEVEL23

15 ธันวาคม 2026 (Asia/Bangkok) · `gameplay` · ข้อ 3 การควบคุมรถ · คำค้น `LEVEL23:69`, `0x6FFFF`, `0x70000`, `0x5051D`, `0x50526`, `0x51A20`

ตารางสะสมเพิ่มเป็น **54 จาก 56 เคส** รถออกจากกริดจริง ผ่านเส้นเริ่มรอบ และเข้าแถว 69 โดยใช้คันเร่ง เบรก ปล่อยคันเร่ง และเลี้ยวตามปกติ ทั้งสองรอบผ่านคำสั่งเทียบด้วยความเร็วดิบต่างกันหนึ่งหน่วยที่ระยะและเฟรมเดียวกัน [ตารางสะสม](evidence/2026-12-15-road-grid-final-cases/combined-reachability.csv) · [สรุปจำนวน](evidence/2026-12-15-road-grid-final-cases/combined-summary.json)

| เคส | จุดเทียบ | สิ่งที่เห็นใน trace |
| --- | --- | --- |
| `crest-23-69-458751` | เฟรม 1366 ระยะ 4446 และ x = 109 | ความเร็วดิบ 458,751 เทียบที่ LE `0x5051D` ไม่เข้า `0x50526` ในเฟรมนี้ เฟรมถัดมาเทียบที่ความเร็ว 459,568 และเริ่มตก [รายงาน](evidence/2026-12-15-road-grid-final-cases/recorded/23-model-input-458751-00/23-fast/report.json) |
| `crest-23-69-458752` | เฟรม 1366 ระยะ 4446 และ x = 109 | ความเร็วดิบ 458,752 เทียบที่ LE `0x5051D` แล้วเข้า `0x50526` และสถานะ DOWN ในเฟรมเดียวกัน [รายงาน](evidence/2026-12-15-road-grid-final-cases/recorded/23-model-input-458751-01/23-fast/report.json) |

![VGA 320×200 ที่จุดเริ่มตกเมื่อความเร็วดิบ 458,752 ใน LEVEL23](evidence/2026-12-15-road-grid-final-cases/recorded/23-model-input-458751-01/23-fast/fall.png)

ภาพอ่านจาก framebuffer VGA หลังเกมแสดงเฟรมที่โพรบผูกกับเหตุการณ์ `CREST_FALL` ค่า 458,752 ได้จาก trace คำสั่งเทียบ ส่วน `gate.png` ในรายงานจับการเข้าคำสั่งเทียบครั้งแรกที่ระยะ 4417 [ภาพดิบและแฮชในรายงาน](evidence/2026-12-15-road-grid-final-cases/recorded/23-model-input-458751-01/23-fast/report.json) · [ค่าที่เทียบจริงรายเฟรม](evidence/2026-12-15-road-grid-final-cases/gate-samples.csv)


ทดสอบลำดับปุ่มเดิมซ้ำที่ 128,000 cycles แล้วได้ค่าตรงทั้งสองเคสและเข้าแขนงตรงกัน [458,751](evidence/2026-12-15-road-grid-final-cases/recorded/23-exact-recheck-0-128000/23-fast/report.json) · [458,752](evidence/2026-12-15-road-grid-final-cases/recorded/23-exact-recheck-1-128000/23-fast/report.json)

## การหาลำดับกดปุ่ม

รอบสำรวจเปลี่ยนค่า `cpu_cycles_protected` ของ DOSBox ตั้งแต่ 96,000 ถึง 512,000 ตรงช่วงแถว 69 ที่วัด รอบอ้างอิง 128,000 และ 192,000 ได้ delta เท่ากับ 1 ต่อเฟรมและลำดับความเร็วซ้ำกัน เคสที่ยืนยันในตารางใช้ 192,000 โพรบ `PACE.OUT` อ่านอินพุตช่วงคำนวณระยะที่ LE `0x51A20` ทั้งระยะและเศษ ความเร็ว แรงหน่วง องค์ประกอบการเลี้ยว ความชัน delta และเงื่อนไขปรับระยะสำหรับรถท้ายขบวน เส้นทางรันเกมใช้ระเบียนมือขับเดิม ตัวทดลองส่งเฉพาะปุ่มในสนาม [รอบอ้างอิง](evidence/2026-12-15-road-grid-final-cases/recorded/23-pace-baseline-4403/23-fast/report.json) · [โพรบ](evidence/2026-12-15-road-grid-reachability/grid_pace_probe.S) · [รูทีนระยะเดินหน้า](2026-12-07-road-distance-c.md)

สคริปต์หาลำดับปุ่มคำนวณความชันจากระยะที่คาดในแต่ละเฟรม แล้วคำนวณความเร็วและเศษระยะใหม่โดยอิงแรงเลี้ยวและข้อมูลรถท้ายขบวนจากรอบอ้างอิง ผลพยากรณ์เลื่อนระยะได้เมื่อเส้นทางเลี้ยวหรือคู่แข่งต่างจากรอบตั้งต้น จึงใช้เพื่อเลือกลำดับไปเปิด DOSBox อีกครั้ง ชื่อไดเรกทอรีเก็บค่าที่ตั้งใจให้แบบจำลองหา ส่วนตารางรับรองอ่านค่าจริงเท่านั้น เช่น ชุด `23-model-input-458751-01` คาดว่าจะได้ 458,751 แต่เกมอ่าน 458,752 และเข้าแขนงตก [ตัวหาลำดับปุ่ม](evidence/2026-12-15-road-grid-final-cases/plan_level23_inputs.py) · [รายงานทุกเคสในชุด](evidence/2026-12-15-road-grid-final-cases/grid-runs.csv)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วย Python 3, GCC, GNU Binutils และ DOSBox Staging 0.83.1 `8888e` ใช้ต้นฉบับ WAV `WorldRal/ROAD.EXE` SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` จาก [ขั้นเตรียมชุดอ้างอิง](2026-12-14-road-live-bonus.md) และ `road_in_hex` SHA-256 `1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a` ก่อนเลือกสนาม [handoff](evidence/2026-12-06-road-c-entry/comparison.json)

```sh
e=IMPLEMENTATION_LOG/evidence
phase="$e/2026-12-15-road-grid-final-cases"
grid="$e/2026-12-15-road-grid-reachability"
game=build/live-bonus-clean-repro.qEzwl9/reference
dosbox=game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
for sample in 00 01; do
  python3 -B "$grid/check_grid.py" "$game" "$dosbox" \
    "$e/2026-12-06-road-c-entry/comparison.json" "build/grid-level23-$sample" \
    --replay "$phase/recorded/23-model-input-458751-$sample/23-fast/report.json"
done
python3 -B "$phase/plan_level23_inputs.py" \
  "$phase/recorded/23-pace-baseline-4403/23-fast/report.json" \
  build/level23-proposals.json --limit 16
python3 -B "$grid/verify_grid.py" "$phase/recorded" --catalog build/grid-level23-verified
```

ในรายงานรอบ 00 คาดว่า `exact_gate.speed=458751` และ `fall_on_exact_frame=false` ส่วนรอบ 01 คาดว่า `exact_gate.speed=458752` และ `fall_on_exact_frame=true` ทั้งคู่ต้องผ่านการตรวจ hash, กริด, การผ่านเส้นเริ่มรอบ, รหัสจบ DOS และบันทึก illegal access ตามเกณฑ์ชุดเดิม
