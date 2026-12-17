# ตารางเช็กสถานะ Test Cases และผลการ Implement ฝั่ง Native

17 ธันวาคม 2026 · สาขา `gameplay` · ข้อมูลดิบ: [cases.csv](evidence/native-parity-status/cases.csv) · แผนหลัก: [DOSBOX_NATIVE_PARITY_PLAN.md](DOSBOX_NATIVE_PARITY_PLAN.md) · ผลฝั่ง DOSBox: [ข้อ 24](2026-12-16-dosbox-final.md)

เอกสารนี้ใช้เป็นตารางติดตามกลางสำหรับเทียบว่าพฤติกรรมแต่ละชุดที่เก็บหลักฐานจาก DOSBox แล้ว **Implement ใน Native ถึงขั้นไหน** และ **มี Test ตรวจรับระดับใดแล้ว** เพื่อใช้เช็กและอัปเดตสถานะทุกครั้งที่ทำข้อถัดไป

---

## สรุปภาพรวมสถานะปัจจุบัน

- **ความหมายของสถานะ Implement (`impl_status`)**:
  - `DONE`: มีโค้ดใน `src/` ครบตามขอบเขตหลักของข้อนั้นแล้ว
  - `PARTIAL`: มีโค้ดบางส่วน (เช่น จบ `ROAD` แต่ยังไม่ส่งต่อไป `HISORT`/`GOV` หรือยังขาดบางแขนง)
  - `MISSING`: ยังไม่มีฉากหรือกลไกนั้นใน Native
  - `DEFERRED`: เลื่อนไว้ตามแผน (ยังไม่มีอินพุตจอยสติ๊ก)
  - `DOS_ONLY`: งานวินิจฉัยบั๊กของไบนารี DOS หรือ audit หลักฐาน DOSBox ที่ไม่ต้องพอร์ตโค้ด
- **ความหมายของสถานะ Test (`test_status`)**:
  - `PASS`: มีชุดทดสอบอัตโนมัติรันผ่านครบตามขอบเขตของข้อนั้นแล้ว
  - `PARTIAL_PASS`: มีชุดทดสอบรันผ่านแล้วบางส่วน (เช่น ทดสอบบางสนาม/บางเคส ยังไม่ครบทุกเคสในตาราง DOSBox)
  - `UNTESTED`: มีโค้ดบางส่วนหรือทั้งหมดแล้ว แต่ยังไม่มีสคริปต์ทดสอบเทียบพฤติกรรม
  - `UNSUPPORTED`: ยังทดสอบไม่ได้เพราะฟีเจอร์/ฉากยัง `MISSING` หรือ `DEFERRED`
  - `N/A`: รายการ `DOS_ONLY`

| กลุ่มรายการ | จำนวน | `DONE` | `PARTIAL` | `MISSING` | `DEFERRED` | `DOS_ONLY` | `PASS` | `PARTIAL_PASS` | `UNTESTED` | `UNSUPPORTED` | `N/A` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| ระบบ ROAD (`R01`–`R09`) | 9 | 9 | 0 | 0 | 0 | 0 | 9 | 0 | 0 | 0 | 0 |
| รายการ 24 ข้อ (`T01`–`T24`) | 24 | 17 | 0 | 0 | 1 | 6 | 17 | 0 | 0 | 1 | 6 |
| **รวมทั้งหมด** | **33** | **26** | **0** | **0** | **1** | **6** | **26** | **0** | **0** | **1** | **6** |

> นับเฉพาะงานที่ต้อง Implement/Test ฝั่ง Native จริง (หัก `DOS_ONLY` 6 ข้อ ออก เหลือ **27 รายการ**): Implement `DONE` **26/27**, `PARTIAL` **0/27**, `MISSING` **0/27**, `DEFERRED` **1/27** (`T22`); Test `PASS` **26/27** (`R01`–`R09`, `T01`–`T11`, `T17`–`T21`, `T23`), `PARTIAL_PASS` **0/27**, `UNTESTED` **0/27**, `UNSUPPORTED` **1/27** (`T22`)

---

## ตารางที่ 1A: ระบบหลักใน ROAD (`R01`–`R09`)

| ID | หัวข้อ | หลักฐาน DOSBox | Impl | Test | โค้ดและตัวตรวจที่มีใน Native | ช่องว่าง / สิ่งที่ต้องทำต่อ |
| --- | --- | --- | --- | --- | --- | --- |
| `R01` | โหลดสนามและทรัพยากรครบทั้ง 16 สนาม | [สารบัญ](2026-12-14-game-coverage-index.md) | `DONE` | **`PASS`** | [road_course_config.cpp](../src/scenes/road/road_course_config.cpp), [verify_native_gameplay.py](../scripts/verify_native_gameplay.py), [verify_16courses_cups_audio.cpp](evidence/2026-12-17-parity-expansion-1/verify_16courses_cups_audio.cpp) | ขับ X11 แล้ว 5 สนาม และผ่าน headless โหลด/เพลง/ขับ/Pause/LOSE→HISORT ครบทั้ง 16 สนาม ([บันทึกผล](2026-12-17-parity-expansion-1.md)) |
| `R02` | ควบคุมรถ พวงมาลัย `turn_drag` และ Rocket Start/Stall | [1,055 เคส](2026-12-14-road-control-case-catalog.md) | **`DONE`** | **`PASS`** | [road_physics.c](../src/scenes/road/road_physics.c), [road_sim_physics.cpp](../src/scenes/road/road_sim_physics.cpp), [verify_steering_rocket_headless.cpp](evidence/2026-12-15-road-steering-rocket-start/verify_steering_rocket_headless.cpp) | ผ่านครบ 4 ชุดทดสอบ Rocket Start/Stall/`turn_drag`/lateral slide ใน `road_steering_headless` ([Steering/Rocket Start](2026-12-15-road-steering-rocket-start.md) · [ขยายรอบ 2](2026-12-17-parity-expansion-2.md)) |
| `R03` | พื้นผิว สะพาน `LEVEL21` สันเนิน ทางลาด และกระโดด | [56 เป้าหมาย](2026-12-15-road-grid-closure.md) | **`DONE`** | **`PASS`** | [road_sim_physics.cpp](../src/scenes/road/road_sim_physics.cpp), [verify_native_gameplay.py](../scripts/verify_native_gameplay.py), [verify_terrain_headless.cpp](evidence/2026-12-15-road-surface-bridge-jump/verify_terrain_headless.cpp) | ผ่านครบ 6 ชุดทดสอบไหล่ทาง/กระโดด/ทางน้ำ `LEVEL12`/สะพาน `LEVEL21` Kyoto/สันเนิน `LEVEL23`/หลุม `LEVEL03+LEVEL33` และ X11 3 สนาม ([ขยายรอบ 2](2026-12-17-parity-expansion-2.md)) |
| `R04` | กรอบชนวัตถุประจำที่ กำแพง และลำดับชนแถว/ข้ามแถว | [55,269 จุดวาง](2026-12-15-road-contact-matrix.md) | **`DONE`** | **`PASS`** | [road_collision.cpp](../src/scenes/road/road_collision.cpp), [verify_contact_render_audio.cpp](evidence/2026-12-17-parity-expansion-2/verify_contact_render_audio.cpp) | ผ่านโหลดตารางสัมผัสครบ 16 สนาม (`4512 rows / 14034 obstacles`) + `LEVEL22` แถว 9 + ชนกำแพง `>=0x1000` + ชน/เลี่ยงวัตถุคงที่ + ลำดับชนแถว/ข้ามแถว ([ขยายรอบ 2](2026-12-17-parity-expansion-2.md)) |
| `R05` | วัตถุเคลื่อนที่ คู่แข่ง และวิถีหลังชน (แกะ/ถัง/ชิ้นส่วน) | [447 จุดเริ่ม](2026-12-15-road-moving-rivals.md) | **`DONE`** | **`PASS`** | [road_moving.cpp](../src/scenes/road/road_moving.cpp), [verify_native_gameplay.py](../scripts/verify_native_gameplay.py), [verify_moving_collision_headless.cpp](evidence/2026-12-15-road-moving-collision/verify_moving_collision_headless.cpp) | ผ่านครบ 6 ชุดทดสอบขอบชน/`low_launch LEVEL12`/ถังไถล `Utah 2`/ชิ้นส่วน 8 ชิ้น `LEVEL32`/stuck recovery `>=16t`/AI ชน AI และ `Hawaii` X11 ([ขยายรอบ 2](2026-12-17-parity-expansion-2.md)) |
| `R06` | กล่องโบนัส อาวุธ ไอเท็ม รับซ้ำ และใช้แล้วรับใหม่ | [ใช้แล้วรับใหม่](2026-12-15-road-use-refill.md) | **`DONE`** | **`PASS`** | [road_weapons.cpp](../src/scenes/road/road_weapons.cpp), [verify_native_gameplay.py](../scripts/verify_native_gameplay.py), [verify_weapons_bonus_headless.cpp](evidence/2026-12-15-road-weapons-bonus/verify_weapons_bonus_headless.cpp) | ผ่านครบ 7 ชุดทดสอบเก็บกล่อง/ข้ามชนิด 2/เก็บซ้ำเฟรมเดียว/cooldown/อาวุธ `0..6`/คิว AI 35t และ `Scotland` X11 ([ขยายรอบ 2](2026-12-17-parity-expansion-2.md)) |
| `R07` | คู่แข่ง AI การปรับเพซ/rubber-banding และคิวไอเท็ม AI | [1,712 เคส AI](2026-12-15-road-ai-coverage.md) | **`DONE`** | **`PASS`** | [road_ai.cpp](../src/scenes/road/road_ai.cpp), [AI Pace](2026-12-15-road-ai-pace.md), [verify_ai_pace_headless.cpp](evidence/2026-12-15-road-ai-pace/verify_ai_pace_headless.cpp) | ผ่านครบ 4 ชุดทดสอบ `init_opponents`/rubber-banding/smooth accel-decel/racing line+overtaking+`Tokyo` pack ([ขยายรอบ 2](2026-12-17-parity-expansion-2.md)) |
| `R08` | นับรอบ เส้นชัย และส่งผลแข่ง 219 ไบต์ไป `HISORT`/`GOV` | [48 ชุดจบรอบ](2026-12-15-road-lap-finish.md) | **`DONE`** | **`PASS`** | [road.cpp](../src/scenes/road/road.cpp), [post_race.c](../src/scenes/selection/post_race.c), [ROAD](2026-12-17-road-lifecycle.md) · [GOV](2026-12-17-post-race-gov.md) · [ขยายรอบ 1](2026-12-17-parity-expansion-1.md) | ครบ `race_ticks`/`finish_rank`/`best_lap`, 3-car gate, `wrf_race_result_v2`, ส่งต่อครบ 16 สนาม และผลแข่งถ้วยต่อเนื่อง 16 ด่าน ([verify_16courses_cups_audio.cpp](evidence/2026-12-17-parity-expansion-1/verify_16courses_cups_audio.cpp)) |
| `R09` | เรนเดอร์สนาม พาเลต SIMD และเสียง SFX/BGM/ALSA | [SIMD](2026-12-15-highway-simd.md) · [SFX/ALSA](2026-12-15-road-sfx-and-audio-latency.md) | **`DONE`** | **`PASS`** | [road_render.cpp](../src/scenes/road/road_render.cpp), [simd_blit.cpp](../src/scenes/common/simd_blit.cpp), [native_mixer.cpp](../src/host/native_mixer.cpp), [verify_contact_render_audio.cpp](evidence/2026-12-17-parity-expansion-2/verify_contact_render_audio.cpp) | ผ่านครบ Highway SIMD (`AVX2`) เทียบสเกลาร์ทุกความยาว, เรนเดอร์พื้นผิว/ไม่พื้นผิว `320×200`, `NativeMixer` capture PCM (`2342 samples`) และ `verify_native_routes.py`/`verify_native_gameplay.py` ([ขยายรอบ 2](2026-12-17-parity-expansion-2.md)) |

---

## ตารางที่ 1B: รายการ 24 ข้อจากแผน DOSBox → Native (`T01`–`T24`)

| ID | ข้อ | หัวข้อ | หลักฐาน DOSBox | Impl | Test | สถานะใน Native / ช่องว่าง |
| --- | --- | --- | --- | --- | --- | --- |
| `T01` | 1 | พักเกม (`CONTINUE`), ยอมแพ้ (`LOSE`) และออก (`QUIT`) | [50 เคส](2026-12-15-road-pause-resume-quit.md) | **`DONE`** | **`PASS`** | [road.cpp](../src/scenes/road/road.cpp), [post_race.c](../src/scenes/selection/post_race.c) ครบ `CONTINUE`/`LOSE`/`QUIT` + Esc guard `<70` + `LOSE → HISORT` ครบทั้ง 16 สนาม ([GOV](2026-12-17-post-race-gov.md) · [ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T02` | 2 | `START → GOV` ในถ้วย Rookie (`LEVEL00` Scotland) | [3 รอบเต็ม](2026-12-15-menu-to-finish.md) | **`DONE`** | **`PASS`** | ผ่านสาย `START → CUP → DRIVER → NAME → PRERACE → ROAD → HISORT → GOV` บน X11 และทดสอบถ้วย Rookie 4 สนามต่อเนื่องถึง `WINNER` / `HISCORE.DAT` ([GOV](2026-12-17-post-race-gov.md) · [ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T03` | 3 | `GOV` คะแนนถ้วย `CONTINUE` และการตัดสินผลหลังแข่ง | [35 แถว GOV](2026-12-15-gov-post-race.md) | **`DONE`** | **`PASS`** | [post_race.c](../src/scenes/selection/post_race.c) ครบ `HISORT`, `GOV_RANK` (`3/2/1`), `CONTINUE` rollback + 4 ทางออก `GAME OVER`, `FINAL` tie-break, `WINNER` + `SETUP.CFG[0x39]` และเล่นจบ 4 ถ้วยต่อเนื่อง 16 ด่าน ([GOV](2026-12-17-post-race-gov.md) · [ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T04` | 4 | ปลดล็อกถ้วย 16 สถานะ × 4 ถ้วย และเปิดเกมใหม่ | [64 คู่สถานะ](2026-12-16-cup-restart.md) | **`DONE`** | **`PASS`** | [selection.c](../src/scenes/selection/selection.c) ผ่านครบ 64 คู่ (`0x00..0x0F × 4 ถ้วย`) + เครดิต `{1,2,3,3}` + `winner` / `cup not available` + สูตร `rftoscana` ใน RAM ([verify_post_race_headless.c](evidence/2026-12-17-post-race-gov/verify_post_race_headless.c)) |
| `T05` | 5 | ฉากจบและ `CREDITS` หลังชนะ Pro | [37 เคส](2026-12-16-credits.md) | **`DONE`** | **`PASS`** | [front_credits.c](../src/scenes/front/front_credits.c) + `Pro WINNER → CREDITS → START` ครบ 4 ช่วง (33t/700t/64t) ([บันทึกผล](2026-12-17-credits-rolling-attract.md)) |
| `T06` | 6 | เดโม `ROLLING` (หมดเวลา 700, วนสนาม, ออกด้วยปุ่ม) | [28 เคส](2026-12-16-rolling.md) | **`DONE`** | **`PASS`** | [road.cpp](../src/scenes/road/road.cpp) รับ `WRF_SCENE_ROLLING` (AI 8 คัน + `DEMONSTRATION` + เฟดออก 100t/3500t) ([บันทึกผล](2026-12-17-credits-rolling-attract.md)) |
| `T07` | 7 | ฉากเปิด `BIGI` (7 ช่วง กดข้าม และปล่อยจบเอง) | [28 เคส](2026-12-16-bigi-intro.md) | **`DONE`** | **`PASS`** | [front_bigi.c](../src/scenes/front/front_bigi.c) ผ่านครบปล่อยจบเอง 7 ช่วง + เพลง track `19/0` + กดข้าม `Enter/Space/Escape` → `START` ([ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T08` | 8 | โลโก้เปิดเกม `FADE` และ `SPLIT` | [28 เคส](2026-12-16-logo-intro.md) | **`DONE`** | **`PASS`** | [front.c](../src/scenes/front/front.c) ผ่านครบ `FADE` (`542t`/กดข้าม 3 ปุ่ม → `SPLIT`) และ `SPLIT` (ปล่อยจบ/กดข้าม → `BIGI`) ([ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T09` | 9 | `SETUP` การบันทึก ยกเลิก และเปิดเกมใหม่ | [26 เคส](2026-12-16-setup-restart.md) | **`DONE`** | **`PASS`** | [front_setup.c](../src/scenes/front/front_setup.c) ผ่าน Save/Reload/Cancel สำหรับ Define Keyboard + `FRENCH.LNG` + `BE.KB` + เสียง + กราฟิก ([ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T10` | 10 | `QUIT` จาก `START` และออกเกมด้วย exit code 0 | [26 เคส](2026-12-16-quit-dos.md) | `DONE` | **`PASS`** | [front.c](../src/scenes/front/front.c); ผ่าน `verify_native_routes.py` และ `verify_keybind.py` (`exit=0`) |
| `T11` | 11 | วงจรเดโมอัตโนมัติเมื่อปล่อย `START` 700 หน่วย | [6 เส้นทาง](2026-12-16-attract-cycle.md) | **`DONE`** | **`PASS`** | [front.c](../src/scenes/front/front.c) ครบ 700-tick idle timer + วน `ROLLING (02/03/13) → HISCORE → BIGI → START` ([บันทึกผล](2026-12-17-credits-rolling-attract.md)) |
| `T12` | 12 | วินิจฉัย `ROLLING` คืน status 32 ใน DOSBox | [34 รอบ](2026-12-16-rolling-status32.md) | `DOS_ONLY` | `N/A` | บั๊กเฉพาะ DOS IRQ7 ซ้อน; มิกเซอร์ Native ไม่มี IRQ ซ้อน |
| `T13` | 13 | วินิจฉัย `ROLLING` อ่านเสียง Engine เกินช่วงใน DOSBox | [23 รอบ](2026-12-16-rolling-reads.md) | `DOS_ONLY` | `N/A` | พฤติกรรมเฉพาะ mixer เกม DOS เดิม |
| `T14` | 14 | วินิจฉัยตัวผสมเสียง `ROAD` ใน Scotland บน DOSBox | [15 รอบ](2026-12-16-road-mixer.md) | `DOS_ONLY` | `N/A` | พฤติกรรมเฉพาะ mixer เกม DOS เดิม |
| `T15` | 15 | วินิจฉัยเกมล้มใน `LEVEL32` บน DOSBox (`0xFF5AF784`) | [12 รอบ](2026-12-16-level32-mixer.md) | `DOS_ONLY` | `N/A` | บั๊กเฉพาะ mixer DOS; Native โหลดและขับ `LEVEL32` ได้ไม่ล้ม |
| `T16` | 16 | ตรวจความครอบคลุม DOSBox รอบแรก | [สรุปข้อ 16](2026-12-16-dosbox-coverage.md) | `DOS_ONLY` | `N/A` | งาน audit อ้างอิงฝั่ง DOSBox |
| `T17` | 17 | เปลี่ยนปุ่ม `Accelerate = C` ใน `SETUP` → Save/Cancel → เปิดใหม่ → ขับ Scotland | [แผนข้อ 17](2026-12-16-dosbox-coverage.md#ทางเรียกและช่องว่างที่ยังต้องเก็บ) | **`DONE`** | **`PASS`** | ปิดงานแล้ว 17 ธ.ค. 2026 ([บันทึกผล](2026-12-17-native-setup-keybind.md) · [verify_keybind.py](evidence/2026-12-17-native-setup-keybind/verify_keybind.py)) ผ่าน 4/4 กรณี + `--with-hiscore` |
| `T18` | 18 | `START → GOV` ใน Amateur (Tokyo), Pro-Am (Utah), Pro (France) | [7 รอบเต็ม](2026-12-16-menu-cups.md) | **`DONE`** | **`PASS`** | ครบปลดล็อก `CUP` 64 คู่ + เล่นจบ 4 ถ้วยต่อเนื่อง 16 ด่านถึง `GOV` (`FINAL`/`WINNER`/`CREDITS`) และ `HISCORE.DAT` ([GOV](2026-12-17-post-race-gov.md) · [ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T19` | 19 | หมดเวลาตามธรรมชาติ 42,000 ticks ใน Scotland → `NOT RANKED` | [9 ครั้ง](2026-12-16-road-timeout.md) | **`DONE`** | **`PASS`** | ครบเกณฑ์ `42,000` ticks + `YOU LOSE!` + `race_result` (`total_ticks=0`, คง `best_lap`) + `HISORT` อัปเดต `best_lap` + `NOT RANKED` บน `GOV` ([ROAD](2026-12-17-road-lifecycle.md) · [GOV](2026-12-17-post-race-gov.md)) |
| `T20` | 20 | ภาพ HUD และเอฟเฟกต์ใน Scotland | [40 เคส](2026-12-16-road-hud-events.md) | **`DONE`** | **`PASS`** | [road_render.cpp](../src/scenes/road/road_render.cpp) ครบไฟออกตัว, บูสต์, โล่กะพริบขาว `127` สลับปกติ, เลขรอบและแบนเนอร์ ([บันทึกผล](2026-12-17-road-hud-ai-rare.md)) |
| `T21` | 21 | เสียงแข่ง Scotland (เพลง เครื่องยนต์ ไฟ รับ/ใช้ของ ชน พัก) | [69 รายการ](2026-12-16-road-audio-events.md) | **`DONE`** | **`PASS`** | ครบ `TRACK05` (`vol 64/0`), เครื่องยนต์ + pause mute, ไฟออกตัว, เบรก/เลี้ยว/หยุดสกิด และเหตุการณ์เก็บ/ใช้/เตือน AI/กระโดด/จบรอบแบบ headless ([ขยายรอบ 1](2026-12-17-parity-expansion-1.md)) |
| `T22` | 22 | การควบคุมและขับจริงด้วย Joystick ใน Native | [ข้อ 22](2026-12-16-joystick-native.md) | `DEFERRED` | `UNSUPPORTED` | ยังไม่มีอินพุตจอยสติ๊กฝั่งโฮสต์; `SETUP` แสดง `no_joystick` |
| `T23` | 23 | พฤติกรรม AI และไอเท็มกรณีหายาก / ขอบตาราง 256 ช่อง | [46 เคส](2026-12-16-road-ai-rare.md) | **`DONE`** | **`PASS`** | [road_weapons.cpp](../src/scenes/road/road_weapons.cpp) ผ่าน `single4/busy4/retry4/owner4/busy7/cd1/cd48/cd0` + คิว AI + 26 เคสความจุ `256` ([บันทึกผล](2026-12-17-road-hud-ai-rare.md)) |
| `T24` | 24 | สรุปภาพรวมและช่องว่างสุดท้ายฝั่ง DOSBox | [สรุปข้อ 24](2026-12-16-dosbox-final.md) | `DOS_ONLY` | `N/A` | งาน audit อ้างอิงฝั่ง DOSBox |

---

## ตารางที่ 2: ความครอบคลุมตาม 16 ขั้นของ `RALLY.EXE` เทียบโมดูล Native

อ้างอิงลำดับฉากจาก [scene_ids.h](../src/abi/scene_ids.h) และ [module_loader.cpp](../src/host/module_loader.cpp#L21-L31) เทียบ [ตาราง RALLY.EXE](2026-12-14-game-coverage-index.md#ตารางฉากที่-rally-เรียก):

| ขั้น DOS | โปรแกรม DOS | โมดูล / Scene ID ใน Native | Impl | Test | หมายเหตุ |
| ---: | --- | --- | --- | --- | --- |
| 0 | `ROAD.EXE` | `road.so` (`WRF_SCENE_ROAD`) | **`DONE`** | **`PASS`** | ขับ/พัก/`CONTINUE`/`QUIT`/`LOSE` ครบ 16 สนาม, หมดเวลา 42,000 ticks, 3-car gate, `wrf_race_result_v2`, และส่งต่อ `WRF_SCENE_HISORT` |
| 1 | `START/START.EXE` | `front.so` (`WRF_SCENE_START`) | **`DONE`** | **`PASS`** | เมนู 4 ตัวเลือก + ออกเกม + idle timer 700 ticks วน `ROLLING → HISCORE → BIGI` |
| 2 | `SETUP/SETUP.EXE` | `front.so` (`WRF_SCENE_SETUP`) | **`DONE`** | **`PASS`** | ผ่าน `Define Keyboard`, `FRENCH.LNG`, `BE.KB`, Sound, Graphics Save/Reload/Cancel (จอยแยกไว้ที่ `T22`) |
| 3 | `GO/INTRO2.EXE` | `selection.so` (`WRF_SCENE_CUP/DRIVER/NAME`) | **`DONE`** | **`PASS`** | ครบ 4 ถ้วย × 4 สนาม + `SETUP.CFG[0x39]` ปลดล็อกถ้วย + สูตร `rftoscana` + เครดิตรายถ้วย `{1,2,3,3}` |
| 4 | `GO/BOINK.EXE` | `selection.so` (`WRF_SCENE_PRERACE`) | **`DONE`** | **`PASS`** | แสดงครบทั้ง 10 พื้นหลัง `INT*.png` และผ่านเข้าด่านครบทั้ง 16 สนามใน `verify_16courses_cups_audio.cpp` |
| 5 | `BIGI/BIGI.EXE` | `front.so` (`WRF_SCENE_BIGI`) | **`DONE`** | **`PASS`** | ครบปล่อยจบเอง 7 ช่วง + เพลง track `19/0` + กดข้าม 3 ปุ่ม |
| 6 | `GO/GOV.EXE` | `selection.so` (`WRF_SCENE_GOV`) | **`DONE`** | **`PASS`** | ครบ `RANK` (`3/2/1`), `CONTINUE`, `FINAL` tie-break, `WINNER` (`SETUP.CFG[0x39]`), `GAME OVER` และ 4 ถ้วย 16 ด่าน |
| 7 | `CREDITS/CREDITS.EXE` | `front.so` (`WRF_SCENE_CREDITS`) | **`DONE`** | **`PASS`** | ฉากจบและรายชื่อหลังชนะ Pro (`scroll/33t grayscale/700t THE END/64t fade`) |
| 8 | `LOGO/SPLIT.EXE` | `front.so` (`WRF_SCENE_SPLIT`) | **`DONE`** | **`PASS`** | ผ่านทั้งปล่อยจบเองและกดข้าม → `BIGI` |
| 9–10 | `LOGO/FADE.EXE` | `front.so` (`WRF_SCENE_FADE`) | **`DONE`** | **`PASS`** | ผ่านทั้งปล่อยจบเอง (`542t`) และกดข้าม 3 ปุ่ม (`LOGO0` → `LOGO1` → `SPLIT`) |
| 11 | `HISCORE/HISORT.EXE` | `selection.so` (`WRF_SCENE_HISORT`) | **`DONE`** | **`PASS`** | อัปเดต `HISCORE.DAT` (Top-3 + Best Lap แม้ `total_ticks=0`) ครบ 16 สนาม แล้วส่งต่อ `WRF_SCENE_GOV` |
| 12 | `HISCORE/HISCORE.EXE` | `front.so` (`WRF_SCENE_HISCORE`) | `DONE` | `PASS` | ผ่าน [verify_front_scores.py](../scripts/verify_front_scores.py) และ `verify_native_routes.py --with-hiscore` (เข้าจากเมนู; ทางเดโมยังไม่เชื่อม) |
| 13 | `ROLLING.EXE` | `road.so` (`WRF_SCENE_ROLLING`) | **`DONE`** | **`PASS`** | ฉากเดโม AI 8 คัน + `DEMONSTRATION` เมื่อปล่อยเมนู `START` 700 ticks (`LEVEL02/03/13`) |
| 14–15 | `TRACKER/SCINIT/SCUNINIT.EXE` | *(ไม่พบในชุดติดตั้ง)* | `DOS_ONLY` | `N/A` | ใช้เสียง `.ogg`/`.wav` ผ่าน `native_mixer.cpp` แทน |

---

## ตารางที่ 3: ความครอบคลุมรายสนามทั้ง 16 สนามใน Native

| รหัสแผนที่ | ถ้วย.สนาม | ชื่อใน Native | Track | โหลด/ขับ/เรนเดอร์ (ขั้นพื้นฐาน) | ทดสอบ X11 gameplay ล่าสุด | ยังขาดเทียบ DOSBox |
| --- | --- | --- | ---: | --- | --- | --- |
| `LEVEL00` | 1.1 | Scotland | 5 | `DONE` | `verify_native_routes.py` + `verify_native_gameplay.py` (โบนัส) + `verify_keybind.py` | จบ 4 รอบ → `GOV`, หมดเวลา 42,000 ticks, `LOSE`, HUD 40 เคส, Audio 69 รายการ |
| `LEVEL01` | 1.2 | Rio | 11 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | จบ 4 รอบ X11, ชนวัตถุ/เนิน |
| `LEVEL02` | 1.3 | France | 3 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | จบ 5 รอบ X11, แกะเด้ง 3 ครั้ง |
| `LEVEL03` | 1.4 | New York | 4 | `DONE` | `verify_native_gameplay.py` (กระโดด + เบรก) | จบ 5 รอบ X11, matrix ชน |
| `LEVEL10` | 2.1 | Tokyo | 2 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | เส้นทาง `START → GOV` (`T18`) |
| `LEVEL11` | 2.2 | Utah | 7 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | จบ 5 รอบ X11, คิว AI เพิ่มวัตถุ |
| `LEVEL12` | 2.3 | Scotland 2 | 5 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | ตกสันเนินแถว 236 (`R03`) |
| `LEVEL13` | 2.4 | Hawaii | 6 | `DONE` | `verify_native_gameplay.py` (ชนวัตถุเคลื่อนที่) | ชนร่วมผู้เล่น/AI เฟรม 324, ขอบโบนัส `10804` |
| `LEVEL20` | 3.1 | Utah 2 | 7 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | เส้นทาง `START → GOV` (`T18`), ถังไถล |
| `LEVEL21` | 3.2 | Kyoto | 8 | `DONE` | `verify_native_gameplay.py` (กระโดด + เบรก) | สะพานจาก `OBJ` และกรอบสัมผัส `OBJS21` |
| `LEVEL22` | 3.3 | Hawaii 2 | 6 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | ลำดับวัตถุแถว 9 |
| `LEVEL23` | 3.4 | Italy | 9 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | เกณฑ์ตกสันเนิน `458751/458752` |
| `LEVEL30` | 4.1 | France 2 | 3 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | เส้นทาง `START → GOV` (`T18`), ใช้แล้วรับใหม่ 5 ชนิด |
| `LEVEL31` | 4.2 | Kyoto 2 | 8 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | ทางลาดขวาแถว 180–203 |
| `LEVEL32` | 4.3 | New York 2 | 4 | `DONE` | *(ยังไม่มีใน `verify_native_gameplay.py`)* | พูลวัตถุสูง (`170`) |
| `LEVEL33` | 4.4 | Himalayas | 10 | `DONE` | `verify_native_gameplay.py` (กระโดด + เบรก) | จบ 5 รอบ X11 |

---

## ลำดับงานแนะนำ (Implement + Test ทีละรอบ)

1. **สร้างฉากหลังแข่งและระบบถ้วย (`T03`, `T04`, `T02`, `T18`, ปิด `R08` & `T19` ปลายทาง)**: Implement `HISORT` (อัปเดต `HISCORE.DAT` จาก `race_result`) และ `GOV` (ตารางคะแนน `RANK` / `FINAL RANK`, `NOT RANKED`, `CONTINUE`, ตัดสินชนะถ้วย, บันทึกบิตปลดล็อกถ้วยใน `SETUP.CFG`) พร้อมเทสต์เส้นทาง `START → GOV` ทั้ง 4 ถ้วย
2. **สร้าง `CREDITS` (`T05`) และ `ROLLING` + วงจรเดโม (`T06`, `T11`)**: เชื่อมจาก `GOV` หลังชนะ Pro เข้า `CREDITS` และเชื่อม idle timer จาก `START` เข้า `ROLLING → HISCORE → BIGI` พร้อมเทสต์
3. **ขยายชุดเทสต์ Parity ของระบบที่มีโค้ดแล้ว (`T09`, `T07`, `T08`, `T20`, `T21`, `R02`–`R07`, `T23`)**: ทำสคริปต์ตรวจ `SETUP` ครบหมวด (ภาษา/ผังคีย์/กราฟิก/เสียง), `BIGI`/`FADE`/`SPLIT` timing, `ROAD` HUD 40 เคส, Audio 69 รายการ และชุดเทียบ matrix/boundary 16 สนาม
4. **งานที่เลื่อนไว้ (`T22`)**: เพิ่มการรองรับและทดสอบจอยสติ๊กเมื่อพร้อมทำฝั่งอินพุตโฮสต์
