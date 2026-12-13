# 1.3.3 · ทดสอบ Language, Keyboard และ Controls ใน DOSBox

ชุดทดสอบเปิดเมนูจาก START ผ่าน RALLY เลือกค่า ยกเลิกหรือยืนยัน แล้วกด Save จากเมนู SETUP ก่อนตรวจการกลับเข้า START ตัวตรวจเก็บภาพ VGA mode 13h ขนาด 320×200 จาก AVI ของ DOSBox และตรวจ SETUP.CFG ครบ 68 ไบต์ พร้อมลำดับ DOS EXEC และค่าที่ส่งผ่าน VGA 219 ไบต์ต่อเหตุการณ์ [สคริปต์ replay](../tools/decomp/tools/check_setup_menu_dosbox.py) · [บัญชีเมนูและผลเดิม](2026-12-11-setup-options-c.md)

อินพุต Prepared SETUP ขนาด 444,149 ไบต์ SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` บิลด์ทดสอบรวม SHA-256 `ff5f45a72bc5ce70effb9a20af34e52e9bbc07e4ea943703dcece96fe914a25c` DOSBox Staging 0.83.1 ใช้ SVGA S3, Sound Blaster Pro 2 และ core normal ที่ 30,000 cycles ใน real mode กับ 60,000 cycles ใน protected mode

## การสังเกตเมนูจอย

- ตาราง Controls เริ่มที่ object offset `0x9f0` รูทีน toggle ใน ELF ที่ฐาน `0x10000` คือ `0x4411a` การตรวจ gameport `0x201` ที่ `0x411d7` อ่านแกน X/Y เทียบกับ PIT `0x40` เมื่อพบอุปกรณ์จึงเก็บแนวแกน `[0,0,x,y,2x,2y]` ที่ CFG `0x21–0x2c` และเปิดแถว Define Joystick เมื่อใช้จอยแอนะล็อก ธง Enable อยู่ที่ CFG `0x14` [คำสั่ง toggle อ้างอิง](evidence/2026-12-12-setup-menu-test/reference-joystick-menu.asm) · [ตารางเมนู](evidence/2026-12-11-setup-options-c/menu-inventory.json)
- การตั้ง Accelerate ที่ `0x45a8f` อ่านบิตจอยจาก `0x40fcd` และเขียน word ที่ CFG `0x2d` ปุ่มที่สองของจอยจำลองให้บิต `0x20` และขึ้นชื่อ `BUT.1` CFG หลัง Save ใช้ mapping ที่คำนวณจากปุ่มทั้งหกเพื่อให้เกมอ่านการควบคุมได้ ทางคำนวณอ้างอิงอยู่ที่ `0x42ab1` และ `0x42bdd`
- โปรแกรมทดสอบสร้างจอย Linux ชั่วคราวด้วย `/dev/uinput` โดยมีสองแกนและสี่ปุ่ม ส่งอินพุตผ่าน SDL ของ DOSBox ด้วย `joysticktype=2axis` และ `timed=true` และปิดอุปกรณ์เมื่อจบการทดสอบ กรณีไม่มีจอยใช้ `joysticktype=none` [ซอร์สอุปกรณ์ทดสอบ](../tools/decomp/tests/setup_test_gameport.c)
- รอบแรกที่ใช้ `timed=false` จอยเปิดได้แต่ตัวเลือกเคลื่อนหลังเปิดจอย ผลสอดคล้องกับทาง polling ที่ใช้ PIT และอ่านพอร์ตจอยใน IRQ ภายหลังเปิด การเปิด `timed=true` ทำให้ถึงหน้า Define Joystick และจับปุ่มใหม่ได้ การกดเปิดจอยใหม่หลังยกเลิกทั้งสองชั้นใน replay เดียวพบว่าต้นฉบับไม่รับคำสั่งต่อที่หน้า Define Joystick จึงทดสอบทางออกแบบ Accept และ Cancel จากเกมเริ่มใหม่คนละครั้ง [ผลรอบทดลอง](evidence/2026-12-12-setup-menu-test/initial-trials.json) · [เฟรมรอบ untimed](evidence/2026-12-12-setup-menu-test/untimed-joystick-on.png)
- ในการวิ่งนี้ Controls ซ่อน Calibrate หลังเปิดและปิดจอย แถว `0xa70` ถูกเขียนธง 0 ในทาง toggle ทั้งสองแบบ การทดสอบเมนูครอบคลุมการเตรียม threshold ตอนเปิดจอยและการคืนค่าเมื่อยกเลิก ทางคาลิเบรตแบบหลายจุดและอุปกรณ์ GrIP ใช้หลักฐานจากการวิเคราะห์หรือโพรบเฉพาะรูทีนตามบันทึกของ Controls จอยใน replay เป็นอุปกรณ์จำลอง Linux

## ทำซ้ำ

ใช้ Python กับ Pillow, GCC, ffmpeg/ffprobe และ X11 กรณีจอยต้องเปิด `/dev/uinput` ได้และอ่านโหนด event ของอุปกรณ์ที่ udev สร้าง รันทีละคู่และใช้ไดเรกทอรีผลใหม่สำหรับแต่ละกรณี เมื่อรัน DOSBox แบบ X11 พร้อมกัน เวลาใน AVI เดินช้ากว่าเวลาอินพุตที่วัดบนโฮสต์ในชุดทดสอบนี้ ส่งผลให้ค้นหาเฟรมบางจุดเลยท้าย AVI [รายงานรอบทดลอง](evidence/2026-12-12-setup-menu-test/initial-trials.json)

```sh
out=$(mktemp -d)
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
python3 -B tools/decomp/tools/assemble_phase_1_4.py prepare-world-rally.pyz \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip "$out/assembly"
game="$out/assembly/reference"
python3 -B tools/decomp/tools/build_setup_menu.py "$game/WorldRal/SETUP/SETUP.EXE" "$out/setup"
for scenario in language keyboard-layout no-joystick joystick joystick-cancel; do
  python3 -B tools/decomp/tools/check_setup_menu_dosbox.py "$game" "$dosbox" "$out/$scenario" \
    --scenario "$scenario" --observe --candidate "$out/setup/SETUP.EXE"
done
```

เรียก `tools/decomp/tools/run_setup_menu_checks.sh SOURCE_ZIP DOSBOX OUTPUT --joystick` เพื่อรันเกมเตรียมใหม่และตรวจทั้งชุด ผลแต่ละกรณีอยู่ใน `comparison.json` สองโฟลเดอร์เก็บ `report.json`, `before.cfg`, `after.cfg` และ PNG ที่เลือกจาก AVI ตัวตรวจค้นหาเฟรมในช่วง ±14 เฟรมจากเวลาที่ส่งอินพุตเพื่อเทียบภาพเมื่อพื้นหลังอยู่ตำแหน่งเดียวกัน [สคริปต์รวม](../tools/decomp/tools/run_setup_menu_checks.sh)

## ผลจอยแอนะล็อก

| เส้นทาง | ผลตรวจ SETUP.CFG และเมนู | เฟรมตรงทุกพิกเซล |
| --- | --- | --- |
| `joystick` | เปิดจอยแล้วตั้ง Accelerate จาก UP เป็น BUT.1 ยืนยันทั้งสองเมนูแล้วบันทึก พิกัด CFG `0x14=1`, `0x15=0`, `0x1a=0x48`, `0x2d=0x20` ทั้งสองไฟล์ได้ค่าคาลิเบรต `[0,0,691,687,1382,1374]` และตรงกันครบ 68 ไบต์ [ผลเทียบ](evidence/2026-12-12-setup-menu-test/joystick/comparison.json) · [ไฟล์ที่บันทึก](evidence/2026-12-12-setup-menu-test/joystick/after.cfg) | 11 |
| `joystick-cancel` | กด Escape ใน Define Joystick แล้วเปิดกลับมาเห็น Accelerate เป็น UP จากนั้นกด Escape ออกจาก Controls เปิดกลับมาเห็น JOYSTICK OFF และบันทึก CFG ได้ค่าเริ่มต้นครบ 68 ไบต์ [ผลเทียบ](evidence/2026-12-12-setup-menu-test/joystick-cancel/comparison.json) · [ไฟล์ที่บันทึก](evidence/2026-12-12-setup-menu-test/joystick-cancel/after.cfg) | 14 |

ทั้งสองกรณีเทียบเหตุการณ์ RALLY ได้ 13 จุดและตรงกันทุกจุด SETUP คืน DOS status 0 ก่อน RALLY เรียก START ตัวตรวจบันทึกผลเทียบทุกไบต์และค่าคาลิเบรตดิบแยกไว้ การเทียบยอมให้ค่ากึ่งกลางแต่ละแกนต่างกันหนึ่งหน่วย เพราะการทดลองกับตัวอ้างอิงสองครั้งได้ `[690,686]` และ `[691,687]` จากจอยจำลองตัวเดียวกัน ขั้นต่ำต้องเป็น 0 ขั้นสูงต้องเท่ากับสองเท่าของค่ากึ่งกลาง และไบต์อื่นต้องตรงกัน [ผลการทดลองอ้างอิง](evidence/2026-12-12-setup-menu-test/initial-trials.json)

![เฟรม VGA 320×200 หลังตั้ง Accelerate เป็น BUT.1](evidence/2026-12-12-setup-menu-test/joystick/rebound-button.png)

![เฟรม VGA 320×200 เมื่อเปิด Controls หลังยกเลิก](evidence/2026-12-12-setup-menu-test/joystick-cancel/joystick-disabled-again.png)
