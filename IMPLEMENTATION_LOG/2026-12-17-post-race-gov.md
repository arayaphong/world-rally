# Post-Race Pipeline: HISORT, GOV, and Cup Unlock (`T03`, `T04`, `R08`, `T01`, `T02`, `T18`, `T19`)

- **วันที่**: 2026-12-17
- **สาขา**: `gameplay` (ต่อยอดจากคอมมิต `3091e579`)
- **เป้าหมาย**: เชื่อมต่อปลายทางหลังจบการแข่งขันใน Native (`ROAD -> HISORT -> GOV -> PRERACE / START`) พร้อมบันทึกตารางคะแนน `HISCORE.DAT` และปลดล็อกถ้วย `SETUP.CFG+0x39` ให้พฤติกรรมตรงตาม DOSBox (`2026-12-15-gov-post-race.md` และ `2026-12-16-cup-restart.md`)

## ไฟล์ที่เพิ่มและแก้ไข

1. **ABI และตัวโหลดฉาก**
   - [`src/abi/scene_ids.h`](file:///home/arme/Projects/world-rally/src/abi/scene_ids.h): เพิ่ม `WRF_SCENE_HISORT` (`11`) และ `WRF_SCENE_GOV` (`12`)
   - [`src/abi/module_abi.h`](file:///home/arme/Projects/world-rally/src/abi/module_abi.h): เพิ่ม `uint32_t cup_points[WRF_RACER_COUNT];` ต่อท้าย `wrf_state_v2` เพื่อสะสมคะแนนถ้วยทั้ง 8 คันข้ามสนามใน 1 ถ้วย
   - [`src/host/module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp): route ฉาก `WRF_SCENE_HISORT` และ `WRF_SCENE_GOV` ไปยังโมดูล `"selection"`

2. **การออกจากฉากแข่ง (`ROAD`)**
   - [`src/scenes/road/road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp): เมื่อจบการแข่ง (`sim.finished` จากครบเส้นชัย หมดเวลา 42,000 ticks หรือ Pause -> `LOSE`) แล้วกด `Enter` หรือ `Esc` ให้เรียก `write_race_result(sim, *state, state->race_result)` และเปลี่ยนฉากไป `WRF_SCENE_HISORT` (`road_hisort transition=1`) โดยคงเส้นทาง Pause -> `QUIT` กลับ `WRF_SCENE_START` ตามเดิม

3. **โมดูล `selection` (`CUP`, `HISORT`, `GOV`)**
   - [`src/scenes/selection/post_race.h`](file:///home/arme/Projects/world-rally/src/scenes/selection/post_race.h) และ [`src/scenes/selection/post_race.c`](file:///home/arme/Projects/world-rally/src/scenes/selection/post_race.c):
     - **`WRF_SCENE_HISORT`**: อ่าน/สร้าง `data/HISCORE/HISCORE.DAT` (512 ไบต์, 16 สนาม × 4 ช่อง ๆ ละ 8 ไบต์) อัปเดต Top-3 เวลารวม (`finish_rank >= 0 && total_ticks > 0`) และ Best Lap (`slot 3` แม้จบแบบ timeout `total_ticks == 0` หาก `best_lap_ticks > 0`) แล้วส่งต่อไป `WRF_SCENE_GOV`
     - **`WRF_SCENE_GOV`**:
       - `GOV_RANK` (498 ticks หรือ `Enter`/`Space`): ให้คะแนน `3 / 2 / 1` แก่ 3 อันดับแรก วาดพื้นหลัง `DRVBCK` + portrait จาก `PORT16.png` + คะแนน + เวลา (`NOT RANKED` เมื่อ `finish_rank == -1` หรือ `finish_status == 2`); หากติด Top-3 และยังไม่จบสนาม 4 (`stage < 3`) จะเลื่อนไปสนามถัดไป (`WRF_SCENE_PRERACE`), หากจบสนาม 4 จะเข้า `GOV_FINAL`
       - `GOV_CONTINUE` (750 ticks นับถอยหลัง `9..0`): ลด `credits` ลง 1 คืนค่า `cup_points` ก่อนสนามที่แพ้ (`prev_points`) แล้วเข้า `WRF_SCENE_PRERACE` เดิมเมื่อกด `Enter`/`Space`; กด `Esc` กด `Right` ครบ 10 ครั้ง หมดเวลา หรือ `credits == 0` จะไป `GOV_GAMEOVER`
       - `GOV_FINAL` (498 ticks): จัดอันดับรวม 8 คันโดยให้ **ผู้เล่นชนะเมื่อแต้มเท่ากัน**; ถ้าได้ที่ 1 ของถ้วยจะบันทึก `SETUP.CFG[0x39] |= (1 << cup)` และเข้า `GOV_WINNER`, มิฉะนั้นเข้า `GOV_GAMEOVER`
       - `GOV_WINNER` / `GOV_GAMEOVER` (358 ticks): แสดงถ้วย/ตัวละครผู้ชนะพร้อม confetti หรือจอ Game Over แล้วกลับ `WRF_SCENE_START` (`fade_in_menu = 1`)
   - [`src/scenes/selection/selection.c`](file:///home/arme/Projects/world-rally/src/scenes/selection/selection.c):
     - อ่าน `SETUP.CFG[0x39]` ตั้งแต่ใน `enter()` ก่อน `ctx->staging` ถูกทับด้วยรูปภาพ/ฟอนต์
     - ตรวจสอบสิทธิ์ Pro Cup: `(cup_unlock & 8) != 0 || (cup_unlock & 7) == 7 || pro_cheat`
     - แสดง `"cup not available"` เมื่อ Pro Cup ยังล็อก, `"winner"` เมื่อถ้วยนั้นมีบิตชนะ, และ `"pro cup enabled"` เมื่อพิมพ์สูตร `r f t o s c a n a` (เก็บเฉพาะใน RAM ไม่เขียนลง `SETUP.CFG`)
     - ตั้งค่าเครดิตเริ่มต้นรายถ้วย `{1, 2, 3, 3}` และล้าง `cup_points` / `race_result` เมื่อเริ่มถ้วยใหม่

4. **สคริปต์ build และทดสอบ**
   - [`scripts/package_selection.py`](file:///home/arme/Projects/world-rally/scripts/package_selection.py): เพิ่ม `assets/HISCORE/PORT16.png` ในรายการ asset ของ `selection`
   - [`scripts/build_native_game.sh`](file:///home/arme/Projects/world-rally/scripts/build_native_game.sh): คอมไพล์ `src/scenes/selection/post_race.c` รวมเข้า `modules/selection.so`
   - [`scripts/verify_native_gameplay.py`](file:///home/arme/Projects/world-rally/scripts/verify_native_gameplay.py): เปิดบิต `0x07` บนสำเนา `SETUP.CFG` ชั่วคราวของตัวทดสอบเพื่อให้เส้นทาง `himalayas` (Pro Cup) เข้าเล่นได้ตามกติกาปลดล็อก

## SHA-256 ของไบนารีที่คอมไพล์แล้ว (`build/native-game`)

- `build/native-game/rally`: `a61db2d60532e58ee9a59fbe916b6f41a13a6c77050d71d72a9f04339ee7e702`
- `build/native-game/modules/selection.so`: `c85ccd1d39c6b867a76062cc545b3559c6e57f129e70cb658feba1337752b10b`
- `build/native-game/modules/road.so`: `7b1f9ac70cfcd0dddc775c1f00d099277deb3cec72015b5dfb329c6a20786bbb`

## วิธีทดสอบซ้ำและผลตรวจ

1. **Headless ABI Verification** ([`verify_post_race_headless.c`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-17-post-race-gov/verify_post_race_headless.c))
   - คอมไพล์ด้วย `-O2 -Wall -Wextra -Wpedantic` (0 warnings) และรันผ่าน `dlopen("modules/selection.so")`:
     - **Test 1 (`HISORT`)**: อัปเดต Top-3 + Best Lap และทดสอบเคส `c2` timeout (`total_ticks=0`, `finish_rank=-1`, `best_lap_ticks=3900`) คง Top-3 เดิมและอัปเดต slot Best Lap สำเร็จ
     - **Test 2 (`GOV`)**: ตรวจคะแนน `3/2/1`, เลื่อนไป `PRERACE`, `NOT RANKED` + point rollback เมื่อ `CONTINUE` (เครดิตลด 1->0, คะแนน AI ก่อนแพ้ถูกคืน), ทางออก `CONTINUE` ทั้ง 4 แบบ (`Esc`, `Right x10`, timeout `750t`, `credits=0`) -> `GAME OVER -> START`, และ `FINAL RANK` ที่ผู้เล่นชนะ tie-break -> `WINNER` -> เขียน `SETUP.CFG[0x39] |= 0x01`
     - **Test 3 (`CUP`)**: ตรวจครบทั้ง 64 คู่ (`mask 0x00..0x0F × cup 0..3`) และสูตร `rftoscana` (ปลด Pro Cup ชั่วคราวใน RAM โดย `SETUP.CFG[0x39]` คง `0x00`)

2. **X11 + ALSA End-to-End** ([`verify_post_race_x11.py`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-17-post-race-gov/verify_post_race_x11.py), [`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-17-post-race-gov/report.json))
   - ทดสอบบน X11 + ALSA จริงตามสาย `START -> Rookie -> Scotland -> Pause -> LOSE -> HISORT -> GOV RANK -> CONTINUE (credits=0) -> PRERACE -> ROAD -> Pause -> LOSE -> HISORT -> GOV RANK -> GAME OVER -> START -> Quit`:
   - ผล: `"pass": true`, `underruns=0`, `dropped=0`, สร้าง `data/HISCORE/HISCORE.DAT`, exit code `0`

3. **Full Regressions**
   - `verify_source_layout.py --with-hiscore`: **PASS** (`isolated_build_matches_install=true`, `file_count=1474`, `front-scores` tick `39`, `high-scores` `13` handoffs, `scotland` `15` handoffs)
   - `verify_native_gameplay.py` (บน `SETUP.CFG` ค่ามาตรฐานแยกชั่วคราว โดยไม่แก้ไฟล์ของผู้ใช้ใน `build/native-game/data/SETUP/SETUP.CFG`): **PASS 5/5** (`kyoto`, `new_york`, `himalayas`, `hawaii`, `scotland_bonus`)

## ภาพจุดตรวจ (320×200)

| `GOV RANK` (Headless) | `GOV CONTINUE` (Headless) | `GOV FINAL RANK` Tie-Break |
| --- | --- | --- |
| ![GOV RANK](evidence/2026-12-17-post-race-gov/gov-rank.png) | ![GOV CONTINUE](evidence/2026-12-17-post-race-gov/gov-continue.png) | ![FINAL RANK](evidence/2026-12-17-post-race-gov/gov-final-rank.png) |

| `GOV WINNER` | `CUP` Pro Locked (`0x00`) | X11 `GOV RANK` (`NOT RANKED`) | X11 `GOV CONTINUE` |
| --- | --- | --- | --- |
| ![WINNER](evidence/2026-12-17-post-race-gov/gov-winner.png) | ![Pro Locked](evidence/2026-12-17-post-race-gov/cup-pro-locked.png) | ![X11 GOV RANK](evidence/2026-12-17-post-race-gov/x11-gov-rank.png) | ![X11 GOV CONTINUE](evidence/2026-12-17-post-race-gov/x11-gov-continue.png) |
