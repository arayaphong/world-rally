# ย้ายการปรับความเร็วและส่งคำสั่งให้รถคู่แข่งของ ROAD เป็น C

ลูปแข่งของ `ROAD.EXE` เรียก C เพื่อปรับเพดานความเร็วรถคู่แข่งตามระยะในตารางอันดับ เลือกคันที่จะใช้คำสั่งเสริม และส่งคำสั่งเมื่อหมดเวลารอ งานนี้ต่อจากการตั้งค่ารถคู่แข่งก่อนออกตัว [แผนเฟส 1.3.9](ROAD_PHASE_1_3_9_PLAN.md) · [การตั้งค่าคู่แข่งก่อนออกตัว](2026-12-08-road-opponent-init-c.md) · [ตัวรับคำสั่งเสริมของรถ](2026-12-07-road-powerup-c.md)

## หลักฐานและรอยต่อ

อ่าน ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra แบบ raw x86 และ GNU objdump ออฟเซ็ตไฟล์ลบ `0xDE00` ให้พิกัด LE ของออบเจ็กต์ 1 ตัวเรียกอันดับอยู่ที่ LE `0x64691` และลูปฉากเรียกช่วงที่ย้ายเป็น C ที่ `0x646AF` [assembly และข้อมูลตาราง](evidence/2026-12-08-road-opponent-update-c/opponent-update-sites.asm) · [หลักฐาน REA](evidence/2026-12-08-road-opponent-update-c/rea-opponent-update-bundle.json)

| ส่วนที่อ่าน | ออฟเซ็ตไฟล์ ขนาด และ Evidence ID |
| --- | --- |
| จุดเรียกจากลูปฉาก | `0x724AF` · 20 · `ev_899b75faa2f51ea6194ac033e566e28f4d1dcc5bb4dad12689655f1abd54e565` |
| หักเวลาและส่งคำสั่งให้รถ | `0x6A224` · 57 · `ev_d2976a8d847aaa71b0105fe6b7952a9090ce8994afc31219d2c004fc103fdb49` |
| เงื่อนไขเข้าคิวคำสั่ง | `0x6A286` · 228 · `ev_06d0479cea6125eaa333b3ee465a461984fcdf05516c595d05f0caf495d918b6` |
| ตารางคำสั่งสองช่วงระยะ | `0x6A374` · 38 · `ev_da8c9033436a6e573fc85c0df49dfa08b1668cf0936b69c966a1106246012da8` |
| ลูปปรับเพดานความเร็ว | `0x6A39A` · 252 · `ev_24379285850b57e47e84aee5531c4e70e5ada4a17da2e0784746a8491b1de608` |
| บล็อกค่าชดเชยตามอันดับและวาดตัวเลข | `0x6A49A` · 250 · `ev_bb81150e0cae93e39fdaf43f8545891ef1301bf39460f555c1de2ff1df6d2f82` |
| คิวเสียงเมื่อเริ่มรอ | `0x31AAD` · 100 · `ev_a232c775bdb1fb8d7a623545037b5a0549b19ab8c1a6f48709ba6eef60806963` |
| ผู้ลดตัวนับระยะ | `0x3EC36` · 90 · `ev_9a41fd7d6ab486f7bfab7a2a539f05d63c33f9bba5e385b45aec95597eb68e2c` |
| คัดระยะจากตารางอันดับ | `0x6A6F9` · 45 · `ev_80942bfef36f564e1664ba8025d51e14d085d7e65169f0449f728c93abba64fa` |

1. **ส่งคำสั่งที่รออยู่** ถ้า signed dword `0x5C45D` ยังไม่ติดลบ ให้หัก delta จาก `0x14200` เมื่อผลติดลบ เขียน selector จาก `0x5C465` ไป `รถ+0x114` ตามตัวชี้ที่ `0x5C461` และเปิดบิต `0x10000` ที่ `รถ+0xCC` เมื่อผลเป็นศูนย์จะส่งในรอบถัดไปที่หักเวลาเลยศูนย์
2. **เลือกคันและเข้าคิว** ตัวนับระยะ signed ที่ `0x5CA6C` ถูกลดเมื่อรูทีนฉากเดินผ่านหนึ่งแถว MAP เมื่อถึงศูนย์หรือติดลบ ให้ตั้ง `0x5C56C` เป็น 1 ลูปนี้หาอันดับแรกที่ธงควบคุมด้วยคน bit 0 เปิด แล้วอ่านระยะของรถที่อยู่ข้างหน้าหนึ่งอันดับ ถ้าผู้เล่นนำ กลไกจะเก็บสถานะรอ ถ้าตามหลังตั้งแต่ 128 ถึง 640 หน่วย ให้เลื่อนดัชนี `0x5C570` วน 19 ช่อง ค่าเริ่ม `FFFFFFFFh` ใช้ 4 บิตล่างของตัวนับ `0x6805C` ก่อนบวกหนึ่ง ระยะต่ำกว่า 256 อ่านตาราง `0x5C587` ระยะตั้งแต่ 256 อ่าน `0x5C574` เมื่อ word ผู้เล่นจบ `0x59550` เป็นศูนย์จึงตั้ง timer 35 และเลือกคันหน้า เขียน word คิวเสียง `0x2B/0x1AC/0/0x20` ที่ `รถผู้เล่น+0x134..0x13A` ล้างสถานะรอและโหลดระยะรอจากตาราง `0x5CA70` ของสนามใหม่ ถ้าผู้เล่นจบแล้ว ดัชนียังเลื่อนตามเงื่อนไขเดิม C ตรวจขอบตารางในกรณีไม่มีรถผู้เล่นและเก็บสถานะรอไว้
3. **คำนวณเพดาน** ล้าง `0x5C840` และคัดระยะปัจจุบันจากตารางอันดับ `0x5C364` ลงระเบียน `0x5C3A4+8` ของรถแต่ละคัน สำหรับรถคู่แข่ง ระยะคาดการณ์คือ `แถว MAP × 64 − 1000 + ระยะกริด + ((signed เพดานตั้งต้น × signed ตัวนับเวลา) >> 16) + ((ตัวคูณของสนาม × เพดานตั้งต้น mod 2^32) >> 16)` ส่วนต่างระยะคาดการณ์กับระยะจริงคูณ 1,024 แบบ 32 บิตแล้วจำกัดที่ `±0x20000` บวกเพดานตั้งต้นกับค่าชดเชย `0x5C696` และจำกัดผลต่ำสุดที่ `0x30000` ถ้า word ผู้เล่นจบเท่ากับ 1 บวกเพิ่ม `0x50000` ก่อนเขียน `รถ+0x34` รถที่ควบคุมด้วยคนเก็บเพดานของตัวเองและยังรับค่าระยะในระเบียน

การสแกน rel32 และ fixup พบผู้เรียกตัวอัปเดต `0x5C59A` ที่ `0x646AF` ส่วนสองบล็อกที่คำนวณตัวเลขตามอันดับแล้ววาดลง VGA ที่ `0x5C69A/0x5C794` ไม่มีผู้เรียกหรือ fixup ที่ชี้จุดเข้าในขอบเขตการสแกน การคำนวณเพดานในเส้นทางที่ตรวจใช้ระยะของรถแต่ละคันจากตารางอันดับ อันดับของผู้เล่นเลือกคันที่จะได้รับคำสั่งเสริม ข้อสังเกตนี้อิงทางเรียกตรงและจุดตรวจ DOSBox ที่ระบุ [ผลค้นผู้เรียก](evidence/2026-12-08-road-opponent-update-c/callers.json)

## บิลด์และผลตรวจรับ

แชร์ชนิดข้อมูลและฟังก์ชันค้นระยะกับตัวตั้งค่าคู่แข่งเดิมใน header C บิลด์ฐานหลังแชร์ header SHA-256 `889b91e7845203e0e466e03d56165d72e3773dd05144ffe399bd70f168cfe4ff` ตรวจซ้ำ 37 ชุดก่อนออกตัวและข้ามเส้นของงานก่อนหน้าเทียบกับผลที่บันทึกไว้ ทุกชุดตรงกัน จากนั้นบิลด์ตัวอัปเดตด้วย GCC i386 และ GNU Binutils ต่อ 662 ไบต์รวม padding 3 ที่ LE `0x19E675` ใช้ 415 หน้าและ fixup 4,613 จุด CALL LE `0x646AF` ที่ออฟเซ็ตไฟล์ `0x72EAF` เปลี่ยนจาก `e8e67effff` เป็น `e8c49f1300` บิลด์ใช้งาน SHA-256 `05f1c7007794b994e91394caa3837acb37efe828d39866a95403c6e090b3cb24` [ซอร์ส C](../tools/decomp/src/dos/road_opponent_update.c) · [header](../tools/decomp/src/dos/road_opponent_state.h) · [ตัวสร้าง](../tools/decomp/tools/build_road_opponent_update.py) · [ไบต์และแฮช](evidence/2026-12-08-road-opponent-update-c/release-patch.json) · [ผลตรวจงานก่อนหน้า](evidence/2026-12-08-road-opponent-update-c/opponent-init-regression-report.json)

- **26 กรณีตรงกับ LE ใน DOSBox** โพรบแทรกสถานะหลังเข้า Scotland แล้วเรียกปลายทางจริงจาก CALL `0x646AF` ครอบคลุมผู้นำ กลางกลุ่ม ท้ายกลุ่ม จุดขอบ 127/128, 255/256, 640/641 ตัวนับถึงศูนย์ ผู้เล่นจบ การปรับเพดานกับเศษ และการคูณแบบ signed เก็บ 29 ชุดข้อมูล ชุดละ 2,780 ไบต์ รวม 80,620 ไบต์ SHA-256 `e3dac0c8aae329e807006f1f5cf3541d9517f2332f15bd1dee941dce56f4cd28` ฝั่ง C ผ่านอีกหนึ่งกรณีเมื่อตารางอันดับไม่มีรถผู้เล่น [รายงาน C](evidence/2026-12-08-road-opponent-update-c/opponent-update-c-report.json) · [รายงาน LE](evidence/2026-12-08-road-opponent-update-c/opponent-update-le-report.json) · [ดัชนีสแนปช็อต](evidence/2026-12-08-road-opponent-update-c/opponent-update-comparison.json)
- **ลูปแข่งจริงเลือก ส่ง และใช้คำสั่งได้** โพรบตั้งเฉพาะตัวนับระยะเป็นศูนย์หลังไฟเขียว แล้วปล่อยให้ลูปเดินตามปกติโดยไม่มีอินพุต ในทั้งสองบิลด์ รถคู่แข่งหมายเลข 7 ได้คำสั่ง 3 ที่เฟรม 208 ตัวนับเริ่ม 35 และเกมส่งคำสั่งที่เฟรม 226 เมื่อเป็น −1 ลูปรถรับแล้วล้าง selector ในเฟรม 227 ข้อมูลสามจุดตรงกัน 120 ไบต์ พร้อมคิวเสียง `0x2B` ที่จุดตั้งคิว ชุดออกตัวปกติแยกต่างหากยืนยันว่าคู่แข่งทั้งเจ็ดข้ามเส้นเริ่มที่เฟรม 292 และสแนปช็อต 288 ไบต์ตรงกัน [โพรบ](../tools/decomp/tests/road_opponent_update_probe.S) · [ข้อมูลคำสั่ง C](evidence/2026-12-08-road-opponent-update-c/live-event-c.bin) · [ข้อมูลคำสั่ง LE](evidence/2026-12-08-road-opponent-update-c/live-event-le.bin)
- **เส้นทางจริงจากเมนู Scotland ผ่านทั้งจบและ QUIT** เฟรมพร้อมออกตัวตรงกับภาพอ้างอิงทุกพิกเซล เฟรมขับรอบ 1/4 คือ 3296 ที่ 47.028 วินาทีของ AVI รอบ QUIT เฟรมผลจากชุดทดสอบใกล้เส้นชัยรอบสุดท้ายคือ 3321 ที่ 47.384 วินาทีใน AVI รอบจบ รถจบครบแปดคัน เปิด HISORT ต่อด้วย GOV ส่วน QUIT กลับ START ทั้งสองทาง RALLY รับข้อมูลตรงกับ ROAD ครบ 219 ไบต์ และ DOSBox ไม่มีรายงานอ่านเขียนหน่วยความจำผิด [ภาพขับ](evidence/2026-12-08-road-opponent-update-c/scotland-driving.png) · [ภาพผลก่อนส่งต่อ](evidence/2026-12-08-road-opponent-update-c/scotland-finished.png) · [พิกัดเฟรม](evidence/2026-12-08-road-opponent-update-c/scotland-frames.json) · [ผลจบ](evidence/2026-12-08-road-opponent-update-c/finish-report.json) · [ผล QUIT](evidence/2026-12-08-road-opponent-update-c/quit-report.json)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยเกมชุด WAV และ BOINK ที่ผ่านเฟส 1.3.8 รอบผ่านเมนูใช้ X11 ส่งปุ่มให้ DOSBox

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/opponent-update-c/recheck

python3 -B tools/decomp/tools/build_road_opponent_update.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_opponent_update_dosbox.py "$game" "$dosbox" "$handoff" "$out/c"
python3 -B tools/decomp/tools/check_road_opponent_update_dosbox.py "$game" "$dosbox" "$handoff" "$out/le" --implementation le
cmp -n 80620 "$out/c/scenarios/OPPTEST.OUT" "$out/le/scenarios/OPPTEST.OUT"
cmp "$out/c/live_event/OPPTEST.OUT" "$out/le/live_event/OPPTEST.OUT"
cmp "$out/c/live_start/OPPONENT.OUT" "$out/le/live_start/OPPONENT.OUT"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

คาดว่าตัวตรวจทั้งสองรันผ่าน ไฟล์ `OPPTEST.OUT` ฝั่ง C มีกรณีเพิ่มท้ายสุด ใช้ `gzip -dc` เปิดข้อมูลดิบในหลักฐาน แต่ละสแนปช็อตมีหัวสถานะคำสั่ง 28 ไบต์ ระเบียนคู่แข่ง 128 ไบต์ และรถเต็มระเบียนแปดคัน 2,624 ไบต์ ตัวชี้ในหัวข้อมูลและระเบียนคู่แข่งเก็บเป็นออฟเซ็ตจากฐาน LE รอบผ่านเมนูต้องได้ `ROAD.OUT` ตรงกับ `RALLY.OUT` ทั้งสองทาง [ตัวตรวจ DOSBox](../tools/decomp/tools/check_road_opponent_update_dosbox.py) · [อินพุตชุดคำนวณ](evidence/2026-12-08-road-opponent-update-c/scenario-input.bin.gz) · [เอาต์พุตชุดคำนวณ](evidence/2026-12-08-road-opponent-update-c/scenario-output.bin.gz)
