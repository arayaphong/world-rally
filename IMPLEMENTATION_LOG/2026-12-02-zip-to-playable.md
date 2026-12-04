# เครื่องมือเตรียม World Rally Fever จาก ZIP

2 ธันวาคม 2026 (Asia/Bangkok) · [แผนต้นทาง](ZIP_TO_PLAYABLE_PLAN.md)

## สร้างเครื่องมือและเตรียมเกม

จากรากโปรเจกต์ที่มี ZIP ต้นทาง ใช้ Python 3.11 ขึ้นไป, GCC ที่สร้าง i386 ได้ และ GNU Binutils

```sh
./scripts/build_prepare_bundle.sh
```

ผลคือ `prepare-world-rally.pyz` หนึ่งไฟล์ รุ่นนี้ขนาด 49,159 ไบต์ SHA-256 `4d58dcc4f91da4291befc806870f38a57ffe8e3001f73c504351800078aff12f` สร้างสองครั้งด้วย GCC 16.2.1 และ GNU Binutils 2.47 แล้ว `cmp` ตรงกันทุกไบต์ สคริปต์รับเส้นทางผลลัพธ์ `.pyz` เป็นอาร์กิวเมนต์ได้เมื่อจะเก็บสำเนาที่อื่น

คัดลอก `.pyz` ไปวางข้าง `World_Rally_Fever_-_Born_on_the_Road_1996.zip` แล้วรันบน Linux x86-64 ที่มี Python 3.11 ขึ้นไป อินเทอร์เน็ต และพื้นที่ชั่วคราวอย่างน้อย 1.55 GB

```sh
python3 prepare-world-rally.pyz
cd 'World Rally Fever'
./run.sh
```

ใช้ `--output PATH` เพื่อเลือกตำแหน่งชุดเกม โดยให้โฟลเดอร์แม่ของ `PATH` มีอยู่และ `PATH` ยังว่างจากชื่ออื่น ตัวเตรียมจะไม่เขียนทับปลายทางที่มีอยู่ ชุดเกมเปิดได้แบบออฟไลน์ เมื่อเตรียมสำเร็จ สำเนา `.pyz` ที่รันจะถูกลบโดยคง ZIP ต้นทางไว้ ใช้สำเนา `.pyz` เมื่อจะเก็บตัวที่สร้างไว้สำหรับใช้ซ้ำ

## พฤติกรรมและตำแหน่งที่แก้

- [ตัวเตรียมเกม](../tools/prepare-world-rally/__main__.py) ตรวจ SHA-256 ของ ZIP และดาวน์โหลด DOSBox Staging 0.83.1 Linux x86-64 จาก release ที่กำหนด ใช้ TLS, timeout 30 วินาที และตรวจขนาด 29,267,356 ไบต์กับ SHA-256 ก่อนส่งข้อมูลให้ตัวอ่าน tar ค่า SHA-256 มาจาก [รายการไฟล์เผยแพร่ทางการ](https://github.com/dosbox-staging/dosbox-staging/releases/expanded_assets/v0.83.1)
- [ตัวอ่านแทร็ก 1](../tools/prepare-world-rally/disc.py) ตรวจ PVD ที่ sector 16 ได้ volume `WRF` ขนาด 14,130 logical blocks ในขอบเขตแทร็กแรก ซึ่งสิ้นสุดก่อน sector 14,276 ตาม `INDEX 0` ของแทร็ก 2 อ่าน Mode 2 Form 1 โดยใช้ payload 2,048 ไบต์จาก offset 24 ตรวจค่าที่บันทึกทั้งสอง byte order, sector subheader, ชื่อและขอบเขต เช่น extent ที่ล้ำแทร็กหรือชื่อที่ชนกัน อ่าน directory records ไปตามแต่ละ extent แล้วเขียนและตรวจ hash ได้ 437 ไฟล์ รวม 28,393,020 ไบต์ก่อนคัดไฟล์ที่ใช้เฉพาะการติดตั้ง
- การ rip ใช้ [สคริปต์เดิม](../scripts/rip_wrf_audio.py) โดยเขียน `WRF.GOG` และ `WRF.DAT` จาก ZIP ไปยังไฟล์ชั่วคราว ใช้ BIN เดิมทุกไบต์และแก้ CUE แค่ชื่อไฟล์ในบรรทัดแรก `WRF.GOG` → `WRF.bin` ได้ WAV 18 แทร็ก ค่าที่ rip คืนมาถูกใช้ตรวจผลในหน่วยความจำ เกณฑ์แยกไฟล์ชั่วคราวออกจากชุดเล่นทำให้ตัวเตรียมไม่ต้องเขียน `TRACKS.CSV` หรือ `BUILD_MANIFEST.json` ลงดิสก์ รายงานการตรวจเก็บในโปรเจกต์
- [สคริปต์แพตช์](../scripts/apply_wav_patch.py) แยก `link_patch()` และ `apply_linked_patch()` จาก `build()` เพื่อให้ทั้งวิธีเดิมและ `.pyz` ใช้การแก้ LE ชุดเดียวกัน ตัวสร้าง `.pyz` ลิงก์ C/assembly ล่วงหน้าและใส่ `manifest.json` รูปแบบ 1 ใน zipapp ซึ่งมี SHA-256 ของ ZIP, รายชื่อ 18 ไฟล์ใน `WorldRal/`, เวอร์ชัน compiler/linker และตารางต่อ EXE ที่มี SHA-256 สองฝั่ง ตำแหน่ง payload และแต่ละ hook ในรูป `{offset, before, after, meaning}` เมื่อเตรียมเกม ตัวเตรียมตรวจ EXE เดิมทั้งสำเนาที่ติดตั้งและสำเนาที่แตกจากแผ่น อ่าน payload จาก zipapp แล้วประกอบ mapped pages แบบเดิม ค่า hash ของ EXE ที่ได้ครบเก้าโมดูลตรงกับ [diff แพตช์เดิม](2026-12-02-wav-patch-diff.json)
- ขั้นเผยแพร่สร้างชุดเกมบนระบบไฟล์ปลายทางใน `.wrf-prepare-*` แล้วใช้ `renameat2(RENAME_NOREPLACE)` เผยแพร่ทีเดียว การเตรียมที่ล้มเหลวเก็บ ZIP และ `.pyz` ไว้ พอสำเร็จจะเก็บกวาด `.tar.xz`, BIN/CUE และ staging แล้วค่อยลบ `.pyz` ที่ใช้รันเมื่อ inode ยังตรงกับตอนเริ่ม

### Diff ของไฟล์ตั้งค่าเกม

`WorldRal/ROOTS.DIR` ต่างจาก ZIP ตาม diff นี้ ไฟล์จริงใช้ CRLF ทั้งก่อนและหลัง

```diff
--- ZIP/WorldRal/ROOTS.DIR
+++ World Rally Fever/WorldRal/ROOTS.DIR
@@ -1,2 +1,2 @@
-C:
-D:\
+C:\WorldRal
+C:\wrf\
```

`dosbox-world-rally.conf`, `run.sh` และ `play-world-rally.sh` มาจากชุดเปิดเกมในโปรเจกต์โดยตรง `mount c ..` ใช้รากชุดเกมเป็น `C:` และ `rally.exe` เริ่มจาก `C:\WorldRal`

### ไฟล์ที่คัดออก

ไฟล์ติดตั้งเดสก์ท็อปและ DOSBox สำหรับ Windows อยู่ฝั่งแพ็กเกจต้นทาง ชุดเล่นเก็บ DOSBox Linux พร้อม `lib/`, ทรัพยากร emulator และลิขสิทธิ์ ตัดอินทิเกรชันเดสก์ท็อป คู่มือและทรัพยากร webserver รวมถึง MIDI plug-in เพราะ config ใช้ Sound Blaster Pro และปิด MIDI output

ในแทร็ก 1 คัด `BOOT/BOOTDISK.EXE`, `BOOT/DOS4GW.EXE`, `BOOTDISK.EXE`, `INSTALL.EXE`, `LOADER.EXE`, `README.TXT` และ `TROUBLE.TXT` `strings` ของ `RALLY.EXE` แสดงไฟล์ที่เรียกเป็น `bigi\bigi.exe`, `start\start.exe`, `setup\setup.exe`, `go\intro2.exe`, `go\boink.exe`, `road.exe`, `go\gov.exe`, `credits\credits.exe`, `logo\split.exe`, `logo\fade.exe`, `hiscore\hisort.exe`, `hiscore\hiscore.exe` และ `rolling.exe` รวมถึง `tracker\scinit.exe` / `tracker\scuninit.exe` ซึ่งไม่มีใน ZIP หรือแทร็ก 1 เดิม `install.exe` ปรากฏในข้อความแจ้งเมื่อหา `roots.dir` ไม่เจอ และ `BOOTDISK.EXE` มีข้อความสร้างแผ่นบูตและชื่อ DOS extender `DOS4GW.EXE` การทดสอบเริ่มเกม ตั้งค่า และเข้าแข่งผ่านหลังตัดไฟล์เหล่านี้ รายการเก็บ `wrf/DATA/SIN512.BIN` เพราะเป็นไฟล์ข้อมูลเกมที่มากับแทร็ก 1

## ทดสอบซ้ำ

ตัวทดสอบใช้ Python ที่มี NumPy และ `unshare` ที่สร้าง user/network namespace ได้

```sh
python3 scripts/verify_prepare_bundle.py --output logs/zip-to-playable
```

การทดสอบเริ่มในโฟลเดอร์ชื่อไทยและมีช่องว่าง โดยวาง ZIP กับ `.pyz` เท่านั้น รันจาก working directory อื่นและใช้ `PATH` ว่าง ดาวน์โหลด DOSBox จริงแล้วตรวจว่าคง ZIP ต้นทางครบทุกไบต์ มี WAV ตรงกับตารางเดิม 18 ไฟล์ และ EXE ตรงกับแพตช์เดิมทั้งสองสำเนา ทดสอบย้ายชุดไปอีกตำแหน่ง เปิดเกมใน namespace ที่ไม่มีเครือข่าย และทดสอบ ZIP หายหรือเสีย พื้นที่ไม่พอ ดาวน์โหลดล้มเหลว hash ผิด DOSBox รันไม่ได้ และปลายทางมีอยู่แล้ว ตัวทดสอบใช้ข้อมูลจำลองสำหรับความล้มเหลวที่ทำซ้ำยาก ส่วนการเตรียมเกมปกติใช้ release จริง

ทดสอบ `--output` แยกในโฟลเดอร์ที่มี `notes.txt` และยืนยันว่าไฟล์นั้นยังอยู่ครบหลังลบ `.pyz` ตัวเรียกแพตช์แบบเดิม `scripts/apply_wav_patch.py --root PATH --originals ZIP --report PATH` บนชุดพร้อมเล่นรายงานตรงกับแพตช์เดิมทั้งเก้าโมดูลและไม่ต้องเขียน EXE ซ้ำ

ในชุดทดสอบแยก `HISORT.EXE` สร้าง `WorldRal/HISCORE/HISCORE.DAT` ขนาด 512 ไบต์ และการเปิดเกมเขียน `WorldRal/SETUP/SETUP.CFG` กลับได้ ตรวจ `openat` จาก DOSBox ควบคู่กับการทดสอบสคริปต์ โหมดเดโมที่ปล่อยไว้โดยไม่กดปุ่มยังพบ `Illegal read` ที่ `868:1cd560` ตรงกับ [อาการในชุดเดิม](2026-12-02-wav-solo.md) การเข้าเล่นสนาม Scotland และการทดสอบเสียงใช้ลำดับเปิดเกมและเข้าแข่งตามปกติ

ผลของ `.pyz` รุ่นที่ส่งมอบผ่านการทดสอบทั้งหมดในสคริปต์ ชุดเล่นเริ่มจาก 18 ไฟล์ใน `WorldRal/` และ 430 ไฟล์ข้อมูลใน `wrf/` พร้อม WAV 18 แทร็ก อีกครั้งที่เข้า Scotland แบบออฟไลน์ ตัวตรวจจับเจอเพลง `TRACK05.WAV` และเสียง Engine จาก `ENGLAND.MOD` พร้อมกันในสัญญาณที่ผ่านมิกเซอร์ ชุดควบคุมที่ปิดเสียง `TRACK05.WAV` ยังตรวจพบ Engine [ผลตรวจชุดเกม](../logs/zip-to-playable/prepare-bundle.json) · [ผลวิเคราะห์เสียง](../logs/zip-to-playable/no-cd-race.json) · [เสียงจากสนาม](../logs/zip-to-playable/no-cd-race.wav)
