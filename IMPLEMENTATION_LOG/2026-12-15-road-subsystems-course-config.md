# แยก `Race::step()` เป็นระบบย่อยและโหลดสนามผ่าน Data-Driven `CourseConfig`

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

1. เดิมทั้งโมดูลฉากแข่งใน `src/scenes/road/` อยู่ใน `namespace scotland` และ hardcode ชื่อสนาม, พาธไฟล์ (`LEVEL00.*`, `BLOX00.png`, `SKY00AP*`, `OBJS00`, `TEXT00`), แทร็กเพลง (`TRACK05`), ตารางกำแพง (`road_walls.inc`), และคุณสมบัติพื้นผิวถนนไว้ตรงๆ ใน `road.cpp`, `road_assets.cpp`, `road_render.cpp`
2. `Race::step()` รวมตรรกะหลายหน้าที่ไว้ในฟังก์ชันเดียว (ฟิสิกส์รถ, พฤติกรรม AI, ตรวจชนสิ่งกีดขวาง/รถ, พื้นผิว/นับรอบ, และจุดเชื่อมระบบอาวุธในอนาคต)

งานนี้ปรับโครงสร้าง `src/scenes/road/` ให้ใช้ `namespace road` โหลดสนามจากโครงสร้างข้อมูล `CourseConfig` ตาม `state->course` และแยกตรรกะของ `Race::step()` ออกเป็นไฟล์ย่อยตามหน้าที่ โดยคงพฤติกรรมเกม ฟิสิกส์ เสียง ภาพ และ ABI เดิมของสนาม Scotland ไว้ 100%

## โครงสร้างและสิ่งที่สร้าง/แก้ไข

1. **Data-Driven Course Configuration**:
   - **[`src/scenes/road/road_walls.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_walls.h)**: ย้ายเป็น `namespace road` และเก็บเฉพาะนิยาม `Vertex` / `Wall` (ย้าย `#include "road_walls.inc"` ออกจาก header เพื่อไม่ให้ซ้ำทุก translation unit)
   - **[`src/scenes/road/road_course_config.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_course_config.h)** และ **[`src/scenes/road/road_course_config.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_course_config.cpp)** (สร้างใหม่): นิยาม `CourseConfig` (รหัสสนาม, ชื่อ, แทร็กเพลง, พาธและขนาด `ground`/`sky`/`skyline`/`objects`/`contacts`/`textures`/`minimap`/`OBJ`/`MAP`/`POS`, ตารางกำแพง `walls`, และตารางพื้นผิว `surfaces[8]`) พร้อม `find_course_config(course_id)` ที่มีข้อมูลสนาม `WRF_COURSE_SCOTLAND`
   - **[`src/scenes/road/road_assets.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_assets.cpp)** และ **[`src/scenes/road/road_render.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.cpp)**: โหลดและตรวจขนาดทรัพยากรรวมถึง `draw_wall()` จาก `CourseConfig` / `Course::walls` และ `Course::surface_at()` แทนค่าคงที่ของ Scotland
2. **แยกระบบย่อยของ `Race::step()`** (อยู่ใต้ `namespace road`):
   - **[`src/scenes/road/road_sim_physics.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim_physics.h)** / **[`road_sim_physics.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim_physics.cpp)** (สร้างใหม่): `car_tuning()`, `steer_direction()`, `step_vehicles()`, และ `step_surfaces_and_laps()` (ยังคงใช้ `road_next_speed()` จาก [`road_physics.c`](file:///home/arme/Projects/world-rally/src/scenes/road/road_physics.c))
   - **[`src/scenes/road/road_ai.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ai.h)** / **[`road_ai.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ai.cpp)** (สร้างใหม่): `ai_input()` และ `ai_lateral_step()` สำหรับควบคุมคันเร่งและเลน/การหลบของคู่แข่ง
   - **[`src/scenes/road/road_collision.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_collision.h)** / **[`road_collision.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_collision.cpp)** (สร้างใหม่): `resolve_collisions()` (`clip_axis`, `track_hit`, `resolve_track`, `resolve_car`) และ `record_car_impact()`
   - **[`src/scenes/road/road_weapons.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_weapons.h)** / **[`road_weapons.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_weapons.cpp)** (สร้างใหม่): `step_weapons()` และสถานะ `WeaponState` ใน `Race`
3. **Core / Orchestrator**:
   - **[`src/scenes/road/road.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road.h)**, **[`road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp)**, **[`road_ground.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ground.h)**, **[`road_ground.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ground.cpp)**, **[`road_view.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_view.cpp)**: ย้ายเป็น `namespace road`, `enter()` ค้นหา `CourseConfig` จาก `state->course`, สั่ง `host->set_track(host->context, race->course.music_track, ...)`, และ `Race::step()` เรียงเรียก `step_vehicles` → `resolve_collisions` → `step_surfaces_and_laps` → `step_weapons` → `camera.advance` → `record_car_impact`

## วิธีทำซ้ำ

```sh
python3 -B -c "import shutil, subprocess, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-res-'); p = Path(d.name) / 'res'; shutil.copytree('build/native-game/assets', p / 'assets'); shutil.copytree('build/native-game/data', p / 'data'); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game
python3 -B scripts/verify_front_scores.py build/native-game
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-road-subsystems-course-config
```

## ผลทดสอบที่ตรวจได้

- คอมไพล์ `build/native-game` ผ่านโดยไม่มี warning ภายใต้ `-Wall -Wextra -Wpedantic`
- `check_native_boundary.py`: ผ่าน (`"isolated_build_matches_install": true`)
- `verify_front_scores.py`: ผ่าน (`"truncated_and_invalid_rows": "passed"`)
- `verify_source_layout.py` ([`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-subsystems-course-config/routes/report.json), [`scotland.log`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-subsystems-course-config/routes/scotland.log)): `"pass": true`
  - ความตรงพิกเซลเทียบชุดก่อนหน้า: `prerace` และ `ready` มีค่า `rgb_sha256` ตรงกัน 100%
  - Trace ครบทุกเหตุการณ์: `road_ready course=Scotland lap_limit=4 driver=0 name=aaa`, `road_first_red`, `road_green`, `road_spray` (51), `road_contact` (2), `road_car_impact` (2), `native_effect=10` (2), `road_state` (24), `road_pause`, `road_quit`
  - **High Scores**: `track16_exact_samples: 22222`, `alsa_samples_dropped: 0`
  - **Scotland**: `track05_matching_windows: 28`, `mixed_engine_ncc: 0.9896`, `alsa_samples_dropped: 0`

### ภาพจุดตรวจ (320×200)

- [`ready.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-subsystems-course-config/routes/ready.png)
- [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-subsystems-course-config/routes/driving.png)
- [`pause.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-subsystems-course-config/routes/pause.png)
