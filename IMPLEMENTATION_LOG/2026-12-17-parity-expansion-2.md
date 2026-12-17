# ขยายการทดสอบรายข้อ (`PARTIAL_PASS` → `PASS` รอบที่ 2: `R02`–`R07`, `R09`)

17 ธันวาคม 2026 · สาขา `gameplay` · อ้างอิงตารางสถานะ: [NATIVE_PARITY_STATUS.md](NATIVE_PARITY_STATUS.md) · ข้อมูลดิบ: [cases.csv](evidence/native-parity-status/cases.csv)

## เป้าหมาย

ปิดช่องว่างของรายการสถานะ `PARTIAL_PASS` ที่เหลือทั้งหมด **7 รายการ** (`R02`, `R03`, `R04`, `R05`, `R06`, `R07`, `R09`) ให้รันซ้ำอัตโนมัติในชุดทดสอบกลาง [run_native_tests.py](../scripts/run_native_tests.py) (`--fast`, headless + ปิดลำโพงจริง `WRF_AUDIO_DEVICE=null`) พร้อมสร้างชุดทดสอบส่วน `R04` (contact 16 สนาม + ลำดับชนแถว/ข้ามแถว) และ `R09` (Highway SIMD + เรนเดอร์แบบมี/ไม่มีพื้นผิว + `NativeMixer` PCM capture)

## สิ่งที่สร้างและปรับปรุง

1. **เพิ่มพารามิเตอร์ CLI `(GAME_ROOT, OUT_DIR)` ให้ชุดทดสอบเดิมที่เขียนค่าตายตัว**:
   - **`R03`** (`road_terrain_headless`): [verify_terrain_headless.cpp](evidence/2026-12-15-road-surface-bridge-jump/verify_terrain_headless.cpp) — ตรวจขอบไหล่ทาง (960/1536, cap 286720), กระโดดทางราบ vs ทางน้ำ `LEVEL12`, สะพาน `LEVEL21` Kyoto (`deck_frames=138`, `max_height=158`), สันเนิน `LEVEL23` row 69 (`0x70000` ตก/<`0x70000` เกาะพื้น), และช่องว่าง `LEVEL03`/`LEVEL33`
   - **`R05`** (`road_moving_headless`): [verify_moving_collision_headless.cpp](evidence/2026-12-15-road-moving-collision/verify_moving_collision_headless.cpp) — ตรวจขอบชน `474/475/476` + เกณฑ์ `<0x28000`, ยับยั้งเมื่อลอยตัว/`edge_timer`, low launch `kind 9` (`LEVEL12` row 235), วัตถุเคลื่อนที่ `kind 4` (`Utah 2`) และแตกกระจาย 8 ชิ้น `kind 5` (`LEVEL32`), ติดขอบ `>=16` ticks และ AI ชน AI
   - **`R06`** (`road_weapons_headless`): [verify_weapons_bonus_headless.cpp](evidence/2026-12-15-road-weapons-bonus/verify_weapons_bonus_headless.cpp) — ตรวจเก็บกล่องโบนัส, อันดับ 2 ข้ามชนิด 2, เก็บซ้ำเฟรมเดียวหลังใช้, cooldown, อาวุธทุกชนิด (`0..6`), คิว AI 35 ticks
   - **`R02`** (`road_steering_headless`): [verify_steering_rocket_headless.cpp](evidence/2026-12-15-road-steering-rocket-start/verify_steering_rocket_headless.cpp) — ตรวจ Rocket Start `[0xf000, 0x12000]` (rate ×4), Over-rev stall (rate ×1/4), steering drag + `base_turn_delay`, lateral slide + drift penalty
   - **`R07`** (`road_ai_pace_headless`): [verify_ai_pace_headless.cpp](evidence/2026-12-15-road-ai-pace/verify_ai_pace_headless.cpp) — ตรวจ `init_opponents` รายสนาม/โหมดสั้น, rubber-banding clamps, acceleration/deceleration (`kAiBaseRate=0xa00`), racing line/แซง/หลบ/กระโดด

2. **สร้างชุดทดสอบใหม่ `contact_render_audio_headless`** ([verify_contact_render_audio.cpp](evidence/2026-12-17-parity-expansion-2/verify_contact_render_audio.cpp)) สำหรับ **`R04`** และ **`R09`**:
   - **`R04`**:
     - โหลดตารางสัมผัสครบทั้ง **16 สนาม** (`4512 rows`, `14034 obstacles`) ตรวจ `left <= right`, `near <= far` และกลุ่มสัมผัส `LEVEL22` แถว 9
     - ทดสอบชนกำแพง (`id >= 0x1000` และ `0x1000 <= id < 0x2000`) และเทียบวัตถุคงที่ `kind == 0` บน Scotland (`LEVEL00`) ระหว่างขับตรงชนกรอบ vs เลี่ยงด้านข้างไม่ชน
     - ทดสอบลำดับชนแบบ **แถวเดียว** (`id=101` `near=36..48` วางก่อน `id=102` `near=12..24` → ชน `102` ก่อน) และ **ข้ามแถว** (`row r` `id=201` vs `row r+1` `id=202` → ชน `201` ก่อน)
   - **`R09`**:
     - ตรวจ [simd_blit.cpp](../src/scenes/common/simd_blit.cpp) (`wrf_simd_target_name()` รายงาน `AVX2`) เทียบผลลัพธ์ทีละไบต์กับฟังก์ชันสเกลาร์สำหรับ `wrf_simd_blit_masked_u8`, `wrf_simd_blend_sky_u8` และ `wrf_simd_palette_u8_to_u32` ที่ขนาด `{0, 1, 7, 15, 16, 17, 31, 32, 33, 63, 64, 65, 320, 64000}` พร้อม offset ไม่ชิดขอบ `0/1/3`
     - ตรวจ `RoadRenderer::draw` + `present_road_view` บน Scotland (`320×200`) เทียบโหมดพื้นผิว `assets.textured = true/false` กับ `dust_enabled = true/false` ยืนยันเฟรมมีความแตกต่างกันจริง
     - ตรวจ [native_mixer.cpp](../src/host/native_mixer.cpp) + [audio_output.cpp](../src/host/audio_output.cpp) ภายใต้ `WRF_AUDIO_DEVICE=null` และ `WRF_NATIVE_PCM_CAPTURE` (เล่น track `5` vol `64`, engine `120`, SFX `30`/`WRF_ROAD_SKID_TURN`/`WRF_ROAD_HIT_WALL`/`WRF_ROAD_SKID_BRAKE`/`WRF_ROAD_SKID_STOP`) ยืนยันได้ไฟล์ PCM ไม่ว่าง (`2342 U8 samples`) และไม่เป็นค่าเงียบ `0x80` ล้วน

3. **รวมไฟล์อ็อบเจกต์ที่ใช้ร่วมกันใน [run_native_tests.py](../scripts/run_native_tests.py)**:
   - เพิ่มฟังก์ชัน `ensure_road_objs` และ `build_road_harness` เพื่อคอมไพล์ `road*.cpp`, `simd_blit.cpp`, `road_physics.c`, `indexed_png.c`, `front_font.c` เพียง **ครั้งเดียว** ต่อการรัน และเชื่อมชุดทดสอบทั้งหมดเข้ากลุ่ม `--fast` (รวม **13 ชุด**)

## วิธีทำซ้ำและผลตรวจ

```sh
python3 -B scripts/run_native_tests.py --fast
```

ผลรัน **13/13** ชุด (`exit=0`):
- `cases_csv_check`: **PASS** (`0.00s`, 33 rows)
- `road_lifecycle_headless`: **PASS** (`8.59s`)
- `post_race_headless`: **PASS** (`0.35s`)
- `credits_rolling_headless`: **PASS** (`0.97s`)
- `road_hud_ai_rare_headless`: **PASS** (`1.78s`)
- `front_full_headless`: **PASS** (`0.20s`)
- `courses_cups_audio_headless`: **PASS** (`3.70s`)
- `road_steering_headless`: **PASS** (`0.92s`)
- `road_terrain_headless`: **PASS** (`1.77s`)
- `road_moving_headless`: **PASS** (`1.30s`)
- `road_weapons_headless`: **PASS** (`1.59s`)
- `road_ai_pace_headless`: **PASS** (`0.98s`)
- `contact_render_audio_headless`: **PASS** (`2.21s`)

ตรวจ [SETUP.CFG](../build/native-game/data/SETUP/SETUP.CFG) หลักแล้ว: ปุ่มที่ผู้ใช้อัปเดต (`0x11=0x1e, 0x12=0x2c`) ไม่ถูกเขียนทับ

## สถานะหลังปิดรอบ

- เลื่อนสถานะ `TEST_STATUS` จาก `PARTIAL_PASS` → `PASS` เพิ่มครบ **7 รายการ** (`R02`, `R03`, `R04`, `R05`, `R06`, `R07`, `R09`)
- ภาพรวมรายการฝั่ง Native (27 ข้อ): `DONE` **26/27**, `DEFERRED` **1/27** (`T22`) · `PASS` **26/27**, `PARTIAL_PASS` **0/27**, `UNTESTED` **0/27**, `UNSUPPORTED` **1/27** (`T22`)
