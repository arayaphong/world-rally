# 1.3.10 · ย้ายสถานะเข้า–ออกฉากและล้างภาพของ HISCORE เป็น C

10 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, VGA Mode 13h, 64,000 bytes, 219 bytes, `RALLY.EXE`, DOSBox · [แผนหลัก](MODERN_OS_PORT_PLAN.md) · [งานตัวโหลดทรัพยากรก่อนหน้า](2026-12-10-hiscore-assets-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุด WAV อ้างอิง | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ก่อนย้ายส่วนเข้า–ออก | `832fcb2a64263e62208c43151b14532e746f098514ba3e10434b22ec2a7d0096` |
| บิลด์ C หลังย้ายส่วนเข้า–ออก | `0809198ecdcd3ab3f6c15c4d558bee7b3cb24c57eb6125ed395564b9f25be48e` |
| ELF i386 สำหรับ REA อ้างอิง | `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` |
| ELF i386 สำหรับ REA บิลด์ C | `305a926795bbb5026f5915f243761d285d4fc322bc8c44f4275b1e5b35caebff` |

## ทางเรียกและผลข้างเคียง

ใช้ REA `batch_decompile` บน LE object 1 ที่แมปเป็น ELF ที่ฐาน `0x10000` แล้วตรวจคำสั่งจริงและผู้เรียกด้วย `objdump` ตำแหน่งในตารางเป็น object offset ผล REA ของอ้างอิงคือ `ev_0db439dfd972454e88f3a9a1596974802644b2aec512ad83ac6cd44a9d455f4b` และของบิลด์ C คือ `ev_9237cd59e060ce1e1aa5c999033efcd57e69a066fc3eed1073cae04fe61e679e` [REA อ้างอิง](evidence/2026-12-10-hiscore-lifecycle/reference.rea.json) · [REA บิลด์ C](evidence/2026-12-10-hiscore-lifecycle/candidate.rea.json) · [assembly](evidence/2026-12-10-hiscore-lifecycle/reference-sites.asm)

| จุดเรียก | ไบต์ก่อน → หลัง | พฤติกรรมที่ย้าย |
| --- | --- | --- |
| `0x4e69c` | `E8 48 5C FD FF` → `E8 59 12 10 00` | `hiscore_begin_scene` รับงานจาก `0x242e9` และคำสั่งเตรียมฉาก อ่านข้อมูล 219 ไบต์จาก VGA offset 64,000 เข้า `0x2420e` ตั้งสถานะ retrace ที่ `0x22` เป็นศูนย์ ล้าง VGA 64,000 ไบต์ แล้วตั้งแทร็ก 16 ตัวชี้เฟรม และตัวชี้ arena |
| `0x4e70b` | `E8 CB FE FF FF` → `E8 02 12 10 00` | `hiscore_clear_frame` รับงานจาก `0x4e5db` ล้างบัฟเฟอร์ภาพ RAM 64,000 ไบต์ผ่านตัวชี้ `0x984` หลังส่งภาพ VGA และก่อนวาดฉากหลังของเฟรมถัดไป |
| `0x4e71f` | `E8 EB 5B FD FF` → `E8 06 12 10 00` | `hiscore_end_scene` รับงานจาก `0x2430f` และคำสั่งจบฉาก เขียนสถานะ 219 ไบต์กลับตำแหน่ง VGA เดิม ตั้ง `0x22cf1` เป็น 1 และ `0x22cef` เป็น 0 |

ฐาน VGA คำนวณจาก `0xa0000` ลบค่าปรับฐานของ PMODE/W ที่ `0x49d` เหมือนทางส่งภาพเดิม C ใช้ volatile access กับข้อมูล VGA และใช้ `REP STOSD` ผ่าน inline assembly สำหรับล้างทั้ง VGA และ RAM ที่ขนาดเท่ากัน ตัวเชื่อมเข้า C จากตัวจัดลำดับคำสั่งของ LE ที่ตั้ง ES ให้ตรงกับ DS และเคลียร์ DF ตัวชี้เฟรมเริ่มที่ `image + 0x1608` และ arena เริ่มจากตัวชี้ที่ `0x491` ทั้งสองตัวถูกตั้งก่อนตัวโหลดฉากใช้งาน

ตัวบิลด์ใช้ short jump ที่ `0x4e6a1` → `0x4e6bf`, `0x4e6d3` → `0x4e6f1` และ `0x4e724` → `0x4e732` เพื่อข้ามคำสั่งที่ C ทำแล้ว ช่วงที่กระโดดข้ามยังมี fixup ของ LE อยู่ ผัง fixup ทั้ง 1,327 รายการตรงกัน การตั้งตัวชี้ก่อนเขียนพาเลตดำเป็นลำดับใหม่ภายในงานเตรียมฉาก ฟอนต์ถูกโหลดก่อนเข้าฉาก แล้วจึงล้าง VGA เขียน DAC โหลดภาพ และเริ่มเฟดเข้าตามลำดับเดิม [C](../tools/decomp/src/dos/hiscore.c) · [ABI](../tools/decomp/src/dos/hiscore_abi.S) · [รายละเอียดแพตช์](evidence/2026-12-10-hiscore-lifecycle/patch.json)

## ตรวจใน DOSBox

- โพรบเตรียม VGA ด้วยค่าไม่เป็นศูนย์ แล้วใส่ข้อมูลไล่ค่า 219 ไบต์ที่ VGA offset 64,000 พร้อมไบต์ทดสอบที่อยู่ถัดไปสองไบต์ หลังเข้า High Scores โพรบยืนยันว่า VGA เฟรมหลักเป็นศูนย์ครบ 64,000 ไบต์ สถานะถูกคัดเข้า RAM ครบ และไบต์ข้างเคียงตรงกับที่ตั้งไว้
- โพรบเติมบัฟเฟอร์ RAM ด้วยค่าที่ไม่เป็นศูนย์ก่อนเรียกล้างเฟรมจริง ตรวจผลเป็นศูนย์ครบ 64,000 ไบต์และทดสอบไบต์ประกบทั้งสองขอบ ก่อนออกจาก High Scores โพรบเขียนทับเฉพาะบล็อก VGA เพื่อบังคับให้ทางออกต้องคืนจาก RAM แล้วตรวจข้อมูล 219 ไบต์เดิมและไบต์ทดสอบถัดไปอีกสองไบต์ โพรบคืนข้อมูล RALLY จริงหลังเก็บผล
- ทั้งสองบิลด์ให้ค่าเท่ากันทั้งสี่จุดตรวจหน่วยความจำ และภาพ VGA กับ DAC ตรงกัน 6 จุด RALLY รับ DOS 0 และกลับ START ทั้งสองบิลด์ กรณีไฟล์คะแนน 19 ไบต์ยืนยันเพิ่มเติมว่าบล็อกสถานะจริงที่บันทึกตอนเข้าเท่ากับบล็อกที่คืนก่อนกลับเมนู [ผลโพรบเข้า–ออกฉาก](evidence/2026-12-10-hiscore-lifecycle/lifecycle-report.json) · [ผลไฟล์คะแนน 19 ไบต์](evidence/2026-12-10-hiscore-lifecycle/short-score-report.json)
- ชุดถดถอยหลักผ่านทั้ง 6 กรณี รวมการเปิดเกมและกลับ START ผ่านเมนูจริง ชุดตัวโหลดทรัพยากรผ่านซ้ำครบ 7 ไฟล์ และเสียง `TRACK16.WAV` ผ่านเกณฑ์รูปคลื่น PCM กับจังหวะเฟรม VGA [ผลถดถอย](evidence/2026-12-10-hiscore-lifecycle/regression-summary.json) · [ผลเสียง](evidence/2026-12-10-hiscore-lifecycle/audio-report.json)

สถานะ 1.3.10 ยังเปิดอยู่ บัญชีระบุทางเรียกที่เปลี่ยนไป C 16 จุดและจุดเข้าที่แทนด้วย C 9 จุด รวมจุดตั้งตาราง glyph ที่แทนพร้อมผู้เรียกอีกหนึ่งรายการ งานระดับฉากที่ยังใช้ LE 8 จุดรวมการเรียงลำดับคำสั่ง การตั้งค่าฉาก และการจับเวลา ทาง PIT/IRQ0 กับงาน DOS/DPMI ยังอยู่ใน LE [บัญชีรายจุด](evidence/2026-12-10-hiscore-lifecycle/procedures.csv) · [สรุปจุดเรียกและจุดกระโดด](evidence/2026-12-10-hiscore-lifecycle/coverage.json)

## ทำซ้ำ

ใช้ Python 3 และ Pillow, GCC/Binutils, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากชุดเกม WAV ที่เตรียมแล้ว ให้ใช้ไดเรกทอรีผลลัพธ์ใหม่ ตัวตรวจเลือก High Scores ผ่านเมนู START จับข้อมูลจาก PMODE/W guest และป้อน Escape เพื่อตรวจการกลับ START [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ตัวตรวจ DOSBox](../tools/decomp/tools/check_hiscore_dosbox.py) · [โพรบ](../tools/decomp/tests/hiscore_probe.S)

```bash
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
out=build/hiscore/lifecycle-repro
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE "$out/bin"
exe="$out/bin/HISCORE.EXE"
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/lifecycle" --case lifecycle
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/partial" --case partial-record
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/regression"
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/assets" --case assets
python3 -B tools/decomp/tools/check_hiscore_dosbox_audio.py . "$dosbox" "$exe" "$out/audio"
python3 -B tools/decomp/tools/audit_hiscore_coverage.py WorldRal/HISCORE/HISCORE.EXE \
  "$exe" "$out/bin/patch.json" "$out/coverage"
```

ภาพตรวจรับจับจาก VGA จริง 320×200 ณ จุดที่ guest เห็น Escape ก่อนเริ่มเฟดออก ซึ่งยังอ่านตารางคะแนนได้ [ภาพก่อนเฟดกลับ START](evidence/2026-12-10-hiscore-lifecycle/before-escape-fade.png)
