# ตำแหน่ง LZEXE ในชุดเกม

4 ธันวาคม 2026 · คำค้น LZEXE 0.91, LZ91, FADE.EXE, WorldRal, wrf, ZIP

สำรวจหัว MZ ของไฟล์ `.EXE` และ `.COM` ใน `WorldRal/` 16 ไฟล์ ใน `wrf/` 20 ไฟล์ และโปรแกรมเกมใน ZIP ต้นทาง 15 ไฟล์ ผลตรงกันว่ามีโปรแกรมที่ใช้ LZEXE เพียง `FADE.EXE` สองสำเนาในชุดแตกแล้วคือ `WorldRal/LOGO/FADE.EXE` กับ `wrf/LOGO/FADE.EXE` สำเนาใน ZIP อยู่ที่ `WorldRal/LOGO/FADE.EXE` ทั้งสามมี SHA-256 `21812675bf6ccecc6265e24d53bb0f8924b09c2713cc1c28b6390a8e4f9c5abd` และลายเซ็น `LZ91` ที่ file offset `0x1C` คำสั่ง `file` จำแนกทั้งสองสำเนาที่แตกแล้วว่าเป็น LZEXE 0.91

ในทางเปิดเกม RALLY ขั้น 10 เรียกสำเนาใต้ `C:\WorldRal\LOGO\FADE.EXE` ตัวรันมีทางตรวจ stub ใน `check_fade_unpack()` ที่ `run_fade()` เรียกก่อนเริ่มรันฉาก [จุดโหลดและจุดเข้าหลังคลาย](2026-12-03-runner-phase-2-1-2.md) · [ตัวรัน FADE](../src/runner/protected_mode.cpp)

```sh
rg --files WorldRal wrf -0 | xargs -0 file -- | rg 'LZEXE'
sha256sum WorldRal/LOGO/FADE.EXE wrf/LOGO/FADE.EXE
unzip -p World_Rally_Fever_-_Born_on_the_Road_1996.zip WorldRal/LOGO/FADE.EXE | sha256sum
od -An -tc -j 0x1c -N 4 WorldRal/LOGO/FADE.EXE
```
