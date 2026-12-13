# ย้ายการตั้งค่ารถก่อนออกตัวของ ROAD เป็น C

`ROAD.EXE` เรียก C สี่จุดหลังอ่าน MAP แล้วและก่อนตั้งรถคู่แข่ง C คัดลอกแม่แบบรถแปดคัน รับธงและลำดับรถจาก RALLY เลือกจำนวนรอบ และเขียนระยะออกตัวตามกริด [แผนเฟส 1.3.9](ROAD_PHASE_1_3_9_PLAN.md) · [ตัวสร้างตารางสนาม](2026-12-07-road-track-tables-c.md) · [ตัวเขียนผลกลับ RALLY](2026-12-07-road-result-c.md)

## หลักฐานและพฤติกรรม

ใช้ ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` อ่านด้วย REA/Ghidra แบบ raw x86 ฐาน 0 และ GNU objdump ใช้ file offset ลบ `0xDE00` เป็นพิกัด LE ของออบเจ็กต์ 1 ฟังก์ชันตั้งฉากเรียกสี่ช่วงติดกันที่ LE `0x645BF` จากนั้นเรียก `0x5BEB4` สำหรับการตั้งค่าคู่แข่งและลำดับรถรอบแรก [assembly](evidence/2026-12-08-road-car-init-c/car-init-sites.asm) · [หลักฐาน REA](evidence/2026-12-08-road-car-init-c/rea-car-init-bundle.json)

| ส่วนที่อ่าน | ออฟเซ็ตไฟล์ ขนาด และ Evidence ID |
| --- | --- |
| ลำดับเรียกในตัวตั้งฉาก | `0x723BF` · 35 · `ev_99f58c8b42cbd921101034c90c851761fa481cc8acd1c10aca6a93869790d977` |
| คัดลอกแม่แบบรถ | `0x6046E` · 162 · `ev_0969de3b6cbc3b76eeb807e200469ee8bad51ed1ef4c089d3347d22b54d289c1` |
| อ่านระเบียนรถจาก RALLY | `0x323CA` · 228 · `ev_21415a5b4ec41fd4db0e272bd60d667b5aecbf3c0dcd5284d8e60b7c186806d7` |
| ระยะเริ่มต้นและตารางระยะห่างกริด | `0x60579` · 92 · `ev_c0b429c39cf5fe423d4c830fcf0b82365e115028cc2536cf49994098f072e59d` |
| เลือกจำนวนรอบ | `0x67296` · 46 · `ev_9caf7aec62ad66748de33ad2cd27e2cf34c45e00ab3c02b8c6d80c60581df011` |
| ตารางจำนวนรอบสองชุด | `0x6A915` · 40 · `ev_9b19afec9b89aaccfe153701cea0842d18157dcd6bc1bcc40a8e88d7705ae33e` |
| ทางโต้ตอบเมื่อพารามิเตอร์ผิด | `0x326CF` · 87 · `ev_82901d59c208b7c3eab606a1b5441be0e17286809c8438b651083be5aff9f32e` |
| ทางเรียกตั้งรถคู่แข่งถัดไป | `0x69CB4` · 326 · `ev_5772b5a4c452a7bfcd490afe59b9e54518e5c26cea68aad5fcb6ea314b4c185e` |

1. **แม่แบบรถ** `0x5266E` เริ่มจากแม่แบบ `0x4EC38` ระยะห่าง `0x14C` ไบต์ คัดลอก `0x148` ไบต์ต่อคันไป `0x4F698` และตรวจ dword ท้ายแม่แบบเป็น `006C656Dh` หลังครบแปดคันคัดลอก dword ในรถจาก `+0x54 → +0x5C`, `+0x34 → +0x3C` และ `+0xCC → +0xD0` ตั้ง dword `0x5266A`, `0x511DA/DE/E2`, `0x52771` เป็นศูนย์และ `0x23D6A` เป็น `FFFFFFFFh`
2. **บล็อก RALLY** `0x245CA` อ่านสถานะที่ VGA `A000:FA00` ผ่านค่า bias `0x155` แปดระเบียนแรกยาวระเบียนละ `0x18` ไบต์ ใช้ dword `+0` เลือกดัชนีรถ เก็บสองบิตต่ำจาก dword `+4` ลงธงรถ `+0xCC` เมื่อบิต 1 เปิด ให้นำ word ชนิดรถ `+0xB6` ไปที่ `0x52775` และเขียนเลขชนิดในช่องแสดงผล `0x4660D` คัด dword `+8` ไปที่รถ `+0xC8` และคู่ตัวชี้รถกับค่านั้นในตาราง 16 ไบต์ต่อช่องที่ `0x5C3A4` ตำแหน่งข้างในรถ `+0x44` สลับ 128 กับ −128 ตามช่อง ตาราง `0x527B8` เขียนด้วยดัชนีรถเป็น `(7 − ช่อง) × 64`
3. **ฟิลด์ควบคุม** บล็อกที่ offset `0xD3` ต้องมี `12345678h` แล้วล้างลายเซ็นเมื่อรับสำเร็จ คัดชื่อสามไบต์จาก `0xC0` ไป `0x246AE` คัดค่าเลือกจาก `0xC3` ไป `0x2499C` และเขียนไบต์ต่ำของ NOT ของ dword `0xCF` ไป `0x5CAC0`
4. **รอบกับกริด** `0x59496` กลับบิตตัวเลือกสนามที่ `0x593DA` แล้วอ่านไบต์จากดัชนี `5 × ไบต์ที่สอง + ไบต์แรก` เลือกตาราง `0x5CB15` เมื่อไบต์ตัวเลือกมีค่า หรือ `0x5CB29` เมื่อเป็นศูนย์ เขียนจำนวนรอบเป็น word ที่ `0x5954E` รูทีน `0x52779` เขียนระยะลงรถ `+0x24` ด้วย `จำนวนแถว MAP × 64 − 1000 + ระยะกริดตามดัชนีรถ` ตัว C อ่านจำนวนแถวที่ตัวนับ MAP เก็บไว้ ซึ่งเป็นผลเดียวกับการหารผลต่างตัวชี้ MAP ด้วย 14 ในรูทีน LE

รุ่น C ตรวจลายเซ็น RALLY ก่อนอ่านระเบียนรถ รับดัชนีรถต่างกันครบแปดตัวในช่วง 0–7 และจำกัดการอ่านตารางจำนวนรอบที่สี่กลุ่ม กลุ่มละห้าช่อง การวิเคราะห์พบไฟล์สนามจริงกลุ่มละสี่สนาม ช่องที่ห้าปรากฏในตารางจำนวนรอบและชุดนี้ทดสอบเฉพาะสนามที่มีไฟล์พร้อมเปิดจริง แม่แบบผิดส่งเข้าทางเดิมที่ `0x5270C` ลายเซ็นหรือดัชนีผิดส่งเข้าทางเดิมที่ `0x248CF` ช่องสามและสี่ของระเบียนตารางประกอบรถใช้ต่อในรูทีนคู่แข่งหลังจุดจับ จึงเก็บค่าเดิมระหว่างตั้งกริด [ซอร์ส C](../tools/decomp/src/dos/road_car_init.c) · [รอยต่อ ABI](../tools/decomp/src/dos/road_car_init_abi.S)

## บิลด์และผลตรวจรับ

สคริปต์สร้างรุ่นต่อจากบิลด์ตารางสนาม SHA-256 `ce56373cab94c24293d99e466dbed36cacd1daec3fb3ba28eb04577cf590c3f0` ด้วย GCC i386 แบบ freestanding และ GNU Binutils ต่อ payload 746 ไบต์รวม padding 1 ที่ LE `0x19E0EB` จำนวนหน้า 415 หน้าและ fixup 4,613 จุด บิลด์ใช้งาน SHA-256 `13d5c5e881b99d55ed3a8d63a70b6eed6d20abc8fa69a534d6df5f81eecc4028` [สคริปต์บิลด์](../tools/decomp/tools/build_road_car_init.py) · [รายงานไบต์และแฮช](evidence/2026-12-08-road-car-init-c/release-patch.json) · [assembly บิลด์ C](evidence/2026-12-08-road-car-init-c/car-init-payload.asm)

| จุด CALL ใน LE | ก่อน → หลัง |
| --- | --- |
| `0x645BF` แม่แบบรถ | `e8aae0feff` → `e8289b1300` |
| `0x645C4` ระเบียน RALLY | `e80100fcff` → `e8439b1300` |
| `0x645C9` จำนวนรอบ | `e8c84effff` → `e85e9b1300` |
| `0x645CE` ระยะกริด | `e8a6e1feff` → `e8799b1300` |

- **34 ชุดสถานะตรงกันทุกไบต์** DOSBox Staging `0.83.1 (8888e)` รัน 16 สนามด้วยตัวเลือกทั้งสองชุด และทดสอบอินพุต RALLY เพิ่มสองแบบ ได้แก่ สลับลำดับรถพร้อมค่าฟิลด์ประกอบ และไม่ตั้งบิตแสดงชนิดรถ โพรบจับที่ LE `0x645D3` หลังสี่ช่วงนี้และก่อนตั้งรถคู่แข่ง แต่ละชุดมีหัวข้อมูล 60 ไบต์ รถแปดคันเต็มระเบียน 2,624 ไบต์ ระยะห่างกริด 32 ไบต์ และตารางประกอบ 128 ไบต์ ปรับตัวชี้ไปยังรถให้เป็น offset จากฐาน LE รวม 96,696 ไบต์ SHA-256 `bf3aa093d5a73dda4702cbab1ef5d59180270a1aeec8f5082d4ccff4cb4a7a23` Scotland ได้ 4 รอบเมื่อไบต์ตัวเลือกเป็น 1 และ 3 รอบเมื่อเป็น 0 [รายงาน C](evidence/2026-12-08-road-car-init-c/car-init-c-report.json) · [รายงาน LE](evidence/2026-12-08-road-car-init-c/car-init-le-report.json) · [ดัชนีข้อมูลจับ](evidence/2026-12-08-road-car-init-c/grid-comparison.json) · [ข้อมูลดิบ](evidence/2026-12-08-road-car-init-c/grid-snapshots.bin.gz)
- **กรณีผิดพลาดอีกห้ากรณี** ทั้งสองบิลด์เข้าทางเดิมเมื่อท้ายแม่แบบผิดและเมื่อล้างลายเซ็น VGA หลังอ่านตัวเลือกสนาม โพรบใช้รหัส `0x73` และ `0x74` ตามลำดับ ฝั่ง C ผ่านกรณีดัชนีรถซ้ำ รถนอกช่วง และดัชนีจำนวนรอบผิดด้วยรหัส `0x74` ชุดรวมผ่าน 39 กรณีบน C และ 36 กรณีบน LE ไม่มีรายงานอ่านเขียนหน่วยความจำผิดใน DOSBox [โพรบ](../tools/decomp/tests/road_car_init_probe.S) · [ตัวตรวจใน DOSBox](../tools/decomp/tools/check_road_car_init_dosbox.py)
- **Scotland ผ่านการเข้าแข่งจากเมนูและการคืนผล** เฟรมพร้อมออกตัว 320×200 ที่เฟรม 2567 ตรงกับบิลด์ตารางสนามทุกพิกเซล เฟรมผลก่อนส่งต่อคือ 3318 เวลา 47.342 วินาที ใน AVI ของรอบจบ รถจบครบแปดคัน ผู้เล่นอันดับ 8 เวลา 562 tick แล้วเปิด HISORT และ GOV ทาง `QUIT` กลับ START ด้วย transition 1 ทั้งสองทาง RALLY รับ 219 ไบต์ตรงกับ ROAD [ภาพพร้อมออกตัว](evidence/2026-12-08-road-car-init-c/scotland-ready.png) · [ภาพผล](evidence/2026-12-08-road-car-init-c/scotland-finished.png) · [พิกัดภาพ](evidence/2026-12-08-road-car-init-c/scotland-frames.json) · [รายงานจบ](evidence/2026-12-08-road-car-init-c/finish-report.json) · [รายงาน QUIT](evidence/2026-12-08-road-car-init-c/quit-report.json)

REA ปฏิเสธการเปิด raw ครั้งแรกเพราะขาด entry point จึงระบุ `0x0` แล้วอ่านได้ โพรบ DOSBox รอบแรกตีความสัญลักษณ์จากตัวประกอบเป็นพิกัด LE โดยตรง ทำให้ CALL ไปช่วงเริ่มโปรแกรมและจบด้วย `RAM not allocated` รหัส 12 ทั้งสองชุด แก้ให้บวกฐานของ payload ก่อนสร้าง CALL และเขียนไฟล์ไปที่ `C:\CARS.OUT` แล้วรันใหม่ครบทั้งสองชุด [ผลทดสอบก่อนแก้โพรบ](evidence/2026-12-08-road-car-init-c/probe-first-attempt.json)

## ทำซ้ำ

รันจากรากโปรเจกต์ ใช้เกมชุด WAV และไฟล์ BOINK ที่ผ่านเฟส 1.3.8 รอบผ่านเมนูใช้ X11 และสคริปต์ส่งปุ่มไปหน้าต่าง DOSBox

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/car-init-c/recheck

python3 -B tools/decomp/tools/build_road_car_init.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_car_init_dosbox.py "$game" "$dosbox" "$handoff" "$out/c"
python3 -B tools/decomp/tools/check_road_car_init_dosbox.py "$game" "$dosbox" "$handoff" "$out/le" --implementation le
for snapshot in "$out/c"/*/CARS.OUT
do
  cmp "$snapshot" "$out/le/${snapshot#"$out/c/"}" || exit 1
done
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

คาดว่าจะได้ `CARS.OUT` ตรงกัน 34 ชุด ทั้งสองสคริปต์ผ่าน พร้อม `ROAD.OUT` และ `RALLY.OUT` ตรงกันในรอบจบและ QUIT ตัวเลขเฟรมใน AVI ของรอบใหม่อาจขยับตามเวลาที่ส่งปุ่มและเวลาถึงหน้าตรวจ ให้เลือกเฟรมรถพร้อมออกตัวและเฟรมผลก่อนเปลี่ยนโปรแกรม
