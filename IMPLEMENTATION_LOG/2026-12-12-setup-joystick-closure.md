# 1.3.3 · ปิดวงรอบกำหนดปุ่มจอยของ SETUP

การกำหนดปุ่มจอยทั้งหกแถวเดินผ่านวงรอบ C เดียวตั้งแต่เข้าจากตารางเมนูจนปล่อยปุ่มที่ตั้งเสร็จ ตัวจัดการรับสถานะคีย์และจอยจากบริการเฟรมของ DOS ใช้ตัววาดและตารางชื่อปุ่มที่ SETUP โหลดอยู่ และเขียน word ลง `SETUP.CFG` ตามแถวที่เลือก งานนี้ต่อจากตัวรับค่าปุ่มและทางยกเลิกของ Controls [ซอร์ส C](../tools/decomp/src/dos/setup_button_binding.c) · [ผลตรวจการเขียนค่าปุ่มรอบก่อน](2026-12-12-setup-button-binding.md) · [การคืนค่าใน Controls](2026-12-12-setup-controls-platform.md)

## การตรวจไฟล์อ้างอิง

อินพุตคือ Prepared `WorldRal/SETUP/SETUP.EXE` SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` ใช้ ELF32 ที่แมป LE object 1 ที่ `0x10000` แล้วเพิ่มซิมโบล `setup_bind_first_reference=.text:0x35a8f,global,function` และ `setup_bind_last_reference=.text:0x36192,global,function` ด้วย `objcopy --add-symbol` ELF ที่ใช้มี SHA-256 `c36c0b34a0c692ffbe644de828f5cd3b65d919b35168dc2999489d5052d6d93c` ผล `rea decompile <ELF> setup_bind_first_reference --provider ghidra --json` ได้ Evidence `ev_cf77eb0533d185c2df97e21bdc16e58fc825cf6f1c601529fa5722a03609fe44` Pseudocode ยืนยันวงรอบและเงื่อนไขส่วนใหญ่ ใช้ objdump อ่านการส่ง ESI ไป ECX และคำสั่ง `XCHG` ที่ Ghidra แสดงเป็น `extraout` [วิธีเตรียม ELF](2026-12-11-setup-menu-c.md#วิธีทำซ้ำ) · [หลักฐาน REA](evidence/2026-12-12-setup-joystick-closure/binding.rea.json) · [คำสั่ง x86](evidence/2026-12-12-setup-joystick-closure/reference.asm)

| Object offset ใน callback แรก | สิ่งที่พบ |
| --- | --- |
| `0x35a8f–0x35acc` | รอเฟรม ส่งภาพ วาดพื้นหลังและเมนู แล้ววนจนปล่อยจอยที่กดค้าง กรณีมี GrIP ตรวจบิตต่ำ 12 บิตของ `0x324d8` ทาง analog ตรวจไบต์ต่ำของ word ที่ `0x30fcd` |
| `0x35acd–0x35b0c` | ตั้งคาบกระพริบ 10 และตัวนับ 0 ที่ `0x3596f` กับ `0x3596b` ใช้ ESI ระบุแถวที่เลือก วาดเคอร์เซอร์และรอเฟรมจนบิต 7 ของ scan code ที่ `0x2416c` เป็น 1 |
| `0x35b14–0x35b4c` | รอและส่งเฟรมก่อนหักจำนวน tick จากตัวนับแบบ signed เมื่อถึง 0 ให้ตั้งคาบใหม่และสลับตัวชี้ชื่อเดิมกับข้อความว่างที่ `0x2613` เขียนชื่อในแถวแล้ววาดพื้นหลังและเมนู |
| `0x35b4c–0x35bbc` | GrIP ที่เปิดใช้รับข้อมูลเมื่อบิตต่ำ 12 บิตมีค่า เก็บ 16 บิตลง CFG และค้นชื่อด้วย DWORD เต็ม หากได้ชื่อว่างยังรอค่าต่อไป ทาง analog ที่เปิดรับ word เต็มและใช้ชื่อจากตาราง แม้ชื่อจะเป็นค่าว่าง ทางปิด analog ออกจาก callback |
| `0x35bbc–0x35bf5` | หลังได้ชื่อแล้วรอปล่อยปุ่มและวาดตามลำดับเฟรมเดิม ใช้ DWORD เต็มตรวจการปล่อย GrIP ส่วน analog ยังคงใช้ไบต์ต่ำ |

ตารางเมนู Define Joystick เริ่มที่ `0xcb8` มีแถวกำหนดปุ่มที่ดัชนี 7–12 และ word CFG ที่ `0x2d–0x37` ตัวบิลด์ตรวจไบต์ `PUSHAD, PUSH ESI, CALL wait` เจ็ดไบต์ที่ `0x35a8f + i × 0x167` ทั้งหกจุดก่อนใส่ JMP ไปตัวเชื่อมร่วมกับ NOP สองไบต์ ตัวเชื่อมคำนวณฐานของอิมเมจจาก EIP และคืนรีจิสเตอร์เดิม การย้ายนี้รวมทางเลือกตัวอย่างเข้ากับวงรอบ C เดียว [จุดแพตช์](../tools/decomp/tools/setup_button_binding_patch.py) · [ตัวเชื่อม i386](../tools/decomp/src/dos/setup_button_binding_abi.S) · [ไบต์ก่อนและหลัง](evidence/2026-12-12-setup-joystick-closure/patch.json)

ตรวจรายการ `load_le(...).fixups` ตาม `target_offset` ของ callback ทั้งหก พบ relocation ถึงแต่ละตัวจากช่อง action ในแถวเมนูเพียงแห่งเดียวที่ `0xda4, 0xdc4, 0xde4, 0xe04, 0xe24, 0xe44` ตรงตามลำดับ รายการนี้ใช้ยืนยัน pointer ที่ตัวตรวจนำไปเรียก [ตัวอ่าน LE](../tools/decomp/tools/le_image.py)

## ทำซ้ำและตรวจรับ

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python และ DOSBox Staging 0.83.1 (8888e) เลือกไดเรกทอรีผลใหม่แล้วรันจากรากโปรเจกต์

```sh
python3 -B tools/decomp/tools/build_setup_menu.py WorldRal/SETUP/SETUP.EXE build/setup-joystick-finish
python3 -B tools/decomp/tools/check_setup_button_binding_dosbox.py \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  WorldRal/SETUP/SETUP.EXE build/setup-joystick-finish/SETUP.EXE build/setup-joystick-finish-probe
```

โพรบเข้าสู่ callback ผ่าน pointer ในแถวเมนูจริงทั้งสองฝั่ง ฝั่งบิลด์ตรวจ JMP ที่ทั้งหกจุดว่าถึง C โพรบใช้สำเนา EXE ใส่สถานะอุปกรณ์ที่ตัวรอเฟรมและข้ามการวาดเพื่ออ่านสถานะได้โดยตรง ตรวจเก้ากรณีต่อแถว ได้แก่ ปิดอุปกรณ์, analog กดค้างแล้วปล่อย, ปุ่ม analog ที่มีชื่อ, ค่าที่มีบิตสูงของ analog, GrIP มีข้อมูลเหนือบิต 11 ในช่วงรอ, ตัวอย่าง GrIP เต็ม DWORD ที่ชื่อไม่ตรง, การใช้ GrIP ตอนปิด analog, และทางกลับไปใช้ analog เมื่อค่าเปิด GrIP เป็น 0 หรือ 2 ในแต่ละกรณีเรียก Cancel ของ Define Joystick หลังจบการกำหนดปุ่มและตรวจการคืน CFG ทั้งหก word [โพรบ x86](../tools/decomp/tests/setup_button_binding_probe.S) · [ตัวเทียบ DOSBox](../tools/decomp/tools/check_setup_button_binding_dosbox.py)

ผ่านทั้ง 54 คู่ รวมผลตรงกัน 9,072 ไบต์ต่อฝั่ง SHA-256 `a9f9df65b1cd6776c5c78c7c857fcad0b68e66724be50658a4b4775bb635cc99` บันทึกจำนวนเฟรม ชื่อปุ่ม ตัวนับกระพริบ ค่าปุ่มระหว่างรอและหลังบันทึก ตลอดจนธงออกจากเมนูและ CFG ที่คืนหลัง Cancel การทดสอบ GrIP ในชุดนี้ป้อนข้อมูลที่เกมอ่านใน DOSBox [ผลทดสอบ](evidence/2026-12-12-setup-joystick-closure/dosbox.json)
