# 1.3.1 · FADE.EXE ที่บิลด์จาก C

**ผ่าน** โปรแกรม DOS MZ สำหรับเล่นภาพ VGA จากไฟล์ข้อมูลแบบ indexed อ่านภาพจริงจาก `LOGO.DAT` ในชุดเกมที่ผู้ใช้เตรียมไว้ แสดงทั้งสองระเบียน คืนรหัส 0 ให้ RALLY และเปิด SPLIT ต่อ ทดสอบกับ runner ในชุดที่เตรียมใหม่ผ่าน `run.sh` [แผน 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ซอร์ส C](../tools/decomp/src/dos/vga_slideshow.c) · [FADE.EXE ที่บิลด์แล้ว](../tools/decomp/bin/FADE.EXE)

| อินพุตหรือผลบิลด์ | ขนาด | SHA-256 |
| --- | ---: | --- |
| `WorldRal/LOGO/FADE.EXE` หลังคลาย LZEXE | 87,862 | `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` |
| POC ของรูทีนเขียนพาเลต | 88,374 | `a370f112c2c547056463c6345f720ade7b99871fc397e497bda9c0d18fdb6783` |
| DOS MZ ที่บิลด์ใหม่ | 834 | `aba3596d00afe38c5edd414bf8cd5ac7b1addfad007c60cbb4eae7cb6e1ed637` |
| `WorldRal/LOGO/LOGO.DAT` | 63,304 | `5da3992b8dd44da72d38b25dfb012dca00b08be02920d880ab79d98656e22ad9` |

บิลด์ POC ซ้ำด้วย `tools/fade-dos-probe/build.py` ได้ SHA-256 เดิม ตัว POC ฝังรูทีนเขียนพาเลต C 263 ไบต์และตัวเชื่อมหน้า load image เดิม ส่วนไฟล์รอบนี้ลิงก์จาก C, รูทีนรอ retrace ที่มีอยู่ และ assembly สำหรับจุดเริ่ม DOS กับการเขียน VGA ข้อมูลภาพอยู่ในไฟล์ที่เปิดตอนรัน [สคริปต์ POC](../tools/fade-dos-probe/build.py) · [รูทีนที่วิเคราะห์และทดสอบไว้](2026-12-05-modern-os-port-1-3-fade.md)

## หลักฐานและพฤติกรรมที่สร้างซ้ำได้

- เปิดตัวอ้างอิงด้วย REA 6.10.1 และ Ghidra 12.2 ใช้ `batch_decompile` ที่ `0x101A8`, `0x1026D`, `0x102A0` และ entry `0x10CC8` ผล pseudo-C ของวงเฟดมีคำสั่ง x87 ในรูป DOS software interrupts และ entry มีคำเตือนเรื่อง stack frame จึงตรวจเพิ่มด้วย assembly และจุดตรวจของ runner [หลักฐาน REA](evidence/2026-12-05-fade-rebuild/entry-palette.rea.json)
- ตรวจ assembly ด้วย `objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfdc0 --start-address=0x10000 --stop-address=0x10260 WorldRal/LOGO/FADE.EXE` ตำแหน่งในคำสั่งคือ linear address เมื่อฐานโหลดเป็น `0x10000` โดยหัวไฟล์ตัวอ้างอิงยาว `0x240` จุด `0x101DE–0x10217` คำนวณพาเลตโดยประมาณจาก `src + (dst-src)*i/100` แล้วตัดเศษตาม helper ที่ `0x10CA0` รูทีน `0x1026D` ส่งค่าเข้า VGA DAC ที่ความละเอียด 6 บิต และ `0x102A0` รอขอบ retrace คำสั่งก่อนเฟดออกขอหน่วง 1,000 มิลลิวินาที [หลักฐาน retrace](evidence/2026-12-05-modern-os-port-1-3/fade.rea.json)
- ไฟล์ภาพเป็นระเบียนต่อกัน แต่ละระเบียนมี width และ height แบบ little-endian 16 บิต พาเลต RGB 768 ไบต์ และดัชนีพิกเซลเรียงทีละแถว ภาพกว้าง 320 พิกเซลสองระเบียนอยู่ที่ file offset `0x0000` และ `0x4544` จบไฟล์ที่ `0xF748` ใน mode 13h วาดที่ `A000:5B40` และ `A000:2580` ตามลำดับ พื้นที่เหนือและใต้ภาพใช้ดัชนีแรกของระเบียน
- ตัวอ่านใหม่อ่านไฟล์ต่อเนื่องผ่าน handle เดียวเป็นบัฟเฟอร์ 32 แถว เทียบกับ CRT เดิมที่เปิดใหม่ต่อระเบียนและอ่านล้ำขอบระเบียนแรกเล็กน้อย ใช้เลขจำนวนเต็มคำนวณระดับ DAC แล้วเฟดเข้า 100 retraces ค้างภาพ 1 วินาทีตาม DOS clock และเฟดออก 100 retraces ต่อภาพ ตรวจพบ 400 retraces และค่า DAC/RGB ตรงกันที่จุดเก็บตัวอย่างของทั้งสองภาพ การตรวจนี้วัดจุดตัวอย่างและเฟรมเต็ม ไม่ได้ตรวจค่าของ DAC ทุกช่องในทุก retrace
- บิลด์ด้วย GCC 16.2.1 `-m16 -march=i386 -Os -ffreestanding` และ Binutils 2.47 โดยใช้ขั้นคอมไพล์และเขียนหัว MZ ร่วมกับ RALLY ผลบิลด์สองรอบตรงกันทุกไบต์และการบิลด์ RALLY ซ้ำยังตรงกับผลข้อ 1.3.2 เปิดไฟล์ใหม่ด้วย REA แล้วเห็น entry jump ที่ `0x10000` ส่วน runner จุดตรวจ 2.2 อ่าน image size กับ relocation จากหัว MZ และไปถึง `1283:0003` ด้วย JMP จริง [ผล REA](evidence/2026-12-05-fade-rebuild/rebuilt.rea.json) · [ซอร์สจุดเข้า](../tools/decomp/src/dos/vga_slideshow_entry.S)

## ตรวจรับด้วยชุดเกม

ตัวตรวจอ่านไบต์ข้อมูลที่ DOS ส่งให้โปรแกรม เทียบกับไฟล์ `LOGO.DAT` ครบทั้งสองระเบียน ตรวจพาเลตและ RGB ตอนดำกับตอนเริ่มเห็นภาพ รหัสจาก INT 21h/4Ch ของ FADE และ AH=4Dh ที่ RALLY อ่านกลับเป็น 0 ทั้งคู่ จากนั้นเรียก SPLIT และเปิดเมนู START ได้ ทดสอบการเปิดถึง START ด้วย RALLY และ FADE ที่บิลด์ใหม่พร้อมกันแล้วได้ผลเดียวกัน [ผลเทียบ](evidence/2026-12-05-fade-rebuild/comparison.json) · [trace ของชุดที่บิลด์ใหม่ทั้งคู่](evidence/2026-12-05-fade-rebuild/both-rebuilt.trace)

ใช้ runner ที่ติดตัวเก็บ framebuffer ชั่วคราวอ่าน RGB 320×200 ที่ retrace 101 และ 301 ซึ่งเป็นเฟรมสว่างเต็มก่อนเริ่มจางทั้งสองภาพ และที่ START เพิ่งวาดเมนู ภาพทั้งสามจากตัวอ้างอิงและตัวบิลด์ใหม่ตรงกันทุก RGB byte ตัวเก็บจับจากหน่วยความจำ VGA ของ runner โดยตรง [ภาพ MicroProse](evidence/2026-12-05-fade-rebuild/microprose.png) · [ภาพ Team17](evidence/2026-12-05-fade-rebuild/team17.png) · [ภาพ START](evidence/2026-12-05-fade-rebuild/start.png) · [แฮช PPM](evidence/2026-12-05-fade-rebuild/framebuffer-sha256.txt)

DOSBox Staging 0.83.1 รัน DOS EXE ทั้งตัวอ้างอิงและตัวบิลด์ใหม่กับข้อมูลจริงได้รหัส 0 ตัวบิลด์ใหม่ยังรันภาพทดสอบเต็มจอ 320×200 ได้ และคืน 1 เมื่อไฟล์หาย ข้อมูลขาด หรือความสูงเกิน framebuffer [ผล DOSBox](evidence/2026-12-05-fade-rebuild/dosbox.json)

## ทำซ้ำ

วาง ZIP เกมต้นทางไว้ข้าง `prepare-world-rally.pyz` แล้วรันจากราก repository

```sh
work=$(mktemp -d)
python3 tools/decomp/tools/build_fade.py "$work/FADE.EXE"
cmp "$work/FADE.EXE" tools/decomp/bin/FADE.EXE
python3 tools/decomp/tools/check_fade_game.py prepare-world-rally.pyz \
    "World_Rally_Fever_-_Born_on_the_Road_1996.zip" "$work/FADE.EXE" "$work/comparison"

python3 prepare-world-rally.pyz --output "$work/game"
python3 tools/decomp/tools/check_fade_dosbox.py \
    runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
    "$work/game/WorldRal/LOGO/FADE.EXE" "$work/FADE.EXE" \
    "$work/game/WorldRal/LOGO/LOGO.DAT" "$work/dosbox.json"
```

สำหรับเฟรมเต็ม ณ retrace ที่ตรงกัน ให้ใช้ชุดเกมชั่วคราวจากคำสั่งข้างต้นและติด patch จับ PPM เฉพาะสำเนาของ runner

```sh
mkdir "$work/capture-src" "$work/ref" "$work/compiled"
cp -a runner scripts "$work/capture-src/"
git -C "$work/capture-src" apply "$PWD/IMPLEMENTATION_LOG/evidence/2026-12-05-fade-rebuild/capture-framebuffer.patch"
"$work/capture-src/scripts/build_runner.sh" "$work/game/runtime/rally"
WRF_CAPTURE_DIRECTORY="$work/ref" "$work/game/run.sh" --step 3.1
cp "$work/FADE.EXE" "$work/game/WorldRal/LOGO/FADE.EXE"
WRF_CAPTURE_DIRECTORY="$work/compiled" "$work/game/run.sh" --step 3.1
for scene in microprose team17 start; do
    cmp "$work/ref/world-rally-fade-$scene.ppm" "$work/compiled/world-rally-fade-$scene.ppm"
done
```
