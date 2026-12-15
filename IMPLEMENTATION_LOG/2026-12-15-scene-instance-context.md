# ยกเลิก Global Mutable State ในทุกฉากผ่าน `WRF_SCENE_ABI_V3` Instance Handle

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

เดิมโมดูลฉากทั้งสาม (`front.so`, `selection.so`, `road.so`) เก็บสถานะการทำงานไว้ในตัวแปร `static` / global ระดับไฟล์ ทำให้แต่ละฉากมีได้เพียง 1 instance และต้องคอยรีเซ็ตตัวแปรทีละตัวทุกครั้งที่เปลี่ยนหน้า (โดยเฉพาะเมื่อ host แคชไลบรารีไว้ด้วย `ModuleCache`)

งานนี้เพิ่ม opaque instance pointer ใน `WRF_SCENE_ABI_V3` ให้ host ถือ lifecycle ต่อ 1 การเข้าฉาก และย้ายสถานะที่เปลี่ยนแปลงได้ทั้งหมดใน `front`, `selection`, และ `road` เข้าไปอยู่ใน context struct ที่สร้างใหม่ใน `enter()` และทำลายใน `leave()`

## สิ่งที่แก้ไข

1. **Scene ABI V3 และ Host (`src/abi/`, `src/host/`)**:
   - **[`src/abi/module_abi.h`](file:///home/arme/Projects/world-rally/src/abi/module_abi.h)**: อัปเกรดเป็น `WRF_SCENE_ABI_V3` / `wrf_scene_v3` — `enter(..., void **instance)` คืน instance handle, ส่วน `update(void *instance, ...)` และ `leave(void *instance, ...)` รับ instance นั้นกลับไปใช้งาน (ยังคงโครงสร้าง `wrf_host_v2`, `wrf_state_v2`, `wrf_result_v2` เดิม)
   - **[`src/host/module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp)** และ **[`src/host/module_services.cpp`](file:///home/arme/Projects/world-rally/src/host/module_services.cpp)**: อัปเดต `ModuleCache` และ `run_scene()` ให้จัดการ `void* instance` ต่อรอบฉาก
2. **ฉาก `front` (`src/scenes/front/`)**:
   - **[`front.h`](file:///home/arme/Projects/world-rally/src/scenes/front/front.h)**, **[`front.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front.c)**: ย้าย `host`, `frame`, `palette`, `cfg`, ฟอนต์, ตัวนับ, สถานะเมนู/fade และรูป `raw`/`logos` ทั้งหมดเข้า `struct front_ctx` ที่จัดสรรด้วย `calloc` ใน `enter()` และปล่อยผ่าน `front_destroy()` ใน `leave()`
   - **[`front_bigi.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front_bigi.c)**: ย้าย `layers[13]`, `images[5]`, `frozen[64000]`, และตัวแปรเลื่อนภาพเข้า `struct front_bigi` (คงเฉพาะตาราง `static const`)
   - **[`front_scores.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front_scores.c)**: ย้าย `scores`, `pages[4][64000]`, `texture[64][384]`, `flag`, `faces`, และตัวนับสโครลเข้า `struct front_scores` (คงเฉพาะ `static const wave[630]`)
   - **[`front_setup.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front_setup.c)**: ย้าย `tile`, `labels`, `keys`, `stack`, `depth`, `option`, `rebinding`, `no_joystick` เข้า `struct front_setup` (คงเฉพาะตาราง `static const options`/`bindings`)
3. **ฉาก `selection` (`src/scenes/selection/`)**:
   - **[`selection.c`](file:///home/arme/Projects/world-rally/src/scenes/selection/selection.c)**: ย้ายสถานะทุกตัวเข้า `struct selection_ctx` ที่สร้างใน `enter()` และปล่อยใน `leave()`
4. **ฉาก `road` (`src/scenes/road/`)**:
   - **[`road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp)**: ลบ `std::unique_ptr<RoadSession> active;` ออก โดย `enter()` ส่ง `session.release()` ผ่าน `void** instance` และ `leave()` เรียก `delete static_cast<RoadSession*>(instance)`
5. **สคริปต์ทดสอบ**:
   - **[`scripts/verify_front_scores.py`](file:///home/arme/Projects/world-rally/scripts/verify_front_scores.py)**: อัปเดต ctypes wrapper ให้รองรับ `WRF_SCENE_ABI_V3` และส่ง `instance` ระหว่าง `enter`/`update`/`leave`

## วิธีทำซ้ำ

```sh
python3 -B -c "import shutil, subprocess, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-res-'); p = Path(d.name) / 'res'; shutil.copytree('build/native-game/assets', p / 'assets'); shutil.copytree('build/native-game/data', p / 'data'); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
for m in front selection road; do nm -C "build/native-game/modules/$m.so" | awk '$2 ~ /^[bBdDsSgG]$/'; done
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py --with-hiscore build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context
```

## ผลทดสอบที่ตรวจได้

- **คอมไพล์ `build/native-game`**: ผ่านโดยไม่มี warning ภายใต้ `-Wall -Wextra -Wpedantic`
- **Symbol Table Audit (`front.so`, `selection.so`, `road.so`)**: ไม่พบตัวแปร `.bss` (`b`/`B`) หรือ mutable state ระดับไฟล์หลงเหลืออยู่ (เหลือเฉพาะตาราง `const` และ Highway dispatch tables)
- **`verify_source_layout.py --with-hiscore`** ([`native-boundary.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context/native-boundary.json), [`front-scores.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context/front-scores.json), [`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context/routes/report.json)):
  - `"pass": true`, `"isolated_build_matches_install": true`
  - **`verify_front_scores.py`**: ผ่าน (`reference_frame40_native_tick: 39`, `truncated_and_invalid_rows: "passed"`)
  - **High Scores**: เวลารวม `4.80s`, `changed_vga6_pixels: 0` (`start`, `returned-down`, `returned-up`), `alsa_underruns: 0`, `alsa_samples_dropped: 0`
  - **Scotland**: เวลารวม `25.59s`, ช่วงแข่ง `20.72s`, `max_tick: 1077`, `prerace.png` `changed_vga6_pixels: 0`, `track05_matching_windows: 29`, `mixed_engine_ncc: 0.9835`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`

### ภาพจุดตรวจ (320×200)

- [`start.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context/routes/start.png)
- [`high-scores.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context/routes/high-scores.png)
- [`cup.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context/routes/cup.png)
- [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-scene-instance-context/routes/driving.png)
