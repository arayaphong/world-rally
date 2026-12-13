# ตัวเรียกเกมสองชุดที่รากโปรเจกต์

13 ธันวาคม 2026 · `detach-dos`

ย้าย `scripts/run_native.py` เป็น `run_native.py` และย้าย `game/dosbox/run.sh` เป็น `run_dosbox.sh` ตัวเรียกคำนวณพาธจากตำแหน่งไฟล์ที่รากโปรเจกต์ ชุดติดตั้ง native และเซฟอยู่ใน `build/native-game/` ส่วน DOSBox สร้างและใช้ชุดที่แตกไว้ใน `game/dosbox/WorldRal/` อัปเดตคำสั่งใน README และทางลัดเดสก์ท็อปให้ตรงกับพาธใหม่

เรียก `./run_native.py` เพื่อเตรียมข้อมูลจาก ZIP บิลด์ และเปิด native หรือเรียก `./run_dosbox.sh` เพื่อใช้ DOSBox Staging ทดสอบเรียกทั้งสองด้วยพาธเต็มจาก `/tmp` แล้วเปิดถึงเมนู START และปิดได้ด้วยสถานะ 0 ตรวจ SHA-256 ของไฟล์ตั้งค่าและคะแนน native ว่าตรงก่อนและหลังบิลด์ ตรวจ inode ขนาด และเวลาแก้ไขของอิมเมจ DOSBox เพื่อยืนยันการใช้ชุดเดิม ทดสอบอีกชุดจากโฟลเดอร์ว่างและเปิดตัวเรียกซ้ำได้หลังนำลิงก์ ZIP ของชุดทดลองออก

[ผลทดสอบ](evidence/2026-12-13-root-launchers/report.json) · [เมนู native จากหน้าต่าง XWayland ที่ 320×200](evidence/2026-12-13-root-launchers/native-menu.png) · [เมนู DOSBox จากวิดีโอ VGA ที่ 320×200](evidence/2026-12-13-root-launchers/dosbox-menu.png)
