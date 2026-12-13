# ย้ายการเขียนผลการแข่งขันของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, result writer, finish, QUIT, A000:FA00, RALLY, LE, DOSBox

บิลด์ DOS `ROAD.EXE` รวมส่วนขับบน Scotland 16 งานและตัวเขียนผลการแข่งขันใหม่ ครอบคลุมจบปกติที่ส่งผลไป `HISORT.EXE` กับ `GOV.EXE` และ `QUIT` ที่กลับ `START.EXE` [แผน ROAD](ROAD_PHASE_1_3_9_PLAN.md) · [ทางจบอ้างอิง](2026-12-06-road-finish-dosbox.md) · [ทาง QUIT อ้างอิง](2026-12-06-road-quit-dosbox.md)

## จุดเขียนผลร่วม

ตรวจรุ่น WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 แบบ raw x86 32 บิตฐาน 0 และ GNU objdump ออฟเซ็ตไฟล์ลบ `0xDE00` ได้พิกัด LE ออบเจ็กต์ 1 สแกน `CALL/JMP rel32` และตาราง fixup สำหรับทางเข้าที่ศึกษา พบ `0x59583` เรียก `0x2471D` ในช่วงเฟดหลังแข่ง เมื่อค่า `0x593E2` ถึง `0x118` คำสั่งถัดไปเรียก `0x59CC8` ซึ่งเขียนธงออกที่ `0x22B1A` แล้วคืน [assembly และไบต์](evidence/2026-12-07-road-result-c/result-sites.asm) · [หลักฐาน REA](evidence/2026-12-07-road-result-c/rea-result-bundle.json)

| จุดตรวจ | ออฟเซ็ตไฟล์ จำนวนไบต์ และ Evidence ID |
| --- | --- |
| ตัวเขียนผลและตัวเลือกขาออก | `0x324B1` · 542 · `ev_ea423a667a2eaebcc984424e4ec6ac2d934acc8a4152da19a6902087d69ff335` |
| ทางเรียกหลังเฟด | `0x67352` · 83 · `ev_6727721c6c102f5b4af08c3a13a55f5bb05de93f9c8233b736a53c229563f4e6` |
| กดยืนยัน QUIT | `0x67C5A` · 47 · `ev_06337718d36bf1e850a96936c6b8f041d98c879a09acfd53d0e0156754dca494` |
| จุดเข้าอัปเดตอันดับ | `0x6A085` · 161 · `ev_03cf1ad1b79bdd2914c094ecc11fb5672fb592b9d3bebc8b4fd5f1876a015507` |

ปลายทางของการเขียนคือ VGA `A000:FA00` คำนวณตำแหน่งใน data segment เป็น `0xAFA00 − D LE[0x155]` บล็อก 219 ไบต์ประกอบด้วย 8 ระเบียนขนาด 24 ไบต์และส่วนควบคุม 27 ไบต์ ฝั่ง RALLY คัดลอกบล็อกนี้เมื่อ DOS คืนมาจาก ROAD

- **จบปกติ** ทาง `0x2471D` ใช้รถคันแรกที่เปิดบิต 0 ในธง `รถ+0xCC` ถ้ารถคันนั้นเข้าเส้นชัยแล้ว ให้ค้นคู่แข่งที่จบแล้วและมีเวลาเท่ากันตัวแรก ถ้าลำดับเข้าเส้นชัยของรถคันแรกเท่ากับหรืออยู่หลังคู่แข่ง ให้ลดเวลารวมของคู่แข่ง 1 tick แบบ dword รถที่จบแล้วได้ระยะเพื่อเรียงอันดับ `100 − 10 × ลำดับที่จบ` รถที่ยังวิ่งอยู่ได้ตำแหน่งถัดจากกลุ่มที่จบโดยยึดอันดับเดิม และได้เวลารวมศูนย์ ทั้งสองกลุ่มตั้งเลขรอบเป็นศูนย์ จากนั้นตั้งสถานะแข่ง `W 0x59552` เป็น 0 เรียกรูทีนจัดอันดับ `0x5C285` ที่งาน 11 ย้ายเป็น C แล้วตั้งสถานะเป็น 1
- **ออกกลางคัน** เมื่อธง `B 0x59E77` ต่างจากศูนย์ เข้าทางเดียวกับ LE `0x246B1` เขียนเพียง transition `1` ที่ `+0xCB` ค่า `~(uint32_t)B LE[0x5CAC0]` ที่ `+0xCF` และ magic `0x12345678` ที่ `+0xD3` โดยใช้บล็อกเดิมต่อ ทางเขียน transition `−1` ที่ `0x246E7` เป็นคนละจุดเข้า สแกนรอบนี้ไม่พบ CALL/JMP rel32 หรือ fixup ที่ชี้จุดนั้น งานนี้ตรวจรับทางจบปกติและ QUIT ที่เรียกผ่าน `0x59583`

| ตำแหน่งผลจบปกติ | ข้อมูลที่เขียน |
| --- | --- |
| แต่ละระเบียน `+0x00/+0x04/+0x08` | ชนิดรถจาก `W รถ+0xB6` ขยายเป็น dword, ธง `D รถ+0xCC` และ dword `+4` จากรายการประกอบที่ `0x5C3A4` ค้นโดยใช้ตัวชี้รถเป็นกุญแจ |
| แต่ละระเบียน `+0x10/+0x14` | เวลารวมและเวลารอบดีที่สุดจาก `D รถ+0xD4/+0xE0` คง dword เดิมที่ `+0x0C` ของแต่ละระเบียน |
| บล็อก `+0xC0/+0xC3/+0xC7` | ชื่อคนขับ 3 ไบต์จาก `0x246AE` ค่าที่เลือกจาก `D 0x2499C` และค่าสนามจาก `D 0x593DA` |
| บล็อก `+0xCB/+0xCF/+0xD3` | transition `6` ค่า options ที่กลับบิต และ magic `0x12345678` คง dword ท้ายที่ `+0xD7` |

## บิลด์และผล DOSBox

GCC i386 แบบ freestanding กับ GNU Binutils ต่อโค้ด 578 ไบต์รวม padding 3 ไบต์ที่ LE `0x19D659` รักษา 414 หน้าและ fixup 4,613 จุด เปลี่ยน CALL ที่ LE `0x59583` (file `0x67B83` ในบิลด์รวม) จาก `e895b1fcff` เป็น `e8d4401400` ให้เข้า ABI `0x19D65C` และ C `0x19D681` ABI คำนวณฐานโหลด รักษารีจิสเตอร์ผู้เรียก และใช้ตัวเชื่อมเรียกรูทีนจัดอันดับของงาน 11 บิลด์ใช้งาน SHA-256 `37cf104ae76adbd205e9331ec02d34627ce816a09620483eef30e30368beaf2a` [ซอร์ส C](../tools/decomp/src/dos/road_result.c) · [ตัวเชื่อม](../tools/decomp/src/dos/road_result_abi.S) · [สคริปต์บิลด์](../tools/decomp/tools/build_road_result.py) · [ผลแพตช์](evidence/2026-12-07-road-result-c/release-patch.json) · [assembly ที่บิลด์ได้](evidence/2026-12-07-road-result-c/result-payload.asm)

- **C และ LE ผ่าน 10 กรณีต่อฝั่ง เท่ากันครบ 29,130 ไบต์** โพรบเข้าที่ CALL ของฉาก LE `0x646C3` หลังโหลด Scotland ตั้งระเบียนรถ อันดับ ข้อมูลประกอบ และค่าตั้งต้นใน VGA แล้วใช้ปลายทางที่อ่านได้จาก CALL เขียนผลจริง แต่ละผลยาว 2,913 ไบต์ รวมสถานะแข่งและอันดับ HUD ระเบียนรถแปดคัน ตารางอันดับที่แปลงตัวชี้เป็นออฟเซ็ตสัมพัทธ์ บล็อก VGA 219 ไบต์ และไบต์ขอบสองข้าง ครอบคลุมรถจบสลับลำดับ เวลาเสมอ ผู้เล่นคนละช่อง รถที่ยังจบไม่ครบ และ `QUIT` ที่รักษาไบต์อื่น ผล SHA-256 `23c3cca8c97e7b92593461bdbf962b5ec9de2829817ced666c380d7e761b4c1d` [โพรบ](../tools/decomp/tests/road_result_probe.S) · [รายงาน C](evidence/2026-12-07-road-result-c/result-c-report.json) · [รายงาน LE](evidence/2026-12-07-road-result-c/result-le-report.json) · [อินพุต](evidence/2026-12-07-road-result-c/result.in.gz) · [เอาต์พุต](evidence/2026-12-07-road-result-c/result.out.gz)
- **จบจริงจากสถานะใกล้เส้นชัย** โพรบจบอ่านปลายทาง CALL จาก EXE ที่ใช้จริงแล้วเรียกก่อนเก็บ trace โพรบของรุ่น WAV งาน 11 และงาน 16 ยังบิลด์ได้แฮชเดิมทั้งสามรุ่น บิลด์ใหม่เก็บเหตุการณ์เข้าเส้นชัยครบ 8 คัน ผู้เล่นอันดับ 8 เวลารวมและรอบดีที่สุด 582 tick RALLY รับ 219 ไบต์ตรงกันและเลือก `HISORT.EXE` ตามด้วย `GOV.EXE` ภาพ 320×200 ที่อ่านผลได้ก่อนเปลี่ยนฉากคือเฟรม 3708 ณ 52.906 วินาที [รายงานจบ](evidence/2026-12-07-road-result-c/finish-report.json) · [พิกัดเฟรม](evidence/2026-12-07-road-result-c/finish-frame.json) · [ภาพจบ](evidence/2026-12-07-road-result-c/scotland-finished.png)
- **QUIT จากรอบแข่งจริง** DOSBox ขับถึงรอบ 1/4 เปิดเมนูพัก เลือก QUIT และยืนยัน RALLY รับ 219 ไบต์ตรงกับ ROAD แล้วเปิด `START.EXE` รอบใหม่ด้วย transition 1 แฮชของบล็อกผลตรงกับหลักฐานอ้างอิงเดิม ภาพ 320×200 ขณะเลือก QUIT ก่อนยืนยันคือเฟรม 3678 ณ 52.478 วินาที [รายงาน QUIT](evidence/2026-12-07-road-result-c/quit-report.json) · [พิกัดเฟรม](evidence/2026-12-07-road-result-c/quit-frame.json) · [ภาพก่อนกดยืนยัน](evidence/2026-12-07-road-result-c/scotland-quit.png)

## ทำซ้ำ

ใช้ชุดเกม WAV, Python 3, GCC i386, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` ชุดเข้าเมนูใช้ X11 ส่งปุ่มและบันทึก AVI รันจากรากโปรเจกต์ด้วยไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/result-c/recheck

python3 -B tools/decomp/tools/build_road_result.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_result_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-c" --implementation c
python3 -B tools/decomp/tools/check_road_result_dosbox.py "$game" "$dosbox" "$handoff" "$out/exact-le" --implementation le
cmp "$out/exact-c/dosbox/RESULT.OUT" "$out/exact-le/dosbox/RESULT.OUT"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
cmp "$out/finish/ROAD.OUT" "$out/finish/RALLY.OUT"
cmp "$out/quit/ROAD.OUT" "$out/quit/RALLY.OUT"
```

ผลที่คาดคือค่าดิบผ่าน 10 กรณีต่อฝั่งและ `cmp` คืนศูนย์ทุกคู่ ทางจบได้ transition 6 และทาง QUIT ได้ transition 1 ใช้ `gzip -dc` อ่านข้อมูลดิบในหลักฐาน
