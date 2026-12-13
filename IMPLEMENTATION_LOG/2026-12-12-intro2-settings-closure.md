# 1.3.7 · ค่าตั้ง DOS สำหรับ INTRO2

ตัวโหลดหลัง PMODE/W ใช้ C อ่าน `SETUP.CFG` 68 ไบต์และนำค่าไปใช้กับเสียง การควบคุม และตัวเลือกฉาก ใช้บริการ DOS เดิมสำหรับอ่านพาธจาก `ROOTS.DIR` เปิดไฟล์แบบมีข้อความผิดพลาด เลือกไดเรกทอรีทรัพยากร และเริ่มไดรเวอร์ GrIP ซอร์สนี้ทำงานกับตัวอ่านอินพุตและการส่งสถานะของ INTRO2 ที่ตรวจไว้ก่อนหน้า [การถอด scan code](2026-12-12-intro2-platform.md) · [การส่งสถานะ](2026-12-12-intro2-handoff.md)

## หลักฐานและสัญญา

ใช้ `WorldRal/GO/INTRO2.EXE` จากชุดเตรียม WAV SHA-256 `e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c` อิมเมจ ELF i386 ที่ฐาน `0x10000` สร้างตามบันทึก VGA แล้วเพิ่มซิมโบล `intro2_config_reference` ที่ offset `0x23a37`, `intro2_roots_reference` ที่ `0x239e7` และ `intro2_directory_reference` ที่ `0x23998` ด้วย `objcopy --add-symbol name=.text:offset,global,function` ได้ SHA-256 `079c1c28ca27e52e66ead2539026070af5922a5a4d37174f0d43351c778ed1d0` REA 6.10.1 และ Ghidra 12.2 วิเคราะห์จุดเข้าเหล่านี้และตัวตั้งระดับช่องเสียงที่ ELF `0x5a617` ด้วย evidence `ev_4ff60df02531fa4f2e075b99f20b0e5633d5f86745a2a37308150aeeec9a2508` ใช้ objdump ตรวจ operand และลำดับการเรียก [REA](evidence/2026-12-12-intro2-closure/settings.rea.json) · [Assembly](evidence/2026-12-12-intro2-closure/settings-reference.asm)

- จุด `0x23a37` รับฐานผ่าน DS เปลี่ยนคำสั่งต้น `60e8aaffffff` เป็น JMP ไป ABI แล้วใช้ NOP เติมหนึ่งไบต์ ตัวเชื่อมคืนรีจิสเตอร์และ CF ตามสัญญาตัวเรียก ค่าปกติ CF=0 เมื่อเปลี่ยนไดเรกทอรีได้ ส่วนเช็กเวอร์ชันที่ `0x22ef2` ใช้ไบต์แรกของบัฟเฟอร์หลังโหลดตามเดิม
- โหลด CFG ผ่าน DOS `3D02h` เพื่อตรวจเปิดแบบอ่านเขียน เมื่อปิด handle สำเร็จจึงเปิดอ่านผ่านบริการที่ `0x803` และอ่านด้วย `3F00h` ไม่เกิน 68 ไบต์ลง object offset `0x23575` ไฟล์สั้นคงค่าท้ายบัฟเฟอร์เดิม ไฟล์ที่หาไม่พบเดินต่อโดยใช้ค่าตั้งต้น `ROOTS.DIR` หายเดินผ่านทางคืน DOS 2 ของบริการเปิดไฟล์
- กำหนดชนิดการ์ด พอร์ต IRQ DMA และอัตราสุ่มเสียงที่ `0x43983–0x4398b` ใช้เพลงสี่ช่องเมื่อ CFG เปิดเพลงและจำนวนช่อง FX จาก `CFG[0x0b]` เมื่อปิดทั้งคู่ชนิดการ์ดที่ใช้งานกลายเป็น 0 ระดับช่องเพลงเขียนที่ `0x44114 + 0x4a × channel + 0x1a` เมื่ออยู่ในช่วง 0–64
- คัดผังคีย์ลง `0x42–0x47` หาก GrIP เชื่อมได้ คัดปุ่ม 12 ไบต์ไป `0x22040` และปิดทาง gameport ทางปกติวางผัง gameport แบบเว้นไบต์ที่ `0x21665` แล้วแยกค่าปรับแกน X/Y จากไฟล์แบบสลับแกนไว้ที่ `0x2169b–0x216a6` การเริ่ม GrIP ผ่าน `0x2204c` และคืน PIC mask ที่บันทึกไว้ ก่อนใช้บริการเลือกไดเรกทอรีที่ `0x23998`

[ซอร์ส C](../tools/decomp/src/dos/intro2_settings.c) · [ตัวเชื่อม ABI](../tools/decomp/src/dos/intro2_settings_abi.S) · [จุดแพตช์](../tools/decomp/tools/intro2_settings_patch.py)

## ตรวจซ้ำ

โพรบแทนเฉพาะ entry ของสำเนาทดสอบด้วยตัวเรียก `0x23a37` แล้วบันทึก CF ไดเรกทอรี DOS บัฟเฟอร์ CFG ค่ามิกเซอร์ เสียง ผังคีย์ แกนจอย และค่าภาพ ผลตรวจ 11 คู่ตรงกัน ครอบคลุม CFG ติดตั้ง จอยอนาล็อก ระดับเสียงเกินช่วง ปิดเสียงทั้งหมด GrIP ที่หาไดรเวอร์ไม่พบ ไฟล์สั้น ไฟล์ยาวเกิน 68 ไบต์ เวอร์ชันผิด CFG หาย ROOTS หาย และไดเรกทอรีทรัพยากรหาย โพรบจับผลของตัวโหลดก่อนตัวเรียกตรวจเวอร์ชัน ภาพเมนูและการส่งต่อยืนยันแยกในชุดตรวจทั้งฉาก

```sh
python3 -B tools/decomp/tools/check_intro2_settings_dosbox.py \
  build/repeat-intro2/game build/repeat-intro2/INTRO2.EXE \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/recheck-intro2-settings
```

[ผลเทียบรายกรณี](evidence/2026-12-12-intro2-closure/settings.json) · [โพรบ](../tools/decomp/tests/intro2_settings_probe.S)
