# เฟส 2 ข้อ 2.1 · โหลดโมดูลฉาก ELF ผ่าน C ABI

13 ธันวาคม 2026 · Linux x86-64 · หลังพักงานเพิ่ม FPS ตัวรันเริ่มฉาก native ผ่าน `rally --module INSTALL_ROOT MODULE_NAME` ที่จุดนี้ runner เปิด `INSTALL_ROOT/modules/MODULE_NAME.so` ในโปรเซสเดิม ทดสอบได้โดยย้ายทั้งไดเรกทอรีติดตั้ง มีตัวอย่าง `probe.so` ที่เขียนด้วย C11 และตัวรัน C++17

## อินเทอร์เฟซและอายุของข้อมูล

- โมดูลส่ง descriptor รุ่น 1 จาก `wrf_get_scene()` ซึ่งเป็นสัญลักษณ์ C ตัวรันเทียบ `abi_version`, ขนาดโครงสร้าง และตำแหน่ง callback ทั้งสามก่อนเรียกโมดูล ใช้ `dlopen(RTLD_NOW | RTLD_LOCAL)` และทำ `dlclose` เมื่อจบฉาก [สัญญา ABI](../src/native/abi/module_abi.h) · [ตัวโหลด](../src/native/host/module_loader.cpp)
- Runner สร้างสถานะ 219 ไบต์ที่เริ่มเป็นศูนย์ เก็บไว้ตลอดเซสชัน รูปแบบขนาดนี้อ้างอิงบล็อกสถานะร่วมของ RALLY ฉากแรกเริ่มที่ ID 0 โดยเรียก `enter` แล้ว `update` ซึ่งคืนผลให้เดินฉากต่อ โหลดใหม่ที่ ID ถัดไป หรือจบเซสชัน หลังเข้าได้สำเร็จจะเรียก `leave` หนึ่งครั้ง รวมทั้งเมื่อการอัปเดตล้มเหลวหรือผู้ใช้ปิดหน้าต่าง โมดูลคืนข้อมูลผ่านบล็อกของ runner และหยุดใช้ pointer เมื่อออกจากฉาก [สถานะของเกม](../tools/decomp/src/dos/rally_runtime.h) · [ตัวอย่างโมดูล](../src/native/tests/probe.c)
- บริการของ runner อ่านทรัพยากรตามพาธสัมพัทธ์และ byte offset คืนจำนวนที่อ่านจริง ส่ง 64,000 ดัชนีสีและพาเลต RGB8 256 สีไปยัง X11 อ่านคีย์เป็น Set 1 ทีละไบต์ และส่ง PCM โมโน U8 ไป ALSA ที่อัตราที่โมดูลกำหนด การเรียกบริการยืมบัฟเฟอร์จน callback คืนค่า เปิดหน้าต่างเมื่อส่งเฟรมแรก และเปิดอุปกรณ์เสียงเมื่อมีตัวอย่างเสียง [บริการโฮสต์](../src/native/host/module_services.cpp)

## สร้างและตรวจจาก checkout

ใช้ GCC/G++ หรือเครื่องมือเทียบเท่า บน Linux ที่มี libdl, libx86emu, X11 และ ALSA development libraries ตัวตรวจใช้ Python 3 ชุดทดสอบวาดภาพต้องใช้ X11 หรือ XWayland ที่มี window manager กับ `xprop` รันจากรากของ checkout

```bash
mkdir -p build
out=$(mktemp -d "$PWD/build/native-abi.XXXXXX")
bash scripts/build_native_runtime.sh "$out/install"
"$out/install/rally" --module "$out/install" probe
python3 -B scripts/verify_native_module.py "$out/install" --output "$out/loader.json"
e=IMPLEMENTATION_LOG/evidence/2026-12-13-native-scene-abi
python3 -B "$e/verify_io.py" "$out/install/rally" "$out/io"
```

ตัวอย่างติดตั้งประกอบด้วย runner, `modules/probe.so` และ `resources/probe.txt` สคริปต์ตรวจความผิดพลาดคอมไพล์โมดูล C เพิ่มในไดเรกทอรีชั่วคราว ตัวตรวจภาพสร้างโมดูล `io.so` เพื่ออ่านผลจาก X11 และเปิด ALSA file PCM ชั่วคราวเทียบตัวอย่างเสียงทีละไบต์ [บิลด์ชุดติดตั้ง](../scripts/build_native_runtime.sh) · [ตรวจตัวโหลด](../scripts/verify_native_module.py) · [ตรวจบริการ](evidence/2026-12-13-native-scene-abi/verify_io.py) · [ฉากทดสอบบริการ](evidence/2026-12-13-native-scene-abi/io_scene.c)

## ผลตรวจรับ

| กรณี | ผล |
| --- | --- |
| โหลดฉาก 0 แล้วโหลดใหม่เป็นฉาก 1 | ฉาก 0 อ่านทรัพยากรเริ่มที่ offset 1 เขียนสถานะไบต์แรกและไบต์สุดท้าย แล้วเรียก leave ฉาก 1 พบข้อมูลทั้งสองแห่งและตัวนับ static ภายในโมดูลกลับไปค่าเริ่มต้น |
| ไฟล์หาย รุ่น ABI ผิด หรือไม่มีสัญลักษณ์ | คืนรหัสล้มเหลวและแจ้งพาธโมดูลพร้อมสาเหตุ |
| enter อ่านไฟล์ไม่ได้ หรือ update คืน 37 | รายงานจุดที่ล้มเหลว กรณี update เรียก leave ก่อนจบ ตรวจผ่านทั้ง 6 กรณี [ผลทดสอบตัวโหลด](evidence/2026-12-13-native-scene-abi/loader.json) |
| ภาพ ปุ่ม และเสียง | เทียบ RGB จาก X11 ครบ 64,000 พิกเซลกับเฟรมที่ส่ง ทดสอบทุกค่าพาเลต 0–255 รับ Down และ Esc ทั้งกดและปล่อย ลำดับ `e0 50 e0 d0 01 81` ตรงกัน ไบต์ PCM ที่ส่งผ่าน ALSA ตรงต้นทางทั้ง 2,048 ไบต์ที่ 22,222 Hz [ผลทดสอบบริการ](evidence/2026-12-13-native-scene-abi/io.json) |
| ปิดหน้าต่าง | ส่ง WM_DELETE_WINDOW ระหว่างที่โมดูลรออินพุต ตัวรันเรียก leave แล้วออกสำเร็จ [trace](evidence/2026-12-13-native-scene-abi/wm-close.log) |

จุดจับภาพเป็นตารางสีของฉากตรวจ ABI ใน drawable 320×200 ก่อนส่งคีย์ ช่วงทดสอบแรกที่รีบจับภาพก่อน window manager แมปหน้าต่างได้ X11 BadMatch ตัวตรวจในข้อ 2.1 รอ WM_STATE เป็น Normal และรอพิกเซลของโมดูลก่อนจับภาพ ข้อ 2.2 เพิ่มการตรวจว่า XGetImage อ่าน drawable ได้แล้ว [ผลตรวจซ้ำ](2026-12-13-native-opening.md) [ภาพจากหน้าต่าง](evidence/2026-12-13-native-scene-abi/native-frame.png)

ทดสอบทั้งบิลด์ที่จะส่งขึ้น modern-os-port และบิลด์ใน workspace ที่ส่งเฟรมผ่านเธรดหน้าต่าง ทั้งคู่ผ่านการเทียบพิกเซลและ PCM [แฮชบิลด์](evidence/2026-12-13-native-scene-abi/builds.json) · [diff จุดเชื่อมกับ runner เดิม](evidence/2026-12-13-native-scene-abi/loader-integration.patch.gz)
