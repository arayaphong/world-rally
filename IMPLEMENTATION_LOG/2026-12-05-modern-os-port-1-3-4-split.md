# 1.3.4 · SPLIT.EXE และเฟรม VGA ก่อนส่งต่อให้ BIGI

**จุดตรวจตามแผน** เปิดเกมผ่าน RALLY และ FADE ให้ตัวอ่านภาพที่บิลด์จาก C รับพาธทรัพยากรจาก `ROOTS.DIR` เปิด `LOGO/SPLIT.RAW` วาดภาพ indexed 320×200 และคืนรหัส DOS 0 ให้ RALLY เลือก BIGI stage 5 [แผน 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ซอร์ส C](../tools/decomp/src/dos/split.c) · [SPLIT.EXE ที่บิลด์](../tools/decomp/bin/SPLIT.EXE)

| ไฟล์ | ขนาด | SHA-256 |
| --- | ---: | --- |
| `WorldRal/LOGO/SPLIT.EXE` ตัวอ้างอิง | 1,217,888 | `1bbbe4123680306de2f30171a8ff6abffe86783fb08bd6a1a7be73169f3c7fac` |
| `SPLIT.EXE` ที่บิลด์จาก C | 76,897 | `9cb9d4e3cc0deca43be277cb29e002652aea34a297f22218f82c78704a90cc05` |
| `wrf/LOGO/SPLIT.RAW` | 64,800 | `08fe2346926343d1fc311e0433633e510dde8847787a5610a0a6220582c3f140` |

## การวิเคราะห์และการบิลด์

REA 6.10.1 ตอบ `target_unavailable` เมื่อเปิด MZ+LE โดยตรง ใช้ตัวอ่าน LE ของโครงการแมป object 1 ที่ฐาน `0x10000` แล้วส่ง ELF เข้า REA/Ghidra 12.2 แฮช ELF ตัวอ้างอิงคือ `10f70a0202ce84c4f9e027903b664ddb2f51b5e2a31e85dfc55e222386676184` LE อยู่ที่ file offset `0x2728` ข้อมูล object เริ่มที่ `0x4A00` entry ที่ `0x1067B` กระโดดไป `0x32199` จุดที่ใช้ด้านล่างเป็น linear address ใน ELF แปลงกลับเป็นพิกัดไฟล์ได้ด้วย `address - 0xB600` [ชุดความรู้ LE](2026-12-05-modern-os-port-1-3-le.md) · [ผล REA ของจุดเข้าและ config](evidence/2026-12-05-split-rebuild/entry-config.rea.json) · [ผล REA ของทางวาดและเฟด](evidence/2026-12-05-split-rebuild/viewer.rea.json)

- `0x32AF5` อ่าน `ROOTS.DIR` และ `0x32B45` อ่าน `SETUP.CFG` แล้วเปลี่ยนไปที่รากทรัพยากร ส่วน `0x3384D` เปิด `logo\split.raw` อ่าน 15 ก้อนขนาด `0x1000` และก้อนท้าย `0x0D20` กว้าง สูง และจำนวนสีเป็น big-endian word ที่ offset 8, 10 และ 12 ตาราง RGB 768 ไบต์เริ่มที่ offset 32 พิกเซลเริ่มที่ 800
- `0x32F9E` ลดค่าสีจาก 8 เป็น 6 บิต จากนั้น `0x32FF5` คำนวณแต่ละค่าสีเป็น `max(0, dac6 - darkness)` ความมืดเริ่มจาก 63 ลดลงเมื่อเฟดเข้า และเพิ่มจากค่าปัจจุบันเมื่อเฟดออก ที่ `0x33976` ตั้งเวลา 210 ticks ส่วน `0x339C2` อ่านพอร์ต 60h และเริ่มเฟดออกเมื่อบิต 7 เป็นศูนย์
- `0x33721` และ `0x33747` บันทึกและคืนสถานะ 219 ไบต์ที่ `A000:FA00` ในตัวอ้างอิง ตัวที่บิลด์ใหม่วาดเฉพาะ 64,000 ไบต์ก่อนบล็อกสถานะ RALLY จึงอ่านกลับได้ค่าเดิมและใส่ DWORD `FFFFFFFFh` ที่ `+CFh` ก่อนส่งให้ BIGI
- สร้างส่วน LE จาก GCC 16.2.1 `-m32 -march=i386 -Os -ffreestanding` กับ Binutils 2.47 ใช้ตัวโหลด PMODE/W ร่วมกับ SETUP และใช้รูทีนรอ VGA retrace ที่มีอยู่แทนการติดตั้งตัวจัดการ PIT IRQ ของฉากเดิม ภาพจึงผูกกับขอบ retrace และพอร์ตคีย์บอร์ด จำนวน IRQ ใน trace ต่างกันตามวิธีรอ ใช้โปรไฟล์ภาพเปิดเกมที่มีอยู่ใน runner สำหรับตรวจรับ [ตัวบิลด์](../tools/decomp/tools/build_split.py) · [LE ที่สร้างใหม่](evidence/2026-12-05-split-rebuild/rebuilt-le.json) · [ผลเปิด image ที่บิลด์ใน REA](evidence/2026-12-05-split-rebuild/rebuilt.rea.json)

การทดลองแรกอ่าน RAW สำเร็จแล้วพบ protected-mode fault `INT 0Dh` ที่ `860:1F26C` ใน `REP MOVSD` เพราะ ES จากตัวโหลดใช้กับปลายทาง VGA ไม่ได้ เปลี่ยนตัวเชื่อมให้ใช้ selector ของ DS เป็น ES ชั่วคราวเฉพาะการคัดลอก แล้วคืน ES เดิม รอบถัดมาจับพิกเซลครบ และรันผ่านถึง BIGI ได้

## ทำซ้ำ

จากราก repository ที่มี ZIP เกมต้นทางและชุดเครื่องมือบิลด์เดิม

```sh
work=$(mktemp -d)
python3 prepare-world-rally.pyz --output "$work/game"
python3 tools/decomp/tools/build_split.py "$work/game/WorldRal/SETUP/SETUP.EXE" "$work/SPLIT.EXE"
cmp "$work/SPLIT.EXE" tools/decomp/bin/SPLIT.EXE
python3 tools/decomp/tools/check_split_game.py prepare-world-rally.pyz \
  "World_Rally_Fever_-_Born_on_the_Road_1996.zip" "$work/SPLIT.EXE" "$work/comparison"
```

ตัวตรวจเตรียมชุดเกมและตรวจสองรอบด้วย runner รุ่นเดียวกัน สลับเฉพาะ `WorldRal/LOGO/SPLIT.EXE` และคืน `SETUP.CFG` ให้เป็นอินพุตเดิมก่อนเริ่มรอบใหม่ จุดตรวจเปิดผ่าน `run.sh --step 2.6` ตัว runner บันทึกพิกเซลและ DAC ของเฟรมที่สว่างที่สุดก่อนส่งต่อ รวมสถานะเฟรมตอนคืนรหัส สำหรับไฟล์ PPM ให้กำหนด `WRF_SPLIT_FRAME` ไปยังพาธเอาต์พุตของรอบนั้น

## ผลตรวจรับ

**ผ่าน 1.3.4** ทั้งสองชุดอ่าน RAW 64,800 ไบต์ด้วย 16 DOS reads ตรงกัน พิกเซล VGA ได้ FNV-1a `396f4320` และเฟรมที่เห็นก่อนเปลี่ยนฉากตรงกันครบ 192,000 RGB bytes โปรแกรมลูกคืน DOS 0 และ RALLY เลือก BIGI stage 5 ด้วยสถานะ VGA 219 ไบต์ตรงกัน ลองวาง RALLY, SETUP, FADE และ SPLIT ที่บิลด์จาก C พร้อมกันแล้วเปิดถึง START ด้วย RGB `9f7e9fa9` [ผลเทียบสองชุด](evidence/2026-12-05-split-rebuild/comparison.json) · [trace เมื่อใช้ผลบิลด์สี่ตัว](evidence/2026-12-05-split-rebuild/all-four.trace)

| จุดจับภาพ | DAC FNV-1a | RGB FNV-1a |
| --- | --- | --- |
| เฟรมปกติก่อนเฟดออก | `f8875d91` | `b2e1cd95` |
| เฟรมสว่างเต็มเมื่อควบคุมอินพุต | `b3ad426b` | `04dc6d51` |
| VGA mode 13h ตอนคืนรหัส | `f59c39c5` | `f5caf5c5` |

ใน runner แบบ headless ปกติ พอร์ตคีย์บอร์ดคืน 0 ทำให้ SPLIT เริ่มเฟดออกทันทีจากความมืด 62 จึงเห็นภาพมืดมาก ตัวจับภาพอ่าน RGB จาก VGA จริงโดยไม่ปรับความสว่าง รอบควบคุมอินพุตให้ค่า `80h` จนเฟดเข้าสว่างเต็ม แล้วส่ง scan code Enter `1Ch` ทั้งสองตัวแสดงเฟรมสว่างเต็มตรงกันทุกพิกเซลก่อนเฟดลงดำและจบด้วย 0 ค่าคีย์ชุดนี้มาจาก patch สำหรับชุดทดสอบเฉพาะ [เฟรม headless](evidence/2026-12-05-split-rebuild/headless.png) · [เฟรมอ่านได้](evidence/2026-12-05-split-rebuild/split.png) · [แฮช PPM](evidence/2026-12-05-split-rebuild/framebuffer-sha256.json)

การทดสอบใน DOSBox Staging 0.83.1 ใช้ BIGI จำลองตรวจ VGA mode 13h พิกเซลครบ 64,000 ไบต์ และ DWORD สถานะ จากนั้นจงใจคืน 9 ให้ RALLY คืน 20 เพื่อยืนยันว่าโหลด BIGI จริง เมื่อเอา RAW ออก ทั้งสองส่งรหัส SPLIT 2 จึงได้ RALLY 13 และยังไม่โหลด BIGI ข้อความระบุชื่อไฟล์ที่เปิดไม่ได้มีเฉพาะตัวอ้างอิง [ผล DOSBox](evidence/2026-12-05-split-rebuild/dosbox-tests.json)

ทำซ้ำ DOSBox และจับเฟรมสว่างเต็มด้วยคำสั่งต่อไปนี้ โดยใช้ตัวแปร `work` จากคำสั่งทำซ้ำข้างต้น

```sh
python3 tools/decomp/tools/check_split_dosbox.py "$work/game" "$work/SPLIT.EXE" \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox "$work/dosbox.json"

mkdir -p "$work/capture-src/scripts"
cp -a runner "$work/capture-src/"
cp scripts/build_runner.sh "$work/capture-src/scripts/"
patch -d "$work/capture-src" -p1 \
  < IMPLEMENTATION_LOG/evidence/2026-12-05-split-rebuild/keyboard-capture.patch
"$work/capture-src/scripts/build_runner.sh" "$work/input-runner"
python3 tools/decomp/tools/check_split_game.py prepare-world-rally.pyz \
  "World_Rally_Fever_-_Born_on_the_Road_1996.zip" "$work/SPLIT.EXE" \
  "$work/bright-comparison" --runner "$work/input-runner"
```
