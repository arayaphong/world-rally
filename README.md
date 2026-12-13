# World Rally Fever

วาง `World_Rally_Fever_-_Born_on_the_Road_1996.zip` ไว้ใน `game/` ทั้งสองทางใช้ ZIP เกมต้นทางชุดเดียวกันและเตรียมไฟล์สำหรับเล่นไว้คนละโฟลเดอร์

## เล่นผ่าน DOSBox

```sh
./game/dosbox/run.sh
```

ครั้งแรกสคริปต์แตกโปรแกรม DOS และอิมเมจแผ่นลง `game/dosbox/WorldRal/` แล้วเปิดเกมด้วย DOSBox Staging ใน `game/runtime/` หรือพาธที่ตั้งผ่าน `DOSBOX_BIN` ครั้งต่อไปใช้ไฟล์ที่แตกและเซฟที่อยู่ในชุด DOSBox เดิม

## เล่นชุด native

ติดตั้ง C11, C++17, Python 3.11 ขึ้นไป และแพ็กเกจพัฒนาของ X11 กับ ALSA แล้วรันคำสั่งเดียวจากรากโปรเจกต์

```sh
./scripts/run_native.py
```

สคริปต์สกัดทรัพยากรที่ตัวบิลด์ต้องใช้จาก ZIP ลงโฟลเดอร์ชั่วคราว บิลด์ลง `build/native-game/` แล้วเปิด `rally` หากจะเปิดชุดที่บิลด์ไว้แล้ว ให้เรียก `./build/native-game/rally` โดยตรง

กด Enter ข้าม BIGI แล้วเลือก START → Rookie → นักขับ → ชื่อสามตัว กด Enter สามครั้งในหน้าชื่อเพื่อใช้ AAA ใน Scotland ใช้ ↑ เร่ง ←/→ เลี้ยว และ ↓ เบรก กด Esc เพื่อพัก กด ↑ เลือก QUIT แล้ว Enter เพื่อกลับหน้า START เลือก QUIT อีกครั้งเพื่อปิดเกม ชุดนี้ย้ายทั้งโฟลเดอร์ไปเล่นที่อื่นได้ [บันทึกการทดสอบชุดเนทีฟ](IMPLEMENTATION_LOG/2026-12-13-native-scotland-route.md)

ใช้ `./build/native-game/rally --module INSTALL_ROOT MODULE_NAME` เมื่อต้องการตรวจการโหลดโมดูล `.so` โดยตรง ตัวรันและโมดูลใช้ ABI รุ่น 2 ให้บิลด์ทั้งชุดด้วยคำสั่งข้างต้นเมื่ออัปเดตจากรุ่น 1 ไฟล์จุดตรวจ Scotland ขนาด 219 ไบต์เดิมยังเปิดได้ผ่าน `--scotland STATE_FILE`

ซอร์ส native อยู่ใน [`src/native/`](src/native/) โดยมี ABI ใน `abi/` ตัวรันใน `host/` และโค้ดฉากใน `scenes/` ซอร์ส emulator อยู่ใน [`src/runner/`](src/runner/) ส่วนซอร์สที่ใช้ร่วมกันอยู่ใน [`src/shared/`](src/shared/) [ผังซอร์สและตัวตรวจบิลด์](IMPLEMENTATION_LOG/NATIVE_SOURCE_LAYOUT_PLAN.md)

## โฟลเดอร์ใน checkout

- `game/` เก็บ ZIP ต้นทาง ชุดเกม DOSBox และเซฟฝั่ง DOSBox
- `build/` เก็บผลบิลด์ ชุดที่ใช้เล่น native อยู่ใน `build/native-game/`
- `src/` เก็บซอร์ส native ตัวรันสำหรับทดสอบเทียบ และโค้ดที่ใช้ร่วมกัน
- `scripts/` เก็บคำสั่งเตรียม บิลด์ เปิด และทดสอบชุด native
- `tools/` เก็บเครื่องมือเตรียมข้อมูลและทดสอบเทียบ งานถอดโค้ดอยู่ใน `tools/decomp/`
- `IMPLEMENTATION_LOG/` เก็บบันทึกและหลักฐานการทดสอบ [คู่มือโครงสร้างเกม](IMPLEMENTATION_LOG/docs/README.md)
