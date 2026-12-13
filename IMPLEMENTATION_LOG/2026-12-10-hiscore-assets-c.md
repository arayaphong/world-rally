# 1.3.10 · ย้ายตัวโหลดฟอนต์และภาพของ HISCORE เป็น C

10 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, `FONT8X82.COD`, `FLG_TILE.RAW`, `PORT16.RAW`, VGA, DOSBox · [แผนหลัก](MODERN_OS_PORT_PLAN.md) · [บัญชี LE ก่อนย้าย](2026-12-09-hiscore-score-audit.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` อ้างอิงจากชุด WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ก่อนเปลี่ยนตัวโหลด | `f855a36928ad8e8e565ef048189384a8a80916794d08d605b21c1528a356a616` |
| บิลด์ C หลังเปลี่ยนตัวโหลด | `832fcb2a64263e62208c43151b14532e746f098514ba3e10434b22ec2a7d0096` |
| ELF i386 สำหรับ REA อ้างอิง | `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` |
| ELF i386 สำหรับ REA บิลด์ C | `3d35017bf36b5bda5f10c07934098f387a2e1a1bd9c9778574b9f9608f5be4c0` |

## ตัวโหลดและพิกัด

ใช้ REA `batch_decompile` บน ELF ที่แมป LE object 1 ที่ `0x10000` และตรวจ assembly กับไฟล์ทรัพยากรจริง พิกัดในบันทึกเป็น object offset เพิ่ม `0x10000` เมื่อตามใน REA เก็บผลถอดโค้ด `ev_0d2b80c37a1572b3246345789a545871a6d11e58ef8c3e81d58d7b9e697be6c3` ของอ้างอิง และ `ev_60e4cd6b77055116a7fdaf87bb7c9fb36a91df2183c3521d9d52cae93d84d67a` ของบิลด์ C หลักฐาน REA มีเฉพาะระเบียนที่ใช้ในงานนี้ [REA อ้างอิง](evidence/2026-12-10-hiscore-assets/reference.rea.json) · [REA บิลด์ C](evidence/2026-12-10-hiscore-assets/candidate.rea.json) · [assembly](evidence/2026-12-10-hiscore-assets/reference-loaders.asm)

| จุดเรียก | ก่อน → หลัง | งานใน C |
| --- | --- | --- |
| `0x22bc2` | `E8 51 1C FF FF` → `E8 71 CC 12 00` | `hiscore_load_fonts` รับช่วง `0x14818` และตัวทำตาราง `0x1461c` สร้าง lookup 256 ช่องที่ `0x146b1` โดยอาศัยลำดับอักขระ 99 ไบต์ที่ `0x147b1` โหลด COD ตาม descriptor ขนาด 22 ไบต์ที่ `0x148cf` |
| `0x4e6f1` | `E8 D4 74 FF FF` → `E8 5A 11 10 00` | `hiscore_load_background` รับช่วง `0x45bca` โหลด `FLG_TILE.RAW` 8,992 ไบต์ที่ `0x46278` ตั้งตัวชี้บัฟเฟอร์ที่ `0x48598` ให้ชี้ `0x485bc` และตัวชี้คลื่นสี่ตัวให้ชี้ `0x45d8c` |
| `0x45a50` | `E8 D8 EE FF FF` → `E8 13 9E 10 00` | `hiscore_load_portraits` รับช่วง `0x4492d` จอง `PORT16.RAW` 4,384 ไบต์ต่อจากคะแนน ใช้ไบต์ 32–799 เป็นพาเลต และตั้งตัวชี้ธงกับ tile ขนาด 256 ไบต์จาก offset 800 |

ตำแหน่ง COD ทั้งห้าเริ่มที่ `0x14944`, `0x16f34`, `0x177d8`, `0x1ad90` และ `0x1bc54` ตามลำดับในตารางเดิม โปรแกรมอ่าน `FONT8X82.COD` 9,711 ไบต์, `FONT8X16.COD` 2,211 ไบต์, `FON16X16.COD` 13,748 ไบต์, `SPD16X16.COD` 3,779 ไบต์ และ `FNT32X32.COD` 21,310 ไบต์ ตัวโหลดใช้ขนาดไฟล์ของชุดเกมที่เตรียมไว้เป็นขอบเขตอ่านเข้าแต่ละตำแหน่ง ไฟล์ที่ขนาดต่างจากชุดนี้จบด้วยรหัส DOS 2 พร้อมชื่อไฟล์ การตรวจไบต์หลังขอบเขตใช้บัฟเฟอร์แยก ตัวโหลด RAW และ COD ใช้การเปิด อ่าน และปิดไฟล์โดยตรงผ่าน DOS พร้อมตัวเชื่อม ABI ที่รักษารีจิสเตอร์ของผู้เรียก [ซอร์ส C](../tools/decomp/src/dos/hiscore.c) · [ABI](../tools/decomp/src/dos/hiscore_abi.S) · [ไบต์แพตช์และตำแหน่งหลังบิลด์](evidence/2026-12-10-hiscore-assets/patch.json)

## ผล DOSBox

- โพรบหลังโหลด `PORT16.RAW` จับข้อมูลทั้ง 7 ไฟล์จากหน่วยความจำ DOSBox เทียบกับไฟล์บนดิสก์ ตรวจตารางแปลงอักขระ ตำแหน่ง tile 14 ตัว ขนาดที่จองใน arena และตัวชี้ฉากหลัง ทั้งสองบิลด์ให้ข้อมูลตรงกัน รวมภาพ VGA กับ DAC ทั้ง 6 จุดของกรณีนี้ และคืน DOS 0 ก่อน RALLY เปิด START [ผลตรวจทรัพยากร](evidence/2026-12-10-hiscore-assets/asset-report.json)
- เมื่อไม่มี `PORT16.RAW` ทั้งสองบิลด์แสดง `Could not open file` พร้อมพาธเดียวกันและคืน DOS 2 ตัวโหลด C ยังคืน DOS 2 พร้อมชื่อไฟล์เมื่อ `FLG_TILE.RAW` สั้น 1 ไบต์ หรือ `FONT8X82.COD` ยาว 2 ไบต์ [ผลตรวจไฟล์หายและผิดขนาด](evidence/2026-12-10-hiscore-assets/asset-errors.json)
- ชุดถดถอยเดิมผ่านทั้ง 6 กรณี รวมการเริ่มเกมจริงแล้วเลือก High Scores จาก START ตัวโหลดคะแนนยังแสดงผลตรงกันสำหรับไฟล์ 19 ไบต์และคืนสถานะ 219 ไบต์ครบ เพลง `TRACK16.WAV` ผ่านการเทียบสัญญาณ PCM และจังหวะบน VGA ซ้ำ [ผลถดถอย](evidence/2026-12-10-hiscore-assets/regression-summary.json) · [ผลเสียง](evidence/2026-12-10-hiscore-assets/audio-report.json)
- ภาพ 320×200 มาจาก framebuffer และพาเลต VGA ในเฟรมที่โพรบเห็น Escape ขณะตารางยังอ่านได้ ก่อนเริ่มเฟดกลับเมนู [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-assets/before-escape-fade.png)

บัญชีล่าสุดมีจุดเรียก 13 จุดและจุดเข้า 9 จุดที่เปลี่ยนไป C ตัวทำตารางอักขระถูกแทนพร้อมตัวเรียกอีกหนึ่งรายการ เหลือ LE ระดับฉาก 11 จุด รวมทางเริ่มและจบฉาก การล้างบัฟเฟอร์ภาพ และคัดสถานะข้าม EXE บริการ PIT/IRQ0 ยังอยู่ใน LE [บัญชีรายจุด](evidence/2026-12-10-hiscore-assets/procedures.csv) · [สรุปผลตรวจไบนารี](evidence/2026-12-10-hiscore-assets/coverage.json)

## ทำซ้ำ

ใช้ Python 3 พร้อม Pillow, GCC/Binutils, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากชุดเกมที่เตรียมแล้ว สคริปต์บิลด์สร้าง `HISCORE.EXE`, `patch.json` และ `payload.asm` ตัวตรวจรับไดเรกทอรีเอาต์พุตใหม่และเก็บ `report.json` กับจุดตรวจ VGA ในแต่ละคู่ทดสอบ [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ตัวตรวจ DOSBox](../tools/decomp/tools/check_hiscore_dosbox.py) · [ตัวตรวจบัญชี LE](../tools/decomp/tools/audit_hiscore_coverage.py)

```bash
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
out=build/hiscore/assets-repro
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE "$out/bin"
exe="$out/bin/HISCORE.EXE"
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/assets" --case assets
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/errors" --asset-errors
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/regression"
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/partial" --case partial-record
python3 -B tools/decomp/tools/check_hiscore_dosbox_audio.py . "$dosbox" "$exe" "$out/audio"
python3 -B tools/decomp/tools/audit_hiscore_coverage.py WorldRal/HISCORE/HISCORE.EXE \
  "$exe" "$out/bin/patch.json" "$out/coverage"
```
