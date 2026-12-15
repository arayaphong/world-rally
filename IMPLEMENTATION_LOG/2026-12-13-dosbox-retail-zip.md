# ทดลองเมานต์ ZIP เกมต้นทางใน DOSBox Staging

13 ธันวาคม 2026 · DOSBox Staging 0.83.1 (`8888e`) ใน `game/runtime/` · ZIP เกม SHA-256 `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374`

ใช้ DOSBox แบบ offscreen ด้วย `--noprimaryconf --nolocalconf` เมานต์โฟลเดอร์ทดสอบเป็นไดรฟ์ `T:` แล้ว redirect เอาต์พุตของคำสั่ง DOS ไปยังไฟล์บนไดรฟ์นั้น

| การทดลอง | ผลที่อ่านได้ |
|---|---|
| `MOUNT C "<ZIP>"` | DOSBox รายงาน `Can't create drive from file.` |
| `MOUNT D "<ZIP>" -t cdrom` | DOSBox รายงาน `Could not load image file` และ `MSCDEX: Failure` |
| `MOUNT` หลังสองคำสั่งแรก | รายการไดรฟ์มี `T:`, `Y:` และ `Z:` |
| `MOUNT C "<โฟลเดอร์ชั่วคราว>"` | เมานต์ไดเรกทอรีที่แตก `WorldRal/RALLY.EXE` เป็นไดรฟ์ C สำเร็จ |
| `MOUNT D "<โฟลเดอร์ชั่วคราว>/WorldRal/WRF.cue" -t cdrom` | DOSBox ติดตั้ง MSCDEX และเมานต์เป็น D สำเร็จ `DIR D:\` แสดงชื่อแผ่น `WRF` และรายการไฟล์ |

รอบที่ทดสอบไดรฟ์ D แตก `WorldRal/WRF.GOG` และ `WorldRal/WRF.DAT` จาก ZIP ในไดเรกทอรีชั่วคราว คัดลอกเนื้อหา `WRF.DAT` เป็น `WRF.cue` โดยคงบรรทัด `FILE "WRF.GOG" BINARY` การทดลองตรวจผลการเมานต์และอ่านรายการไฟล์ [คู่มือ Storage ของ DOSBox Staging 0.83](https://www.dosbox-staging.org/0.83/manual/using-dosbox-staging/storage/)
