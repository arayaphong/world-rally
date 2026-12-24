# คู่มือ World Rally Fever

<a id="overview"></a>

ถ้าต้องการแก้เกมที่เล่นด้วย `./run_native.py` ให้เริ่มที่ [ตัวรัน native](architecture/native-runtime.md) แล้วตามชื่อฉากไปยัง `src/scenes/` คู่มือนี้อธิบายที่มาของกติกา รูปแบบข้อมูล และวิธีเทียบผลกับเกม DOS ส่วนพฤติกรรมปัจจุบันให้ยึดซอร์สและชุดทดสอบ

## เลือกบทตามงาน

| เรื่องที่ต้องการตรวจ | เริ่มอ่าน |
| --- | --- |
| ตัวรัน โมดูล และจังหวะเกม | [ABI และเวลา 70 Hz](architecture/native-runtime.md) · [วิธีตรวจบิลด์และภาพ](architecture/native-runtime.md#verification) |
| เปิดเกม เลือกนักขับ และเดโม | [ลำดับฉาก](scenes/README.md) · [ปุ่มข้ามฉาก เมนูว่าง และเครดิต](scenes/menu-and-demo.md) |
| เล่นบนเว็บและโทรศัพท์ | [ตัวรันบนเว็บ](architecture/web-runtime.md) · [แอปแอนดรอยด์](architecture/android-runtime.md) |
| การตั้งค่า คะแนน และผลถ้วย | [เซฟและการส่งผลหลังแข่ง](scenes/saves-and-results.md) |
| การแข่งและจังหวะจบสนาม | [วงจร ROAD](scenes/road/README.md) · [การจำลองรถและนับรอบ](scenes/road/simulation.md) |
| ทางโค้ง พื้นผิว สะพาน และกรอบชน | [ไฟล์สนามและระดับพื้น](scenes/road/track.md) · [การชน อาวุธ และ AI](scenes/road/combat.md) |
| แผ่นเกม ภาพ และพาเลต | [การอ่านข้อมูลและแปลงไฟล์](subsystems/resource-loading.md) · [การวาดถนนและสไปรต์](scenes/road/rendering.md) |
| เพลง เครื่องยนต์ และเอฟเฟกต์ | [แทร็กเสียงและมิกเซอร์](subsystems/sound.md) · [ข้อผิดพลาดในเดโม DOS](scenes/menu-and-demo.md#rolling-audio) |
| การถอดโค้ด DOS | [RALLY.EXE และสถานะ 219 ไบต์](architecture/game-runtime.md) · [รุ่นไฟล์และพิกัดคำสั่ง](evidence.md#versions) · [การเทียบผลกับ native](evidence.md#native) |

## แยกรุ่นก่อนเทียบข้อมูล

ทั้งสองคำสั่งเริ่มจาก `game/World_Rally_Fever_-_Born_on_the_Road_1996.zip` การเลือกไฟล์และตำแหน่งเซฟต่างกัน

- **Native** สกัดเฉพาะข้อมูลที่ใช้ สร้างโปรแกรม Linux กับโมดูลใน `build/native-game/` ใช้ PNG, Ogg Vorbis และ WAV เซฟอยู่ใต้ `data/` ของชุดที่เปิดเล่น
- **DOSBox** เปิดด้วย `./run_dosbox.sh` ใช้ `game/dosbox/WorldRal/` เป็นไดรฟ์ C และเมานต์ `WRF.cue` ที่ชี้ไปยัง `WRF.GOG` เป็นแผ่น D เก็บเซฟแยกในชุดนี้
- **DOS รุ่นแพตช์ WAV** เป็นรุ่นอ้างอิงของงานถอดโค้ด มี `WorldRal/` กับ `wrf/` บนไดรฟ์ C และเล่นเพลงจากไฟล์ ตัวอย่างที่ใช้ `run.sh`, `runtime/rally` หรือ `wrf/MUSIC/` อธิบายชุดอ้างอิงนี้ ก่อนเทียบ offset ให้ตรวจ [SHA-256 และฐานพิกัด](evidence.md#versions) โดยเฉพาะเมื่อใช้ EXE จากแผ่นขายปลีก

ตัวอย่างที่พบทั้งสามรุ่นคือ Scotland สนามแรก ใช้รหัส `LEVEL00` และเพลงแทร็ก 5 ฝั่ง native เรียกสนามนี้ด้วย `course=1` และอ่าน `assets/MUSIC/TRACK05.ogg` ส่วนผลการวัดเสียงจาก `TRACK05.WAV` อยู่ใน [หลักฐานของ DOS](evidence.md#sound)
