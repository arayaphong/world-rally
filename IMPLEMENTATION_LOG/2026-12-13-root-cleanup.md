# จัดระเบียบราก checkout

13 ธันวาคม 2026 · `detach-dos` · ฐาน `664d2d72`

รายการที่มองเห็นในราก checkout ลดจาก 23 เหลือ 13 รายการ ย้าย `WorldRal/`, `wrf/`, runtime อ้างอิงของ DOSBox, ZIP ต้นทาง และไฟล์ทางลัดเข้า `game/` ด้วยการย้ายในระบบไฟล์เดิม ยืนยัน inode ของแต่ละรายการหลังย้าย เซฟและไฟล์ตั้งค่าเกมอยู่ใน `game/WorldRal/` ทางลัดเดสก์ท็อปใช้ `run.sh` และไอคอนจากพาธใหม่ อัปเดตสำเนาทางลัดที่ติดตั้งไว้เมื่อพบว่าตรงกับต้นฉบับใน checkout

ย้ายหลักฐานเดิมจาก `logs/` เข้า `IMPLEMENTATION_LOG/logs/` และย้ายบันทึกส่งต่องานเข้า `IMPLEMENTATION_LOG/handoff.md` ตัวติดตั้งและไฟล์ตั้งค่า DOSBox อยู่ใต้ `tools/prepare-world-rally/` กับ `tools/dosbox/` ตามลำดับ ลบโฟลเดอร์ `modules/` ที่ว่างและ Python bytecode ที่สร้างซ้ำได้ 95 ไฟล์

## ทางเปิดและพาธที่ใช้บิลด์

- `./build/native-game/rally` เปิดชุด native โดยตรง
- `./run.sh` เปิด emulator ใช้ `game/WorldRal/RALLY.EXE` และ `build/rally` ใน checkout หรือใช้ `WorldRal/RALLY.EXE` และ `runtime/rally` เมื่ออยู่ในชุดติดตั้งแบบพกพา ยุบ `play-world-rally.sh` เข้า `run.sh` และปรับรายการไฟล์ launcher ใน zipapp
- `bash scripts/build_prepare_bundle.sh` อ่าน ZIP จาก `game/` และสร้าง `tools/prepare-world-rally/prepare-world-rally.pyz` ตัวติดตั้งแบบพกพายังค้นหา ZIP ที่อยู่ข้างสำเนา zipapp ที่ใช้รัน

ปรับพาธในตัวตรวจชุดติดตั้ง ตัวสกัดและตรวจเสียง เครื่องมือทดสอบ DOSBox และสคริปต์ decomp ที่คัดลอก zipapp ตัวตรวจ WAV ของ DOSBox เรียกไบนารี DOSBox โดยตรงด้วย config สำเนาส่วนตัว

## ตรวจซ้ำ

จากราก checkout ใช้ Python พร้อม Pillow และ NumPy สำหรับงาน native และ X11/XWayland สำหรับตรวจหน้าต่าง

```sh
out=$(mktemp -d)
./run.sh --version
./run.sh --step 1.2
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-runner-split/check_emulator.py \
    "$PWD/game" build/rally "$out/emulator" --launcher "$PWD/run.sh"
python3 -B scripts/verify_source_layout.py build/native-game "$out/both-builds"
```

คำสั่ง emulator ใน checkout ต้องอ่าน `ROOTS.DIR` 22 ไบต์ เปิดหน้า START และปิดหน้าต่างด้วยรหัส 0 ตัวตรวจบิลด์รวมจะติดตั้งชุด emulator ในโฟลเดอร์ชั่วคราวและทดสอบเส้นทาง native จนขับที่ Scotland และ Quit

## ผล

- `run.sh` ใน checkout เปิดเมนู START จาก `game/` บน XWayland และปิดด้วยรหัส 0 จับเฟรม 320×200 ก่อนปิด [เมนู START](evidence/2026-12-13-root-cleanup/emulator-menu.png)
- zipapp ที่บิลด์ใหม่ติดตั้งได้ ตรวจ `run.sh --step 1.2` ของชุดพกพาจาก working directory `/tmp` แล้วอ่าน `ROOTS.DIR` ได้ 22 ไบต์ ไบนารี emulator ใน zipapp ตรงกับ `build/rally` ทุกไบต์
- Native ผ่าน High Scores และขับที่ Scotland แล้วกด Quit กลับเมนูและออกจากเกม จับเฟรม 320×200 ขณะขับ [ภาพขณะขับ](evidence/2026-12-13-root-cleanup/native-driving.png)
- การรันอ้างอิงใน DOSBox แบบ offscreen ที่ใช้ข้อมูลจากพาธใหม่เปิด ROAD, แผนที่ Scotland, คลังเสียงเครื่องยนต์ และเพลงสนาม จากนั้นจับ PCM ต่ออีกหนึ่งวินาที [รายงานและแฮช](evidence/2026-12-13-root-cleanup/report.json)
