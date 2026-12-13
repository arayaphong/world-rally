# BOINK.EXE · ความครอบคลุมก่อนปิดงาน

แผนปัจจุบันใช้ DOSBox เป็นเกณฑ์ตรวจรับไฟล์ DOS ติดตามผลรอบนั้นและคำสั่งทดสอบจาก [บันทึกตรวจรับบน DOSBox](2026-12-05-boink-dosbox-validation.md)

## การตรวจความครอบคลุมก่อนรอบตรวจรับ DOSBox

ต่อจากจุดตรวจ Scotland เดิม รอบนี้เพิ่มโหมด Sound Blaster 2, Pro, 16/AWE32, Gravis UltraSound, WAV standalone และตัวเล่นเพลง MOD สี่ช่องใน DOS EXE ฉบับ C บิลด์ขนาด 1,640,115 ไบต์ SHA-256 `b0e208bad07d5c18d79fca512186d22af9454a09563b6668fd01f6a9525c8319` ใช้ BOINK จากชุดเตรียม WAV SHA-256 `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` เป็นอ้างอิง เก็บ trace ตั้งแต่ DOS loader, LE entry, การส่ง IRQ และคำสั่งในฉากจน BOINK คืนสถานะ จุดตรวจ ROAD ใช้ฉาก Scotland ที่มีอยู่เพื่ออ่านสถานะขาเข้า [ซอร์ส BOINK](../tools/decomp/src/dos/boink_main.c) · [รายละเอียดเสียงและตัวเล่น MOD](evidence/2026-12-05-boink-coverage/audio-modes.md)

| ขอบเขต | ผลวัดและงานค้าง |
| --- | --- |
| ปลายทางของคำสั่ง | บัญชีเดิม 60 จุดแยกเป็น software interrupt ระบุ vector 51 จุดและคำสั่งที่คำนวณปลายทาง 9 จุด Trace ยืนยันทั้ง 9 สูตรหรือตาราง รวมทางวน sample `0x70253` และ MOD effect ย่อย `E91` ผ่านไฟล์สังเคราะห์ เมื่อรวมทาง CFG magic ผิดกับ WAV หาย ต้นฉบับรันผ่าน 13,262 LE address ที่ไม่ซ้ำกันและจุดเข้าครบ 155 รายการในบัญชี Ghidra พบ 5 จุดเพิ่มและรันถึง 4 จุด ตัวช่วย font ที่ `0x24987` มีหลักฐานตารางอักขระจาก assembly สาขา GF1 กับ MOD สังเคราะห์พบ IRQ0 ของต้นฉบับเขียนทับตาราง glyph จนเรียกออกนอก LE [ตำแหน่งและหลักฐาน address](evidence/2026-12-05-boink-coverage/indirect-transfers.md) · [ผลสหสัมพันธ์ล่าสุด](evidence/2026-12-05-boink-coverage/address-coverage.json) |
| ฉากและสถานะสนาม | รัน BOINK โดยป้อนถ้วยกับสนามทีละคู่ ทั้ง 16 คู่ตรงกันที่เฟรม VGA สุดท้าย รหัส DOS และบล็อก 219 ไบต์ เส้นทางจากเมนูใช้ ROAD โหลด `LEVEL00.MAP` เพื่อตรวจ Scotland จุดพร้อมออกตัวเป็น VGA RGB FNV-1a `8088069a` [ผลเทียบสนาม](evidence/2026-12-05-boink-coverage/boink-circuits.json) · [ผลจากเมนู](evidence/2026-12-05-boink-coverage/scotland-comparison.json) |
| เสียงหลักและเอฟเฟกต์ | ตรวจการ์ดตามการตั้ง DOSBox 24 คู่ รวม MOD หาย, MOD สั้น, MOD สังเคราะห์ และ UltraSound ที่ปิด Sound Blaster แยกอีกหนึ่งคู่ SB Pro ปิด FX และ tracker ตรวจผลคืน ภาพท้ายฉาก การมีสัญญาณ และข้อความผิดพลาด ใน runner Sound Blaster 2 และ Pro ได้ VGA 92 เฟรมและ PCM 44,951 ตัวอย่างตรงกัน Sound Blaster 16 DMA1 และ DMA5 ได้ VGA 92 เฟรมและ PCM 44,603 ตัวอย่าง signed 16 บิตตรงกัน โหมดไม่มีการ์ดกับ UltraSound ยังต่างด้านจังหวะและความยาว PCM บน runner ตัวเล่น C รองรับ MOD สี่ช่องพร้อม fine-tune ค่า 0 และชุดคำสั่งที่ระบุในซอร์ส [DOSBox](evidence/2026-12-05-boink-coverage/dosbox-audio-verified.json) · [VGA และ PCM](evidence/2026-12-05-boink-coverage/native-av-comparison.json) |
| เส้นทางผิดพลาด | DOSBox ตรวจ 25 คู่ มีกรณี RAW สั้นที่ต้นฉบับคืน DOS 0 และฉบับ C ปฏิเสธด้วย DOS 2 เพื่อหยุดก่อนถอดพิกเซลที่ไม่ครบ จำลอง DPMI 0100h ล้มเหลวเพิ่มอีกคู่เพื่อยืนยัน BOINK คืน DOS 0 หลังเก็บกวาดตามต้นฉบับ ทดสอบไฟล์เอฟเฟกต์ใหญ่เกินหน่วยความจำแล้วได้ DOS 4 ตรงกัน [รายละเอียดและจุดใน ELF](evidence/2026-12-05-boink-coverage/dosbox-errors.md) · [ผล DOSBox](evidence/2026-12-05-boink-coverage/dosbox-errors-verified.json) |

### บิลด์และตรวจซ้ำ

การเก็บ trace ในบันทึกนี้ใช้เกมใน `build/boink/rebuild/verified-c/game` ที่เตรียมด้วย `prepare-world-rally.pyz` และตัวรันที่ลิงก์ libx86emu โดย trace ใช้พื้นที่ประมาณ 4 GiB คำสั่งด้านล่างเป็นชุดตรวจรับปัจจุบันบน DOSBox Staging 0.83.1 ใช้ GCC และ Binutils สำหรับ i386, FFmpeg และ X11 ผ่าน `DISPLAY` ระบุไดเรกทอรีผลลัพธ์ใหม่

```sh
tools/decomp/tools/run_boink_coverage.sh \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/coverage/recheck-phase-1-3-8
```

เครื่องมือเก็บคำสั่งเขียน `addresses.pc` เริ่มด้วย `WRFPC1` และระเบียน little-endian `<QIIIHBB>` ระเบียนละ 24 ไบต์ คอลัมน์คือ tick, linear address, EIP, สี่ไบต์แรกของคำสั่ง, CS, โหมด CPU และ vector ของ hardware IRQ ค่า 0 ในฟิลด์ IRQ ระบุระเบียนคำสั่ง คอลัมน์ที่ใช้เทียบกับ ELF คือ LE object offset จาก linear address ลบ LE load base แล้วบวก `0x10000` เพื่ออ่าน ELF ในฐานวิเคราะห์ `executed-le-addresses.csv` แสดงจำนวนครั้งต่อ address และ `coverage.json` แสดงปลายทางที่พบพร้อมรหัส DOS ตัวตรวจภาพใช้ระเบียนหลังคัด VGA 320×200 เสร็จ ส่วนเสียงใช้ข้อมูล DMA ดิบ 8 บิตหรือ signed 16 บิตตามการ์ด สคริปต์ยังเก็บรายงานส่วนอื่นเมื่อพบผลต่างเพื่อให้เปิดตรวจต่อได้ [ซอร์สตัวเก็บ trace](../tools/decomp/tools/trace_boink_addresses.py) · [สคริปต์ตรวจเปรียบเทียบ](../tools/decomp/tools/run_boink_coverage.sh)

ตัวรันเริ่มทดสอบด้วย DOS EXEC จำลองเพื่อให้ PMODE/W ได้ชื่อไฟล์ใน environment การพยายามโหลด EXE ตรงโดยไม่มี environment จบที่ `Error Loading EXE` ส่วน SB16 DMA5 ต้องให้ libx86emu ใช้พฤติกรรม i386 ที่ ELF `0x784D6` ซึ่งเป็นคำสั่ง `SHR EDX,CL` ต้นฉบับใช้ `CL=40` และ i386 ใช้ห้าบิตต่ำ ฉบับ runner เดิมคำนวณพอร์ต DMA page เป็น 0 แทน `8Bh` การแก้มีผลเฉพาะจุดนี้ของ BOINK อ้างอิง และตรวจซ้ำได้ว่า DMA1 และ DMA5 ส่งข้อมูลจากบัฟเฟอร์เดียวกันตามโหมด [ซอร์ส runner](../src/runner/protected_mode.cpp) · [ตัวจำลอง DMA](../src/runner/sound_blaster.h)

ภาพหลักฐานมาจาก VGA blit ลำดับ 45 ของการรัน SB Pro โดยตรง มีแฮชของ RGB `530640b2028e885e3bd1bdbf22c1461b4b9351dbf338068dcb64f8620e744207` ตรงกันทั้งสองฝั่ง ต้นฉบับและฉบับ C คัดเฟรมเมื่อถึงตัวอย่าง PCM 23,944 และ 23,946 ตามลำดับ [ภาพ BOINK ขนาด 320×200](evidence/2026-12-05-boink-coverage/boink-scotland.png)

การทดลอง WAV standalone พบว่าการคอมไพล์ `wav.c` และ `solo.c` ด้วย flags แบบเดียวกับชุด WAV อ้างอิงทำให้ช่วงร่วมของ PCM ตรงทุกตัวอย่าง การเพิ่มเวลารอหลัง `boink_video_step()` ตามต้นทุนวาดทำให้กรณีไม่มีการ์ดในบิลด์ทดลอง `08963139` จบเร็วขึ้นอีก จึงเอาการรอออก ในบิลด์หลัก โหมดไม่มีการ์ดบันทึก 70,462 ตัวอย่างจากอ้างอิงและ 60,985 จาก C ส่วน WAV fallback ของ GF1 ได้ 62,532 และ 59,866 ตัวอย่าง ขาดอีกการเทียบเอาต์พุต GF1 ทั้งฉากและการเล่นคำสั่ง MOD ภายนอกส่วนที่เหลือ Fixture SB Pro แบบ FX 0, 4 และ 8 ได้ PCM ช่วงร่วมเท่ากันทั้งหมดและจบช้ากว่าอ้างอิง 3, 15 และ 15 ตัวอย่างตามลำดับ กรณี WAV หาย PCM เอฟเฟกต์ช่วงท้ายสั้นลง 3 ตัวอย่างใน runner จึงยังรักษาสถานะเปิดของเฟส [PCM แยกโหมด](evidence/2026-12-05-boink-coverage/native-av-comparison.json) · [MOD สังเคราะห์ FX 8](evidence/2026-12-05-boink-coverage/synthetic-tracker-verified-8.json) · [MOD สังเคราะห์ GF1](evidence/2026-12-05-boink-coverage/synthetic-tracker-verified-gf1.json)

รอบ DOSBox แบบชุดพบต้นฉบับหมดเวลาสองกรณี รุ่น SB Pro ค่าเริ่มต้นมีรายงานอ่านหรือเขียนนอกหน่วยความจำ 750 ครั้ง ส่วนกรณี WAV ตัดสั้นเขียนข้อความ `Error reading` แล้วหมดเวลาโดยไม่มีรายงาน invalid memory ทั้งสองกรณีของ C จบ DOS 0 เมื่อรันแยกด้วย EXE คู่เดิม ทั้งสองฝั่งตรงกันตามเกณฑ์ของโพรบ บันทึกรอบแรกไว้คู่กับรอบทดสอบซ้ำเพื่อรักษาหลักฐานความไม่สม่ำเสมอของต้นฉบับ [ส่วนหนึ่งของ trace ที่หมดเวลา](evidence/2026-12-05-boink-coverage/dosbox-sbpro-reference-timeout.trace) · [ตรวจ SB Pro ซ้ำ](evidence/2026-12-05-boink-coverage/dosbox-sbpro-retest.json) · [ตรวจ WAV สั้นซ้ำ](evidence/2026-12-05-boink-coverage/dosbox-short-wav-retest.json)

## บัญชีก่อนลงมือรอบนี้

`BOINK.EXE` ฉบับ C ใน commit `874e3d0` แฮช `9351599653a647c9b7df78ef4a3aabc1339991c522b47b9c29a4edc52545f9cf` ผ่านเส้นทาง Scotland ด้วย Sound Blaster Pro 8 บิต จับ VGA 92 เฟรมและ PCM 44,951 ตัวอย่างตรงกับต้นฉบับบนตัวรัน และ ROAD รับสถานะ 219 ไบต์ตรงกัน ใช้ผลเดิมเป็นการตรวจการทำงานร่วมกัน สถานะปิดงานรายไฟล์ยังเปิดตามบัญชีด้านล่าง [ผลทดสอบและภาพ VGA](2026-12-05-boink-c-rebuild.md) · [เกณฑ์ปิดงาน](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน)

| ขอบเขต | หลักฐานปัจจุบัน | วิธีตรวจโดยตรง |
| --- | --- | --- |
| การ์ดเสียงและรูปแบบเพลง | ELF ต้นฉบับช่วง `0x321CB–0x32207` แยกทางสำหรับค่าการ์ด `0x00`, `0x10`, `0x20`, `0x21`, `0x22` ฉบับ C มี fallback WAV และทางมิกเซอร์ 8 บิตพร้อมเอฟเฟกต์ ทาง `0x10`, `0x22` และตัวติดตามเพลง MOD ยังต้องแมปให้ครบ และตรวจว่า SETUP ของชุดเกมสร้างค่าชุดใดได้จริง | เรียก BOINK โดยตรงจากโปรแกรมแม่ DOS ทดสอบด้วย `SETUP.CFG` ที่ SETUP สร้างให้แต่ละโหมด เทียบพอร์ต DSP/DMA, PCM, IRQ, การคืนตัวจัดการ interrupt และรหัสคืน |
| ถ้วย สนาม และบล็อกสถานะ | ตัวทดสอบโฮสต์โหลดทรัพยากรครบ 16 คู่ การรันเทียบภาพและการส่งต่อจริงตรวจหนึ่งคู่คือ Scotland จาก Rookie | ป้อนบล็อก 219 ไบต์ทีละคู่ให้ BOINK โดยตรง เทียบไฟล์ที่เปิด เฟรมที่เลือก และข้อมูลคืนให้ RALLY รวมรหัสขอบเขต |
| ไฟล์และอุปกรณ์ผิดพลาด | `boink_main` มีทางคืนแยกสำหรับ config, VGA, ทรัพยากร และเสียง ผลเทียบเดิมวัดทางสำเร็จ | ใช้ fixture ตัดไฟล์ ให้ไฟล์สั้น ใส่รหัสสนามนอกขอบเขต หรือจำลอง DSP/DMA ล้มเหลว แล้วตรวจรหัสคืน handle ที่ยังเปิด สถานะ VGA และการคืนค่า PIT/PIC |
| ทางเรียกที่เครื่องมือยังระบุปลายทางไม่ได้ | บัญชี Ghidra มี 155 จุดเข้า รวม thunk 4 และคำสั่งทางอ้อม 60 จุด แบ่งเป็น call 54 กับ jump 6 ตามบัญชีรอบเดิม ตัวเลขนี้เป็นบัญชีจากเครื่องมือ ต้องตามที่มาของแต่ละเป้าหมายก่อนตัดสินความครอบคลุม | ใช้ตารางสั่งงาน ค่ารีจิสเตอร์ แหล่งที่มาของตัวชี้ และตัวอย่าง trace เจาะจง ระบุแต่ละปลายทางว่าใช้ C รูทีนใด ใช้ตัวเชื่อม DOS ตัวใด หรือเรียกไม่ได้ด้วยข้อมูลที่รองรับ |
| เสียงบน DOSBox | ตรงแบบไบต์ใน DMA ของตัวรันทดสอบ ช่วงเสียงที่จับผ่าน SDL ใน DOSBox ต่างกันประมาณ 0.06 วินาทีในรอบที่บันทึก | จับเวลาจุดเริ่มและหยุด DSP พร้อมตำแหน่งเอฟเฟกต์ใน DMA ภายใต้การตั้ง DOSBox เดียวกัน เพื่อแยกความต่างของเวลาใน guest ออกจากเวลาใน SDL |

ทบทวนจากซอร์ส C และชุดหลักฐาน ELF ที่แมปจาก BOINK อ้างอิงแฮช `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` ฐาน ELF `0x10000` จุดในตารางเป็น address ของ ELF บัญชีทางอ้อมใช้ offset ใน LE object 1 จึงต้องบวก `0x10000` เมื่อตามในหลักฐาน ELF ใช้ Python `csv.DictReader` นับและจัดกลุ่มรายการจาก CSV เดิม การทบทวนครั้งนี้ตรวจสถานะจากหลักฐานที่มีและยังไม่มีผลรันใหม่สำหรับกรณีค้าง [บัญชีฟังก์ชัน](evidence/2026-12-05-modern-os-port-1-3-le/BOINK-procedures.csv) · [บัญชีทางอ้อม](evidence/2026-12-05-modern-os-port-1-3-le/BOINK-indirect.csv) · [assembly อ้างอิง](evidence/2026-12-05-boink-c-rebuild/reference-startup.asm) · [ซอร์สเสียง](../tools/decomp/src/dos/boink_audio.c) · [ซอร์สทางเข้า C](../tools/decomp/src/dos/boink_main.c)
