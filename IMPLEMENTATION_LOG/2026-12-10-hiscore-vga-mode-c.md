# 1.3.10.5 · ย้ายการตรวจโหมด VGA ของ HISCORE เป็น C

10 ธันวาคม 2026 · `HISCORE.EXE`, VGA Mode 13h, BIOS `INT 10h`, DOS exit 7 · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ตัวจัดลำดับฉาก](2026-12-10-hiscore-dispatch-c.md) · [การเลือกไดเรกทอรี](2026-12-10-hiscore-directory-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ของข้อ 1.3.10.4 | `e36b2c873a8efcb2d22661e93279637390e8bb8d7badc9fa9c2957114ab52813` |
| บิลด์ C ของข้อ 1.3.10.5 | `438a042e29e2412db4e3e73b71221516edd2eafc27905c708f14b2143094cdf6` |

## พฤติกรรมและตำแหน่งในไบนารี

REA 6.10.1 กับ Ghidra 12.2 ตรวจรูทีน `0x10659` ผ่าน ELF อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` พิกัดใน ELF นี้บวก `0x10000` จาก LE object 1 ตรวจ assembly เพิ่มเติมเพราะ pseudocode อ้างอิงแสดงคำสั่ง BIOS แต่แสดงเงื่อนไข carry ขากลับไม่ครบ บิลด์ C ตรวจที่ `hiscore_run_scene` ใน ELF payload SHA-256 `9502396254d30eb982d16b827a8b7fef3247177300f89ff0f1cddf03c65e2cbb` [หลักฐาน REA สองบิลด์](evidence/2026-12-10-hiscore-vga-mode/video-mode.rea.json.gz)

| รูทีน | Evidence ID |
| --- | --- |
| LE `0x659` | `ev_a5af2ed380772197332878f27adbff7dbeef816eddb64ced24effecc8c576a0f` |
| C `0x150c48` | `ev_1b486c949140967a2bb849ae11d25edc85309c383dbf0dfde41a67dbd5f51e96` |

- รูทีนเดิมที่ `0x659` เก็บ AX เรียก BIOS `INT 10h AH=0Fh` แล้วเทียบ AL กับ `13h` จากนั้นคืน AX พร้อม CF=0 สำหรับ Mode 13h และ CF=1 สำหรับค่าที่เหลือ ผู้เรียกที่ `0x22bcc` บันทึกสถานะ 7 ไว้ที่ `0x22b75` หลังตรวจโหมด และใช้ carry ที่ `0x22bdb` เพื่อไปทางออก DOS หากโหมดผิด [assembly อ้างอิง](evidence/2026-12-10-hiscore-vga-mode/reference-sites.asm)
- ตัวจัดลำดับฉาก C ตรวจโหมดทันทีหลังโหลดฟอนต์ ตั้ง `AX=0F00h` ก่อนเรียก BIOS ใช้ AL เพียงไบต์เดียวและเก็บ ES ข้าม interrupt โดยแจ้งคอมไพเลอร์ว่า EBX และแฟล็กอาจเปลี่ยน ใช้ผลเปรียบเทียบเพื่อคืน DOS 7 หรือเตรียมฉากตามปกติ คำสั่ง BIOS ในบิลด์ C ที่ `0x150c5c` คือ `CD 10` และตัวเปรียบเทียบที่ `0x150c6a` คือ `3C 13` [ซอร์ส C](../tools/decomp/src/dos/hiscore_scene.c) · [assembly บิลด์ C](evidence/2026-12-10-hiscore-vga-mode/candidate-video-entry.asm)
- บิลด์ก่อนเรียกตัวเชื่อมที่ `0x14f88b` ผ่าน `E8 22 EC FF FF` ที่ `0x150c64` แล้วตัวเชื่อมเรียก LE `0x659` ด้วย `E8 C8 0D EB FF` ที่ `0x14f88c` บิลด์ใหม่ใช้คำสั่ง BIOS ในตัวจัดลำดับฉากโดยตรง คำสั่งที่ `0x22bc2` ซึ่งนำทางเข้าฉากไป C ยังเป็น `E9 59 CC 12 00` และ LE fixup เท่ากัน 1,327 รายการ [จุดเรียกใน payload](evidence/2026-12-10-hiscore-vga-mode/payload-call-sites.asm) · [รายงานแพตช์](evidence/2026-12-10-hiscore-vga-mode/patch.json) · [บัญชีรูทีน](evidence/2026-12-10-hiscore-vga-mode/procedures.csv)

## ทำซ้ำและตรวจผล DOSBox

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากโครงการที่มีชุดเกม WAV ใน `WorldRal/` และ `wrf/` ใช้ไดเรกทอรีผลลัพธ์ใหม่ [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```sh
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/vga-mode-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

- บิลด์ซ้ำได้ไฟล์ตรงกันทุกไบต์ ชุดรันไทม์ผ่าน 25 กรณี โหมด 03h มาจากการรันโดยตรงในหน้าข้อความ ส่วนโหมด 12h มาจากการตั้ง BIOS ในโพรบหลังอ่าน SETUP ก่อนเข้าโค้ดฉาก โพรบวัดค่าโหมดจาก BIOS แล้วบันทึกไว้ ทั้งสองบิลด์คืน DOS 7 พร้อมข้อความให้เปิดผ่าน RALLY สำหรับสองโหมดนี้ [โพรบ](../tools/decomp/tests/hiscore_setup_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_runtime_dosbox.py) · [ผลรันไทม์](evidence/2026-12-10-hiscore-vga-mode/runtime-report.json)
- ทางเมนูจริงให้ RALLY ตั้ง Mode 13h แล้วเรียก High Scores กด Escape เพื่อคืน DOS 0 และกลับ START ผลภาพและ DAC ตรงกันครบหกจุดตรวจ สถานะร่วม 219 ไบต์คืนได้ตามเดิม กรณีไฟล์คะแนนหายสร้างตาราง 512 ไบต์ตรงกับชุดอ้างอิง และเสียง PCM สเตอริโอกับจังหวะเริ่มและหยุดผ่านเกณฑ์ ภาพตรวจรับเป็น framebuffer VGA 320×200 ขณะตรวจพบ Escape ก่อนเฟด [เส้นทางเมนู](evidence/2026-12-10-hiscore-vga-mode/release-report.json) · [ภาพและสถานะ](evidence/2026-12-10-hiscore-vga-mode/lifecycle-report.json) · [สร้างตารางคะแนน](evidence/2026-12-10-hiscore-vga-mode/missing-score-report.json) · [ผลเสียง](evidence/2026-12-10-hiscore-vga-mode/audio-report.json) · [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-vga-mode/before-escape-fade.png)

บันทึกจอของ DOSBox ยืนยันการเข้า Mode 13h ที่ 320×200 ในทางเมนู ผลโหมด 12h มาจากค่าที่ BIOS ส่งให้โพรบก่อนฉากออกกลับ text mode [บันทึกโหมดจอ](evidence/2026-12-10-hiscore-vga-mode/dosbox-video.txt)

งานที่ยังอยู่ใน LE ของข้อ 1.3.10 รวมรูทีนวัดและตั้งจังหวะภาพที่ `0x233fe` และ `0x237c6` กับทางอุปกรณ์อินพุตเสริม [บัญชีความครอบคลุม](evidence/2026-12-10-hiscore-vga-mode/coverage.json)
