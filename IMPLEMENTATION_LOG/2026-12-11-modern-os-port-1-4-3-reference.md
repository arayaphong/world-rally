# 1.4.3 · เก็บผลอ้างอิง Scotland และ High Scores ใน DOSBox

[แผนข้อ 1.4](MODERN_OS_PORT_1_4_PLAN.md) · [รากชุดอ้างอิงข้อ 1.4.2](2026-12-11-modern-os-port-1-4-2-assembly.md)

เปิด `C:\WorldRal\RALLY.EXE` จากชุดอ้างอิง WAV ครบสองเส้นทาง แต่ละเส้นทางมีรอบใช้ EXE ตาม manifest สำหรับเก็บภาพ เสียง และลำดับอ่านไฟล์ กับรอบใช้สำเนา RALLY ที่ติดโพรบสำหรับเก็บ DOS EXEC รหัสคืน และสถานะ VGA 219 ไบต์ เก็บ SHA-256 ของ RALLY ทั้งสองแบบและ EXE ที่อยู่ในรากทดสอบไว้ในรายงาน

## อินพุตที่ใช้ซ้ำ

คัดลอกชุดทดสอบใหม่ให้แต่ละรอบ ใช้ `ROOTS.DIR` 22 ไบต์และ `SETUP.CFG` 68 ไบต์จากชุดอ้างอิง `HISCORE.DAT` ในรากที่เตรียมด้วย `.pyz` ยังไม่มี จึงใช้ตัวสร้างข้อมูลคะแนนเดิมให้ได้ระเบียนสังเคราะห์ 64 ระเบียน รวม 512 ไบต์ เพื่อให้รอบเทียบเริ่มจากคะแนนตรงกัน เก็บไฟล์จริงและ SHA-256 ไว้ในหลักฐาน [ค่า DOSBox อินพุต และลำดับคีย์](evidence/2026-12-11-modern-os-port-1-4-3/inputs.json)

ใช้ DOSBox Staging 0.83.1 (8888e) บน X11/XWayland, GNU Binutils 2.47, Python 3.14.10 พร้อม Pillow และ FFmpeg/ffprobe ใช้ CPU 30,000/60,000 cycles ตามโหมด Sound Blaster Pro 2 ที่พอร์ต `220h`, IRQ 7, DMA 1 และมิกเซอร์ PCM สเตอริโอ 48 kHz ตัวบันทึกใช้ `CONFIG -AVISTART` เก็บภาพ native แบบ ZMBV และ PCM จากมิกเซอร์ DOSBox ลำดับคีย์ใน `PLAY.BAT` ขับฉากเปิดและเมนูแรก คีย์ตามเหตุการณ์ส่งผ่าน X11 ให้หน้าต่าง PID ของ DOSBox โดยตรง

| เส้นทาง | เหตุการณ์ที่ผูกกับคีย์ |
| --- | --- |
| Scotland | `AUTOTYPE` เลือก START, Rookie, นักขับเริ่มต้น และ `AAA` จากนั้นกด `KP_Up` ค้างตั้งแต่วินาทีที่ 8 ถึง 15 หลังอ่าน `TRACK05.WAV` ตามชุดอินพุตอ้างอิงของ ROAD |
| High Scores | `AUTOTYPE` เลือก High Scores จาก START กด Escape ที่ 5 วินาทีหลังอ่าน `TRACK16.WAV` เมื่อ START เปิดอีกครั้งส่ง Down แล้ว Up และจับเฟรมระหว่างสองปุ่มเพื่อยืนยันว่ารายการเปลี่ยน |

## โพรบ RALLY และหลักฐานการส่งต่อ

ใช้ REA Evidence `ev_b25691cb8cd766b68aba8c9fd6eb0b1c14baaadc45ac96ba8f0cbdba1bf49a21` จากงาน RALLY แล้วตรวจไบต์ด้วย GNU objdump บน `RALLY.EXE` อ้างอิง SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` พิกัดต่อไปนี้คิดจากต้น MZ image ที่ file offset `0x200` [หลักฐาน REA เดิม](evidence/2026-12-05-rally-rebuild/exec.rea.json) · [assembly ก่อนแพตช์](evidence/2026-12-11-modern-os-port-1-4-3/rally-original.asm) · [assembly หลังแพตช์](evidence/2026-12-11-modern-os-port-1-4-3/rally-observed.asm)

- `0x0A14` จาก `B8 00 4B CD 21` เป็น `E9 49 08 90 90` โพรบเก็บพาธจาก `DS:DX` และสถานะก่อนเรียก DOS EXEC เดิม จากนั้นกลับ `0x0A19` ให้ RALLY กู้สแตก
- `0x1009` จาก `E8 96 FA` เป็น `E8 8D 02` โพรบเรียก `0x0AA2` ซึ่งใช้ DOS `AH=4Dh` เพื่ออ่านรหัสคืน เก็บ `AX` และสถานะ แล้วคืนรีจิสเตอร์และแฟล็กให้ผู้เรียก สำเนาที่ติดโพรบมี SHA-256 `7e052bdf43e02d2fbfc7aedcc7627892c8e8e206b4534534afc320cde47aee5d` [ซอร์สโพรบ](../tools/decomp/tests/rally_integration_observer.S)
- `HANDOFF.BIN` มี 291 ไบต์ต่อระเบียน ประกอบด้วยชนิดเหตุการณ์ 1 ไบต์ หมายเลข stage 1 ไบต์ สถานะ DOS 2 ไบต์ เวลา BIOS tick 4 ไบต์ พาธ 64 ไบต์ และข้อมูลดิบที่ `A000:FA00` 219 ไบต์ ค่า status ของ EXEC ใช้ `FFFFh` ตัวถอดเขียนทั้ง hex และ SHA-256 ของบล็อกใน `handoff.json` เลขอ้างอิงเวลา BIOS เป็นเวลาใน guest ส่วนเวลาอ่านไฟล์และคีย์มาจากนาฬิกา monotonic ของโฮสต์

## ผลและไฟล์หลักฐาน

| เส้นทาง | ผลรอบใช้ EXE ตาม manifest | ผลรอบโพรบ RALLY |
| --- | --- | --- |
| Scotland | ผ่าน SETUP → FADE → SPLIT → BIGI → START → INTRO2 → BOINK → ROAD โหลด `LEVEL00.MAP` และ `TRACK05.WAV` ภาพจากรอบจอดที่ `0/4` เปลี่ยนเป็น `1/4` หลังเร่ง [รายงานภาพและเสียง](evidence/2026-12-11-modern-os-port-1-4-3/scotland/release.json) · [ภาพ BOINK ก่อน ROAD](evidence/2026-12-11-modern-os-port-1-4-3/scotland/before-road.png) · [พร้อมออกตัว](evidence/2026-12-11-modern-os-port-1-4-3/scotland/scotland-ready.png) · [ระหว่างขับ](evidence/2026-12-11-modern-os-port-1-4-3/scotland/scotland-driving.png) | 15 เหตุการณ์ ฉากที่จบทั้ง 7 คืน DOS 0 เก็บบล็อกตั้งแต่ INTRO2 คืนจนถึง ROAD รับได้ SHA-256 `1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a` ตรงกันทั้ง 219 ไบต์ ชื่อ `aaa` ที่ `+C0h` และรหัสสนาม `FFFFFFFFh` ที่ `+C7h` [trace](evidence/2026-12-11-modern-os-port-1-4-3/scotland/handoff.json) |
| High Scores | ผ่านฉากเปิดเดียวกัน เลือก High Scores แล้วเปิดไฟล์คะแนนกับเพลง `TRACK16.WAV` กด Escape แล้ว START กลับมารับ Down และเลื่อนแถบไป SETUP [รายงานภาพและเสียง](evidence/2026-12-11-modern-os-port-1-4-3/high-scores/release.json) · [ภาพก่อน Escape](evidence/2026-12-11-modern-os-port-1-4-3/high-scores/high-scores.png) · [เมนูหลังกลับและกด Down](evidence/2026-12-11-modern-os-port-1-4-3/high-scores/returned-menu.png) | 13 เหตุการณ์ ฉากที่จบทั้ง 6 คืน DOS 0 สถานะขาเข้าและขากลับของ HISCORE ตรงกัน 219 ไบต์ แล้ว RALLY เรียก START [trace](evidence/2026-12-11-modern-os-port-1-4-3/high-scores/handoff.json) |

ภาพเก็บที่ความละเอียด VGA 320×200 จาก AVI ของรอบใช้งานจริง `release.json` ระบุดัชนีเฟรมจากศูนย์ SHA-256 ของ RGB ดิบ และจุดตัดเสียง ช่วง BIGI เลือกเฟรมที่สว่างที่สุดระหว่างอ่านเพลงฉากเปิดกับช่วงก่อนเรียก START ช่วง ROAD ใช้จุดก่อนและระหว่างกดเร่ง ส่วนตารางคะแนนจับก่อน Escape จุดตัดใช้เวลาอ่านไฟล์บนโฮสต์เป็นหลักยึด เวลาเทียบเฟรมในรอบถัดไปต้องจับคู่ตามเหตุการณ์ในเกม เพราะเวลาบนโฮสต์อาจเลื่อน ตัวอย่างเสียงของแต่ละเส้นทางยาว 2 วินาทีหรือ 96,000 ตัวอย่างต่อช่อง และมีตัวอย่างเพลงช่วง BIGI แยกไว้ [PCM Scotland กับ BIGI](evidence/2026-12-11-modern-os-port-1-4-3/scotland/pcm.tar.gz) · [PCM High Scores กับ BIGI](evidence/2026-12-11-modern-os-port-1-4-3/high-scores/pcm.tar.gz)

รอบ Scotland แรกหมดเวลาที่ 85 วินาที หลังเปิด BOINK และก่อนเปิด ROAD DOSBox รายงาน illegal read/write รวม 4 ข้อความที่ `860:1934ac/1934ae` รอบใช้งานถัดไปสำเร็จที่ค่าตั้งเดียวกันและไม่มีข้อความนั้น รอบโพรบ Scotland พบข้อความ 4 รายการที่พิกัดเดียวกัน แต่ยังเปิด ROAD และเก็บสถานะครบ สาเหตุระดับคำสั่งยังไม่ยืนยัน ผลรอบก่อนหน้านี้ของ BOINK ก็เคยพบว่าเวลาส่งต่อไวต่อสภาพรัน จึงเก็บรายงานข้อผิดพลาดไว้เทียบเมื่อรันชุดบิลด์รวม [DOSBox รอบแรก](evidence/2026-12-11-modern-os-port-1-4-3/initial-scotland-diagnostics.txt) · [บันทึก BOINK เดิม](2026-12-05-boink-dosbox-handoff.md)

## ทำซ้ำ

รันจากรากโครงการด้วย `DISPLAY` ที่ DOSBox เปิดหน้าต่าง X11 ได้ และระบุไดเรกทอรีผลลัพธ์ใหม่ สคริปต์ตรวจไฟล์ EXE ทั้ง 10 พาธกับ manifest ก่อนสร้างสำเนาต่อรอบ เขียน `inputs.json`, `PLAY.BAT`, `report.json`, `HANDOFF.BIN`, AVI และภาพ/เสียงที่ดึงจาก AVI แยกตามเส้นทางและชนิดรอบ หาก Scotland หมดเวลา จะเก็บรอบนั้นแล้วลองซ้ำหนึ่งครั้ง ผลอ้างอิงที่บันทึกไว้รอบนี้อยู่ใต้ `build/phase-1-4-3-second/` [สคริปต์รันซ้ำ](../tools/decomp/tools/capture_phase_1_4.py)

```bash
python3 -B tools/decomp/tools/capture_phase_1_4.py \
  build/phase-1-4-2/reference build/phase-1-4-2/reference.manifest.json \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/phase-1-4-3-repro
```
