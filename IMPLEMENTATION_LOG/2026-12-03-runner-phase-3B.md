# เฟส 3B · จาก START ไปหน้าคะแนนและคำขอเปิด INTRO2

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` · คำค้น START.EXE, HISCORE.EXE, INTRO2.EXE, DOS EXEC, A000:FA00, DSP DAh, 1000:0B12h [แผนเฟส 3](LEAN_GAME_RUNNER_PHASE_3_PLAN.md#เฟสลงมือทำ) · [ภาพและอินพุตของ 3A](2026-12-03-runner-phase-3A.md)

## สร้างและตรวจซ้ำ

ใช้ Linux x86-64, C++17, libx86emu 3.7, X11 และ Python 3 การตรวจใช้หน้าต่าง X11 ที่เข้าถึงได้ผ่าน `DISPLAY` และเริ่มจากสำเนาชุดเกมแพตช์ WAV แยกกันทั้งสองกรณี สคริปต์ส่งคีย์กดและปล่อยไปยังหน้าต่างของตัวรัน รอเหตุการณ์จาก guest เพื่อให้เวลาถือปุ่มตรวจซ้ำได้

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 3.4
python3 scripts/verify_runner.py --game-root . --step 3.5
python3 scripts/verify_runner.py --game-root . --step 2.11
./build/rally --play WorldRal/RALLY.EXE
```

| อินพุตที่เพิ่มสำหรับ 3.4 | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| `WorldRal/HISCORE/HISCORE.DAT` | `148a39fc3d7f9b71ea61280a5f325d2e141cac0f89ff7994e6d23b5ccb153630` |
| `wrf/HISCORE/FLG_TILE.RAW` | `7d190a4611e26b1df57fd70bfd4defefb87aef9ce9a3e39a4cb126eb324669b0` |
| `wrf/HISCORE/PORT16.RAW` | `58299bc7c8703667d330bd39c4c0f853d8c6523d86295190c26c2e00d90f5e80` |
| `wrf/MUSIC/TRACK16.WAV` | `ee29ea3a8c03c03564a6d062d9821a70fc613b6dec4525116353f99bdafdc965` |

## การเปลี่ยนแปลง

```diff
- โหมดเปิดหน้าต่างจบรอบทันทีเมื่อ START ออกจากโปรแกรม
+ คืนสถานะ RALLY หลัง START จบ อ่านขั้นที่ตัวเกมเลือกจาก DS:04F1h เมื่อขอ EXEC
+ ถ้าขั้น 12 โหลด HISCORE และคืนการควบคุมให้ RALLY เพื่อให้เกมเปิด START ใหม่
+ ถ้าขั้น 3 บันทึกคำขอ EXEC ของ INTRO2 แล้วหยุดก่อนโหลด
+ รองรับ SHL r/m,CL และอ้างหน่วยความจำแบบ BX+disp8 ใน handler ของ RALLY
+ รองรับ DSP DAh ให้การถ่ายโอน 8 บิตหยุดเมื่อจบบล็อกปัจจุบัน
```

เมื่อเปลี่ยนฉาก ตัวรันล้างไบต์ scan code ที่ยังค้างในคิวและเปิดรับคีย์อีกครั้งเมื่อฉากถัดไปวาดภาพแล้ว X11 ยังติดตามปุ่มค้างและปุ่มปล่อยระหว่างโหลดฉากเพื่อให้ปุ่มเดิมไม่กลายเป็นการกดใหม่ในฉากถัดไป [การคืนสถานะ RALLY](../src/runner/main.cpp) · [การรันฉากและจุดตรวจ](../src/runner/protected_mode.cpp) · [อินพุต X11](../src/runner/frontend.cpp)

## 3.4 · เปิดหน้าคะแนนและกลับเมนู

1. จาก START รายการแรก กด Down แล้วปล่อยสองครั้งเพื่อเลือก `HIGH SCORES` ที่ index `2` ถือ Enter จนโค้ดยืนยันตัวเลือกที่ LE object 1 + `24E0Eh` แล้วปล่อย
2. START เขียน `0Ch` ที่ offset `CBh` ในบล็อก 219 ไบต์ที่ `A000:FA00h` และคืนรหัส 0 RALLY คัดบล็อกกลับที่ `DS:0610h` อ่านรหัสลูกผ่าน `AH=4Dh` และสั่ง EXEC `C:\WorldRal\hiscore\hiscore.exe`
3. HISCORE เข้า MZ ที่ `0000:005Eh` จากนั้น PMODE/W โหลด LE หัวอยู่ที่ file offset `2728h` และข้อมูลหน้าแรกอยู่ที่ `6400h` entry object 1 + `0348h` รัน `E9 2C 28 02 00` ไปที่ `22B79h` ในโหมด 32 บิต
4. เกมอ่านตารางคะแนน 512 ไบต์และข้อมูลภาพจาก `FLG_TILE.RAW` กับ `PORT16.RAW` จากนั้นขอ `TRACK16.WAV` ตัวตรวจเก็บเฟรม VGA 320×200 ที่ object 1 + `4E5D7h` หลัง `REP MOVSD` จำนวน 16,000 dwords ลง `A0000h` และส่งไปยังหน้าต่าง X11
5. กด Esc จน HISCORE ถึงแขนง `45B23h` หลังตรวจตารางปุ่มที่ `DS:0903h` แล้วปล่อย HISCORE คืนรหัส 0 RALLY ตั้งขั้น `1` ตามโค้ดใน handler `1000:0EF9h` และโหลด START ใหม่ สคริปต์ยืนยันว่าเมนูแสดงและกลับมารอปุ่มที่รายการแรก แล้วปิดหน้าต่าง

## 3.5 · เลือกเริ่มแข่งจน RALLY ขอ INTRO2

ใช้สำเนาอีกชุดและกด Enter ที่รายการ `START` index `0` START เขียน `03h` ที่ offset `CBh` ของบล็อกเดียวกันและออกด้วยรหัส 0 ตัวตรวจเทียบข้อมูลทั้ง 219 ไบต์ก่อนและหลัง RALLY คัดกลับ แล้วตรวจ `AH=4Dh` ได้ `AL=0` จากนั้น RALLY ส่งคำขอ `AX=4B00h` ที่ `1000:0A17h` สำหรับ `C:\WorldRal\go\intro2.exe` สำเนาทดสอบไม่มีไฟล์ INTRO2 ตัวรันหยุดที่คำขอนี้พร้อมจำนวนโปรแกรมลูกที่โหลดเท่าเดิม

## หลักฐานจากการวินิจฉัย

- ทดลองแยกเส้นทางเมนูโดยให้บิลด์ชั่วคราวคืนรหัส 0 จาก FADE หลัง RALLY โหลดไฟล์ เพื่อย่นเวลาฉากเปิด รอบแรกปล่อย Enter ทันทีหลังเห็น `1Ch` ที่พอร์ตคีย์บอร์ด ปุ่มถูกปล่อยก่อนลูป START ตรวจเลือกเมนู จึงแก้สคริปต์ให้รอแขนงยืนยัน `24E0Eh` ก่อนปล่อย
- ทางออกของ START เขียน `DAh` ไปพอร์ต DSP `22Ch` ตัวจำลองเดิมหยุดที่คำสั่งนี้ จึงเพิ่มการจบ auto-init DMA ที่ขอบบล็อก DSP การทดสอบเฟสนี้ครอบคลุมการปิดไดรเวอร์ระหว่างเปลี่ยนฉาก [คู่มือ Creative Sound Blaster](https://pdos.csail.mit.edu/6.828/2008/readings/hardware/SoundBlaster.pdf#page=45)
- หลัง START ออก บิลด์แรกที่เดินถึง RALLY หยุดที่ `1000:0B12h` ซึ่งเป็น `D3 E3 / SHL BX,CL` คำสั่งใกล้กันที่ `1000:0B18h` ใช้ `MOV EAX,[BX+0Bh]` อ่านขั้นที่ START เขียนไว้ ไบนารี RALLY ที่ตรวจมี SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` พิกัดของ START อ้างจากไฟล์ SHA-256 `3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a` [ตารางส่งต่อของ RALLY](2026-12-02-rally-dispatch.md) · [ตัวประมวลผล real mode](../src/runner/real_mode.cpp)
- ผลจากรอบแยกยืนยันว่า Esc ทำให้ HISCORE เข้าทางเฟดและคืนการควบคุม และ Enter ที่ START ทำให้ RALLY ขอ INTRO2 ส่วนผลตรวจรับใช้ตัวรันที่เล่นฉากเปิดครบและรวม WAV ในสำเนาทดสอบ
- ทดสอบ DSP แยกด้วยวง DMA 8 ไบต์และบล็อก DSP 4 ไบต์ เมื่อสั่ง `DAh` หลังอ่านไป 1 ไบต์ ตัวจำลองส่งจบบล็อกที่ 4 ไบต์แล้วหยุด แม้เวลา guest เดินต่อ

```sh
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 --start-address=0x10af8 --stop-address=0x10b59 WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 --start-address=0x10ef9 --stop-address=0x10f25 WorldRal/RALLY.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x4bf1a --stop-address=0x4bf30 WorldRal/HISCORE/HISCORE.EXE
objdump -D -b binary -m i386 -M intel --start-address=0x549bc --stop-address=0x549db WorldRal/HISCORE/HISCORE.EXE
```

ผลตรวจรับ 3.4 และ 3.5 ผ่าน บิลด์ด้วย `-Werror` ผ่าน ชุดตรวจย้อนหลัง 1.1–1.9 กับ 2.1–2.11 ผ่านครบ และ 3.3 ยืนยันอีกครั้งว่ากดขึ้นลงแล้วปล่อยปุ่มได้ตามเดิม รวมถึงการล้างปุ่มเมื่อเสียโฟกัส
