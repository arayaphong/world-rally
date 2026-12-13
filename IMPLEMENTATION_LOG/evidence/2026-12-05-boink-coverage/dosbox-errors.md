# ผลตรวจทางผิดพลาดของ BOINK บน DOSBox

ใช้ BOINK ต้นฉบับหลังแพตช์ WAV SHA-256 `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` กับฉบับ C ก่อนแก้ SHA-256 `9351599653a647c9b7df78ef4a3aabc1339991c522b47b9c29a4edc52545f9cf` และฉบับทดลองหลังแก้ SHA-256 `1d110b3584fc6c19bcd077b2cde1afbbe249a84adee277a0e0de16b9a778bf35` ใช้ DOSBox Staging 0.83.1 (8888e) แบบ offscreen และตัวประกอบ DOS EXEC 16 บิตที่เก็บ VGA mode, PIC masks, เวกเตอร์ IRQ0/IRQ1/IRQ7 ใน IVT และ SHA-256 ของสถานะ `A000:FA00` ทั้งก่อนและหลังลูกคืนการควบคุม พร้อมรหัส DOS, ข้อความ console และ `WAVERROR.TXT` กำหนดเวลา 12 วินาทีต่อการรันและแยกสถานะหมดเวลาออกจากการคืนสำเร็จ [ผลก่อนแก้ 18 คู่](dosbox-errors-before.json) · [ผลหลังแก้ 24 คู่](dosbox-errors-after.json) · [ตัวตรวจ](../../../tools/decomp/tools/check_boink_dosbox_errors.py) · [โปรแกรมแม่ DOS](../../../tools/decomp/tests/boink_dosbox_error_probe.c)

## จุดที่ตรวจใน ELF อ้างอิง

- อ่านค่าในเลย์เอาต์ analysis base `0x10000` จาก ELF SHA-256 `0dd1322c808be0ab45022b069beb787f36c6b38fda4bf111a40a9180f7747c32` ใช้ GNU objdump 2.47 และหลักฐาน REA/Ghidra รอบก่อน ผัง `0x32C04–0x32C53` อ่าน ROOTS แล้ว `0x32C54–0x32C91` เปิด SETUP ด้วย DOS access mode 2 อ่านทับค่าเริ่มต้นที่ `0x32792` แล้วพยายามเลือกโฟลเดอร์ข้อมูล จุดเริ่มต้น `0x32172` เคลียร์เฉพาะ magic ผลคือ CFG หายหรือ magic ผิดคืน 1 แต่ CFG ที่มีเพียง magic `0x0B` ใช้ค่าเริ่มต้นส่วนที่เหลือและคืน 0 ROOTS ว่าง สั้น หรือปลายทางเข้าไม่ได้คืน 0 โดยรักษาสถานะก่อนฉากตามผลรัน ขณะที่ ROOTS หายคืน 2 [หลักฐานดั้งเดิม](../2026-12-05-boink-c-rebuild/reference-timing.md)
- รูทีนที่ `0x107F6–0x10831` เปิดไฟล์ที่จำเป็นและคืน DOS 2 ในโหมด VGA 3 พร้อมพาธบน console เมื่อเปิดไม่ได้ ตารางที่ `0x24BC3` เลือกฟอนต์ 5 ไฟล์ก่อนตรวจโหมดวีดีโอที่ `0x1094D` และกำหนดรหัส 7 ที่ `0x321B1` เมื่อโหมดผิด ตารางชื่อฉากที่ `0x3B356` และตารางพาธ RAW ที่ `0x3B46A` มีรายการที่ตั้งใจเว้นว่าง ใช้กรณีรหัส `FFFFFFFB` ตรวจว่ารายการว่างไม่เปิดฉาก
- ไม่มีไฟล์เอฟเฟกต์ MOD ส่ง DOS 2 ไฟล์ MOD สั้นส่ง DOS 6 ค่าการ์ดไม่รู้จักหรือไม่มีฮาร์ดแวร์ส่ง DOS 2 ไฟล์ WAV หายและ WAV ที่อ่านไม่ครบยังคืน DOS 0 โดยเปิดรายงานข้อผิดพลาด WAV ตามเดิม
- RAW ของ Scotland ที่ตัดเหลือ 1,000 ไบต์สร้างกรณีตั้งใจให้ C ปฏิเสธด้วย DOS 2 และเปลี่ยนเป็น VGA 3 ต้นฉบับคืน DOS 0 รอบแรก DOSBox รายงาน illegal read และ write อย่างละ 2 ในกรณีนี้ แต่รอบสุดท้ายไม่รายงาน และเคยพบข้อความเดียวกันเมื่อลอง CFG สิทธิ์อ่านอย่างเดียว จึงบันทึกเป็นสิ่งที่สังเกตได้ขึ้นกับรอบ การตัดสินใจปฏิเสธ RAW สั้นอาศัยการตรวจขนาดก่อนถอดภาพ ซึ่งทำซ้ำได้ทุกครั้ง

## ทำซ้ำ

จากชุดเกมที่เตรียมด้วย `prepare-world-rally.pyz` ใช้ผลบิลด์ล่าสุดของ `build_boink_c.py` เป็น argument ลำดับที่สาม

```sh
python3 -B tools/decomp/tools/check_boink_dosbox_errors.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/coverage/BOINK-errors-v3.EXE \
  build/boink/coverage/recheck-errors
```

ตัวตรวจเพิ่มคู่ `effect_bank_exceeds_reference_heap` ด้วยการยืด `EXTRA.MOD` ไปถึง 64 MiB โดยรักษาไบต์ข้อมูลเดิม ต้นฉบับใช้พื้นที่ว่างที่ `0x68A13` และกันไว้ `0xF800` ไบต์ ถ้าไฟล์ใหญ่กว่าพื้นที่ที่ใช้ได้ให้ตั้ง DOS 4 ที่ `0x3229D` บิลด์ระหว่างพัฒนา `5f469c3f` คืน DOS 0 เพราะอ่านเฉพาะ sample ที่ต้องใช้ ซอร์สปัจจุบันตรวจขนาดเต็มกับหน่วยความจำที่ DOS extender รายงาน ทั้งสองฝั่งคืน DOS 4 พร้อมข้อความเดียวกัน [ผลก่อนแก้](effect-bank-before.json) · [ผลชุดตรวจล่าสุด](dosbox-errors-verified.json)

ผลที่คาดจากชุดปัจจุบันคือ 24 คู่ตรงตามข้อมูลขาเข้าและขาออก อีกหนึ่งคู่ RAW สั้นคืน DOS 2 ในฉบับ C และ DOS 0 ในต้นฉบับ การเปลี่ยนเป็น VGA 3 ทำให้ข้อมูลที่อ่านจาก `A000:FA00` เปลี่ยนเหมือนกับทางไฟล์รูปภาพหาย โพรบตรวจ PIC และเวกเตอร์แยกจาก VRAM และตรวจว่า DOSBox ไม่รายงาน invalid memory access ของ C ไดเรกทอรีผลลัพธ์ต้องเป็นชื่อใหม่ `--observe-only` ใช้เก็บผลระหว่างไล่ความต่าง

## จำลอง DPMI 0100h ล้มเหลว

โพรบ runner ปฏิเสธการขอ DMA ในคำสั่ง `INT 31h AX=0100h` ครั้งแรกจากโค้ด 32 บิตของ BOINK โดยส่ง carry และ AX 8 กลับ ต้นฉบับเข้าทาง ELF `0x68ED8 → 0x68EE7 → 0x323E4` และล้างรหัส 9 ที่ `0x3242D` ก่อนจบจริง ผลคือ DOS 0, VGA 13h, ไม่มีเฟรมฉากหรือ PCM และบล็อก 219 ไบต์คงเดิม ฉบับ C ก่อนแก้คืน DOS 9 ใน VGA 3 หลังแก้คืนผลตรงกัน [ผลก่อนแก้](dma-failure-before.json) · [ผลหลังแก้](dma-failure-verified.json)

รอบสำรวจนี้ใช้ `trace_boink_addresses.py --card 0x21 --fail-dma-allocation` ดูทาง DMA ส่วนชุดตรวจรับปัจจุบันจำลอง DPMI ส่ง carry ใน DOSBox ตามบันทึกของบิลด์รวม สตริงข้อความ #8 ของ CD-ROM ยังอยู่ใน EXE อ้างอิง ทาง `0x32326` กระโดดข้ามการตั้งข้อผิดพลาดของ CD ในชุด WAV ที่ใช้เปรียบเทียบ [ผลจำลองบน DOSBox](../../2026-12-05-boink-dosbox-validation.md)

## ถ้วยและสนามครบทั้ง 16 คู่

ตรวจเพิ่มด้วยตัวรัน `--inspect-boink` แบบเปิด BOINK โดยตรง ป้อนถ้วยและสนามในบล็อก VGA `0xC7` เป็น dword กลับบิตของ `(cup << 8) | track` โดยเลขถ้วยและสนามเริ่มที่ศูนย์ ใช้ค่าเสียงเริ่มต้นของชุดเตรียมในทั้ง 32 การรัน สองไบนารีคืน DOS 0 และ VGA 13h รักษาบล็อก 219 ไบต์ครบ และให้เฟรม VGA สุดท้ายตรงกันทุกไบต์ทั้ง 16 คู่ [ผลเทียบสนาม](boink-circuits.json) · [ตัวตรวจสนาม](../../../tools/decomp/tools/check_boink_circuits.py)

```sh
python3 -B tools/decomp/tools/check_boink_circuits.py \
  build/boink/rebuild/verified-c/game build/boink/coverage/rally \
  build/boink/coverage/BOINK-errors-v3.EXE build/boink/coverage/recheck-circuits
```
