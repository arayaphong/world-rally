# แปลงไฟล์ BGM ของเกม native เป็น `.ogg` และ SFX เป็น `.wav`

วันที่: 2026-12-15

## ปัญหาและเป้าหมาย

เดิมชุดเกม native เก็บไฟล์เพลงประกอบ (BGM / CD audio) เป็น 44.1 kHz stereo PCM16 `.WAV` ขนาดรวม `109,942,108` ไบต์ (~105 MiB) และเก็บเสียงเอฟเฟคในไฟล์ Amiga module `.MOD` (`EXTRA.MOD` และ `ENGLAND.MOD` ใต้ `assets/SPL/`) ขนาดรวม `281,594` ไบต์ (~275 KiB) โดยตัวมิกเซอร์โฮสต์ [`native_mixer.cpp`](file:///home/arme/Projects/world-rally/src/host/native_mixer.cpp) อ่านไฟล์ `.WAV` และพาร์สโครงสร้าง `.MOD` โดยตรง

งานนี้เปลี่ยนทรัพยากรเสียงฝั่ง native เป็นรูปแบบมาตรฐานที่เล็กลงและแยกใช้รายไฟล์:
- **BGM (`assets/MUSIC/`)**: เข้ารหัส `TRACK05`, `TRACK12`, `TRACK15`, `TRACK16`, `TRACK19` เป็น **Ogg Vorbis (`.ogg`)** ความถี่ 44100 Hz stereo ผ่าน `ffmpeg -c:a libvorbis -q:a 5` และถอดรหัสสตรีมในตัวรันด้วย `libvorbisfile`
- **SFX (`assets/SFX/`)**: แตกเฉพาะ 12 เสียงที่ฉาก native เรียกใช้จริงจาก `EXTRA.MOD` และ `ENGLAND.MOD` ออกเป็นไฟล์ **`.wav` (RIFF WAVE 8-bit unsigned mono PCM)** พร้อมเขียน RIFF chunk `smpl` เก็บช่วงวนซ้ำของเสียงเครื่องยนต์ (`engine.wav`: `dwStart = 46`, `dwEnd = 12391` inclusive → `repeat = 46`, `end = 12392`)
- **ขอบเขตที่ไม่แตะ**: ไม่แก้ไขโค้ดฉากใน `src/scenes/`, ABI ใน `src/abi/module_abi.h`, เครื่องมือใน `tools/decomp/` และยังคง fallback สำหรับ `.WAV`/`.MOD` ใน `scripts/verify_no_cd.py` เพื่อให้การตรวจฝั่ง DOSBox ทำงานต่อได้

## สิ่งที่สร้างและแก้ไข

1. **[`scripts/audio_convert.py`](file:///home/arme/Projects/world-rally/scripts/audio_convert.py)** (สร้างใหม่)
   - กำหนดตารางเสียง `EXTRA_SFX` (7 เสียง) และ `ENGLAND_SFX` (5 เสียง)
   - `encode_wav_u8()` แปลง 8-bit signed PCM (`-128..127`) เป็น 8-bit unsigned PCM (`0..255`) ลง RIFF WAVE พร้อม chunk `smpl` 60 ไบต์เมื่อมีจุดวนซ้ำ
   - `extract_mod_sfx()` พาร์ส header `M.K.` ของ `.MOD` ตรวจความถูกต้องของ order table / loop bounds แล้วสกัดเฉพาะเสียงที่ใช้
   - `wav_to_ogg()` เรียก `ffmpeg -y -v error -i <wav> -map_metadata -1 -c:a libvorbis -q:a 5 <ogg>`
   - `decode_ogg_pcm16()` และ `expected_ogg_mono_pcm()` ถอดรหัสผ่าน `libvorbisfile.so.3` (via `ctypes`) สำหรับชุดทดสอบเทียบ PCM ให้ตรงสูตรเดียวกับ `NativeMixer`
2. **[`scripts/prepare_native_resources.py`](file:///home/arme/Projects/world-rally/scripts/prepare_native_resources.py)**
   - แปลงแทร็กที่ `rip()` สกัดมาเป็น `assets/MUSIC/TRACKxx.ogg` แทนการวาง `.WAV`
   - อ่าน `EXTRA.MOD` และ `ENGLAND.MOD` จากอิมเมจแผ่นในหน่วยความจำเพื่อแตกไฟล์ลง `assets/SFX/*.wav` โดยไม่คัดลอกไฟล์ `.MOD` ลงชุดทรัพยากร native
3. **[`scripts/package_front.py`](file:///home/arme/Projects/world-rally/scripts/package_front.py)**, **[`scripts/package_selection.py`](file:///home/arme/Projects/world-rally/scripts/package_selection.py)**, **[`scripts/package_road.py`](file:///home/arme/Projects/world-rally/scripts/package_road.py)**
   - แทนที่รายการ `TRACK*.WAV` และ `assets/SPL/*.MOD` ด้วย `TRACK*.ogg` และรายการไฟล์ `assets/SFX/*.wav` ของแต่ละโมดูล
4. **[`scripts/build_native_host.sh`](file:///home/arme/Projects/world-rally/scripts/build_native_host.sh)**, **[`src/host/native_mixer.h`](file:///home/arme/Projects/world-rally/src/host/native_mixer.h)**, **[`src/host/native_mixer.cpp`](file:///home/arme/Projects/world-rally/src/host/native_mixer.cpp)**
   - ลิงก์ `-lvorbisfile` เข้า `rally`
   - เปลี่ยนสตรีมเพลงใน `NativeMixer` จาก `std::ifstream wav` เป็น `OggVorbis_File ogg` (`ov_fopen`, `ov_info`, `ov_pcm_total`, `ov_read`, `ov_clear` ใน destructor) โดยคงการตัดท้ายเพลง `trim = (number == 19) ? 0 : 88200` stereo frames และสูตร downsample 44100→22222 Hz เดิม
   - แทน `load_instruments(bool)` ด้วย `load_sample(slot, filename)` ที่อ่าน RIFF `fmt ` (PCM 1ch 8-bit), แปลง `data` กลับเป็น 8-bit signed PCM (`byte - 128`), และอ่าน RIFF `smpl` (`dwStart` ที่ offset `+44`, `dwEnd` ที่ offset `+48`) สำหรับลูปเสียง
5. **[`scripts/verify_native_routes.py`](file:///home/arme/Projects/world-rally/scripts/verify_native_routes.py)**, **[`scripts/verify_no_cd.py`](file:///home/arme/Projects/world-rally/scripts/verify_no_cd.py)**, **[`README.md`](file:///home/arme/Projects/world-rally/README.md)**
   - อัปเดตการตรวจ PCM แรกของ `TRACK16` ให้ถอดรหัสจาก `assets/MUSIC/TRACK16.ogg`
   - เพิ่มทางเลือกใน `wave_reference()` และ `engine_sample()` ให้อ่านจาก `assets/MUSIC/TRACK05.ogg` และ `assets/SFX/engine.wav` เมื่อมีอยู่ (และคงเส้นทาง `.WAV`/`.MOD` เดิมสำหรับ DOSBox)
   - เพิ่ม `ffmpeg` และ `libvorbis (vorbisfile)` ในข้อกำหนดการบิลด์ของ `README.md`

### ปัญหาที่พบระหว่างทดลองและวิธีแก้

1. **RIFF `smpl` loop chunk offset**: ในการรันทดสอบ `verify_source_layout.py` ครั้งแรก [`find_engine()`](file:///home/arme/Projects/world-rally/scripts/verify_no_cd.py#L251) คืนค่า NCC เพียง `0.5513` (เกณฑ์ ≥ `0.77`) เพราะ `NativeMixer::load_sample()` อ่าน `dwStart`/`dwEnd` ของ `SampleLoop` ใน chunk `smpl` ที่ offset `+36`/`+40` แทนที่จะเป็น `+44`/`+48` (เนื่องจากหัว header `smpl` ยาว 36 ไบต์และ 8 ไบต์แรกของ `SampleLoop` คือ `dwIdentifier` และ `dwType`) ทำให้ `loop_start = 0, loop_end = 1` และเสียงเครื่องยนต์วนแค่ตัวอย่างแรกค่าเดียว จึงแก้ไข offset เป็น `+44` และ `+48` ใน [`native_mixer.cpp`](file:///home/arme/Projects/world-rally/src/host/native_mixer.cpp#L132-L133)
2. **ดัชนีเครื่องดนตรีของ `car_impact.wav`**: เดิม `ENGLAND_SFX` ใน [`audio_convert.py`](file:///home/arme/Projects/world-rally/scripts/audio_convert.py) สกัด instrument `23` (`Collect Weapon`, 4,262 ตัวอย่าง) แทนที่จะเป็น `10` (`Crash other car`, 2,846 ตัวอย่าง) ตามค่า `WRF_ROAD_CAR_IMPACT = 10` ใน [`module_abi.h`](file:///home/arme/Projects/world-rally/src/abi/module_abi.h#L55) จึงแก้ไขเป็น `(10, "assets/SFX/car_impact.wav", 8447)` และบิลด์ชุดทรัพยากรใหม่ทั้งหมด

## รายการไฟล์เสียงและขนาดก่อน/หลัง

### BGM (`assets/MUSIC/`)

| ไฟล์ใหม่ | ขนาด `.ogg` (ไบต์) | ขนาดชุด `.WAV` เดิม |
| --- | ---: | ---: |
| `assets/MUSIC/TRACK05.ogg` | 5,899,690 | รวมทั้ง 5 ไฟล์: |
| `assets/MUSIC/TRACK12.ogg` | 3,363,099 | `109,942,108` ไบต์ |
| `assets/MUSIC/TRACK15.ogg` | 46,779 | |
| `assets/MUSIC/TRACK16.ogg` | 1,123,127 | |
| `assets/MUSIC/TRACK19.ogg` | 491,569 | |
| **รวมทั้งหมด** | **10,924,264** | **ลดลง 90.06%** |

### SFX (`assets/SFX/`)

| ไฟล์ใหม่ | ต้นทาง `.MOD` | ขนาด (ไบต์) | หมายเหตุ |
| --- | --- | ---: | --- |
| `assets/SFX/menu_click.wav` | `EXTRA.MOD` inst 1 | 1,202 | 10432 Hz, ไม่วน |
| `assets/SFX/menu_select.wav` | `EXTRA.MOD` inst 2 | 5,356 | 10432 Hz, ไม่วน |
| `assets/SFX/select_appear.wav` | `EXTRA.MOD` inst 3 | 5,148 | 10644 Hz, ไม่วน |
| `assets/SFX/select_whoosh.wav` | `EXTRA.MOD` inst 4 | 11,296 | 10644 Hz, ไม่วน |
| `assets/SFX/select_move.wav` | `EXTRA.MOD` inst 5 | 2,586 | 10644 Hz, ไม่วน |
| `assets/SFX/select_confirm.wav` | `EXTRA.MOD` inst 6 | 5,338 | 10644 Hz, ไม่วน |
| `assets/SFX/select_bounce.wav` | `EXTRA.MOD` inst 7 | 3,376 | 8447 Hz, ไม่วน |
| `assets/SFX/engine_startup.wav` | `ENGLAND.MOD` inst 1 | 12,958 | 8363 Hz, ไม่วน |
| `assets/SFX/engine.wav` | `ENGLAND.MOD` inst 2 | 12,506 | 8363 Hz, `smpl` loop `46..12391` |
| `assets/SFX/car_impact.wav` | `ENGLAND.MOD` inst 10 | 2,890 | 8447 Hz (`Crash other car`), ไม่วน |
| `assets/SFX/countdown_red.wav` | `ENGLAND.MOD` inst 30 | 2,920 | 8363 Hz, ไม่วน |
| `assets/SFX/countdown_green.wav` | `ENGLAND.MOD` inst 31 | 5,132 | 8363 Hz, ไม่วน |
| **รวมทั้งหมด** | `EXTRA.MOD` + `ENGLAND.MOD` | **70,708** | เดิม `281,594` ไบต์ (**ลดลง 74.89%**) |

## วิธีทำซ้ำ

```sh
python3 -B -c "import subprocess, sys, tempfile; from pathlib import Path; d = tempfile.TemporaryDirectory(prefix='wrf-prep-'); p = Path(d.name) / 'assets'; subprocess.run([sys.executable, '-B', 'scripts/prepare_native_resources.py', 'game/World_Rally_Fever_-_Born_on_the_Road_1996.zip', str(p)], check=True); subprocess.run(['bash', 'scripts/build_native_game.sh', str(p), 'build/native-game'], check=True); d.cleanup()"
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game
python3 -B scripts/verify_front_scores.py build/native-game
/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 -B scripts/verify_source_layout.py build/native-game IMPLEMENTATION_LOG/evidence/2026-12-15-convert-audio-ogg-wav
```

## ผลทดสอบที่ตรวจได้

- โครงสร้าง `build/native-game/assets/`: มี `.ogg` 5 ไฟล์ใน `assets/MUSIC/` (`10,924,264` ไบต์) และ `.wav` 12 ไฟล์ใน `assets/SFX/` (`70,708` ไบต์), ไม่มีไฟล์ `.MOD`, ไม่มี `MUSIC/*.WAV`, และไม่มีโฟลเดอร์ `assets/SPL/`
- `check_native_boundary.py`: ผ่าน (`"isolated_build_matches_install": true`, `"data_only_input_files": 550`, `"file_count": 555`, `rally` ลิงก์ `libvorbisfile.so.3` โดยไม่มีสัญลักษณ์ DOS)
- `verify_front_scores.py`: ผ่าน (`"truncated_and_invalid_rows": "passed"`)
- `verify_source_layout.py` ([`report.json`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-convert-audio-ogg-wav/routes/report.json)): `"pass": true`
  - **High Scores**: `track16_exact_samples: 22222` (ตรงไบต์ต่อไบต์กับ PCM ที่ถอดจาก `TRACK16.ogg`), `alsa_samples_accepted: 110698`, `alsa_samples_dropped: 0`, โหลด `assets/MUSIC/TRACK16.ogg`, `TRACK19.ogg`, `assets/SFX/menu_click.wav`, `menu_select.wav`
  - **Scotland**: `track05_matching_windows: 20` (`track05_match_span_seconds: 16.5`, `track05_window_ncc_median: 0.3876`), `mixed_engine_ncc: 0.9781` (`engine_pitch_hz: 9743.4`, `joint_window_start_seconds: 17.7777`), `alsa_samples_accepted: 569115`, `alsa_samples_dropped: 0`, โหลดครบ `TRACK05.ogg`, `TRACK12.ogg`, `TRACK15.ogg`, `TRACK19.ogg` และ SFX `.wav` ทั้งหมดที่ใช้ในเส้นทางนี้

### ภาพจุดตรวจ (320×200)

- หน้า START: [`start.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-convert-audio-ogg-wav/routes/start.png)
- หน้า High Scores (`TRACK16.ogg`): [`high-scores.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-convert-audio-ogg-wav/routes/high-scores.png)
- ฉากขับรถ Scotland (`TRACK05.ogg` + `engine.wav` + `car_impact.wav`): [`driving.png`](file:///home/arme/Projects/world-rally/IMPLEMENTATION_LOG/evidence/2026-12-15-convert-audio-ogg-wav/routes/driving.png)
