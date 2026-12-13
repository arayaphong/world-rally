# 1.3.3 · ตัวจัดการตัวเลือก Graphics, Sound และ Define Keyboard

ต่อจากการย้ายตัววาดและ IRQ1 ของ SETUP เป็น C รอบนี้ย้ายการเปิดและยกเลิกหน้า Graphics กับ Sound การเปลี่ยนค่าในสองหน้านี้ และการตั้งปุ่มใน Define Keyboard สคริปต์ทดสอบเปลี่ยนค่า ยกเลิก เปิดเมนูกลับมาตรวจค่าเดิม แล้วเปลี่ยนใหม่และบันทึกจาก START ใน DOSBox [บันทึกชุดแรก](2026-12-11-setup-menu-c.md) · [ผล Graphics](evidence/2026-12-11-setup-options-c/graphics/comparison.json) · [ผล Sound](evidence/2026-12-11-setup-options-c/audio/comparison.json) · [ผล Define Keyboard](evidence/2026-12-11-setup-options-c/keyboard/comparison.json)

![เฟรม VGA จาก DOSBox ขณะตั้งปุ่ม Accelerate เป็น C](evidence/2026-12-11-setup-options-c/keyboard/rebound-key.png)

## ไบนารีและบัญชี callback

อินพุตคือ `WorldRal/SETUP/SETUP.EXE` จาก ZIP หลังเตรียมเล่น WAV ขนาด 444,149 ไบต์ SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` อิมเมจ LE สำหรับวิเคราะห์มีฐาน `0x10000` และตำแหน่งข้อมูลบนดิสก์เดิม `0x8C00` บิลด์ของรอบนี้มี SHA-256 `0373c378228fd805e1dc2bf69fcd3f8db51ad30bdfea17017ba4b276fe5d7de6` เพิ่ม payload 3,369 ไบต์ที่ object offset `0x63AF5` และปรับตาราง LE 1 หน้า ไบต์แก้ 25 จุดและตำแหน่งหลังย้ายข้อมูลอยู่ในรายงานแพตช์ [แพตช์และซิมโบล](evidence/2026-12-11-setup-options-c/patch.json) · [assembly หลังลิงก์](evidence/2026-12-11-setup-options-c/payload.asm)

ตัวสร้างบัญชีไล่ตารางที่ object offset `0x88` ขนาดแถว 32 ไบต์ไปตามพอยน์เตอร์เมนูย่อย และตรวจว่าพอยน์เตอร์ label, callback, submenu และ cursor สอดคล้องกับ LE fixup พบ 19 ตาราง 140 แถวและ callback ไม่ซ้ำกัน 56 จุด ในจำนวนนี้ 41 จุดใช้ C จากการเปลี่ยนจุดเข้าหรือจากการเลือก action ใน C อีก 15 จุดใช้ assembly ได้แก่ การตรวจอุปกรณ์เสียงเมื่อ Accept, การเปิดหรือยกเลิก Controls ระดับบน, การเปิดใช้งาน คาลิเบรต และตั้งปุ่มจอย รวมการเปลี่ยนภาษาและผังแป้น ตัวเลือกเฟรมเรตที่ `0x36772` ใช้รูทีนเลือกค่าแบบเดียวกันและย้ายเป็น C ด้วย แต่ไม่มีแถวชี้ถึงจากตารางที่ไล่รอบนี้ การไล่ตารางคงที่ยังบอกไม่ได้ว่าทางเข้าที่อยู่นอกตารางเรียกได้ในทุกสถานะหรือไม่ [ตัวสร้างบัญชี](../tools/decomp/tools/inventory_setup_menu.py) · [รายการพาธและพิกัดทั้งหมด](evidence/2026-12-11-setup-options-c/menu-inventory.json)

| ที่อยู่ ELF อ้างอิง | สิ่งที่สังเกตและส่วนที่พอร์ต |
| --- | --- |
| `0x43C09` ถึง `0x47D29` ตามรายการ selector | จุดเริ่ม 14 จุดมีคำสั่ง 54 ไบต์เหมือนกันทุกไบต์ หลังแถวชื่อเมนูจะหาค่าในแถวที่เลือกได้ และใช้ดัชนี 1 หากหาไม่พบ ใช้ C เดียวกันทั้งหมด 13 จุดอยู่ในตารางราก |
| `0x46358`, `0x46396`, `0x464EE`, `0x46577`–`0x46771` | เปิด Graphics แล้วเก็บค่า `0x3B–0x40` ไว้ที่ `0x7F–0x84` Escape หรือ Cancel คืนทั้งหกค่า การเลือก Rotation, Camera Pan และ Road Depth เขียนค่าตัวเลขจากแถวที่เลือกแล้วเติมชื่อหลังเครื่องหมายโคลอน ส่วนสามสวิตช์ใช้ชื่อคู่ ON/OFF ในทรัพยากรเดิมและวาดซ้ำจนได้ scan ปล่อยคีย์ |
| `0x432BF`, `0x43B9E`, `0x43C3F`–`0x43F27` | Sound เก็บและคืนค่า `0x01–0x07` กับ `0x0A–0x0C` จึงเว้น `0x08–0x09` ตามคำสั่งเดิม เขียนค่าแบบ byte หรือ word ตามชนิดตัวเลือก พอร์ตและอัตราสุ่มเสียงเป็น word เลือก Sound Blaster ตั้งค่า `220h/IRQ5/DMA1/22050` ส่วนรหัส `10h` ตั้งค่า `220h/IRQ7/DMA1/44100` รูทีนเดิมที่ `0x43315` ยังอัปเดตชื่อและการเปิดใช้แถวตามชนิดการ์ด และ `0x4381C` ตรวจอุปกรณ์ตอน Accept |
| `0x4320B`, `0x45304`, `0x453B3`–`0x45972`, `0x45973` | Define Keyboard มีหกแถว แสดงชื่อจากตาราง scan code ที่ object offset `0x3ECB` ขณะรับคีย์เปลี่ยนข้อความกระพริบทุก 10 tick รับ make code จาก IRQ1 และตรวจว่าชื่อที่แมปได้ขึ้นต้นด้วย `9Ch` หรือไม่ก่อนยืนยัน จากนั้นรอ break code Cancel คืนทั้งหกค่า การกด Save จะคัดปุ่มไปตารางควบคุมของเกมอีกชุดหนึ่งด้วย |
| `0x43012`, `0x42A9A` | ตัวจัดการ Accept/Quit สั่งปิดเมนูด้วยธงเดิม Save เรียกการเข้ารหัสปุ่มหรือจอยและตัวเขียน CFG เดิม แล้วตั้งธงปิดใน C ตัวเขียนยังใช้เส้นทาง DOS ที่ส่งข้อมูล 68 ไบต์ |

C เลือก action จากออฟเซ็ต callback ในแถวที่ PMODE/W relocation ให้ ส่วนที่ยังเรียก assembly ใช้ตัวเชื่อม ESI เป็นแถวหรือเมนูตามทางเรียกเดิม การบิลด์ปิด jump table ของคอมไพเลอร์เพื่อให้ C ใช้เป้าหมายสัมพัทธ์ตามสัญญา payload LE [ซอร์สตัวเลือก](../tools/decomp/src/dos/setup_options.c) · [เลย์เอาต์แถวและสถานะร่วม](../tools/decomp/src/dos/setup_menu.h) · [ตัวบิลด์](../tools/decomp/tools/build_setup_menu.py)

## REA และการทดลอง

- เปิด ELF32 วิเคราะห์จากอิมเมจ LE เดิม SHA-256 `b4f65f9150193ee67b5f3f8be9a603965ddfb3217d63e1f77fcd9df0e5fce0ca` ด้วย REA 6.10.1 และ Ghidra 12.2 การค้นฟังก์ชันตรงพิกัดหกครั้งและการขอคำสั่งสี่ครั้งพบว่าจุด callback ไม่อยู่ใน Listing เริ่มต้น ใช้ `objcopy --add-symbol` ใส่ชื่อฟังก์ชันใน ELF วิเคราะห์ที่พิกัดที่ยืนยันจากตาราง LE จึงอ่านคำสั่งของ Sound refresh, key binding, Graphics cancel และตัวเลือก Rotation ได้ ELF วิเคราะห์ที่ใส่ชื่อมี SHA-256 `4d790a888a3b8c71c2b8e81c425fce171f19e8413fb081ad3326807d064d7478` [ผลค้นฟังก์ชัน](evidence/2026-12-11-setup-options-c/rea-errors.json) · [ผลก่อนเพิ่มชื่อ](evidence/2026-12-11-setup-options-c/rea-unseeded.json) · [Sound](evidence/2026-12-11-setup-options-c/rea-audio-refresh.json) · [Keyboard](evidence/2026-12-11-setup-options-c/rea-keyboard-binding.json) · [Graphics cancel](evidence/2026-12-11-setup-options-c/rea-graphics-cancel.json) · [ตัวเลือก Rotation](evidence/2026-12-11-setup-options-c/rea-choice-selector.json) · [assembly อ้างอิง](evidence/2026-12-11-setup-options-c/disassembly.txt)
- รอบทดลองแรกของ Sound ใช้ target `0x23315` ตอนกดเปิดหน้า รันเข้าบริเวณข้อมูลและ DOSBox รายงาน I8042 ตามด้วย BIOS reboot ตรวจไบต์สาขาใน ELF ที่ลิงก์และเทียบตัวแปลง LE แล้วแก้ target เป็น `0x33315` ซึ่งตรงกับที่อยู่ ELF `0x43315` ทดสอบใหม่แล้วผ่าน รอบทดสอบยืนยันขั้นตอน Sound ก่อนหน้านั้นเดินจากแถวแรกลงมาหกครั้งจึงชี้ Quit ปรับเส้นทางให้ลงห้าครั้งถึง Save [รายงานทดลองและไบต์แก้](evidence/2026-12-11-setup-options-c/diagnostics.json)
- รอบอ้างอิง Define Keyboard แรกตั้งเกณฑ์ให้เปลี่ยนที่ `0x0D` จุดเดียว แต่ไฟล์ที่บันทึกจริงเปลี่ยนที่ `0x15` ด้วย ตรวจทาง Save ที่ `0x42AB1` แล้วพบการคัด scan code ไปยังข้อมูลควบคุมที่เกมใช้ ปรับตัวตรวจให้ยืนยันทั้งสองไบต์และเทียบทั้งไฟล์ [ผลรอบแรก](evidence/2026-12-11-setup-options-c/diagnostics.json)

## ทำซ้ำ

ใช้ชุดเกมที่เตรียมด้วยสคริปต์ Phase 1.4, Python กับ Pillow, GCC 16.2.1, Binutils 2.47, ffmpeg/ffprobe และ X11 ตัวทดสอบใช้ DOSBox Staging 0.83.1 และค่าเครื่องกับเสียงจากรอบก่อน ในแต่ละกรณี DOSBox เปิดภาพ 320×200 จริง ตัวตรวจเก็บ AVI และค้นหาเฟรมในช่วง ±14 เฟรมจากเหตุการณ์เดียวกันเพื่อเทียบตำแหน่งพื้นหลังที่เลื่อนอยู่

```sh
out=$(mktemp -d)
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
python3 -B tools/decomp/tools/assemble_phase_1_4.py prepare-world-rally.pyz \
  World_Rally_Fever_-_Born_on_the_Road_1996.zip "$out/assembly"
game="$out/assembly/reference"
bin="$out/assembly/candidate/WorldRal/SETUP/SETUP.EXE"
python3 -B tools/decomp/tools/inventory_setup_menu.py "$game/WorldRal/SETUP/SETUP.EXE" "$out/menu-inventory.json"
for scenario in graphics audio keyboard; do
  python3 -B tools/decomp/tools/check_setup_menu_dosbox.py "$game" "$dosbox" "$out/$scenario" \
    --scenario "$scenario" --observe --candidate "$bin"
done
python3 -B tools/decomp/tools/check_setup_dosbox.py "$dosbox" "$game" "$bin" "$out/automatic.json"
```

ถ้าต้องการสร้างเฉพาะ SETUP ให้ใช้ `python3 -B tools/decomp/tools/build_setup_menu.py "$game/WorldRal/SETUP/SETUP.EXE" "$out/setup"` ได้ EXE ที่ตรวจแฮชซ้ำได้จากพื้นที่บิลด์ว่าง ตัวทดสอบแต่ละกรณีบันทึก CFG ก่อนกับหลัง PNG รอบตรวจ `comparison.json` และ trace RALLY วิธีสร้าง ELF วิเคราะห์เหมือนงานก่อนหน้า เมื่อได้ ELF ให้เพิ่มสัญลักษณ์ด้วยรูปแบบ `objcopy --add-symbol setup_audio_refresh=.text:0x33315,global,function` ทำซ้ำสำหรับ `setup_key_bind=0x353B3`, `setup_graphics_entry=0x36358`, `setup_graphics_cancel=0x364EE` และ `setup_choose_rotation=0x36541` ตามลำดับ [วิธีสร้าง ELF](2026-12-11-setup-menu-c.md#วิธีทำซ้ำ)

## ผลตรวจ

| เส้นทาง DOSBox | ค่าจากไฟล์หลัง Save | เฟรมตรงทุกพิกเซล |
| --- | --- | --- |
| Graphics | Rotation NORMAL → HUGE, Camera Pan MEDIUM → TINY, Road Depth HUGE → MEDIUM และปิด 3D Objects Mapping, Road Mapping, Dust ทั้งหกไบต์ที่ `0x3B–0x40` เปลี่ยนตรงกัน | 14 จุด รวมก่อนและหลังยกเลิก [ผลเทียบ](evidence/2026-12-11-setup-options-c/graphics/comparison.json) · [ภาพ Accept](evidence/2026-12-11-setup-options-c/graphics/accept.png) |
| Sound | Sound FX Voices 8 → 4, Sound FX Volume 100 → 80 ที่ `0x0B–0x0C` | 10 จุด รวมเปิด Sound หลังยกเลิก [ผลเทียบ](evidence/2026-12-11-setup-options-c/audio/comparison.json) · [ภาพ Accept](evidence/2026-12-11-setup-options-c/audio/audio-accept.png) |
| Define Keyboard | Accelerate จาก Up เป็น C ไฟล์เปลี่ยน `48h → 2Eh` ที่ `0x0D` และ `0x15` | 9 จุด รวมตอนรอคีย์ ตอน C ขึ้นในแถว และตอนเปิดใหม่หลังยกเลิก [ผลเทียบ](evidence/2026-12-11-setup-options-c/keyboard/comparison.json) · [ภาพหลังเปลี่ยนปุ่ม](evidence/2026-12-11-setup-options-c/keyboard/rebound-key.png) |

ทั้งสามเส้นทางคืนจาก SETUP ด้วย DOS 0 และเปิด START ซ้ำ เทียบเหตุการณ์ RALLY ก่อน EXEC และหลังคืนครบกรณีละ 13 จุด โดยทุกจุดมีสถานะ 219 ไบต์ตรงกัน ทางเปิดเกมอัตโนมัติผ่านทั้งหกคู่ บิลด์เต็มซ้ำสองรอบได้ SHA-256 ตรงครบ 10 EXE และประกอบรากจาก ZIP กับข้อมูลเกมคู่เดียวกัน [ผลทางอัตโนมัติ](evidence/2026-12-11-setup-options-c/automatic.json) · [ผลบิลด์ซ้ำ](evidence/2026-12-11-setup-options-c/build-report.json) · [manifest](evidence/2026-12-11-setup-options-c/candidate.manifest.json)

งานปิดบัญชี 1.3.3 ยังรวม 15 callback ที่ใช้ assembly และการตรวจทุกค่าใน Sound, Define Keyboard แถวอื่น และทุกภาษา อุปกรณ์จอยและ GrIP ยังไม่มีผลทดสอบบนชุดนี้
