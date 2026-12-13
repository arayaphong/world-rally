# 1.3.7 · บิลด์ INTRO2.EXE และตรวจการส่งต่อไป BOINK

> บันทึกการทดลองเมนู C ชุดแรก ใช้ประกอบการหาสาเหตุเรื่องภาพ หลักฐานและคำสั่งสำหรับงานปัจจุบันอยู่ใน [การเทียบภาพต้นฉบับ](2026-12-05-intro2-original-frame-parity.md)

ในรอบนี้ RALLY เรียก `GO/INTRO2.EXE` ที่บิลด์จาก C ตามเส้นทางเปิดเกม เลือก Rookie นักขับเริ่มต้น และ `AAA` ก่อนรัน BOINK ฉาก Scotland จนถึงคำขอเปิด ROAD [แผน 1.3](MODERN_OS_PORT_PLAN.md)

| อินพุตหรือเอาต์พุต | SHA-256 |
| --- | --- |
| `WorldRal/GO/INTRO2.EXE` อ้างอิง | `e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c` |
| `WorldRal/SETUP/SETUP.EXE` ที่ให้ PMODE/W stub | `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` |
| `WorldRal/GO/BOINK.EXE` | `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` |
| `wrf/MUSIC/TRACK12.WAV` | `2700ae99935599c39ace72fb57bab369b87b51bc25f5eaf7f260760a12b1343b` |
| `tools/decomp/bin/INTRO2.EXE` จาก C | `24956f6d19ef591909ae9c71a6d7a541d798fa642e1206832f77b619735b69e6` |

## REA และสัญญาของสถานะ

ตรวจว่าภาพที่แสดง ปุ่มยืนยัน และเอาต์พุตของแต่ละหน้าเกี่ยวข้องกับสถานะที่ RALLY อ่านอย่างไร เริ่มจาก [trace เปิดถึง Scotland](evidence/2026-12-05-modern-os-port-1-1/race/boot-to-scotland.trace) และ [ผลวิเคราะห์ INTRO2 ก่อนเริ่มงาน](2026-12-03-runner-phase-3C.md)

ใช้ตัวอ่าน LE ใน repo ทำ ELF i386 ที่โหลด object 1 ฐาน `0x10000` และใช้ fixup บันทึกซ้ำหนึ่งรายการตาม page map ของไฟล์อ้างอิง REA 6.10.1 ใช้ Ghidra 12.2 อ่าน ELF นี้ ข้อมูล object 1 ของ EXE เดิมเริ่มที่ file offset `0x8E00` จึงใช้ linear address ลบ `0x7200` เพื่อหาตำแหน่งบนดิสก์ อ้างอิงค่าจริงจาก assembly เมื่อ REA แสดงตำแหน่งกลางฟังก์ชันเป็นส่วนหนึ่งของ procedure ที่ใหญ่กว่า [ข้อจำกัดการเปิด MZ+LE](2026-12-05-modern-os-port-1-3-le.md) · [ข้อมูลแมปอ้างอิง](evidence/2026-12-05-intro2-rebuild/reference-le.json) · [หลักฐาน REA อ้างอิง](evidence/2026-12-05-intro2-rebuild/reference.rea.json) · [assembly จุดตรวจ](evidence/2026-12-05-intro2-rebuild/reference-handoff.asm)

| ที่อยู่ ELF i386 อ้างอิง | สิ่งที่สังเกตจากโค้ด |
| --- | --- |
| `0x10649 → 0x32EBD` | ทางเข้า LE `649h` กระโดดเข้าตัวจัดการฉาก Evidence `ev_17984b08fadad4a206a57046610de9ded6034219409201bbf01f7288aff7a3ee` |
| `0x3D7A6`, `0x3DF35–0x3DF63` | ยืนยันถ้วยและเขียน `~((cup << 8) \| track)` ที่ `+C7h` กับ `~length` ที่ `+C3h` ตารางที่ `0x3CDFD` ให้ความยาว `1, 2, 3, 3` Evidence `ev_4ead33922a9af3035ae93b874febfc94252cb490a157319472524ba218a39325`, `ev_f1557976548a5c8db0f72376e9b779b391bc06c40ee5465fa4e7a038f32bc710` |
| `0x3C470`, `0x3CB7B`, `0x3CC2E` | ยืนยันนักขับ เพิ่มจำนวนอักษรที่รับ และคัดอักษรสามตัวพิมพ์เล็กไป `+C0h..+C2h` Evidence `ev_c587ae5adde0a63fb174dfb35b7948005497c88a7ae4f060837a82622cd527d9`, `ev_8edd51fcf7cb1345a9691b7986201cbd5ab3939e5bcae0cd641cf1c8a04af351` |
| `0x3ED87–0x3EDA5` | คัด 16,000 dwords ลง VGA สังเกตได้หลัง `REP MOVSD` Evidence `ev_66b8c6cfd723574da5f9eb83912b6c71f3c7459833780895c4bf24d27ab7e679` |
| `0x3EE68–0x3EEC4`, `0x3F033` | เขียนรถแปดระเบียนขนาด 24 ไบต์ เริ่มจาก ID หลังนักขับที่เลือก วนให้รถผู้เล่นอยู่ท้ายสุด ตั้ง DWORD `+4` ในระเบียนนั้นเป็น 3 ตั้ง `+8` และ `+10h` เป็น 0 ในทุกรถ เขียน `+CBh = 0` กับ `+D3h = 12345678h` ทาง Esc เขียน `+CBh = 1` Evidence `ev_b80ac0471aa75c6871817a9e9650437eb40e1c6a3641a9edd05ffac68b61f44f` |

โค้ด C รับ Mode 13h และบล็อก `A000:FA00` ขนาด 219 ไบต์จาก RALLY อ่านค่าปลดล็อก Pro จาก `SETUP.CFG[57]` และอ่านพาธข้อมูลจากบรรทัดที่สองของ `ROOTS.DIR` ภาพใช้ตัวอ่าน indexed RAW ร่วมกับ SPLIT และ BIGI เมนูวาดถ้วย แผนที่ ธง ภาพนักขับ และช่องชื่อบน back buffer ขนาด 64,000 ไบต์ ก่อนเขียนพาเลตที่แปลงเป็น DAC 6 บิต ใช้ทรัพยากรชุดเดียวกับเกมและใช้เลย์เอาต์กับอักษร 5×7 สำหรับเมนู C

อ่าน make/break จาก `60h` เมื่อ `64h` แจ้งข้อมูล และระงับ IRQ1 ระหว่างทำงาน คืน mask ตอนออก ลูกศรเปลี่ยนรายการ Enter หรือ Space ยืนยัน และ Esc ส่งสถานะกลับไปยัง START เริ่มเพลงด้วยตัวเล่น WAV ร่วมกับ BIGI ที่ไดเรกทอรีทรัพยากร ใช้ Sound Blaster Pro, DMA 1 และ PCM โมโน 22,222 Hz เมื่อล็อกชื่อครบ แสดงเฟรมชื่ออีกครั้ง ลดพาเลต 8 ขั้นและหยุด WAV แล้วเขียนสถานะก่อนคืน DOS 0 รุ่น C ใช้สนามเริ่มต้นของถ้วย เลือกทางคีย์บอร์ด และใช้ธงชุด A การหมุนแบบเดิม ธงชุด B เสียงกดยืนยัน จอยสติ๊ก และเส้นทางเลือกสนามลับอยู่นอกจุดตรวจนี้

บิลด์เป็น MZ+LE ทั้งไฟล์จาก GCC 16.2.1, GNU Binutils 2.47, PMODE/W และรันไทม์ใน repo ขนาดผลบิลด์ 1,399,091 ไบต์ จุดเข้า LE offset `0` กระโดดไป `0x10005` เมื่อแมปที่ `0x10000` แล้วเรียก `intro2_main` ที่ `0x106DA` โดยมี fixup แรกที่ object offset `7` ตัวรันแยกฉบับ C ด้วย entry offset และใช้การเขียน dword ท้าย framebuffer เป็นจุดสังเกต แยกจากตำแหน่งคำสั่งของไฟล์อ้างอิง [ข้อมูลแมปฉบับ C](evidence/2026-12-05-intro2-rebuild/candidate-le.json) · [หลักฐาน REA ฉบับ C](evidence/2026-12-05-intro2-rebuild/candidate.rea.json) · [จุดสังเกตในตัวรัน](../src/runner/protected_mode.cpp)

## ผลตรวจ

- รุ่นอ้างอิงและรุ่น C คืน DOS 0 และ RALLY อ่านบล็อก 219 ไบต์กลับได้ตรงกันทุกไบต์ ชื่อในบล็อกเป็น `aaa` ความยาวถ้วยเข้ารหัสเป็น `FFFFFFFEh` สนาม Scotland เป็น `FFFFFFFFh` ลำดับรถเป็น `1, 2, 3, 4, 5, 6, 7, 0` และระเบียนรถผู้เล่นที่ท้ายแถวมีธง 3 BOINK รับและคืนบล็อกเดิม เฟรม BOINK ทั้งสองมี RGB FNV-1a `58a52ec7` กับ `4ab28ee9` ตรงกันก่อน RALLY ขอเปิด ROAD [ผลคู่เทียบ](evidence/2026-12-05-intro2-rebuild/game-comparison.json) · [trace อ้างอิง](evidence/2026-12-05-intro2-rebuild/reference.trace) · [trace ฉบับ C](evidence/2026-12-05-intro2-rebuild/candidate.trace)
- ตัวตรวจยืนยันเฟรมฉบับ C หกเฟรม ภาพถ้วย Rookie ตรงกับ RGB ของ RAW ในตำแหน่งแสดงผลครบ 8,100 พิกเซล และนักขับเริ่มต้นตรงครบ 2,527 พิกเซลทึบ จากนั้นตัวชี้เลื่อนไปทีละช่อง ชื่อ `AAA` ในภาพสุดท้ายมาจาก VGA framebuffer ทันทีหลัง Enter ครั้งที่ห้า ก่อนลดพาเลตและส่งไป BOINK เฟรมอ้างอิงอ่าน VGA ที่ `0x3CB7B` หลังรับอักษรที่สาม [ถ้วย 320×200](evidence/2026-12-05-intro2-rebuild/candidate-rookie.png) · [นักขับ 320×200](evidence/2026-12-05-intro2-rebuild/candidate-default-driver.png) · [ชื่อฉบับ C 320×200](evidence/2026-12-05-intro2-rebuild/candidate-initials-confirmed.png) · [ชื่ออ้างอิง 320×200](evidence/2026-12-05-intro2-rebuild/reference-initials-confirmed.png)
- ตรวจ PCM ต้น `TRACK12.WAV` 1,024 ตัวอย่างที่ DMA 1 เทียบการแปลงจากต้นฉบับที่ 22,222 Hz ตรงทุกไบต์ SHA-256 `d3ec1539c11908ff86ed966578ddf40e1184556480469ee98952b554abc38a2d` และ trace ยืนยันการหยุด DMA ก่อนออก [trace เสียง](evidence/2026-12-05-intro2-rebuild/candidate.trace)
- รันคู่เทียบซ้ำกับ EXE ที่บิลด์แล้วทั้งหกตัวก่อน INTRO2 รายงาน JSON ตรงกับรอบจาก ZIP ทุกไบต์

## การทดลอง

- รอบแรก RALLY อ่านบล็อกกลับและรัน BOINK ถึงคำขอเปิด ROAD แล้ว แต่ตัวตรวจตีความ read ที่คืนศูนย์เป็นการอ่านจาก offset `FFFFFFFFh` หลังถึง EOF ปรับ trace ให้บันทึกเฉพาะ read ที่ได้ข้อมูล
- การเทียบภาพถ้วยครั้งแรกวัดตรง 3,456 จาก 8,100 พิกเซล เพราะตัวตรวจอ่านมิติ RAW จากตำแหน่ง signature แก้ให้อ่าน big-endian ที่ offset 8 ตามตัวอ่าน RAW ในโครงการ แล้วตรวจมิติเดียวกันกับภาพนักขับ
