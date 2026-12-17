# Scotland HUD / Shield Flash (`T20`) and AI Rare Items / 256-Slot Pool (`T23`)

- **วันที่**: 2026-12-17
- **สาขา**: `gameplay` (ต่อยอดจากคอมมิต `140f9691`)
- **เป้าหมาย**: ปิด 2 รายการสุดท้ายที่ไม่ใช่ `DEFERRED` (`T20` และ `T23`) ให้เหลือ `PARTIAL = 0`, `MISSING = 0`, `UNTESTED = 0` พร้อมผูกชุดทดสอบเข้า [run_native_tests.py](file:///home/arme/Projects/world-rally/scripts/run_native_tests.py)

## สิ่งที่แก้ไขและเพิ่ม

1. **ตัวรถกะพริบขาวระหว่างมีโล่ (`T20`)**
   - [`src/scenes/road/road_render.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.cpp#L236-L268): เพิ่มพารามิเตอร์ `bool shield_flash = false` ใน `sprite(...)` เพื่อระบายพิกเซลที่ไม่โปร่งใสด้วยดัชนีสี `127` (ขาว) ตามกติกา DOSBox (`2026-12-16-road-hud-events.md`)
   - [`src/scenes/road/road_render.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.cpp#L378-L382): ใน `vehicles(...)` คำนวณ `shield_flash = car.protection_ticks > 0 && ((sim.ticks & 1) == 0)` ส่งให้ทั้งตัวรถ (`body`) และคนขับ (`driver`)

2. **ชุดทดสอบอัตโนมัติ `verify_road_hud_ai_rare.cpp`** ([`verify_road_hud_ai_rare.cpp`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-17-road-hud-ai-rare/verify_road_hud_ai_rare.cpp))
   - **Part A (`T23`)**:
     - `single4`, `busy4`, `retry4`, `owner4`: ไอเท็ม 4 (Quake `quake_ticks = 120`), คงของเมื่อลอย/ไม่ว่าง และยิงซ้ำหลังหมดเวลา
     - `busy7`: ล้างช่องถือโดยไม่กระทบ Quake/บัฟเดิม
     - `cd1`, `cd48`, `cd0`: คูลดาวน์บวกกันการยิงและคง `item_selector`; `cd0` ยิง `3` และซ้อน `5` (`+700` `protection_ticks`)
     - คิว AI ธรรมชาติ (`ai_event_timer = 35` → `dispatch_weapon` → ล้าง `item_selector`)
     - ครบทั้ง **26 เคสความจุตาราง 256 ช่อง**: `{252,253,254} × {0,1,3}`, `254 × {2,4,5,7}` (`cooldown=0`), `254 × {2,4,5,6,7}` (`cooldown=1`), `{247..254} × 6` (`launch_burst` เพิ่ม `7,7,7,6,5,4,3,2` ชิ้น)
   - **Part B (`T20`)**:
     - ไฟออกตัว 4 ระยะ (`209 -> 139 -> 69 -> 0`) เปลี่ยนภาพตรงช่วง
     - ไอคอน HUD (`8 -> 9+sel -> 8`) + บูสต์เพิ่มความเร็ว (`hud-boost.png`)
     - โล่กะพริบขาวสลับปกติ (`hud-shield-white.png` มีสี `127` จำนวน `5,500` จุด เทียบกับ `hud-shield-normal.png` ที่ `0` จุด)
     - การจำกัดเลขรอบ `4/4` และแบนเนอร์จบแข่ง `YOU WIN!` / `YOU LOSE!`
   - ผูกเป็น `road_hud_ai_rare_headless` ใน [run_native_tests.py](file:///home/arme/Projects/world-rally/scripts/run_native_tests.py) (รันทั้ง `--fast` และชุดเต็ม)

## SHA-256 และผลทดสอบ

- `build/native-game/modules/road.so`: `b9949841aa56531ba3e20c56ba03bf8c7a1f38f6782fa7b8526f837ae88fb68f`
- `python3 -B scripts/run_native_tests.py --skip-gameplay` (รันเงียบใน sandbox หลังแก้ `road_render.cpp` ล่าสุด): **PASS 10/10**

## ภาพจุดตรวจ (320×200)

| โล่กะพริบขาว (เฟรมคู่ `127`) | โล่เฟรมปกติ (เฟรมคี่) | บูสต์บน HUD (`T20`) |
| --- | --- | --- |
| ![Shield White](evidence/2026-12-17-road-hud-ai-rare/hud-shield-white.png) | ![Shield Normal](evidence/2026-12-17-road-hud-ai-rare/hud-shield-normal.png) | ![HUD Boost](evidence/2026-12-17-road-hud-ai-rare/hud-boost.png) |
