# START 1.3.6 · รันไทม์ DOS, IRQ, GrIP และเสียงเมนู

เป้าหมายคือให้ START ที่บิลด์จาก C อ่านค่าติดตั้ง จองหน่วยความจำ เล่นตัวอย่างเสียงเมื่อกดเมนู และคืนเครื่องให้ RALLY ได้เหมือนเกมพร้อมเล่น WAV อินพุตคือ `WorldRal/START/START.EXE` SHA-256 `3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a` เลขตำแหน่งด้านล่างเป็น offset ภายใน LE object 1 ส่วน REA และ objdump แสดง linear address โดยบวก `0x10000` [หลักฐานเมนูก่อนหน้า](2026-12-05-start-original-frame-parity.md) · [รันไทม์เดิมของ BIGI](2026-12-12-bigi-runtime-audio.md)

| ตำแหน่งหรือไฟล์ | พฤติกรรมที่ใช้สร้างใหม่ |
| --- | --- |
| `0x22f7d`, `0x22f99`, `0x22fc2`, `0x2327f` | ใช้ C ร่วมกับ HISCORE/BIGI สำหรับ DPMI 0500h, 0501h, 0006h และ 0502h, ROOTS.DIR, SETUP.CFG, โหลด COD, GrIP และคืน DOS ผ่าน INT 21h/4Ch เลือก layout ของ START ด้วย `WRF_START_RUNTIME` เมื่อขอพื้นที่ก้อนใหญ่ที่สุดไม่ได้ให้ลอง 380000h และ 2E3800h ตามลำดับ ถ้าล้มเหลวทั้งสามรอบออก 12 |
| `0x23af3` | อ่าน SETUP ขนาด 44h ไบต์ 1–7 ระบุการ์ด พอร์ต IRQ DMA และ sample rate ไบต์ 8–12 ระบุการใช้ช่องเพลง ระดับเสียงเพลง ระดับ CD จำนวนช่องเอฟเฟกต์ และระดับเสียงเอฟเฟกต์ ไบต์ 13h–2Ch ครอบคลุม GrIP, gameport, ปุ่มและ calibration ถ้าทั้งเพลงและเอฟเฟกต์ไม่มีช่อง ให้ปิดการ์ด [REA setup](evidence/2026-12-12-start-runtime/setup.rea.json) |
| `0x24a14`, `0x4fe62` | หลังตรวจ Mode 13h ให้ตรวจและเปิดการ์ด เรียก prepare และอ่าน MOD ไปที่ arena+2 MiB ปิด mask อินพุตตามต้นฉบับ วัด VGA retrace เปิด IRQ0 และใช้ tick กับการกดปุ่ม คืน vector และหยุดเสียงก่อนส่งต่อ |
| `0xb70`, `0x232eb`, `0x233e4`, `0x2345e` | IRQ คีย์บอร์ด พาธ PIT/อุปกรณ์ การ poll GrIP และ chain ไป vector 08h เดิม ใช้ C กับเส้นทางปกติและใช้ ABI เครื่องเดิมสำหรับ handler gameport/GrIP, split retrace และ Gravis UltraSound ชนิด 10h ซึ่งประมวล tracker บน IRQ0 ถ้า DPMI 0204h หรือ 0205h ล้มเหลวครั้งแรก ให้ลอง vector เดิมที่ 232EBh ถ้าเสียทั้งสองครั้ง คืนสถานะ 219 ไบต์ก่อนข้อความ DOS 10 |
| `0x40381`, `start_play_menu_effect` | Up/Down ใช้ instrument 21h ยืนยันใช้ 22h, period 154h, effect command/argument 0, channel = จำนวนช่องเพลง เขียน note 6 ไบต์และ voice 4Ah ไบต์ อัปเดต period เดิม/ปัจจุบัน, step จากตาราง, sample cursor, loop end หรือ sample length, volume และ finetune จากข้อมูล instrument ที่ decoder ลงทะเบียน [REA note](evidence/2026-12-12-start-runtime/effects.rea.json) |
| `0x22475`, `0x22492`, `0x225d3`, `0x22637`, `0x226f9`, `0x231ef`, `0x400b8` | สร้าง WAV ของชุดเกมจาก `tools/wav-patch/{hooks.S,wav.c,solo.c}` ที่ 4FE00h ระบุ track 22503h, volume 227B6h, frame 24C38h, mixer 40E08h และผูก play/stop/pause/resume/volume/frame/IRQ mixer จากนั้นตรวจทุกไบต์กับ EXE อ้างอิงก่อนติด C payload ตัวเมนูปกติใช้สอง instrument ใน SPL/EXTRA.MOD |

ซอร์สการเริ่ม/ปิดโปรแกรม, โหลดไฟล์เสียง และการสั่งโน้ตอยู่ใน [start_runtime.c](../tools/decomp/src/dos/start_runtime.c) ตัวต่อการเรียก DOS และ handler อยู่ใน [start_runtime_abi.S](../tools/decomp/src/dos/start_runtime_abi.S) รายชื่อ hook พร้อมไบต์ก่อน patch และสัญลักษณ์ปลายทางอยู่ใน [start_runtime_patch.py](../tools/decomp/tools/start_runtime_patch.py) รายการหลัง patch พร้อมตำแหน่งจริงเกิดใน `patch.json` เมื่อบิลด์ด้วย `--report` ชุด DOS ติดตั้งจริงใช้คำสั่งต่อไปนี้จากรากโปรเจกต์

```sh
work=$(mktemp -d)
dosbox=$(realpath runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox)
python tools/decomp/tools/build_start.py WorldRal/START/START.EXE "$work/START.EXE" --report "$work/link"
python tools/decomp/tools/check_start_runtime_dosbox.py . "$dosbox" "$work/START.EXE" "$work/link" "$work/setup"
python tools/decomp/tools/check_start_irq_audio_dosbox.py . "$dosbox" "$work/START.EXE" "$work/link" "$work/irq"
```

รอบตรวจ EXE `d63c4069d8c7acb84e08b71f9c2e170365c434af698d90bf917f279df56e9f95` ใช้ DOSBox Staging 0.83.1 ทำตามโปรแกรมและ fixture ที่มากับโปรเจกต์ ผลของ ROOTS ที่เสียหายตรวจ DOS โดยไม่อ่าน pointer ของ parser อ้างอิงซึ่งค้นหา CR เกิน buffer ได้

- Startup 28 กรณี มี snapshot คู่ 25 กรณี ตรวจค่าตั้ง เสียง คีย์ gameport/GrIP, directory/drive, mode 03h/12h, ขนาด cfg, file access denied และ DPMI fallback อีกสามกรณีตรวจ snapshot แบบ bounded ฝั่ง C แยกตรวจการรัน EXE จริงทั้งสองตัวกับ ROOTS ที่ว่างหรือขาดปลายสี่รูปแบบ พิมพ์ข้อความและคืน DOS ตรงกัน [Startup DOSBox](evidence/2026-12-12-start-runtime/startup-dosbox.json) · [ROOTS DOSBox](evidence/2026-12-12-start-runtime/inputs-dosbox.json)
- ทดสอบฟอนต์ COD หกกรณีในโหมดข้อความ ทั้งขนาดปกติ ไฟล์หาย ว่าง ขาดหนึ่งไบต์ เกินหนึ่งไบต์ และกรณีให้ FONT8X82 เขียนเลยเข้า FONT8X16 แล้วไฟล์ FONT8X16 เองยาวเพียงแปดไบต์ บิลด์แรกที่ใช้เงื่อนไขต้องมีขนาดพอดีออก DOS 2 เมื่อไฟล์สั้น/ยาว ต่างจากต้นฉบับที่อ่านต่อแล้วออก DOS 7 ตามโหมดวิดีโอ บิลด์สุดท้ายอ่านลงพื้นที่ฟอนต์ห้าตัวร่วมกันที่ 14D04h ถึง 21353h จำกัดการเขียนที่ปลายพื้นที่ ตรวจ hash ทั้ง 50,768 ไบต์ตรงกันทุกกรณีที่ผ่านการโหลด รวมกรณีฟอนต์ทับพื้นที่ของตัวถัดไป ถ้าไฟล์หายทั้งคู่คืน 2 พร้อมชื่อไฟล์ [ก่อนแก้](evidence/2026-12-12-start-runtime/font-before-fix.json) · [ผลเทียบหลังแก้](evidence/2026-12-12-start-runtime/inputs-dosbox.json)
- IRQ/เสียง 12 กรณี แปดคู่เทียบ EXE ได้แก่คีย์บอร์ด, gameport ไม่มีจอย, GrIP สองสถานะ, ปิดการ์ด, SB2, SB16 และ UltraSound อีกสี่กรณีบังคับ DPMI ปฏิเสธการอ่านหรือเขียน vector หนึ่ง/สองครั้ง เมื่อสำเร็จกลับไปที่ vector เดิมและ 219 ไบต์ตรงต้นฉบับ เมื่อหมดทางสำรองได้ DOS 10 พื้นที่ส่งต่อเท่าเดิมก่อนเปลี่ยน mode 3 GrIP fixture อ่าน buttons = A5h และ state = 4A5h [ค่าจาก vector, note และเสียง](evidence/2026-12-12-start-runtime/irq-audio-dosbox.json)
- อ่านเสียงที่ออกจาก DOSBox ผ่าน SDL disk เป็น float stereo 48 kHz เทียบค่าที่เพิ่งเขียนในช่องเอฟเฟกต์ 36 ไบต์ต่อโน้ตที่เฟรมสั่ง Up/Down หรือ Enter ชนิด SB2/Pro/16 และ UltraSound ให้สัญญาณทั้งสอง EXE ส่วนปิดการ์ดได้ศูนย์ ค่า peak และความยาวสัญญาณจริงอยู่ในรายงาน IRQ/audio การอ่านเสียงเริ่มตามเวลาของตัว emulation จึงใช้ผลมีเสียง/เงียบและข้อมูลตอนสั่งโน้ตเป็นเกณฑ์
- ช่วงพัฒนาพบ `SPL/EXTRA.MOD` ยาว 88,034 ไบต์ เกินช่วง AX ของ DOS seek บิลด์แรกอ่านเฉพาะส่วนต้น แก้โดยรวม DX:AX ของ 4202h แล้วอ่านให้ครบเป็นก้อนละไม่เกิน FF00h ทดสอบซ้ำกับเสียงอุปกรณ์จริงใน DOSBox การสังเกต voice หลังอ่านไฟล์ตรวจ sample end ของ instrument 21h ได้ 1,158 ไบต์ตามอ้างอิง

เฟส runtime ตรวจผ่านค่าจริงในหน่วยความจำ vector, PCM และสถานะ 219 ไบต์ ภาพเมนู Mode 13h จากฉากเดียวกันอยู่ใน [ภาพเมนูที่เลือก HIGH SCORES](evidence/2026-12-12-start/high-scores-visible.png) การทดสอบใช้การจำลอง GrIP ที่มี dispatcher ตาม ABI และอุปกรณ์เสียงที่ DOSBox จำลอง
