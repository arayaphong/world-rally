# ไอเท็มติดตามใน DOSBox เมื่อไม่มีเป้า รถคันอื่นตัดหน้า และเป้ามีโล่

14 ธันวาคม 2026 (Asia/Bangkok) · `gameplay` · คำค้น `ROAD.EXE`, `LEVEL00`, selector 1, ID 23, homing, no target, protection, `0x52B81`, `0x568EE`, `0x4C5CE`

ทดสอบในฉากแข่ง Scotland จากการขับเก็บกล่องแล้วกดใช้ไอเท็ม 1 ผ่านปุ่มของเกม เมื่อลูกไม่มีเป้ามันยังวิ่งไปข้างหน้าและทำให้รถที่เข้ากรอบหยุดได้ ลูกที่ล็อก AI ช่อง 7 ทำให้ AI ช่อง 1 ที่ตัดหน้าหยุดก่อน แล้วทำให้ช่อง 7 หยุดด้วย ส่วนเป้าที่มีโล่ตอนสัมผัสไม่เข้าภาวะคืนสู่ทางและยังขับต่อ ทั้งหมดอ่านจากคู่สัมผัสและสถานะรถจริงในลูปของ DOSBox [ผลไม่มีเป้าแล้วมีรถผ่าน](evidence/2026-12-14-road-homing-cases/no-target-crossing/report.json) · [ผลรถตัดหน้า](evidence/2026-12-14-road-homing-cases/interceptor/report.json) · [ผลเป้ามีโล่](evidence/2026-12-14-road-homing-cases/protected/report.json)

## การจัดเงื่อนไขและผลจากรถทั้งแปดคัน

ใช้ `ROAD.EXE` รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` กับ DOSBox Staging `0.83.1 (8888e)` และบล็อก Scotland 219 ไบต์ SHA-256 `1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a` ผู้เล่นอยู่ช่อง 0 ทุกครั้ง รอบจากกริดใช้คันเร่งและเลี้ยวจากตำแหน่งออกตัว ส่วนสองรอบไม่มีเป้าเริ่มรถผู้เล่นใกล้กล่องเดิมหลังไฟเขียวแล้วขับผ่านกล่อง โพรบจัดเฉพาะสถานะรถตามตาราง โดยเกมคำนวณเป้า สร้างลูก อัปเดตพิกัด และตรวจการสัมผัสเอง [แหล่งบล็อกส่งต่อ](2026-12-06-road-c-entry.md) · [เครื่องมือเก็บกล่องรอบก่อน](2026-12-14-road-live-bonus.md)

| กรณี | เงื่อนไขทดลอง | ผล |
| --- | --- | --- |
| เป้าปกติจากกริด | ตำแหน่งและสถานะรถตามที่เกมอัปเดต | ใช้เฟรม 419 เกมล็อก AI ช่อง 7 จากช่องว่าง 463 หน่วย วัตถุชนช่อง 7 เฟรม 517 และความเร็ว 434,864 → 0 ในเฟรม 518 [รายงาน](evidence/2026-12-14-road-homing-cases/locked/report.json) |
| ไม่มีเป้า | ก่อนเกมค้นหา ย้าย AI ทั้งเจ็ดไปข้างหน้าที่ระยะเกิน 800 หน่วย | ใช้เฟรม 202 ตัวชี้เป้าเป็น `FFFFFFFFh` ลูกวิ่งจากตำแหน่ง 672 ไป 1472 ในช่องด้านข้างเดิม ไม่มีรถได้ธงคืนสู่ทาง เฟรม 380 ลูกเปลี่ยนเป็นเอฟเฟกต์หกชิ้น [รายงาน](evidence/2026-12-14-road-homing-cases/no-target/report.json) |
| ไม่มีเป้าแล้วมีรถเข้าทาง | จัดระยะรถแบบรอบไม่มีเป้า แล้ววาง AI ช่อง 1 เข้าทางลูกหลังปล่อย ก่อนขั้นตรวจสัมผัส ณ เฟรม 379 | ลูกยังมีตัวชี้ `FFFFFFFFh` และระยะเหลือ 4 เมื่อชนช่อง 1 ความเร็วช่อง 1 จาก 238,571 เป็น 0 ในเฟรมถัดไป ลูกยังอยู่ในพูลหลังการสัมผัส และเปลี่ยนเป็นเอฟเฟกต์เฟรม 381 [รายงาน](evidence/2026-12-14-road-homing-cases/no-target-crossing/report.json) · [รอบยืนยัน](evidence/2026-12-14-road-homing-cases/no-target-crossing-repeat/report.json) |
| รถคันอื่นตัดหน้าก่อนถึงเป้า | ให้เกมล็อกเป้าจากกริดตามปกติ หลังปล่อยจึงจัด AI ช่อง 1 เข้าทางลูกก่อนตรวจสัมผัสเฟรม 519 | ลูกล็อกช่อง 7 ตลอด เฟรม 519 ช่อง 1 โดนที่ระยะเหลือ 2 ความเร็ว 488,448 → 0 ในเฟรมถัดไป แล้วช่อง 7 โดนเฟรม 520 และความเร็ว 427,137 → 0 ในเฟรม 521 ลูกเดียวกันเปลี่ยนเป็นเอฟเฟกต์หกชิ้นเฟรม 521 [รายงาน](evidence/2026-12-14-road-homing-cases/interceptor/report.json) · [รอบยืนยัน](evidence/2026-12-14-road-homing-cases/interceptor-repeat/report.json) |
| เป้ามีโล่ | ปล่อยให้เกมเลือก AI ช่อง 7 ตามปกติ แล้วกำหนดตัวนับโล่ของคันที่เลือกเป็น 700 tick หลังล็อก | เมื่อชนเฟรม 529 โล่เหลือ 585 รถเคลื่อนต่อด้วยความเร็ว 427,044 ในเฟรมถัดไปและไม่มีธงคืนสู่ทาง ระเบียนลูกก่อน–หลังสัมผัสตรงกัน เมื่อระยะหมดตามเดิม เกมสร้างเอฟเฟกต์หกชิ้นเฟรม 530 [รายงาน](evidence/2026-12-14-road-homing-cases/protected/report.json) · [รอบยืนยัน](evidence/2026-12-14-road-homing-cases/protected-repeat/report.json) |
| โล่หมดก่อนชน | ตั้งตัวนับของรถเป้าเป็น 1 tick หลังล็อก ใช้เป็นคู่เทียบ | ช่อง 7 มีตัวนับเป็น 0 ตอนชนเฟรม 520 แล้วได้ธงคืนสู่ทางและหยุดในเฟรม 521 ยืนยันซ้ำอีกแนวปล่อยด้วยค่าตัวนับที่ติดลบตอนชน [รายงาน](evidence/2026-12-14-road-homing-cases/shield-expires/report.json) · [รอบยืนยัน](evidence/2026-12-14-road-homing-cases/shield-expires-repeat/report.json) |

ความเร็วในตารางคือค่า fixed-point ดิบที่ `รถ+0x2C` และธงคืนสู่ทางคือ `0x800000` ตัวตรวจพบลูกทับกรอบผู้ยิงในเฟรมปล่อยด้วย ในรอบไม่มีเป้าระยะยังเหลือ 796 ขณะที่ขอบที่จะให้ผลคือ 400 จึงบันทึกได้ว่าลูกสัมผัสกรอบแต่ผู้ยิงไม่ได้รับผล [ร่องรอยคู่สัมผัส](evidence/2026-12-14-road-homing-cases/no-target/HITS.OUT.gz)

![ภาพ VGA 320×200 ตอนผู้เล่นใช้ไอเท็ม 1 โดยไม่มีรถในระยะล็อก](evidence/2026-12-14-road-homing-cases/no-target/use.png)

## แยกเป้าที่ล็อก รถที่โดน และเวลาหมดของลูก

- **ตอนเลือกเป้า** LE `0x52B81` อ่านพิกัดรถทั้งแปดคัน ขอบ 48–800 วัดจากพิกัดผู้ใช้บวก 1 เขียนระยะที่ `0x52CCC` และตัวชี้เป้าที่ `0x52CD0` ก่อนสร้าง ID 23 สถานะ 4 ใน Scotland รอบที่ไม่มีรถเข้าเกณฑ์ได้ระยะเริ่มต้น 800 และตัวชี้ `FFFFFFFFh` [assembly ของตัวเลือกเป้า](evidence/2026-12-14-road-ai-items/stock-routines.asm) · [ผลทดสอบขอบจากรูทีนเดิม](2026-12-07-road-powerup-c.md)
- **ตอนเคลื่อนที่** LE `0x568EE` ลดระยะเหลือทีละ `4 × delta` เมื่อมีเป้า พิกัดตามทางของลูกในช่วงที่วัดเท่ากับพิกัดตามทางของรถเป้าลบระยะเหลือ เมื่อไม่มีเป้า ลูกบวกค่านั้นกับพิกัดเดิม พิกัดด้านข้างของลูกคงที่ในทั้งสิบรอบ [สัญญาอัปเดตวัตถุ](2026-12-07-road-moving-c.md) · [ตัวตรวจสมการจาก trace](evidence/2026-12-14-road-homing-cases/verify_homing.py)
- **ตอนสัมผัส** รูทีนตรวจกรอบของรถทีละคันโดยอ่านรถที่เข้ากรอบตรงหน้าแขนงนั้น หลังกรอบตรง LE `0x4C5CE`–`0x4C5EE` ใช้ระยะเหลือเทียบกับครึ่งหนึ่งของระยะเริ่มต้นแบบปัดเลขคู่ แล้วตรวจโล่ของรถที่สัมผัส ตัวชี้เป้ายังอยู่กับลูกและระเบียนวัตถุยังเหมือนเดิมหลังสัมผัส จึงเกิดผลกับคันที่ตัดหน้าและคันที่ล็อกได้จากลูกเดียวกัน [คำสั่งตรวจสัมผัส](evidence/2026-12-14-road-ai-items/stock-routines.asm) · [trace ก่อน–หลังตรวจ](evidence/2026-12-14-road-homing-cases/interceptor/HOMING.OUT.gz)
- **ตอนหมดเวลา** ในทั้งสิบรอบ ID 23 ยังอยู่ในเฟรมที่ระยะเหลือแตะศูนย์หรือข้ามไปเป็นค่าลบ เลิกเป็นลูกในอัปเดตวัตถุถัดไปและสร้างเอฟเฟกต์สถานะ 6 จำนวนหกชิ้นที่พิกัดระยะเดิม ทั้งรอบมีเป้า ไม่มีเป้า ชนรถ และเป้ามีโล่แสดงลำดับเดียวกัน [ขอบเขตของรูทีนเคลื่อนที่](2026-12-07-road-moving-c.md) · [หลักฐานไม่มีเป้าจนหมดเวลา](evidence/2026-12-14-road-homing-cases/no-target/HOMING.OUT.gz)

## จุดอ่านและวิธีทำซ้ำ

เครื่องมือเพิ่มตัวอ่านข้อมูลใน `ROAD.EXE` สำเนาทดลอง ใช้เส้นทางเดิมจากรอยต่อ `RALLY → ROAD` และเรียกรูทีนของเกมเดิม รายงานแต่ละรอบเก็บแฮชและไบต์ที่เปลี่ยนในสำเนาทดลอง

| จุดอ่าน LE | ข้อมูลที่เก็บ |
| --- | --- |
| `0x501D1` ครอบ CALL ไป `0x52A4C` | ก่อนค้นหาเก็บพิกัดรถทั้งแปด หลังใช้เก็บตัวชี้เป้า ระยะค้นพบ ระเบียนลูกก่อนเคลื่อน และตัวนับโล่เมื่อจัดเงื่อนไข |
| `0x646C3` ครอบ CALL ไป `0x4C26E` | เก็บลูกกับจำนวนเอฟเฟกต์ก่อนและหลังตรวจสัมผัส ส่วนการจัด AI ตัดหน้าทำก่อนเข้ารูทีนนี้ หลังผ่านขั้นตรวจรถชนรถของเฟรมนั้นแล้ว |
| `0x4C4AC` ก่อน CALL ไป `0x23A94` | ระบุรถที่แตะกรอบจาก `EBP` และวัตถุจริงจาก `ESI` เก็บธงและค่าคู่สัมผัสเพื่อตามผลหลังรูทีนคืน |
| `0x6472B` หลังวาดเฟรม | ภาพ VGA 320×200 พร้อม palette ที่จุดรับ ใช้ สัมผัส และเปลี่ยนเป็นเอฟเฟกต์ |

ใช้ Python 3, Pillow สำหรับภาพ, GNU Binutils และ DOSBox ที่อยู่ในโปรเจกต์ รันจากรากโปรเจกต์เพื่อเตรียมชุด WAV และโฟลเดอร์ผลใหม่

```sh
evidence=IMPLEMENTATION_LOG/evidence/2026-12-14-road-homing-cases
dosbox=game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
out=$(mktemp -d "$PWD/build/road-homing.XXXXXX")
archive=World_Rally_Fever_-_Born_on_the_Road_1996.zip
ln -s "$PWD/game/$archive" "$out/$archive"
cp tools/prepare-world-rally/prepare-world-rally.pyz "$out/"
game="$out/reference"
python3 -B "$out/prepare-world-rally.pyz" --output "$game"

homing() {
  name=$1
  shift
  python3 -B "$evidence/check_homing.py" "$game" "$dosbox" "$handoff" "$out/$name" "$@"
}

homing locked --case locked --delay 5 --capture
homing interceptor --case interceptor --delay 5 --capture
homing interceptor-repeat --case interceptor --delay 13 --launch-lane -26 --stage-gap 8 --capture
homing no-target --case no-target --start approach --delay 12 --capture
homing no-target-crossing --case no-target-crossing --start approach --delay 12 --stage-gap 4 --capture
homing no-target-crossing-repeat --case no-target-crossing --start approach --delay 8 --stage-gap 4 --capture
homing protected --case protected --delay 5 --capture
homing protected-repeat --case protected --delay 13 --launch-lane -26 --capture
homing shield-expires --case protected --shield 1 --delay 5 --capture
homing shield-expires-repeat --case protected --shield 1 --delay 13 --launch-lane -26 --capture
python3 -B "$evidence/verify_homing.py"
```

ไอเท็มที่กล่องแจกและเฟรมของการชนอาจเปลี่ยนตามเวลาที่เกมอัปเดต ให้ตรวจว่า `pickup.item` เป็น 1 และ `launch` มีค่าก่อนเทียบผล ถ้าได้ไอเท็มค่าอื่น ให้เลื่อน `--delay` ทีละหนึ่งถึงสองเฟรม ตัวตรวจย้อนหลังทวนแฮชและเงื่อนไขจาก trace ที่บันทึกไว้ทั้งสิบรอบ `LOCK.OUT` มี 144 ไบต์ต่อการปล่อย และ `HOMING.OUT` มี 84 ไบต์ต่อเฟรมหลังปล่อย รูปแบบ `BONUS.OUT`, `HITS.OUT` และ `.VGA` เหมือนรอบกล่องเดิม [ตัวสร้างรายงาน](evidence/2026-12-14-road-homing-cases/check_homing.py) · [ตัวอ่านในฉาก](evidence/2026-12-14-road-homing-cases/homing_probe.S)

เตรียมชุดใหม่จาก ZIP แล้วทดสอบเคสไม่มีเป้าและมีรถเข้าทางซ้ำได้ เกมสร้างลูกแบบไม่มีตัวชี้เป้าเฟรม 202 ชน AI ช่อง 1 เฟรม 371 และรถหยุดในเฟรมถัดไป ก่อนหมดอายุเฟรม 373 [รายงานทำซ้ำจากชุดที่เตรียมใหม่](evidence/2026-12-14-road-homing-cases/clean-repro.json)

รอบแรกของตัวตรวจตีความว่าลูกไม่มีเป้าแล้วจะไม่มีคู่สัมผัสเลย ข้อมูลดิบแสดงว่ากรอบทับผู้ยิงตั้งแต่เฟรมปล่อย แต่ระยะเหลือยังเกินขอบและไม่ได้ตั้งธง จึงแก้เงื่อนไขตรวจให้แยกคู่สัมผัสออกจากผลที่เกิดกับรถตามที่เกมทำ [ผลรอบไม่มีเป้า](evidence/2026-12-14-road-homing-cases/no-target/report.json)
