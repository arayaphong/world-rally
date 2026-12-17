# Scotland ระหว่างพักงานเฟรมเรต · การตั้งอัตรา CPU และวงรอติ๊ก

13 ธันวาคม 2026 · ใช้สำเนาซอร์ส runner ใน `build/dec13-clock/runner` จากชุดตรวจร่วมที่บิลด์ runner ได้ SHA-256 `2a37d01efd6440cb65668c580a8ba0abc9a81625d17d2ce7a6f8cad2e6f0058a` กับ ROAD.EXE ของ LE2C SHA-256 `3944f6fdcbd8cd46d61cd93e9a4113f40f8ab273e4142be0fae4dd5da4c977c7` คำถามคืออัตรา 23 FPS มาจากงบคำสั่งต่อติ๊กและการรอ IRQ0 ต้นเฟรมเพียงใด ใช้ตัวเปิดสนามตรง เชื่อมจาก `scotland_parent.cpp` และไฟล์ BOINK handoff จุดเริ่มวัดคือ `road_ready` หลังนับถอยหลัง

**ข้อสังเกตจากโค้ด** `road_track_input.c` คัดลอก SETUP.CFG ไบต์ 65 (ค่า 1) มาที่ LE 0x14204 จาก disassembly ของ `build/road/phase-1-3-9/reference-image/road-object1.bin` ตำแหน่ง 0x56e–0x5ab การเรียกจาก 0x22afa เริ่มด้วยอ่านตัวนับ 16 บิต 0x141fe แล้วรอที่ CMP 0x576 กับ JE 0x57d จน IRQ เปลี่ยนค่า จึงตรวจเกณฑ์ 0x14204 เก็บจำนวนติ๊กไว้ 0x14200 และล้างตัวนับ ใช้ `objdump -D -b binary -m i386 -Mintel --start-address=0x56e --stop-address=0x5ac` กับอิมเมจดังกล่าว ที่อยู่ operand ในไฟล์ตัวอย่างเป็นค่า relocate ที่ฐาน 0x10000 [หลักฐานจุดเรียก](../../2026-12-06-road-drive-call-map.md)

**การทดลองที่ครบเส้นทางตรง** เปลี่ยนเพดาน RoadDriveClock จาก 8 เป็น 16 คำสั่งต่อติ๊กโดยใช้กลไกปรับอัตราเดิม พิมพ์อัตราเมื่อรายงานเฟรม ผล 28.84 FPS ใน 41.023 วินาทีจริง เวลาเกม 41.024 วินาที ผ่านปุ่มและเสียง ตรวจพบ TRACK05 และเครื่องยนต์ ALSA underrun และ dropped ศูนย์ สคริปต์คืน 1 เพราะต่ำกว่า 30 FPS แฮชตัวเปิด `9a36ce820c9153f8c16b028b5959e38ea62ad7b89a7fc2d5a7f6d5b4e22e6e04` [แพตช์](clock-rate16.patch) · [ผลและเฟรมรายช่วง](clock-completed.json) · [trace](clock-rate16.trace.gz)

**การทดลองที่หยุดตามคำขอ** บนเพดาน 16 คำสั่ง เพิ่มทางลัดที่ 0x57d ขณะ CMP และ JE จะวนซ้ำ ให้เลื่อนเวลา CPU ครั้งละจำนวนคำสั่งคู่ที่ยังอยู่ก่อนเส้นตายแรกของ timer, DMA หรือรอบรัน ตัวเกมยังอ่านตัวนับและรอ IRQ จริง ตัวนับล่าสุด 1,031 เฟรมใน 30.000 วินาทีขณะทดลอง มีการหยุดเกมและ monitor ก่อนสคริปต์ปล่อยคันเร่งและสรุปผล จึงยังไม่มีผลตรวจเสียง คีย์ และ FPS ตลอดรอบ หรือหลักฐานว่าเส้นทางดัดแปลงให้ state ตรงกับเดิมทุกจังหวะ แฮชตัวเปิด `d7986447c541738132c6c0b876420a6d36b13aac49000e2cc542b89265a3ccdd` [แพตช์การทดลอง](clock-rate16spin.patch) · [trace ถึงก่อนหยุด](clock-rate16spin-partial.trace.gz)

ทดลองคอมไพล์แนวทางแยกที่ให้จำนวนติ๊กที่สะสมระหว่างวาดผ่านการรอ JE ได้ทันที (`build/dec13-clock/driver-ready8`) แต่ยังไม่ได้เปิดเกมด้วยไบนารีนี้ ส่วนที่แก้ทั้งหมดอยู่ในสำเนาทดลอง สถานะตรวจรับข้อ 1.2 และ 1.4 ยังคงใช้ผลบิลด์ร่วมที่ 23.12 FPS [รายงานบิลด์ร่วม](../../2026-12-13-detach-joint-check.md)

## วิธีทำซ้ำผลที่มีบันทึก

จากรากซอร์สที่ใช้บิลด์ร่วม สร้างไดเรกทอรีทดลองใหม่หนึ่งชุดต่อหนึ่งแพตช์ ใช้ Python ที่มี NumPy และ default monitor ของระบบ จาก Bash ตัวอย่างนี้เลือกการทดลองเพดาน 16 เปลี่ยนชื่อแพตช์เพื่อใช้การทดลองวงรอ

```bash
repo=$PWD
w=$(mktemp -d "$repo/build/test-scotland-clock.XXXXXX")
cp -a runner "$w/"
( cd "$w" && patch -p1 <"$repo/IMPLEMENTATION_LOG/evidence/2026-12-13-scotland-cadence/clock-rate16.patch" )
drive="$repo/IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed"
c++ -std=c++17 -O2 -Wall -Wextra -Wpedantic -pthread -I "$w/runner" \
  "$drive/scotland_parent.cpp" "$w"/runner/{protected_mode,real_mode,dos,mz,frontend,audio_output}.cpp \
  -lx86emu -lX11 -lasound -o "$w/scotland-parent"
cp -a --reflink=auto "$repo/build/detach-hiscore-13/final-candidate" "$w/game"
"${WRF_TEST_PYTHON:-python3}" -B "$drive/verify_drive.py" "$w/scotland-parent" "$w/game" "$w/drive" --direct --min-fps 30
```
