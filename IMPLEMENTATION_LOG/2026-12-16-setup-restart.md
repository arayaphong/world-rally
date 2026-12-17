# ข้อ 9 เข้า SETUP จาก START บันทึก ยกเลิก และเปิดเกมใหม่ใน DOSBox

16 ธันวาคม 2026 เวลาไทย · [สารบัญทดสอบ](2026-12-14-game-coverage-index.md) · [ทางเปิดเกมข้อ 8](2026-12-16-logo-intro.md) · [ผล SETUP เดิม](2026-12-12-setup-closure.md) · [การอ่านและเขียน CFG](2026-12-12-setup-config.md) · [เมนูย่อย](2026-12-11-setup-options-c.md)

**ผลสำคัญ** Accept เก็บการเปลี่ยนแปลงไว้ในเมนูรอบนั้น ต้องเลือก Save ที่หน้าหลักของ SETUP จึงจะได้ค่าใหม่หลังเปิดเกมอีกครั้ง กด Esc ในเมนูย่อยจะยกเลิกเฉพาะส่วนที่กำลังแก้ กด Esc หรือเลือก Quit ที่หน้าหลักของ SETUP กลับไป START โดยไม่บันทึกการแก้ไขในรอบนั้น

ใช้ 26 เคส แต่ละเคสเปิดเกมสองครั้งบนโฟลเดอร์เกมเดิม ทำซ้ำ 3 ชุดจาก ZIP แยกกัน รวม **78 คู่ หรือ 156 ครั้งที่เปิดเกม** เคสวัด 20 เคสต่อชุดเก็บสถานะเมนูและภาพใน SETUP เดิมที่แทรกจุดอ่านค่า อีก 6 เคสควบคุมใช้ SETUP และ START โดยตรงจากเกม WAV บันทึกผลผ่าน RALLY การอ่านทรัพยากรและไฟล์ CFG ทุกคู่ผ่านเส้นทาง SETUP ตอนเปิดเกม → FADE → SPLIT → BIGI → START → SETUP จากเมนู → START ทั้งสองครั้ง

| กลุ่ม | เคส | สิ่งที่ตรวจได้หลังเปิดใหม่ |
| --- | ---: | --- |
| ภาษา | 4 | language เซฟ French ได้ ส่วน language-back ยกเลิกก่อนยืนยันตัวเลือก, language-esc และ language-quit กลับไป English แม้เห็นหน้าหลักภาษาฝรั่งเศสแล้วในสองเคสหลัง |
| ผังคีย์บอร์ด | 2 | layout เปลี่ยน UK.KB เป็น BE.KB ได้ ส่วน layout-back ยกเลิกแล้วคง UK.KB |
| กราฟิก | 3 | graphics เซฟได้ 6 ค่า ส่วน graphics-back กด Esc ในเมนูย่อยแล้ว Save และ graphics-esc กด Accept แล้ว Esc ที่หน้าหลัก ล้วนกลับเป็นค่าเดิม |
| เสียง | 3 | audio ลด Sound FX Voices จาก 8 เป็น 4 ลด Volume จาก 100 เป็น 80 ส่วน audio-back คืนทั้งสองค่า และ warning เปลี่ยนพอร์ต 220h เป็น 240h พบคำเตือน กด Space แล้ว Esc ก่อน Save เปิดใหม่กลับเป็น 220h |
| กำหนดปุ่ม | 3 | keyboard ย้าย Accelerate จากลูกศรขึ้นเป็น C ส่วน keyboard-back ยกเลิกใน Define Keyboard และ controls-back ยืนยันใน Define Keyboard แล้วยกเลิกที่ Controls ทั้งสองทางคงลูกศรขึ้น |
| จอย | 1 | no-joystick ใช้ joysticktype=none เมื่อเลือกแถวจอยยังเห็น JOYSTICK OFF และ CFG ไม่เปลี่ยน |
| หลายหมวด | 2 | combined เซฟกราฟิก 6 ค่า ภาษาและผังคีย์ใหม่ด้วย Save เดียว ส่วน mixed เปลี่ยนภาษาแล้วกดยกเลิกผังคีย์ ได้ French และ UK.KB |
| ออกจาก SETUP โดยไม่แก้ | 2 | save กับ exit ให้ CFG เดิมทั้งคู่ แต่พบการเรียก Save จากเมนูเฉพาะกรณีแรก |
| ชุดควบคุม | 6 | stock-language, stock-language-esc, stock-graphics, stock-audio, stock-keyboard และ stock-combined ได้ไฟล์ตรงกับเคสวัดที่ส่งปุ่มเหมือนกันทุกไบต์ |

[สรุป 26 เคส](evidence/2026-12-16-setup-restart/catalog/summary.csv) · [การเปิดเกม 52 ครั้งชุดแรก](evidence/2026-12-16-setup-restart/catalog/visits.csv) · [จุดอ่านเขียน CFG](evidence/2026-12-16-setup-restart/catalog/restart.csv) · [ไบต์ที่เปลี่ยน](evidence/2026-12-16-setup-restart/catalog/changes.csv) · [ปุ่มและแถว](evidence/2026-12-16-setup-restart/catalog/keys.csv) · [ทางเรียก EXE](evidence/2026-12-16-setup-restart/catalog/events.csv) · [ภาพและแฮช](evidence/2026-12-16-setup-restart/catalog/frames.csv) · [เทียบสามชุด](evidence/2026-12-16-setup-restart/catalog/repeat.csv)

## ตัวอย่างภาพ VGA หลังเปิดเกมใหม่

| จุดตรวจ | ภาพจากชุดแรก |
| --- | --- |
| เลือกภาษาแล้วออกด้วย Esc | [ก่อนออก](evidence/2026-12-16-setup-restart/recorded/language-esc1/u00163.png) → [เปิดใหม่ภาษาอังกฤษ](evidence/2026-12-16-setup-restart/recorded/language-esc2/u00050.png) |
| เซฟหลายหมวดในครั้งเดียว | [ก่อนกด Save](evidence/2026-12-16-setup-restart/recorded/combined1/u00548.png) → [เปิดใหม่](evidence/2026-12-16-setup-restart/recorded/combined2/u00050.png) → [ค่ากราฟิก](evidence/2026-12-16-setup-restart/recorded/combined2/u00115.png) |
| กราฟิกและปุ่ม | [Graphics](evidence/2026-12-16-setup-restart/recorded/graphics2/u00115.png) · [Accelerate เป็น C](evidence/2026-12-16-setup-restart/recorded/keyboard2/u00107.png) |
| เสียง | [Sound หลังเซฟ](evidence/2026-12-16-setup-restart/recorded/audio2/u00082.png) · [คำเตือนก่อนกด Space](evidence/2026-12-16-setup-restart/recorded/warning1/u00208.png) · [ค่ากลับมาเมื่อเปิดใหม่](evidence/2026-12-16-setup-restart/recorded/warning2/u00082.png) |
| จอยและปลายทาง | [จอยปิด](evidence/2026-12-16-setup-restart/recorded/no-joystick1/u00115.png) · [START หลังกลับจาก SETUP](evidence/2026-12-16-setup-restart/recorded/combined2/n0.png) |

ภาพแต่ละไฟล์อ่านพื้นที่ VGA 64,000 ไบต์ที่ 320×200 และพาเลต DAC อีก 768 ไบต์ เก็บการวาดครั้งที่ 50 ใน SETUP และเมื่อพบรหัสกดใหม่ ภาพแสดงผลที่เพิ่งส่งขึ้นจอ จังหวะที่เมนูประมวลผลปุ่มกับภาพบนจออาจเหลื่อมกัน START เก็บที่อัปเดต 80 ทั้งก่อนเข้าและหลังออก

## ความต่างระหว่างค่าบนจอ ค่าขณะรัน และไฟล์

ไฟล์ `WorldRal/SETUP/SETUP.CFG` เริ่มต้น 68 ไบต์ SHA-256 `a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076` ตัวเลขต่อไปนี้เป็นเลขฐานสิบหก

| ตำแหน่ง | เดิม → ใหม่ | ความหมาย |
| --- | --- | --- |
| `0B–0C` | `08 64 → 04 50` | จำนวนเสียงเอฟเฟกต์และระดับเสียง |
| `0D` และ `15` | `48 → 2E` ทั้งสองช่อง | ใน keyboard ค่าแรกเปลี่ยนที่อัปเดต 124 ส่วนสำเนาสำหรับควบคุมเปลี่ยนที่ 358 เมื่อบันทึก |
| `3B–40` | `01 02 04 01 01 01 → 02 01 03 00 00 00` | Rotation Huge, Camera Pan Tiny, Road Depth Medium, ปิด 3D Objects Mapping, Road Mapping และ Dust |
| `42` และ `43` | `00 → 01` แยกกัน | ภาษาและผังคีย์บอร์ด อ่าน FRENCH.LNG และ BE.KB แทน ENGLISH.LNG และ UK.KB |

ใน graphics-back แก้ครบหกช่องที่อัปเดต 366 กด Esc แล้วค่าเดิมกลับมาพร้อมกันที่ 382 ใน graphics-esc ค่าชั่วคราวยังอยู่ในหน่วยความจำตอนออก แต่ไม่พบการเรียก Save จากเมนู ผลทั้งสองเหมือนกันเมื่อเริ่มเกมใหม่ ใน mixed การยกเลิกผังคีย์ไม่ได้ล้างภาษาที่เลือกไว้ก่อนหน้า

จุดตรวจ `BEFORE.CFG`, `BOOT.OUT`, `AUTO.OUT`, `OPEN.OUT`, `SAVE.OUT` และ `AFTER.CFG` ใช้แยกไฟล์ก่อนเปิด ค่าโหลดตอนบูต ค่าในหน่วยความจำหลังเส้นทางเขียนอัตโนมัติ ค่าโหลดเมื่อเข้าจากเมนู ค่าในหน่วยความจำหลังเรียก Save และไฟล์หลังเกมจบ ตามลำดับ เกมเรียกเส้นทางเขียนอัตโนมัติตอนบูตแม้เมื่อไม่ได้แก้ค่า จึงใช้เวลาแก้ไขไฟล์อย่างเดียวตัดสินไม่ได้ว่าผู้เล่นเลือก Save หรือไม่ พบ AUTO ครบ 40 ครั้งและ SAVE เฉพาะ 16 ครั้งต่อชุดวัด

## ทำซ้ำ

จากรากโครงการบน Linux ใช้ Bash, Python 3, Pillow, GNU Binutils, inotify และ DOSBox Staging 0.83.1 รุ่น 8888e ตามที่ระบุใน [repeat.sh](evidence/2026-12-16-setup-restart/repeat.sh) เลือกไดเรกทอรีผลใหม่ใน build และเผื่อเนื้อที่สำหรับเกม 9 สำเนาพร้อมกัน

```bash
here=IMPLEMENTATION_LOG/evidence/2026-12-16-setup-restart
bash "$here/verify.sh"
bash "$here/repeat.sh" build/setup-check-01
```

- [verify.sh](evidence/2026-12-16-setup-restart/verify.sh) อ่านไฟล์ที่เก็บไว้โดยไม่เปิดเกม ตรวจแฮชข้อมูลดิบ CFG ลำดับปุ่มและภาพ แล้วสร้างตารางเทียบด้วย [verify.py](evidence/2026-12-16-setup-restart/verify.py) ตัวตรวจ [negative.py](evidence/2026-12-16-setup-restart/negative.py) ปฏิเสธข้อมูลแก้ผิด 12 กรณีและตัวอย่างที่หยุดก่อนเข้าเมนู
- repeat.sh ตรวจแฮช ZIP และ DOSBox ใช้ [prepare_dos.py](evidence/2026-12-15-road-contact-matrix/prepare_dos.py) เตรียมเกม WAV จาก `game/World_Rally_Fever_-_Born_on_the_Road_1996.zip` ประกอบจุดวัดลงสำเนาใน [options.py](evidence/2026-12-16-setup-restart/options.py) แล้วใช้ [profiles.py](evidence/2026-12-16-cup-restart/profiles.py) เปิด DOSBox ใหม่สองครั้งต่อเคส ใช้โฟลเดอร์ installed แยกแต่ละคู่ ล้างเฉพาะผลวัดที่รากไดรฟ์จำลองระหว่างครั้ง คงไฟล์ CFG เดิมไว้ ตรวจ PID ต่างกันและค่า stat ทั้ง device, inode, ขนาดและเวลาแก้ไขตรงกันจากหลังครั้งแรกถึงก่อนครั้งสอง
- ใช้ SDL offscreen เสียง dummy, memsize 32, core normal, cpu_cycles 30000, cpu_cycles_protected 41000, SBPro2 220 IRQ7 DMA1 ไม่มี MIDI และจอย ป้อน `autotype -w 15 -p 0.18 down enter , , , ,` แล้วตามด้วยปุ่มใน visits.csv โดย d/u/e/x/c/s คือ Down/Up/Enter/Esc/C/Space ตามลำดับ คำสั่งเต็มอยู่ใน PLAY.BAT.gz ครั้งสองตรวจหน้าหลักแล้วออกด้วย Esc สำหรับกราฟิก เสียง และปุ่มให้เปิดหมวดย่อยดูก่อนออก
- ชุดแรกอยู่ที่ [recorded](evidence/2026-12-16-setup-restart/recorded/) รหัสเคสลงท้าย 1 หรือ 2 ส่วน [second](evidence/2026-12-16-setup-restart/second/) และ [third](evidence/2026-12-16-setup-restart/third/) เก็บไฟล์ที่ต่างจากชุดแรกและตารางของแต่ละชุด [recheck.py](evidence/2026-12-16-setup-restart/recheck.py) สร้างลิงก์ในไดเรกทอรีชั่วคราวเพื่ออ่านไฟล์ที่ซ้ำกัน ตรวจทั้งสามชุดใหม่ เทียบตารางสรุป จุดอ่านเขียน แถวปุ่ม การเปลี่ยนค่าและภาพ ใช้ `--save <ผลชุดสอง> <ผลชุดสาม>` เมื่อสร้างฐานหลักฐานใหม่ที่ยังไม่มี second และ third
- ผลของชุดใหม่อยู่ใน recorded, builds, original.asm และ catalog สคริปต์ [origins.py](evidence/2026-12-16-setup-restart/origins.py) อ่าน LE และ MZ ต้นทาง ตรวจ SHA-256 แล้วเทียบ [assembly และแฮชทรัพยากร](evidence/2026-12-16-setup-restart/original.asm) ตัวเก็บใช้ GNU as/ld สำหรับโค้ด x86 ที่รันในสำเนาเกม DOS เท่านั้น

## ตำแหน่งวัดและข้อมูลดิบ

ใช้ SETUP.EXE รุ่น WAV SHA-256 `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` ค้นไบต์ด้วย REA/Ghidra แบบ raw ยืนยัน offset ไฟล์ `0x413DA, 0x4174E, 0x3B6A0, 0x3BE04, 0x3B66D` ตามลำดับ ดู [พารามิเตอร์ ผลและ Evidence ID](evidence/2026-12-16-setup-restart/rea.json) ลบ `0x8C00` เพื่อได้พิกัด object ต้นทาง ตำแหน่งและไบต์หลังขยาย LE ดู [รายการแก้ชุดวัด](evidence/2026-12-16-setup-restart/builds/trace/patch.json) และ [ชุดควบคุม](evidence/2026-12-16-setup-restart/builds/control/patch.json)

| LE object | ไบต์เดิม → ไบต์สำเนาวัด | ตำแหน่งเก็บค่า |
| --- | --- | --- |
| `387DA` | `e80ea2ffff → e8a6b40200` | เรียก 329ED เดิม อ่าน 68 ไบต์จากต้น object แยกเป็น BOOT และ OPEN ตามลำดับการเรียก |
| `38B4E` | `e8ff9effff → e86eb10200` | เรียก 32A52 เดิม เก็บ AUTO |
| `32AA0` | `e8adffffff → e837120300` | เรียก 32A52 หลังแปลงปุ่ม เก็บ SAVE |
| `33204` | `f3a55f5e59 → e9ef080300` | ทำ REP MOVSD และคืนรีจิสเตอร์ตามเดิม เก็บหลังส่งภาพ |

[settings.S](evidence/2026-12-16-setup-restart/settings.S) เขียน OPTIONS.OUT ทีละ 96 ไบต์แบบ `<7I68s` มีลำดับวาด, ESI ลบฐาน object, แถวที่ `42F6`, ธงออก `42FA`, เวลา `24170`, โหมดเฟด `3165A`, scan `2416C` และ CFG 68 ไบต์ ESI เป็นพิกัดตารางเมื่ออยู่ในลูปเมนู ระหว่าง callback อาจชี้ข้อมูลอื่นจึงเก็บค่าดิบ [menu.S](evidence/2026-12-16-setup-restart/menu.S) ใช้ START object `4FE70` เรียก `24C38` เดิม บันทึก MENU.OUT และ NEXT.OUT แบบ `<12i` ตาม [ข้อ 6](2026-12-16-rolling.md) แล้วจบ START ครั้งที่สองที่อัปเดต 80 ชุดควบคุมรอจน START หมดเวลาเอง

ใช้ตัววัด RALLY จาก [record.py](evidence/2026-12-16-rolling/record.py) บันทึก HANDOFF.BIN รูปแบบ `<BBHI64s219s` เก็บชนิดก่อนเรียก/หลังคืน ขั้น สถานะ DOS เวลา BIOS ชื่อ EXE และบล็อกสถานะ ที่ +CB หลัง START เลือก SETUP ได้ 2 และ +CF เป็น −2 ก่อนเรียก SETUP ค่า +CB เป็น 0 บล็อก 219 ไบต์ตรงกันทั้งก่อนและหลัง SETUP คืน RALLY ตั้ง +CB เป็น 1 ให้ START ชุดควบคุมเห็น START ครั้งที่สองส่ง 5 แล้ว RALLY หยุดก่อนเรียกเดโม

## ผลทดสอบและข้อจำกัด

- ทุกชุดเก็บการวาด SETUP 8,364 ครั้ง ภาพ 476 จุด และการเปลี่ยนไบต์ 51 รายการต่อชุด ผลเทียบทั้งสามชุดตรงกัน ที่ no-joystick พบ 9 จังหวะกดจาก 10 ปุ่มที่ส่ง จุดวัดเห็นรหัสปล่อย `9C` ของ Enter ครั้งที่สองบนแถวจอย แต่ไม่ทันเห็นรหัสกด จึงยืนยันได้เฉพาะปุ่มที่ส่ง สถานะ JOYSTICK OFF และ CFG เดิม การทดสอบนี้ไม่มีอุปกรณ์จอยจริง
- [ตารางการทดลองก่อนรับผล](evidence/2026-12-16-setup-restart/diagnostics/pilots.csv) ครั้งแรกตัวคัดลอกไม่มีโฟลเดอร์ installed จึงสร้างก่อนเปิดเกม ชุดนำร่องวัดภาพ 5 คู่ผ่าน ต่อมาเมื่อเพิ่มจุดอ่าน CFG ไฟล์เดิมจบที่ object `0x63AF5` ส่วน linker จัดแนว .text ให้เริ่มอีก 3 ไบต์ถัดไป จุด CALL ไปยัง loaded จึงเข้าก่อนคำสั่งจริง เกิด `IRET:Illegal descriptor type 0x0` ใน 20 เคสวัดก่อนเข้าเมนู ดู [log ตัวอย่าง](evidence/2026-12-16-setup-restart/diagnostics/unaligned/graphics1/) และ [ไบต์ชุดที่ล้มเหลว](evidence/2026-12-16-setup-restart/diagnostics/unaligned/patch.json) แก้โดยเติม NOP 3 ไบต์ก่อนตำแหน่งที่จัดแนวแล้ว คำนวณที่อยู่ linker และปลายทางทุกจุดให้ใช้ฐานเดียวกัน ตรวจ opcode ก่อนรันใหม่
- ชุดซ้ำที่สองรันพร้อมกัน 8 งาน เชลล์จบด้วยรหัส 143 หลังบันทึก 50 จาก 52 ครั้ง จึงรัน stock-keyboard และ stock-combined ใหม่ทั้งคู่ตั้งแต่เริ่มในพื้นที่ใหม่ ใช้เกมชุดเดิม ตรวจ patch และ assembly ตรงกันก่อนรับผลทั้งสองครั้งของแต่ละคู่ ชุดที่สามใช้ repeat.sh พร้อมกัน 9 งานจบด้วยรหัส 0 ผลที่นับทั้ง 156 ครั้งไม่มี Illegal access ทุกคู่ทดสอบการโหลดกลับใน SETUP ขอบเขตยังไม่รวมผลระหว่างขับรถ ไม่ได้รัน Native หรือ High Scores
- หยุดที่ข้อ 9 หัวข้อถัดไปที่เสนอคือเลือก QUIT จาก START แล้วตรวจการออกจากเกมและการคืนสถานะให้ DOS
