# เร่งความเร็วการเรนเดอร์บน CPU ด้วย Google Highway (`libhwy`)

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

ระหว่างโฟกัสความถูกต้องของเกมเพลย์ก่อนย้ายไปใช้ SDL/GPU โค้ดฝั่ง native ยังใช้ CPU วาดเฟรม 320×200 (8-bit indexed) และส่งขึ้นหน้าต่าง X11 ผ่านการเรียก `XPutPixel` วน 64,000 ครั้งต่อเฟรม จึงนำ **Google Highway (`libhwy` 1.4.0)** มาช่วยงานลูปพิกเซลที่คุ้มค่าด้วย dynamic dispatch (`HWY_DYNAMIC_DISPATCH`) เพื่อให้ไบนารีเดียวรองรับทั้ง x86-64 (`AVX2`/`SSE4`/`SSE2`), ARM64 (`NEON`/`SVE`), RISC-V (`RVV`) และ `SCALAR` โดยคงผลลัพธ์ทุกพิกเซลตรงเดิม 100%

## สิ่งที่สร้างและแก้ไข

1. **[`src/scenes/common/simd_blit.h`](file:///home/arme/Projects/world-rally/src/scenes/common/simd_blit.h)** และ **[`src/scenes/common/simd_blit.cpp`](file:///home/arme/Projects/world-rally/src/scenes/common/simd_blit.cpp)** (สร้างใหม่)
   - ใช้ `hwy/foreach_target.h` + `HWY_EXPORT` + `HWY_DYNAMIC_DISPATCH` พร้อม wrapper `extern "C"` ให้เรียกใช้ได้ทั้งจาก C11 (`front.so`, `selection.so`) และ C++17 (`rally`, `road.so`):
     - `wrf_simd_blit_masked_u8()`: คัดลอกพิกเซลที่ไม่เป็น `0` (`IfThenElse(Ne(s, zero), s, cur)`)
     - `wrf_simd_blend_sky_u8()`: ผสมท้องฟ้าหน้า/หลัง (`IfThenElse(Ne(f, zero), f, b)`)
     - `wrf_simd_palette_u8_to_u32()`: แปลงดัชนี 8-bit ผ่านตารางสี 256 ช่องเป็น 32-bit (`PromoteTo` + `GatherIndex`)
     - `wrf_simd_target_name()`: คืนชื่อ target ที่ Highway เลือกใช้ตอนรัน
2. **[`src/host/native_frontend.cpp`](file:///home/arme/Projects/world-rally/src/host/native_frontend.cpp)** (`DrawWindow::paint`)
   - เมื่อ `XImage` เป็น `ZPixmap` 32-bit ที่มี `byte_order` ตรงกับโฮสต์และ `bytes_per_line % 4 == 0` ให้แปลงดัชนีเป็นพิกเซล 32-bit ลงบัฟเฟอร์โดยตรงผ่าน `wrf_simd_palette_u8_to_u32()` แทน `XPutPixel` ทีละจุด (คงลูป `XPutPixel` เดิมเป็น fallback กรณี format อื่น)
3. **[`src/scenes/front/front_bigi.c`](file:///home/arme/Projects/world-rally/src/scenes/front/front_bigi.c)** (`par`) และ **[`src/scenes/selection/selection.c`](file:///home/arme/Projects/world-rally/src/scenes/selection/selection.c)** (`blit`)
   - ใช้ `wrf_simd_blit_masked_u8()` วาดเลเยอร์/สไปรต์ 1:1 ทีละแถวหลังตัดขอบ (clip)
4. **[`src/scenes/road/road_render.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_render.cpp)** (`stamp`, `background`)
   - `stamp()`: วาดสไปรต์ HUD/เอฟเฟคด้วย `wrf_simd_blit_masked_u8()`
   - `background()`: แยกสแกนไลน์เป็นช่วงต่อเนื่องก่อน wrap รอบขอบภาพแล้วผสมด้วย `wrf_simd_blend_sky_u8()`
5. **[`src/scenes/road/road_view.cpp`](file:///home/arme/Projects/world-rally/src/scenes/road/road_view.cpp)** (`present_road_view`)
   - หา `[min_col, max_col]` ของอาร์เรย์ `column` แล้วเพิ่ม fast path สำหรับแถวภายในที่ไม่เกินขอบจอ เพื่ออ่านพิกเซลโดยไม่ต้องหาร `% width` 61,440 ครั้งต่อเฟรม
6. **[`scripts/build_native_host.sh`](file:///home/arme/Projects/world-rally/scripts/build_native_host.sh)**, **[`scripts/build_native_game.sh`](file:///home/arme/Projects/world-rally/scripts/build_native_game.sh)**, **[`README.md`](file:///home/arme/Projects/world-rally/README.md)**
   - คอมไพล์ `simd_blit.cpp` ด้วย `-DHWY_SHARED_DEFINE` และลิงก์ `-lhwy` เข้า `rally`, `front.so`, `selection.so`, `road.so`

### การทดลองที่วัดแล้วตัดออก (`SpriteZRow`)

ระหว่างทดลองได้ลองเขียนเคอร์เนล `wrf_simd_sprite_zrow` สำหรับสไปรต์ที่มีการสเกลพร้อม Z-buffer ใน `road_render.cpp` แต่ผลการวัดบน Intel Core Ultra 7 255H (`AVX2`) พบว่าช้ากว่าสเกลาร์ ~2.4× (`68.486 us/frame` เทียบกับสเกลาร์ `28.070 us/frame`) เนื่องจาก AVX2 ไม่มีคำสั่ง gather สำหรับ 8-bit ทำให้ต้องวนอ้างอิง `src_row[xs[i + k]]` ลงสแต็กบัฟเฟอร์ก่อนโหลดเป็นเวกเตอร์และติด store-to-load forwarding stall จึงถอด `SpriteZRow` ออกและคง `sprite()` เป็นลูปสเกลาร์ไว้เหมือนเดิม

## ผลทดสอบและความเร็ว

### Parity และ Microbenchmark (64,000 พิกเซล = 1 เฟรม 320×200, เฉลี่ยจาก 5,000 รอบ)

- Active runtime target (`wrf_simd_target_name()`): **`AVX2`**
- Parity check เทียบสเกลาร์ทุกความยาวขอบเขต (`0, 1, 3, 7, 8, 15, 16, 17, 31, 32, 33, 63, 64, 319, 320, 64000`) และ offset ไม่จัดแนว `0..3`: **`PASS`** (ตรงกัน 100% ทุกบิต)

| เคอร์เนล | Scalar (`us/frame`) | Google Highway `AVX2` (`us/frame`) | เร็วขึ้น |
| --- | ---: | ---: | ---: |
| `palette_u8_to_u32` (ไม่รวมค่า `XPutPixel`) | 17.743 | 9.231 | **1.92×** |
| `blend_sky_u8` | 18.135 | 2.113 | **8.58×** |
| `blit_masked_u8` | 14.027 | 1.346 | **10.42×** |

### วิธีทำซ้ำ

```sh
python3 -B -c "import shutil, subprocess, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-res-'); p = Path(d.name) / 'res'; shutil.copytree('build/native-game/assets', p / 'assets'); shutil.copytree('build/native-game/data', p / 'data'); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game
python3 -B scripts/verify_front_scores.py build/native-game
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-highway-simd
```

### ผลตรวจชุดเกมหลังแก้ล่าสุด

- `check_native_boundary.py`: ผ่าน (`"isolated_build_matches_install": true`, `libhwy.so.1` ลิงก์เข้า `rally` และโมดูล `.so` ทั้ง 3 ตัว, ไม่มีสัญลักษณ์ DOS)
- `verify_front_scores.py`: ผ่าน (`"truncated_and_invalid_rows": "passed"`)
- `verify_source_layout.py` ([`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-highway-simd/routes/report.json)): `"pass": true`
  - **High Scores**: `track16_exact_samples: 22222`, `alsa_samples_dropped: 0`
  - **Scotland**: `track05_matching_windows: 22` (`track05_match_span_seconds: 16.75`), `mixed_engine_ncc: 0.9847`, `alsa_samples_dropped: 0`
  - **ความตรงพิกเซลเทียบก่อนใส่ SIMD** ([`report.json` เดิม](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-convert-audio-ogg-wav/routes/report.json)): `rgb_sha256` ของเฟรม `start`, `returned-down`, `returned-up`, `high-scores`, `prerace`, และ `ready` ตรงกันทั้งหมด

### ภาพจุดตรวจ (320×200)

- [`start.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-highway-simd/routes/start.png)
- [`high-scores.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-highway-simd/routes/high-scores.png)
- [`prerace.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-highway-simd/routes/prerace.png)
- [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-highway-simd/routes/driving.png)
