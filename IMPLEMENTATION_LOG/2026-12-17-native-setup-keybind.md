# ข้อ 17 (ย้ายมา Native): ตั้งปุ่ม Accelerate เป็น C ใน SETUP เปิดเกมใหม่ และขับ Scotland

17 ธันวาคม 2026 · สาขา `gameplay` · อ้างอิง [แผนงาน](DOSBOX_NATIVE_PARITY_PLAN.md) · [ผลข้อ 16](2026-12-16-dosbox-coverage.md#ทางเรียกและช่องว่างที่ยังต้องเก็บ) · [ผล SETUP ใน DOSBox](2026-12-16-setup-restart.md)

## ปัญหาที่พบ

1. **ตัวแปลงคีย์ X11 และ `wrf_key_code` รองรับเพียง 8 ปุ่มหลัก** ใน [module_abi.h](../src/abi/module_abi.h), [setup_keys.h](../src/compat/setup_keys.h) และ [native_frontend.cpp](../src/host/native_frontend.cpp) ทำให้กด `C` หรือปุ่มอื่นที่ `UK.KB` / `BE.KB` กำหนดได้ในหน้า Define Keyboard ไม่ได้ (ถูกทิ้งเป็น `WRF_KEY_NONE`)
2. **`front_setup.c` ยังไม่ได้เข้ารหัสตารางสำเนาปุ่มควบคุม (`0x15..0x1C`) ตอนบันทึก `SETUP.CFG`** เมื่อเปลี่ยน Accelerate (`cfg[0x0D]`) เป็น `C` (`0x2E`) แล้วกด `Save` ค่าใน `cfg[0x15]` ยังคงเป็น `0x48` ต่างจาก `SETUP.EXE` ของเกม DOS ที่เขียนทั้ง `0x0D` และ `0x15` ([changes.csv](evidence/2026-12-16-setup-restart/catalog/changes.csv#L35-L36))

## สิ่งที่แก้ไข

- **[src/abi/module_abi.h](../src/abi/module_abi.h)**: คงรหัสเดิม `0..8` (`WRF_KEY_NONE` ถึง `WRF_KEY_RSHIFT`) และต่อท้ายรหัสปุ่มที่กำหนดค่าได้ใน `UK.KB` / `BE.KB` อีก 46 ปุ่มจนถึง `WRF_KEY_BACKSLASH` (`WRF_KEY_COUNT = 55`)
- **[src/compat/setup_keys.h](../src/compat/setup_keys.h)**: ขยายตาราง `bytes[WRF_KEY_COUNT]` ด้วย Set 1 scan code ทั้ง 55 ช่อง (positional initializer เพื่อความเข้ากันได้กับ C++17 `-Wpedantic`) และคืน `WRF_KEY_NONE` ทันทีเมื่อ `byte == 0`
- **[src/host/native_frontend.cpp](../src/host/native_frontend.cpp)**: ขยาย `native_key(KeySym)` ให้แมปปุ่มตัวอักษร `a..z` / `A..Z`, สัญลักษณ์, ปุ่มควบคุม (`Tab`, `Ctrl`, `LShift`/`RShift`, `Alt`, `CapsLock`) และปุ่มนำทาง/แป้นตัวเลขครบทั้ง 54 ปุ่ม
- **[src/scenes/front/front_setup.c](../src/scenes/front/front_setup.c)**: เพิ่ม `bound_key()` และ `encode_control_map()` อ้างอิง `setup_encode_control_map` (`0x32ab1` ใน `SETUP.EXE`) จับคู่ mask 16 บิตที่ `cfg[0x2D..0x38]` กับ `cfg[0x0D..0x12]` เพื่อเขียนลง `cfg[0x15..0x1C]` ก่อนเรียก `write_resource(..., "data/SETUP/SETUP.CFG", ctx->cfg, 68)` ตอนกด `Save`
- **[src/scenes/front/front.c](../src/scenes/front/front.c)** และ **[src/scenes/selection/selection.c](../src/scenes/selection/selection.c)**: เติมค่าเริ่มต้น `defaults[21..26]` ใน `load_config` และเพิ่มการตรวจขอบเขต `event.key >= WRF_KEY_COUNT`
- **[src/scenes/road/road_render.h](../src/scenes/road/road_render.h)**, **[src/scenes/road/road_assets.cpp](../src/scenes/road/road_assets.cpp)** และ **[src/scenes/road/road.cpp](../src/scenes/road/road.cpp)**: เก็บ `binding_bytes` (`setup[13..18]`), พิมพ์ `road_bindings` เมื่อเปิด `WRF_TRACE=1`, และพิมพ์ `road_first_response tick=... frame=... input=... throttle=... speed_fp=... speed=... distance=...` ณ เฟรมแรกหลังไฟเขียวที่รถผู้เล่นเริ่มตอบสนอง

## การเปลี่ยนแปลงของ `SETUP.CFG`

- **ค่าเดิม (`default` / `cancel-submenu` / `cancel-root`)**: 68 ไบต์ SHA-256 `a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076`, `0x0D = 0x48` (`up`), `0x15 = 0x48`
- **หลังเปลี่ยน `Accelerate = C` แล้วกด `Save` (`save-c`)**: 68 ไบต์ SHA-256 `bd70b63f6dfef273553904b5c294a6bb18e74524eb6098359f55b8fb845e8df0`, `0x0D = 0x2E` (`c`), `0x15 = 0x2E` — ตรงกับ `SETUP.CFG` จาก [ข้อ 9 บน DOSBox](evidence/2026-12-16-setup-restart/catalog/visits.csv#L20-L21) ทุกไบต์

## ผลทดสอบ

### 1. ชุดทดสอบข้อ 17 (`verify_keybind.py`) บน X11 + ALSA

ตรวจระดับโมดูล `road.so` (`road_input` กับ `WRF_KEY_C=38` คืน `0x20000003` เมื่อกด `C` และ `0x3` เมื่อกด `Up`) และรันตัวเกมจริงครบ 4 กรณีบนสำเนาแยก (รอบที่ 2 เปิดโปรเซสใหม่คนละ PID หลังเขียน/ไม่เขียน `SETUP.CFG`):

| กรณี | CFG SHA-256 หลัง SETUP | `0x0D`/`0x15` | `road_bindings` | ปุ่มที่กดไม่ขยับ (แยกหลังไฟเขียว) | ปุ่มที่เร่งออกตัว | เฟรม/ติ๊กแรกที่ตอบสนอง | ผล |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `default` | `a4bed94b...` | `48`/`48` | `48,50,4b,4d,1c,36` | `c` (ไม่เกิด `road_first_response`) | `Up` (`0x20000003`) | `tick=53`, `frame=229`, `speed_fp=1536` | PASS |
| `save-c` | `bd70b63f...` | `2e`/`2e` | `2e,50,4b,4d,1c,36` | `Up` (ไม่เกิด `road_first_response`) | `c` (`0x20000003`) | `tick=57`, `frame=233`, `speed_fp=1536` | PASS |
| `cancel-submenu` | `a4bed94b...` | `48`/`48` | `48,50,4b,4d,1c,36` | `c` (ไม่เกิด `road_first_response`) | `Up` (`0x20000003`) | `tick=55`, `frame=231`, `speed_fp=1536` | PASS |
| `cancel-root` | `a4bed94b...` | `48`/`48` | `48,50,4b,4d,1c,36` | `c` (ไม่เกิด `road_first_response`) | `Up` (`0x20000003`) | `tick=54`, `frame=230`, `speed_fp=1536` | PASS |

หลักฐาน: [report.json](evidence/2026-12-17-native-setup-keybind/report.json) · [summary.csv](evidence/2026-12-17-native-setup-keybind/summary.csv) · [verify_keybind.py](evidence/2026-12-17-native-setup-keybind/verify_keybind.py)

### 2. ภาพจุดตรวจ 320×200 (กรณี `save-c`)

- [setup-accelerate-c.png](evidence/2026-12-17-native-setup-keybind/setup-accelerate-c.png): หน้า `DEFINE KEYBOARD` หลังตั้ง `ACCELERATE: C`
- [setup-reopened-c.png](evidence/2026-12-17-native-setup-keybind/setup-reopened-c.png): เปิดเกมใหม่ในโปรเซสที่สองแล้วเข้า `DEFINE KEYBOARD` ยังแสดง `ACCELERATE: C`
- [saved-c-up-idle.png](evidence/2026-12-17-native-setup-keybind/saved-c-up-idle.png): ใน Scotland หลังไฟเขียว กด `Up` ค้าง รถยังคงนิ่งที่กริด (`000 km/h`, `LAP 0/4`)
- [saved-c-driving.png](evidence/2026-12-17-native-setup-keybind/saved-c-driving.png): กด `C` เร่งออกตัวจนข้ามเส้นเริ่ม (`LAP 1/4`, `135 km/h`)

### 3. ชุดทดสอบถดถอย (`verify_source_layout.py --with-hiscore`)

รันพร้อม `--with-hiscore` ตามแนวทางใน [AGENTS.md](../AGENTS.md) เนื่องจากแก้ไขไฟล์โมดูล `front`:

- **Boundary / Isolated Build**: ผ่าน (`data_only_input_files: 1469`, `file_count: 1474`, `isolated_build_matches_install: true`)
- **High Scores (`verify_front_scores.py`)**: ผ่าน (`pages_sha256` ตรง 4 หน้า, `reference_frame40_native_tick: 39`, `truncated_and_invalid_rows: "passed"`)
- **เส้นทางเต็ม (`verify_native_routes.py --with-hiscore`)**: `pass: true`
  - `high-scores`: 13 handoffs, `changed_vga6_pixels: 0` (`start`, `returned-down`, `returned-up`), `alsa_samples_accepted: 105156`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`
  - `scotland`: 15 handoffs, `turns: {'1': 86, '-1': -69}`, `exit: 0`, `alsa_samples_accepted: 543016`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`

## วิธีทำซ้ำ

รันจากรากโครงการ:

```sh
python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip build/tmp-keybind-assets
bash scripts/build_native_game.sh build/tmp-keybind-assets build/native-game
DISPLAY=:0 python3 -B IMPLEMENTATION_LOG/evidence/2026-12-17-native-setup-keybind/verify_keybind.py \
  build/native-game IMPLEMENTATION_LOG/evidence/2026-12-17-native-setup-keybind
DISPLAY=:0 /home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B \
  scripts/verify_source_layout.py build/tmp-keybind-assets build/tmp-keybind-layout --with-hiscore
rm -rf build/tmp-keybind-assets build/tmp-keybind-layout
```
