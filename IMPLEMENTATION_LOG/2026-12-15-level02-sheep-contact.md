# LEVEL02 แกะกระเด็นหลังรถชนหรือไม่

15 ธันวาคม 2026 · อ่าน [การชนวัตถุเคลื่อนที่](2026-12-15-road-moving-rivals.md) รอบ grid1/02-x230 ซ้ำจาก [BONUS.OUT.gz](evidence/2026-12-15-road-moving-rivals/recorded/grid1/02-x230/BONUS.OUT.gz) ของ ROAD.EXE รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ใช้ [ภาพเฟรม 1776](evidence/2026-12-15-road-moving-rivals/recorded/grid1/02-x230/moving.png) จาก VGA 320×200 และ [จุดสัมผัส M00000](evidence/2026-12-15-road-moving-rivals/catalog/moving-frames.csv) ของรถช่อง 0

| เฟรม | sprite | สถานะ | ข้างดิบ | สูงดิบ | ระยะตามสนาม |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1775 | 5 | 255 | 680 | −35 | 5696 |
| 1776 | 5 | 1 | 680 | −35 | 5696 |
| 1777 | 6 | 2 | 678 | −40 | 5696 |
| 1778 | 6 | 2 | 675 | −55 | 5728 |
| 1779 | 6 | 2 | 675 | −60 | 5736 |
| 1780 | 6 | 2 | 674 | −65 | 5744 |

สรุปว่าแกะกระเด็นขึ้นและไปข้างหน้า ค่าแนวตั้งยิ่งติดลบยิ่งสูง ชนที่ 0x4C26E แล้วรูทีน [อัปเดตวัตถุ](2026-12-07-road-moving-c.md) ที่ LE 0x56601 เปลี่ยนเป็นภาพเคลื่อนไหวสถานะ 2 จากนั้น 0x5674C คำนวณวิถีโค้ง ติดตามด้วยตำแหน่งและความสูงต้นวิถี −40 ที่ +0x1C เพราะช่องรายการเปลี่ยนหลังเรียงระยะ ข้อมูลเก็บเพียงสี่ช่องแรก จึงยืนยันเฉพาะช่วงต้นวิถี ภาพนิ่งเป็นจังหวะชน หลักฐานการลอยมาจากข้อมูลเฟรมถัดไป

ทำซ้ำจากรากโครงการด้วย Python อ่านระเบียนเฟรม 784 ไบต์ วัตถุเริ่มที่ +656 ขนาด 32 ไบต์ต่อช่อง ตำแหน่งข้าง สูง และระยะอยู่ที่ +2, +4, +6 ตามลำดับ

```bash
q=IMPLEMENTATION_LOG/evidence/2026-12-15-road-moving-rivals
PYTHONPATH="$q" python3 -B - <<'PY'
from common import HERE,raw,grid,digest
data=raw(HERE/'recorded/grid1/02-x230','BONUS.OUT')
assert digest(data)=='f58a8382b652fe79ee8609311acc8fb2ca2ce4d74146c57849d12339ce3a52fe'
for r in grid.live.parse(data)[1775:1781]:
    obj,=[o for o in r['objects'] if o['lateral']>660]
    print(r['frame'],*[obj[k] for k in ('id','type','lateral','height','distance')])
PY
```
