# ตัวเรียก DOSBox จาก ZIP เกมต้นทาง

13 ธันวาคม 2026 · `detach-dos` · DOSBox Staging 0.83.1 (`8888e`)

จากราก checkout เรียก `./game/dosbox/run.sh` สคริปต์ใช้ ZIP ต้นทางจาก `game/` และ DOSBox Staging จาก `game/runtime/` ใช้ `DOSBOX_BIN` เพื่อระบุพาธไบนารี Staging อื่นได้ ต้องมี Python 3 สำหรับเตรียมไฟล์

การเปิดครั้งแรกแตกชุดเกม DOS ลงไดเรกทอรีชั่วคราวข้างสคริปต์ ตรวจไฟล์เริ่มเกมและอิมเมจแผ่น แล้วเผยแพร่เป็น `game/dosbox/WorldRal/` ด้วยการย้ายพาธในระบบไฟล์เดียวกัน ใช้ lock ระหว่างเตรียมข้อมูลเพื่อให้ตัวเรียกพร้อมกันใช้ชุดเดียวกัน `WRF.cue` คัดลอกเนื้อหาจาก `WRF.DAT` ด้วยการเขียนไฟล์ชั่วคราวก่อนย้ายเข้าที่ ชื่อ `WRF.GOG` ใน CUE ใช้ตามต้นฉบับ

สคริปต์ตั้ง working directory เป็น `game/dosbox/WorldRal/` เมานต์โฟลเดอร์นั้นเป็น `C:` และ `WRF.cue` เป็น CD-ROM ที่ `D:` ตามพาธใน `ROOTS.DIR` ของ ZIP แล้วเปิด `RALLY.EXE` โดยตรง การเปิดครั้งต่อไปใช้ไฟล์ที่แตกไว้และเกมจะอ่านเขียนเซฟในชุดนี้เอง [ผลทดสอบการเมานต์ ZIP และ CUE](2026-12-13-dosbox-retail-zip.md)

## ผลตรวจ

- เรียกสคริปต์จาก working directory `/tmp` แล้วแตกไฟล์จริง DOSBox รายงานว่าติดตั้ง MSCDEX เปิด `START/START.EXE` และปิดหน้าต่างได้ด้วยรหัส 0 จับภาพเมนูจากวิดีโอ VGA 320×200 ของ DOSBox ที่เฟรม 1010 [ภาพเมนู](evidence/2026-12-13-dosbox-launcher/menu.png) · [บันทึกจาก DOSBox](evidence/2026-12-13-dosbox-launcher/dosbox.log)
- ตรวจในโฟลเดอร์ชั่วคราวอีกชุดด้วย `run.sh --version` ครั้งแรกแตกไฟล์ ครั้งที่สองเปิดตัวเรียกได้หลังนำลิงก์ ZIP ของชุดทดสอบออก inode เวลาแก้ไข และขนาดของ `RALLY.EXE`, `ROOTS.DIR`, `WRF.GOG`, `WRF.DAT` และ `WRF.cue` ตรงกับรอบแรก [ผลตรวจการใช้ชุดเดิม](evidence/2026-12-13-dosbox-launcher/cache.json)

ชุดเกมที่แตกถูกละเว้นโดยกฎ `/game/` ใน Git ส่วนที่คอมมิตสำหรับงานนี้คือ `game/dosbox/run.sh`
