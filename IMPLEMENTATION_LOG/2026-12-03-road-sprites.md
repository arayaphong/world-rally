# วิธีอ่านภาพสไปรต์ ฉากหลัง และพื้นผิวของ ROAD

3 ธันวาคม 2026 (Asia/Bangkok) · คำค้น sprite, MAW, RAW, DAT, mhwanh, CARS.MAW, HERO0A.MAW, OBJS00.MAW, TEXT00.MAW, LOGO.DAT, palette, stride, row pitch

ไฟล์ใต้ `wrf/` เก็บภาพรถ คนขับ วัตถุ พื้นผิว และฉากหลังเป็นดัชนีสี คู่มือนี้ใช้ไฟล์ที่พบตอนเข้า Scotland ในชุด `WorldRal/ROAD.EXE` หลังแพตช์ SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` การรันพบ `OBJS00.MAW`, `TEXT00.MAW`, `BLOX00.RAW` และ `SKY00AP1/2.RAW` ก่อน `CARS.MAW` แล้วเปิด `HERO0A.MAW` ถึง `HERO7A.MAW` กับ `HERO0B.MAW` [การโหลดทรัพยากร](IMPLEMENTATION_LOG/docs/subsystems/resource-loading.md) · [ลำดับเปิดไฟล์](../logs/re-knowledge-phase-1-open.trace#L137)

## นามสกุลและโครงสร้างไฟล์ภาพที่ยืนยันแล้ว

- **`.MAW`** พบในคลังภาพตัวรถ คนขับ วัตถุ และพื้นผิว เช่น `CARS.MAW` และ `HERO0A.MAW` ที่ใช้ตำแหน่งฟิลด์ขนาดและจุดเริ่มพิกเซลต่างกัน [วิธีถอดภาพในฉากแข่ง](#read-images)
- **`.RAW`** พบในภาพพื้นและฉากหลัง เช่น `BLOX00.RAW` กับ `SKY00AP1.RAW` รวมถึงภาพฉากเปิด `wrf/LOGO/SPLIT.RAW` ตัวอย่างเหล่านี้มีฟิลด์ความกว้างและความสูง พาเลต และดัชนีพิกเซล [โครงสร้างภาพฉากเปิด](IMPLEMENTATION_LOG/docs/scenes/README.md)
- **`.DAT`** ไฟล์ `WorldRal/LOGO/LOGO.DAT` เก็บระเบียนโลโก้ MicroProse และ Team17 เริ่มที่ `0x0000` และ `0x4544` แต่ละระเบียนอ่านขนาดเป็น unsigned 16 บิต little-endian สองค่า ตามด้วยพาเลต RGB 768 ไบต์และพิกเซลที่ +772 ตรวจไฟล์ SHA-256 `5da3992b8dd44da72d38b25dfb012dca00b08be02920d880ab79d98656e22ad9` แล้วได้ขนาด 320 × 53 และ 320 × 140 พร้อมขอบเขตระเบียนที่ตรงกับขนาดไฟล์ [หลักฐานภาพโลโก้](IMPLEMENTATION_LOG/docs/evidence.md#scenes)

<a id="read-images"></a>

## วิธีถอดไบต์ในไฟล์เป็นภาพ

1. **หาต้นระเบียนภาพ** ใช้ตารางด้านล่างเลือกวิธีเดินเฟรมตามชนิดไฟล์ ไฟล์ภาพเดี่ยวเริ่มที่ไบต์ 0 ส่วนคลังวัตถุและพื้นผิวมีตารางออฟเซ็ต
2. **อ่านความกว้างและความสูง** สำหรับระเบียนที่ขึ้นต้นด้วย `mhwanh` อ่าน `w` และ `h` ที่ +8 และ +10 เป็น unsigned 16 บิต big-endian สำหรับ HERO อ่านที่ +0 และ +2 ด้วยชนิดเดียวกัน เครื่องหมาย `+` ในส่วนนี้นับจากต้นระเบียน
3. **อ่านดัชนีพิกเซล** เริ่มที่ออฟเซ็ตของชนิดไฟล์นั้นแล้วอ่าน `w × h` ไบต์ รูปเรียงจากซ้ายไปขวาและบนลงล่าง แถว `y` เริ่มที่ `pixel_offset + y × w` เมื่อเริ่มนับแถวจาก 0
4. **ใส่พาเลตและส่งออก** ไบต์พิกเซลค่า `i` ใช้ RGB สามไบต์ที่ตำแหน่ง `3 × i` ในพาเลต หากใช้ Pillow ให้สร้างภาพโหมด `P` ขนาด `(w, h)` ด้วย `Image.frombytes` แล้วใส่พาเลตด้วย `putpalette` และบันทึก PNG เพื่อเก็บดัชนีสีเดิม

| ไฟล์ใต้ `wrf/` | ต้นระเบียนและตำแหน่งพิกเซล | พาเลตและตัวอย่างภาพ |
| --- | --- | --- |
| `DATA/CARS.MAW` | เริ่มเฟรมแรกที่ 0 อ่านพิกเซลจาก +12 แล้วข้ามตารางกำกับ `6 × h` ไบต์ต่อท้ายพิกเซลเพื่อไปเฟรมถัดไป พบ 27 เฟรม | ใช้พาเลต BLOX สำหรับตัวอย่าง เห็นตัวถัง ล้อ และเครื่องยนต์จากหลายมุม |
| `DATA/HERO[0-7][AB].MAW` | เริ่มเฟรมแรกที่ 0 อ่านพิกเซลจาก +4 เฟรมถัดไปเริ่มทันทีหลังพิกเซล ตรวจทั้ง 16 ไฟล์ได้ไฟล์ละ 27 เฟรม เฟรมแรกของ `HERO0A.MAW` กว้าง 61 สูง 22 | ใช้พาเลต BLOX สำหรับตัวอย่าง เห็นคนขับและโครงด้านบนของรถ |
| `OBJS/OBJS00.MAW` | ไบต์ 0–3 เก็บจำนวน 29 แบบ little-endian 32 บิต ตามด้วยออฟเซ็ตชนิดเดียวกันทั้ง 29 ตัว บวกฐาน `0x78` กับออฟเซ็ตเพื่อหาต้นระเบียน แล้วอ่านพิกเซลจาก +800 | อ่านพาเลต RGB 768 ไบต์จาก +32 ของแต่ละระเบียน ภาพตัวอย่างเป็นป้ายร้านและโคมไฟ |
| `TEXT/TEXT00.MAW` | ไบต์ 0–3 เก็บจำนวนช่อง 32 แบบ little-endian 32 บิต ตามด้วยออฟเซ็ตชนิดเดียวกัน ในชุดนี้มี 20 ค่าก่อน `0xFFFFFFFF` บวกฐาน `0x198` กับแต่ละออฟเซ็ตแล้วอ่านพิกเซลจาก +72 | ใช้พาเลต BLOX สำหรับตัวอย่าง เห็นผนัง หน้าต่าง และมุมตึก |
| `BACK/BLOX00.RAW`, `BACK/SKY00AP1.RAW`, `BACK/SKY00AP2.RAW` | แต่ละไฟล์มีภาพเดียวที่เริ่มจาก 0 ฟิลด์สีที่ +12 เป็น unsigned 16 บิต big-endian ค่า 256 และพิกเซลเริ่มที่ +800 | อ่านพาเลต RGB 768 ไบต์จาก +32 BLOX ขนาด 640 × 512 เป็นแผ่นภาพพื้น ผนังและน้ำ ส่วน SKY ขนาด 320 × 100 เป็นภาพฉากหลัง [บทเรนเดอร์](IMPLEMENTATION_LOG/docs/scenes/road/rendering.md) |

ตัวอย่างรถ คนขับ และพื้นผิวใช้พาเลตจาก `BLOX00.RAW` ที่โหลดในสนามเดียวกันเพื่อให้เห็นรูปภาพ การเลือกพาเลตของรูทีนวาดแต่ละภาพขณะรันยังไม่ได้ตรวจ ความหมายของชื่อรุ่น A/B ในชุด HERO ยังเปิดอยู่

### ตัวอย่างอ่านเฟรมแรกของ CARS.MAW

อ่านขนาด 130 × 38 แล้วนำไบต์ 12 ถึง 4,951 ไปสร้างภาพโหมด `P` ขนาด 130 × 38 ตารางกำกับแถวเริ่มที่ไบต์ 4,952 และกินพื้นที่ 228 ไบต์ เฟรมถัดไปขึ้นต้นด้วย `mhwanh` ที่ไบต์ 5,180 (`0x143C`) เมื่ออ่านเฟรมใดก็ตาม ให้หาเฟรมถัดไปด้วย `frame_offset + 12 + w × h + 6 × h`

ตารางกำกับถอดได้เป็น unsigned 16 บิต little-endian สามค่าต่อแถว ตรวจแล้วทั้ง 1,325 แถวมีผลรวมเท่ากับความกว้าง และไบต์ริมซ้ายกับริมขวาตามค่าสองข้างเป็นศูนย์ จึงสอดคล้องกับตารางช่วงซ้าย ระยะวาด และช่วงขวา การใช้ตารางโดยรูทีนวาดจริงยังไม่ได้ตรวจ

ภาพทดสอบที่เริ่มอ่านพิกเซลจาก +32 เลื่อนจุดเริ่มต้น 20 ไบต์ และภาพทดสอบที่ใช้ stride `w + 6` เลื่อนต้นแถวสะสม `6 × y` ไบต์จนภาพเฉียง การอ่านจาก +12 ด้วย stride `w` ตรงกับภาพที่ถอดได้และขอบเขตครบทั้ง 27 เฟรม

## คำสั่งถอดภาพเป็น PNG

ใช้ Python 3 กับ Pillow จากรากโฟลเดอร์ชุดพร้อมเล่น คำสั่งอ่านไฟล์เกม ตรวจขอบเขตระเบียน แล้วพิมพ์พาธของโฟลเดอร์ชั่วคราวที่เก็บ PNG ตัวอย่าง

```sh
sha256sum wrf/DATA/{CARS,HERO0A,HERO0B}.MAW wrf/OBJS/OBJS00.MAW \
    wrf/TEXT/TEXT00.MAW wrf/BACK/{BLOX00,SKY00AP1,SKY00AP2}.RAW
sprite_preview_dir=$(mktemp -d)
python3 - "$sprite_preview_dir" <<'PY'
from pathlib import Path
from struct import unpack_from
import sys

from PIL import Image

root = Path("wrf")
output = Path(sys.argv[1])
preview_palette = (root / "BACK/BLOX00.RAW").read_bytes()[32:800]

def preview(name, data, pixel_offset, width, height, colors):
    pixels = data[pixel_offset:pixel_offset + width * height]
    image = Image.frombytes("P", (width, height), pixels)
    image.putpalette(colors)
    image.save(output / f"{name}.png")

for name in ("BLOX00", "SKY00AP1", "SKY00AP2"):
    data = (root / "BACK" / f"{name}.RAW").read_bytes()
    assert data[:6] == b"mhwanh"
    width, height, color_count = unpack_from(">3H", data, 8)
    assert color_count == 256 and len(data) == 800 + width * height
    preview(name, data, 800, width, height, data[32:800])

cars = (root / "DATA/CARS.MAW").read_bytes()
offset = count = rows = 0
while offset < len(cars):
    assert cars[offset:offset + 6] == b"mhwanh"
    width, height = unpack_from(">2H", cars, offset + 8)
    pixels = offset + 12
    trailer = pixels + width * height
    if count in (0, 9, 18):
        preview(f"car-{count}", cars, pixels, width, height, preview_palette)
    for row in range(height):
        left, middle, right = unpack_from("<3H", cars, trailer + 6 * row)
        assert left + middle + right == width
        start = pixels + row * width
        assert not any(cars[start:start + left])
        assert not any(cars[start + width - right:start + width])
    offset = trailer + 6 * height
    count += 1
    rows += height
assert (offset, count, rows) == (len(cars), 27, 1325)

hero_files = sorted((root / "DATA").glob("HERO[0-7][AB].MAW"))
assert len(hero_files) == 16
for path in hero_files:
    data = path.read_bytes()
    offset = count = 0
    while offset < len(data):
        width, height = unpack_from(">2H", data, offset)
        assert width and height
        if path.stem == "HERO0A" and count in (0, 4):
            preview(f"hero-{count}", data, offset + 4, width, height, preview_palette)
        offset += 4 + width * height
        count += 1
    assert (offset, count) == (len(data), 27)

for filename, base, pixel_offset, expected in (
    ("OBJS/OBJS00.MAW", 0x78, 800, 29),
    ("TEXT/TEXT00.MAW", 0x198, 72, 20),
):
    data = (root / filename).read_bytes()
    slots, = unpack_from("<I", data)
    offsets = []
    for relative in unpack_from(f"<{slots}I", data, 4):
        if relative == 0xFFFFFFFF:
            break
        offsets.append(base + relative)
    assert len(offsets) == expected
    for number, (start, end) in enumerate(zip(offsets, offsets[1:] + [len(data)])):
        assert data[start:start + 6] == b"mhwanh"
        width, height = unpack_from(">2H", data, start + 8)
        assert start + pixel_offset + width * height == end
        if number < 3:
            colors = data[start + 32:start + 800] if base == 0x78 else preview_palette
            preview(f"{Path(filename).stem}-{number}", data,
                    start + pixel_offset, width, height, colors)
PY
printf '%s\n' "$sprite_preview_dir"
```

ผลที่คาดคือ PNG แบบดัชนีสี 14 ไฟล์ ตัวอย่างสำหรับเทียบคือ `car-0.png` ขนาด 130 × 38, `hero-0.png` ขนาด 61 × 22, `OBJS00-0.png` ขนาด 80 × 55, `TEXT00-0.png` ขนาด 64 × 224, `BLOX00.png` ขนาด 640 × 512 และ `SKY00AP1.png` กับ `SKY00AP2.png` ขนาด 320 × 100

รันคำสั่งแล้วได้ครบ 14 ไฟล์ เปิด PNG ตัวอย่างทั้งเจ็ดรายการข้างต้นด้วย Pillow อีกครั้ง ทุกไฟล์เป็นโหมด `P` ขนาดตรงตามที่ระบุ และเมื่อใช้ `Image.tobytes()` ได้ดัชนีสีตรงกับช่วง `w × h` ไบต์ในไฟล์เกมทุกไบต์

รุ่นตัวอย่าง `CARS.MAW` มี SHA-256 `dbf10aaa8602fb106915c254ee8a9e4505914e977a0cc82359079823d6bc6359`, `HERO0A.MAW` คือ `6d834db71975db687ae83ee5a3bcc85fa1c101d8f2cd852b21bc455495c7298c`, `HERO0B.MAW` คือ `98521b6ed3c4fc2d3ceae3e8c9fbe1d031a5e360f9eb5d17b7df7f6d28897ea7`, `OBJS00.MAW` คือ `ed540fc5c93b8c3ce4f7e7cb8c445a173790cf845407bc145d1ad52a248a923f`, `TEXT00.MAW` คือ `6585fd888db099e32fe6ad70ac6e16d9197832df4db6f94f836d2b2a18b6c402` และ `BLOX00.RAW` คือ `61af7b7f13018a8f29890377b72fdb5bbd4a7f71a059c0375cb2e2976f823c0c`

ไฟล์ฉากหลัง `SKY00AP1.RAW` ใช้ SHA-256 `818d5f2e9e5af133fdb946f9a51a5510cf37b365a3d6627cd362e47566b66d49` และ `SKY00AP2.RAW` ใช้ `52b2d699a4287b15425cf2fad8307c832ee970570dc72ecf968487a9a5360df0`

## อัปเดตคลังความรู้ใน IMPLEMENTATION_LOG/docs/

[บทเรนเดอร์](IMPLEMENTATION_LOG/docs/scenes/road/rendering.md) ระบุภาพที่ถอดได้จากไฟล์สนาม สรุปขั้นตอนอ่านดัชนีพิกเซล และเชื่อมไปยังรูปแบบ `LOGO.DAT` ของฉากเปิด [ภาคผนวกโครงสร้างไฟล์ภาพ](IMPLEMENTATION_LOG/docs/evidence.md#image-formats) เก็บวิธีเดินระเบียน ตำแหน่งพิกเซล พาเลต และคำสั่งถอด PNG ตัวอย่างเจ็ดไฟล์สำหรับตรวจซ้ำจากชุดพร้อมเล่น

ใช้ [ส่วนต่างเอกสาร](2026-12-03-road-sprites-docs.patch) กับชุด `IMPLEMENTATION_LOG/docs/` ที่คอมมิต `3fe0c26` ด้วย `patch --batch --forward -p1 < IMPLEMENTATION_LOG/2026-12-03-road-sprites-docs.patch` จากรากของชุดเอกสาร ทดสอบใช้ส่วนต่างกับสำเนาแล้วเอกสารตรงกับโฟลเดอร์งานทุกไฟล์ ตรวจด้วย `python3 scripts/verify_re_knowledge_docs.py --phase 4 --docs docs` ผ่าน 9 หน้าและ 64 ลิงก์ภายใน คำสั่งในภาคผนวกสร้าง PNG ครบเจ็ดไฟล์ ขนาดและดัชนีพิกเซลตรงกับช่วงไบต์ต้นทาง พาเลตใน PNG ตรงกับตารางที่เลือกตามแต่ละรูปแบบ

เผยแพร่เอกสารสองไฟล์ด้วย `git push origin main` แล้วตรวจด้วย `git ls-remote --exit-code --heads origin main` ได้ `9dde5717b6d7e380b0a75fab7d6742aefa2d5a34` [คอมมิตบน GitHub](https://github.com/arayaphong/world-rally/commit/9dde5717b6d7e380b0a75fab7d6742aefa2d5a34)

