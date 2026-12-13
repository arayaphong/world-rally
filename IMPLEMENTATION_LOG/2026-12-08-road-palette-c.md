# ย้ายการตั้งพาเลตและเฟดของ ROAD เป็น C

งานที่ 8 ของเฟส 1.3.9 ครอบคลุมพาเลตฉากแข่ง เฟดจากฉากก่อนเข้าสนาม เฟดตอนจบหรือ QUIT และสีพื้นสนามที่เปลี่ยนตามสถานะระหว่างขับ บิลด์ DOS ใช้ C ที่ทางเรียกในลูปแข่งและคืนเข้าทางเขียนผลของบิลด์รวม [เช็กลิสต์วาดภาพ](ROAD_RENDER_C_PLAN.md) · [ซอร์ส C](../tools/decomp/src/dos/road_palette.c) · [ตัวเชื่อม ABI](../tools/decomp/src/dos/road_palette_abi.S)

## หลักฐาน LE และจุดแก้

อ่าน `ROAD.EXE` รุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra แบบ raw x86 และ GNU objdump พิกัดภายใน LE ออบเจ็กต์ 1 ของรุ่นนี้เท่ากับออฟเซ็ตไฟล์ลบ `0xDE00` ค้น CALL/JMP แบบ relative และ immediate ของพอร์ต DAC เพื่อแยกทางของลูปแข่ง จุดเขียนสีอื่นที่เห็นจากการค้นไบต์ เช่น สีแจ้งข้อผิดพลาดที่ `0x1452C` และตัวช่วยส่ง RGB 8 บิต `0x39A/0x6DEB9` มีหลักฐานจากคำสั่งและผลค้นแบบสถิต [คำสั่ง](evidence/2026-12-08-road-palette-c/palette-sites.asm) · [ผลค้นพิกัด](evidence/2026-12-08-road-palette-c/palette-xrefs.json) · [บันทึก REA](evidence/2026-12-08-road-palette-c/rea-bundle.json)

| ส่วน | ออฟเซ็ตไฟล์ | REA Evidence ID |
| --- | --- | --- |
| รอ retrace และพอร์ต DAC | `0xE178` | `ev_d8588468bafbabeb5c5c4888bef731e357afbb4ba4ede2711e1f4e487af41289` |
| อ่าน DAC เฟดเข้า และตั้งพาเลตสนาม | `0x672C4` | `ev_ec02c35af1775f28c31a131945d0b4ab801b009b88deb1d8a41586c5b8e6b321` |
| ตัวนับเฟดออกและการลดค่าสี | `0x67354` | `ev_ee1a4c0605bdd633758f0d5c5a3e18082f6f55ee5ee98e77b55a4804ae4353d6` |
| สีพื้นสนามระหว่างขับ | `0x60EFD` | `ev_322aa54295ac16f0bae49aec1d017143ec8121bcc156cd6c357a011bd0d88cd8` |
| ทางเรียกตอนเข้าสนามและลูปเฟรม | `0x723F6`, `0x72464` | `ev_2bc653befaa2da167b9597e37e9146f8a0efed9bbbaeb694eab0864692ce44bf`, `ev_2cf7a6f5709275398b124f74562753da9968e3fc7e899fe856b752d3c785b8d5` |

| จุดใน LE | ไบต์ก่อน → หลัง | งานที่ C รับช่วง |
| --- | --- | --- |
| `0x64628` | `E8 97 4E FF FF` → `E8 2B C6 13 00` | เฟดภาพก่อนเข้าสนาม |
| `0x6462D` | `E8 D2 4E FF FF` → `E8 3E C6 13 00` | ล้างเฟรมแล้วส่งพาเลตสนาม |
| `0x64632` | `E8 41 BD F9 FF` → `E8 51 C6 13 00` | รอ retrace ก่อนคัดพาเลตสำหรับเฟดออก |
| `0x64637` | `E8 90 55 FF FF` → `E8 64 C6 13 00` | คัดพาเลตไปยังบัฟเฟอร์เฟด |
| `0x64664` | `E8 EB 4E FF FF` → `E8 6B C6 13 00` | อัปเดตตัวนับและเฟดออก |
| `0x530FD` | `66 BA C8 03 B0 C0 EE` → `E9 B6 DB 14 00 90 90` | ส่งสีพื้นสนาม แล้วเข้าช่วงขยับภาพต่อที่ `0x53143` |

เพิ่มโค้ด 665 ไบต์รวม padding ที่ท้าย LE ออบเจ็กต์ 1 ของบิลด์ข้อ 7 SHA-256 `d5dc1d5393417086a03f8ef9aa0013cb45315541812850f2d3673ca0e0a8ec85` ได้ `ROAD.EXE` SHA-256 `f7cbbcf47965947cdd2658f1f19d6d9596b9631ec5d8ee53231cc679aba8d888` [แฮชและรายการแพตช์](evidence/2026-12-08-road-palette-c/patch.json)

## ข้อมูลและพฤติกรรม

- **เฟดเข้า** อ่าน DAC 256 สีลง `0x595CC` ผ่านพอร์ตเลือกดัชนีอ่าน `0x3C7` และพอร์ตองค์ประกอบ `0x3C9` จากนั้นทำ 64 ขั้น แต่ละขั้นอ่านบิต 3 จาก `0x3DA` เพื่อรอ retrace ตั้งดัชนีเขียน `0x3C8` เป็น 0 ส่ง RGB ปัจจุบันครบ 768 ไบต์แล้วลดแต่ละองค์ประกอบ 1 หน่วย ขั้นแรกจึงยังเป็นสีขาเข้า ขั้นที่ 64 เป็นสีดำสำหรับ DAC 6 บิต
- **ตั้งพาเลตสนาม** ล้างดัชนีพิกเซล 64,000 ไบต์ทั้ง VGA ที่ `0xA0000` และบัฟเฟอร์ `D 0x665` รอ retrace แล้วส่ง `0x598CC` จำนวน 768 ไบต์เข้า DAC คัดชุดเดียวกันลง `0x595CC` สำหรับเฟดออก
- **เฟดออก** อ่านสถานะ `W 0x59552` และเพิ่ม `D 0x593E2` จาก `D 0x14200` เมื่ออยู่ในช่วง 200–279 ติ๊กให้ส่งสีปัจจุบันแล้วลบค่า `BL` จากแต่ละองค์ประกอบตามผล signed byte ของ LE เมื่อถึง 280 ให้เข้า `0x59583` เพื่อเขียนผลตามทางออกปกติ QUIT ตั้งสถานะเป็น 2 และเริ่มที่ 200 ติ๊กผ่าน `0x59E5A–0x59E74` จึงใช้เฟดออกชุดเดียวกับการแข่งจบ
- **สีพื้นสนาม** ใช้ตัวนับเป้าหมาย C เดิมที่ลูป `0x6469B` ตามด้วยเงื่อนไขเปิดของ `0x530EF` ช่วง `0x530FD` ส่ง 32 สีที่ดัชนี 192–223 จากตัวชี้ `D 0x64546 − 192` เมื่อเวลาที่เหลือใน `W 0x5294E` ตั้งแต่ 16 ติ๊กและ `W 0x5BC11` เป็นค่าที่ไม่ติดลบ ให้ส่งเฉพาะแดงและตั้งเขียวกับน้ำเงินเป็นศูนย์ DOSBox เก็บ 6 บิตล่างขององค์ประกอบที่ส่ง พิกัดต่อ `0x53143` ใช้ผลของตัวนับเป้าหมายเพื่ออัปเดตการสั่นของภาพ [ตัวนับเป้าหมาย](2026-12-07-road-timers-c.md)

## ผลตรวจใน DOSBox

- **16 คู่ LE/C ตรงทุกไบต์** โหมด 0 ครบ 13 กรณีและโหมด 3 ซ้ำสามกรณี เฟดเข้าอ่าน DAC ทุกขั้นจาก 1 ถึง 64 และตรวจการล้างทั้ง VGA กับ RAM ก่อนใช้พาเลตสนาม เฟดออกครอบคลุมสถานะปิด ก่อนถึง 200 ติ๊ก เริ่มเฟด กลางเฟด ขั้นสุดท้าย จุดส่งผล และสถานะ QUIT สีพื้นสนามครอบคลุมสถานะปิด หมดเวลา ส่งเฉพาะแดง และส่งครบ RGB [โหมด 0](evidence/2026-12-08-road-palette-c/palette-report.json) · [โหมด 3](evidence/2026-12-08-road-palette-c/palette-mode3-report.json)
- **บิลด์รวมผ่านกราฟิกทั้งสี่โหมด** เฟรม 64 และ 292 ให้ดัชนีพิกเซลตรงกับข้อ 7 ที่จุดตรวจทั้ง 120 จุด และค่า DAC ตรงครบแปดชุด [ผลรัน DOSBox](evidence/2026-12-08-road-palette-c/render-regression.json) · [เปรียบเทียบกับข้อ 7](evidence/2026-12-08-road-palette-c/render-comparison.json)
- **รอบจากเมนูบน Scotland** จับข้อมูล VGA และ DAC ก่อนออกตัว เมื่อรถถึง 40 กม./ชม. ก่อนเฟดออก ระหว่างเฟด และที่จุดเรียกตัวเขียนผล แสดงผลจบอันดับ 8 ครบแปดคันแล้วไป `HISORT → GOV` ส่วน QUIT กลับ `START` ค่า DAC ลดจากพาเลตสนามเต็มไปจนเป็นศูนย์ครบ 768 ไบต์ที่จุดส่งผล ทั้งสองทาง RALLY รับ 219 ไบต์ตรงกับ ROAD [รอบจบ](evidence/2026-12-08-road-palette-c/finish-report.json) · [รอบ QUIT](evidence/2026-12-08-road-palette-c/quit-report.json) · [พิกัดเหตุการณ์และแฮช](evidence/2026-12-08-road-palette-c/capture-index.json)

แต่ละภาพสร้างจากดัชนีพิกเซล VGA 320×200 และ DAC ที่อ่านในจังหวะเดียวกัน ภาพก่อนเฟดของรอบจบแสดง `YOU LOSE!` เฟรม 505 ส่วนรอบ QUIT แสดงตัวเลือก `QUIT` ที่เฟรม 592 [พร้อมออกตัว](evidence/2026-12-08-road-palette-c/scotland-ready.png) · [ระหว่างขับ](evidence/2026-12-08-road-palette-c/scotland-driving.png) · [ผลการแข่งขัน](evidence/2026-12-08-road-palette-c/scotland-finish.png) · [ระหว่างเฟด](evidence/2026-12-08-road-palette-c/scotland-finish-fade.png) · [เลือก QUIT](evidence/2026-12-08-road-palette-c/scotland-quit.png) · [ข้อมูลจับดิบ](evidence/2026-12-08-road-palette-c/palette-captures.tar.gz)

รอบสร้างครั้งแรกพบว่า `0x6469B` ไปตัวนับ C ของงานเดิมแล้ว จึงวางรอยต่อเฉพาะบล็อกส่งสีใน LE ที่ `0x530FD` ตัวตรวจสีพื้นสนามรอบแรกเทียบไบต์ 8 บิตกับ DAC โดยตรง จึงปรับค่าคาดหมายให้ใช้ 6 บิตล่าง ภาพ QUIT รอบแรกจับตอนสถานะเปลี่ยนแล้วและ VGA ยังแสดงตัวเลือกของเฟรมก่อนหน้า จึงเลื่อนจุดจับไปอีกหนึ่งรอบส่งภาพ รอบตรวจหนึ่งครั้ง DOSBox รายงาน illegal read ระหว่างการขับก่อนเลือก QUIT ยังระบุรูทีนต้นเหตุไม่ได้ รอบซ้ำด้วยไบนารีที่มีโพรบตัวเดิมและรอบด้วยบิลด์ปกติผ่าน DOSBox ทั้งคู่ [บันทึกการทดลอง](evidence/2026-12-08-road-palette-c/probe-attempts.json) · [ผล QUIT ของบิลด์ปกติ](evidence/2026-12-08-road-palette-c/quit-release-report.json)

## ทำซ้ำ

ใช้ชุดเกม WAV, GCC, GNU Binutils, Python 3 ที่มี Pillow และ DOSBox Staging รอบผ่านเมนูใช้ X11 ตัวเปรียบเทียบคืนรอยต่อทั้งหกไป LE ในสำเนาของบิลด์เดียวกัน แล้วเก็บพิกเซล DAC และสถานะที่เฟรมเดียวกัน โพรบ startup จับ DAC หลังทุกขั้นไว้ใน RAM แล้วเขียนออก `PALSTEP.OUT` เมื่อครบ 64 ขั้น โพรบเฟดออกและสีพื้นสนามกำหนดสถานะที่เฟรม 64 และเดินผ่านจุดเรียกจริง ผลที่ 280 ติ๊กตรวจการถึง CALL เขียนผล ส่วนรอบเมนูให้ ROAD เขียนผลจริง [ตัวบิลด์](../tools/decomp/tools/build_road_palette.py) · [ตัวตรวจ](../tools/decomp/tools/check_road_palette_dosbox.py) · [โพรบ](../tools/decomp/tests/road_palette_probe.S)

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/palette-c/recheck
prior=IMPLEMENTATION_LOG/evidence/2026-12-08-road-present-c/render-regression.json

python3 -B tools/decomp/tools/build_road_palette.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_palette_dosbox.py compare "$game" "$dosbox" "$handoff" "$out/compare" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_palette_dosbox.py compare "$game" "$dosbox" "$handoff" "$out/mode3" --mode 3 --case startup --case exit_middle --case track_red --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/render" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_palette_dosbox.py validate-render "$prior" "$out/render/render-report.json" "$out/render-comparison.json"
python3 -B tools/decomp/tools/check_road_palette_dosbox.py instrument "$out/release/ROAD.EXE" "$out/race-probe"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/race-probe/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/race-probe/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_palette_dosbox.py validate-race "$out/finish" "$out/finish-frames"
python3 -B tools/decomp/tools/check_road_palette_dosbox.py validate-race "$out/quit" "$out/quit-frames" --quit
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit-release" --road "$out/release/ROAD.EXE"
```

แต่ละระเบียน `PALFRM.OUT` มีหัว 52 ไบต์ ตามด้วย DAC พาเลตเฟด และพาเลตสนามอย่างละ 768 ไบต์ สีพื้นสนาม 96 ไบต์ และดัชนีพิกเซล VGA 64,000 ไบต์ เลขเหตุการณ์และฟิลด์อยู่ใน `EVENTS` และ `FIELDS` ของตัวตรวจ ตัวตรวจสร้าง PNG จากข้อมูลดิบในระเบียนเดียวกันและบันทึกแฮชดัชนีพิกเซล แฮช DAC และแฮช RGB ในรายงาน
