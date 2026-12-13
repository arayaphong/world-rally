# แยกชุด native ออกจากซอร์สจำลอง DOS

13 ธันวาคม 2026 · `detach-dos` · Linux x86-64 · XWayland

ตัวรัน native ใช้ซอร์สเครื่องมือ Linux ของตัวเอง รวมกับโมดูลฉากและตัวอ่านทรัพยากรแบบพกพา จุดเริ่มเดิมคือ `3683a52c` ซึ่งตัวเกมเปิดได้โดยไม่ต้องมี EXE แต่บิลด์ตัวรันยังรวมฟังก์ชันรับหน่วยความจำ VGA จาก frontend ที่ใช้ร่วมกับตัวรัน DOS และตัวคำนวณความเร็วของ native ยัง include โค้ดที่ประกาศตำแหน่งฟิลด์ของ LE [สคริปต์บิลด์โฮสต์](../scripts/build_native_host.sh) · [สคริปต์บิลด์โมดูล](../scripts/build_native_game.sh)

## การแก้

- แยก `NativeFrontend` ให้เธรดหน้าต่าง X11 รับเฟรมสมบูรณ์ 320×200 และพาเลต RGB 256 สีโดยตรง คิวภาพเก็บเฟรมล่าสุดได้หนึ่งเฟรมและเทียบดัชนีสีกับพาเลตก่อนส่งขึ้นหน้าต่าง เธรดหน้าต่างตื่นด้วยเหตุการณ์ X11 หรือ Linux eventfd และวางภาพด้วย `XPutImage` ใช้หน้าต่าง XWayland เดิมสำหรับตรวจภาพ การรับคีย์ใน frontend ใช้ชื่อปุ่มและสถานะกด/ปล่อย ตัวปรับที่บริการโมดูลคงเลขปุ่ม Set 1 ให้ ABI v1 และ `SETUP.CFG` เดิม [ตัวแสดงภาพ](../src/native/host/native_frontend.cpp) · [บริการโมดูล](../src/native/host/module_services.cpp)
- ย้ายตัวอ่าน RAW/PAR ซึ่งใช้ C และอ่านเลขจากไบต์ตามลำดับในไฟล์ไปที่ `src/shared/` โมดูลคอมไพล์ตัวอ่านเข้ากับ ELF โดยตรง ตัวอ่านทำงานกับไบต์ภาพ พาเลต และช่วงโปร่งใส [ซอร์สตัวอ่าน](../src/shared/indexed_media.c)
- `road_physics.c` รับค่าความเร็ว อัตราเร่ง เพดาน และสถานะปุ่มจากฉาก native โดยตรง ลูปฉากจัดการนับถอยหลังก่อนเรียกตัวคำนวณ และส่งขั้นเวลาเดียวต่อรอบ ตัวคำนวณจึงใช้เฉพาะแขนงที่ native เคยใช้ ผลเลขจำนวนเต็มและบิตปุ่มคงเดิม [ซอร์สการคำนวณ](../src/native/scenes/road/road_physics.c)

ชุด native ยังอ่านไฟล์เดิม รวมถึงบล็อกส่งสถานะ 219 ไบต์สำหรับ ABI v1 และเส้นทางเปิด Scotland จากไฟล์จุดตรวจ ข้อมูลเหล่านี้อยู่ในหน่วยความจำของโปรแกรม Linux โดยตรง การจำลอง CPU, interrupt และอุปกรณ์ DOS อยู่ฝั่งตัวรันเกมเดิม

## ตรวจซ้ำ

ใช้ชุดทรัพยากรที่เตรียมแล้วและตัวบิลด์ C11/C++17 ของ Linux สคริปต์ตรวจสร้างต้นไม้ซอร์สแยกที่มีเฉพาะไฟล์ host, โมดูล, ตัวอ่านภาพ และสคริปต์แพ็กของ native อินพุตทรัพยากรมีเฉพาะ `wrf/` และ `WorldRal/` จากชุดที่บิลด์แล้ว สคริปต์ยืนยันว่าไม่มี EXE, COM หรือหัว MZ ตรวจ SHA-256 ของ ELF ที่ได้เทียบกับชุดใช้งาน และใช้ readelf กับ nm ตรวจว่าทั้งตัวรันและ .so สี่ตัวไม่มีไลบรารีหรือสัญลักษณ์ตัวจำลองที่ตรวจหา การเทียบวิธีคำนวณความเร็วและปุ่มทำเพิ่มได้โดยระบุชุด native รุ่นก่อนแยกตัวคำนวณ [ตัวตรวจและคำสั่งสร้าง](evidence/2026-12-13-native-dos-boundary/check_native_boundary.py) · [แฮชและผลการเทียบ](evidence/2026-12-13-native-dos-boundary/build-check.json)

```sh
game=build/native-game
probe=IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary
bash scripts/build_native_game.sh build/detach-hiscore-13/final-candidate "$game"
python3 "$probe/check_native_boundary.py" "$game"
python3 scripts/verify_native_routes.py "$game" build/native-dos-boundary/final-route
python3 scripts/verify_native_opening.py "$game" "$game" build/native-dos-boundary/opening
```

รอบแรกของการบิลด์จากต้นไม้แยกหยุดที่ `road_physics.c` ยัง include `tools/decomp/src/dos/road_speed.c` และ `road_keyboard.c` ตรง ๆ จึงนำการคำนวณที่ฉาก native ใช้มาให้รับค่าโดยตรงก่อนตรวจซ้ำ การตรวจภาพใช้หน้าต่าง XWayland และเส้นทางเต็มใช้ ALSA พร้อม Python ที่มี Pillow และ NumPy

บิลด์จากซอร์ส native ที่แยกออกมาสร้าง ELF ตรงกับชุดติดตั้งครบทั้งห้าไฟล์ โดยใช้ไฟล์ข้อมูลเกม 96 ไฟล์ การเทียบความเร็วกับโมดูลรุ่นก่อนแยกผ่าน 12,048 กรณี และการอ่านปุ่มตรงครบ 64 ชุด ผ่าน High Scores → Esc, เปิด Scotland โดยตรง และเปิดจากเมนูจนขับแล้ว Quit ผลตรวจฉากเปิดตรง 64,000 พิกเซลทั้งทางกด Esc และทางปิดหน้าต่าง [ผลเล่นและปิดหน้าต่าง](evidence/2026-12-13-native-dos-boundary/route.json)

![Scotland ขณะขับจากชุด native ที่แยกซอร์สแล้ว](evidence/2026-12-13-native-dos-boundary/driving.png)

เมื่อรันตัวตรวจจังหวะภาพอีกครั้ง เฟรมขณะพักที่ไม่มีอินพุตยังเป็นศูนย์ ช่วงเร่ง 1.5 วินาทีแถบเวลาในหน้าต่างเปลี่ยน 105 ครั้ง มัธยฐานระหว่างการเปลี่ยน 14.09 ms และค่ามัธยฐานจากกดเลื่อนตัวเลือกจนเห็นพิกเซลเปลี่ยน 12.84 ms [ผลตรวจจังหวะภาพ](evidence/2026-12-13-native-dos-boundary/cadence.json)

เส้นทางเตรียมเกมจาก ZIP เดิมยังขาด `SIN512.BIN`, `TYRES.256`, `TYRES.OFF`, `ENGINES.256` และ `ENGINES.OFF` ที่เพิ่มไว้ในการแก้ภาพ Scotland จึงเพิ่มชื่อไฟล์ทั้งห้าลงในรายการตัวสกัด ลองสกัดจาก ZIP ลงโฟลเดอร์ว่างแล้วบิลด์ได้ มี SHA-256 ของไฟล์ทั้งห้าในผลตรวจ [ตัวเตรียมข้อมูลจาก ZIP](../scripts/prepare_native_resources.py) · [ผลบิลด์จาก ZIP](evidence/2026-12-13-native-dos-boundary/route.json)

ชื่อไบนารีของชุด native เปลี่ยนเป็น `rally` และเปิดจาก executable โดยตรง [ผลการเปลี่ยนชื่อ](2026-12-13-rally-name.md)
