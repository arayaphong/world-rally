# ข้อ 3 แยกหน้าที่ของ rally ฝั่ง native และ emulator

13 ธันวาคม 2026 · `detach-dos` · Linux x86-64 · XWayland

ถอดคำสั่ง `--module` และการเรียกตัวโหลดโมดูลจาก `src/runner/main.cpp` คำสั่ง emulator ใช้ `--play`, `--step`, `--version` และการรับพาธ MZ โดยตรง `scripts/build_runner.sh` จึงคอมไพล์เฉพาะจุดเริ่มโปรแกรม emulator การโหลด MZ ตัวจำลองและตัวแสดงผลของเกมเดิม พร้อมอุปกรณ์เสียงที่ใช้ร่วมกัน และตัด `-ldl` ออกจากคำสั่งลิงก์ฝั่งนี้ ตัวโหลด ELF, บริการโมดูล, ตัวผสมเสียง native และ frontend native อยู่ในบิลด์ `scripts/build_native_host.sh` ทางเข้าตรวจโมดูลคือ `build/native-game/rally --module INSTALL_ROOT MODULE_NAME` [ทางเข้าฝั่ง emulator](../src/runner/main.cpp) · [ทางเข้าฝั่ง native](../src/native/host/native_main.cpp)

บิลด์ `prepare-world-rally.pyz` ใหม่เพื่อให้ `runtime/rally` ที่ติดตั้งตรงกับไบนารี emulator ที่สร้างจากซอร์ส ตรวจสมาชิก ZIP ครบ 23 รายการ เทียบกับชุดก่อนพบการเปลี่ยนแปลงที่ `runtime/rally` และ SHA-256 ของไฟล์นี้ใน manifest ไบนารีลดจาก 2,387,352 เป็น 2,310,600 ไบต์ ตัวเรียก `run.sh` เลือก `runtime/rally` ในชุดติดตั้งและเลือก `build/rally` ใน checkout นี้ ทั้งสองเส้นทางส่ง `--play WorldRal/RALLY.EXE` โดยใช้พาธเต็มของไฟล์

## ตรวจซ้ำจากรากโครงการ

ใช้ C++17, C11, Python 3.11 ขึ้นไปพร้อม Pillow และ NumPy, XWayland หรือ X11, ALSA และ ZIP เกมที่รองรับ ตัวอย่างนี้ใช้ชุด native ที่เปิดได้แล้ว และบิลด์ตัว emulator ใหม่ลง `build/rally` ตัวติดตั้งใช้สำเนา ZIP และ zipapp ในพื้นที่ชั่วคราว

```sh
out=$(mktemp -d)
archive=World_Rally_Fever_-_Born_on_the_Road_1996.zip
evidence=IMPLEMENTATION_LOG/evidence/2026-12-13-runner-split

bash scripts/build_runner.sh
PYTHONPATH=scripts python3 -B tools/prepare-world-rally/build_bundle.py . "$out/prepare-world-rally.pyz"
cp --reflink=auto "game/$archive" "$out/$archive"
cp "$out/prepare-world-rally.pyz" "$out/install-test.pyz"
python3 -B "$out/install-test.pyz" --output "$out/Installed World Rally"
cmp build/rally "$out/Installed World Rally/runtime/rally"

python3 -B "$evidence/check_emulator.py" "$PWD/game" build/rally "$out/checkout-result" --launcher "$PWD/run.sh"
python3 -B "$evidence/check_emulator.py" "$out/Installed World Rally" runtime/rally "$out/bundle-result"

bash scripts/build_native_runtime.sh "$out/probe"
python3 -B scripts/verify_native_module.py "$out/probe"
python3 -B scripts/verify_native_routes.py build/native-game "$out/native-routes"
```

ตัวตรวจ emulator เรียก `run.sh --version` และ `run.sh --step 1.2` ตรวจว่า `--module` คืนสถานะ 2 ทั้งแบบมีและไม่มีอาร์กิวเมนต์ ตรวจสัญลักษณ์ตัวโหลด native ด้วย `nm` และตรวจ `libx86emu.so.3` ด้วย `readelf` จากนั้นเปิด `run.sh` ตามปกติพร้อม `WRF_TRACE=1` เทียบคำสั่งและไลบรารีจาก `/proc` เทียบพื้นหลังหน้า START กับสี VGA ที่คาดไว้ และสั่งปิดหน้าต่าง [ตัวตรวจ](evidence/2026-12-13-runner-split/check_emulator.py)

ทั้ง checkout และชุดติดตั้งใหม่เปิดถึง START และปิดหน้าต่างด้วยรหัสออก 0 ไบนารี emulator ของสองชุดมี SHA-256 ตรงกัน จับเฟรมจากหน้าต่างของชุดติดตั้งใหม่ก่อนสั่งปิด [ผล emulator](evidence/2026-12-13-runner-split/emulator.json) · [เฟรมหน้า START](evidence/2026-12-13-runner-split/emulator-menu.png)

ตัวตรวจ native ผ่าน 6 กรณีของตัวโหลดและวงจรโมดูล และตัวตรวจเส้นทางเล่นผ่าน High Scores, ขับใน Scotland จนกด Quit และปิดเกม รวมถึงเปิด Scotland โดยตรง ภาพจุดตรวจขณะขับมาจาก drawable XWayland ขนาด 320×200 [ผล native](evidence/2026-12-13-runner-split/native.json) · [เฟรมขับรถ](evidence/2026-12-13-runner-split/driving.png)
