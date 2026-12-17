# เปิด Scotland โดยตรงหลังมีรายงานจอดำ

จากหน้าต่าง RALLY ที่ผู้ใช้รายงานว่าดำ จับภาพ X11 ภายหลังได้เมนู START ที่ 320×200 มี 33 สี จึงยังระบุเวลาหรือสาเหตุที่ดำจากภาพนี้ไม่ได้ รอบนั้นจบด้วยสถานะ 0 เมื่อ RALLY ขอ ROLLING.EXE ที่ stage 13 ตามทางออกของ runner ใน main.cpp [ภาพเมนู](evidence/2026-12-13-scotland-direct/menu.png) · [ระบบหน้าต่างที่ใช้](2026-12-12-detach-window-thread.md)

ผู้ใช้ขอเข้าสนามทันที ใช้ตัวเปิด Scotland ที่มีอยู่บิลด์กับ runner/frontend.cpp และ runner/protected_mode.cpp ปัจจุบันจากรากโปรเจกต์

```bash
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed/profile_rows.py --play build/detach-window-thread.3HRWas/final/game/WorldRal/ROAD.EXE build/black-screen-check/direct
```

ตัวเปิดอ่านสถานะ BOINK 219 ไบต์ไว้ที่ A000:FA00 แล้วใช้ DOS EXEC เปิด ROAD.EXE ในโหมด interactive ผลที่ตรวจได้คือโหลด LEVEL00 และ TRACK05 เข้าจุดพร้อมขับที่ LE object offset 0x22af0 แล้วจับเฟรมจริงด้วย RunnerWindow.save_frame ได้ภาพรถที่จุด START 320×200 มี 114 สี การทดสอบนี้ปล่อยคีย์ให้ผู้ใช้ควบคุม SHA-256 ของตัวเปิดคือ 5dd6d8805bb40a9c34b0211dc2647cfd05778e992a704e09906556ad5ded07ff ของ ROAD.EXE คือ 3944f6fdcbd8cd46d61cd93e9a4113f40f8ab273e4142be0fae4dd5da4c977c7 และของสถานะ BOINK คือ 1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a [เฟรมจุดออกตัว](evidence/2026-12-13-scotland-direct/scotland.png) · [บันทึกการโหลด](evidence/2026-12-13-scotland-direct/ready.log) · [ซอร์สตัวเปิด](evidence/2026-12-12-road-driving-speed/scotland_parent.cpp)

## FPS ขณะขับหลังเปิด Scotland โดยตรง

รอบที่ผู้ใช้ขับเองไม่ได้เปิดตัวนับ จึงวัดซ้ำบนตัวเปิดและเกมแฮชเดียวกับด้านบน สคริปต์เปิด `WRF_ROAD_STATS=1` อัตโนมัติ ขับผ่านหน้าต่าง X11 ด้วยปุ่มเร่ง เลี้ยวขวา และปล่อยคันเร่ง ใช้ Python 3 ที่มี NumPy รันจากรากโปรเจกต์โดยให้พาธเอาต์พุตเป็นไดเรกทอรีใหม่

```bash
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed/verify_drive.py --direct build/black-screen-check/direct/scotland-parent build/detach-window-thread.3HRWas/final/game build/black-screen-check/fps-run
```

เริ่มจับเวลาหลังรถพร้อมออกตัวที่ ROAD LE offset 0x22af0 นับการเรียกส่งเฟรมที่ 0x64683 และใช้รายงานสะสมตัวอย่างสุดท้าย ได้ 724 ครั้งในเวลาจริง 41.032 วินาที เฉลี่ย 17.64 FPS เวลาเกมเดิน 41.038 วินาที การแสดงผลจริงของแต่ละเฟรมบนจอมอนิเตอร์ไม่ได้อยู่ในตัวนับ รอบนี้ยืนยันรับปุ่มครบ ตรวจพบ TRACK05 และเสียงเครื่องยนต์ และ ALSA รายงาน underrun และ dropped เป็นศูนย์ เกณฑ์ 30 FPS ยังไม่ผ่าน [ผลวัด](evidence/2026-12-13-scotland-direct/direct-fps.json) · [ตัวนับรายวินาที](evidence/2026-12-13-scotland-direct/direct-fps.trace) · [ภาพตอนเร่ง](evidence/2026-12-13-scotland-direct/direct-fps-accelerating.png)

เมื่อนำผลต่างของ `road_frames` หารด้วยผลต่าง `wall_ms` ที่แปลงเป็นวินาทีระหว่างตัวอย่างติดกัน โดยเริ่มที่ (0, 0) ตอนพร้อมออกตัว พบค่าต่ำสุด 13.96 ค่ามัธยฐาน 17.51 และค่าสูงสุด 22.00 FPS ในช่วงเวลาประมาณหนึ่งวินาที ช่วงสูงสุดอยู่ระหว่างวินาที 29.032 กับ 30.032 ผลนี้ระบุช่วงที่วัดได้ในรอบนี้ ส่วนเพดานของ runner ยังต้องทดลองเพิ่มเติม [ตัวนับรายวินาที](evidence/2026-12-13-scotland-direct/direct-fps.trace)
