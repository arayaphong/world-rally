# 1.3.7 · ลำดับหน้าและการคืนสถานะของ INTRO2

ใช้ C สำหรับเตรียมสถานะเริ่มต้นของ INTRO2 เลือกรูทีนที่รับผิดชอบแต่ละหน้า ตรวจ Escape และจบฉาก โดยเรียกรูทีนโหลดทรัพยากร ตารางแอนิเมชัน และบริการรอเฟรมที่ไฟล์เกมใช้ การวาดเฟรมใช้ตัววาดที่มีอยู่และชุดเทียบภาพของ INTRO2 ตามจุดเดิม [งานตัววาด เฟด และอินพุต](2026-12-12-intro2-vga.md) · [สัญญาบล็อกสถานะ 219 ไบต์](2026-12-12-intro2-handoff.md)

## หลักฐานจากไบนารี

ตรวจ `WorldRal/GO/INTRO2.EXE` จากชุด WAV SHA-256 `e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c` ด้วย GNU objdump 2.47 และ REA 6.10.1 บน Ghidra 12.2 แมป LE object 1 ที่ฐาน `0x10000` ด้วย `le_image.py` และ `audit_le_procedures.py` แล้วเพิ่มซิมโบล i386 `intro2_scene_prepare` ที่ `.text+0x2eec6` และ `intro2_scene_frame` ที่ `.text+0x2f033` ได้ ELF SHA-256 `5c641353acaaa7c5e1ec1adaebb09684d7a79b49d1695154180cac2990ca681f`

รอบบันทึกผลครั้งแรกถูกขัดจังหวะและมีไฟล์ผลขนาด 0 ไบต์ รอบถัดไปใช้ `rea decompile ELF ram:0x3eec6 --provider ghidra --evidence_output FILE --detail summary --json` สำหรับทางเข้าและใช้ `ram:0x3f033` สำหรับลูปเฟรม ได้หลักฐาน `ev_a2f5806fb9be396ab7f774024e48eda4e747f41e7c03def0bf6dae4585b5deb8` และ `ev_40ca4f147d60c8f85196b67823d3488a9f9789fcd6c2fd1a09403b4388e9b738` ตามลำดับ Pseudocode จับแนวทางได้ ส่วนธง carry ของ stage handler และค่า `EAX` ที่ส่งเข้า lineup ตรวจจากคำสั่ง x86 และการทดสอบบน DOSBox [REA ทางเข้าฉาก](evidence/2026-12-12-intro2-lifecycle-closure/prepare.rea.json) · [REA ลูปเฟรม](evidence/2026-12-12-intro2-lifecycle-closure/frame.rea.json) · [assembly ต้นฉบับ](evidence/2026-12-12-intro2-lifecycle-closure/reference.asm)

| LE object offset | ทางเดินและการแก้ |
| --- | --- |
| `0x2eec6` | ล้าง VGA 64,000 ไบต์และส่งพาเลตเริ่มต้น รับสถานะ 219 ไบต์จาก `A000:FA00` ตั้ง back buffer และ TRACK12 เตรียมฉากหลัง นักขับ และถ้วยจากทรัพยากรเกมตามลำดับเดิม ล้างแผนที่อินพุต GrIP 12 ไบต์กับช่อง gameport 8 ช่อง แล้วตั้งหน้าแรก `0` แทน `b800000000` ด้วย JMP ไป C |
| `0x59f70` | ทางส่งจาก wrapper เสียงเปลี่ยนจาก JMP `e9be50fdff` ไปตัวตรวจ Escape ของ C หากพบ Escape ให้เขียนผล `1` ในสถานะที่ `+CBh` ล้าง VGA ตั้งพาเลตเริ่มต้น ส่งสถานะออก และตั้งธงจบ ถ้าเฟรมปกติให้เดินต่อที่ `0x2f07b` เพื่ออัปเดตเฟด ส่งภาพ รอจังหวะ และวาดฉากหลัง |
| `0x2f08f` และ `0x2f0a3` | เขียน `eb12` ทับ `833d` เพื่อข้ามตัวถูกดำเนินการที่มี LE fixup ไปยังช่วง CALL เดิม `e8abedffff` ซึ่งเปลี่ยนเป็น JMP ไปตัวจัดลำดับหน้าใน C จุดจับภาพ `0x2f080` อยู่ก่อนจุดเปลี่ยนนี้ |
| `0x2de53`, `0x2c711`, `0x2ee68`, `0x2ed61` | เรียกรูทีนของหน้าถ้วยและหน้านักขับผ่านตัวเชื่อมที่เก็บค่า carry เดิม ยืนยันถ้วยแล้วเปิดหน้านักขับโดยเตรียมตารางแอนิเมชันที่ `0x2bd85` ยืนยันนักขับแล้วรับค่า ID ใน EAX เรียก C สร้างกริดที่ทางเข้า `0x2ee68` และคืนบล็อกฉากผ่าน `0x2ed61` ทาง fallback รับ EAX ก่อนเรียกตัวจัดลำดับเหมือนการกระโดดเดิม |

รูทีนที่เรียกต่อจากบิลด์ C ได้แก่ตัวโหลดฉากหลัง `0x242e0` โหลดนักขับ `0x2bc04` โหลดถ้วย `0x2d174` และเตรียมตารางของแต่ละหน้า `0x2bd85` กับ `0x2d444` บันเดิลใช้ตัววาดและข้อมูลการนำเสนอจากเกม ส่วนตัวจัดลำดับใน C รับผลของแต่ละหน้าแล้วกำหนดทางออกให้ RALLY การติดตั้ง timer และการจัดการอุปกรณ์ยังอยู่ที่บริการ DOS ของโปรแกรม [C](../tools/decomp/src/dos/intro2_lifecycle.c) · [ตัวเชื่อมรีจิสเตอร์](../tools/decomp/src/dos/intro2_lifecycle_abi.S) · [สเปกแพตช์](../tools/decomp/tools/intro2_lifecycle_patch.py) · [ไบต์จากบิลด์ที่ตรวจ](evidence/2026-12-12-intro2-lifecycle-closure/patch.json)

## ตรวจซ้ำบน DOSBox

ใช้ DOSBox Staging 0.83.1, GCC i386 และ GNU Binutils แล้วบิลด์ด้วย `build_intro2.py` จาก EXE ที่เตรียมจาก ZIP ก่อนรันโพรบจากรากโปรเจกต์ ใช้ไดเรกทอรีผลใหม่ต่อการรัน

```sh
python3 -B tools/decomp/tools/check_intro2_lifecycle_dosbox.py \
  WorldRal/GO/INTRO2.EXE build/intro2-closure/final-suite/INTRO2.EXE \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox build/intro2-lifecycle-check
```

โพรบทำงานในสำเนาสองไฟล์หลัง PMODE/W เข้าสู่ protected mode ฝั่งเตรียมฉากใช้ stub แทนตัวโหลดทรัพยากรทั้งห้าจุดเพื่อบันทึกลำดับคำสั่ง เรียกทางเข้าฉากจริงเพื่อตรวจการล้างจอ สำเนาเส้นทางชุดเสียง ค่า track 12 การคืนค่าอินพุต และการนำเข้าสถานะ `A000:FA00` ครบ 219 ไบต์ ฝั่งลูปแทนผลของหน้าถ้วยและนักขับด้วยค่า carry และ ID ที่กำหนด แล้วตรวจทางรอและทางยืนยันของทั้งสองหน้า ทาง fallback และ Escape จากถ้วยกับนักขับรวม 7 ทาง ตัวตรวจเปรียบเทียบสถานะเกมกับพื้นที่ที่ส่งให้ผู้เรียก พร้อมตรวจขอบบัฟเฟอร์และการล้างจอในสองทาง Escape การกดคีย์และจับ VGA จากเมนูจริงอยู่ในชุดตรวจ handoff และ menu แยก [โพรบ C](../tools/decomp/tests/intro2_lifecycle_probe.c) · [โพรบ ASM](../tools/decomp/tests/intro2_lifecycle_probe.S) · [ชุดรันตรวจ](../tools/decomp/tools/check_intro2_lifecycle_dosbox.py)

บิลด์รวม `383f253434b408cc6647879d14f17352de74183ebbd148ea8c18e369acaafb21` ผ่านฉากเริ่มต้นและทั้ง 7 ทาง ข้อมูลของสอง EXE ตรงกันทุกไบต์รวม 3,333 ไบต์ ทั้งสองฝั่งคืน DOS status 0 [รายงานผล](evidence/2026-12-12-intro2-lifecycle-closure/dosbox.json)
