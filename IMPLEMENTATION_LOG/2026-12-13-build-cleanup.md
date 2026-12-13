# ล้างผลบิลด์และผลทดลองใน build

13 ธันวาคม 2026 · `detach-dos` · ข้อ 2

ลบผลบิลด์และผลทดลอง 84 รายการระดับบนใน `build/` เหลือชุดติดตั้ง `build/native-game/` และ `build/rally` สำหรับ `run.sh` ใน checkout นี้ ตรวจด้วย `git ls-files -- build` และ `git worktree list` ก่อนลบ รวมถึงตรวจ mount และไฟล์ `.git` ซ้อน ชุด native ประกอบด้วย executable, โมดูล `.so`, ทรัพยากรเกมและเพลง, ไฟล์ผู้เล่น และ manifest ตรวจ SHA-256 ของ executable ทั้งสองและ manifest เทียบก่อนและหลังลบ [ขนาดและ SHA-256](evidence/2026-12-13-build-cleanup/report.json)

ย้าย Git checkout สองชุดออกจาก `build/` ก่อนลบ และเทียบผล `git status --porcelain -z` ก่อนและหลังย้าย

- ใช้ `git worktree move` ย้าย `build/phase-1-4-6-clean` ไปที่ `/home/arme/.codex/worktrees/dos-phase-1-validation/world-rally` ที่ `1c2270d9`
- ย้าย `build/hiscore/git-checkpoint` ไปที่ `/home/arme/Projects/world-rally-checkpoints/hiscore-git-checkpoint` ที่ `8b07d422` และตรวจว่า Git object alternates ยังอ่านได้

`du -s -B1 build` ลดจาก 1,328,478,404,608 เหลือ 116,531,200 ไบต์ (112 MiB เมื่อใช้ `du -sh`) พื้นที่ว่างจาก `df -B1 build` เพิ่มประมาณ 28.6 GB หลังระบบไฟล์คืนพื้นที่ ระบบไฟล์ Btrfs มีบล็อกที่ใช้ร่วมกัน ผลต่างพื้นที่ว่างจึงต่ำกว่าผลต่างของ `du`

## ตรวจการเปิดเกม

เรียก `./build/native-game/rally` สำหรับชุด native และ `./run.sh` สำหรับชุด emulator `./run.sh --version` ได้ `rally 1` และ `./run.sh --step 1.2` อ่าน `ROOTS.DIR` ได้ 22 ไบต์

ตรวจการเปิดเกมจาก `run.sh` ด้วย `verify_x11` ขั้น `3.2` และ `WRF_TRACE=1` เพื่อให้ตัวตรวจอ่านเหตุการณ์หน้าต่างจากโหมดเล่นได้ ตรวจจาก `/proc` ว่าใช้ `build/rally --play WorldRal/RALLY.EXE` และโหลด `libx86emu` จากนั้นเทียบสีพื้นหลังเมนู START จากหน้าต่าง XWayland ที่ 320×200 กับภาพ VGA ที่คาดไว้ แล้วสั่งปิดหน้าต่าง ได้รหัสออก 0 [ผลทดสอบ](evidence/2026-12-13-build-cleanup/emulator.json) · [เฟรมเมนู](evidence/2026-12-13-build-cleanup/emulator-menu.png)

ตัวตรวจ native ใช้สำเนาติดตั้งในโฟลเดอร์ชั่วคราว แล้วเปิด High Scores กลับเมนู ขับที่ Scotland เลี้ยวได้สองทิศทาง กด Pause → Quit กลับเมนู และปิดเกมด้วยสถานะ 0 การเปิด Scotland โดยตรงก็ผ่าน จับเฟรมระหว่างขับจาก XWayland ที่ 320×200 พิกเซล [ผลทดสอบและแฮช](evidence/2026-12-13-build-cleanup/native.json) · [เฟรมขับรถ](evidence/2026-12-13-build-cleanup/driving.png)

รันตัวตรวจ native ซ้ำจากรากโครงการด้วย Python 3 ที่มี Pillow และ NumPy พร้อม X11 หรือ XWayland และ ALSA ตัวตรวจจะสร้างไดเรกทอรีปลายทางเอง

```sh
(
    rally_check=$(mktemp -d)
    trap 'rm -r -- "$rally_check"' EXIT
    python3 -B scripts/verify_native_routes.py build/native-game "$rally_check/routes"
)
```

ถ้าต้องสร้างชุด native ใหม่ ใช้ ZIP เกมเดิมและเก็บทรัพยากรระหว่างประกอบในพื้นที่ชั่วคราว

```sh
(
    set -e
    rally_stage=$(mktemp -d)
    trap 'rm -r -- "$rally_stage"' EXIT
    python3 -B scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip "$rally_stage/assets"
    bash scripts/build_native_game.sh "$rally_stage/assets" build/native-game
)
bash scripts/build_runner.sh
```
