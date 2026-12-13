# 1.3.3 · วาดหน้าตั้งค่าและรับคีย์ใน SETUP.EXE ด้วย C

เลือก SETUP จากหน้า START ใน DOSBox แล้วเปิด Graphics → Rotation เปลี่ยน NORMAL เป็น HUGE กด Accept และ Save จน RALLY เปิด START อีกครั้ง การเปลี่ยนค่าลงดิสก์ได้ไฟล์ 68 ไบต์เหมือนกันทั้งสองชุด เปลี่ยนจากไฟล์ตั้งต้นเพียงตำแหน่ง `0x3B` จาก `01` เป็น `02` [เทียบไฟล์และภาพ](evidence/2026-12-11-setup-menu-c/comparison.json) · [การตรวจเดิมที่ใช้ตัวรันของโปรเจกต์](2026-12-05-setup-original-menu-parity.md)

![เมนู Rotation ขณะเลือก HUGE ภาพ DOSBox 320×200](evidence/2026-12-11-setup-menu-c/rotation-huge.png)

## ไบนารีและพิกัด

- อินพุต `WorldRal/SETUP/SETUP.EXE` รุ่น WAV ที่เตรียมจาก ZIP ขนาด 444,149 ไบต์ SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` อิมเมจ LE หลังลง fixup ที่ฐาน `0x10000` มี SHA-256 `0d2750fbf0032f9b0c448138d67ea035a490f988ab382c68cea0a66cf0fe29ad` ออฟเซ็ตข้อมูลบนดิสก์ `0x8C00` มี 100 หน้าและ 2,952 fixup โดย load_le เก็บตัวซ้ำข้ามหน้า 4 รายการแยกกัน
- บิลด์ C ขนาด 446,434 ไบต์ SHA-256 `3cfe330d654ed849e5827707423e533fb2a7979ea8785643fb9df4b212a2ab85` โค้ดเพิ่มที่ออฟเซ็ต object 1 `0x63AF5` ขนาด 1,773 ไบต์ ตัวสร้างขยาย LE อีกหนึ่งหน้า ออฟเซ็ตข้อมูลใหม่ `0x8E00` ตัวตรวจการบิลด์ยืนยันว่าตาราง fixup เดิมและตำแหน่ง stack object คงเดิม [พิกัด ซิมโบล และไบต์ก่อนกับหลัง](evidence/2026-12-11-setup-menu-c/patch.json) · [assembly ของส่วน C ที่ลิงก์แล้ว](evidence/2026-12-11-setup-menu-c/payload.asm)
- ELF32 สำหรับ REA มี SHA-256 `b4f65f9150193ee67b5f3f8be9a603965ddfb3217d63e1f77fcd9df0e5fce0ca` ที่อยู่ ELF ในตารางลบ `0x10000` จะได้ออฟเซ็ต object 1 [assembly อ้างอิง](evidence/2026-12-11-setup-menu-c/disassembly.txt)

## ข้อสังเกตจาก assembly และสิ่งที่ย้าย

| ที่อยู่ ELF | ข้อสังเกตและส่วนที่บิลด์ด้วย C |
| --- | --- |
| `0x20401`, `0x20477` | PMODE/W ติดตั้ง IRQ1 ที่ `0x20401` ตัวจัดการอ่านพอร์ต `60h` ตีความ `E0` และลำดับ `E0 2A E0` เขียน scan ล่าสุดที่ `0x3416C` และอัปเดตกดหรือปล่อยในตารางที่ `0x20553` จากนั้นส่ง EOI ไปพอร์ต `20h` ตัวเชื่อม C คืนด้วย IRETD |
| `0x42F7F` → `0x42D4F` | ลูปเมนูรับ ESI เป็นตารางรายการขนาด 32 ไบต์ จบด้วยค่า `0x4D456E64` คีย์ขึ้นและลงวนข้ามรายการที่ปิดใช้งานและใช้ latch กันการเลื่อนซ้ำระหว่างกดค้าง Enter ส่ง ESI เป็นแถวที่เลือกและ EAX เป็นออฟเซ็ตแถว Escape เรียก action ของแถวสุดท้ายเมื่อมีธง มิฉะนั้นตั้งค่าให้ออกจากเมนูย่อย C ใช้ตารางและ ABI เดิม รวมการอ่านสถานะจอยสติ๊กหรือ GrIP ที่เข้ามาเป็นธง |
| `0x42C59`, `0x3429D`, `0x48705` | C เลือกฟอนต์ 8 หรือ 16 พิกเซล คำนวณพิกัดแถวและจัดกลาง วาดข้อความและไฮไลต์เฉพาะดัชนีสีตั้งแต่ `F0h` ในแถบ 9 แถว วาดคำแนะนำแถว 188 C เดินตัวอักษรผ่านตารางแมปเดิมและหาคู่ offset ของพิกเซลกับโค้ด glyph ในไฟล์ COD ตัวเชื่อมเรียกชิ้นคำสั่ง raster ของฟอนต์ด้วย ESI ต้นทาง EDI ปลายทาง และ EDX ระยะข้ามแถว ตัววาดข้อความแถบเลือกใช้ pitch ของพื้นผิวแถบแทน pitch 320 |
| `0x4309C` → `0x4313C`, `0x48654` | C วาดพื้นหลังที่เลื่อนตามพิกัด 16.16 และจำนวน tick ใช้กระเบื้องซ้ำจากตัวโหลดเดิมเพื่อคัด 320 ไบต์ต่อแถว C วาดแถบเลือกสูง 8 แถว ข้ามพิกเซลศูนย์และอัปเดต phase ตาม pitch |
| `0x431E5` → `0x419FA` | C คำนวณเฟดดำทีละขั้นแบบค่า 8 บิต เขียนพาเลต 768 ช่องไปพอร์ต VGA `3C8h/3C9h` แล้วคัด 16,000 dword จาก framebuffer ไป `0xA0000 - data_linear` รักษาจุดรอ retrace ของลูปเดิม |
| `0x46358`, `0x464EE`, `0x46541`, `0x46577`, `0x42A9A`, `0x20217` | เข้า Graphics แล้วเก็บสำเนาค่าเดิม Escape เรียกทางคืนค่า `0x464EE` เมื่อเลือก Rotation ตัวชี้ตำแหน่งเริ่มจากไบต์ใน CFG และทางยืนยันเขียนค่าจากแถวกลับที่ `0x3B` คำสั่ง Save ใช้ตัวเขียน DOS แบบ C จากงานเดิมที่ `0x20217` |

ตัวเชื่อม 32 บิตหา base ของ object จาก EIP และตำแหน่งที่ลิงก์ เก็บรีจิสเตอร์ของ caller รอบ C และใช้ DS/ES flat ของ PMODE/W ค่าในโครงสร้างและที่อยู่จากโปรแกรมเดิมเก็บเป็นออฟเซ็ตจาก object หรือ near pointer ของ guest ตามชนิดข้อมูล รูทีนคัดภาพใช้ `rep movsl` เพื่อรักษาลักษณะการเขียน framebuffer และความเร็วเดิม [ซอร์ส C](../tools/decomp/src/dos/setup_menu.c) · [ตัวเชื่อม ABI](../tools/decomp/src/dos/setup_menu_abi.S)

ข้อมูลที่ยังใช้จากชุดเดิม ได้แก่ ตัวโหลดพื้นหลังและแผ่นฟอนต์ COD ตารางตัวเลือก action ของแต่ละหน้ารวมการกำหนดปุ่มและคาลิเบรต ตัวสำรวจอุปกรณ์ และตัวอ่าน CFG ผลนี้ตรวจรับการวาดและคีย์ของเมนูทั่วไปพร้อมทางบันทึกค่า การไล่ทุก callback ทุกตัวเลือกของ SETUP และการทดสอบจอยสติ๊กกับ GrIP จริงยังอยู่ในบัญชีความครอบคลุมราย EXE

## REA และการทดลอง

- REA 6.10.1 กับ Ghidra 12.2 อ่านชุดคำสั่งที่ `0x431E5` ได้ครบ `ev_a4adfefac80228e2c82f6ad500ceade8e573682d99d6f11c000e75172dfca3b7` การขอ pseudo-C 7 จุดได้ 3 จุด อีก 4 จุดไม่อยู่ในขอบเขตฟังก์ชันที่ auto-analysis พบ การระบุ IRQ และตัวอ่าน scan ตามหน้าเฉพาะจึงไล่จากตัวติดตั้งเวกเตอร์ คำสั่งจริง และผู้เรียกด้วย objdump การค้นไม่พบใน REA ยังสรุปการเข้าถึงไม่ได้ [หลักฐาน present](evidence/2026-12-11-setup-menu-c/rea-present.json) · [หลักฐาน pseudo-C และข้อผิดพลาด](evidence/2026-12-11-setup-menu-c/rea-routines.json)
- fixture รอบแรกสะกดพาธ BIGI ไว้ใต้ LOGO ตัวตรวจหยุดก่อนเปิด DOSBox แก้เป็น `WorldRal/BIGI/BIGI.EXE` แล้วรอบอ้างอิงบันทึกค่าได้ ขั้นแรกแปลง IRQ1 การเลือกเมนู การวางข้อความ แถบเลือก พื้นหลัง และการส่งภาพ บิลด์ `2033c082a6584ff0f4bc6b4d5003082db62c2375c4e185db1d9d47e344170e1f` ผ่านภาพ 6 จุดก่อนย้ายตัวเดิน glyph จาก assembly มาที่ C ในบิลด์สุดท้าย [แพตช์รอบแรก](evidence/2026-12-11-setup-menu-c/initial-patch.json) · [ผลรอบแรก](evidence/2026-12-11-setup-menu-c/initial-comparison.json)
- แผ่นฟอนต์ `FONT8X82.COD` และ `FON16X16.COD` ในรากเกม มีทั้งข้อมูลพิกเซลและชุดคำสั่งที่ใช้ `movs` และเลื่อน EDI พบรหัสของ glyph ตัวแรกของ FONT8X82 ที่ออฟเซ็ต `99 × 8 + 60` ตัวอ่าน C จึงใช้คู่ offset ของฟอนต์ตามรูปแบบที่เห็นใน `0x3429D` และ `0x48705` หลักฐานจากภาพยืนยันการเดินตารางและการคัดจริงบนเส้นทางที่ทดสอบ

## วิธีทำซ้ำ

ใช้ Python 3 กับ Pillow, GCC 16.2.1, GNU Binutils 2.47, ffmpeg/ffprobe, X11 และ DOSBox Staging 0.83.1 SHA-256 `95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24` ตัวทดสอบใช้ config `core=normal`, `cpu_cycles=30000`, `cpu_cycles_protected=60000`, `machine=svga_s3`, SBPro2 และ mount สำเนาชุดเกมเป็น C:

```sh
out=$(mktemp -d)
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
python3 -B tools/decomp/tools/assemble_phase_1_4.py prepare-world-rally.pyz \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip "$out/assembly"
game="$out/assembly/reference"
python3 -B tools/decomp/tools/build_setup_menu.py "$game/WorldRal/SETUP/SETUP.EXE" "$out/setup"
python3 -B tools/decomp/tools/check_setup_menu_dosbox.py "$game" "$dosbox" "$out/release" \
  --candidate "$out/setup/SETUP.EXE"
python3 -B tools/decomp/tools/check_setup_menu_dosbox.py "$game" "$dosbox" "$out/observed" \
  --candidate "$out/setup/SETUP.EXE" --observe
python3 -B tools/decomp/tools/check_setup_dosbox.py "$dosbox" "$game" \
  "$out/setup/SETUP.EXE" "$out/automatic.json"
```

สคริปต์บิลด์ให้ `SETUP.EXE`, `patch.json` และผลลิงก์ ELF/ASM/BIN สคริปต์เมนูเก็บ AVI ZMBV จาก DOSBox, PNG ขนาด 320×200, CFG ก่อนและหลัง, รายงานแต่ละรอบกับ `comparison.json` เมื่อใช้ `--observe` จะได้ trace จาก RALLY เพิ่มด้วย ตัวตรวจทางอัตโนมัติใช้ fixture เดิมที่ทำให้ RALLY หยุดหลังพยายามเปิด FADE และเทียบไฟล์กับรหัสออกตามคู่ ส่วนรหัสออกสำหรับการกลับเมนูอ่านจากตัวตรวจ `--observe`

คำสั่งสร้าง ELF เพื่อทวน REA หรือ assembly จากไฟล์อินพุตเดียวกัน

```sh
PYTHONPATH=tools/decomp/tools python3 -B - "$game/WorldRal/SETUP/SETUP.EXE" "$out/analysis" <<'PY'
from pathlib import Path
import sys
from audit_le_procedures import write_analysis_elf
from le_image import load_le

source, work = map(Path, sys.argv[1:])
work = work.resolve()
work.mkdir()
write_analysis_elf(work, work / "setup.elf", load_le(source.read_bytes()))
PY
objdump -d -Mintel --start-address=0x42c59 --stop-address=0x43012 "$out/analysis/setup.elf"
```

## ผลตรวจรับ

- ภาพ Setup, Graphics, Rotation NORMAL, Rotation HUGE, Save ก่อนกด Enter และ START หลังกลับ ตรงกันทุกพิกเซลในรอบปกติและรอบอ่านสถานะ ตัวตรวจจับคู่เฟรมที่เหมือนกันในช่วง ±14 เฟรมรอบแต่ละเหตุการณ์เพื่อให้พื้นหลังที่เคลื่อนไหวอยู่ในตำแหน่งเดียวกัน เก็บเลขเฟรมและแฮช RGB ของทั้งสองชุด [รอบปกติ](evidence/2026-12-11-setup-menu-c/release-comparison.json) · [รอบอ่านสถานะ](evidence/2026-12-11-setup-menu-c/comparison.json) · [ภาพก่อน Save](evidence/2026-12-11-setup-menu-c/save.png) · [ภาพหลังกลับ START](evidence/2026-12-11-setup-menu-c/returned.png)
- ลำดับทั้งสองชุดเป็น `SETUP → FADE → SPLIT → BIGI → START → SETUP → START` โปรแกรมลูกที่จบทั้ง 6 คืน DOS `0` สถานะ 219 ไบต์ตรงกันครบ 13 เหตุการณ์ก่อน EXEC และหลังคืน ไม่มีรายงาน Illegal read หรือ Illegal write ไฟล์ CFG หลัง Save มี SHA-256 `bda26474ce7d5ccf6743cf096437dbaa0d28e6968815265a66bc61336ef2511c` ทั้งคู่ [RALLY รอบอ้างอิง](evidence/2026-12-11-setup-menu-c/reference.json) · [RALLY รอบ C](evidence/2026-12-11-setup-menu-c/candidate.json)
- ทางเปิดเกมอัตโนมัติผ่านทั้ง 6 คู่ ครอบคลุม CFG ปกติ ยาวเกิน สั้น ว่าง หาย และผิดเวอร์ชัน [ผลถดถอย](evidence/2026-12-11-setup-menu-c/automatic.json)
- บิลด์ชุดรวมซ้ำสองรอบได้ SHA-256 ตรงกันครบทั้ง 10 EXE ประกอบราก DOSBox ได้ทั้งคู่ โดยมีไฟล์ข้อมูลตรงกัน 463 ไฟล์ และอ่านแฮชจากไฟล์ที่ DOSBox mount ตรง 20 รายการ [รายงานบิลด์](evidence/2026-12-11-setup-menu-c/build-report.json) · [manifest อ้างอิง](evidence/2026-12-11-setup-menu-c/reference.manifest.json) · [manifest ชุดบิลด์](evidence/2026-12-11-setup-menu-c/candidate.manifest.json) · [ผลตรวจพาธที่ mount](evidence/2026-12-11-setup-menu-c/mounts.json)

## ตรวจชุดรวมหลังเปลี่ยน SETUP

รันตัวตรวจชุดรวมเดิมด้วย manifest ใหม่และรอบอ้างอิงข้อ 1.4.6 คำสั่งต่อไปนี้สร้างรอบอ้างอิงใหม่ได้ หากมีรอบข้อ 1.4.6 อยู่แล้ว ใช้ไดเรกทอรีนั้นในอาร์กิวเมนต์ที่สองของตัวตรวจทั้งสองได้

```sh
python3 -B tools/decomp/tools/capture_phase_1_4.py "$game" \
  "$out/assembly/reference.manifest.json" "$dosbox" "$out/baseline" --anchor-high-scores
python3 -B tools/decomp/tools/check_phase_1_4_scotland.py "$out/assembly" "$out/baseline" \
  "$dosbox" "$out/scotland"
python3 -B tools/decomp/tools/check_phase_1_4_high_scores.py "$out/assembly" "$out/baseline" \
  "$dosbox" "$out/high-scores"
```

เส้นทาง Scotland ผ่านถึงพร้อมออกตัวและ LAP 1/4 เฟรมพร้อมออกตัวตรง 64,000 พิกเซล และสถานะ 219 ไบต์ตรงกับอ้างอิงครบ 15 เหตุการณ์ [ผลถดถอย Scotland](evidence/2026-12-11-setup-menu-c/scotland-regression.json)

เส้นทาง High Scores ผ่านครบ 11 จุดตรวจ รวมภาพ ตารางคะแนน พาเลต เพลง และการรับปุ่มหลังกลับ START [ผลถดถอย High Scores](evidence/2026-12-11-setup-menu-c/high-scores-regression/comparison.json) · [ผลเสียงและจังหวะ VGA](evidence/2026-12-11-setup-menu-c/high-scores-regression/audio-detail/report.json)
