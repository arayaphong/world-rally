# 1.3.10.1 · ย้ายการเริ่มและปิดรันไทม์ของ HISCORE เป็น C

10 ธันวาคม 2026 · `HISCORE.EXE`, PMODE/W, DPMI, `INT 31h`, arena, DOS exit · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [บันทึกตัวจัดลำดับฉาก](2026-12-10-hiscore-dispatch-c.md)

| ชุด | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ก่อนเปลี่ยนรันไทม์ | `204f069d9ed0b92385c6e95af6fe3abc29da4ccb46967003573ba2475602839d` |
| บิลด์ C รอบแรกที่ใช้ DOS interrupt แบบอินไลน์ | `5363ae98d1c4d5a77b36dca5ae41d0b75c9e0fd84ac8f440c0ed18201268b681` |
| บิลด์ C สุดท้ายที่ใช้ `dos_call` ร่วมกับตัวอ่านไฟล์ | `dd70d703334686171347a19b5c933cfe32ea63282b813a34a274429a23c243b9` |

## หลักฐานและสัญญาระหว่าง LE กับ C

คำถามคือรูทีนใดถือหน่วยความจำและส่งผลคืนให้ DOS ตัวโหลด MZ ของ PMODE/W โอนเข้าจุดเข้า LE `0x348` ซึ่งกระโดดไป `0x22b79` เพื่อเปิด interrupt ล้าง direction flag และตั้ง `ES=DS` ก่อนการเรียกครั้งแรก พิกัดด้านล่างเป็น offset ของ LE object 1 ส่วนที่อยู่ใน REA บวก `0x10000` ตัววิเคราะห์ใช้ ELF อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` และ ELF บิลด์ C `b40dee91a0a7e76fcbc9e7aeaf64f0ba2603f14b86cc89505e0480cb2094afc4` [assembly อ้างอิง](evidence/2026-12-10-hiscore-runtime/reference-sites.asm) · [assembly บิลด์ C](evidence/2026-12-10-hiscore-runtime/candidate-runtime.asm)

| รูทีน | หลักฐาน REA |
| --- | --- |
| อ้างอิง `0x365` เริ่ม DPMI | [`ev_efed208124769c600f8a042c09f0567c58c3e4f450524d98f157ea5d85f63f51`](evidence/2026-12-10-hiscore-runtime/reference-start.rea.json) |
| อ้างอิง `0x4d3` คืนหน่วยความจำ | [`ev_818d574da70d2190406596f6b66742360ee85692bd70e4986690c133746d7080`](evidence/2026-12-10-hiscore-runtime/reference-exit.rea.json) |
| C `0x150de0` เริ่มรันไทม์ | [`ev_3e84db10cc3728b46364e90b021b185a045b1ccaf55c88a8884431f2e84496c6`](evidence/2026-12-10-hiscore-runtime/candidate-start.rea.json) |
| C `0x150ef0` ปิดรันไทม์ | [`ev_e0732208ff5ea8f4bcda27403b932895f8c54cc09dd68fcf589d97041e245f00`](evidence/2026-12-10-hiscore-runtime/candidate-exit.rea.json) |

REA/Ghidra แจกแจงคำสั่งและขอบเขตรูทีนเริ่มต้นได้ แต่ผลถอดเป็น pseudocode ของ `0x365` ว่าง จึงยืนยันลำดับ เงื่อนไข และคู่รีจิสเตอร์ด้วย `objdump` รวมถึงตรวจผลจริงใน DOSBox [หลักฐาน REA จุดเริ่ม](evidence/2026-12-10-hiscore-runtime/reference-start.rea.json)

1. **เริ่มรันไทม์** ใช้ `INT 31h AX=0500h` ที่ `ES:EDI` ชี้ไป object offset `0x461` เพื่ออ่านขนาดบล็อกใหญ่สุด ใช้ `AX=0501h` ส่งขนาดเป็น `BX:CX` หาก CF ถูกตั้งให้ลอง `0x380000` และ `0x2e3800` ไบต์ตามลำดับ ค่า `BX:CX` ที่ได้กลับเก็บที่ `0x491` ส่วน handle `SI:DI` เก็บที่ `0x499` ค่า `0x495` คำนวณจากฐานบวกขนาดเดิมที่รายงานลบ 4 แม้จองได้จากขนาดสำรอง การอ่านฐานของ `CS` ผ่าน `AX=0006h` เก็บ `CX:DX` ที่ `0x49d` เพื่อใช้คำนวณที่อยู่ VGA ถ้าจองล้มเหลวทั้งสามครั้งให้ตั้ง `0x4a1` เป็น 2 เข้า text mode พิมพ์ `RAM not allocated` จาก `0x4bc` และส่งรหัส 12 ให้ DOS แล้วจบ บิลด์ C ตัดการเขียนค่าฐานชั่วคราวกับการอ่านฐาน `CS` ที่อ้างอิงเคยทำหลังจองล้มเหลว เพราะทางนี้จบโปรเซสทันที
2. **ปิดรันไทม์** เปิด interrupt เขียนศูนย์ที่ PIC master mask `0x21` และเรียก `INT 21h AX=0CFFh` ตามลำดับเดิม จากนั้นเรียกตัวปิดไดรเวอร์เสริมที่ `0x21e3d` ซึ่งคืนทันทีเมื่อ `0x21ccc` เป็นศูนย์ ใช้ `INT 31h AX=0502h` พร้อม handle จาก `0x499` คืนหน่วยความจำ แล้วอ่านสถานะที่ `0x22b75` ถ้าสถานะไม่เป็นศูนย์ให้ตั้ง text mode และพิมพ์ข้อความจากตารางตัวชี้ที่ `0x227bc` โดยเปลี่ยนตัวจบชั่วคราวเป็น `$` สำหรับ `INT 21h AH=09h` จากนั้นใช้ `AH=4Ch` ส่งสถานะใน `AL` ให้ DOS
3. **ABI** ตัวเชื่อม assembly หาฐานอ็อบเจ็กต์ด้วย `CALL`/`POP` แล้วหัก offset ของจุดกลับ จึงทำงานกับฐานที่ loader เลือก ทางเริ่มคืนสแตกด้วย `RET` ไป `0x22b82` ก่อนตรวจ `SETUP.CFG` ทางออกเป็นจุดรวมเดิม `0x22d45` ซึ่งรับทั้งผลจาก C และทางออกก่อนเปิดฉาก บริการโหลด MZ และการตั้ง register เริ่มต้นของ LE ยังเป็นหน้าที่ของ loader ทางผิดพลาดที่เปิดทรัพยากรไม่ได้ยังออกด้วยรหัสเฉพาะของตัวโหลด [ซอร์ส C](../tools/decomp/src/dos/hiscore_runtime.c) · [ABI](../tools/decomp/src/dos/hiscore_abi.S)

| Offset ของ LE | ก่อน | หลัง | ปลายทาง |
| --- | --- | --- | --- |
| `0x22b7d` | `E8 E3 D7 FD FF` | `E8 BF CC 12 00` | `CALL 0x14f841` เข้าตัวเชื่อม C สำหรับเริ่มรันไทม์ |
| `0x22d45` | `FB B0 00 E6 21` | `E9 0C CB 12 00` | `JMP 0x14f856` เข้าตัวเชื่อม C สำหรับปิดรันไทม์ |

ตัวบิลด์ตรวจ SHA-256 ของอินพุตและไบต์เดิมก่อนเขียน ผัง LE fixup 1,327 รายการเท่ากันสองฝั่ง จุดเข้าเก่า `0x365`, `0x4d3`, `0x5fc` และ `0x600` ถูกแทนในการเรียกเริ่มและปิดรันไทม์ตามปกติ บัญชีแยกรูทีนเดิมที่ยังอยู่ในไบนารีออกจากจุดเรียกที่ถูกเปลี่ยน [แพตช์](evidence/2026-12-10-hiscore-runtime/patch.json) · [รายงานตรวจไบนารี](evidence/2026-12-10-hiscore-runtime/coverage.json) · [บัญชีรูทีน](evidence/2026-12-10-hiscore-runtime/procedures.csv)

## ทำซ้ำและตรวจผล

รันจากรากโครงการที่มีชุด `WorldRal/` และ `wrf/` ที่เตรียมแล้ว ระบุไดเรกทอรีผลลัพธ์ใหม่ ใช้ GCC 16.2.1, Binutils 2.47, Python 3 กับ Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```bash
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/pmode-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

- `bin/HISCORE.EXE` และ `repeat/HISCORE.EXE` ตรงกันทุกไบต์ `bin/patch.json` เก็บตำแหน่งแพตช์และสัญลักษณ์ `coverage/` เก็บผลตรวจ LE
- `runtime/report.json` เทียบผลหกกรณี โปรแกรมรันตรงจาก text mode ออกด้วย DOS 7 เมื่อ config ถูกต้อง และด้วย DOS 1 เมื่อ config หายหรือผิดเวอร์ชัน เมื่อใช้ `STC/NOP` แทนคำสั่งจองในไฟล์ทดสอบทีละจุด ชุดอ้างอิงและ C ผ่านขนาดสำรองทั้งสองด้วย DOS 7 และออกด้วย DOS 12 เมื่อปฏิเสธครบทั้งสามครั้ง ข้อความตรงกันทุกคู่ โพรบในบิลด์ C ทดสอบ CF ของ `0502h` และบังคับจบด้วยรหัส 100 หาก DPMI คืนหน่วยความจำไม่สำเร็จ ชุดทดสอบที่ถึงทางคืนหน่วยความจำส่งสถานะปกติครบ [ผลรันรันไทม์](evidence/2026-12-10-hiscore-runtime/runtime-report.json)
- `release/report.json` เปิดเกมตามทางปกติ เลือก High Scores จาก START แล้วกด Escape `RALLY.EXE` รับรหัส `0` และเปิด START อีกครั้ง `lifecycle/report.json` เทียบหกเฟรมได้พิกเซลและ DAC ตรงกัน และยืนยันสถานะครบ 219 ไบต์กับไบต์ประกบ ภาพตรวจรับมาจาก framebuffer VGA 320×200 ที่โพรบจับตอนเห็น Escape ก่อนเฟดกลับ START [เส้นทางเมนู](evidence/2026-12-10-hiscore-runtime/release-report.json) · [ผลเปรียบเทียบเฟรมและสถานะ](evidence/2026-12-10-hiscore-runtime/lifecycle-report.json) · [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-runtime/before-escape-fade.png)
- `audio/report.json` ผ่านการเทียบ PCM สเตอริโอ จังหวะเริ่มและหยุดเพลงเทียบกับ VGA และกรณีไม่มี `TRACK16.WAV` ขอบเขตรันจริงของรอบนี้คือ DOSBox กับคีย์บอร์ดและ Sound Blaster Pro 2 ทางปิดไดรเวอร์อินพุตเสริมยังต้องทดสอบเมื่อเปิดอุปกรณ์นั้น [ผลเสียง](evidence/2026-12-10-hiscore-runtime/audio-report.json)
