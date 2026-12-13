# เฟส 1.8 · ให้ SETUP อ่านและเขียน SETUP.CFG

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md) · [จุดเริ่มจากขั้น 1.7](2026-12-03-runner-phase-1-7.md)

## สร้างและตรวจซ้ำ

ใช้ Linux, Bash, C++17, `libx86emu` 3.7 และ Python 3 สคริปต์คัดลอกไฟล์ชุดเล่นด้านล่างลงโฟลเดอร์ชั่วคราว แล้วสั่งเปิด `RALLY.EXE` ให้เรียก `SETUP.EXE` ผ่าน DOS EXEC และ PMODE/W ตามเส้นทางของเกม การเรียกตัวรันตรงด้วย `--step 1.8` จะเขียนไฟล์ตั้งค่าในชุดเกมที่ส่งให้ตัวรัน

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 1.8
```

| อินพุตในชุดเล่น | SHA-256 |
| --- | --- |
| `WorldRal/RALLY.EXE` | `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` |
| `WorldRal/ROOTS.DIR` | `1641f75281e9f35fe8b6bfe2ec3208283de2b135d00908b3ce5209097bd52327` |
| `WorldRal/SETUP/SETUP.EXE` | `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` |
| `WorldRal/SETUP/SETUP.CFG` | `c69968bd80fbafe2fd17275c8ef5a869d4639d96927e79727c3ef154f056995c` |

## สิ่งที่เปลี่ยนในตัวรัน

- เพิ่ม `--step 1.8` ให้รันต่อจากปลายทาง `JMP` ของ LE ในขั้น 1.7 ตัวรันติดตามเฉพาะเหตุการณ์สำเร็จของ `SETUP.CFG` และหยุดเมื่อโค้ด SETUP แบบ 32 บิตได้ควบคุมคืนหลังปิด handle ที่เขียนสำเร็จ โดยตรวจ `CF=0` จากสถานะ CPU ของ guest ที่จุดกลับจริง [จุดเรียก SETUP](../src/runner/main.cpp) · [ตัวรัน protected mode](../src/runner/protected_mode.cpp)
- บริการ DOS ใช้ไฟล์โฮสต์จริง `AH=3Dh` เปิดไฟล์ตามโหมด `AH=3Fh` อ่านเข้า `DS:DX` และส่งจำนวนไบต์จริงคืนใน AX ส่วน `AH=3Ch` สร้างหรือล้างไฟล์ `AH=40h` เขียน `CX` ไบต์จาก `DS:DX` แล้ว flush และ `AH=3Eh` รอผลปิดไฟล์ก่อนบันทึกสถานะสำเร็จ ตัวจำลองจัด handle เดียวที่เลข 5 สำหรับเส้นทางนี้ และส่งผลผ่าน real-mode bridge ของ PMODE/W กลับสู่โค้ด 32 บิต [บริการไฟล์ของตัวรัน](../src/runner/dos.cpp) · [บริการ DOS ที่ใช้เทียบ](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/dos/dos.cpp)
- ใช้จำนวนคำสั่ง guest เป็นนาฬิกาจำลอง PIT channel 0 ที่พอร์ต `40h/43h` และสัญญาณ VGA retrace ที่ `3DAh` ส่ง IRQ0 เข้า IDT ของ guest เมื่อ PIC เปิดช่อง 0 และ CPU เปิด IF เคลียร์สถานะกำลังบริการเมื่อ guest ส่ง EOI หรือเรียกต่อเข้าเวกเตอร์ BIOS ที่อัปเดต tick ที่ `0040:006Ch` พอร์ต gameport `201h` อ่านได้ `FFh` ตามสภาพไม่มีจอย นี่เป็นแบบจำลองจังหวะเพื่อผ่าน SETUP จังหวะภาพ เสียง และการรับอินพุตของเกมเต็มรูปแบบอยู่นอกการตรวจนี้ [ตัวจำลองพอร์ตและ IRQ](../src/runner/protected_mode.cpp) · [gameport ใน DOSBox Staging](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/hardware/input/joystick.cpp)

```diff
  --step 1.7: LE entry → JMP → หยุดที่ object 1 + 38764h
+ --step 1.8: JMP → ตั้งจังหวะ PIT/VGA → เปิด/อ่าน CFG → ล้าง/เขียน/ปิด CFG
+             → กลับไปยัง SETUP แบบ 32 บิตที่ 0860:2F1C1h ด้วย CF=0
```

## การแกะ SETUP.EXE และสิ่งที่พบ

คำถามคือหลัง `JMP` แล้ว SETUP ต้องใช้บริการอะไรจึงเดินถึงการเขียน CFG ได้ หลักฐานอ้างตำแหน่งดิบของไฟล์ LE จาก GNU objdump และแยกจากตำแหน่ง `CS:EIP` ที่ได้ตอนรัน

| ทดลอง | หลักฐานและผล |
| --- | --- |
| รันจากจุดของขั้น 1.7 ด้วยบริการเดิม | หยุดที่ `0860:2F360h` พอร์ต `43h` รับ `30h` ที่ file offset `18F60h` โค้ดอ่านบิต 3 ของ `3DAh` ที่ `18FB8h–18FD0h` เพื่อรอช่วง retrace แล้วอ่านค่าจาก PIT |
| จำลองเฉพาะการอ่านจังหวะ PIT/VGA | ชนเพดานจำนวนคำสั่งที่ `0860:2F4E6h` หรือ file offset `190E6h` เพราะ `CMP AX,[2416Eh]` ตามด้วย `JE` รอให้ตัวนับเปลี่ยน พบรูทีน guest ที่ `3BC28h` ซึ่งเพิ่มตัวนับที่ `3BC72h` และมีทางส่ง EOI ที่ `3BC97h` ก่อน `IRET` เพิ่ม IRQ0 แล้วข้ามลูปนี้ได้ |
| รันต่อเมื่อมี IRQ0 | ที่ `0860:501FCh` หรือ file offset `39DFCh` พบ `OUT DX,AL` โดย `DX=0201h` ตามด้วยอ่านพอร์ตและเช็กบิต 0–1 เมื่อจำลองสถานะไม่มีจอยแล้ว SETUP ส่งคำขอสร้างหรือล้าง CFG |
| จับคำสั่งปิดหลังเขียน | ที่ file offset `18DBAh` มี `MOV EAX,3E00h` แล้ว `INT 21h` ที่ `18DBFh` จุดกลับเป็น `18DC1h` หรือ `0860:2F1C1h` ตอนรัน ค่า `CF=0` ยืนยันว่า DOS ส่งผลสำเร็จกลับถึงโค้ด SETUP |

```sh
exe=WorldRal/SETUP/SETUP.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x18db4 --stop-address=0x18dc4 "$exe"
objdump -D -b binary -m i386 -M intel --start-address=0x18f5e --stop-address=0x19000 "$exe"
objdump -D -b binary -m i386 -M intel --start-address=0x190e6 --stop-address=0x19103 "$exe"
objdump -D -b binary -m i386 -M intel --start-address=0x3bc28 --stop-address=0x3bc9c "$exe"
objdump -D -b binary -m i386 -M intel --start-address=0x39dfc --stop-address=0x39e03 "$exe"
```

## เหตุการณ์ที่ตรวจได้

| ลำดับ | เหตุการณ์บน handle 5 | ไบต์ | CF |
| --- | --- | --- | --- |
| 1 | เปิด CFG | 0 | 0 |
| 2 | ปิด | 0 | 0 |
| 3 | เปิด CFG | 0 | 0 |
| 4 | อ่าน | 68 | 0 |
| 5 | ปิด | 0 | 0 |
| 6 | เปิดแบบล้างเนื้อหา | 0 | 0 |
| 7 | เขียน | 68 | 0 |
| 8 | ปิด | 0 | 0 |

```text
cfg_complete=read=68 written=68 timer_irqs=31 cf=0 resumed=860:2f1c1
```

- สคริปต์ตรวจใช้ Linux inotify ดู `IN_OPEN` → `IN_MODIFY` → `IN_CLOSE_WRITE` ของการเปิดเพื่อเขียนครั้งสุดท้าย แยกจากบันทึก DOS ผลตรวจผ่านทั้งรอบไฟล์ 68 ไบต์เดิมและรอบที่เติมข้อมูลท้ายไฟล์ 288 ไบต์ รอบที่สองเหลือ 68 ไบต์เท่าเดิม และทั้งสองรอบได้ไฟล์สุดท้ายตรงกับไฟล์ที่คัดลอกมาทุกไบต์ [สคริปต์ตรวจ](../scripts/verify_runner.py)
- DOSBox Staging เคยเปิด CFG สองครั้งแล้วเปิดซ้ำด้วย `O_TRUNC` ผลนี้สอดคล้องกับสามครั้งที่ตัวรันใหม่เปิดไฟล์และการตรวจจากโฮสต์ [หลักฐานการเปิดไฟล์เดิม บรรทัด 6–8](logs/re-knowledge-phase-4-open.trace) · [ภาพรวมฉากเปิด](IMPLEMENTATION_LOG/docs/scenes/README.md#opening)
- ชุดตรวจขั้น 1.1–1.8 ผ่านทั้งหมด ขั้น 1.8 ผ่านอีกครั้งด้วยตัวรันที่คอมไพล์ด้วย `-Werror` และ UndefinedBehaviorSanitizer
- เกณฑ์จบของขั้นนี้คือ SETUP ได้ผลปิดไฟล์สำเร็จหลังเขียน รหัสจบของ SETUP และการคืนการควบคุมให้ RALLY เป็นเกณฑ์ของขั้น 1.9 [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md)
