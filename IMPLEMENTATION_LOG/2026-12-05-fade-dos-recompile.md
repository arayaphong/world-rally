# ทดลองคอมไพล์ C กลับเป็นรูทีน DOS ใน FADE.EXE

5 ธันวาคม 2026 · `modern-os-port` · คำค้น FADE.EXE, Ghidra pseudo-C, GCC `-m16`, far call, DOS MZ relocation, VGA DAC

เป้าหมายคือทดสอบว่าผลถอดจาก REA สร้าง EXE สำหรับ DOS ได้เพียงใด และลองให้ RALLY เรียก EXE ที่แก้แล้วผ่านทางปกติ อินพุตคือ FADE แบบ MZ ที่คลาย LZEXE แล้ว SHA-256 `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` พร้อม pseudo-C 93 ไฟล์ [การส่งออกจาก REA](2026-12-05-fade-rea-decompile.md)

## ผลที่ตรวจได้

- ตรวจทั้ง 93 ไฟล์ด้วย `gcc -m16 -march=i386 -ffreestanding -fsyntax-only -fmax-errors=3` ผลดิบติดที่ชนิดข้อมูลและ annotation เช่น `undefined2` และ `__cdecl16far` การลองเติม alias เพื่อดูข้อขัดข้องถัดไปยังพบ signature ที่ขาดและตัวแทนคำสั่ง `swi()` กับ `out()` ผล export ทั้งชุดจึงยังสร้าง DOS EXE ไม่ได้ [ข้อผิดพลาดผลดิบ](evidence/2026-12-05-fade-dos-recompile/raw-compile.txt) · [ข้อผิดพลาดหลังเติม alias](evidence/2026-12-05-fade-dos-recompile/compile-with-type-aliases.txt)
- คอมไพล์รูทีนเขียนพาเลตที่ C กู้จาก `FUN_1000_026d` ด้วย GCC 16.2.1 ตัวเชื่อม assembly รับพอยน์เตอร์ `segment:offset` ดัชนีเริ่มต้น และจำนวนสีจาก far call เดิม รักษาขนาดตัวเลขและทิศทางการอ่านตาม DF แล้วสร้างไบต์และแฟล็กขากลับให้ตรงกับรูทีนเดิม Trace พบ CPU เข้าโค้ด C ที่ `1283:005Eh` พร้อมจำนวน `00FFh` และ `0100h` [ซอร์ส C](../tools/fade-dos-probe/palette.c) · [ตัวเชื่อม far call](../tools/fade-dos-probe/entry.S) · [trace ที่จุดเข้าโค้ด C](evidence/2026-12-05-fade-dos-recompile/palette-entry.trace)
- แทน `WorldRal/LOGO/FADE.EXE` ใน fixture แล้วตรวจด้วยตัวรันจากชุดติดตั้ง ผ่าน `2.4`, `2.5` และ `2.11` เห็นโลโก้ทั้งสองภาพกับการเปลี่ยนพาเลต FADE คืน `AL=0` แล้วส่งต่อ `SPLIT → BIGI → START` เมนูได้ FNV-1a ของดัชนีพิกเซล `141B4EC8h` ส่วนการเรียก FADE ตรงผ่าน DOSBox Staging 0.83.1 ใน fixture เดียวกันให้ผล `FADE_OK` จากการตรวจ DOS `ERRORLEVEL` [ผลของตัวรัน](evidence/2026-12-05-fade-dos-recompile/comparison.txt) · [ผลจาก DOSBox](evidence/2026-12-05-fade-dos-recompile/dosbox-status.txt)

ใช้บิลด์ชั่วคราวที่จับภาพผ่าน `vga_rgb()` เทียบกับ [เฟรม FADE ก่อนเปลี่ยนรูทีน](2026-12-04-fade-framebuffer.md) ขนาด `320×200` ตรงกันทุก RGB byte ทั้งสามภาพ จุดเก็บ MicroProse คือ retrace 101 จุดเก็บ Team17 คือ retrace 301 ทั้งคู่ใช้ค่าสีตัวอย่าง `255/255` และภาพ START เก็บหลังวาดเมนู [MicroProse](evidence/2026-12-05-fade-dos-recompile/world-rally-fade-microprose.png) · [Team17](evidence/2026-12-05-fade-dos-recompile/world-rally-fade-team17.png) · [START](evidence/2026-12-05-fade-dos-recompile/world-rally-fade-start.png) · [trace จับภาพ](evidence/2026-12-05-fade-dos-recompile/patched-startup.trace)

## การจัดวางโค้ดและการทดลองที่ล้มเหลว

รอบแรกวางโค้ดต่อท้ายขั้นต่ำของ MZ ที่ segment สัมพัทธ์ `15D2h` แต่เมื่อกระโดดไปถึง `2855:0000h` ใน RAM ไบต์แรกกลายเป็น `00h` แทน `55h` และไปหยุดที่ `2855:0034h` ด้วย `INT 6` รอบที่สองวางในช่วงศูนย์ในไฟล์ที่ `CS:5400h` โค้ด C รันได้ตอนเขียนพาเลตครั้งแรก แต่ภายหลัง FADE อ่าน `LOGO.DAT` ไปบัฟเฟอร์ที่ linear `0x17A10` ช่วงอ่าน `0x4400` ไบต์ครอบตำแหน่งโค้ดใหม่ที่ `0x17C30` แล้วไปหยุดที่ `1283:5439h` ด้วยพอร์ต `0xF1` [trace รอบแรก](evidence/2026-12-05-fade-dos-recompile/trial-1-instructions.trace) · [trace รอบที่สอง](evidence/2026-12-05-fade-dos-recompile/trial-2-instructions.trace)

รอบสุดท้ายสงวน `0x200` ไบต์ก่อน load image เดิมและวางโค้ดที่คอมไพล์ได้ 263 ไบต์ไว้ในช่วงนี้ ย้าย `e_cs` และ `e_ss` ไป `+0x20` พารากราฟ พร้อมปรับพิกัดและ word ปลายทางของ relocation เดิม 136 รายการ บันทึก relocation เพิ่มที่ header `0x23C` เป็น `70 02 20 00` สำหรับ segment ของคำสั่ง `JMP FAR` ตำแหน่งรูทีนเดิมย้ายจาก file offset `0x04AD` เป็น `0x06AD` และเปลี่ยนห้าไบต์ `C8 00 00 00 1E` เป็น `EA 00 00 00 00` ก่อน DOS ปรับ segment ผลลัพธ์ขนาด 88,374 ไบต์ SHA-256 `a370f112c2c547056463c6345f720ade7b99871fc397e497bda9c0d18fdb6783` บิลด์ซ้ำได้ตรงทุกไบต์ด้วยเครื่องมือชุดที่ตรวจ [สคริปต์บิลด์](../tools/fade-dos-probe/build.py) · [assembly ที่คอมไพล์ได้](evidence/2026-12-05-fade-dos-recompile/compiled-palette.asm)

## ทำซ้ำ

จาก checkout ที่มีชุดเกมพร้อมเล่นแล้ว ใช้ Python 3, GCC ที่รองรับ `-m16` และ GNU binutils สร้าง EXE ทดลองและให้ตัวตรวจเปิดผ่าน RALLY ใน fixture แยก

```sh
wrf_probe=$(mktemp -d /tmp/wrf-fade-dos-recompile.XXXXXX)
mkdir "$wrf_probe/game"
python3 tools/fade-dos-probe/build.py WorldRal/LOGO/FADE.EXE "$wrf_probe/FADE.EXE"
PYTHONPATH=scripts PYTHONDONTWRITEBYTECODE=1 python3 - "$wrf_probe" <<'PY'
from pathlib import Path
from shutil import copyfile
from sys import argv
from verify_runner import start_fixture

work = Path(argv[1])
game, _ = start_fixture(Path.cwd(), work / 'game')
copyfile(work / 'FADE.EXE', game / 'LOGO/FADE.EXE')
PY
for wrf_step in 2.4 2.5 2.11; do
    python3 scripts/verify_runner.py --game-root "$wrf_probe/game" --step "$wrf_step" || exit
done
```

สำหรับ DOSBox ให้เมานต์ `"$wrf_probe/game"` เป็นไดรฟ์ `C:` เข้า `C:\WORLDRAL\LOGO` เรียก `FADE.EXE` แล้วตรวจ `IF NOT ERRORLEVEL 1` รอบนี้ใช้ `core=normal` และ `cpu_cycles=30000` การตรวจนี้ครอบคลุมการแทนรูทีนพาเลตหนึ่งตัวและพฤติกรรมฉากเปิด ฟังก์ชันอื่นยังมาจาก image เดิมและยังไม่มีชุดทดสอบ ABI แยกรูทีน
