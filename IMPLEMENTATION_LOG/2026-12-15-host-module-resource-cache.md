# ลดการ `dlopen`/`dlclose` ซ้ำด้วย `ModuleCache` และแคชทรัพยากรกลางที่ Host

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

1. เดิม [`module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp) เรียก `dlopen`/`dlsym`/`dlclose` ใหม่ทุกครั้งที่เปลี่ยนฉาก (รวมถึงเปลี่ยนหน้าภายในโมดูลเดียวกัน เช่น `front.so` 6 ครั้ง และ `selection.so` 4 ครั้ง รวม `11` ครั้งต่อ 1 รอบเกม `scotland`)
2. [`module_services.cpp`](file:///home/arme/Projects/world-rally/src/host/module_services.cpp) เปิดไฟล์และอ่านจากดิสก์ใหม่ทุกครั้งที่ฉากเรียก `read_resource` (`1,126` ครั้ง / 525 ไฟล์ใน 1 รอบ โดยไฟล์อย่าง `SETUP.CFG`, `FON16X16.png`, `FONT8X82.png`, `MAP.png` ถูกอ่านซ้ำหลายรอบ)

งานนี้เพิ่ม `ModuleCache` ฝั่ง host เพื่อคง handle ของ `.so` ที่โหลดแล้วตลอด session และเพิ่ม `resource_cache` แบบ in-memory (ขนาดข้อมูล non-audio ทั้งหมด ~`1.07 MiB` จาก 533 ไฟล์) ใน `NativeServices` พร้อม write-through เมื่อเขียนไฟล์เซฟ โดยคง `WRF_SCENE_ABI_V2`, โครงสร้าง `.so`, และ trace contract เดิมไว้ครบถ้วน

## สิ่งที่แก้ไข

1. **[`src/host/module_loader.cpp`](file:///home/arme/Projects/world-rally/src/host/module_loader.cpp)**:
   - เพิ่ม `LibraryCloser`, `LoadedModule`, และ `ModuleCache` เพื่อเก็บคู่ `(handle, wrf_scene_v2*)` แยกตามพาธของ `.so`
   - `ModuleCache::load()` จะเรียก `dlopen` / `dlsym` และตรวจ ABI เฉพาะครั้งแรกที่โหลดแต่ละ `.so` จากนั้นคืน `const wrf_scene_v2*` จากแคชโดยไม่ต้องโหลด/ปิดไลบรารีซ้ำ
   - วาง `ModuleCache modules;` ใน `run_native_module()` ภายใต้ `NativeServices services(root)` เพื่อคลายไลบรารีเมื่อจบโปรแกรม
2. **[`src/host/module_services.h`](file:///home/arme/Projects/world-rally/src/host/module_services.h)** และ **[`src/host/module_services.cpp`](file:///home/arme/Projects/world-rally/src/host/module_services.cpp)**:
   - เพิ่ม `std::unordered_map<std::string, std::vector<std::uint8_t>> resource_cache;` ใน `NativeServices`
   - ใน `NativeServices::read()`: ใช้ `relative.generic_string()` เป็น key ค้นแคช หากยังไม่เคยอ่านจะอ่านไฟล์ทั้งก้อนลงแคชครั้งเดียวแล้วค่อยแบ่งสำเนาตาม `offset`/`capacity` (ไฟล์ที่ไม่มีอยู่จริงยังคงคืน `-2` โดยไม่แคช และยังคงพิมพ์ trace `native_asset_read=`)
   - ใน `NativeServices::write()`: อัปเดต `resource_cache` แบบ write-through หลังเขียนไฟล์เซฟ (`data/SETUP/SETUP.CFG`, `data/HISCORE/HISCORE.DAT`) สำเร็จ

## วิธีทำซ้ำ

```sh
python3 -B -c "import shutil, subprocess, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-res-'); p = Path(d.name) / 'res'; shutil.copytree('build/native-game/assets', p / 'assets'); shutil.copytree('build/native-game/data', p / 'data'); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache
```

## ผลทดสอบที่ตรวจได้

- คอมไพล์ `build/native-game` ผ่านโดยไม่มี warning ภายใต้ `-Wall -Wextra -Wpedantic`
- Unit test แคชชั่วคราว (`resource_cache test passed`): ยืนยันไฟล์ที่ไม่มีจริงคืน `-2`, cache hit หลังลบไฟล์จากดิสก์, chunked read + EOF, และ write-through ของ `SETUP.CFG`
- `verify_source_layout.py` ([`native-boundary.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache/native-boundary.json), [`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache/routes/report.json), [`scotland.log`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache/routes/scotland.log)):
  - `"pass": true`, `"isolated_build_matches_install": true`
  - จำนวน `dlopen` (`native_library=`) ลดจาก **11 ครั้ง → 3 ครั้ง** (`front.so`: 1, `selection.so`: 1, `road.so`: 1) ขณะที่ `module_load=` ยังทำงานครบ 11 ช่วงฉากตามปกติ
  - **Scotland**: เวลารวม `25.63s`, ช่วงแข่ง `20.77s`, `max_tick: 1080`, `prerace.png` `changed_vga6_pixels: 0`, `track05_matching_windows: 23`, `mixed_engine_ncc: 0.9803`, `alsa_underruns: 0`, `alsa_samples_dropped: 0`

### ภาพจุดตรวจ (320×200)

- [`cup.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache/routes/cup.png)
- [`prerace.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache/routes/prerace.png)
- [`ready.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache/routes/ready.png)
- [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-host-module-resource-cache/routes/driving.png)
