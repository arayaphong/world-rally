# ตรวจรับปิดข้อ 1.3.10 · HISCORE.EXE

11 ธันวาคม 2026 · `HISCORE.EXE`, High Scores, DOSBox, keyboard, GrIP · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอด-บิลด์-และตรวจรับทีละ-exe) · [ตัวทดสอบ GrIP](2026-12-11-hiscore-grip-c.md)

ขอบเขตตรวจรับคือคีย์บอร์ดและ Sound Blaster Pro 2 จากชุดเกม WAV รวม GrIP โดยใช้ `GRIP.GLL` จำลองใน DOSBox แยกจากทาง joystick พอร์ต `201h` และอุปกรณ์ GrIP ของผู้ผลิตซึ่งอยู่นอกขอบเขตที่ตกลงกัน ไฟล์ `SETUP.CFG` อ้างอิงมีไบต์ `+0x13/+0x14 = 00 00` ตัวทดสอบ GrIP ผ่าน IRQ0 ตั้งเป็น `01 00`

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` อ้างอิงจากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| ผลบิลด์ตรวจรับ ตรงกับไบนารีข้อ 1.3.10.8 | `f324b2cebcadd1a47bd5b8a132d5100cf2d3edaf576a520b784e35d6ae0d35bc` |

## บัญชีจุดเข้าและทางเรียก

ใช้ REA 6.10.1 และ Ghidra 12.2 กับ ELF อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` ที่พิกัดบวก `0x10000` จาก LE object 1 และ ELF บิลด์ C SHA-256 `80588de903302e09b457aefdea41b4120681ad87e21b670bad5f355428df1e3d` ที่ใช้พิกัด LE โดยตรง [หลักฐาน REA ทั้งสองบิลด์](evidence/2026-12-11-hiscore-closure/closure.rea.json.gz)

| กลุ่มที่สอบทาน | พิกัด LE อ้างอิงและข้อสรุป | REA Evidence ID |
| --- | --- | --- |
| พาเลตและไฟล์คะแนน | `0x23b81` ตั้งค่าเฟด ย้ายเข้า `hiscore_palette_start` และ `0x24535` สร้างไฟล์คะแนนเริ่มต้น ย้ายเข้า `hiscore_load_scores` | `ev_19e2dc25a0b11a765d982a60d0cfc19e308c7fc6396c3d9a2ca0e652a0f3f377` |
| การซ้อนตารางและเลื่อนหน้า | `0x4594c` ย้ายเข้า `hiscore_overlay` และ `0x459d7` ย้ายเงื่อนไขพัก เลื่อนทีละสี่แถว และจบตารางเข้า `hiscore_update` | `ev_19e2dc25a0b11a765d982a60d0cfc19e308c7fc6396c3d9a2ca0e652a0f3f377` |
| ฉากหลัง | `0x45c42` ขยับและวนตัวชี้สี่ตัวใน `shift_wave` ส่วน `0x45ca7/0x45ce2/0x45d0f` ย้ายการสร้างลาย 384×64 และการคัดแถวสู่บัฟเฟอร์ 320×200 เข้า `hiscore_background` | `ev_19e2dc25a0b11a765d982a60d0cfc19e308c7fc6396c3d9a2ca0e652a0f3f377` |
| Joystick พอร์ตเกม | `0x213d5/0x21587/0x21615/0x2178b` เป็นการแมปปุ่ม อ่านพอร์ต วัดเทียบและเริ่มรอบวัด ตามลำดับ เพิ่มสถานะนอกขอบเขตให้เฟส IRQ0 ที่ `0x2183a/0x2188e/0x218e2/0x21975` จากตารางที่ `0x213ad` ด้วย | `ev_d9b954394e09d1d585d347c688dd4e9e8c88dbc7b8de10ed74ed4a9166160b4b` |
| ตำแหน่ง `0x21caf` | เป็นข้อมูล far pointer `m16:32` ที่ตัวเชื่อม GrIP ใส่ offset และ selector ขณะรัน คำสั่งที่ `0x21c11` และ `0x21c4b` อ่านตัวชี้นี้ การเรียกจาก C ผ่าน `hiscore_grip_call` | `ev_d9b954394e09d1d585d347c688dd4e9e8c88dbc7b8de10ed74ed4a9166160b4b` |
| ตัวแทนในบิลด์ C | REA เทียบตัวจัดลำดับฉาก การตั้งพาเลต การอ่านคะแนน การซ้อนภาพ การเลื่อนหน้าและการวาดพื้นหลังกับซอร์ส C | `ev_b965498504341fe9837c698c4302dfc6771e409fe53fa4ae7fbe71cdd6359880` |

ตัวตรวจนับครบ **118 รายการ** จากบัญชีเดิม 107 รายการและช่วงที่เพิ่ม 11 รายการ จัดให้ 8 รูทีนเดิมที่ยังเปิดเป็นงานที่มีตัวแทนใน C, 4 รูทีนเป็นทาง joystick และ 1 รายการเป็นช่องเก็บ far pointer บัญชีใหม่มีทาง joystick รวม 8 รายการเมื่อนับ 4 เฟสของตาราง IRQ0 จุดเรียกทางอ้อมที่รวบรวมได้ 79 จุดมีคำอธิบายครบ รวมการเรียกผ่านตัวชี้ GrIP การข้ามไปเวกเตอร์ BIOS และตารางทางเลือก IRQ0 [บัญชีรูทีน](evidence/2026-12-11-hiscore-closure/procedures.csv) · [บัญชีทางอ้อม](evidence/2026-12-11-hiscore-closure/indirect.csv) · [ผลตรวจอัตโนมัติ](evidence/2026-12-11-hiscore-closure/coverage.json)

การตรวจ `--require-closed` ยืนยัน hash ของอินพุตและบิลด์ ไบต์ของแพตช์ LE fixup จำนวน 1,327 ตำแหน่ง และชุดปลายทาง direct CALL/JMP จาก payload กลับเข้าส่วนอ้างอิง มี 8 จุดเข้า LE รวมทางคาลิเบรต joystick ที่ถูกกั้นด้วยธง `0x21361` และ 4 จุดเข้าของ WAV ที่ฝังอยู่แล้ว ตัวโหลด PMODE/W และทางเข้า LE ที่ `0x348` และ `0x22b79` ทำหน้าที่เตรียมสภาพแวดล้อมก่อนเข้าทาง C ภายในฉาก บัญชีบันทึกตัวเชื่อม GrIP, IRQ0, IRQ1 และรอ retrace แยกจากรูทีน DOS เดิมที่ถูกข้าม ช่อง `unchanged_direct_call_sites` เป็นตำแหน่งไบต์เดิมจากตัวเรียกเก่าที่เก็บอยู่ในไบนารี ส่วน `candidate_payload_sites` มาจากคำสั่งใน payload ที่ลิงก์จริง [ซอร์สตัวตรวจ](../tools/decomp/tools/audit_hiscore_coverage.py) · [assembly ของทางเข้าและจุดกั้น](evidence/2026-12-11-hiscore-closure/closure-boundaries.asm)

## ทำซ้ำและตรวจรับ

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากโครงการที่มีชุดเกม WAV ใน `WorldRal/` และ `wrf/` ระบุไดเรกทอรีผลลัพธ์ใหม่ [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```sh
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/closure-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

สคริปต์บิลด์สองครั้งได้ไบนารีตรงกันทุกไบต์ ผ่านการตรวจเริ่มรันไทม์ 28 กรณีและทาง GrIP จำลองผ่าน IRQ0 ที่ตรวจแยก ชุด `menu-release` ใช้โพรบให้ RALLY เริ่มที่ขั้น START แล้วเลือก High Scores จากเมนูจริงด้วย HISCORE รุ่นใช้งาน ทั้งสองบิลด์คืน DOS 0 และเปิด START อีกครั้ง เฟรม VGA และค่า DAC ตรงกัน 70 จุด รวมกรณีคะแนนผิดรูปแบบ 6 กรณี ผลอื่นยืนยันการเลื่อนหน้าด้วยคีย์ลูกศร การอ่านและสร้างตาราง การจัดการทรัพยากรผิดปกติ การคืนสถานะ 219 ไบต์ จังหวะ retrace ทางสำรอง IRQ0 และจังหวะของเสียง PCM สเตอริโอ แต่ละชุดเก็บ `report.json` ในไดเรกทอรีกรณี ภาพที่แนบมาจาก VGA framebuffer 320×200 ตอนโพรบพบ Escape ก่อนเฟดออก [ผลตรวจรอบปิดงาน](evidence/2026-12-11-hiscore-closure/verification.json) · [รายงาน DOSBox ทั้ง 18 ชุด](evidence/2026-12-11-hiscore-closure/dosbox-reports.tar.gz) · [ภาพก่อนเฟดกลับ START](evidence/2026-12-11-hiscore-closure/before-escape-fade.png)

รอบแรกของตัวตรวจ static พบจุดเรียก WAV ที่ฝังอยู่ 4 จุดนอกบัญชีที่ระบุไว้ จึงเพิ่มเข้าชุดตรวจปลายทาง การทดลองเมนูผ่านฉากเปิดครั้งแรกทั้งสองบิลด์เปิด START ที่ประมาณ 17.5 วินาที ชุดคีย์ไปไม่ถึง High Scores รอบที่เพิ่มช่วงรอก่อนเลือกเมนูอีก 4 วินาที START เปิดที่ประมาณ 12 วินาทีและหมดเวลาเข้าสู่ stage 13 จึงเพิ่มกรณี `menu-release` ที่กำหนดจุดเริ่มของโพรบชัดเจน ผลรันผ่านฉากเปิดของ HISCORE hash เดียวกันบันทึกไว้ในข้อ 1.3.10.8 รอบตรวจรับหยุดกลางชุดคะแนนผิดรูปแบบด้วยรหัสโปรเซส 143 จึงรันต่อจาก `invalid-country` โดยใช้ผลบิลด์เดิม [หลักฐานรอบทดลอง](evidence/2026-12-11-hiscore-closure/attempts.json) · [ผลเต็มจากฉากเปิด](evidence/2026-12-11-hiscore-grip/release-report.json)
