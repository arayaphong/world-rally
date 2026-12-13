# World Rally Fever — เตรียมเกมจาก ZIP

[`prepare-world-rally.pyz`](tools/prepare-world-rally/prepare-world-rally.pyz) เตรียม **World Rally Fever: Born on the Road (1996)** จาก ZIP ที่คุณมีอยู่แล้ว ตัวติดตั้งมี `rally` สำหรับ Linux x86-64 อยู่ในตัว เตรียมและเปิดเกมได้แบบออฟไลน์

## เล่นชุด native

จากโฟลเดอร์โปรเจกต์ สร้างเกมด้วย C11, C++17, Python 3.11 ขึ้นไป และแพ็กเกจพัฒนาของ X11 กับ ALSA คำสั่งแรกอ่านแผ่นและเพลงจาก ZIP ของเกม ใช้โฟลเดอร์ทรัพยากรที่ว่างสำหรับการเตรียมครั้งแรก

```sh
python3 scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/native-assets
bash scripts/build_native_game.sh build/native-assets build/native-game
./build/native-game/rally
```

กด Enter ข้าม BIGI แล้วเลือก START → Rookie → นักขับ → ชื่อสามตัว กด Enter สามครั้งในหน้าชื่อเพื่อใช้ AAA ใน Scotland ใช้ ↑ เร่ง ←/→ เลี้ยว และ ↓ เบรก กด Esc เพื่อพัก กด ↑ เลือก QUIT แล้ว Enter เพื่อกลับหน้า START เลือก QUIT อีกครั้งเพื่อปิดเกม ชุดนี้ย้ายทั้งโฟลเดอร์ไปเล่นที่อื่นได้ [บันทึกการทดสอบชุดเนทีฟ](IMPLEMENTATION_LOG/2026-12-13-native-scotland-route.md)

ใช้ `./build/native-game/rally --module INSTALL_ROOT MODULE_NAME` เมื่อต้องการตรวจการโหลดโมดูล `.so` โดยตรง ตัวรันและโมดูลใช้ ABI รุ่น 2 ให้บิลด์ทั้งชุดด้วยคำสั่งข้างต้นเมื่ออัปเดตจากรุ่น 1 ไฟล์จุดตรวจ Scotland ขนาด 219 ไบต์เดิมยังเปิดได้ผ่าน `--scotland STATE_FILE`

ซอร์ส native อยู่ใน [`native/`](native/) โดยมี ABI ใน `abi/` ตัวรันใน `host/` และโค้ดฉากใน `scenes/` ซอร์ส emulator อยู่ใน [`runner/`](runner/) ส่วนซอร์สที่ใช้ร่วมกันอยู่ใน [`shared/`](shared/) [ผังซอร์สและตัวตรวจบิลด์](IMPLEMENTATION_LOG/NATIVE_SOURCE_LAYOUT_PLAN.md)

## เล่นผ่าน emulator

เรียก `./run.sh` จาก checkout ที่มี `game/WorldRal/` กับ `game/wrf/` และไบนารี `build/rally` ที่สร้างด้วย `bash scripts/build_runner.sh` ในชุดเกมที่เตรียมด้วย `.pyz` ใช้ `./run.sh` ในชุดนั้นเพื่อเปิด `WorldRal/RALLY.EXE` ผ่าน `runtime/rally` และ `libx86emu`

## โฟลเดอร์ใน checkout

- `game/` เก็บ ZIP ต้นทาง ข้อมูลเกม เซฟ และ DOSBox สำหรับงานอ้างอิง
- `build/` เก็บผลบิลด์ ชุดเล่น native อยู่ที่ `build/native-game/`
- `IMPLEMENTATION_LOG/` เก็บบันทึกและหลักฐานการทดสอบ บันทึกดั้งเดิมจาก `logs/` อยู่ที่ [`IMPLEMENTATION_LOG/logs/`](IMPLEMENTATION_LOG/logs/)

## สิ่งที่ต้องมีสำหรับตัวติดตั้ง .pyz

- Linux บนซีพียู x86-64-v3 ที่มี glibc 2.38 ขึ้นไปสำหรับชุดที่บิลด์นี้ และ Python 3.11 ขึ้นไปสำหรับเตรียมเกม
- ไลบรารี `libX11.so.6` และ `libasound.so.2` ของระบบ ใช้เดสก์ท็อป X11 หรือ XWayland และอุปกรณ์เล่นเสียง ALSA เริ่มต้น
- พื้นที่ว่างอย่างน้อย 1.55 GB บนระบบไฟล์ปลายทาง และสิทธิ์เขียนในโฟลเดอร์ที่ใช้เตรียมเกม
- ZIP ชื่อ `World_Rally_Fever_-_Born_on_the_Road_1996.zip` วางข้างสำเนา `prepare-world-rally.pyz` โดยคงไฟล์ ZIP ไว้ทั้งไฟล์

เครื่องมือตรวจ SHA-256 ของ ZIP ก่อนเริ่ม รุ่นที่รองรับมีค่า `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374`

## เตรียมและเปิดเกม

**ใช้สำเนาของ `.pyz`** เพราะเครื่องมือจะลบไฟล์ `.pyz` ที่รันเมื่อเตรียมสำเร็จ เก็บไฟล์ต้นฉบับของเครื่องมือไว้ต่างหากหากจะใช้ซ้ำ

เปิดเทอร์มินัลในโฟลเดอร์ที่วาง ZIP กับสำเนา `.pyz` แล้วรัน

```sh
python3 prepare-world-rally.pyz
cd 'World Rally Fever'
./run.sh
```

ค่าเริ่มต้นจะสร้าง `World Rally Fever/` ข้าง ZIP ต้นทาง ย้ายโฟลเดอร์เกมทั้งโฟลเดอร์ไปตำแหน่งอื่นได้ แล้วเปิดผ่าน `./run.sh` ในตำแหน่งใหม่

ถ้าต้องการสร้างชุดเกมที่อื่น ให้ใช้ `--output` โดยเลือกชื่อปลายทางที่ยังไม่มี และให้โฟลเดอร์แม่มีอยู่แล้ว

```sh
python3 prepare-world-rally.pyz --output '/path/to/games/World Rally Fever'
```

## เครื่องมือทำอะไรบ้าง

1. ตรวจ SHA-256 ของ ZIP และพื้นที่ว่าง แล้วตรวจและติดตั้ง `rally` กับ `libx86emu` จากใน `.pyz` ลง `runtime/` พร้อมไฟล์ใบอนุญาต
2. แตกโปรแกรมเกมไปยัง `WorldRal/` อ่านอิมเมจแผ่นแบบผสมจาก ZIP แล้วแตกข้อมูลของแทร็ก 1 ไปยัง `wrf/` แปลงแทร็กเสียง 2–19 เป็น `wrf/MUSIC/TRACK02.WAV` ถึง `TRACK19.WAV` ในรูป PCM สเตอริโอ 16 บิต 44.1 kHz
3. ใช้แพตช์ใน `.pyz` ให้เกมเปิด WAV ตามหมายเลขแทร็ก คลาย `FADE.EXE` เป็น DOS MZ ตัวเต็ม และตั้ง `WorldRal/ROOTS.DIR` ให้เกมหาโปรแกรมที่ `C:\WorldRal` และข้อมูลที่ `C:\wrf\` ตัวเรียก `run.sh` เริ่ม `RALLY.EXE` ผ่าน `runtime/rally` โดยหาพาธจากที่อยู่ของชุดเกม
4. ตรวจรายการไฟล์ก่อนย้ายชุดพร้อมเล่นไปยังปลายทางในขั้นเดียว จากนั้นลบไฟล์ชั่วคราวและสำเนา `.pyz` ที่ใช้รัน ZIP ต้นทางและไฟล์อื่นที่อยู่ข้างกันยังอยู่ครบ

## ถ้าเตรียมเกมไม่สำเร็จ

- `Unsupported or damaged ZIP` ให้ตรวจ SHA-256 ของไฟล์ ZIP ให้ตรงกับค่าด้านบน
- `Bundled rally could not start` ให้ตรวจชื่อไลบรารีที่ระบบแจ้งและติดตั้งแพ็กเกจที่ให้ไลบรารีนั้น การเตรียมจะหยุดก่อนสร้างโฟลเดอร์เกมปลายทาง
- `Destination already exists` ให้เลือกปลายทางใหม่ผ่าน `--output` เพื่อเก็บเกมและคะแนนในชุดเดิมไว้
- หากการเตรียมล้มเหลว ZIP กับ `.pyz` จะยังอยู่ หากเกมพร้อมเล่นแล้วแต่ลบ `.pyz` ไม่สำเร็จ เครื่องมือจะแจ้งตำแหน่งชุดเกมและไฟล์ที่ลบไม่ได้

ขอบเขตที่ตรวจรับได้ครอบคลุมการเปิดเมนู เข้า Scotland และขับพร้อมเพลงกับเสียงเครื่องยนต์ การตรวจจบการแข่งขัน การจัดอันดับ และการบันทึกคะแนนใหม่เป็นงานเฟส 4 ที่พักไว้
