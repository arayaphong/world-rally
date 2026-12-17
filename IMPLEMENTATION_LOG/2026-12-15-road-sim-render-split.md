# แยก `TrackData` และ `RaceSimulation` ออกจาก `CourseAssets` และ `RoadRenderer`

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

เดิม [`road.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road.h) เก็บทุกอย่างปนอยู่ในสองโครงสร้างใหญ่:
- `Course` รวมทั้งข้อมูลสนามฝั่งฟิสิกส์ (`rows`, `obstacles`, `walls`, `surfaces`) และทรัพยากรภาพ/ฟอนต์/เสียง/ปุ่มกด (`ground`, `sky`, `objects`, `font8`, `bindings`)
- `Race` รวมทั้งสถานะจำลองการแข่ง (`field`, `ticks`, `countdown`, `events`) และ framebuffer/UI (`frame`, `drawn_state`, `paused`, `quit_selected`, `draw()`)

งานนี้แยกชั้น **Simulation & Track (`TrackData`, `RaceSimulation`)** ออกจากชั้น **Assets & Renderer (`CourseAssets`, `RoadOverlay`, `RoadRenderer`)** เพื่อให้ฝั่งฟิสิกส์/AI/ชน/อาวุธคอมไพล์และทดสอบแบบ headless ได้โดยไม่ต้องลิงก์ `libpng`, `libhwy`, `indexed_png`, หรือโค้ดวาดภาพเลย พร้อมรองรับการสลับตัววาดเป็น SDL ในอนาคตโดยไม่แตะฟิสิกส์

## โครงสร้างที่แยกใหม่ (`src/scenes/road/`)

1. **ชั้น Simulation & Track (ไม่พึ่งภาพ/PNG/Renderer)**:
   - **[`road.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road.h)**: เก็บเฉพาะ `TrackData`, `Car`, `Camera`, `RaceSimulation`, `RaceEvent`, และ `read_course_asset()`
   - **[`road_track.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_track.cpp)** (สร้างใหม่): โหลด `TrackData::load()` (`SETUP.CFG` เฉพาะค่าฟิสิกส์, `object_contacts_path`, `obj_path`, `map_path`, `walls`, `surfaces`) และเมธอด `segment_at`, `surface_at`, `elevation_at`, `heading_at` โดยไม่มี `indexed_png.h`
   - **[`road_sim.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim.cpp)** (สร้างใหม่): นิยาม `Camera::advance(const TrackData&, const Car&)` และ `RaceSimulation::step()`
   - **[`road_sim_physics.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim_physics.h)** / **[`road_sim_physics.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_sim_physics.cpp)**, **[`road_ai.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ai.h)** / **[`road_ai.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ai.cpp)**, **[`road_collision.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_collision.h)** / **[`road_collision.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_collision.cpp)**, **[`road_weapons.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_weapons.h)** / **[`road_weapons.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_weapons.cpp)**: อัปเดตให้รับ `RaceSimulation` / `TrackData`
2. **ชั้น Assets & Renderer**:
   - **[`road_render.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.h)** (สร้างใหม่): นิยาม `Image`, `CourseAssets`, `RoadOverlay`, `RoadRenderer`, และ `present_road_view()`
   - **[`road_assets.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_assets.cpp)**: นิยาม `CourseAssets::load()` สำหรับโหลด PNG/strip, `SIN512.BIN`, `object_sizes`, `minimap_positions`, ค่าเสียง/วิดีโอ/ปุ่มกด
   - **[`road_ground.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ground.h)** / **[`road_ground.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_ground.cpp)**, **[`road_render.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.cpp)**, **[`road_view.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_view.cpp)**: แยกอ่าน `TrackData` + `RaceSimulation` สำหรับตำแหน่ง/โครงสร้างสนาม และ `CourseAssets` + `RoadOverlay` สำหรับกราฟิก/HUD
3. **Scene Shell**:
   - **[`road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp)**: เหลือ `RoadSession` (`sim`, `assets`, `renderer`, `overlay`, `keys`) และวงจร ABI (`enter`, `update`, `leave`, `handle_events`)

## วิธีทำซ้ำและตรวจการแยกชั้น Simulation

```sh
# 1. ทดสอบลิงก์เฉพาะ Simulation + Track แบบ headless (ไม่ลิงก์ -lpng / -lhwy / renderer)
cc -std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Isrc/abi -Isrc/compat -c src/scenes/road/road_physics.c -o /tmp/test_rp.o
c++ -std=c++17 -O2 -Wall -Wextra -Wpedantic -Isrc/abi -Isrc/compat -Isrc/scenes/road \
    /tmp/test_headless_sim.cpp \
    src/scenes/road/road_track.cpp src/scenes/road/road_sim.cpp \
    src/scenes/road/road_course_config.cpp src/scenes/road/road_sim_physics.cpp \
    src/scenes/road/road_ai.cpp src/scenes/road/road_collision.cpp src/scenes/road/road_weapons.cpp \
    /tmp/test_rp.o -lm -o /tmp/test_headless_sim && /tmp/test_headless_sim

# 2. บิลด์และทดสอบเกม native
python3 -B -c "import shutil, subprocess, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-res-'); p = Path(d.name) / 'res'; shutil.copytree('build/native-game/assets', p / 'assets'); shutil.copytree('build/native-game/data', p / 'data'); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-road-sim-render-split
```

## ผลทดสอบที่ตรวจได้

- **Headless Simulation Link Test**: คอมไพล์และลิงก์เฉพาะชั้น simulation โดยไม่มี `-lpng`, `-lhwy`, `road_assets.cpp`, `road_render.cpp`, `road_ground.cpp`, `road_view.cpp`, `road.cpp` รันนับถอยหลังและแข่ง 500 ticks ผ่าน: `lights=4 sprays=25 contacts=2 impacts=2 laps=1 speed=133 progress=19789.3`
- **คอมไพล์ `build/native-game`**: ผ่านโดยไม่มี warning ภายใต้ `-Wall -Wextra -Wpedantic`
- **`verify_source_layout.py`** ([`native-boundary.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-sim-render-split/native-boundary.json), [`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-sim-render-split/routes/report.json), [`scotland.log`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-sim-render-split/routes/scotland.log)):
  - `"pass": true`, `"isolated_build_matches_install": true`
  - **Scotland**: เวลารวม `26.87s`, ช่วงแข่ง `21.66s`, `max_tick: 1110`, `prerace.png` `changed_vga6_pixels: 0`, `track05_matching_windows: 29`, `mixed_engine_ncc: 0.9799`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`

### ภาพจุดตรวจ (320×200)

- [`ready.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-sim-render-split/routes/ready.png)
- [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-sim-render-split/routes/driving.png)
- [`pause.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-sim-render-split/routes/pause.png)
