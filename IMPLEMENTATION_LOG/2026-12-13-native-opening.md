# เฟส 2 ข้อ 2.2 · เปิดภาพ START จาก launcher และโมดูล C

ใช้ชุดติดตั้ง Linux ที่ประกอบด้วย launcher, `rally`, `modules/opening.so` และ `wrf/START/BG_LOGO.RAW` เริ่มจาก launcher ซึ่งหาตำแหน่งไฟล์ของตัวเอง แล้วส่งไดเรกทอรีติดตั้งให้ตัวจัดการฉากของ runner โหลดโมดูลผ่าน C ABI 1 ในโปรเซสเดิม [ตัวโหลด](../src/native/host/module_loader.cpp) · [สัญญาระหว่าง runner กับโมดูล](2026-12-13-native-scene-abi.md)

ฉากแรกใช้ภาพพื้นหลังเมนู START โดยตรง ไฟล์ต้นทางมี SHA-256 `ffe180b6f66267c674d4a48bf73dbe3cef68e24b2089ab06ea7b1c025fee8cf6` ขนาด 64,800 ไบต์ ส่วนหัวมีขนาด 32 ไบต์ ตามด้วยพาเลต 256 สีแบบ RGB และดัชนีสี 320×200 แปลงพาเลตให้ได้สีเดียวกับ VGA DAC ที่ความสว่างเต็มก่อนส่งให้บริการ X11 ของ runner ภาพนี้เป็นจุดตรวจก่อนวาดข้อความและแถบเลือกของเมนู การเพิ่มเมนูโต้ตอบและ High Scores อยู่ในข้อ 2.3 [ซอร์สฉาก](../src/native/scenes/opening/opening.c) · [ตัวอ่าน RAW](../src/shared/indexed_media.c) · [ข้อมูลที่ LE2C ยังอ่านจาก EXE](evidence/2026-12-13-native-opening/exe-data.md)

## ทำซ้ำ

ใช้ Linux x86-64, C11/C++17, libx86emu, X11 และ ALSA development libraries รันต่อไปนี้จาก checkout บน X11 หรือ XWayland ที่มี window manager และ `xprop` โดยตั้ง `game` เป็นไดเรกทอรีทรัพยากรที่มี `wrf/START/BG_LOGO.RAW` สามารถใช้ชุดเกมจากข้อ 1.1 หรือจาก ZIP ที่เตรียมแล้ว

```sh
mkdir -p build
out=$(mktemp -d "$PWD/build/native-opening.XXXXXX")
game="$PWD/build/detach-hiscore-13/final-candidate"
bash scripts/build_native_game.sh "$game" "$out/install"
python3 -B scripts/verify_native_opening.py "$game" "$out/install" "$out/check"
"$out/install/rally"
```

เมื่อเล่นจะเห็นโลโก้ World Rally Fever อยู่จนกด Esc หรือปิดหน้าต่าง ตัวตรวจย้ายชุดเกมไปยังพาธใหม่ที่มีช่องว่างและเรียก launcher จาก working directory อื่น เก็บภาพจาก drawable ของเกมจริงและเทียบทั้ง 64,000 พิกเซล [ตัวสร้างชุดติดตั้ง](../scripts/build_native_game.sh) · [สคริปต์ตรวจรับ](../scripts/verify_native_opening.py)

## ผลตรวจรับ

| หลักฐาน | ผล |
| --- | --- |
| เปิดหลังย้ายโฟลเดอร์ | ทั้งสองรอบตรวจ `/proc/<pid>/exe` และ mappings แล้วพบ runner และ opening.so ในตำแหน่งใหม่ Trace ของบริการอ่าน RAW จากตำแหน่งนั้นครบ 64,800 ไบต์ และอ่านที่ปลายไฟล์ได้ศูนย์ ชุดติดตั้งมี 4 ไฟล์ [manifest และผลบิลด์ส่งมอบ](evidence/2026-12-13-native-opening/release.json) |
| สีของภาพ | เปรียบเทียบทุกช่องสีของ 64,000 พิกเซลจาก X11 กับผลถอด RAW อิสระ RGB24 SHA-256 `3d4ea3b3c981715e22f12d15c0e62a8118b8dd3188d7de49649ee1abaf78cc68` ผ่านทั้งบิลด์ส่งมอบและ frontend แบบเธรดใน workspace [ผลของ workspace](evidence/2026-12-13-native-opening/working.json) |
| ออกจากฉาก | กด Esc และส่ง WM_DELETE_WINDOW ในคนละรอบ ทั้งคู่เรียก leave และจบด้วยรหัส 0 [trace Esc](evidence/2026-12-13-native-opening/escape.log) · [trace ปิดหน้าต่าง](evidence/2026-12-13-native-opening/window-close.log) |
| ข้อมูลผิด | ถ้าไฟล์หาย สั้นหรือยาวเกิน 1 ไบต์ หรือ signature ผิด ตัวรันหยุดพร้อมระบุชื่อ BG_LOGO.RAW [ผลทดสอบ](evidence/2026-12-13-native-opening/invalid-raw.json) |

ภาพเก็บหลัง launcher ที่ย้ายที่ตั้งเปิดหน้าต่าง และก่อนส่ง Esc พิกเซลด้านล่างเป็นพื้นหลังสำหรับวาดตัวเลือกเมนูในขั้นถัดไป [ภาพจริงขนาด 320×200](evidence/2026-12-13-native-opening/opening.png)

ระหว่างทดสอบซ้ำ X11 เคยตอบ BadMatch ขณะขอภาพทันทีหลังเห็น window ID แม้ WM_STATE เป็น Normal ตัวตรวจจึงรอให้ XGetImage อ่าน drawable ได้จริงและลองใหม่เมื่อยังแมปไม่เสร็จ ทดสอบรุ่นส่งมอบ 5 รอบและรุ่น workspace 5 รอบ รอบละ 2 การเปิด รวม 20 การเปิด [ผลตรวจซ้ำ](evidence/2026-12-13-native-opening/repeated-x11.json)
