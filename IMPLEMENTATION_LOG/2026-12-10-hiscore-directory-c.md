# 1.3.10.4 · ย้ายรูทีนเลือกไดรฟ์และเปลี่ยนไดเรกทอรีของ HISCORE เป็น C

10 ธันวาคม 2026 · `HISCORE.EXE`, `ROOTS.DIR`, `HISCORE.DAT`, `INT 21h`, drive select, CHDIR · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ตัวอ่าน ROOTS.DIR](2026-12-10-hiscore-roots-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ของข้อ 1.3.10.3 | `ddcacc436897994333fdd952546daa1e3d69502431c3f22d4cf878b02f501eeb` |
| บิลด์ C ของข้อ 1.3.10.4 | `e36b2c873a8efcb2d22661e93279637390e8bb8d7badc9fa9c2957114ab52813` |

## พฤติกรรมที่พบ

REA 6.10.1 กับ Ghidra 12.2 ตรวจ ELF อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` ที่ `0x334fc` และ `0x3352d` พิกัดใน ELF บวก `0x10000` จาก offset ของ LE object 1 เทียบ assembly เพื่อยืนยันค่า AH, DL และเงื่อนไข carry เพราะ pseudocode ผูกแฟล็กข้าม DOS interrupt ไม่ครบ วิเคราะห์ `hiscore_directory` ที่ `0x150def` ใน ELF payload SHA-256 `9982ad24b65bc6f3d4f4f3d2eaa30cb57a33f28f45dce08f2b38d8abba25dda6` [หลักฐาน REA](evidence/2026-12-10-hiscore-directory/directory.rea.json.gz) · [assembly อ้างอิง](evidence/2026-12-10-hiscore-directory/reference-sites.asm) · [assembly บิลด์ C](evidence/2026-12-10-hiscore-directory/candidate-directory.asm)

| พิกัด | Evidence ID |
| --- | --- |
| LE `0x234fc` เลือกไดเรกทอรีก่อนเข้า High Scores | `ev_468e72d87b49a54a8b113125f2c17262b83db85fbe5f05185691d4ec365be882` |
| LE `0x2352d` สลับไดเรกทอรีตอนโหลดคะแนน | `ev_76f7cbc7fe008b0acf84d18090fa5e953b4ae191f7e60bef02711c3889179fd4` |
| LE `0x22098` และ `0x220f8` จุดเรียกย่อยที่มีคำสั่ง `RET` | `ev_03209e75899b2e86b5c4a6a24923639c0e8bad1c78b9ff9c857b0fda45694cb1`, `ev_c619712933087b16e42bb0dc7624ae83b0cc1a6746fc0ddc8bb2b3189096832b` |
| C `0x150def` | `ev_3c85a6d0de9428e38b70cf31d7c46ae13a333f24dcd513614c30e34395066d9a` |

- ทั้งสองรูทีนคำนวณหมายเลขไดรฟ์จากอักขระแรกของพาธด้วยการลบ `'A'` ในรีจิสเตอร์ 8 บิต แล้วลบ 32 เพิ่มเมื่อผลเทียบแบบ signed มากกว่า 26 ส่งหมายเลขใน DL ให้ DOS `AH=0Eh` จากนั้นใช้พาธเดิมที่ `DS:EDX` กับ DOS `AH=3Bh` ผลเดิมส่งผ่าน carry จาก `CHDIR`
- ทางเข้า `0x234fc` เลือกไดรฟ์ก่อนตรวจสถานะ signed ที่ `0x22b75` เมื่อสถานะตั้งแต่ 20 ขึ้นไปให้คืน carry โดยข้าม `CHDIR` จุดเรียกย่อยสองจุดเป็น `RET` ในไบนารี WAV ที่ตรวจ ทางโหลดคะแนนใช้ `0x2352d` ซึ่งเรียก `CHDIR` ทุกครั้ง ผู้เรียกฝั่งโหลดคะแนนเดิมเดินหน้าต่อหลังเปลี่ยนไดเรกทอรีทั้งสองครั้ง
- `hiscore_directory` ใช้ `dos_call` ร่วมกับรูทีน DOS อื่น ตัวอ่าน SETUP ส่งสถานะจริงเข้าฟังก์ชันและใช้ผลคืนเพื่อป้อน carry ผ่านตัวเชื่อมเดิม ตัวอ่านคะแนนส่งสถานะศูนย์ให้ `CHDIR` ทำงานทั้งตอนเข้าไดเรกทอรีโปรแกรมและกลับไดเรกทอรีทรัพยากร [ซอร์สรันไทม์](../tools/decomp/src/dos/hiscore_runtime.c) · [ตัวอ่านคะแนน](../tools/decomp/src/dos/hiscore.c)

## จุดเรียกที่เปลี่ยนใน payload

| ผู้เรียก | บิลด์ 1.3.10.3 | บิลด์ 1.3.10.4 |
| --- | --- | --- |
| ตั้งไดเรกทอรีทรัพยากรตอนเข้า | `0x150fbf E8 C7 E8 FF FF` ไปตัวเชื่อมที่เรียก LE `0x234fc` | `0x150ff7 E8 F3 FD FF FF` ไป C `0x150def` |
| เข้าไดเรกทอรีโปรแกรมเพื่ออ่านคะแนน | `0x14fa8f E8 54 FE FF FF` ไปตัวเชื่อมที่เรียก LE `0x2352d` | `0x14fa6c E8 7E 13 00 00` ไป C `0x150def` |
| กลับไดเรกทอรีทรัพยากรหลังอ่านคะแนน | `0x14fbaa E9 39 FD FF FF` ไปตัวเชื่อมเดิม | `0x14fb80 E8 6A 12 00 00` ไป C `0x150def` |

CALL ของตัวอ่าน SETUP ที่ `0x22b99` ยังคงใช้ `E8 CB CC 12 00` เพื่อเข้าตัวเชื่อมที่ `0x14f869` จำนวน LE fixup ยังเป็น 1,327 รายการ บัญชีระบุจุด `0x234fc` และ `0x2352d` เป็นรูทีนที่ C รับช่วงแล้ว [assembly จุดเรียก](evidence/2026-12-10-hiscore-directory/payload-call-sites.asm) · [รายงานแพตช์](evidence/2026-12-10-hiscore-directory/patch.json) · [บัญชีรูทีน](evidence/2026-12-10-hiscore-directory/procedures.csv)

## ทำซ้ำและผลตรวจ DOSBox

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากโครงการที่มีชุดเกม WAV ใน `WorldRal/` และ `wrf/` เลือกไดเรกทอรีผลลัพธ์ใหม่ [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```sh
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/directory-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

- บิลด์สองครั้งได้ไฟล์ตรงกันทั้งหมด ชุดรันไทม์ผ่าน 24 กรณี โพรบบันทึก carry และถาม DOS `AH=19h` กับ `AH=47h` เพื่ออ่านไดรฟ์และไดเรกทอรีที่ใช้อยู่ทันทีหลังตัวอ่านคืนค่า [โพรบ](../tools/decomp/tests/hiscore_setup_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_runtime_dosbox.py) · [ผลรันไทม์](evidence/2026-12-10-hiscore-directory/runtime-report.json)
- ชุดข้ามไดรฟ์เปิดจาก C และเมานต์ทรัพยากรแยกที่ E พาธ `e:\WRF\` เลือก E และเข้า `WRF` ได้ทั้งสถานะ 0 และสถานะ 19 พาธ `e:\ABSENT` และสถานะ 20 ให้ carry เป็น 1 โดย E ยังคงเป็นไดรฟ์ใช้งานและไดเรกทอรียังคงอยู่ที่ราก โพรบคืนสถานะที่ฉีดก่อนส่งกลับให้ตัวเรียกเพื่อให้แยกผลของการเปลี่ยนไดเรกทอรีออกจากข้อความทางออก DOS
- เปิด High Scores จาก START โดยใช้ไฟล์คะแนนเดิม แล้วกด Escape กลับ START การทดสอบอีกชุดเริ่มโดยไม่มีไฟล์คะแนนและยืนยันว่าเกมสร้างตาราง 512 ไบต์ในไดเรกทอรีโปรแกรม ภาพและ DAC ในจุดตรวจตรงกับชุดอ้างอิง ตรวจบล็อกสถานะ 219 ไบต์ และผ่านเกณฑ์เสียง PCM สเตอริโอกับจังหวะเริ่มและหยุดเพลง ภาพ VGA 320×200 จับจาก framebuffer ตอนพบ Escape ก่อนเริ่มเฟด [เส้นทางเมนู](evidence/2026-12-10-hiscore-directory/release-report.json) · [กรณีสร้างตาราง](evidence/2026-12-10-hiscore-directory/missing-score-report.json) · [ภาพและสถานะ](evidence/2026-12-10-hiscore-directory/lifecycle-report.json) · [ผลเสียง](evidence/2026-12-10-hiscore-directory/audio-report.json) · [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-directory/before-escape-fade.png)

ข้อ 1.3.10 ยังมีรูทีนตรวจโหมด VGA รูทีนตั้งจังหวะภาพ และทางอินพุตเสริมใน LE [บัญชีความครอบคลุม](evidence/2026-12-10-hiscore-directory/coverage.json)
