# 1.3.5 · BIGI runtime, IRQ0/IRQ1, อินพุต และ TRACK19.WAV

ชุดพร้อมเล่นมี `WorldRal/BIGI/BIGI.EXE` SHA-256 `6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb` และ `wrf/MUSIC/TRACK19.WAV` SHA-256 `b150fe04900e26e62fae90550e060bdfe2d2c38b1c14af4db8920a87b618761a` บิลด์รวมที่รันตรวจข้อ 1.3.5 มี SHA-256 `38bd1c06c5edd8345275e1eebb384f0292e27a54a213c5e8baf6c6545e642aa2` ตารางต่อไปใช้ offset ของ LE object 1 หากต้องการตำแหน่งใน ELF ที่ใช้วิเคราะห์ให้บวก `0x10000` ตำแหน่งในไฟล์อ้างอิงให้บวก `0x8400` [แผนหลัก](MODERN_OS_PORT_PLAN.md) · [แพตช์จริงและตารางสัญลักษณ์](evidence/2026-12-12-bigi/patch.json) · [ผลเส้นทางรวม](2026-12-12-bigi-dosbox.md)

## พฤติกรรมที่ถอดและขอบเขตตัวเชื่อม DOS

| Reference | พฤติกรรมที่สร้างจาก C และหลักฐาน |
| --- | --- |
| `0x22b79 → 0x360`, `0x22d41` | ขอขนาดบล็อกว่างสุดด้วย DPMI 0500h จัดสรรด้วย 0501h ลองขนาดที่รายงาน จากนั้น 380000h และ 2E3800h เมื่อสำเร็จ บันทึกฐาน arena, handle และฐานเซกเมนต์สำหรับ VGA ที่ `0x48c/494/498` เมื่อจบ ล้าง keyboard buffer ปิด GrIP และคืน handle ด้วย 0502h หากจัดสรรล้มทุกขนาดให้กลับ text mode พิมพ์ RAM not allocated และคืน DOS 12 |
| `0x22b95 → 0x23597` | อ่าน `ROOTS.DIR` ได้ถึง 512 ไบต์ เปิด `SETUP.CFG` แบบขอสิทธิเขียนก่อนเปิดอ่าน 68 ไบต์ ตรวจ version 0Bh เตรียมเสียง, เวลาเฟรม, ปุ่ม, joystick/calibration, GrIP และเปลี่ยนไดรฟ์กับ working directory รุ่น C เก็บ pointer ของแต่ละ root ไว้ภายในบัฟเฟอร์ ตรวจ carry, งาน GrIP, ค่า PIC และสถานะหน่วยความจำหลังกลับใน DOSBox [ผล REA ของ setup](evidence/2026-12-12-bigi-runtime/setup.rea.json) |
| `0x14814`, `0x22bbe` | สร้างตารางแมป glyph 99 ตัวและโหลด COD จากรายการ 5 ไฟล์ใน `0x148cb` ตรวจ VGA mode 13h ให้สถานะ 7 ถ้าโหมดอื่น เมื่อเข้าเฟรมให้เตรียมฉากที่ `0x6b974` ล้างสถานะคีย์ 128 ไบต์ กำหนด PIC เริ่มแทร็ก 19 รอ IRQ tick สองครั้งก่อนลูป แล้วค่อยนับเวลาระหว่างเฟรม ถ้าฉากยังไม่ busy ให้รอ tick ตามค่าตั้งและเรียก `0x6c676` ซึ่งทำ WAV poll ก่อนวาด |
| `0x6db`, `0x22dad`, `0x22f02`, `0x7ab` | อ่านและติดตั้ง protected-mode IRQ0 vector (INT 31h 0204h/0205h), โปรแกรม PIT ตามรอบ VGA, อ่านคีย์จากพอร์ต 60h, ทบ BIOS ticks แล้วส่ง EOI หรือ chain ไปยัง far vector เดิม การอ่าน IRQ1 ใช้ตัวจัดการ prefix E0, make และ break ร่วมกับ IRQ0 แล้วกลับผ่าน epilogue ที่ส่ง EOI และ IRET |
| `0x213a9`, `0x21611`, `0x21a06`, `0x21c33` | การเลือกช่วงวัด game port ด้วยตาราง IRQ0 มีเป้าหมาย `0x22dd4/21836/2188a/218de/21971` รุ่น C เรียกตัวเชื่อมวัดฮาร์ดแวร์เดิมเมื่อเปิดใช้ joystick สำหรับ GrIP ใช้ C อ่านไดรเวอร์, ตรวจขนาด, เลือก device, คำนวณ threshold, อ่านปุ่ม/แกน และยกเลิกการเชื่อมต่อ ตัวเชื่อม DPMI ยังเป็นผู้โหลดและปลดโค้ดไดรเวอร์ 16 บิต ส่วน far call ใช้ pointer ที่ `0x21cab` [บัญชีจุดเรียกและตัวเชื่อม](evidence/2026-12-12-bigi/coverage.json) |

ไบนารีอ้างอิงของ BIGI กับ HISCORE มีเค้าโครงหน่วยความจำของ runtime ใกล้เคียงกัน เช่น ต่าง 5 ไบต์ที่ address ของ arena กับตาราง IRQ1 และต่าง 4 ไบต์ที่ตาราง GrIP, setup กับ IRQ0 จึงใช้ฟังก์ชัน C ของ runtime, timer, fonts และ GrIP ร่วมกัน โดยเลือก offset ของเกมตอนคอมไพล์ แล้วลิงก์เฉพาะส่วนที่ BIGI เรียกจริง บิลด์ HISCORE ซ้ำด้วยซอร์สชุดนี้ได้ SHA-256 เดิม `f324b2cebcadd1a47bd5b8a132d5100cf2d3edaf576a520b784e35d6ae0d35bc` รุ่น BIGI เขียนลูปฉาก การเชื่อมสถานะและการปิดฉากใน `bigi_runtime.c` ตัวเชื่อมคำนวณฐานจาก EIP ก่อนเข้า C และคงรีจิสเตอร์ข้ามรูทีนที่ใช้สัญญาเรียกเดิม [runtime ของ BIGI](../tools/decomp/src/dos/bigi_runtime.c) · [ตัวเชื่อม](../tools/decomp/src/dos/bigi_runtime_abi.S) · [นิยามประกอบบิลด์](../tools/decomp/tools/bigi_runtime_patch.py) · [runtime ที่ใช้ร่วม](../tools/decomp/src/dos/hiscore_runtime.c) · [ผลทดสอบถดถอย HISCORE 28 กรณีกับ GrIP IRQ0 รอบนี้](evidence/2026-12-12-bigi-runtime/hiscore-regression.json) · [หลักฐาน HISCORE เดิม](2026-12-11-hiscore-closure.md)

## พฤติกรรมเสียงและหลักฐานระดับไบต์

บิลด์เสียงจาก `tools/wav-patch/hooks.S`, `wav.c` และ `solo.c` ที่ object offset `0x6c620` จัดวาง hook สำหรับ play, stop, volume, pause, resume และ poll จากผลลิงก์จริง การบิลด์ด้วย GCC 16.2.1 และ GNU Binutils 2.47 ให้ payload 1,052,883 ไบต์ SHA-256 `bd66670a4e2c485dc6a84500cb2bb343a3a35a3d49a4f852768e642a40bca07e` ตรงกับทุกไบต์ใน EXE ที่เตรียมเล่น WAV การอัปเดตเฟรมภายหลังเปลี่ยนปลายทางที่ท้าย hook poll เพื่อเข้าสู่ตัวจัดฉาก C [ซอร์สบิลด์](../tools/decomp/tools/bigi_audio_patch.py) · [พิกัด hook, แฮชซอร์สและไบต์](evidence/2026-12-12-bigi-audio/wav-build.json)

พารามิเตอร์ที่อ่านคือ DWORD แทร็กที่ `0x220ff` และ BYTE ระดับเสียงที่ `0x223b2` BIGI ส่ง card และ rate เป็นศูนย์เพื่อเลือก Sound Blaster Pro แบบ standalone ตัวอ่าน `TRACK19.WAV` ตรวจ RIFF, fmt PCM16 สเตอริโอที่ 44,100 Hz และ data แล้วเฉลี่ยเสียงซ้ายขวาลง PCM โมโน 8 บิตบนพอร์ต 220h, IRQ7, DMA1 อัตรา 22,222 Hz วงแหวน 16,384 ไบต์ แบ่งเติมครั้งละ 1,024 ไบต์ การเฟดตั้ง DAC ตามระดับเสียงของเกมโดยตรง

รูทีน `0x22d83` อ่านระดับเสียงเดิม เข้ารูทีนตรวจ retrace ที่ `0x692` ก่อนส่งระดับแต่ละค่าไปตัวรับ `0x222f5` ลดทีละสามจนติดลบ แล้วคืนระดับเดิมในหน่วยความจำและ ECX รูทีนรออ่านบิต 3 ของ 3DAh รอจนพบค่าสูงตามลำดับการตรวจของไบนารี การเรียกครั้งหนึ่งอาจจบภายใน retrace ปัจจุบันได้ รอบ C คืน condition flags ตามผลเปรียบเทียบค่าลบตัวสุดท้าย จากนั้นลูปหลักเรียก stop และส่งระดับเดิมคืน การอ่าน assembly ตรวจพบว่า CL คือค่าของตัวนับลูปหลังเรียก VGA helper ซึ่ง pseudo-C ของ Ghidra ระบุเป็น `extraout_CL` [assembly](evidence/2026-12-12-bigi-audio/fade.asm) · [REA ev_d5605ce13da386dff62bbca04b2ba0fa83fe2c9f9ea0d27f0bc332158b7a8ff7](evidence/2026-12-12-bigi-audio/fade.rea.json) · [ตัวเฟด C](../tools/decomp/src/dos/bigi_audio.c)

## ตัวตรวจและผล DOSBox

- **28 กรณี startup** วัดข้อมูลจริงก่อนเข้า scene สำหรับ drive, directory, version, config ที่สั้นหรือยาว, read-only, keymap, PIC, GrIP สี่แบบ, ขนาดจัดสรรสำรองสองระดับและ DOS 12 เมื่อจัดสรรไม่ได้ เทียบกับไบนารีอ้างอิง 25 กรณี อีกสามกรณีอ่าน EOF และข้อมูล root ผิดรูปโดยใช้ pointer ที่อยู่ในบัฟเฟอร์ ตรวจผล DOS ของอินพุต root เพิ่มเติมกับไบนารีจริงในชุดทดสอบ error [รายงานพร้อม snapshot และแพตช์เฉพาะการทดสอบ](evidence/2026-12-12-bigi-runtime/runtime-dosbox.json) · [ผลการทดสอบจาก parent DOS](2026-12-12-bigi-dosbox.md)
- **IRQ0 ทำงานใน DOSBox** อ่าน vector ผ่าน DPMI ก่อนติดตั้ง, ที่เฟรมแรกและก่อนออก ตรวจทั้งคีย์บอร์ด, เปิด game port ขณะไม่มีอุปกรณ์, GrIP จำลองแบบมีและไม่มีจอย เทียบกับอ้างอิงครบสี่แบบ ภายใต้ GrIP จำลอง IRQ ให้ปุ่ม A5h และสถานะ 4A5h ที่เฟรมแรก ระยะ PIT 16,835 ticks ในรอบคีย์บอร์ด/GrIP หากจำลองให้ DPMI get หรือ set ล้มครั้งแรก เกมใช้ handler เดิม `0x22dad` และคืน vector เดิมหลังออก ถ้าทั้งสองครั้งล้ม เกม C วางบล็อกเดิม 219 ไบต์คืน VGA แล้วจบด้วย DOS 10 และข้อความอธิบายในโหมดข้อความ [ผล 8 กรณีรวมแพตช์และพิกัดการวัด](evidence/2026-12-12-bigi-runtime/irq-dosbox.json)
- **การเฟดและ WAV** โพรบแทน VGA wait ด้วยเครื่องบันทึกเหตุการณ์ ส่งค่าตั้งต้นครบ 0–255 ตรวจลำดับ wait กับระดับเสียงจริงที่ส่ง, คลี่ค่า ECX, flags และ byte ที่คืนมา เทียบ 23,894 ไบต์ต่อชุด SHA-256 `d6ae1124795524a69987a99b37059baddc3f20fc6fb8416d7da7a546a692c2c9` เทียบทั้ง WAV ถูกต้อง, เปิดไฟล์ไม่ได้, หัวไฟล์ผิด, data สั้น, และ Sound Blaster ไม่พร้อม แต่ละกรณีตรวจ DOS 0 และเนื้อหา `WAVERROR.TXT` [รายงานบิลด์สุดท้าย](evidence/2026-12-12-bigi-audio/final-audio.json) · [ผลวัด DMA จาก TRACK19 จริง 1,024 ไบต์](evidence/2026-12-12-bigi-audio/dma.json)

ขอบเขตการทดสอบฮาร์ดแวร์คือ DOSBox Staging 0.83.1 และไดรเวอร์ GrIP จำลอง ยังไม่มีการวัดจากจอยพอร์ตเกมและอุปกรณ์เสียงบนเครื่อง DOS จริง

## รอบที่พบผลต่าง

1. บิลด์แยกเฉพาะการเฟด (`72c1dac3…`) บน runner เดิมได้ภาพ 110 จุดตรงทุกพิกเซลพร้อมเวลา แต่สั่งปิดเสียงเร็วกว่าต้นทาง 316 guest ticks หรือ 6 ตัวอย่าง ค่าของ 694,280 ตัวอย่างแรกตรงทั้งหมด บันทึกนี้เป็นการวัดเฉพาะผลของการเปลี่ยนรูทีนเฟด เวลาบน DOSBox ของบิลด์รวมอยู่ในรายงานฉาก [ผลและแฮช](evidence/2026-12-12-bigi-audio/fade-timing.json) · [ผลโพรบของบิลด์แยก](evidence/2026-12-12-bigi-audio/fade-and-errors.json)
2. บิลด์รวม `63ab45be…` เคยคืน DOS 2 เมื่อมีไฟล์ `ROOTS.DIR` ยาวศูนย์ไบต์ ส่วน BIGI เดิมคืน DOS 0 โดยออกจากทางเปลี่ยน directory เมื่อไม่ได้ asset root ปรับทางอ่านไฟล์ของ BIGI ให้ใช้การคืนก่อนเริ่มฉากในกรณีนี้ โดยจำกัด pointer ให้อยู่ในบัฟเฟอร์ ชุดทดสอบยืนยันไฟล์ว่าง หนึ่งไบต์ มีเฉพาะบรรทัดแรก และบรรทัดท้ายไม่มี CRLF
3. รอบแรกของโพรบ IRQ เปรียบเทียบบล็อกที่ A000:FA00 หลัง BIOS เปลี่ยนกลับ mode 03h แล้ว จึงพบแฮชต่างแม้ vector กับ DOS status ถูกต้อง แก้จุดจับไปที่ทางออกของลูปก่อนเรียก BIOS แล้วได้ 219 ไบต์ตรงกับข้อมูลก่อนเริ่มจริง ส่วนไฟล์ snapshot หลัง BIOS ระบุโหมด 03h ตามลำดับที่เกิดขึ้น โพรบ startup รุ่นแรกมี syntax error ในส่วนที่แยกตัวทดสอบใช้ร่วมกับ HISCORE แก้ unpack ในลูปก่อนรันชุดตรวจรับ

## ทำซ้ำ

ใช้ Python 3, GCC i386, GNU Binutils และ DOSBox ตามรุ่นข้างต้น เตรียมเกม WAV ด้วย `prepare-world-rally.pyz` และ ZIP เดิม กำหนด `game` เป็นรากที่มี `WorldRal/` กับ `wrf/` ตัวบิลด์บันทึกจุดเปลี่ยนใน `patch.json`, ไบนารีวิเคราะห์ใน `payload.elf` และ assembly ใน `payload.asm` ให้เก็บ `link` คู่กับ EXE สำหรับตัวตรวจที่อ่านพิกัด แมปครบจากอิมเมจเดียวด้วย SHA-256 ก่อนเริ่มโพรบ

```sh
game=.
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
out=$(mktemp -d)
python3 -B tools/decomp/tools/build_bigi.py "$game/WorldRal/BIGI/BIGI.EXE" "$out/BIGI.EXE" --report "$out/link"
python3 -B tools/decomp/tools/check_bigi_runtime_dosbox.py "$game" "$dosbox" "$out/BIGI.EXE" "$out/link" "$out/runtime"
python3 -B tools/decomp/tools/check_bigi_irq_dosbox.py "$game" "$dosbox" "$out/BIGI.EXE" "$out/link" "$out/irq"
python3 -B tools/decomp/tools/check_bigi_audio_dosbox.py "$game/WorldRal/BIGI/BIGI.EXE" "$out/BIGI.EXE" "$dosbox" "$out/audio"
python3 -B tools/decomp/tools/check_wav_dma.py "$game/WorldRal/SETUP/SETUP.EXE" "$game/wrf/MUSIC/TRACK19.WAV" "$dosbox" "$out/dma.json"
```

เพื่อทำซ้ำการวิเคราะห์ ใช้ `load_le` ใน `tools/decomp/tools/le_image.py` กับ EXE อ้างอิง แล้วเรียก `write_analysis_elf` ใน `tools/decomp/tools/audit_le_procedures.py` บนไดเรกทอรีว่าง จะได้ ELF ฐาน `0x10000` SHA-256 `7592099ded1f163575a8d3d68d56db498af695cfd6ce77414fa0d55fcdc3e399` รอบเสียงใช้ `objcopy --add-symbol bigi_music_fade=.text:0x22d83,global,function --add-symbol bigi_wait_status=.text:0x692,global,function` แล้วรัน `rea decompile ELF 0x32d83 --json` รอบ runtime เพิ่มชื่อ `bigi_setup=0x23597, bigi_irq0=0x22dad, bigi_arena=0x360, bigi_load_fonts=0x14814` ใน .text และเรียก `rea decompile ELF 0x33597 --json` ได้ SHA-256 ของ ELF `67fbc7a047fe04dfd111078b30ef0ffdd300beea9ee40859994d85037601b6c1` และ Evidence ID `ev_7ee5a456d00293c4b0f68385f843f234cbe480995e8356ac4476d76451ded54a` [หลักฐาน runtime](evidence/2026-12-12-bigi-runtime/setup.rea.json)
