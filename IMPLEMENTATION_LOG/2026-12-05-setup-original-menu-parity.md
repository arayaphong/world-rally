# 1.3.3 · คืนหน้าตั้งค่าเดิมและตรวจ SETUP.CFG ผ่านเมนู

เลือก `SETUP` จากเมนู START เพื่อเข้าหน้าตั้งค่าต้นฉบับได้อีกครั้ง ฉบับแพตช์ใช้รูทีนวาด การรับคีย์ ตัวเลือกย่อย และการจัดการค่าเดิมร่วมกับตัวส่งข้อมูลให้ DOS ที่บิลด์จาก C การแปลส่วนที่เหลือเป็น C ยังอยู่ระหว่างดำเนินการ [แผนงาน](MODERN_OS_PORT_PLAN.md) · [ตัวทดลอง C ทางเปิดเกมอัตโนมัติ](2026-12-05-modern-os-port-1-3-3-setup.md)

## ไฟล์และตำแหน่งแพตช์

| รายการ | ค่า |
| --- | --- |
| `WorldRal/SETUP/SETUP.EXE` อ้างอิง | SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` |
| `SETUP.EXE` หลังแพตช์ | SHA-256 `5dfe739c4dd383a404d220730cf4f48d97f77b6c6bbc2b5c7f36a77e1e4d292f` |
| ช่วงเปลี่ยน | File offset `0x18E17–0x18E28` ขนาด 18 ไบต์ |
| ไบต์เดิม | `50 53 B8 00 40 00 00 8B 1D 10 01 01 00 CD 21 5B 58 C3` |
| ไบต์ใหม่ | `50 B8 00 40 00 00 53 8B 1D 10 01 01 00 CD 21 5B 58 C3` |

ไฟล์ทั้งสองขนาด 444,149 ไบต์ และใช้ LE entry เดิมที่ object offset `0xFF70` ตำแหน่ง object 1 บนดิสก์เริ่มที่ `0x8C00` ส่วน ELF ที่ใช้วิเคราะห์โหลดที่ `0x10000` โค้ดเดิมที่ `0x42A52` เปิด/ตัด `SETUP.CFG` ส่ง EDX ชี้บัฟเฟอร์และ CX ระบุ 68 ไบต์ แล้วเรียกตัวเขียนที่ `0x20217` ก่อนปิดไฟล์ ฉบับ C ใส่คำสั่ง DOS `4000h` ใน EAX โหลด handle ผ่าน EBX และเรียก `INT 21h` ตัวเชื่อมเก็บและคืน EAX, EBX และใช้ตำแหน่ง fixup เดิมที่ object offset `0x10220` ซึ่งชี้ไปที่ handle `0x10110` ตัวบิลด์ตรวจ SHA ของต้นฉบับ ตรวจไบต์และ fixup ในช่วง และตรวจผลคอมไพเลอร์ก่อนวาง C ลงในส่วนเดิม [ซอร์ส C](../tools/decomp/src/dos/setup.c) · [ตัวบิลด์](../tools/decomp/tools/build_setup.py) · [assembly เดิม](evidence/2026-12-05-setup-menu-parity/reference-write.asm) · [assembly หลังแพตช์](evidence/2026-12-05-setup-menu-parity/candidate-write.asm)

ตรวจ ELF ผลบิลด์ SHA-256 `ddf4b5a9b1635b203799fbb3d52b75d0c8fdde7e53ec96d3019e4f1c628f5f04` ด้วย REA 6.10.1 และ Ghidra 12.2 Evidence `ev_371668a97182d4953dab27d0a8f4fc3ae462f86637f2af21d07296d3050d9e95` สำหรับตัวเขียน และ `ev_32154a9f6c6794d10534ef0c5426ad1d44397a42de5ef79afa0cc3dce1c2b9f6` สำหรับจุดจบ blit ตัวอ้างอิงใช้ object offset `0x33206` หลังคัด 16,000 DWORD ไป VGA ส่วนตัวรับตัวเลือก Rotation ที่ `0x46577` เขียนค่าเลือกไปที่ `0x1003B` ตรงกับไบต์ `0x3B` ใน `SETUP.CFG` REA หา procedure สำหรับ `0x46577` ไม่ได้ จึงยืนยันจาก assembly และผลไฟล์หลัง Save [หลักฐาน REA](evidence/2026-12-05-setup-menu-parity/menu-write.rea.json) · [assembly หน้าตั้งค่า](evidence/2026-12-05-setup-menu-parity/reference-menu.asm)

## ตัวรันและการตรวจ

หลัง START คืนรายการ SETUP แล้ว RALLY ส่งสถานะควบคุม `+CBh = 0` ให้ SETUP เดิม เมื่อ SETUP คืน DOS 0 ด้วยสถานะนี้ RALLY เปิด START อีกครั้ง ตัวรันเปิดรับคีย์หลังโปรแกรมวาดเฟรม SETUP ที่มองเห็นได้ แล้วส่งข้อมูลคีย์ผ่าน IRQ1 และเวกเตอร์ `09h` ให้ handler เดิมอ่านพอร์ต `60h` เส้นทางเปิดเกมที่ใช้ค่า `+CBh = 1` จัดการ CFG แล้วไป FADE ตามจุดตรวจเดิม [ทางส่งต่อใน RALLY](../tools/decomp/src/dos/rally_dispatch.c) · [การสังเกตจากตัวรัน](../src/runner/protected_mode.cpp)

รอบอ้างอิงส่งคีย์ X11 จริงผ่าน START และหน้าตั้งค่า โดยเลือก `Graphics → Rotation → HUGE` กด `Accept` กลับหน้าตั้งค่าแล้วเลือก `Save` ต้องส่งคีย์ปล่อย Enter ก่อนรอออก ตัวตรวจบันทึก scan code และ tick ที่ส่ง IRQ1 ในรอบนี้ แล้วป้อนคู่ tick/scan เดิมให้ฉบับแพตช์ผ่าน `WRF_SETUP_KEY_REPLAY` ทำให้เทียบภาพตำแหน่งเดียวกันได้แม้พื้นหลังรถวิ่งอยู่ `WRF_SETUP_FRAME_PREFIX` จับ RGB 320×200 โดยตรงเมื่อภาพเปลี่ยนหลัง blit [ตัวตรวจเมนู](../tools/decomp/tools/check_setup_menu.py) · [scan code และเวลา](evidence/2026-12-05-setup-menu-parity/setup.keys)

## ทำซ้ำ

ใช้ GCC 16.2.1, GNU Binutils 2.47, X11 ผ่าน `DISPLAY` และ DOSBox Staging 0.83.1 สคริปต์เตรียมเกมจาก ZIP และใช้ `wrf/SETUP` กับ `wrf/DATA/SETUP4.RAW` จากชุดเกมเดิม

```sh
work=$(mktemp -d)
tools/decomp/tools/run_setup_checks.sh \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox "$work/setup"
```

ได้ `$work/setup/SETUP.EXE`, `rally`, `menu/comparison.json`, ภาพ PPM ของทั้งสองรอบ และผลตรวจทางอัตโนมัติ เมื่อต้องการเล่นชุดแพตช์ด้วยตัวรัน native ในสำเนาเกม ให้ใช้ผลบิลด์ที่ `WorldRal/SETUP/SETUP.EXE` และ `runtime/rally` ของสำเนานั้น

## ผลตรวจ

- จากเกมที่เตรียมใหม่จาก ZIP กด SETUP จากเมนูเดิม เปิด Graphics เลือก Rotation จาก `NORMAL` เป็น `HUGE` กด Accept แล้ว Save ไฟล์ทั้ง 68 ไบต์ตรงกันระหว่างต้นฉบับกับฉบับแพตช์ เทียบกับไฟล์ก่อนแก้เปลี่ยนหนึ่งไบต์ที่ `0x3B` จาก `01h` เป็น `02h` และ trace ยืนยันว่าทั้งการเขียนเมื่อเข้าหน้าและการเขียนหลัง Save เรียกตัวส่งข้อมูล C ในฉบับแพตช์ [ผลเทียบ CFG](evidence/2026-12-05-setup-menu-parity/menu.json) · [trace ตัวแพตช์](evidence/2026-12-05-setup-menu-parity/candidate.trace)
- RGB 320×200 ตรงกันทั้ง 302 เฟรมที่จับจาก SETUP ตาม scan code 58 ไบต์ชุดเดียวกัน รวมหน้าตั้งค่า Graphics และ Save ทั้งสองคืน DOS 0 พร้อมสถานะ 219 ไบต์ที่ RALLY อ่านกลับตรงกัน และจอ START หลังกลับตรงกับเฟรมเต็มก่อนเข้า SETUP ผลผ่านซ้ำในชุดที่ใช้ RALLY, FADE, SPLIT, BIGI และ START จากงานก่อนหน้า [แฮชเฟรม](evidence/2026-12-05-setup-menu-parity/frame-sha256.txt) · [Graphics หลังแก้ค่า](evidence/2026-12-05-setup-menu-parity/graphics-after.png) · [เฟรมก่อน Save](evidence/2026-12-05-setup-menu-parity/save.png) · [เฟรมเมื่อกลับ START](evidence/2026-12-05-setup-menu-parity/returned.png)
- ตรวจถดถอยทางเปิดเกมอัตโนมัติครบ 10 กรณีบนตัวรันและ 6 กรณีบน DOSBox ทั้งผลไฟล์ รหัสออก และการส่งต่อไป FADE [ผลทางอัตโนมัติ](evidence/2026-12-05-setup-menu-parity/automatic.json) · [ผล DOSBox](evidence/2026-12-05-setup-menu-parity/dosbox.json)

## การทดลองก่อนผ่าน

- fixture จากงาน START มีไฟล์ภาษาแล้วแต่ขาด `wrf/DATA/SETUP4.RAW` โปรแกรมอ้างอิงจึงคืน DOS 2 ก่อนวาดเมนู เพิ่มทรัพยากรจริงในชุดทดสอบ
- หลังเพิ่ม RAW เมนูแสดงได้แต่รอคีย์ไม่สิ้นสุด เพราะ SETUP ใช้ handler IRQ1 โดยตรง เพิ่มการส่งเวกเตอร์ `09h` จากคิวที่มีอยู่แล้วและได้ scan make/break จาก handler จริง
- Enter ที่ Rotation เปิดรายการ NONE, NORMAL, HUGE และ INSANE จึงต้องเลือก HUGE จากรายการย่อย อีกจุดที่พบคือกด Save แล้วเกมรอ Enter ปล่อยก่อนบันทึก ขั้นตอนทดสอบจึงตรวจ make และ break ทั้งคู่
- การเตรียม ZIP รอบที่สองเพื่อรันเฉพาะการทดสอบอัตโนมัติใช้พื้นที่ชั่วคราวเกินที่มี จึงให้ตัวตรวจคัดเฉพาะไฟล์เริ่มต้นจากชุดที่เพิ่งเตรียม การแตก ZIP ในสคริปต์รวมเกิดครั้งเดียว
