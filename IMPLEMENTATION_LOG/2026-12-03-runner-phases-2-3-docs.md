# ความรู้จากเฟส 2 และ 3 ในเอกสารเกมตัวแพตช์

เลือกผลจากการรันที่อธิบายพฤติกรรมของ EXE เกม แล้วเติมในสารบัญสถาปัตยกรรมเดิม หน้า `IMPLEMENTATION_LOG/docs/evidence.md` เก็บพิกัดพร้อมวิธีทดสอบซ้ำ ส่วนรายละเอียดการต่อภาพและเสียงกับเครื่องโฮสต์อยู่ในบันทึกตัวรัน

| หัวข้อ | สิ่งที่เติม | ที่มาของผลในเอกสาร |
| --- | --- | --- |
| [ฉากเปิดและเมนู](IMPLEMENTATION_LOG/docs/scenes/README.md#opening) | การเฟดที่พาเลต VGA พิกเซลของ SPLIT เฟรมและทาง DMA ของ BIGI และลูปเมนูของ START | [ผลจากฉากเปิด](IMPLEMENTATION_LOG/docs/evidence.md#opening-runtime) |
| [ฉากก่อนแข่งและหน้าคะแนน](IMPLEMENTATION_LOG/docs/scenes/README.md#race-entry) | ลำดับเมนูถึง HISCORE และกลับ หน้าถ้วย นักขับ ชื่อ และบล็อกที่ INTRO2 ส่งผ่าน BOINK ไปยัง ROAD | [หน้าคะแนน](IMPLEMENTATION_LOG/docs/evidence.md#opening-runtime) · [ก่อนแข่ง](IMPLEMENTATION_LOG/docs/evidence.md#prerace-runtime) |
| [วงจรสนาม](IMPLEMENTATION_LOG/docs/scenes/road/README.md) และ [การจำลองรถ](IMPLEMENTATION_LOG/docs/scenes/road/simulation.md) | รหัส Scotland ตัวนับออกตัว และหลักฐานจากระเบียนรถหลังเร่ง เลี้ยว และปล่อยปุ่ม | [จุดออกตัวและระเบียนรถ](IMPLEMENTATION_LOG/docs/evidence.md#road) |
| [เสียง](IMPLEMENTATION_LOG/docs/subsystems/sound.md) | IRQ7 การสลับครึ่งบัฟเฟอร์ DMA ของ ROAD และผลแยกเพลงกับ Engine | [ผลจาก PCM](IMPLEMENTATION_LOG/docs/evidence.md#sound) |

บันทึกการรันต้นทางอยู่ใน workspace ภายใต้ `IMPLEMENTATION_LOG/2026-12-03-runner-phase-2-*.md` และ `IMPLEMENTATION_LOG/2026-12-03-runner-phase-3*.md`

การทบทวนยังรักษาขอบเขตหลักฐานเดิม ทางจบการแข่งขันอ้างจากไบนารี ส่วนค่าการ์ดเสียงอ้างเฉพาะชุดตั้งค่าที่ใช้รันทดสอบ ตรวจจำนวน IRQ ขนาดบล็อก ค่าระเบียนรถ และผลตรวจ waveform จาก trace และรายงานที่บันทึกไว้ในรอบ 3.10 และ 3.12

ตรวจซ้ำโครงสร้างและลิงก์ด้วย `python3 scripts/verify_re_knowledge_docs.py --phase 4` ผ่าน 9 หน้าและ 83 ลิงก์ภายใน พร้อม `git diff --check` [แผ่น diff ของเอกสาร](2026-12-03-runner-phases-2-3-docs.patch)
