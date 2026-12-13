# ข้อ 4 สถานะและเหตุการณ์ปุ่มของ native ABI รุ่น 2

13 ธันวาคม 2026 · `detach-dos` · Linux x86-64 · XWayland

ตัวรันเป็นเจ้าของ `wrf_state_v2` ตลอดการเล่น ฉากอ่านและเขียนฟิลด์สนาม เครดิต จำนวนรอบ ชื่อนักขับ และกริดรถแปดคันโดยตรง โมดูลเลือกสนามตั้งข้อมูล Scotland รอบคัดเลือกที่ 4 รอบและ 1 เครดิต ส่วน ROAD ใช้กริดและล้างสถานะพร้อมแข่งเมื่อเริ่มสนาม การกลับเมนูส่งคำสั่งเปลี่ยนฉากและแฟล็กเฟดที่ระบุความหมายโดยตรง [C ABI](../src/native/abi/module_abi.h) · [การเลือกสนามและนักขับ](../src/native/scenes/selection/selection.c) · [Scotland](../src/native/scenes/road/road.cpp)

`poll_key` คืนเหตุการณ์หนึ่งรายการพร้อมชื่อปุ่มและสถานะกดหรือปล่อย โดยใช้ `WRF_KEY_NONE` เมื่อคิวว่าง XWayland ส่งการปล่อยปุ่มที่ค้างเมื่อหน้าต่างเสียโฟกัส โมดูลเมนู เลือกสนาม และแข่งใช้ปุ่มชุดเดียวกัน SETUP แปลงปุ่มตอนบันทึก `SETUP.CFG` เดิม และ ROAD แปลงกลับตอนอ่านไฟล์นั้น ค่าผูกปุ่มเดิมที่ native รับไม่ได้ยังไม่สั่งให้รถทำงาน [ตัวรับปุ่ม](../src/native/host/native_frontend.cpp) · [ตัวแปลงการตั้งปุ่ม](../src/native/compat/setup_keys.h)

`--scotland STATE_FILE` ยังเปิดจุดตรวจเดิมได้ ตัวอ่านคำสั่งแปลงไฟล์ 219 ไบต์เป็นกริดรถ ชื่อ สนาม เครดิต และจำนวนรอบก่อนเรียกโมดูล ตรวจขนาด ตัวระบุสนาม และสถานะพร้อมแข่งตามรูปแบบเก่า ROAD ตรวจว่าหมายเลขรถไม่ซ้ำและมีรถผู้เล่นหนึ่งคัน ตัวโหลดปฏิเสธ `.so` ABI รุ่น 1 ก่อนเรียก callback ต้องบิลด์ตัวรันและโมดูลเดิมใหม่พร้อมกัน [ตัวอ่านจุดตรวจ](../src/native/compat/scotland_checkpoint.h) · [ตัวโหลด](../src/native/host/module_loader.cpp)

## สร้างและตรวจซ้ำ

ใช้ชุดข้อมูลเกมจากชุด native ที่เปิดได้ เครื่องมือ C11/C++17, Python 3 พร้อม Pillow และ NumPy, ALSA และ XWayland หรือ X11 สคริปต์บิลด์ต้องรับพาธทรัพยากรและพาธชุดติดตั้งคนละตำแหน่ง

```sh
out=$(mktemp -d)
game=build/native-game
evidence=IMPLEMENTATION_LOG/evidence/2026-12-13-native-abi-v2
bash scripts/build_native_game.sh "$game" "$out/game"
bash scripts/build_native_runtime.sh "$out/probe"
python3 -B scripts/verify_native_module.py "$out/probe" --output "$out/loader.json"
python3 -B scripts/verify_native_opening.py "$out/game" "$out/game" "$out/opening"
python3 -B scripts/verify_native_routes.py "$out/game" "$out/routes"
python3 -B scripts/verify_front_scores.py "$out/game"
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-scene-abi/verify_io.py "$out/game/rally" "$out/io"
python3 -B "$evidence/verify_setup_binding.py" "$out/game" "$out/rebinding"
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py "$out/game"
```

ตัวตรวจขอบเขต native รับ `--reference` เพิ่มเพื่อเทียบกับชุดติดตั้ง ABI รุ่น 1 เช่นบิลด์จาก `c4058e0c` การวัดจังหวะภาพเดิมใน `2026-12-13-native-render-cadence` ใช้โฮสต์ทดสอบ ABI รุ่น 1 และรันกับซอร์สยุคนั้นได้

## ผล

- ตัวโหลดผ่าน 6 กรณีและทดสอบปฏิเสธ `opening.so` รุ่น 1 จริง ชุดซอร์ส native แยกบิลด์ได้และ ELF ทั้งห้าไฟล์มี SHA-256 ตรงกับชุดที่ทดสอบ
- เหตุการณ์กดและปล่อยผ่านหน้าต่างรวมกรณีเสียโฟกัส ฉากเปิดผ่านทั้ง Escape และปิดหน้าต่าง เทียบภาพ 64,000 พิกเซลต่อครั้ง
- ช่องข้อมูลที่เกมใช้ตรงกับจุดเปลี่ยนฉากอ้างอิง 13 จุดบนเส้นทาง High Scores และ 15 จุดบนเส้นทาง Scotland เปิดจากเมนู เลี้ยวได้ทั้งสองทิศทาง กด Pause → Quit กลับเมนู และปิดเกมได้ ตัวตรวจเปิดไฟล์จุดตรวจเดิมได้ทั้ง 3 และ 4 รอบ และปฏิเสธไฟล์ผิด 6 กรณี
- เปลี่ยนคันเร่งเป็น Space ผ่าน SETUP แล้วตรวจการเขียนไบต์ตำแหน่ง 13 ของไฟล์ 68 ไบต์ เปิดเกมใหม่แล้ว Space เร่งและปล่อยคันเร่งได้ ตรวจผลการแปลปุ่มเทียบรุ่น 1 ผ่าน 96 ชุด และคำนวณความเร็วตรงกัน 12,048 กรณี

[ผลตรวจพร้อมแฮช](evidence/2026-12-13-native-abi-v2/report.json) · [เฟรมขณะขับจาก XWayland ขนาด 320×200](evidence/2026-12-13-native-abi-v2/driving.png)
