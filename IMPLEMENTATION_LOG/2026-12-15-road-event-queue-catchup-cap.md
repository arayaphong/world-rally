# เพิ่ม `RaceEvent` Queue ใน `Race::step()` และจำกัดรอบ Catch-Up Loop ใน `road.cpp`

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

1. เดิมใน [`road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp) การแจ้งเหตุการณ์ระหว่างแข่งกระจัดกระจายอยู่สองฝั่ง: `Race::step()` เรียก `std::fprintf` ตรงๆ สำหรับ `road_bump` / `road_contact` ขณะที่ `update()` ต้องคอยเทียบสถานะก่อนและหลัง `race.step()` เองเพื่อหาจังหวะ `road_car_impact`, `road_spray`, และไฟนับถอยหลัง ซึ่งอาจพลาดเหตุการณ์หากมีการรันหลาย tick ในเฟรมเดียวหรือตอนเพิ่มอาวุธ/ไอเทมในอนาคต
2. ลูป catch-up `while (next_tick <= now)` ใน `update()` ยังไม่มีเพดานจำนวน tick สูงสุด (spiral-of-death cap) หากระบบค้างหรือหยุดชั่วคราว ลูปฟิสิกส์จะไล่รันย้อนหลังไม่จำกัด

งานนี้แยกเหตุการณ์จำลองออกจาก side effects (เสียง/trace) ด้วย `RaceEvent` queue บน `scotland::Race` และใส่เพดาน `max_catchup_ticks = 5` โดยคงพฤติกรรมเกม เสียง และรูปแบบข้อความ `WRF_TRACE` เดิมไว้ทั้งหมด

## สิ่งที่แก้ไข

1. **[`src/scenes/road/road.h`](file:///home/arme/Projects/world-rally/src/scenes/road/road.h)**
   - เพิ่ม `enum class RaceEventKind : uint8_t` ประกอบด้วย `countdown_light`, `car_impact`, `track_contact`, `bump`, `tyre_spray`, `lap_advance`, และ `weapon_pickup` (เตรียมไว้สำหรับระบบไอเทม)
   - เพิ่ม `struct RaceEvent` และสมาชิก `std::vector<RaceEvent> events;` ใน `struct Race`
2. **[`src/scenes/road/road.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road.cpp)**
   - ใน `Race::step()`: นำการเรียก `std::fprintf` ออกทั้งหมด แล้วดัน `RaceEvent` เข้า `events` เมื่อเกิดไฟนับถอยหลัง (`countdown_light`), กระแทกเนิน (`bump`), ชนวัตถุ/รถ (`track_contact`), เปลี่ยนสถานะฝุ่น/น้ำของผู้เล่น (`tyre_spray`), ขึ้นรอบใหม่ของผู้เล่น (`lap_advance`), และเริ่มแอนิเมชันชนรถ (`car_impact`)
   - เพิ่มฟังก์ชัน `handle_events(const wrf_host_v2* host, Race& race)` เพื่อย้าย `events` ออกมาประมวลผลการเล่นเสียง (`host->play_effect`) และพิมพ์ `WRF_TRACE` ตามลำดับเหตุการณ์ที่เกิดขึ้นจริงในแต่ละ tick
   - ใน `update()`: จำกัดลูป catch-up ด้วย `constexpr int max_catchup_ticks = 5;` และรีเซ็ต `next_tick = now + tick_period;` เมื่อยังมี backlog ค้างเกินเพดานเพื่อกันอาการ spiral-of-death

## วิธีทำซ้ำ

```sh
python3 -B -c "import shutil, subprocess, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-res-'); p = Path(d.name) / 'res'; shutil.copytree('build/native-game/assets', p / 'assets'); shutil.copytree('build/native-game/data', p / 'data'); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game
python3 -B scripts/verify_front_scores.py build/native-game
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-road-event-queue-catchup-cap
```

## ผลทดสอบที่ตรวจได้

- คอมไพล์ `build/native-game` ผ่านโดยไม่มี warning ภายใต้ `-Wall -Wextra -Wpedantic`
- เทส headless (`Race::step()` 600 ticks จากท้ายแถวกริด `player = 7`, driver `id = 0` บนข้อมูล `build/native-game`): `events` เก็บครบทั้ง `red=3`, `green=1`, `spray=30`, `contact=3`, `impact=3`, `lap=1`
- `check_native_boundary.py`: ผ่าน (`"isolated_build_matches_install": true`)
- `verify_front_scores.py`: ผ่าน (`"truncated_and_invalid_rows": "passed"`)
- `verify_source_layout.py` ([`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-event-queue-catchup-cap/routes/report.json), [`scotland.log`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-event-queue-catchup-cap/routes/scotland.log)): `"pass": true`
  - **Event traces ใน `scotland.log`**: พบครบ `road_ready` (1), `road_first_red` (1), `road_green` (1), `road_spray` (49), `road_contact` (2), `road_car_impact` (2), `native_effect=10` (2), `road_state` (24), `road_pause` (1), `road_quit` (1)
  - **High Scores**: `track16_exact_samples: 22222`, `alsa_samples_dropped: 0`
  - **Scotland**: `track05_matching_windows: 23`, `mixed_engine_ncc: 0.9796`, `alsa_samples_dropped: 0`

### ภาพจุดตรวจ (320×200)

- [`ready.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-event-queue-catchup-cap/routes/ready.png)
- [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-event-queue-catchup-cap/routes/driving.png)
- [`pause.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-road-event-queue-catchup-cap/routes/pause.png)
