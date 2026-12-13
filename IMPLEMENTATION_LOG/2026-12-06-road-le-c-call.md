# ROAD.EXE · ทดลองเรียกฟังก์ชัน C จากไบนารี LE

การศึกษาฟังก์ชันเริ่มจากพิกัด LE, assembly, pseudocode และข้อมูลที่ผู้เรียกส่งให้ การเปลี่ยนปลายทาง `CALL` ใช้เป็นการทดลองเมื่อต้องตรวจโค้ด C ที่คอมไพล์แล้วกับผู้เรียกจริงใน DOSBox [ดัชนีฟังก์ชัน LE](2026-12-06-road-le-functions.md)

ตัวอย่างใช้รูทีนตรวจโหมด VGA ที่ file offset `0xE13A` หรือ LE object 1 offset `0x33A` ซึ่งถูกเรียกจาก `0x306F0` โค้ดเดิมอ่านโหมดด้วย BIOS `INT 10h AH=0Fh` และส่งผลผ่าน carry flag ตัวต่อ ABI ใช้บริการ BIOS เดียวกัน ส่งหมายเลขโหมดให้ฟังก์ชัน C แล้วใช้ค่าคืนของ C ตั้ง carry ตามที่ผู้เรียก DOS รออ่าน ตัวต่อรักษา EAX ข้ามการเรียก [assembly เดิม](evidence/2026-12-06-road-le-c-call/original-vga.asm) · [โค้ด C](../tools/decomp/src/dos/vga_mode_check.c) · [ตัวต่อ ABI](../tools/decomp/tests/road_vga_call_probe.S)

สคริปต์เพิ่มโค้ด 46 ไบต์ลงท้ายเพจสุดท้ายของ LE object 1 แก้ขนาดเพจสุดท้ายและขนาดออบเจ็กต์ให้ตรงกับไบต์ที่เพิ่ม แล้วเปลี่ยน displacement ของ `CALL` ที่ `0x306F0` ทุกพิกัดเป็นของ EXE แบบ LE ตาราง fixup ผ่านการตรวจจากตัวอ่านหลังเติมโค้ด รอบเทียบแพตช์เพิ่มจุดอ่าน carry ที่ `0x306FF` หลังการเรียกฟังก์ชันเพื่อส่งรหัส DOS กลับให้โพรบ [ไบต์และแฮชผลบิลด์](evidence/2026-12-06-road-le-c-call/c-call.json) · [assembly ของโค้ดที่เพิ่ม](evidence/2026-12-06-road-le-c-call/payload13.asm)

| กรณี | DOS คืนจากรูทีนเดิม | DOS คืนจากโค้ด C |
| --- | ---: | ---: |
| VGA Mode 13h | 96 | 96 |
| VGA Mode 12h | 97 | 97 |

เมื่อบิลด์ C รอบควบคุมให้คาดหวัง Mode 12h แล้วป้อน Mode 13h ได้ DOS `97` ยืนยันว่าการเปลี่ยนผลใน C ส่งถึงผู้เรียกจริง ผลชุดนี้วัดที่จุดคืนจากรูทีนตรวจโหมด ตัวอย่าง `ROAD-C.EXE` แยกอีกไฟล์ใช้เฉพาะแพตช์เปลี่ยนปลายทางเรียก [ผลทดสอบทั้งห้ากรณี](evidence/2026-12-06-road-le-c-call/c-call.json)

## ทำซ้ำ

ใช้ชุดเกม WAV ที่เตรียมไว้, GCC, GNU Binutils, Python และ DOSBox โพรบใช้บล็อก Scotland 219 ไบต์จากการเก็บในรอบก่อน ระบุชื่อผลลัพธ์ใหม่

```sh
mkdir -p build/road/phase-1-3-9/le-inspect
python3 -B tools/decomp/tools/check_road_le_c_call.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json \
  build/road/phase-1-3-9/le-inspect/c-call-vga-recheck
```
