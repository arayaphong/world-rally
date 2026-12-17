# Ending Credits (`T05`), `ROLLING` Demo (`T06`), and `START` Idle Attract Cycle (`T11`)

- **วันที่**: 2026-12-17
- **สาขา**: `gameplay` (ต่อยอดจากคอมมิต `20d8dd5b`)
- **เป้าหมาย**: ปิด 3 รายการ `MISSING` สุดท้ายในตารางความครอบคลุม (`T05` `WRF_SCENE_CREDITS`, `T06` `WRF_SCENE_ROLLING`, และ `T11` `START` 700-tick idle attract cycle) พร้อมผูกเข้ากับตัวรันทดสอบอัตโนมัติแบบเงียบ ([run_native_tests.py](file:///home/arme/Projects/world-rally/scripts/run_native_tests.py))

## สิ่งที่เพิ่มและแก้ไข

1. **ABI และตัวโหลดฉาก**
   - [`src/abi/scene_ids.h`](file:///home/arme/Projects/world-rally/src/abi/scene_ids.h): เพิ่ม `WRF_SCENE_CREDITS` (`13`) และ `WRF_SCENE_ROLLING` (`14`)
   - [`src/abi/module_abi.h`](file:///home/arme/Projects/world-rally/src/abi/module_abi.h): เพิ่ม `uint8_t attract_index;` และ `uint8_t rolling_index;` ใน `wrf_state_v2`
   - [`src/host/module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp): route `WRF_SCENE_CREDITS` ไป `"front"` และ `WRF_SCENE_ROLLING` ไป `"road"`

2. **ฉาก `CREDITS` (`T05`)**
   - [`src/scenes/front/front_credits.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front_credits.c), [`src/scenes/front/front.h`](file:///home/arme/Projects/world-rally/src/scenes/front/front.h), [`src/scenes/front/front.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front.c), [`scripts/build_native_game.sh`](file:///home/arme/Projects/world-rally/scripts/build_native_game.sh):
     - โหลดพื้นหลัง `assets/START/BG_LOGO.png` และเปิดเพลง track `16`
     - **Phase 0**: เลื่อนข้อความขอบคุณและรายชื่อขึ้น 1 px ทุก 4 ticks (`Enter`/`Space` ข้ามเข้า Phase 1, `Esc`/`Right` ไม่ข้าม)
     - **Phase 1 (33 ticks)**: เฟดพาเลตสี `0..239` เป็นขาวดำ `(r+g+b)/3` โดยคงสีฟอนต์ `240..255` และไม่ให้ปุ่มระหว่างเฟดข้ามช่วงถัดไป
     - **Phase 2 (`THE END`, 700 ticks)**: แสดงป้าย `"the end"` สีเหลืองบนพื้นหลังขาวดำ (`Enter`/`Space` ข้ามเข้า Phase 3, `Esc` ไม่ข้าม)
     - **Phase 3 (64 ticks)**: เฟด `shade` `0..63` แล้วกลับ `WRF_SCENE_START` (`fade_in_menu = 1`)
   - [`src/scenes/selection/post_race.c`](file:///home/arme/Projects/world-rally/src/scenes/selection/post_race.c): เมื่อจบ `GOV_WINNER` บน Pro Cup (`cup == 3`) ส่งต่อไป `WRF_SCENE_CREDITS` แทน `WRF_SCENE_START` (ถ้วย 0..2 คงกลับ `WRF_SCENE_START`)

3. **วงจรเดโมอัตโนมัติบน `START` (`T11`)**
   - [`src/scenes/front/front.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front.c): นับ `idle_ticks` บน `WRF_SCENE_START` และรีเซ็ตเมื่อกด `Up`/`Down`; เมื่อครบ `700` ticks (รวมเฟดออก 26 ticks) จะสลับเข้า `WRF_SCENE_ROLLING` (`LEVEL02` France `3` → `LEVEL03` New York `4` → `LEVEL13` Hawaii `8`) → `WRF_SCENE_HISCORE` → `WRF_SCENE_BIGI` วนต่อเนื่อง

4. **ฉากเดโม `ROLLING` (`T06`)**
   - [`src/scenes/road/road.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road.h), [`src/scenes/road/road_ai.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ai.cpp), [`src/scenes/road/road_sim.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim.cpp), [`src/scenes/road/road_sim_physics.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim_physics.cpp), [`src/scenes/road/road_render.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.h), [`src/scenes/road/road_render.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.cpp), [`src/scenes/road/road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp):
     - รับ `WRF_SCENE_ROLLING` โดยเปิด `sim.demo_mode = true` (รถทั้ง 8 คันขับด้วย AI อัตโนมัติ) และแสดงข้อความ `"demonstration"` กลางด้านบน
     - ปุ่มใด ๆ ที่กด หรือเวลา `sim.ticks >= 3500` เริ่มเฟดออก 100 ticks (เฟดพาเลต tick 20..100) แล้วกลับ `WRF_SCENE_START` (`fade_in_menu = 1`) โดยไม่แก้ `SETUP.CFG`, `HISCORE.DAT` หรือ `race_result`

## SHA-256 ของไบนารี (`build/native-game`)

- `build/native-game/rally`: `cc6ab2f559ad0de3043f2086413b4728ed8c6a1e10c092cf4a26b72e3b6e9475`
- `build/native-game/modules/front.so`: `33286a32168e8bb1f99eb9ef2aaeafc8b449b843de1f6f70804a6202651425eb`
- `build/native-game/modules/selection.so`: `05be32f0b521665c657734427c7afc5dc1ad1f3fd4bc437f29f31fb0ca323db2`
- `build/native-game/modules/road.so`: `a499eb99f1c07545a0939b9490a3197bcd3b364652156174673f7eaebd51e49c`

## วิธีทดสอบและผลตรวจ

- **Headless (`verify_credits_rolling_headless.c`)**:
  - Test 1 (`GOV WINNER` Pro Cup → `WRF_SCENE_CREDITS`, Rookie → `WRF_SCENE_START`): **PASS**
  - Test 2 (`T05` `WRF_SCENE_CREDITS` scroll / 33t grayscale transition / 700t `THE END` / 64t fadeout + auto completion + key guards): **PASS**
  - Test 3 (`T11` `START` 700t timer reset + `ROLLING -> HISCORE -> BIGI` + 3-course rotation `3 -> 4 -> 8 -> 3`): **PASS**
  - Test 4 (`T06` `WRF_SCENE_ROLLING` สนาม `3, 4, 8` AI drive + 100t key fade + 3500t timeout): **PASS**
- **End-to-End Silent Headless (`verify_attract_end2end.py` — `WRF_HEADLESS=1`, `WRF_AUDIO_DEVICE=null`)**:
  - บูต `rally` → `START` (700t idle) → `ROLLING` (`LEVEL02` France) → `Esc` → `START` → `HISCORE` → `Esc` → `START` → `BIGI` → `Esc` → `START` → `Quit` ([report.json](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-17-credits-rolling-attract/report.json)): `"pass": true`, `underruns=0`, `dropped=0`, exit `0`
- **Unified Regression Runner (`python3 -B scripts/run_native_tests.py --skip-gameplay`)**: ผ่านครบ **9/9** ชุดใน sandbox (ไม่ออกภาพ/เสียงจริง)

## ภาพจุดตรวจ (320×200)

| `CREDITS` (`THE END`) | `ROLLING` Headless API | `ROLLING` End-to-End (`LEVEL02`) |
| --- | --- | --- |
| ![CREDITS THE END](evidence/2026-12-17-credits-rolling-attract/credits-the-end.png) | ![ROLLING Demo](evidence/2026-12-17-credits-rolling-attract/rolling-demo.png) | ![ROLLING Headless](evidence/2026-12-17-credits-rolling-attract/headless-rolling.png) |
