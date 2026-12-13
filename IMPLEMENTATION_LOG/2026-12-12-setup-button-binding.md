# 1.3.3 · การบันทึกปุ่มจอยสติ๊กใน SETUP

บิลด์ปัจจุบันย้ายวงรอบกำหนดปุ่มทั้งหกแถวไปเป็น C สคริปต์ทดสอบชื่อเดิมขยายการตรวจเป็นทั้งวงรอบและการยกเลิก [ผลตรวจบิลด์ปัจจุบัน](2026-12-12-setup-joystick-closure.md)

ย้ายการเลือกตัวอย่างปุ่มและการเขียน CFG ของตัวจัดการปุ่มจอยสติ๊กหกช่องไปใช้ฟังก์ชัน C เดียว ตัวเชื่อมส่งผลกลับไปยังจุดรออินพุตหรือจุดค้นชื่อปุ่มของ `SETUP.EXE` โดยให้วงรอบเฟรม การอ่าน gameport และการแสดงเมนูทำงานผ่านทางเดิม [ซอร์ส C](../tools/decomp/src/dos/setup_button_binding.c) · [ตัวเชื่อม](../tools/decomp/src/dos/setup_button_binding_abi.S) · [บัญชี callback เดิม](2026-12-11-setup-options-c.md)

## หลักฐานจากไฟล์อ้างอิง

ใช้ Prepared `WorldRal/SETUP/SETUP.EXE` SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` อ่าน object 1 เป็น ELF32 ฐาน `0x10000` ตามวิธีในบัญชี SETUP เดิม ELF ที่ใช้กับ objdump มี SHA-256 `4d790a888a3b8c71c2b8e81c425fce171f19e8413fb081ad3326807d064d7478` [วิธีเตรียม ELF](2026-12-11-setup-menu-c.md#วิธีทำซ้ำ) · [คำสั่ง x86 ทั้งหกช่วงและตัวค้นค่า](evidence/2026-12-12-setup-button-binding/reference.asm)

เพิ่มสัญลักษณ์ `setup_joystick_binding_reference=.text:0x35a8f,global,function` ด้วย `objcopy --add-symbol` แล้วอ่าน callback แรกด้วย REA 6.10.1 และ Ghidra 12.2 ได้ ELF SHA-256 `98a4d0b1dd35ada224b57b51e6d2ec061acb9bf50699f20135df53d2625f0032` และหลักฐาน `ev_527767d6c38979a8e6b293fa7ac4f11a83cc50fc59895b00c91b0ae2cefbf789` ใช้คำสั่ง x86 ยืนยันค่าที่อยู่ ค่าที่เขียน และการส่งผ่านรีจิสเตอร์ [หลักฐาน REA](evidence/2026-12-12-setup-button-binding/binding.rea.json)

| Callback | เริ่มประเมินตัวอย่าง | ตำแหน่ง word ใน CFG |
| --- | --- | --- |
| `0x35a8f` | `0x35b4c` | `0x2d` |
| `0x35bf6` | `0x35cb3` | `0x2f` |
| `0x35d5d` | `0x35e1a` | `0x31` |
| `0x35ec4` | `0x35f81` | `0x33` |
| `0x3602b` | `0x360e8` | `0x35` |
| `0x36192` | `0x3624f` | `0x37` |

ค่า DWORD `0x324d0` เท่ากับ 1 และ CFG `0x13` เท่ากับ 1 เลือก GrIP ตรวจ 12 บิตต่ำของ DWORD ที่ `0x324d8` ถ้าพบปุ่มจะอ่าน DWORD นั้นซ้ำ เก็บ 16 บิตต่ำใน CFG และส่ง DWORD ทั้งหมดผ่าน EAX ไปค้นชื่อปุ่มที่ `0x3320b` ด้วยตาราง `0x421b` ถ้า GrIP เข้าเงื่อนไขแต่ 12 บิตต่ำเป็นศูนย์จะรอรอบถัดไป เมื่อไม่เข้าเงื่อนไข GrIP จะตรวจ CFG `0x14` ถ้าเป็นศูนย์จะออกจาก callback ถ้าเปิดไว้จะรอ word จาก `0x30fcd` เมื่อ word เป็นค่าที่ไม่ใช่ศูนย์จะอ่านซ้ำ เขียนค่าใน CFG และส่งค่าแบบ zero-extension ไปค้นในตาราง `0x41d3` คำสั่ง `CMP [ESI],EAX` ในตัวค้นชื่อยืนยันว่าต้องส่งค่า EAX เต็ม 32 บิตแม้ CFG รับเพียง word เดียว

แต่ละจุดเริ่มใช้ `eb4e` แทน `833d` ข้าม operand ที่มี LE fixup ไปยังคำสั่ง near conditional เดิมที่ถัดไป `0x50` ไบต์ ตรงนั้นแทน `0f8472ffffff` ด้วย JMP ไปตัวเชื่อม i386 และ NOP ตัวเชื่อมรักษารีจิสเตอร์ของ callback ไปจนถึงตัวเลือกทางเดิม ในทางที่พบปุ่มให้คืนค่าตัวอย่างผ่านช่อง EAX ที่บันทึกไว้ ผลบิลด์รวมเก็บก่อนและหลังครบ 12 จุด [ตารางแพตช์](../tools/decomp/tools/setup_button_binding_patch.py) · [ไบต์จากบิลด์ที่ตรวจ](evidence/2026-12-12-setup-button-binding/patch.json)

## ทำซ้ำใน DOSBox

สร้างบิลด์รวมจากไฟล์เตรียมของเกม แล้วรันตัวตรวจแบบ offscreen โดยใช้ไดเรกทอรีผลใหม่

```sh
python3 -B tools/decomp/tools/build_setup_menu.py WorldRal/SETUP/SETUP.EXE build/setup-final
python3 -B tools/decomp/tools/check_setup_button_binding_dosbox.py \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  WorldRal/SETUP/SETUP.EXE build/setup-final/SETUP.EXE build/setup-binding-check
```

โพรบใส่ตัวอย่างลงในสถานะอุปกรณ์ที่เกมอ่านและเรียกช่วงประเมินตัวอย่างจริง ตรวจว่าทางรอ ทางปิด และทางเลือกตารางเป็นไปตามค่าที่ป้อน เก็บค่า EAX ที่ส่งต่อพร้อม word CFG ทั้งหกช่องและ word ประกบอีกสองช่อง ตรวจเก้ากรณีต่อช่อง ได้แก่ ปิด analog, analog ว่าง, ปุ่ม analog, ค่า analog ที่มีแต่บิตสูง, GrIP ที่มีค่าเฉพาะเหนือบิต 11, ค่าตัวอย่าง GrIP เต็ม DWORD, GrIP ขณะปิด analog, และการกลับไปใช้ analog เมื่อค่า CFG สำหรับ GrIP เป็น 0 หรือ 2

บิลด์ SHA-256 `ff5f45a72bc5ce70effb9a20af34e52e9bbc07e4ea943703dcece96fe914a25c` ผ่านครบ 54 คู่ บันทึก 1,512 ไบต์ต่อรุ่นได้ SHA-256 `e5e085b3602be057550ecb708895c11c6d057c772a61eec5e7970f35d3bc3698` ตรงกัน จุดตรวจอยู่ก่อนรอเฟรมหรือก่อนค้นชื่อปุ่ม ตัวตรวจเฉพาะส่วนนี้จึงบันทึกค่าแทนภาพและครอบคลุม GrIP จากตัวอย่างที่ป้อนในหน่วยความจำ [ซอร์สโพรบ](../tools/decomp/tests/setup_button_binding_probe.S) · [ผลรายกรณี](evidence/2026-12-12-setup-button-binding/dosbox.json)
