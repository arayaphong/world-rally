# เฟรม VGA ยืนยันการรัน FADE.EXE หลังถอด LZEXE

4 ธันวาคม 2026 · คำค้น `FADE.EXE`, `LZ91`, framebuffer VGA, MicroProse, Team17, START · ใช้ซอร์สตัวรันที่คอมมิต `b5efff1` บันทึกก่อนหน้าระบุจุดเก็บภาพผ่าน X11 ส่วนรอบนี้เก็บจาก framebuffer โดยตรง [งานถอด LZEXE](2026-12-04-remove-lzexe.md) · [ภาพตามเฟส](2026-12-03-runner-phase-screenshots.md)

ติดตั้งชุดใหม่จาก ZIP ต้นฉบับด้วย `prepare-world-rally.pyz` SHA-256 `7ce3657b09b644affe070af60615ed7ee67f0c399e742e17e2477bd5179145ac` ไฟล์ FADE ใน ZIP มี `LZ91` ที่ `0x1C` และ SHA-256 `21812675bf6ccecc6265e24d53bb0f8924b09c2713cc1c28b6390a8e4f9c5abd` ส่วน FADE ทั้งสองตำแหน่งหลังติดตั้งมี SHA-256 `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` หัว MZ มี relocation 136 รายการและจุดเข้าที่ `0000:0CC8h`

| ภาพ VGA 320×200 | จุดที่จับจากตัวรัน |
| --- | --- |
| [MicroProse](evidence/2026-12-04-fade-framebuffer/world-rally-fade-microprose.png) | `FADE.EXE` วาดระเบียน `0x0000` ที่แถว 73 ดัชนีพิกเซลตรงกับ `LOGO.DAT` ที่ retrace 101 และค่าสีตัวอย่างถึง `255/255` |
| [Team17](evidence/2026-12-04-fade-framebuffer/world-rally-fade-team17.png) | `FADE.EXE` วาดระเบียน `0x4544` ที่แถว 30 ดัชนีพิกเซลตรงกับ `LOGO.DAT` ที่ retrace 301 และค่าสีตัวอย่างถึง `255/255` |
| [START](evidence/2026-12-04-fade-framebuffer/world-rally-fade-start.png) | เฟรมเมนูหลัง `FADE.EXE` คืนรหัส `0` และ RALLY เรียก SPLIT, BIGI และ START ตามลำดับ ดัชนีพิกเซลเต็มเฟรมได้ FNV-1a `141B4EC8h` |

รันตัวรันที่มากับชุดติดตั้งด้วยจุดตรวจ `2.2` และ `2.11` ผ่าน relocation ที่ตำแหน่งโหลดสองค่าและตรวจถึงลูปรอของ START แยกจากรอบจับภาพ ค่า FNV-1a ของดัชนีพิกเซลเมนูตรงกับเฟรมที่จับ [ผลจากตัวรันในชุดติดตั้ง](evidence/2026-12-04-fade-framebuffer/vanilla-result.txt) · [trace ของรอบจับเฟรม](evidence/2026-12-04-fade-framebuffer/capture.trace)

## ทำซ้ำ

จาก checkout ที่มี ZIP และไฟล์ติดตั้ง สร้างชุดเกมและบิลด์สำเนาตัวรันสำหรับบันทึกภาพ โค้ดที่เพิ่มอ่านค่า DAC และ VGA RAM ผ่าน `vga_rgb()` แล้วเขียน PPM จาก RGB จริงที่ได้ จับทั้งสองโลโก้เมื่อดัชนีพิกเซลตรงกับระเบียนและค่าสีตัวอย่างถึงอย่างน้อย 70% แล้วเก็บเฟรมที่สว่างขึ้นจนถึง `255/255` สำหรับเมนู จับที่จุด `observe_start_frame` หลังตรวจพื้นหลังและพาเลตแล้ว [แพตช์สำหรับจับภาพในสำเนาตัวรัน](evidence/2026-12-04-fade-framebuffer/capture-framebuffer.patch)

```sh
wrf_frames=$(mktemp -d /tmp/wrf-fade-capture.XXXXXX)
mkdir -p "$wrf_frames/inbox" "$wrf_frames/source/scripts" "$wrf_frames/frames"
cp prepare-world-rally.pyz "$wrf_frames/inbox/"
ln -s "$PWD/World_Rally_Fever_-_Born_on_the_Road_1996.zip" "$wrf_frames/inbox/"
python3 "$wrf_frames/inbox/prepare-world-rally.pyz" --output "$wrf_frames/game"
cp -R runner "$wrf_frames/source/"
cp scripts/build_runner.sh "$wrf_frames/source/scripts/"
patch -d "$wrf_frames/source" -p1 < IMPLEMENTATION_LOG/evidence/2026-12-04-fade-framebuffer/capture-framebuffer.patch
"$wrf_frames/source/scripts/build_runner.sh" "$wrf_frames/rally-capture"
WRF_CAPTURE_DIRECTORY="$wrf_frames/frames" "$wrf_frames/rally-capture" \
    --step 3.1 "$wrf_frames/game/WorldRal/RALLY.EXE" > "$wrf_frames/capture.trace"
for wrf_frame in "$wrf_frames/frames/"*.ppm; do
    magick "$wrf_frame" -strip "PNG24:${wrf_frame%.ppm}.png"
done
```

ตรวจขนาดทั้งสาม PNG ได้ 320×200 และถอด PNG กลับเป็น RGB แล้วตรงกับไบต์ของ PPM ทุกไบต์ ไฟล์ภาพเป็นหลักฐานของรอบทดสอบนี้
