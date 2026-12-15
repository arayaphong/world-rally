# ตั้งค่าจับคู่ client บนโทรศัพท์

วันที่: 2 ธันวาคม 2026 (Asia/Bangkok)

## เป้าหมายและปัญหา

ผู้ใช้ต้องการเข้าถึงโปรเจกต์ `/home/arme/Projects/world-rally` จาก client บนโทรศัพท์ การจับคู่ของแอปเป็นการอนุญาตโทรศัพท์ให้เข้าถึงคอมพิวเตอร์ ไม่ได้สร้างสำเนาโปรเจกต์บนโทรศัพท์

CLI ที่แอปติดตั้งไว้ที่ `/usr/lib/chatgpt/resources/codex` รายงานเวอร์ชัน `0.171.0-alpha.13.2` คำสั่ง `remote-control start` และ `app-server daemon bootstrap --remote-control` ล้มเหลวด้วย `this CLI has no complete local package` หน้าตั้งค่า Connections ของแอปแสดงว่าไม่สามารถเปิด Remote Control ได้

## สิ่งที่ดำเนินการและวิธีทำซ้ำ

ติดตั้ง CLI แบบแพ็กเกจครบในโฟลเดอร์ผู้ใช้ ด้วยคำสั่ง:

```sh
npm install --prefix /home/arme/.local/share/codex-remote-control @openai/codex@0.173.0 --no-audit --no-fund
/home/arme/.local/share/codex-remote-control/node_modules/.bin/codex remote-control start --json
/home/arme/.local/share/codex-remote-control/node_modules/.bin/codex remote-control pair --json
```

คำสั่ง start ติดตั้ง daemon ที่ `/home/arme/.codex/packages/app-server-daemon` การเริ่มครั้งแรกยังรายงาน connection errored แต่คำสั่ง pair สร้างรหัสชั่วคราวสำเร็จ ไม่เก็บรหัสหรือ QR ไว้ในบันทึกนี้

จากนั้นเปิด Settings ด้วย Ctrl+, เลือก Connections → ควบคุมพีซีเครื่องนี้ → เพิ่ม → เริ่มต้นใช้งาน → อนุญาต หลังติดตั้งแพ็กเกจแล้ว ขั้นตอนนี้สำเร็จและแสดง QR สำหรับโทรศัพท์

ก่อนหน้านั้นทดลอง `codex remote-control --no-daemon --json` ซึ่งเชื่อมต่อได้ แต่ `remote-control pair` ไม่พบ control socket จึงหยุด process ทดลองก่อนเริ่ม daemon แบบแพ็กเกจครบ

## ผลที่ตรวจได้และข้อจำกัด

- npm ติดตั้งสำเร็จ และคำสั่ง pair คืนรหัสจับคู่พร้อมเวลาหมดอายุ
- หน้าตั้งค่าแอปแสดง QR สำหรับให้โทรศัพท์สแกน และเปิดสวิตช์ Remote Control แล้ว
- ณ เวลาบันทึก ยังไม่ได้รับการยืนยันว่าผู้ใช้สแกนและอนุมัติบนโทรศัพท์สำเร็จ
- หากต้องจับคู่ใหม่ ให้สร้าง QR ใหม่จากหน้าตั้งค่า ไม่ใช้รหัสเก่า

การเปลี่ยนแปลงนี้เป็นการตั้งค่า Codex บนเครื่องผู้ใช้
