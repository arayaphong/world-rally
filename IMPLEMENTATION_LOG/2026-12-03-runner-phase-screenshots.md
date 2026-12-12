# ภาพประกอบผลหลังจบเฟสของตัวรัน

3 ธันวาคม 2026 · คำค้น เฟส 3A, 3B, 3C, VGA Mode 13h, X11 drawable, ภาพขนาดจริง

เพิ่มข้อกำหนดใน `AGENTS.md` ให้แนบภาพของจุดตรวจเมื่อสรุปแต่ละเฟส ใช้เฟรมขนาดจริงจาก framebuffer หรือพื้นที่วาดของหน้าต่างเกม เมื่อเฟสจบด้วยการส่งต่อ EXE ใช้เฟรมที่แสดงผลก่อนเปลี่ยนฉาก

| ไฟล์ภาพ | จุดที่เก็บ |
| --- | --- |
| `world-rally-menu-320x200.png` | 3A เมนูหลักหลัง `x11_menu_presented=1` [บันทึกขนาดหน้าต่าง](2026-12-03-runner-native-frame-size.md) |
| [ภาพ START จากโมดูล native](evidence/2026-12-13-native-opening/opening.png) | โหลด RAW ผ่าน launcher ของข้อ 2.2 หลังย้ายชุดติดตั้ง ก่อนกด Esc [ผลและวิธีตรวจ](2026-12-13-native-opening.md) |
| [เฟรมทดสอบ ABI 320×200](evidence/2026-12-13-native-scene-abi/native-frame.png) | ตรวจสีที่โมดูล C ส่งให้ X11 ก่อนรับปุ่ม Down/Esc [ผลข้อ 2.1](2026-12-13-native-scene-abi.md) |
| [High Scores](evidence/2026-12-13-detach-high-scores/high-scores.png) และ [START หลัง Esc](evidence/2026-12-13-detach-high-scores/returned-menu.png) | เฟส 1 ข้อ 1.3 ของ detach-dos ตารางชุด C และเมนูที่กลับมาหลังแตะ Esc 250 มิลลิวินาที [ผลและสคริปต์ทดสอบ](2026-12-13-detach-high-scores.md) |
| `world-rally-3b-high-scores.png` | 3B หน้า High Scores ของถ้วย Rookie หลัง `x11_hiscore_presented=1` ประมาณหนึ่งวินาที ก่อนกด Esc กลับเมนู |
| `world-rally-3c-scotland.png` | 3C ฉากนำของ BOINK หลัง `x11_boink_presented=1` ราว 0.85 วินาที ป้าย `1.1 SCOTLAND` แสดงครบก่อนเกมส่งต่อไป ROAD |
| `world-rally-3d-scotland-driving.png` | 3D สนาม Scotland หลังออกตัว ขณะรถผู้เล่นกำลังเร่งและเลี้ยวขวา ก่อนส่งสแกนโค้ดปล่อยปุ่ม [บันทึก 3D](2026-12-03-runner-phase-3D.md) |
| `world-rally-3e-scotland-audio.png` | 3E รถวิ่งใน Scotland ที่จุด `road_audio_driving` ขณะ Sound Blaster ส่ง PCM และก่อนปล่อยปุ่มเร่ง [บันทึก 3E](2026-12-03-runner-phase-3E.md) |
| `world-rally-3f-high-scores.png` | 3F หน้าคะแนน Rookie ก่อนกด Esc กลับเมนูหลักในรอบตรวจรับ [บันทึก 3F](2026-12-03-runner-phase-3F.md) |
| `world-rally-3f-scotland.png` | 3F สนาม Scotland ที่เวลา PIT ผ่าน 27 วินาที ก่อนปล่อยปุ่มเร่งและหยุดหลังครบ 30 วินาที [บันทึก 3F](2026-12-03-runner-phase-3F.md) |
| `world-rally-5-scotland.png` | 5 สนาม Scotland จากชุดที่ติดตั้งแบบออฟไลน์และย้ายโฟลเดอร์แล้ว เก็บที่จุด `road_audio_driving` [บันทึกเฟส 5](2026-12-04-runner-phase-5.md) |
| `world-rally-5-saved-scores.png` | 5 ตารางคะแนนทดสอบที่เปิดอ่านผ่าน `run.sh` หลังเปิดเกมใหม่ [บันทึกเฟส 5](2026-12-04-runner-phase-5.md) |
| `world-rally-fade-microprose.png`, `world-rally-fade-team17.png` | ภาพโลโก้ตอนเฟดจาก FADE แบบ MZ ตัวเต็ม เก็บเมื่อสีตัวอย่างจากโลโก้สว่างอย่างน้อย 70% ตามพาเลตต้นทาง [บันทึกการถอด LZEXE](2026-12-04-remove-lzexe.md) |

จับภาพเพิ่มจากตัวรันที่ build แล้วในสำเนาชุดเกม WAV ใช้ `start_fixture` และรายการทรัพยากรของ 3.4 กับ 3.7 ในตัวตรวจ เริ่มจาก RALLY เลือก High Scores แล้วกลับเมนู จากนั้นเลือก START ผ่านหน้าถ้วย นักขับ และชื่อไป BOINK สคริปต์อ่านพื้นที่วาดของหน้าต่างตัวรันด้วย `XGetImage` และเก็บ PNG แบบ RGB ที่ 320×200 การขอภาพ BOINK รอบหลังเกิดหลังหน้าต่างปิด จึงใช้เฟรมที่อ่านสำเร็จก่อนปิดฉาก [วิธีทดสอบหน้าคะแนน](2026-12-03-runner-phase-3B.md) · [วิธีทดสอบฉากนำ](2026-12-03-runner-phase-3C.md)
