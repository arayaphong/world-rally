# 1.3.3 · สถานะ Controls การคำนวณจอยสติ๊ก และผังปุ่มใน SETUP.CFG

งานนี้ย้ายการเปิดและยกเลิก Controls กับ Define Joystick การเปิดและปิดอุปกรณ์ การคำนวณขอบเขตแกน และการสร้างผังปุ่มสำหรับบันทึก CFG ไปไว้ใน C ตัวจัดการเรียกส่วนวาดและตรวจพอร์ตจาก SETUP เดิม และอ่านชื่อปุ่มจากตารางทรัพยากรเดิม [บัญชี callback ก่อนหน้า](2026-12-11-setup-options-c.md) · [ซอร์ส C](../tools/decomp/src/dos/setup_controls_platform.c)

## หลักฐานจากไบนารี

ใช้ Prepared `WorldRal/SETUP/SETUP.EXE` SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` แปลง LE object 1 เป็น ELF ฐาน `0x10000` ตามบันทึกการวาด SETUP ได้ ELF SHA-256 `b4f65f9150193ee67b5f3f8be9a603965ddfb3217d63e1f77fcd9df0e5fce0ca` ใช้ `objdump -d -Mintel` อ่านช่วงที่ระบุในหลักฐาน โดยบวก `0x10000` ให้ object offset ก่อนส่งเป็น `--start-address` และ `--stop-address` [วิธีเตรียม ELF](2026-12-11-setup-menu-c.md) · [คำสั่งอ้างอิงทุกช่วง](evidence/2026-12-12-setup-controls-platform/reference.asm)

ตรวจสูตรขอบเขตด้วย REA 6.10.1 / Ghidra 12.2 โดยเพิ่มชื่อ ELF ด้วย `objcopy --add-symbol setup_threshold_reference=.text:0x31265,global,function` พร้อมชื่อที่ `0x32ab1` และ `0x33f28` ตามหลักฐาน ได้ ELF SHA-256 `008584ed22c79b75bd5bde229c4eeadeb07c90b6b5f55418b7afd13ea7151efb` เรียก `rea decompile setup-symbolized.elf setup_threshold_reference --json` ได้หลักฐาน `ev_54f220719c17cadb89ceca029523415a52a113c9017a59a3b05abf878b794474` การลองส่ง `--json --token-limit 650` คืน `UNSUPPORTED_OUTPUT_COMBINATION` จากตัวจัดรูปแบบ REA จึงเก็บ JSON เต็มจากการรันครั้งถัดไป [หลักฐาน REA](evidence/2026-12-12-setup-controls-platform/threshold.rea.json)

| Object offset | สิ่งที่อ่านได้จากคำสั่ง |
| --- | --- |
| `0x33f28`, `0x3520d` | เมื่อเปิด Controls ให้เก็บ scan code หกปุ่มและผังจอยหก word ก่อนตรวจอุปกรณ์ จากนั้นเก็บธงอุปกรณ์สองไบต์กับค่าปรับแกนหก word หลังตรวจ ถ้าไม่มีจอยอนาล็อกให้ล้างธงใน CFG ก่อนเก็บ ธงและชื่อแถวเลือกตามชนิดและสถานะอุปกรณ์ ยกเลิกแล้วคืนข้อมูลทั้งสี่ช่วงและตั้งธงออกจากเมนู |
| `0x3411a`, `0x311d7` | ตัวตรวจจอยอนาล็อกเขียนและอ่านพอร์ต `201h` และวัดเวลาแกนด้วย PIT `40h` การเปิดจอยตั้งตำแหน่งที่วัดได้เป็นจุดกึ่งกลางของแกน กำหนดขอบเป็น 0 และสองเท่าของจุดกึ่งกลางแบบ 16 บิต ตั้งผังปุ่มเริ่มต้นตามอุปกรณ์ ปิดจอยอนาล็อกแล้วตั้งตัวอ่านพอร์ตเป็น `ffh` ทาง GrIP ใช้ธงไดรเวอร์ที่ `0x324d0` และตารางปุ่มอีกชุด |
| `0x359c6`, `0x362f9`, `0x3320b` | Define Joystick เก็บหก word และหา label pointer จากตาราง (ค่า mask, pointer) ขนาดแปดไบต์ต่อรายการ จบด้วย mask `ffffffffh` รายการสุดท้ายนี้ใช้เมื่อหาไม่พบ ยกเลิกแล้วคืนเฉพาะหก word |
| `0x31265` | หาผลต่าง 16 บิตจากค่าต่ำสุดหรือสูงสุดกับจุดกึ่งกลาง คูณด้วยสเกล 32 บิตและเลื่อนขวา 8 บิต จากนั้นบวกหรือลบผลกับจุดกึ่งกลาง จำกัดขอบบนที่ค่าสูงสุด ถ้าคู่แกนเสมอกันให้เพิ่มแกน Y หนึ่งหน่วย ถ้าลำดับสลับให้แลกทั้งค่าขอบและ pointer ของ handler ก่อนอ่านจอยซ้ำเพื่ออนุญาตให้เริ่มจับสัญญาณ |
| `0x32ab1`, `0x32bdd` | ก่อนบันทึก แทนแต่ละ mask ที่ใช้ใน CFG ด้วย scan code ของปุ่มแรกที่ตรง ถ้าหาไม่พบเขียน 0 ทางอนาล็อกเว้น CFG ไบต์ `0x1d–0x20` ส่วน GrIP เขียนทั้งกลุ่มตามผัง mask ของตน |

ตัวจัดการเมนู C ส่งห้า action เดิมให้ C ที่ `0x33f28`, `0x3411a`, `0x3520d`, `0x359c6`, `0x362f9` ตัวเชื่อม register เก็บขอบเขตเดิมของตัวอ่าน gameport แล้วคืนสถานะต่อให้เส้นทางเดิม เปลี่ยน CALL สี่จุดที่ไปคำนวณขอบให้ส่งเข้า C และเปลี่ยน JNE ที่ `0x32aba` จาก `0f85aa000000` เป็น JMP เข้าตัวสร้างผัง CFG ตำแหน่งนี้อยู่หลัง LE fixup ของการอ่านสถานะ GrIP รายงานแพตช์เก็บ offset ใน object, offset ดิสก์ก่อนและหลังขยาย LE และไบต์ทุกจุด [ตัวจัดการเมนู](../tools/decomp/src/dos/setup_options.c) · [ตัวเชื่อม ABI](../tools/decomp/src/dos/setup_controls_platform_abi.S) · [ไบต์แพตช์](evidence/2026-12-12-setup-controls-platform/patch.json)

## ทำซ้ำและตรวจผล

รันจากรากโปรเจกต์ด้วย GCC, Binutils, Python และ DOSBox Staging 0.83.1 กำหนดไดเรกทอรีผลใหม่

```sh
ref=WorldRal/SETUP/SETUP.EXE
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
python3 -B tools/decomp/tools/build_setup_menu.py "$ref" build/setup-controls-build
python3 -B tools/decomp/tools/check_setup_controls_platform_dosbox.py \
  "$dosbox" "$ref" build/setup-controls-build/SETUP.EXE build/setup-controls-dosbox
```

โพรบติดตั้ง entry ชั่วคราวลงสำเนาของ EXE ทั้งคู่แล้วเรียก callback ตาม ABI จริง ฝั่งบิลด์ C ปิด entry ของ callback เดิมทั้งห้าในสำเนาทดสอบเพื่อจับกรณี dispatcher หลุดไปใช้โค้ดเดิม โพรบป้อนจำนวนครั้งอ่านและค่าจากแกนที่กำหนดได้ผ่าน ABI ของตัวอ่านพอร์ต ใช้คำสั่งกลับทันทีแทนจุดรอเฟรมและการวาดระหว่างเปลี่ยนสถานะ ทดสอบสถานะของ CFG และ snapshot, ธงเข้าและออกเมนู, label pointer เทียบกับฐาน LE, ขอบเขตแกน และ pointer ของ handler รายงานผ่าน 37 ระเบียน ครบ 6,364 ไบต์ตรงกันและคืน DOS 0 ทั้งสองฝั่ง SHA-256 ของระเบียนคือ `77a24053152aaeb98c7ad86e0448898f2590e4a904c0cdb4ed14b188fcd5c03b` [โพรบ C](../tools/decomp/tests/setup_controls_platform_probe.c) · [ตัวเชื่อมโพรบ](../tools/decomp/tests/setup_controls_platform_probe.S) · [ผลตรวจ DOSBox](evidence/2026-12-12-setup-controls-platform/dosbox.json)

ผลจากบิลด์รวม SHA-256 `ff5f45a72bc5ce70effb9a20af34e52e9bbc07e4ea943703dcece96fe914a25c` ครอบคลุมจอยอนาล็อกที่หาย เปิด และปิด ไดรเวอร์ GrIP ที่เปิดและปิด การย้อนค่าตั้งเมื่อยกเลิก ผังปุ่มที่มีค่า mask ซ้ำหรือขาดหาย และกรณีขอบเท่ากัน สลับลำดับ หรือค่าล้น 16 บิต โพรบนี้มีไฟล์ผลสถานะเป็นจุดตรวจ การตรวจ GrIP ใช้สถานะไดรเวอร์และค่าอินพุตที่กำหนดในโพรบ

การเปิด Controls และสลับจอยเขียนธง 0 ให้แถว Calibrate ทุกทางในไบนารีที่เตรียม จึงเข้าถึงสูตรใน DOSBox โดยเรียกปลายทางของ CALL `0x34df4` จาก callback ปรับแกนโดยตรง การจับภาพและตรวจจอยอนาล็อกจากแถว Define Joystick ใช้การรัน SETUP จากชุดเกม [ตำแหน่งคำสั่งกำหนดธง](evidence/2026-12-12-setup-controls-platform/reference.asm)

## Define Keyboard ครบหกแถว

เพิ่มการเทียบแถว `0xbb4–0xc54` ของเมนู Define Keyboard กับ Prepared SETUP เดิม ตัวจัดการเริ่มที่ `0x353b3` และเว้นระยะ `0xf4` ต่อแถว จากคำสั่งของแถวแรกและแถวสุดท้าย เมื่อได้ make code ตัวจัดการบันทึกลง CFG แล้วหาชื่อจากตารางที่ `0x3ecb` ถ้าไบต์แรกของชื่อเป็น `9ch` ให้รับปุ่มต่อ สคริปต์ติดโพรบที่ตัวรอเฟรมเพื่อป้อน Enter ค้างและปล่อย ปุ่มไม่รู้จัก `7fh` แล้วจึงป้อนปุ่มที่รู้จักและปล่อยครบทุกแถว โพรบเก็บ CFG หกไบต์ ค่า snapshot, label pointer หกตำแหน่ง, แถวเลือก และธงออก ฝั่งบิลด์ C ปิดทางเข้า callback เดิมเฉพาะในสำเนาทดสอบเพื่อยืนยันว่าตัวจัดการ C ทำงานจริง [assembly อ้างอิง](evidence/2026-12-12-setup-controls-platform/keyboard-reference.asm) · [โพรบ](../tools/decomp/tests/setup_keyboard_binding_probe.S)

ผลของบิลด์รวม `ff5f45a7…` ตรง 540 ไบต์จาก 9 ระเบียน ครบเปิดเมนู กำหนดปุ่มหกแถว ยกเลิก และเปิดใหม่ ทั้งสองฝั่งคืน DOS 0 ผลยืนยันว่าแต่ละแถวเลือกชื่อและเก็บ scan code ถูกต้อง ย้อน CFG เมื่อยกเลิก และเปิดใหม่แล้วแสดงชื่อที่ตรงกับค่าที่คืน ส่วนภาพจากการใช้คีย์จริงตรวจในงาน Define Keyboard ก่อนหน้า [ผลเทียบหกแถว](evidence/2026-12-12-setup-controls-platform/keyboard-dosbox.json) · [ผลทดสอบภาพเดิม](2026-12-11-setup-options-c.md)

```sh
python3 -B tools/decomp/tools/check_setup_keyboard_binding_dosbox.py \
  "$dosbox" "$ref" build/setup-controls-build/SETUP.EXE build/setup-keyboard-dosbox
```
