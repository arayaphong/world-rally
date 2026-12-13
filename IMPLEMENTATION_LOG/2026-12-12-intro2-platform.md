# INTRO2.EXE · ตัวรับรหัสคีย์ของ DOS

ย้ายตัวถอด scan code ของคีย์บอร์ดจากทั้ง IRQ0 และ IRQ1 ใน `INTRO2.EXE` มาใช้ `hiscore_key_event` ซึ่ง START, BIGI และ HISCORE ใช้อยู่แล้ว เมนูอ่านตารางสถานะเดิมจากรูทีน C นี้ [ฐานการส่งสถานะของ INTRO2](2026-12-12-intro2-handoff.md) · [รูทีน C ร่วม](../tools/decomp/src/dos/hiscore.c) · [ตัวเชื่อม DOS](../tools/decomp/src/dos/intro2_platform_abi.S)

## หลักฐานและข้อตกลง

ตรวจไฟล์อ้างอิง SHA-256 `e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c` จากชุด WAV ด้วย GNU objdump 2.47 และ REA 6.10.1 กับ Ghidra 12.2 แมป LE object 1 ที่ฐาน `0x10000` ได้ ELF SHA-256 `160e93c1ebf1e51d315cddecaddea6a08da07d9012718e92b84cc64e84f8898b` ตามขั้นตอนในบันทึกการส่งสถานะ

- IRQ1 ใน ELF ที่ `0x10ab1` อ่านพอร์ต `60h` และเข้าโค้ดตอบรับ PIC ที่ `0x10b1f` ก่อนคืนด้วย IRET พบการติดตั้ง handler จาก `0x10b52` ซึ่งส่งที่อยู่ดังกล่าวให้ DPMI ผ่านรูทีนตั้งเวกเตอร์ [assembly IRQ1](evidence/2026-12-12-intro2-platform/reference-keyboard-irq1.asm)
- IRQ0 อ่านพอร์ตเดียวกันที่ `0x332bb` และเรียกตัวอ่าน GrIP ต่อที่ `0x33328` ทั้งสองทางใช้ byte prefix ที่ object offset `0xb25` รหัสล่าสุดที่ `0x1481c` และตารางกดค้าง 128 ไบต์ที่ `0xc03` ลำดับ `E0 2A E0` เพิ่ม prefix ทีละสถานะและข้ามการเขียนตาราง รหัสอื่นล้าง prefix เก็บรหัสเต็ม แล้วเขียน `80h` ตอนกด หรือศูนย์ตอนปล่อยที่ช่อง `scan & 7fh` [assembly IRQ0](evidence/2026-12-12-intro2-platform/reference-keyboard-irq0.asm)
- REA Evidence `ev_3f5654fe226510ee66713f114de185f21958e553505b2265bb80146d2e60d258` ระบุว่า Ghidra ยังไม่ได้สร้างรายการฟังก์ชันสำหรับ IRQ ทั้งสองจากการวิเคราะห์อัตโนมัติ ส่วน decompile รูทีนรอ timer `0x10b8e` ขาดทางเดินหลัง polling และ CLI แบบ call destination แจ้งว่า Ghidra ไม่รองรับ ตัวเลขที่ใช้ต่อจึงยืนยันจากขอบเขตคำสั่งใน objdump และทดสอบผลเขียนหน่วยความจำด้วย DOSBox [REA อัตโนมัติ](evidence/2026-12-12-intro2-platform/keyboard.rea.json) · [ผล CLI](evidence/2026-12-12-intro2-platform/irq1-caller-analysis.rea.json)

## ตำแหน่งแพตช์

ตำแหน่งในตารางอยู่ใน LE object 1 ตัวบิลด์ตรวจไบต์และช่วง LE fixup ก่อนเขียนทุกจุด จากนั้นลิงก์ ABI และ C ที่อยู่หลังข้อมูลของ object 1 ตัวเชื่อมหาฐาน DS ของเกมจาก call/pop แล้วส่งฐานและ scan code ให้ C การติดตั้ง IRQ0/IRQ1, เวลา PIT, เสียง, การอ่าน GrIP และการส่งต่อ IRQ ให้ BIOS ใช้ทางเดินเดิมของ EXE [ข้อกำหนดสำหรับตัวบิลด์](../tools/decomp/tools/intro2_platform_patch.py)

| Object offset | ไบต์ก่อน | ไบต์ของบิลด์ที่ทดสอบ | การทำงาน |
|---|---|---|---|
| `0xab1` | `60e460803d` | `e95aab1500` | ไปยังตัวเชื่อม IRQ1 เพื่ออ่านพอร์ต เรียก C แล้วกลับไป EOI/IRET ที่ `0xb1f` |
| `0x232bd` | `803d` | `eb57` | หลังอ่านพอร์ต กระโดดข้ามตัวถอดรหัสเดิม |
| `0x23316` | `0fb6d880e37f` | `e90283130090` | ทางต่อไปยังตัวเชื่อม IRQ0 เพื่อเรียก C แล้วดำเนิน IRQ ที่ `0x23328` |

บิลด์รวมที่ทดสอบมี SHA-256 `16d72d8ad1832957be3368d677625fae369c9722996e25d1e82827eb5d655204` ไบต์เป้าหมายของ JMP ใกล้ขึ้นกับตำแหน่ง payload ส่วน JMP สั้นที่ `0x232bd` ต้องยาวสองไบต์ เพราะข้อมูล immediate ถัดไปที่ `0x232bf` มี LE fixup ตัวถอดเดิมไม่ทำงานอีกหลังจาก IRQ เข้าทาง JMP สั้น

## ทำซ้ำและผลตรวจ

ใช้ GCC 16.2.1 i386, GNU binutils 2.47, Python 3 และ DOSBox Staging 0.83.1 (8888e) บิลด์ candidate จาก INTRO2 ในชุดที่เตรียมแล้ว แล้วทดสอบด้วยคำสั่งต่อไปนี้ เปลี่ยนชื่อโฟลเดอร์ผลสำหรับแต่ละรอบ [สคริปต์ตรวจ](../tools/decomp/tools/check_intro2_platform_dosbox.py) · [โพรบ C](../tools/decomp/tests/intro2_platform_probe.c) · [ตัวเชื่อมโพรบ](../tools/decomp/tests/intro2_platform_probe.S)

```sh
python3 -B tools/decomp/tools/build_intro2.py WorldRal/GO/INTRO2.EXE build/intro2-keyboard.exe
python3 -B tools/decomp/tools/check_intro2_platform_dosbox.py \
  WorldRal/GO/INTRO2.EXE build/intro2-keyboard.exe \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox build/intro2-keyboard-check
```

โพรบทำงานหลัง PMODE/W เข้าโหมดป้องกัน ใช้ AL ส่งค่าทดสอบแทนการอ่านพอร์ตและเรียกทั้งสองเส้นทาง IRQ1 คืนผ่าน IRET ส่วน IRQ0 คืนหลังขั้นเขียนสถานะ ทดสอบ prefix ตั้งต้น 0 ถึง 4 และ scan code ทุกค่าจาก 0 ถึง 255 รวม 2,560 กรณีต่อ EXE ตรวจ prefix, scan code ล่าสุด, ตาราง 128 ไบต์ และ byte guard สองข้างบล็อก ทั้งไฟล์ต้นฉบับและผลบิลด์คืน DOS 0 การทดสอบนี้ตรึงรหัสที่มาจากพอร์ต การตอบสนองเมื่อป้อนคีย์ผ่านโปรแกรมจริงตรวจในชุดเส้นทางเมนู [ผล DOSBox](evidence/2026-12-12-intro2-platform/dosbox-keyboard.json)
