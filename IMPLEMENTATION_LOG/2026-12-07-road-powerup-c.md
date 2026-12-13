# ย้ายการเลือกและใช้คำสั่งเสริมของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, power-up, selector, moving object, LE, DOSBox

งาน 13 ย้ายช่วงอ่านคำสั่งเสริมและใช้ผลกับรถหรือตารางวัตถุเคลื่อนที่ บิลด์ใช้งานรวม C จากงาน 1–13 งาน 8 ตั้ง selector จากวัตถุสนาม และงาน 14 รับตัวนับกับธงหลังช่วงนี้ [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [งานตรวจวัตถุสนาม](2026-12-07-road-object-contact-c.md)

## ขอบเขตและหลักฐาน

ตรวจ ROAD รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 32 บิตฐาน 0 ลูปรถเรียกจาก LE `0x501D1` ไป `0x52A4C` โดย `ESI` ชี้รถและ `EBP` ถือ flags ช่วง dispatch ถึง `POPAD` ที่ `0x52F23` แล้วเข้าช่วงอัปเดตตัวนับที่ `0x52F24` [หลักฐาน REA](evidence/2026-12-07-road-powerup-c/rea-powerup-bundle.json) · [assembly และดัชนีทางเรียก](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

| ช่วง | Evidence ID และข้อมูลที่อ่าน |
| --- | --- |
| ตัวเลือกและผลของทุกแขนง | `ev_fcb77855b7d44e5153e89c845924954ec601e78d1c82dbd0d57e1f25b0efb29a` อ่าน 1,240 ไบต์จาก file `0x6084C` รวมตารางกระโดด 9 ช่องที่ LE `0x52A96` |
| จัดรายการวัตถุ | `ev_fbaf8082a0de97922e5f142605d6fe90b347b36915199a58b538eb36aa460992` อ่าน 356 ไบต์จาก file `0x6491C` รวมตัวช่วยเลื่อนรายการ LE `0x56B1C` และตัวช่วยวนพิกัดกับเรียงวัตถุ `0x56B6F` |
| เสียงใช้คำสั่ง | `ev_d2add745daa720ed24dcee238c02f9a5e0810dea518a7b36236bd524cd67e452` อ่าน 52 ไบต์จาก file `0x31B6E` ตัวช่วยเขียนคำสั่งเสียงในระเบียนรถเมื่อบิตผู้เล่นใน `EBP` เปิด |

ถ้า signed `รถ+0x10C > 0` ให้เคลียร์บิตขอใช้ `0x10000` ใน `รถ+0xCC` และคง selector ไว้ เมื่อบิตเปิดจึงอ่าน `รถ+0x114` และคืนเป็น `FFFFFFFFh` ก่อนทำคำสั่ง ถ้า selector ต่างจาก `−1` และเป็นผู้เล่น จะเขียน ID `0x33`, pitch `0x116`, pan `0` และ level `0x37` ที่ `รถ+0x124..0x12A` เสียงส่งเป็นพารามิเตอร์ให้ระบบเสียงของเกม [ซอร์ส C](../tools/decomp/src/dos/road_powerup.c)

| Selector | ผลที่ตรวจจาก LE และย้ายเป็น C |
| --- | --- |
| `−1` และ `7` | ไม่มีผลคำสั่งต่อรถหรือวัตถุ ทาง `7` ยังเข้าทางเขียนพารามิเตอร์เสียงของผู้เล่น |
| `0` | สร้างวัตถุสถานะ 3 จาก ID ฐาน `0x5A2F4` ที่พิกัดรถลบหนึ่ง และใช้ความเร็วรถบวก `0x40000` |
| `1` | ค้นรถทั้งแปดคันที่อยู่หน้า origin `รถ+0x24 + 1` ในช่วงรวมขอบ `0x30..0x320` รองรับรอยต่อสนาม และใช้ช่องที่ตรวจทีหลังเมื่อระยะเท่ากัน เขียนระยะกับตัวชี้เป้าที่ `0x52CCC/0x52CD0` สร้างวัตถุสถานะ 4 จาก ID ฐานบวก 4 ที่ตำแหน่งรถผู้ใช้ แล้วใช้พิกัดข้างและความสูงของรถเป้า ถ้าไม่พบเป้าจะใช้ข้อมูลจากรถผู้ใช้และระยะ `0x320` |
| `2` และ `5` | เพิ่ม word `รถ+0x118` ทีละ `0x1C2` หรือ word `+0x11C` ทีละ `0x2BC` ตามลำดับ คงการล้นที่ความกว้าง 16 บิต |
| `3` | สร้างวัตถุประจำที่สถานะ 5 จาก ID ฐานบวก 9 ที่ตำแหน่งรถลบหนึ่ง เขียนพารามิเตอร์เป็น 0 |
| `4` | คืน selector `4` ระหว่างรอ เมื่อรถไม่มีบิต `0x6000000` และ word `0x5294C` เป็น `FFFFh` ให้เขียนสล็อตรถ ตั้งเวลา `0x78` ที่ `0x5294E` และคืน selector เป็น `FFFFFFFFh` |
| `6` | เมื่อ signed word `0x52F0D < 4` เพิ่มตัวนับกลุ่มและสร้างวัตถุแบบ `0` ได้สูงสุดเจ็ดตัว ใช้ signed word ที่ `0x52F13` ตามลำดับ `300, −300, 200, −200, 100, −100, 0` และเลื่อนตัวชี้ `0x52F0F` ตามจำนวนที่สร้าง |

วัตถุใช้ระเบียนขนาด 32 ไบต์จาก LE `0x570B4` ค่า offset ของ descriptor อ่านจาก word ที่ `0x35916 + ID × 0x520` แล้วอ่านครึ่งหนึ่งของขนาดจาก word ที่ `0x3EDB6 + offset + 2` ตำแหน่งข้างใช้พิกัดรถบวก 400 ส่วนความสูงใช้ส่วนจำนวนเต็มแบบ signed ของ `รถ+0x7C + รถ+0x70 − รถ+0x60 − รถ+0x78` หักครึ่งขนาดจาก descriptor และค่าที่แต่ละทางกำหนด `40/15/18` สำหรับ selector `0/1/3` ตามลำดับ [ตัวเชื่อมกับตัวจัดรายการ LE](../tools/decomp/src/dos/road_powerup_abi.S)

### ขอบเขตความจุของรายการ

ตัวช่วย LE ที่ `0x56B1C` เลื่อนรายการทางขวาถึงระเบียนสุดท้ายและไม่ได้ตรวจว่าท้ายรายการมีตัวคั่นครบ C จึงตรวจรายการให้พบสองระเบียนที่ ID เป็น `FFFFh` และระยะเป็น `FFFFFFFFh` ก่อนเรียกตัวช่วย และอนุญาตให้สร้างได้เท่าจำนวนช่องหลังตัวคั่นตัวที่สอง ชุด DOSBox ซึ่งอ่านก่อนป้อนข้อมูลทดสอบพบตัวคั่นดังกล่าวครบ 256 ช่องตอนเริ่ม Scotland กรณีเต็มหรือหายไปหนึ่งตัวคั่นจะใช้คำสั่งและคิวเสียงตามขั้นปกติ แต่ไม่เลื่อนตาราง ในกรณี selector อยู่นอกช่วง `−1..7` C เคลียร์ selector ตามขั้นปกติและจบ dispatch โดยไม่กระโดดผ่านตาราง [รายการที่อ่านจาก Scotland](evidence/2026-12-07-road-powerup-c/scotland-initial-objects.bin.gz) · [ผลทดสอบขอบเขต](evidence/2026-12-07-road-powerup-c/powerup-limits-report.json)

## บิลด์และแพตช์

GCC i386 แบบ freestanding และ GNU Binutils รักษา `PUSHAD` ที่ LE `0x52A4C` แล้วเปลี่ยนเจ็ดไบต์ที่ `0x52A4D` (file `0x60E4D`) จาก `83 BE 0C 01 00 00 00` เป็น `E9 3A 9D 14 00 90 90` ไปตัวเชื่อมที่ `0x19C78C` และ C ที่ `0x19C8EA` ส่งต่อไป `POPAD` เดิมที่ `0x52F23` ตัวบิลด์เพิ่มพื้นที่ 1,207 ไบต์รวมไบต์จัดแนว 3 ไบต์และคงจำนวนหน้า 413 กับ fixup 4,613 จุด บิลด์ใช้งาน SHA-256 `c00d7855adc16561f4f0b52c67abcf578e419bc60e5af6d3894888898e588127` [สคริปต์บิลด์](../tools/decomp/tools/build_road_powerup.py) · [ไบต์และแฮช](evidence/2026-12-07-road-powerup-c/release-patch.json) · [assembly หลังบิลด์](evidence/2026-12-07-road-powerup-c/powerup-payload.asm)

## ผล DOSBox

โพรบเข้าในฉากหลังโหลด Scotland เก็บรายการจากเกมก่อนป้อน `POWERUP.IN` แล้วเรียก `0x52A4C` และวัดหลัง `POPAD` ก่อนตัวนับทำงาน ข้อมูลแต่ละกรณียาว 10,844 ไบต์ มี header 28 ไบต์ รถแปดระเบียน และตารางวัตถุ 256 ระเบียน ผลแปลงตัวชี้รถเป็นออฟเซ็ต LE และตรวจ dword หลังตารางด้วยค่าทดสอบ `D00DFEEDh` [โพรบ](../tools/decomp/tests/road_powerup_probe.S) · [สคริปต์ทดสอบ](../tools/decomp/tools/check_road_powerup_dosbox.py)

- **เทียบกับ LE 26/26 กรณี** ค่าดิบตรงกัน 281,944 ไบต์ SHA-256 `b6f1b15c1df859398cca804d97ce43a934247de796c9a0f2a92575145e17d59e` ครอบคลุม selector ทั้งเก้าค่า การรอใช้ ตัวนับ การหาเป้าทั้งสองขอบและข้ามเส้น และการสร้างวัตถุเจ็ดตัว [ผล C](evidence/2026-12-07-road-powerup-c/powerup-c-report.json) · [ผล LE](evidence/2026-12-07-road-powerup-c/powerup-le-report.json) · [อินพุต](evidence/2026-12-07-road-powerup-c/powerup.in.gz) · [ผลดิบ](evidence/2026-12-07-road-powerup-c/powerup.out.gz)
- **ทดสอบขอบเขตบิลด์ C 7/7 กรณี** เมื่อรายการเต็ม selector `0,1,3,6` คงระเบียนเดิมทั้งหมด เมื่อเหลือสองช่อง selector `6` สร้างสองระเบียนและคงตัวคั่นไว้ที่ช่อง 254 และ 255 กรณีตัวคั่นหายหรือ selector เกินช่วงไม่เปลี่ยนตาราง ค่า `D00DFEEDh` คงอยู่ครบ [รายงาน](evidence/2026-12-07-road-powerup-c/powerup-limits-report.json) · [อินพุต](evidence/2026-12-07-road-powerup-c/limits.in.gz) · [ผลดิบ](evidence/2026-12-07-road-powerup-c/limits.out.gz)
- **บิลด์รวมขับและส่งผลให้ RALLY** ขับ Scotland ถึงรอบ 1/4 เร่งถึง 130 กม./ชม. เบรกจนหยุด และตรวจการเลี้ยวจาก trace 95 ตัวอย่าง ในชุดเริ่มจากรอบ 4 มีรถจบครบแปดคัน ผู้เล่นอันดับ 8 เวลา 560 tick RALLY รับ 219 ไบต์ตรงกับ ROAD ทั้งทางจบปกติและ `QUIT` ภาพก่อนเปลี่ยนฉากขนาด 320×200 พิกเซลคือเฟรม 3583 เวลา 51.123 วินาทีใน AVI ชุดจบ [รายงานขับ](evidence/2026-12-07-road-powerup-c/powerup-driving-report.json) · [รายงานจบ](evidence/2026-12-07-road-powerup-c/finish-report.json) · [พิกัดเฟรม](evidence/2026-12-07-road-powerup-c/finish-frame.json) · [ภาพจบ](evidence/2026-12-07-road-powerup-c/scotland-finished.png) · [รายงาน QUIT](evidence/2026-12-07-road-powerup-c/quit-report.json)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` การขับและการทดสอบจบใช้ X11 ส่วนการอ่านเฟรมใช้ FFmpeg กับ Pillow ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/powerup-c/recheck

python3 -B tools/decomp/tools/build_road_powerup.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_powerup_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_powerup_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/POWERUP.OUT" "$out/cases-le/dosbox/POWERUP.OUT"
python3 -B tools/decomp/tools/check_road_powerup_dosbox.py "$game" "$dosbox" "$handoff" "$out/limits" --limits
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --powerup
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือรายงานเทียบ 26 กรณีและ `cmp` คืนศูนย์ รายงานขอบเขตผ่าน 7 กรณี ผลขับมีเฟรมและ trace และผลจากทางจบกับ QUIT ตรงกับที่ RALLY รับทั้ง 219 ไบต์ หลักฐาน `.gz` อ่านไฟล์ดิบด้วย `gzip -dc`
