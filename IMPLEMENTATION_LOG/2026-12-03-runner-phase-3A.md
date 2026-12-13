# เฟส 3A · ส่งภาพ VGA ขึ้น X11 และควบคุมเมนู START

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` · คำค้น VGA Mode 13h, RGB, X11, XWayland, START.EXE, scan code set 1, PIT, make/break [แผน 3A](LEAN_GAME_RUNNER_PHASE_3_PLAN.md#เฟสลงมือทำ) · [จุดส่งต่อจากเฟส 2](2026-12-03-runner-phase-2-9-11.md)

## สร้างและตรวจซ้ำ

ใช้ Linux x86-64, C++17, libx86emu 3.7, X11 1.8.14 และ Python 3 บิลด์ต้องมีเฮดเดอร์และไลบรารีของ X11 การตรวจ 3.2–3.3 ใช้ `DISPLAY` ที่เข้าถึงได้ ทดสอบบน XWayland โดยส่งเหตุการณ์ไปที่หน้าต่างของตัวรันที่เปิดสำหรับรอบนั้น สคริปต์สร้างสำเนาชั่วคราวของชุดเกมแพตช์ WAV ตามรายการเดิมของ 2.11

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 3.1
python3 scripts/verify_runner.py --game-root . --step 3.2
python3 scripts/verify_runner.py --game-root . --step 3.3
python3 scripts/verify_runner.py --game-root . --step 2.11
./build/rally --play WorldRal/RALLY.EXE
```

| อินพุต | SHA-256 |
| --- | --- |
| `WorldRal/RALLY.EXE` | `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` |
| `WorldRal/LOGO/LOGO.DAT` | `5da3992b8dd44da72d38b25dfb012dca00b08be02920d880ab79d98656e22ad9` |
| `WorldRal/START/START.EXE` | `3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a` |
| `wrf/START/BG_LOGO.RAW` | `ffe180b6f66267c674d4a48bf73dbe3cef68e24b2089ab06ea7b1c025fee8cf6` |

## การเปลี่ยนแปลง

```diff
- รอบเปิดเกมตรวจเฟรม VGA แบบดัชนีแล้วจบที่ลูปรอของ START
+ 3.1 ใช้ตัวแปลง VGA → RGB กับเฟด FADE และเมนู START แบบ headless
+ 3.2 เดิน CPU เป็นช่วงแล้วส่ง RGB ไปยังหน้าต่าง X11 640×400
+ 3.3 รับ X11 KeyPress, KeyRelease และ FocusOut ผ่านคิวไปยัง guest port 60h
+ --play เปิดหน้าต่าง รันถึง START และจบเมื่อปิดหน้าต่างหรือ START คืนการควบคุม
```

- ตัวแปลงภาพอ่าน 64,000 ไบต์ที่ `A0000h` คูณ masked color index ด้วยสามเพื่อเลือก RGB ในพาเลต ขยาย DAC 6 บิตด้วย `(dac << 2) | (dac >> 4)` หน้าต่างใช้ XImage ขยายพิกเซล 2× ด้วย CPU และวาดใหม่เมื่อ RGB เปลี่ยนหรือ X11 ขอให้วาด
- ตัวรันเปิดช่องประมวลผลเหตุการณ์ทุก `17,045` หน่วยเวลา guest ในการรันพร้อมหน้าต่าง ระหว่างเปิดเกมให้ CPU เดินเต็มความเร็วและจำกัดความถี่ส่งเฟรมฝั่งโฮสต์ เมื่อเมนูพร้อมจึงกำกับรอบหน้าต่างตามคาบ VGA ราว 14.3 มิลลิวินาที ตัวจำลอง PIT ยังเป็นแหล่งจังหวะของโค้ดเกม
- หน้าต่างส่ง scan code set 1 ผ่าน FIFO และให้เกมอ่านหนึ่งไบต์ต่อการอ่านพอร์ต `60h` `Up` ใช้ `E0 48 / E0 C8` และ `Down` ใช้ `E0 50 / E0 D0` ส่วน Enter, Space และ Esc ใช้ make code `1C, 39, 01` ตามลำดับ ตัวรันบันทึกปุ่มค้างเพื่อกรอง auto-repeat และเพิ่ม break code ของปุ่มที่ค้างเมื่อเสียโฟกัส

[ตัวแปลงจอและคิวปุ่ม](../src/runner/frontend.cpp) · [รอบประมวลผลและจุดสังเกต START](../src/runner/protected_mode.cpp) · [ตัวทดสอบ X11](../scripts/runner_x11.py) · [ชุดตรวจแต่ละขั้น](../scripts/verify_runner.py)

## ผลตรวจ 3.1 และ 3.2

| จุดตรวจ | ผล |
| --- | --- |
| FADE ระเบียน `0000h` | ดัชนีพิกเซล FNV-1a `81A10650h` คงเดิม RGB เปลี่ยนจาก `B73F3CC5h` เป็น `390FD2E1h` |
| FADE ระเบียน `4544h` | ดัชนีพิกเซล `D595C92Ah` คงเดิม RGB เปลี่ยนจาก `69A841C5h` เป็น `C3016DFDh` |
| เมนู START ใน 3.1 | พื้นหลัง 120 แถวแรกได้ RGB FNV-1a `F3BDEF86h` ตรงกับผลแปลงแยกจาก RAW เฟรมเต็มได้ `9F7E9FA9h` และหยุดแบบไม่มีอินพุตที่ object 1 + `231E1h` |
| หน้าต่าง 3.2 | ส่งเมนูไปยัง X11 จริง สคริปต์อ่านจุดตัวอย่างจาก drawable ของหน้าต่างและตรวจ RGB กับการขยาย 2× แล้วส่ง `WM_DELETE_WINDOW` ให้ตัวรันปิดด้วยรหัส 0 |

## จุดสังเกตสำหรับ 3.3

พิกัดโค้ดใน START นับจาก LE object 1 ข้อมูลส่วนนี้เริ่มที่ file offset `6E00h` IRQ0 อ่านพอร์ต `60h` ที่ `23377h` แล้วอัปเดตตารางปุ่มที่ `233DEh` เมนูอ่าน Up จาก `DS:0D0Ah` ที่ `24C8Ah` และ Down จาก `DS:0D12h` ที่ `24D1Bh` ตัวเลือกปัจจุบันอยู่ที่ `DS:069Bh` ตัวตรวจอ่านค่าหลังเกมวนกลับที่ `231E1h` แล้วให้ผ่านอีกสองรอบหลังปล่อยเพื่อยืนยันว่าแถบอยู่กับที่และเฟรมที่วาดทันสถานะ

ผล 3.3 ผ่านที่ตัวเลือก `0 → 1 → 0` และ RGB FNV-1a ของเฟรมเต็ม `9F7E9FA9h → DB5FAE89h → 9F7E9FA9h` พอร์ต `60h` อ่านลำดับ `E0 50 E0 D0 E0 48 E0 C8` ครบทั้งรอบที่สคริปต์ส่งปุ่มปล่อยและรอบที่ส่ง `FocusOut` ขณะกด Down ชุดทดสอบย้อนหลัง 1.1–1.9 และ 2.1–2.11 ผ่านครบ รวมถึง PCM ของ BIGI ใน 2.11

```sh
objdump -D -b binary -m i386 -M intel --start-address=0x2ba8a --stop-address=0x2bac3 WorldRal/START/START.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x2bb1b --stop-address=0x2bb2b WorldRal/START/START.EXE
```

## การทดลองที่ใช้วินิจฉัย

รอบแรกกำกับทุกช่วงตั้งแต่ SETUP และ FADE ตามคาบ VGA ในโลกจริง หลัง 74 วินาทียังอยู่ที่ FADE ระเบียนแรกและใช้เวลา CPU ราว 10 วินาที จึงหยุดรอบนั้นและย้ายการหน่วง CPU มาเมื่อเมนูพร้อม ฉากเปิดยังรับเหตุการณ์และส่งเฟรมตามช่วงเวลา ส่วนการเปิดหน้าคะแนนและเข้าแข่งจะเริ่มจากทางคืนสถานะของ START ใน 3B การตรวจ 3A ใช้ภาพกับคีย์บอร์ด และเสียงยังอยู่ที่อุปกรณ์จำลอง
