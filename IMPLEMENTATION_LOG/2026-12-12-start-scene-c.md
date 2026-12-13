# 1.3.6 · เมนู START จาก C และผลทดสอบปุ่มรายเฟรม

`start_scene.c` รับสถานะจาก BIGI โหลดฉากเมนู ตัดสินใจจากปุ่มและเวลา แล้วเขียนผลให้ RALLY เลือก EXE ถัดไป ตรวจใน DOSBox Staging โดยเปรียบเทียบเกมสองตัวที่อ่านไฟล์ภาพ ฟอนต์ และเอฟเฟกต์ชุดเดียวกัน ทุกไบต์ตรงกันทั้ง 108 จุดตรวจจากสถานะเข้าเมนูสองแบบ [ผลรายกรณี](evidence/2026-12-12-start/menu-contracts.json)

## อินพุตและตำแหน่ง

| ไฟล์ | SHA-256 |
| --- | --- |
| START อ้างอิงใน `build/phase-1-4-2/reference/WorldRal/START/START.EXE` | `3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a` |
| ELF ที่สร้างจาก LE สำหรับ objdump/REA | `378faea332e9e6a1276786ee394de8ec6deed9b97f6e5eb6763ed49114284f04` |
| START ที่ทดสอบ | `d63c4069d8c7acb84e08b71f9c2e170365c434af698d90bf917f279df56e9f95` |

ที่อยู่ในตารางถัดไปเป็น offset ใน LE object 1 สำหรับอ้างอิง `objdump -d -Mintel` บน ELF ต้นฉบับให้บวก `0x10000` เข้ากับ offset ส่วน file offset ใน START อ้างอิงให้บวก `0x6e00` หลังเพิ่มหน้าโหลดให้ใช้ `output_file_offset` ของ `patch.json` [ผล REA ตั้งต้น](evidence/2026-12-05-start-rebuild/reference.rea.json)

| ตำแหน่ง | ผลที่อ่านได้จากตัวเกม |
| --- | --- |
| `0x24a14–0x24c37` | คัดลอก 219 ไบต์จาก VGA `A000:FA00` เข้า `+0x2480d` จองพื้นที่จาก arena เปิด `start\bg_logo.raw` ผ่านตารางรากของเกม ใช้พาเลต 768 ไบต์จาก `+0x20` และพิกเซล 64,000 ไบต์จาก `+0x320` ของไฟล์ ถ้า DWORD `shared+0xcb` มีค่าให้ล้าง VGA/DAC ก่อนเริ่ม fade-in ด้วยขั้น 4 |
| `0x24c38–0x24e6c` | ขยับพาเลตและคัดลอกเฟรมก่อนหน้าลง VGA จากนั้นลบจำนวน tick ที่ผ่านไปจากตัวนับ 700 เมื่อเหลือศูนย์หรือติดลบ ตั้งปลายทางเดโม 5 ก่อนตรวจคีย์ |
| `0x24c8a–0x24e43` | ตรวจ Up, Down, Enter/Space ตามลำดับ เมื่ออุปกรณ์ใดกดสาขาแรกที่เข้าเงื่อนไขจะข้ามสาขาถัดไปแม้ปุ่มถูกนับไปแล้ว การปล่อยปุ่มล้าง latch เมื่อการตรวจมาถึงสาขานั้น การเลื่อนรีเซ็ตตัวนับเป็น 700 และเล่นเอฟเฟกต์เครื่องดนตรี `0x21` ส่วนการยืนยันเล่น `0x22` |
| `0x24e44–0x24f53` | Esc เลือกออกโดยตรง หลังตรวจปุ่มให้วาดภาพถัดไปอีกครั้ง รายการมีสี่แถวที่วนจากบนลงล่างหรือจากล่างขึ้นบน รหัสจากตาราง `+0x6f8` ได้แก่ START 3, SETUP 2, HIGH SCORES 12, QUIT `0xffffffff` |
| `0x24f54–0x24ffd` | หลังเลือกให้ล้าง joystick word แล้วลดเวลารอ 10 tick เมื่อครบเริ่ม fade-out (`+0x23e1c = 2`) รอให้ fade จบ แล้วจึงเขียน DWORD ปลายทางที่ `shared+0xcb` และ `0xfffffffe` ที่ `shared+0xcf` คัดลอกทั้ง 219 ไบต์กลับ VGA ตั้ง Finished/Done และล้าง Repeat |
| `0x4fe62–0x4fe74` | WAV poll ส่งต่อด้วย tail jump ไปยัง frame tick; เส้นทางเกมปกติอ่าน Done/Repeat หลังฟังก์ชันคืนค่า |

GrIP ใช้เฉพาะโหมด 1 กดขึ้น/ลงจาก mask `0x400/0x800` และยืนยันด้วยบิตล่างแปดบิตของ `+0x220d4` ส่วน joystick ใช้ mask `0x04/0x08/0xf0` ของ word ที่ `+0x2173d` การเล่นจริงเข้าการตั้งค่าและตารางคะแนนในโปรแกรมปลายทาง ผลชุดนี้ตรวจการเลือกและบล็อกที่ START ส่งออก

## การเชื่อม C เข้าเกม

`start_scene_abi.S` คำนวณฐาน object ขณะรันด้วย call/pop แล้วส่งที่อยู่ให้ `start_scene_open` และ `start_scene_tick` รูทีนอ่านไฟล์ใช้ register ABI ของ DOS asset service เดิม โค้ดวาดและพาเลตอยู่ใน `start_graphics.c` ส่วนการกระตุ้นเอฟเฟกต์อยู่ใน `start_runtime.c` ข้อมูลข้าม EXE ยังผ่านคำสั่งเก็บค่าที่คอมไพล์จาก `start.c` [ซอร์สเมนู](../tools/decomp/src/dos/start_scene.c) · [นิยาม hook](../tools/decomp/tools/start_scene_patch.py)

| Object offset | ไบต์อ้างอิง | ไบต์ในบิลด์ที่ทดสอบ |
| --- | --- | --- |
| `0x24a14` | `e8 cf fe ff ff` | `e9 f9 c8 12 00` |
| `0x4fe70` | `e9 c3 4d fd ff` | `e9 b5 14 10 00` |
| `0x24fd3` | `89 43 0b c7 43 0f fe ff ff ff` | `c7 43 0f fe ff ff ff 89 43 0b` |
| `0x24fdd` | `eb 01` | `c3 90` |

REA/Ghidra ระบุ prepare ต้นฉบับเป็น `ev_e05b583ad13a0c739fc4d918944cfa0c3f760ed792c3757d85480d5e93c35d34` และ tick เป็น `ev_6d64011207f152c775daa2d421493130d7458b54bc67571b2939830e562ff44d` ผล decompile ของ `start_scene_tick` ที่ลิงก์แล้วเป็น `ev_d57ed8234bc2401960ed965004378265af0001cc78e12290af9670bf2ddb5ebd` [REA ของโค้ด C](evidence/2026-12-12-start/menu-c.rea.json)

## ทำซ้ำ

ใช้ Python 3.11 ขึ้นไป, Pillow, GCC/binutils สำหรับ i386 และ DOSBox Staging ที่ระบุด้านล่าง ชี้ไปยัง prepared tree ซึ่งมีไฟล์เกมครบ แล้วใช้ชื่อไดเรกทอรีผลลัพธ์ใหม่

```sh
root=build/phase-1-4-2/reference
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
run=build/start-scene-reproduce
mkdir -p "$run"
python -B tools/decomp/tools/build_start.py "$root/WorldRal/START/START.EXE" "$run/START.EXE" --report "$run/link"
python -B tools/decomp/tools/check_start_menu_contracts_dosbox.py "$root" "$run/START.EXE" "$dosbox" "$run/test"
rea decompile "$run/link/payload.elf" start_scene_tick --provider ghidra --evidence_output "$run/menu-c.rea.json" --detail summary --json
```

โปรแกรมแม่ DOS `start_scene_launcher.c` เข้า mode 13h เติมสถานะ 219 ไบต์จาก `STATE.BIN` แล้ว EXEC เกมจาก WorldRal ตัวตรวจเพิ่ม probe ที่ tail jump ของ WAV poll เฉพาะสำเนาทดสอบทั้งสองข้าง เมื่อเกมเตรียมฟอนต์ เสียง และ scene เสร็จ probe อ่านชุดอินพุตไบนารี `NAV.IN` และเรียกปลายทางเดิมของ jump สำหรับเกมแต่ละตัว ทุกกรณีจด state 13 DWORD, บล็อกในเกมและ VGA อย่างละ 219 ไบต์, RGB DAC จริง 768 ไบต์, VGA และ backbuffer อย่างละ 64,000 ไบต์ รวม 129,258 ไบต์ต่อจุด ตรวจสถานะที่คาดไว้แยกจากการเทียบทุกไบต์เพื่อให้เห็นการเลือกผิดได้แม้ไฟล์สองข้างใช้ EXE เดียวกัน [ตัวทดสอบและชุดอินพุต](../tools/decomp/tools/check_start_menu_contracts_dosbox.py)

- เมื่อ `shared+0xcb = 0` ผล `NAV.OUT` ทั้ง 54 จุดมี SHA-256 `53ebf060936760eb886a1d68894d24adffd18a013f978199b8af5e18f16ed0e4` เมื่อค่าเป็น 1 ได้ `e8e4cadb5d90722318708cb58c70ce8178d424d34a5e57782afa26b0240cd98b` ทุกรายการผ่าน รวมกรณีกดค้าง ปุ่มซ้อน การวนแถว สัญญาณ GrIP/joystick หมดเวลาพร้อมกด Enter และการส่งสถานะปลายทางทั้งห้า
- เมื่อนำ `BG_LOGO.RAW` ออกจาก fixture เกมทั้งสองคืน DOS 2 และพิมพ์ `Could not open file "start\bg_logo.raw"`
- การทดลองแรกด้วยคู่ต้นฉบับและคู่บิลด์หยุดเมื่อเริ่มป้อน GrIP เสมือน DOSBox รายงาน `IRET:Illegal descriptor type 0x0` ตรวจพบว่า IRQ0 สามารถอ่านโหมด GrIP ที่ fixture สร้างขึ้นก่อนมี driver entry หยุด IRQ ระหว่างตั้งอินพุตและเรียกเฟรมหนึ่งครั้ง คืนค่าโหมดอุปกรณ์เดิมก่อนเปิด IRQ และเขียนไฟล์ รอบถัดไปครบทั้งสองโปรไฟล์ การทดสอบส่วนนี้จึงยืนยันการแปลบิตของเมนู ส่วนการจับสัญญาณจาก GrIP ฮาร์ดแวร์จริงอยู่นอกการทดลอง
- ต้นฉบับมีทางข้ามไป cleanup ถ้าเรียก frame หลัง Finished เป็น 1 ทางเดินปกติจะออกที่ Done หลังส่งบล็อกคืน ตัวตรวจจับผลทันทีหลังเฟรมที่ส่งบล็อก โดยไม่เรียกเฟรมซ้ำในสถานะจบ

ภาพจุดตรวจ `accept_row_3` จับ VGA หลังแถว HIGH SCORES ถูกวาดใน `accept_row_2` ที่ความละเอียด 320×200 สีสร้างจาก DAC ในจุดเดียวกัน ก่อนส่งต่อไป EXE อื่น

![HIGH SCORES ที่ปรากฏบน VGA](evidence/2026-12-12-start/high-scores-visible.png)
