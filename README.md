# World Rally Fever

วาง `World_Rally_Fever_-_Born_on_the_Road_1996.zip` ไว้ใน `game/` ทั้งสองทางใช้ ZIP เกมต้นทางชุดเดียวกันและเตรียมไฟล์สำหรับเล่นไว้คนละโฟลเดอร์

## เล่นผ่าน DOSBox

```sh
./run_dosbox.sh
```

ครั้งแรกสคริปต์แตกโปรแกรม DOS และอิมเมจแผ่นลง `game/dosbox/WorldRal/` แล้วเปิดเกมด้วย DOSBox Staging ใน `game/runtime/` หรือพาธที่ตั้งผ่าน `DOSBOX_BIN` ครั้งต่อไปใช้ไฟล์ที่แตกและเซฟที่อยู่ในชุด DOSBox เดิม

## เล่นชุด native

ติดตั้ง C11, C++17, Python 3.11 ขึ้นไป, ffmpeg และแพ็กเกจพัฒนาของ X11, Xext, ALSA, libpng, libvorbis (vorbisfile) กับ libhwy (Google Highway) แล้วรันจากรากโปรเจกต์ ครั้งแรกใช้ `--build all`

| คำสั่ง | การทำงานก่อนเปิดเกม |
| --- | --- |
| `./run_native.py --build all` | เตรียมทรัพยากรจาก ZIP และบิลด์โค้ดทั้งหมด |
| `./run_native.py --build code` | คอมไพล์ตัวรันและโมดูลทั้งหมด ใช้ทรัพยากรที่ติดตั้งไว้ |
| `./run_native.py --build assets` | เตรียมทรัพยากรจาก ZIP ใหม่ ใช้ตัวรันและโมดูลเดิม |
| `./run_native.py` | เปิดบิลด์ล่าสุดใน `build/native-game/` ทันที |

เลือกโหมดบิลด์เองเมื่อเปลี่ยนซอร์สหรือทรัพยากร สคริปต์ไม่ตรวจการเปลี่ยนแปลงอัตโนมัติ การเปิดบิลด์ล่าสุดและการบิลด์เฉพาะโค้ดไม่ต้องใช้ ZIP ทุกโหมดเก็บเซฟและค่าตั้งเดิมไว้ เพิ่ม `--version` ท้ายคำสั่งเพื่อให้ตัวรันแสดงเวอร์ชันแล้วจบแทนการเข้าเกม

กด Enter ข้าม BIGI แล้วเลือก START → Rookie → นักขับ → ชื่อสามตัว กด Enter สามครั้งในหน้าชื่อเพื่อใช้ AAA ใน Scotland ใช้ ↑ เร่ง ←/→ เลี้ยว และ ↓ เบรก กด Esc เพื่อพัก กด ↑ เลือก QUIT แล้ว Enter เพื่อกลับหน้า START เลือก QUIT อีกครั้งเพื่อปิดเกม ชุดนี้ย้ายทั้งโฟลเดอร์ไปเล่นที่อื่นได้

ใช้ `./build/native-game/rally --module INSTALL_ROOT MODULE_NAME` เมื่อต้องการตรวจการโหลดโมดูล `.so` โดยตรง ตัวรันและโมดูลใช้ ABI รุ่น 3 ให้ใช้ `./run_native.py --build all` เมื่ออัปเดตจากรุ่นเก่า

## เล่นบนเว็บ

`./run_web.py --build` ติดตั้ง Emscripten ลง `build/emsdk/` บิลด์ `build/web/` จาก ZIP แล้วเปิดที่ `http://localhost:8080` ครั้งต่อไปใช้ `./run_web.py` หน้าเว็บมีปุ่มสัมผัสสำหรับโทรศัพท์ `build/web/` มีข้อมูลเกมที่มีลิขสิทธิ์ ให้โฮสต์แบบส่วนตัวเท่านั้น ดู [ตัวรันบนเว็บ](docs/knowledge/architecture/web-runtime.md)

## เล่นบนแอนดรอยด์

เตรียม `build/native-assets/` จาก ZIP ก่อน แล้วติดตั้งเครื่องมือและสร้าง APK ลง `build/android/world-rally.apk` ต้องมี JDK 17 ขึ้นไป

```sh
python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/native-assets
bash scripts/setup_android_sdk.sh
WRF_KEYSTORE=build/world-rally.jks bash scripts/build_android.sh build/native-assets build/android
```

ครั้งแรกสร้างกุญแจเซ็นด้วยคำสั่ง `keytool` ที่หัวไฟล์ `scripts/build_android.sh` แล้วเก็บสำเนาไว้ ถ้ากุญแจหายจะติดตั้งทับไม่ได้ ต้องถอนแอปเดิมและเซฟจะหาย

แอปใช้กับ Android 10 ขึ้นไปบน ARM64 เล่นแนวนอนด้วยปุ่มบนจอ แถบซ้ายเลี้ยว แตะค้างตรงไหนก็ได้ในครึ่งขวาเพื่อเร่ง ดันนิ้วเร็วขึ้นกระโดด ดันเร็วซ้ายใช้อาวุธ เบรกที่ปุ่มเล็กมุมล่างขวา กดปุ่มพักค้าง 3 วินาทีระหว่างแข่งเพื่อดูหน้าวัดผล APK มีข้อมูลเกมที่มีลิขสิทธิ์ ให้ใช้ส่วนตัวเท่านั้น ดู [ตัวรันบนแอนดรอยด์](docs/knowledge/architecture/android-runtime.md)

ซอร์สเกมอยู่ใน [`src/`](src/) โดยมี ABI ใน `abi/` ตัวรันใน `host/` โค้ดฉากใน `scenes/` และตัวแปลงค่าเดิมใน `compat/` ดู [วงจรของฉากและการตรวจบิลด์](docs/knowledge/architecture/native-runtime.md)

## โฟลเดอร์ใน checkout

- `game/` เก็บ ZIP ต้นทาง ชุดเกม DOSBox และเซฟฝั่ง DOSBox
- `build/` เก็บผลบิลด์ ชุดที่ใช้เล่น native อยู่ใน `build/native-game/`
- `src/` เก็บซอร์ส native ทั้งหมด (`abi/`, `compat/`, `host/`, `scenes/`)
- `scripts/` เก็บขั้นตอนเตรียม บิลด์ และทดสอบชุด native
- `tools/` เก็บการตั้งค่า DOSBox เครื่องมือทดสอบเทียบ และงานถอดโค้ดใน `tools/decomp/`
- `tests/native/` เก็บ[คู่มือเลือกชุดทดสอบ](tests/native/README.md) ซอร์สทดสอบ [ดัชนีกรณีทดสอบ](tests/native/cases.csv) และข้อมูลอ้างอิง
- `docs/knowledge/` เก็บ [คู่มือเกม](docs/knowledge/README.md) ทั้งกลไกสนาม รูปแบบไฟล์ และผลเทียบกับ DOS

## ตรวจงาน

ตรวจลิงก์และสารบัญด้วย `python3 scripts/verify_re_knowledge_docs.py` ดู[หมวดและขอบเขตการทดสอบ](tests/native/README.md) หรือใช้คำสั่งต่อไปนี้ได้ก่อนบิลด์เกม

```sh
python3 scripts/run_native_tests.py --list
python3 scripts/run_native_tests.py --category unit
```

หลังบิลด์เกมแล้ว ใช้ `--fast` เพื่อตรวจดัชนีและรัน Unit กับ Integration ส่วน E2E ที่เปิดเกมจริงเลือกด้วย `--category e2e` หรือระบุชื่อชุดด้วย `--suite` การทดสอบเต็มชุดต้องใช้ Python ที่มี Pillow และ NumPy รวมถึง binutils และแพ็กเกจพัฒนา zlib

```sh
python3 scripts/run_native_tests.py --fast
out=$(mktemp -d build/verify.XXXXXX)
WRF_HEADLESS=1 WRF_AUDIO_DEVICE=null python3 scripts/verify_native_routes.py build/native-game "$out/routes"
```

คำสั่งแรกตรวจดัชนีและกลไกเกม คำสั่งที่สองทดสอบเส้นทาง Scotland บนสำเนาชุดเล่น เก็บผลใน `$out/routes/report.json` และภาพ 320×200 ในโฟลเดอร์เดียวกัน เมื่อตรวจส่วน High Scores ให้เพิ่ม `--with-hiscore` ท้ายคำสั่งตรวจเส้นทาง ดู [วิธีอ่านผลและตรวจบิลด์แยก](docs/knowledge/architecture/native-runtime.md#verification)
