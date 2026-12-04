# วิธีเรนเดอร์กราฟิกของ ROAD.EXE

2 ธันวาคม 2026 (Asia/Bangkok) · คำค้น VGA mode 13h, software rendering, sprite scaling, palette DAC, framebuffer, ROAD.EXE

ฉบับตรวจซ้ำกับ EXE หลังแพตช์ตามทั้งทางคัดลอกบัฟเฟอร์และทางคำนวณพิกเซลลงจอ [บันทึกบัฟเฟอร์ภาพ VGA](2026-12-02-vga-framebuffer.md)

ตำแหน่งไฟล์และขั้นตอนอ่านตัวรถ คนขับ วัตถุ พื้นผิว และฉากหลัง พร้อมคำสั่งถอดพิกเซลและพาเลตเป็น PNG [วิธีอ่านภาพของ ROAD](2026-12-03-road-sprites.md#read-images)

## สิ่งที่ยืนยันได้

ทางวาดภาพที่ตามได้ใน `ROAD.EXE` เป็นเรนเดอร์ด้วยซอฟต์แวร์บน CPU และเขียนภาพกับพาเลตลง VGA โดยตรง หลักฐานชี้ไปที่เรนเดอร์ที่ทีมพัฒนาทำขึ้นเอง ทีมใช้ภาพสองมิติซ้อนกันและปรับขนาดตามระยะเพื่อให้เกิดมิติแบบเกมตู้ Sega เช่น Power Drift บทสัมภาษณ์ Patrick Romano ผู้ทำภาพระบุว่าโค้ดเกมเขียนด้วย assembler และตั้งเป้า 60 fps บน 486 ที่มี RAM 4 MB ตัวเลขนี้เป็นเป้าหมายที่ผู้สร้างเล่า [บทสัมภาษณ์ในเว็บไซต์ Team17](https://www.team17.com/news/team17s-100-games-part-five-1996-worms-reinforcements-x2-alien-breed-3d-ii-more)

LE header อยู่ที่ `0x2CF8` มี `num_impmods` ที่ header `+0x74` เท่ากับศูนย์ การค้นสตริงไม่พบชื่อไลบรารีกราฟิกที่ลองค้น พบชื่อ `PMODE/W v1.32 DOS extender` ที่ file offset `0x55` และ `WATCOM... What me worry?` ที่ `0xD405` ชื่อใน header และสตริงเหล่านี้ยังไม่ยืนยันว่า `.LIB` ใดถูกลิงก์เข้ามาแบบ static [โครงสร้าง LE header จาก Open Watcom](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/watcom/h/exeflat.h)

## หลักฐานจากไบนารี

ตรวจ `WorldRal/ROAD.EXE` ต้นฉบับจาก ZIP ที่มี SHA-256 `90e8e41b25f4b8643e1e3e0443d45b1833c797c3ec599b49c9bd7f76e6dfbcf3` ที่อยู่ต่อไปนี้คือ file offset ของต้นฉบับ

| ตำแหน่ง | สิ่งที่ตรวจพบ |
| --- | --- |
| `0xD73A–0xD74D` | อ่านโหมด VGA ผ่าน `INT 10h AH=0Fh` และเทียบ `AL` กับ `13h` โหมดนี้ใช้ภาพ 320×200 แบบดัชนีสี 256 ค่า `RALLY.EXE` ตั้ง mode `13h` ก่อนส่งต่อให้ฉาก |
| `0x56C44–0x56C78` | ทางหนึ่งในงานแสดงผลของฉากอ่านต้นภาพผ่าน `DS:[0x665]` แล้วใช้ `REP MOVSD` คัดลอกสู่ VGA framebuffer ที่ physical `0xA0000` โดยชดเชยฐาน data segment และเริ่มจากแถวถัดไป `+0x140` หรือ 320 ไบต์ หลักฐานนี้ระบุการคัดลอกภาพจากบัฟเฟอร์ไปหน่วยความจำจอด้วยคำสั่ง CPU |
| `0x33C43–0x33C4F` | ชุดคำสั่งที่ทำซ้ำอ่านไบต์ต้นภาพสองค่า ขยับตัวชี้ต้นทางด้วย `ADD`/`ADC` แล้วเขียนสองไบต์ด้วย `STOSW` บ่งชี้การสุ่มตัวอย่างตำแหน่งด้วยตัวสะสมเศษในโค้ดวาดภาพ ช่วงที่อ่านนี้ยังไม่ได้ผูกกับชนิดภาพแต่ละชั้นโดยตรง |
| `0xD77C` และ `0x3069C–0x306A8` | ตรวจ bit `0x08` ของ VGA status port `0x3DA` เพื่อรอจังหวะ vertical retrace จุด `0x30691` อยู่ในชุดวัดเวลาคัดลอกภาพ ใช้ยืนยันการรอสัญญาณร่วมกับรูทีนเฉพาะ `0xD77C` |
| `0x66931–0x6694B` | ส่งข้อมูล `0x300` ไบต์หรือ 256 ชุด RGB เข้า VGA DAC ผ่านพอร์ต `0x3C8`/`0x3C9` |

trace ตอนโหลด Scotland เห็น `BACK/BLOX00.RAW`, `BACK/SKY00AP1.RAW` และ `BACK/SKY00AP2.RAW` รวมถึง `OBJS/OBJS00.MAW`, `TEXT/TEXT00.MAW` และ `DATA/CARS.MAW` คู่กับไฟล์ `MAP/LEVEL00.*` จึงแยกได้ว่าเกมโหลดข้อมูลสนาม ฉาก และภาพรถคนละชุด หลักฐานไฟล์ที่เปิดและบทสัมภาษณ์ยังไม่ระบุชื่อโปรแกรมที่ศิลปินใช้วาดภาพต้นฉบับ [trace ตอนโหลดสนาม](../logs/wrf-folder-files.trace#L1312)

## ตรวจซ้ำ

```sh
work_dir=$(mktemp -d)
unzip -p World_Rally_Fever_-_Born_on_the_Road_1996.zip WorldRal/ROAD.EXE > "$work_dir/ROAD.EXE"
sha256sum "$work_dir/ROAD.EXE"
for range in d73a:d74e d77a:d79a 33c43:33c50 56c44:56c79 66931:6694e; do
    objdump -D -b binary -m i386 -M intel \
        --start-address="0x${range%:*}" --stop-address="0x${range#*:}" "$work_dir/ROAD.EXE"
done
```

เส้นทางนำภาพขึ้นจออยู่ใต้ลูปอัปเดตฉาก `0x71A4C` ผ่านงานที่ `0x56B29` เลขพอร์ตและการคัดลอกบัฟเฟอร์มาจากการอ่านคำสั่ง ข้อมูลการโหลดไฟล์มาจากการรันจริง [บันทึกลูป ROAD.EXE](2026-12-02-road-race-flow.md) · [บทบาทของ RALLY.EXE](2026-12-02-rally-dispatch.md)
