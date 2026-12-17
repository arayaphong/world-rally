# เก็บและใช้โบนัสระหว่างแข่ง Scotland ใน DOSBox

14 ธันวาคม 2026 (Asia/Bangkok) · `gameplay` · คำค้น `ROAD.EXE`, `LEVEL00`, `0x001B`, bonus pickup, item selector, homing, recovery, boost, protection

รถผู้เล่นออกจากกริดจริง เก็บกล่องแรกใน Scotland แล้วใช้ไอเท็มติดตาม เกมเลือก AI ช่อง 7 และวัตถุไปชนรถคันนั้นในอีก 100 เฟรม ความเร็วของ AI ลดจาก 428,440 เป็น 0 ในเฟรมถัดจากการชน การรันซ้ำจากกริดได้ผู้รับกับผลตรงกัน ทั้งสองครั้งใช้ตารางรถที่ฉากโหลดตามปกติและขับด้วยปุ่มเลี้ยว คันเร่ง และปุ่มใช้ไอเท็ม [รอบที่จับภาพ](evidence/2026-12-14-road-live-bonus/grid-homing-hit/report.json) · [รอบยืนยัน](evidence/2026-12-14-road-live-bonus/grid-homing-repeat/report.json)

## จุดเริ่มและขอบเขต

ใช้ `ROAD.EXE` รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` จากชุดที่เตรียมด้วยเครื่องมือเดิม และ DOSBox Staging `0.83.1 (8888e)` โหลดฉากจากบล็อก Scotland 219 ไบต์ที่จับจากรอยต่อ `RALLY → ROAD` SHA-256 `1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a` ผู้เล่นช่อง 0 ออกกริดอันดับ 8 ส่วน AI ช่อง 1 และ 7 ออกอันดับ 1 และ 7 ตามลำดับ เลขช่องรถใช้ติดตามตัวตนตลอดการแข่ง อันดับบนหน้าจอเคลื่อนตามการแข่งขัน [ต้นทางบล็อกและผลตรวจ](2026-12-06-road-c-entry.md) · [ข้อมูลรถจากบล็อก](evidence/2026-12-14-road-live-bonus/grid-homing-hit/report.json)

กล่องที่ไล่คือวัตถุ `0x001B` ในแถว 10 ของ `LEVEL00` ระยะตามสนาม 672 พิกัดด้านข้างในระเบียน 250 หรือ −150 เทียบศูนย์กลาง และค่าความสูงดิบ −150 ในรอบตัวอย่างรถรับกล่องตั้งแต่ระยะ 649–654 เพราะใช้กรอบสัมผัส รถผู้เล่นเปลี่ยน `selector` จากติดลบเป็นค่าไอเท็ม และ `last_bonus` ตรงกับตัวชี้วัตถุของกล่องแรก เมื่อกดปุ่มใช้ผ่านผังปุ่มของเกม selector กลับเป็นค่าติดลบ [บัญชีตำแหน่งจากแผ่น](evidence/2026-12-14-road-object-cases/placement-coverage.csv) · [สัญญาตรวจสัมผัส](2026-12-07-road-object-contact-c.md)

## ผลรายไอเท็ม

เลขไอเท็มในตารางเป็นค่า selector ดิบ ตัวเลขความเร็วเป็นค่า fixed-point ในระเบียนรถ `+0x2C` และเฟรมอ้างอิงตัวนับรอบฉากที่ LE `0x6473C`

| Selector | วิธีเริ่ม | รถที่ได้รับผลและพฤติกรรม | หลักฐาน |
| --- | --- | --- | --- |
| 0 วางด้านหลัง | จากกริดปกติ | รับเฟรม 416 ใช้ 420 วาง ID 19 ที่ตำแหน่งรถลบ 1 โดยไม่มีตัวชี้เป้า ไม่พบรถชนใน 180 เฟรมหลังใช้ | [รอบจากกริด](evidence/2026-12-14-road-live-bonus/grid-rear-miss/report.json) |
| 0 วางด้านหลัง | เริ่มใกล้กล่อง แล้วจัด AI ช่อง 1 ไว้ด้านหลังก่อนกดใช้ | รับ 190 ใช้ 194 รถช่อง 1 ชน ID 19 เฟรม 202 ได้ธงคืนสู่ทาง `0x800000` ความเร็ว 369,987 → 0 ที่เฟรม 203 ตัวควบคุมเก็บไอเท็มเดียวกันและจัด AI เหมือนกันโดยไม่กดใช้ เฟรม 203 รถช่อง 1 ยังวิ่งที่ 369,982 | [รอบชน](evidence/2026-12-14-road-live-bonus/rear-hit/report.json) · [ตัวควบคุม](evidence/2026-12-14-road-live-bonus/rear-no-use/report.json) |
| 1 ติดตามรถด้านหน้า | จากกริดปกติทั้งแปดคัน | รับ 426 ใช้ 470 สร้าง ID 23 และล็อก AI ช่อง 7 ระยะห่างที่อ่านจากวัตถุ 488 วัตถุชนช่อง 7 เฟรม 570 เมื่อระยะห่างเป็น 0 และตั้ง `0x800000` เฟรม 571 ความเร็วเป็น 0 จาก 428,440 และพิกัดระยะยังเท่ากับ 2292 ถึงเฟรม 600 | [รอบชนและภาพ](evidence/2026-12-14-road-live-bonus/grid-homing-hit/report.json) · [รอบยืนยัน เฟรม 420 → 520 → 521](evidence/2026-12-14-road-live-bonus/grid-homing-repeat/report.json) |
| 2 เร่งความเร็ว | จากกริดปกติ และมีรอบคู่เทียบเริ่มใกล้กล่อง | รับ 428 ใช้ 472 ตัวนับบูสต์ `+0x118` เปลี่ยนจาก −1 เป็น 448 ที่รถผู้เล่นช่อง 0 คันเดียว ความเร็ว 469,024 → 475,332 ในอัปเดตถัดไป รอบคู่เทียบผ่าน 15 เฟรมหลังจังหวะกดใช้ ความเร็วผู้เล่นเป็น 284,489 เมื่อใช้ และ 255,305 เมื่อเก็บไว้ | [รอบจากกริด](evidence/2026-12-14-road-live-bonus/grid-boost/report.json) · [รอบคู่เทียบที่ใช้](evidence/2026-12-14-road-live-bonus/boost-control-use/report.json) · [รอบคู่เทียบที่ไม่ใช้](evidence/2026-12-14-road-live-bonus/boost-no-use/report.json) |
| 5 ป้องกันการชน | เริ่มใกล้กล่อง แล้วจัด AI ช่อง 1 ให้เข้ามาชนท้ายในรอบคู่เทียบ | ตัวนับ `+0x11C` เพิ่มที่รถผู้เล่นช่อง 0 คันเดียว พอ AI ช่อง 1 ชนท้ายขณะตัวนับเป็น 690 ความเร็วของ AI เปลี่ยนจาก 367,441 เป็น 0 ส่วนผู้เล่นเร่งต่อจาก 241,024 เป็น 242,608 รอบเก็บไอเท็มไว้แล้วชนท้าย AI ยังเคลื่อนที่ด้วยความเร็ว 177,210 หลังชน และความเร็วผู้เล่นเพิ่มขึ้นทันทีจากแรงชน | [รอบจับตัวนับ](evidence/2026-12-14-road-live-bonus/shield-timer/report.json) · [รอบใช้แล้วชน](evidence/2026-12-14-road-live-bonus/shield-contact/report.json) · [รอบไม่ใช้](evidence/2026-12-14-road-live-bonus/shield-no-use/report.json) |
| 6 วางกระจาย | เริ่มใกล้กล่อง แล้วจัด AI ช่อง 1 ไว้ด้านหลัง | รับ 209 ใช้ 213 ตารางวัตถุมี ID 19 เพิ่ม 7 ตัวที่ระยะ 664 และพิกัดข้างต่างกัน ไม่มีตัวชี้เป้า AI ช่อง 1 ชนตัวหนึ่งเฟรม 220 ธง `0x800000` เพิ่มและความเร็ว 369,980 → 0 ในเฟรมถัดไป | [รอบวางกระจาย](evidence/2026-12-14-road-live-bonus/spread-hit/report.json) |

รอบไอเท็มติดตามที่เก็บ trace ต่อจนรถเริ่มวิ่งใหม่ ชน AI ช่อง 7 เฟรม 566 ธงคืนสู่ทางหายเฟรม 763 และความเร็วกลับมาเป็นบวกเฟรม 764 ช่วง 197 เฟรมเป็นค่าที่สังเกตในรอบนี้ รอบคู่เทียบจากกริดเก็บไอเท็ม 1 ไว้โดยไม่กดใช้ รถช่อง 7 เคลื่อนที่ต่อและไม่มีธงคืนสู่ทางในช่วงเฟรม 560–600 [รอบเก็บถึงฟื้นตัว](evidence/2026-12-14-road-live-bonus/grid-homing-recovery/report.json) · [trace รถทั้งแปดคัน](evidence/2026-12-14-road-live-bonus/grid-homing-recovery/BONUS.OUT.gz) · [รอบไม่ใช้ไอเท็มติดตาม](evidence/2026-12-14-road-live-bonus/grid-homing-no-use/report.json)

ตารางสุ่มที่ LE `0x4CEA6` ของชุดอ้างอิงมี 256 ช่อง ประกอบด้วย selector 0, 1, 2, 5 และ 6 จำนวน 66, 75, 53, 53 และ 9 ช่องตามลำดับ ทั้งห้าค่าปรากฏจากกล่องสนามจริงในชุดนี้ รูทีนใช้ไอเท็มรองรับค่า 3 และ 4 ด้วย การรันนี้ครอบคลุมค่าที่กล่องแจกในตารางนี้ การใช้ไอเท็มของ AI และแขนงข้ามค่า 2 ตอนอยู่อันดับ 2 มีผลตรวจในรอบต่อมา [คิว AI](2026-12-14-road-ai-items.md) · [ทดสอบอันดับและผลกับรถ](2026-12-14-road-item-followup.md) [สัญญาใช้ไอเท็ม](2026-12-07-road-powerup-c.md) · [ทางเลือกไอเท็มจากกล่อง](../tools/decomp/src/dos/road_object_contact.c)

ผลทดสอบต่อจากกล่องผู้เล่นยืนยัน AI ใช้ค่า 0, 3 และ 5 จากตัวจัดคิวของเกม และไล่แขนงที่ยังขาดของรูทีนใช้ไอเท็ม [ผล AI และบัญชีเคสที่ยังขาด](2026-12-14-road-ai-items.md)

## วิธีระบุว่าใครได้รับผล

| จุดอ่าน LE | ข้อมูล |
| --- | --- |
| `0x64696` ก่อนเรียก `0x500D8` | โพรบส่งอินพุตลงตารางปุ่ม LE `0x5E3` ตามผัง LE `0x52914` ช่องที่หกคือใช้ไอเท็ม การจัดตำแหน่งรถต้องเปิดโหมดแยก |
| `0x4C4AC` ก่อนเรียกตัวช่วยเสียง `0x23A94` | บันทึกคู่ที่เกมเลือกจาก `EBP` ซึ่งชี้รถ และ `ESI` ซึ่งชี้วัตถุเคลื่อนที่ คำนวณเลขช่องจากตารางรถ LE `0x4F698` ระเบียนละ `0x148` ไบต์ |
| `0x646C3` หลังเรียกตัวตรวจสัมผัส `0x4C26E` | อ่านสถานะรถครบ 8 คันทุกเฟรมและเก็บตารางวัตถุเคลื่อนที่ทั้ง 256 ช่องที่เฟรมใช้ไอเท็ม ใช้เทียบธง ความเร็ว และตัวนับก่อน–หลัง |
| `0x6472B` หลังเรียก `0x2373B` | เก็บ VGA 320×200 พร้อม palette เมื่อรับ ใช้ และเมื่อรถคู่สัมผัสได้ธงคืนสู่ทางจากวัตถุครั้งแรก |

ตัวชี้เป้ากับรถที่สัมผัสเก็บคนละฟิลด์ ในรอบไอเท็ม 1 เกมตรวจวัตถุผ่านรถผู้เล่นตอนเพิ่งสร้างด้วย แต่ธงของผู้เล่นไม่เปลี่ยน จุดยืนยันคือเฟรมที่คู่สัมผัสเป็นช่อง 7 มีธงใหม่ และความเร็วของคันนั้นเป็นศูนย์ในอัปเดตต่อไป รายการ `candidate_effect_changes` มีสถานะจากการชนทั่วไปในฉากด้วย จึงต้องจับคู่กับ `moving_contacts` ก่อนอ้างว่าเกิดจากวัตถุที่ไอเท็มสร้าง การทดสอบป้องกันใช้ธงสัมผัสรถ `0x4000` ที่ขึ้นในรถสองคันเฟรมเดียวกันและอ่านความเร็วต่ออีกเฟรม กติกาที่พบสอดคล้องกับทาง LE `0x4CFA6` ซึ่งใช้ตัวนับป้องกันของทั้งสองคันคำนวณความเร็วหลังชน [trace ของรอบไอเท็มติดตาม](evidence/2026-12-14-road-live-bonus/grid-homing-hit/HITS.OUT.gz) · [วิธีอ่าน trace](evidence/2026-12-14-road-live-bonus/check_live_bonus.py) · [สัญญาการชนระหว่างรถ](2026-12-07-road-car-contact-c.md)

ภาพด้านล่างคือเฟรม 426 จากกริดจริงในรอบที่รถช่อง 0 เก็บไอเท็ม 1 [ภาพตอนใช้เฟรม 470](evidence/2026-12-14-road-live-bonus/grid-homing-hit/use.png) · [ภาพจากกล้องผู้เล่นตอน AI ช่อง 7 โดนเฟรม 570](evidence/2026-12-14-road-live-bonus/grid-homing-hit/hit.png) · [ภาพตอน AI ช่อง 1 โดนวัตถุด้านหลังเฟรม 202](evidence/2026-12-14-road-live-bonus/rear-hit/hit.png)

![Scotland VGA 320×200 ตอนรถผู้เล่นเก็บไอเท็มจากกริดจริง](evidence/2026-12-14-road-live-bonus/grid-homing-hit/pickup.png)

## ทำซ้ำ

ใช้ Python 3, Pillow สำหรับ `--capture`, GCC, GNU Binutils และตัว DOSBox ใน `game/runtime/` จากรากโปรเจกต์ สคริปต์คัดลอกชุดเกมไปยังพาธผลลัพธ์ก่อนเพิ่มจุดอ่านใน `ROAD.EXE` สำเนาทดลอง รายงานเก็บ SHA-256 และรายละเอียดไบต์ก่อน–หลังของแต่ละจุดอ่าน ตัวเตรียมชุดลบสำเนา `.pyz` หลังเตรียมสำเร็จ จึงให้คัดลอกไปที่โฟลเดอร์ทดลองก่อน

```sh
out=$(mktemp -d "$PWD/build/live-bonus.XXXXXX")
archive=World_Rally_Fever_-_Born_on_the_Road_1996.zip
ln -s "$PWD/game/$archive" "$out/$archive"
cp tools/prepare-world-rally/prepare-world-rally.pyz "$out/"
python3 -B "$out/prepare-world-rally.pyz" --output "$out/reference"

evidence=IMPLEMENTATION_LOG/evidence/2026-12-14-road-live-bonus
dosbox=game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
probe() {
  name=$1
  shift
  python3 -B "$evidence/check_live_bonus.py" "$out/reference" "$dosbox" "$handoff" "$out/$name" "$@"
}

probe homing --mode grid --delay 13 --launch-lane -26 --max-frame 920 --capture
probe homing-repeat --mode grid --delay 5 --max-frame 700
probe homing-recovery --mode grid --delay 13 --launch-lane -26 --max-frame 900 --after-use 350
probe homing-no-use --mode grid --delay 13 --launch-lane -26 --max-frame 820 --no-use
probe grid-rear --mode grid --lane-offset -38 --delay 6 --max-frame 900 --capture
probe grid-boost --mode grid --delay 15 --launch-lane -26 --max-frame 920 --capture
probe boost-use --mode approach --delay 6 --max-frame 300 --after-use 70
probe boost-no-use --mode approach --delay 6 --max-frame 300 --no-use
probe rear-hit --mode approach --arrange-rivals --delay 4 --capture
probe rear-control --mode approach --arrange-rivals --delay 4 --no-use --max-frame 390
probe shield --mode approach --delay 7
probe shield-contact --mode approach --delay 7 --arrange-rivals --capture
probe shield-control --mode approach --delay 7 --arrange-rivals --no-use --max-frame 390
probe spread --mode approach --delay 23 --arrange-rivals
python3 -B "$evidence/verify_recorded_cases.py" --reference "$out/reference/WorldRal/ROAD.EXE"
```

`--mode grid` รอไฟเขียวและขับจากกริดด้วยคีย์ `--mode approach` เริ่มจากพิกัด 54 หน่วยก่อนกล่องหลังไฟเขียวแล้วขับให้ชนกล่อง `--arrange-rivals` จัดเฉพาะตำแหน่งและความเร็วคู่แข่งหลังรับกล่อง โดยปล่อยให้เกมหาคู่สัมผัสเอง `--launch-lane` เลี้ยวด้วยคีย์หลังรับกล่องจนเข้าใกล้พิกัดก่อนใช้ไอเท็ม และ `--no-use` เก็บของและทำขั้นจัดรถเหมือนรอบคู่เทียบโดยเว้นปุ่มใช้

ตรวจว่า DOSBox และโปรแกรม DOS คืน 0 และไม่มี `illegal_access` จากนั้นอ่าน `pickup`, `consumed`, `pool_at_use`, `moving_contacts` และสถานะรถจาก trace ตามเคส เฟรมกับ selector อาจเปลี่ยนตามจังหวะอัปเดตของเกม การตรวจซ้ำให้เทียบค่าที่กล่องแจกจริงก่อนจับคู่ผล ถ้ารอบกริดได้คนละ selector ให้ลองเลื่อน `--delay` ทีละ 1–2 เฟรมแล้วตรวจตาม selector ผลดิบที่อ้างในตารางบีบอัดด้วย gzip ในแต่ละโฟลเดอร์ `BONUS.OUT` คือ 784 ไบต์ต่อเฟรม `HITS.OUT` คือ 48 ไบต์ต่อเหตุการณ์ `USEPOOL.OUT` คือ 256 × 32 ไบต์ และ `.VGA` คือพิกเซล indexed 64,000 ไบต์ตามด้วย palette RGB 6 บิต 768 ไบต์ รายงานรุ่นแรกบางชุดมีเฉพาะสี่ช่องแรกของตารางใน trace รายเฟรม

`verify_recorded_cases.py` ตรวจแฮช รายงาน ลำดับรับ–ใช้–ชน ผู้รับผล และภาพ VGA จากหลักฐานที่เก็บไว้ 14 รอบโดยไม่ต้องเปิด DOSBox ซ้ำ ตัวเลือก `--reference` เพิ่มการยืนยันแฮช EXE และจำนวนของแต่ละ selector ในตารางไบนารี ดัชนีการทดลองเก็บการตั้งค่าและผลของทั้ง 37 รอบที่มีรายงาน รวมรอบที่ใช้หาจังหวะและเปรียบเทียบตำแหน่ง [ดัชนีรอบทดลอง](evidence/2026-12-14-road-live-bonus/trial-index.json)

ทดสอบคำสั่งเตรียมชุดใหม่จาก ZIP แล้วใช้พารามิเตอร์ `homing-repeat` ได้ selector 1 เฟรม 416 ใช้เฟรม 420 และ AI ช่อง 7 ได้ธงคืนสู่ทางเฟรม 519 ทั้ง DOSBox และโปรแกรม DOS คืน 0 [รายงานชุดที่เตรียมใหม่](evidence/2026-12-14-road-live-bonus/clean-repro.json)

## รอบทดลองที่เบี่ยงและขอบเขตการสรุป

- รุ่นแรกของโพรบใช้ `add edx, mode` ใน GNU as ซึ่งอ่านหน่วยความจำแทนการบวกแอดเดรสของบล็อกอินพุต ทำให้ DOSBox รายงาน illegal write แก้ที่เครื่องมือเป็น `add edx, offset mode` [รายงานก่อนแก้](evidence/2026-12-14-road-live-bonus/first-invalid-probe.json) · [log](evidence/2026-12-14-road-live-bonus/first-invalid-probe-log.txt)
- รอบกริดที่หน่วงคันเร่ง 5 เคยจบด้วยโปรแกรม DOS คืน 32 และ illegal read ก่อนบันทึก trace รอบลองซ้ำผ่านและชน AI ช่อง 7 ได้ สาเหตุของรอบที่ล้มยังไม่ยืนยัน [รอบที่ล้ม](evidence/2026-12-14-road-live-bonus/early-grid-failure.json) · [รอบลองซ้ำ](evidence/2026-12-14-road-live-bonus/grid-homing-repeat/report.json)
- รอบตั้งแนวจากกริดชนิดแรกพลาดกล่องเนื่องจากรถอยู่ด้านข้างประมาณ −39 ถึง −43 ขณะขึ้นมาถึงกล่อง กรอบสัมผัสด้านขวาสุดของรถอยู่ที่พิกัดอ้างอิง −45 เมื่อรวมความกว้างรถแล้ว จึงทดลองตั้งเป้าเยื้องเข้าฝั่งกล่องด้วย `--lane-offset -38` และได้ตัวอย่างรับกล่องจากกริด
- ชุดนี้ยืนยันผลใน Scotland ฝั่ง DOSBox หนึ่งกล่องและช่วงเวลาตาม trace ขอบเขตของผลฝั่ง native ดูจากตารางเดิมที่อ่านตำแหน่งกล่องทั้งสองได้ แต่ยังไม่มีกรอบสัมผัสสำหรับ ID `0x001B` [ตารางรายเคสและบัญชี native](2026-12-14-road-object-case-catalog.md)
