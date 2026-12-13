# 1.3.10 · ย้ายตัวจัดลำดับฉาก HISCORE เป็น C

10 ธันวาคม 2026 · คำค้น `HISCORE.EXE`, `RALLY.EXE`, Mode 13h, frame loop, PIT/IRQ0, `TRACK16.WAV` · [แผนหลัก](MODERN_OS_PORT_PLAN.md) · [งาน PIT/IRQ0 ก่อนหน้า](2026-12-10-hiscore-timer-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` อ้างอิงจากชุด WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ก่อนย้ายตัวจัดลำดับ | `b4800c3cec9ef7050178f847dffe7998e07c5c74a13c9431551a57ed11b54791` |
| บิลด์ C หลังย้ายตัวจัดลำดับ | `204f069d9ed0b92385c6e95af6fe3abc29da4ccb46967003573ba2475602839d` |
| ELF i386 สำหรับ REA อ้างอิง | `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` |
| ELF i386 สำหรับ REA บิลด์ C | `a30d29b907f56554a12653e7f961bb5fb60a82503c5484587e87b6a52c3dad6b` |

## ทางเดินของฉาก

ใช้ REA ถอด `0x22b79`, `0x4e69c`, `0x4e701`, `0x45a4a` และบริการที่เกี่ยวข้องบน ELF ที่แมป LE object 1 ที่ฐาน `0x10000` จากนั้นยืนยันขอบเขตคำสั่งและเงื่อนไขด้วย `objdump` ผล REA อ้างอิงคือ `ev_fdb55dbfb3b9ed722703b4e8a0f84912d100540934fcdcc8dee3c79e439bd7da` และผลบิลด์ C คือ `ev_0d610d63736ec0f7b6d84a5bf4a20bcc8dd13814b000befa1b5edfca9142dc08` พิกัดในบันทึกเป็น LE object offset [REA อ้างอิง](evidence/2026-12-10-hiscore-dispatch/reference.rea.json) · [REA บิลด์ C](evidence/2026-12-10-hiscore-dispatch/candidate.rea.json) · [assembly อ้างอิง](evidence/2026-12-10-hiscore-dispatch/reference-sites.asm)

เปลี่ยน CALL ที่ `0x22bc2` จาก `E8 51 1C FF FF` เป็น `E9 59 CC 12 00` เข้าตัวเชื่อม `hiscore_run_scene_abi` ที่ `0x14f820` หลัง LE ตรวจ `SETUP.CFG` ตัวเชื่อมส่งฐานภาพกับตำแหน่ง IRQ0 ให้ C เมื่อ C จบงาน ตัวเชื่อมส่งต่อไปทางคืนทรัพยากร PMODE/W และออกจาก DOS ที่ `0x22d45` สถานะคืนใช้ช่องเดิม `0x22b75` ผัง fixup 1,327 รายการตรงกับอ้างอิง ตัวบิลด์ยกเลิกแพตช์ราย CALL ภายในชุดจัดลำดับเก่าหลังเปลี่ยนทางเข้าหลัก [ซอร์สจัดลำดับ](../tools/decomp/src/dos/hiscore_scene.c) · [ABI](../tools/decomp/src/dos/hiscore_abi.S) · [แพตช์จริง](evidence/2026-12-10-hiscore-dispatch/patch.json)

1. โหลดฟอนต์และตรวจโหมด VGA 13h ที่ RALLY ส่งต่อมา คำสั่ง BIOS AH=`0Fh` ที่ `0x659` อ่านโหมดปัจจุบัน หากโหมดไม่ตรงจะคืนสถานะ 7 ผ่านทางออกของ DOS เดิม
2. รับบล็อกสถานะ 219 ไบต์แล้วเตรียม VGA พาเลตดำ ฉากหลัง คะแนน และแผ่นภาพ ประกอบหน้าคะแนน ทำดัชนีแถว และเริ่มเฟดเข้า ล้างตารางคีย์ 128 ไบต์ก่อนจัด PIC mask และเริ่มเพลง
3. ติดตั้ง PIT/IRQ0 รอ tick ตั้งต้นสองครั้ง แล้ววนเฟรมด้วยลำดับ รอ tick → WAV poll → อัปเดตพาเลต → ส่งภาพขึ้น VGA → ล้างเฟรม RAM → วาดฉากหลัง → อัปเดตหน้าคะแนน เมื่อ `hiscore_update` ส่งผลจบฉากให้คัดสถานะคืนและตั้งธงออก ลูปอ่านธงจบและธงทำซ้ำจากหน่วยความจำทุกครั้ง
4. คืนตัวจับเวลา ก่อนเฟดและหยุด WAV พร้อมคืนระดับเสียงที่ตั้งไว้ หากมีธงทำซ้ำให้เริ่มฉากอีกครั้ง เมื่อจบทางปกติให้สถานะ DOS เป็น 0 ฟังก์ชัน CD init/close ของอ้างอิง WAV ที่ `0x22098` และ `0x220f8` มีคำสั่ง `RET` อยู่ที่จุดเข้า

บริการ LE ที่ C ยังเรียกมีการตรวจ VGA ผ่าน BIOS การติดตั้ง IRQ0 สำรองเมื่อ DPMI ปฏิเสธ การสอบเทียบ joystick และการพ้น retrace แบบแยก ตัวเชื่อมสำรองรักษารีจิสเตอร์ก่อนเรียกตัวจับเวลาเก่าเนื่องจากรูทีน `0x757` เขียน `BX` เส้นทางคีย์บอร์ดกับ Sound Blaster Pro 2 เป็นขอบเขตของการตรวจ DOSBox รอบนี้ [บัญชีทางเรียก](evidence/2026-12-10-hiscore-dispatch/procedures.csv) · [ผลตรวจไบนารี](evidence/2026-12-10-hiscore-dispatch/coverage.json)

## ทำซ้ำใน DOSBox

ใช้ GCC/Binutils, Python 3 กับ Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 จากรากชุดเกม WAV ที่เตรียมแล้ว ให้บิลด์และทดสอบในไดเรกทอรีใหม่ กรณีโพรบของบิลด์ C ใช้ `patch.json` ข้าง EXE ตรวจ SHA-256 แล้วใช้ `objdump` หา `CALL` หรือ tail `JMP` ไปยังฟังก์ชัน C ที่เกี่ยวข้อง โพรบอ้างอิงยังจับที่จุด LE เดิม ตัวเชื่อมโพรบส่งอาร์กิวเมนต์และคงผลคืนตาม ABI ของทั้งสองฝั่ง ชุดรันเมนูจริงใช้ `HISCORE.EXE` โดยตรง [ตัวบิลด์](../tools/decomp/tools/build_hiscore.py) · [ตัวตรวจเมนูและภาพ](../tools/decomp/tools/check_hiscore_dosbox.py) · [ตัวตรวจเสียง](../tools/decomp/tools/check_hiscore_dosbox_audio.py)

```bash
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
out=build/hiscore/dispatch-repro
python3 -B tools/decomp/tools/build_hiscore.py WorldRal/HISCORE/HISCORE.EXE "$out/bin"
exe="$out/bin/HISCORE.EXE"
for check in release lifecycle timer keyboard assets partial-record; do
  python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/$check" --case "$check" || exit
done
python3 -B tools/decomp/tools/check_hiscore_dosbox.py . "$dosbox" "$exe" "$out/asset-errors" --asset-errors
python3 -B tools/decomp/tools/check_hiscore_dosbox_audio.py . "$dosbox" "$exe" "$out/audio"
python3 -B tools/decomp/tools/audit_hiscore_coverage.py WorldRal/HISCORE/HISCORE.EXE \
  "$exe" "$out/bin/patch.json" "$out/coverage"
```

## ผลตรวจรับ

- บิลด์ซ้ำจากอินพุตเดียวกันได้ EXE ตรงกันทุกไบต์ เปิด High Scores จากเมนู `RALLY.EXE` แล้วกด Escape ได้สถานะ DOS `0` และกลับ START โดยชุดสถานะของโปรแกรมลูกตรงกับอ้างอิง [ผลรันจากเมนู](evidence/2026-12-10-hiscore-dispatch/release-report.json)
- ภาพที่ตรวจหกเฟรมตรงกับอ้างอิงทั้งพิกเซลและพาเลต โพรบตรวจการล้างบัฟเฟอร์ 64,000 ไบต์และการคืนสถานะ 219 ไบต์ผ่าน รวมไบต์เฝ้าขอบที่ขนาบทั้งสองบัฟเฟอร์ ภาพตรวจรับมาจาก VGA 320×200 ตอนรับ Escape ก่อนเฟดกลับ START [ผลตรวจบัฟเฟอร์และเฟรม](evidence/2026-12-10-hiscore-dispatch/lifecycle-report.json) · [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-dispatch/before-escape-fade.png)
- เวกเตอร์และสถานะ PIT กลับค่าเดิมหลังออก นาฬิกา BIOS เดินระหว่างฉาก หน้าที่สองเริ่มที่เฟรม 747 เทียบกับ 749 ของอ้างอิง อยู่ในเกณฑ์ชุดทดสอบ [ผลตรวจ IRQ0](evidence/2026-12-10-hiscore-dispatch/timer-report.json)
- คำสั่งเริ่มเพลงมาก่อนภาพสว่าง 7 เฟรม และสั่งหยุด 9 เฟรมหลังเริ่มเฟดเสียง ตรงกับอ้างอิง สัญญาณ PCM สเตอริโอที่จับได้ต่างจากอ้างอิงประมาณ 8.24 มิลลิวินาทีที่จุดเริ่มและ −1.88 มิลลิวินาทีที่จุดหยุด เมื่อวัดเทียบภาพ เมื่อถอด `TRACK16.WAV` ผลจับเสียงเป็นศูนย์ [ผลเทียบเสียง](evidence/2026-12-10-hiscore-dispatch/audio-report.json)
- กรณีคีย์บอร์ด ชุดภาพ และระเบียนคะแนนที่สั้นผ่านการเทียบกับอ้างอิง กรณีแผ่นภาพหาย ฉากหลังสั้น และฟอนต์เกินขนาดแสดงชื่อไฟล์และส่งรหัส DOS `2` [คีย์บอร์ด](evidence/2026-12-10-hiscore-dispatch/keyboard-report.json) · [ทรัพยากร](evidence/2026-12-10-hiscore-dispatch/asset-report.json) · [ระเบียนคะแนน](evidence/2026-12-10-hiscore-dispatch/short-score-report.json) · [ข้อผิดพลาดทรัพยากร](evidence/2026-12-10-hiscore-dispatch/asset-errors.json)

ข้อ 1.3.10 ยังมีงานย้ายทางเริ่มและออก PMODE/W การอ่าน `SETUP.CFG` และบริการอุปกรณ์เสริม การตรวจรอบนี้ใช้คีย์บอร์ดกับ Sound Blaster Pro 2
