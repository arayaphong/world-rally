# ย้ายการตรวจการสัมผัสวัตถุสนามของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, track objects, collision, obstacle height, bonus, LE, DOSBox

งาน 8 รับตารางรถหลังงาน 7 แล้วตรวจวัตถุเคลื่อนที่และวัตถุประจำสนาม รวมการประมาณความสูงจากวัตถุคู่ที่ลูปรถใช้ในรอบถัดไป ใช้ ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` เป็นฐาน บิลด์ใช้งานรวม C จากงาน 1–8 [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [บันทึกงานตรวจคู่รถ](2026-12-07-road-car-contact-c.md)

## รอยต่อในลูปแข่ง

ลูปฉากที่ LE `0x646C3` (file `0x724C3`) เรียก LE `0x4C26E` (file `0x5A06E`) หลังตรวจคู่รถ รูทีนเดิมจบที่ file `0x5AB97` ตรวจคำสั่งด้วย GNU objdump และ REA/Ghidra 12.2 ในโหมด raw x86 32 บิตฐาน 0 หลักฐานไบต์ของรูทีนคือ `ev_f124a333ad75b70098be64657c298d47bd5308d33069fc5136332d10822a6c80` และ `ev_c355ba9ac0707c3f0e9964ecb53df9eb6d631f4fd440261ee92c963da4382f50` ตัวช่วยเสียงที่ LE `0x23A94` (file `0x31894`) อยู่ใน `ev_aa6b3d11299b62eb75b934be5c720db7068a26d3039dbdc35c24252ac68ec84e` [หลักฐาน REA](evidence/2026-12-07-road-object-contact-c/rea-object-contact-bundle.json) · [ผังผู้เรียกและ assembly](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

ตารางรถเริ่มที่ LE `0x4F698` มี 8 ระเบียน ระเบียนละ `0x148` ไบต์ ในแต่ละระเบียนตรวจตามลำดับต่อไปนี้ บิต `0x800000` ของ flags รอบก่อนที่ `รถ+0xD0` ข้ามขั้นตรวจวัตถุเคลื่อนที่และวัตถุประจำสนาม รถที่มีบิตนี้ยังรับค่าความสูงพื้นจากวัตถุคู่

| ขั้น | ข้อมูลและผลที่สังเกตได้จาก LE |
| --- | --- |
| วัตถุเคลื่อนที่ | เดินระเบียน `0x20` ไบต์จาก `0x570B4` ตัวคั่น ID `FFFFh` ตัวแรกเพิ่มระยะสนามให้ตำแหน่งที่จะตรวจ ตัวคั่นถัดไปจบรายการ กรองวัตถุจากระยะหน้า–หลัง กรอบด้านข้าง และความสูง กรอบอยู่ใน descriptor ขนาด `0x24` ที่ `0x4BCEE` ชนิด 4 และ 5 เขียนความเร็วหรือสถานะกลับไปยังวัตถุ ชนิด 7 ใช้พารามิเตอร์กำหนดการคืนรถหรือสลับทิศคีย์และ pitch ตัวนับ signed ที่ `รถ+0x11C` คุมผลบางแขนง คิวเหตุการณ์ที่ `0x684D8` เก็บตัวชี้ไป `0x684E6` หรือ `0x684EC` |
| ความสูงจากวัตถุคู่ | ค้นระเบียนรายการของสามแถวสนามผ่านตารางตัวชี้ LE `0x67AA4` เพื่อเลือกวัตถุชนิด 3 ที่ใกล้ที่สุดก่อนและหลังรถ เขียน slope 16.16 ที่ `รถ+0x68` และระดับความสูงที่ `รถ+0xEC` เมื่อระยะคู่น้อยกว่า 32 และรถอยู่ในกรอบด้านข้าง กรณีอื่นคืน slope ศูนย์และความสูง `7FFFFFFFh` |
| วัตถุประจำสนาม | ตรวจแถวปัจจุบันและถัดไปผ่านระเบียน 8 ไบต์ ดู ID ที่ `+0` ด้านข้างที่ `+2` ความสูงที่ `+4` และระยะในแถวที่ `+6` ID ตั้งแต่ `1000h` ใช้ descriptor ที่ `0x295BE` กรอบที่ตรงเงื่อนไขตัวแรกกำหนดผล เช่น ธงด้านซ้าย `0x200000` หรือขวา `0x400000`, ธงคืนรถ, ธงกระแทก, ความสูงของวัตถุประตู หรือค่าคำสั่งเสริมที่ `รถ+0x114` |
| ภาพและเสียง | ทางที่กำหนดเขียนตำแหน่งกระแทกที่ LE `0x64814/18/1C` รวมตำแหน่งกล้อง ตัวช่วยเสียงรับรถใน `EBP` และวัตถุใน `ESI` แล้วคัดลอก ID, pitch, pan และ level ลงระเบียนรถจาก descriptor และค่าพารามิเตอร์ที่ C จัดให้ ทางโบนัสที่ค้นวัตถุไม่พบในรายการสีส่งคำสั่ง VGA DAC ให้สีแรกเป็นแดงผ่านตัวเชื่อม I/O |

C ใช้ความกว้างครึ่งคัน 41 หน่วย ความสูงกรอบรถ 46 หน่วย และช่วงมองหน้า 20 หน่วย ช่วงตามทางของวัตถุประจำสนามใช้ครึ่งความลึก descriptor ส่วนวัตถุเคลื่อนที่ใช้ความลึกถอยจากตำแหน่งเต็ม รักษาการเปรียบเทียบ signed 16 บิตสำหรับขอบด้านข้างและความสูง ส่วนการคำนวณพื้นใช้ทั้งแบบเก็บผลคูณ 32 บิต และแบบเก็บเศษ 16 บิตตามรอยต่อในแต่ละรายการ ดัชนีโบนัสวน 0–255 และข้ามค่า 2 เมื่อ word ที่ `0x6806C` เป็น 1 การค้นรายการสีใน C จำกัดจำนวนระเบียนตาม word ที่ `0x529CA` โดยใช้ทางส่งสีแดงเมื่อจำนวนเป็นศูนย์ ส่วนคำสั่ง `LOOP` ของ LE ไม่มีทางแยกก่อนวนครั้งแรก การตรวจ DOSBox รอบนี้ใช้รายการสีที่มีหนึ่งระเบียนทั้งกรณีพบและไม่พบ [ซอร์ส C](../tools/decomp/src/dos/road_object_contact.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_object_contact_abi.S)

## บิลด์และไบต์ที่แก้

รักษา `MOV EBP, 0x4F698` และ fixup ที่ LE `0x4C26F` แล้วเปลี่ยนห้าไบต์ที่ LE `0x4C273` (file `0x5A473` ในบิลด์รวม) จาก `B9 08 00 00 00` เป็น `E9 44 F0 14 00` ไปตัวเชื่อมที่ `0x19B2BC` ตัวเชื่อมหาฐานโหลดด้วย `CALL` และ `POP` ส่งให้ C พร้อมตารางรถ แล้วตั้ง `EBP` ให้เลยรถคันสุดท้ายและ `ECX` เป็นศูนย์ก่อนคืนลูปฉาก ตัว C เริ่มที่ LE `0x19B3AC` ต่อท้ายบิลด์งาน 7 ใช้พื้นที่ 2,880 ไบต์รวมไบต์จัดแนว 3 ไบต์ ต่อในหน้าเดิม ขนาดออบเจ็กต์ `0x19B2B9 → 0x19BDF9` บิลด์ใช้งาน SHA-256 `7e0dff3a2ff3ad56ed5c26dfb16e5d17a8d782520e37e6da95f7e9e6a110e4c0` [สคริปต์บิลด์](../tools/decomp/tools/build_road_object_contact.py) · [diff ไบต์และแฮช](evidence/2026-12-07-road-object-contact-c/release-patch.json) · [assembly หลังบิลด์](evidence/2026-12-07-road-object-contact-c/object-contact-payload.asm)

การทดลองครั้งแรกพบว่า GCC สร้าง jump table สำหรับแยกชนิดวัตถุใน `.rodata` ขณะที่บิลด์ส่งต่อเฉพาะ `.text` โพรบ C จึงจบที่ illegal read ก่อนเขียนผล การบิลด์ครั้งแรกของโพรบยังเจอ GAS ตีความนิพจน์ขนาดเป็นอาร์กิวเมนต์เกิน แก้โดยใส่วงเล็บครอบขนาดและใช้ `-fno-jump-tables` ในบิลด์ C รอบ QUIT ก่อนแก้พบ illegal read และหน้าต่าง X11 ปิดระหว่างส่งคีย์ รอบหลังแก้ผ่านด้วยบิลด์ใหม่ [jump table ก่อนแก้](evidence/2026-12-07-road-object-contact-c/initial-jump-table.txt) · [log โพรบก่อนแก้](evidence/2026-12-07-road-object-contact-c/initial-illegal-access.log) · [log รอบ QUIT ก่อนแก้](evidence/2026-12-07-road-object-contact-c/initial-quit-illegal-access.log)

## ผล DOSBox

โพรบเข้าที่ตำแหน่งเรียกรูทีนจากลูปฉากจริงหลังโหลด Scotland โดยป้อนแผนที่สี่แถวจำลองพร้อมแถวเผื่ออ่านความสูง ระเบียนรถแปดคัน วัตถุเคลื่อนที่ รายการวัตถุแต่ละแถว descriptor และสถานะโบนัส อินพุต `OBJTEST.IN` ยาว 3,250 ไบต์ต่อกรณี ผล `OBJTEST.OUT` ยาว 3,065 ไบต์ต่อกรณี ครอบคลุมข้อมูลรถและวัตถุเต็มระเบียน ตำแหน่งกระแทก ค่า scratch คิวเสียง และค่า VGA DAC โพรบแปลงตัวชี้ขาออกเป็นออฟเซ็ตก่อนเขียนเพื่อให้เทียบผลได้เมื่อตำแหน่งโหลดต่างกัน [โพรบ](../tools/decomp/tests/road_object_contact_probe.S) · [ตัวทดสอบ](../tools/decomp/tools/check_road_object_contact_dosbox.py) · [อินพุตดิบ](evidence/2026-12-07-road-object-contact-c/object-contact.in)

บิลด์ C แยกเฉพาะงาน 8 และบิลด์ LE อ้างอิงผ่าน **50/50 กรณี** ทั้งคู่ ผลตรงกันทุกไบต์รวม 153,250 ไบต์ SHA-256 `4060e7bb621b69d82b1f7083f95c5c5a45a11b4b495ea36e2a86ed2bcdcacc01` ครอบคลุมการชนสองด้าน ขอบกรอบทั้งสามแกน วัตถุเคลื่อนที่ การวนข้ามรอยต่อสนาม และการเลือกโบนัส ค่าเสียงที่ตรวจคือคำสั่งและพารามิเตอร์ในระเบียนรถ [ผล C](evidence/2026-12-07-road-object-contact-c/object-contact-c-report.json) · [ผล LE](evidence/2026-12-07-road-object-contact-c/object-contact-le-report.json) · [ผลดิบ](evidence/2026-12-07-road-object-contact-c/object-contact.out)

บิลด์รวมผ่านรอบขับ Scotland ถึงรอบ 1/4 มาตรวัดขึ้นจาก 0 เป็น 132 กม./ชม. และกลับเป็น 0 หลังเบรก รอบมีโพรบเก็บ 103 ตัวอย่างและยืนยันการเลี้ยวซ้ายขวา ภาพ VGA 320×200 พิกเซลจับจากเฟรม 1135 ที่ 16.194 วินาทีใน AVI ของบิลด์ใช้งาน โดยนับเฟรมจากศูนย์ [รายงานรอบขับ](evidence/2026-12-07-road-object-contact-c/object-contact-driving-report.json) · [trace](evidence/2026-12-07-road-object-contact-c/driving-motion.bin) · [ภาพขณะเร่ง](evidence/2026-12-07-road-object-contact-c/scotland-accelerate.png)

บิลด์รวมออกจาก Scotland ผ่าน `QUIT` และ RALLY รับ transition `1` พร้อมบล็อก 219 ไบต์ตรงกับที่ ROAD เขียนทุกไบต์ ก่อนกลับไปเปิด `START.EXE` [รายงาน QUIT](evidence/2026-12-07-road-object-contact-c/quit-report.json) · [บล็อก ROAD](evidence/2026-12-07-road-object-contact-c/quit-road.out) · [บล็อก RALLY](evidence/2026-12-07-road-object-contact-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` รอบขับและ QUIT ใช้ X11, FFmpeg และ Pillow ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/object-contact-c/recheck

python3 -B tools/decomp/tools/build_road_object_contact.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_object_contact_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_object_contact_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/OBJTEST.OUT" "$out/cases-le/dosbox/OBJTEST.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --object-contact
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือบิลด์ `ROAD.EXE` พร้อมรายงานแพตช์ ผล `object-contact-report.json` ผ่านทั้งสองชุดและ `cmp` คืนศูนย์ รายงานขับพร้อมเฟรมและ trace และรายงาน QUIT พร้อมบล็อก ROAD/RALLY ตรงกันครบ 219 ไบต์
