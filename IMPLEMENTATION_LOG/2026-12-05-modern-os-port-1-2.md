# Modern OS Port 1.2 · เครื่องมือบิลด์ DOS และชุดทดสอบรูทีนพาเลต

5 ธันวาคม 2026 · `modern-os-port` · คำค้น FADE, VGA DAC, far call, GCC -m16, GCC -m32, PMODE/W, libx86emu · [แผนขั้น 1.2](MODERN_OS_PORT_PLAN.md#12-ตั้งเครื่องมือบิลด์และชุดทดสอบรายฟังก์ชันบน-dos)

## ไฟล์ตั้งต้นและเครื่องมือ

ใช้ชุดพร้อมเล่นที่สร้างใหม่ด้วย `prepare-world-rally.pyz` รุ่นเดียวกับขั้น 1.1 อินพุตทดสอบคือ `WorldRal/LOGO/FADE.EXE` ที่คลาย LZEXE แล้ว SHA-256 `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` และ `WorldRal/ROAD.EXE` หลังแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` [ที่มาชุดพร้อมเล่น](2026-12-05-modern-os-port-1-1.md#อินพุตและขอบเขต) · [แฮชที่วัดจริง](evidence/2026-12-05-modern-os-port-1-2/exe-sha256.txt)

| สภาพแวดล้อม | การคอมไพล์และประกอบไฟล์ DOS |
| --- | --- |
| 16 บิต real mode | GCC 16.2.1 ใช้ `-m16 -march=i386 -Os -ffreestanding -fno-pic -fno-pie -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -mpreferred-stack-boundary=2 -mincoming-stack-boundary=2 -Wall -Wextra -Werror` สำหรับ C และ `-m32` กับ assembly ที่ประกาศ `.code16` โค้ด C ใช้รีจิสเตอร์และพอยน์เตอร์ของ GCC ขนาด 32 บิตใน real mode บน 386 และใช้ตัวเชื่อม assembly แปลง far pointer กับสแตก 16 บิตตาม ABI ของเกม GNU ld 2.47 ลิงก์ ELF i386 ของรูทีนที่ `0` จากนั้น `as --32`, `ld -m elf_i386 -Ttext 0x100` และ `objcopy -O binary -j .text` สร้าง DOS COM สำหรับทดสอบ |
| 32 บิต protected mode | GCC 16.2.1 ใช้ `-m32 -march=i386 -Os -ffreestanding -fPIE -fno-builtin -fno-stack-protector -mno-sse -mno-mmx -mpreferred-stack-boundary=2 -fno-asynchronous-unwind-tables -fno-unwind-tables -Wall -Wextra` ใช้ flat 32 บิตและโค้ดแบบ PIE ประกอบทางเข้าด้วย `as --32` ลิงก์ด้วย `ld -m elf_i386` ที่ท้าย LE object 1 โดยจัดแนว 32 ไบต์ แล้วใช้ `objcopy -O binary -j .test` นำ payload ไปต่อใน LE ของ ROAD หลังแพตช์ อัปเดต page map และ entry ให้ PMODE/W โหลดโปรแกรมทดสอบ |

ใช้ DOSBox Staging 0.83.1 (8888e) สำหรับทั้งสองโหมด และใช้ libx86emu 3.7 (แพ็กเกจ `3.7-2.1`) สำหรับเก็บคำสั่ง I/O แต่ละคำสั่งใน real mode สคริปต์ Python ใช้ 3.14.10 คำสั่งประกอบอยู่ในซอร์สสคริปต์โดยตรง การตรวจ protected mode ยืนยันการสร้างและรันโค้ด C ภายใต้ PMODE/W จาก LE ของชุดพร้อมเล่น การสร้าง LE ทั้งไฟล์จากซอร์สอยู่ในขั้น 1.4 [บิลด์พาเลต](../tools/fade-dos-probe/build.py) · [FLAGS และตัวต่อ LE](../scripts/apply_wav_patch.py) · [ชุดตรวจ 32 บิต](../scripts/check_wav_reader.py)

## ข้อตกลงรูทีนและชุดทดสอบ

รูทีน FADE เดิมเป็นโค้ด 51 ไบต์ที่ load image `0000:026D` หรือ file offset `0x04AD–0x04DF` รวมคำสั่งจบ `RETF` สคริปต์ตรวจ SHA-256 ของ EXE และตรวจตาราง relocation ว่าไม่มีรายการทับช่วงนี้ก่อนย้ายไบต์เดิมเข้า COM ฉบับที่สองใส่รูทีน C กับตัวเชื่อม 263 ไบต์ที่ตำแหน่งเดียวกัน [assembly เดิม](evidence/2026-12-05-modern-os-port-1-2/original-palette.asm) · [หลักฐาน REA ก่อนหน้า](2026-12-05-fade-rea-decompile.md) · [ทดลองเรียก C จาก FADE เต็มตัว](2026-12-05-fade-dos-recompile.md)

- far call รับ word ตามลำดับจากตำแหน่งถัดจาก return address เป็น offset, segment, ดัชนีเริ่ม และจำนวนสี ตัวเรียกเก็บสแตกพารามิเตอร์คืนเอง รูทีนโหลดไบต์ RGB ผ่าน `DS:SI` ตาม DF โดย SI วนที่ขอบเขต 16 บิต เขียน `0xFF` ที่ `0x3C6` ครั้งเดียว และต่อสีก็ส่งดัชนี 8 บิตที่ `0x3C8` กับช่อง RGB ที่เลื่อนขวา 2 บิตที่ `0x3C9` สัญญาขากลับรวม `AL` เป็นค่าสีน้ำเงินหลังเลื่อนครั้งสุดท้าย, `BX` เป็นดัชนีเริ่มบวกจำนวนใน 16 บิต, `CX=0`, `DX=0x3C8`, `CF` เป็นบิต 1 ของค่าสีน้ำเงินก่อนเลื่อน และ `DF` คงเดิม [ซอร์สรูทีน C](../tools/fade-dos-probe/palette.c) · [ตัวเชื่อม far call](../tools/fade-dos-probe/entry.S)
- COM อ่านอินพุตสี่ word จาก `INPUT.BIN` เรียง offset, ดัชนีเริ่ม, จำนวน, DF จากนั้นเติม RAM หนึ่งเซกเมนต์ด้วย `(offset ^ (offset >> 8) ^ 0x5A) & 0xFF` ตั้งค่ารีจิสเตอร์และ far pointer แบบเดียวกัน แล้วใช้คำสั่ง far call จริง บน DOSBox หลังกลับจะเก็บรีจิสเตอร์ สแตก แฟล็ก มาสก์ VGA และสีครบ 256 ช่อง ตรวจเทียบทั้งสองฉบับกับสีที่คำนวณได้ รวมช่องที่ไม่ได้เขียน [ซอร์ส DOS COM](../tools/decomp/tests/palette_driver.S)
- ตัวตรวจ libx86emu เริ่มที่ป้าย `fixture_start` หลังช่วง DOS/BIOS init และหยุดที่ `fixture_return` ทันทีที่ `RETF` กลับมา ตรวจสแตก รีจิสเตอร์และแฟล็ก `0x0ED5` เทียบ `OUT` แบบ 8 บิตทุกคำสั่งกับลำดับที่คำนวณแยกใน Python และตรวจว่า RAM พาเลตครบ 64 KiB คงค่าเดิม สแตกภายในรูทีนอาจใช้เนื้อที่ต่างกัน จึงวัด `ESP` ที่ขากลับและเทียบสถานะรีจิสเตอร์ที่ส่งกลับให้ caller [ตัวตรวจ I/O](../tools/decomp/tests/dos_far_trace.c) · [สคริปต์บิลด์และรัน](../tools/decomp/tools/run_palette_tests.py)

## ผลตรวจ

| กรณี | สิ่งที่ตรวจ | จำนวน OUT ที่ตรงกัน |
| --- | --- | ---: |
| SINGLE | สีเดียว เริ่มช่อง 7 | 5 |
| STARTUP | 255 สี | 1,021 |
| FULL | 256 สี | 1,025 |
| DACWRAP | ดัชนีเริ่ม `0xFFFE` ส่งค่า 8 บิต `0xFE, 0xFF, 0` | 13 |
| PTRWRAP | พอยน์เตอร์เริ่ม `0xFFFE` แล้ววนเข้า `0x0000` ระหว่างอ่านสี | 13 |
| REVERSE | `DF=1` เริ่มที่ `0x0001` แล้วย้อนผ่าน `0x0000` ไป `0xFFFF` | 13 |
| ZERO | `CX=0` ทำให้ลูปวน 65,536 ครั้ง | 262,145 |

ผลทั้ง 7 กรณีตรงกันทั้งสองวิธี ตัวอย่างการรายงานผลต่างใช้จงใจเปลี่ยนค่าที่ส่งออกใน trace ตัวอย่างจาก `0xFF` เป็น `0xFE` ได้ข้อความ `OUT #1: expected 0x3c6=0xff, got 0x3c6=0xfe` [ผลทดสอบและ SHA-256 ของลำดับ OUT กับ DAC](evidence/2026-12-05-modern-os-port-1-2/palette-tests.json) · [ผลจากสคริปต์](evidence/2026-12-05-modern-os-port-1-2/palette-output.txt)

รอบแรกบน DOSBox พบ `SINGLE: DOS VGA DAC index 248/R: original 0x00, C 0x15` ทั้งที่รีจิสเตอร์และทุกคำสั่ง OUT ตรงกัน จุดต่างอยู่นอกช่องที่กรณี SINGLE เขียน เมื่อจัดชุดรันทุกรณีใน DOSBox เดียว กลุ่ม C เริ่มต่อจาก ZERO ของกลุ่มเดิม ซึ่งเขียนครบทั้ง DAC หลักฐานสอดคล้องกับการที่การตั้งโหมด 13h ทิ้งค่าสีบางช่องจากรอบก่อน จึงเพิ่มการล้างทั้ง 256 ช่องก่อนเข้ารูทีนทุกครั้ง ผลอ่านกลับรวมช่องที่ไม่ได้แก้ผ่านหลังเปลี่ยน fixture [บันทึกรัน DOSBox](evidence/2026-12-05-modern-os-port-1-2/dosbox.log)

รอบ 32 บิตบิลด์ตัวตรวจ `reader_test` กับ `wav.c` และ `solo.c` จากนั้นรันภายใต้ PMODE/W ของ ROAD ที่แพตช์แล้ว ตรวจค่า PCM, การวนบัฟเฟอร์, pause/resume, การตัดท้ายแทร็ก 2 สองวินาที, การเล่นแทร็ก 19 จนจบ และข้อความระบุ `TRACK07.WAV` เมื่อขาดไฟล์ เพิ่ม `--road` และ `--dosbox` ให้สคริปต์เดิมเพื่อระบุชุดพร้อมเล่นกับตัวรันที่ใช้ จุดตรวจของขั้น 1.2 คือสถานะขากลับ, DAC readback และผลทดสอบ protected mode [ผลทดสอบ 32 บิต](evidence/2026-12-05-modern-os-port-1-2/protected-wav-output.txt) · [diff ของสคริปต์](evidence/2026-12-05-modern-os-port-1-2/check-wav-reader-input.patch)

## ทำซ้ำ

รันจากรากโปรเจกต์ ให้ `wrf_game` ชี้ไปยังรากชุดที่ `.pyz` เตรียมเสร็จแล้วซึ่งมี `WorldRal/` และ `wrf/` ใช้โฟลเดอร์ผลลัพธ์ใหม่ หากต้องสร้างชุดพร้อมเล่นใหม่ ใช้ขั้นตอนเตรียมชุดใน [สคริปต์ขั้น 1.1](../tools/decomp/tools/run_reference.sh)

```sh
wrf_game=/tmp/wrf-prepared
wrf_dosbox="$PWD/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox"
python3 tools/decomp/tools/run_palette_tests.py \
    "$wrf_game/WorldRal/LOGO/FADE.EXE" "$wrf_dosbox" /tmp/wrf-palette-results
python3 scripts/check_wav_reader.py \
    --road "$wrf_game/WorldRal/ROAD.EXE" --dosbox "$wrf_dosbox"
```

คำสั่งแรกพิมพ์ PASS เจ็ดกรณีและตัวอย่างผลต่าง พร้อมสร้าง `palette-tests.json` และ `dosbox.log` คำสั่งที่สองพิมพ์ PASS เมื่อโค้ด C ที่บิลด์รันผ่านชุดตรวจภายใต้ PMODE/W
