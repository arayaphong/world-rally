# 1.3.2 · สร้าง RALLY.EXE จาก C และตรวจในเกม

เป้าหมายคือใช้โปรแกรมแม่ที่บิลด์ใหม่แทน `WorldRal/RALLY.EXE` แล้วให้เกมจริงเปิดสนาม Scotland และเปิด High Scores กลับเมนูได้ตามเดิม ผู้ใช้เลือกทำ RALLY ก่อนปิดงาน FADE [แผน 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน)

| ไฟล์ | ขนาด | SHA-256 |
| --- | ---: | --- |
| RALLY ตัวอ้างอิงจากชุดเกมที่เตรียมแล้ว | 5,216 | `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` |
| [RALLY ที่บิลด์จาก C](../tools/decomp/bin/RALLY.EXE) | 5,537 | `50f4ceef079c5e9ab770bdb6e37f2746f9ef4461e2f9539745dc59c8d6131f59` |

## จากไบนารีไปเป็นซอร์ส

REA 6.10.1 ใช้ Ghidra 12.2 เปิด DOS MZ ที่ load segment `1000h` สั่ง `batch_decompile` ที่ `0x10000`, `0x10992`, `0x109EB` และ `0x10BDF` สำหรับ entry, การอ่านรากไดเรกทอรี, DOS EXEC และ SETUP ตามลำดับ ตัว decompiler เตือนเรื่องสแตกและ indirect control flow จึงตรวจ assembly เทียบกับตาราง 16 word ที่ `0x104F3` และเรียกรูทีนเดิมโดยตรงในชุดทดสอบ ไบต์แรกของ image อยู่ที่ file offset `0x200` ในตัวอ้างอิง ตำแหน่งในย่อหน้านี้เป็น linear address ตาม REA [pseudo-C ทั้ง 4 จุด](evidence/2026-12-05-rally-rebuild/parent-pseudocode.rea.json) · [ตารางและหลักฐานเดิม](2026-12-05-modern-os-port-1-3-coverage.md)

- [rally_main.c](../tools/decomp/src/dos/rally_main.c) อ่าน `ROOTS.DIR` สูงสุด 512 ไบต์ แยกพาธโปรแกรมกับทรัพยากร ตรวจหน่วยความจำ DOS มากกว่า `6400h` paragraphs เก็บ video mode เดิม ตั้ง mode 13h และเริ่ม stage 2 ด้วย DWORD ค่า 1 ที่ offset `CBh` ของสถานะ ก่อน EXEC เลือกไดรฟ์และไดเรกทอรีของโปรแกรมลูก หลังจบรับ exit code จาก INT 21h/AH=4Dh และคืน video mode กับไดเรกทอรีตามเงื่อนไขเดิม
- [rally_dispatch.c](../tools/decomp/src/dos/rally_dispatch.c) กำหนดชื่อไฟล์ การใช้สถานะและ stage ถัดไปครบ 16 ช่อง แต่ละรอบที่ต้องส่งสถานะคัดลอก 219 ไบต์ระหว่าง DS:0610h กับ A000:FA00h เมนู START ใช้ไบต์ต่ำของ DWORD ที่ CBh เลือกฉาก ส่วน SETUP กับ INTRO2 ตรวจเต็ม DWORD ตัวอย่างที่ต้องแยกคือ stage 9 และ 10 เรียก `logo\fade.exe` เหมือนกัน แต่ stage 9 ส่งและรับสถานะแล้วกลับ START ส่วน stage 10 ข้ามการคัดลอกแล้วไป SPLIT
- [รันไทม์ DOS](../tools/decomp/src/dos/rally_runtime.S) และ [linker script](../tools/decomp/src/dos/rally_runtime.ld) จัด image หนึ่ง segment ล้าง BSS ก่อนเข้า C หดบล็อกหน่วยความจำของ PSP เป็น `0282h` paragraphs ส่ง EXEC parameter block ศูนย์ 14 ไบต์ และเก็บ SS:ESP ข้ามการรันลูก ไฟล์ MZ ไม่มี relocation เริ่มที่ CS:IP `0000:0000` และ SS:SP `0000:2720` สัมพัทธ์กับ load segment ใช้ GCC 16.2.1 `-m16 -march=i386 -Os -ffreestanding` กับ Binutils 2.47 สำหรับคอมไพล์และลิงก์ REA รุ่นที่ใช้มีบริการวิเคราะห์และสร้าง pseudocode
- ที่ `0x10A17` ต้นฉบับเรียก INT 21h/4B00h และที่ `0x10A23` โหลด CS ทับ AX ก่อนตรวจ carry จึงพิมพ์ loader error 7 เมื่อไฟล์ลูกหาย แม้ DOS คืน AX=2 การคืนรหัส 3 จากตัวลูกเป็นคนละทาง โปรแกรมแม่แสดง `(child error #3)` และจบด้วย 14 [assembly ของ DOS EXEC](evidence/2026-12-05-rally-rebuild/exec.rea.json) · [ผลรัน DOSBox](evidence/2026-12-05-rally-rebuild/dosbox-tests.json)

## การบิลด์และการรันซ้ำ

รันจากราก repository บน Linux ที่มี GCC x86, GNU Binutils, C++17, libx86emu, X11, ALSA และ Python 3 ชุดตรวจเกมใช้ X display ที่เปิดหน้าต่างได้ วาง ZIP เกมต้นทางไว้ข้าง `prepare-world-rally.pyz` ใช้ไดเรกทอรีชั่วคราวใหม่สำหรับผลบิลด์และรายงาน

```sh
work=$(mktemp -d)
python3 prepare-world-rally.pyz --output "$work/game"
python3 tools/decomp/tools/build_rally.py "$work/RALLY.EXE"
cmp "$work/RALLY.EXE" tools/decomp/bin/RALLY.EXE
python3 tools/decomp/tools/run_rally_dispatch_tests.py "$work/game/WorldRal/RALLY.EXE" "$work/dispatch.txt"
python3 tools/decomp/tools/check_rally_dosbox.py "$work/game/WorldRal/RALLY.EXE" \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox "$work/dosbox.json"
python3 tools/decomp/tools/check_rally_game.py "$work/game" "$work/game/runtime/rally" \
  "$work/RALLY.EXE" "$work/comparison"
```

เมื่อต้องการเล่นด้วยตัวที่บิลด์ ให้คัดลอก `tools/decomp/bin/RALLY.EXE` ลงที่ `WorldRal/RALLY.EXE` ของ **ชุดที่เตรียมไว้สำหรับเล่น** แล้วเปิด `./run.sh` จากชุดนั้น สำหรับการเทียบสองตัว สคริปต์สร้างสำเนาคนละชุด ตรวจพาธโปรแกรมที่ launcher ส่งให้ process จริงผ่าน `/proc` และตรวจ SHA-256 ของไฟล์เป้าหมาย

runner เดิมหยุดที่ `1000:0901` เพราะ interpreter ของโปรแกรมแม่ไม่รองรับ opcode `FC` (CLD) ของผลบิลด์ ใช้ libx86emu ที่โครงการลิงก์อยู่แล้วสำหรับคำสั่ง real mode ของโปรแกรมแม่ และอ่านจุดตรวจจากตาราง `WRF1` หลัง entry jump ของผลบิลด์ โปรแกรมแม่ยังเป็นผู้เลือกฉากเอง เมื่อ EXEC ล้มเหลวในโหมดเล่น runner ส่งข้อผิดพลาดคืนโปรแกรมแม่เพื่อให้แสดงข้อความและจบเอง สร้าง `prepare-world-rally.pyz` ใหม่ด้วย `scripts/build_prepare_bundle.sh` สมาชิกที่เปลี่ยนคือ `runtime/rally` และ `manifest.json` จึงใช้ runner รุ่นนี้ได้ตั้งแต่เตรียมเกมครั้งแรก [CPU ของ runner](../src/runner/real_mode.cpp) · [จุดตรวจของ runner](../src/runner/main.cpp)

## จุดตรวจและขอบเขตผล

- **ราย handler** เทียบ C กับ machine code ต้นฉบับ 252 กรณี ครบ 16 stage ตรวจชื่อไฟล์ลูก ลำดับบริการ ชุดสถานะทั้ง 219 ไบต์และหมายเลข stage ถัดไป [ผลทดสอบ](evidence/2026-12-05-rally-rebuild/dispatch-tests.txt)
- **DOSBox Staging 0.83.1** ใช้ลูกทดสอบที่ตรวจและเปลี่ยนสถานะเพื่อแยกตรวจการทำงานจริงของ DOS EXEC ผลตรงกัน 5 กรณี ทั้งเส้นทางเปิดถึง START ไฟล์ SETUP หาย ลูกคืน 3 ไฟล์ ROOTS หาย และ ROOTS บนโฮสต์ที่ตั้ง mode 0444 ในสภาพแวดล้อมนี้ DOSBox ยอมเปิดไฟล์ 0444 ด้วย service 3D02h ทั้งสองโปรแกรมจึงคืน 0 การทดลองแรกที่คาดว่า DOS จะคืน access denied ไม่ตรงกับสิทธิ์ที่ mount นี้แสดง [รายงาน](evidence/2026-12-05-rally-rebuild/dosbox-tests.json)
- **กรณีขอบ** รองรับ EOF ที่ท้ายพาธทรัพยากรและไฟล์ ROOTS ว่าง การแบ่งบรรทัดที่ไม่มี CR เลยใช้พาธทรัพยากรว่าง ดัชนี stage นอกตารางให้จบโปรแกรม ถ้าบังคับลูกคืนรหัสมากกว่า 29 จะแสดงเลขรหัสโดยตรง ต้นฉบับอ่านข้อมูลเลยท้ายตารางข้อความ กรณีเหล่านี้อยู่นอกข้อมูลที่ฉากเกมทั้งสองเส้นทางสร้าง

## ผลตรวจรับผ่าน run.sh

**ผ่าน 1.3.2** ทั้งสองชุดอ่าน ROOTS.DIR 22 ไบต์ เลือก `C:\WorldRal` สำหรับโปรแกรมและ `C:\wrf\` สำหรับทรัพยากร ใช้ runner SHA-256 `c74b7b04613c742416bf947b6366b3a71f0d1340ddd0ead7123ad4c6d362dac5` เหมือนกัน โปรเซสทั้งสองเปิดไฟล์แม่ตามแฮชในตารางด้านบน การเปิดไบนารีผลบิลด์ด้วย REA ยังยืนยัน MZ และอ่านตาราง offset ทั้ง 8 ค่าจาก image ที่ `0x10003` ได้ [รายงานเทียบสองชุด](evidence/2026-12-05-rally-rebuild/comparison.json) · [REA ของไฟล์ผลบิลด์](evidence/2026-12-05-rally-rebuild/rebuilt-entry.rea.json)

| เส้นทาง | ผลที่เทียบได้ |
| --- | --- |
| เข้าแข่ง | เลือก START, Rookie, นักขับเริ่มต้น และ AAA ลูกทั้ง 8 ตัวเปิดตามลำดับ SETUP → FADE → SPLIT → BIGI → START → INTRO2 → BOINK → ROAD อ่านกลับสถานะเต็ม 219 ไบต์ 6 ครั้ง เฟรม Scotland หลังนับถอยหลังตรงกันทุกพิกเซล |
| High Scores | เลื่อนลงสองครั้งแล้วเลือก HISCORE อ่านตารางคะแนน กด Escape แล้ว START เปิดเมนูอีกครั้ง รวม 7 EXEC และอ่านกลับสถานะ 5 ครั้ง เฟรมเมนูและคะแนนตรงกันทั้งสองชุด |
| เอา SETUP.EXE ออกจากชุดทดสอบ | เปิด `run.sh --play` แล้วโปรแกรมแม่พิมพ์ `WRF loader error #7: int 21,4b - undefined error.` และคืน 7 ทั้งสองชุด |

ไฟล์ trace บันทึกการเลือก stage, EXEC, รหัสคืน, สถานะก่อนส่ง ที่ VGA และหลังอ่านกลับตามลำดับของแต่ละเส้นทาง ไฟล์คู่ของตัวอ้างอิงกับตัวบิลด์ตรงกันทุกไบต์ จึงเก็บหนึ่งสำเนาต่อเส้นทาง ภาพจับจากพื้นที่วาดเกมขนาด 320×200 เมนูหลัง START วาดครั้งแรก สนามหลัง ROAD ผ่าน countdown และตารางคะแนนก่อนกด Escape ตัวทดสอบเดิมเคยตรวจชื่อ `HISCORE.DAT` แบบตัวพิมพ์ใหญ่เท่านั้น การเตรียมเกมใหม่ให้ HISCORE สร้าง `hiscore.dat` เองจึงต้องตรวจพาธตามที่เกมเปิดจริง [trace สนาม](evidence/2026-12-05-rally-rebuild/race.trace) · [trace คะแนน](evidence/2026-12-05-rally-rebuild/scores.trace) · [ภาพเมนู](evidence/2026-12-05-rally-rebuild/menu.png) · [ภาพสนาม](evidence/2026-12-05-rally-rebuild/scotland.png) · [ภาพคะแนน](evidence/2026-12-05-rally-rebuild/scores.png)
