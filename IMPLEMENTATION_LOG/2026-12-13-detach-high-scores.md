# เฟส 1 ข้อ 1.3 · กด Esc สั้นจาก High Scores กลับเมนู

ทดสอบบน Linux x86-64, X11/XWayland, ALSA และ libx86emu 3.7-2.1 ใช้คำสั่งเปิดเกมปกติ `wrf-runner --play WorldRal/RALLY.EXE` เลือก HIGH SCORES แล้วกลับ START ด้วย Esc 250 มิลลิวินาที ปุ่มลงและขึ้นต้องยังเลื่อนแถบในเมนูได้หลังกลับทุกครั้ง

## ปัญหาที่ทำซ้ำได้

ก่อนแก้ ชุดเกม C เปิด HISCORE และอ่านตารางคะแนน 512 ไบต์ (`bytes=200` ใน trace เป็นเลขฐานสิบหก) ภาพตารางปรากฏ แต่ไม่มี `x11_hiscore_presented=1` หลังส่ง Esc ผ่าน X11 ตัวรันหยุดที่ `860:251df6 reason=2` ด้วยรหัส 1 โดยยังไม่กลับ START ชุดทดลองเดิมที่เปิดรับคีย์ได้พบอีกกรณีหนึ่ง เมื่อ make และ break เกิดระหว่างการอ่านแป้นสองรอบ ค่าปุ่มขณะเกมอ่านเป็นศูนย์ทั้งสองรอบ [เหตุการณ์ก่อนแก้](evidence/2026-12-13-detach-high-scores/before.json) · [trace ก่อนแก้](evidence/2026-12-13-detach-high-scores/before.trace.gz)

## จุดที่แก้ใน runner

ตำแหน่งในตารางเป็น offset จากฐาน object ของ LE ในหน่วยความจำหลังโหลด

| จุดสังเกต | ชุดอ้างอิง | ชุดที่บิลด์จาก C |
| --- | --- | --- |
| START ติ๊กเมนู | `0x231e1` | `0x4fe70` |
| HISCORE หลังคัดลอกเฟรม VGA | `0x4e5d7` หลัง REP MOVSD | `0x150fcb` หลังกลับจาก hiscore_present |
| เทียบ KEY_DOWN[Esc] กับศูนย์ | `0x45b1a` | `0x150cce` |
| JE หลังคำสั่งเทียบ | `0x45b21` | `0x150cd5` |
| เริ่มเส้นทางออกของเกม | `0x45b23` | `0x150cd7` |

- ตอนเข้า HISCORE ตัวรันตรวจไบต์คำสั่งที่ทางเข้าฉากและจุดอ่านปุ่มเพื่อเลือกตำแหน่งให้ตรงกับ EXE เมื่อเฟรม VGA Mode 13h ขนาด 320×200 มีภาพและพาเลตแล้ว จึงเปิดรับเหตุการณ์คีย์ของฉาก
- เมื่อ guest อ่าน scan code ของ Esc กด (`01`) ที่พอร์ต `0x60` ให้จำการกดหนึ่งครั้งในสถานะของ HISCORE ตัวควบคุมคีย์ยังส่งรหัสปล่อย (`81`) เข้าเกมตามเวลา เมื่อถึง JE หลังการเทียบ KEY_DOWN ให้เคลียร์ ZF ถ้ามีเหตุการณ์รออยู่ แล้วใช้เหตุการณ์นั้นให้หมดในรอบเดียว เกมจึงดำเนินการเฟด ออกจาก HISCORE และส่งต่อให้ RALLY เอง การเข้าสู่ HISCORE ครั้งใหม่เริ่มด้วยสถานะว่าง
- START ของชุด C ใช้จุดติ๊กเมนูที่ตรวจจากไบต์ของ JMP เพื่ออ่านตัวเลือกและปุ่มขึ้นลง ตัวตรวจติดตามการเลือกเพียงครั้งเดียวต่อการยืนยันหนึ่งฉาก ใช้ภาพจากพื้นที่วาดของหน้าต่างเทียบก่อนเข้าและหลังกลับ [แพตช์ของข้อ 1.3](evidence/2026-12-13-detach-high-scores/runner.patch.gz) · [ซอร์ส runner](../runner/protected_mode.cpp) · [ตัวอัปเดตฉากคะแนน](../decomp/src/dos/hiscore_scene.c)

## ทำซ้ำจาก checkout

ใช้ Python 3 โดยติดตั้ง NumPy สำหรับการตรวจเสียงของชุดอ้างอิง มี X11, ALSA, โปรแกรม `xprop`, `parec` และเครื่องมือบิลด์ C/C++ ของโครงการ ต้องมี ZIP ของเกมที่ตรงกับแฮชในบัญชีอินพุต รันจากรากโปรเจกต์ใน Bash ดังนี้

```sh
mkdir -p build
out=$(mktemp -d "$PWD/build/high-scores.XXXXXX")
py=${WRF_TEST_PYTHON:-python3}
bash scripts/build_runner.sh "$out/wrf-runner"
"$py" -B decomp/tools/assemble_phase_1_4.py prepare-world-rally.pyz \
    World_Rally_Fever_-_Born_on_the_Road_1996.zip "$out/assembly"
fixture="$PWD/IMPLEMENTATION_LOG/evidence/2026-12-11-modern-os-port-1-4-3/inputs"
for role in reference candidate; do
    mkdir -p "$out/play/$role"
    cp -a --reflink=auto "$out/assembly/$role/WorldRal" "$out/play/$role/"
    ln -s "$out/assembly/$role/wrf" "$out/play/$role/wrf"
    cp "$fixture/HISCORE.DAT" "$out/play/$role/WorldRal/HISCORE/HISCORE.DAT"
    cmp "$fixture/SETUP.CFG" "$out/play/$role/WorldRal/SETUP/SETUP.CFG"
done
evidence=IMPLEMENTATION_LOG/evidence/2026-12-13-detach-high-scores
"$py" -B "$evidence/verify_scores.py" "$out/wrf-runner" "$out/play/candidate" "$out/scores"
"$py" -B scripts/verify_runner.py --runner "$out/wrf-runner" --game-root "$out/play/reference" \
    --step 3.12 --output "$out/stock"
```

ตัวประกอบสร้างเกม 10 EXE ซ้ำสองรอบและเทียบแฮช มีไฟล์ร่วมที่ตรงกัน 463 ไฟล์ ไฟล์คะแนนที่เติมให้ทั้งสองชุดมี SHA-256 `31b3508515226ba2d22a8cc3ce87c085bc84808e6615797461c42dd1c2fa1073` [อินพุตและผลประกอบ](evidence/2026-12-13-detach-high-scores/assembly.json) · [แฮชชุด C](evidence/2026-12-13-detach-high-scores/candidate.manifest.json) · [แฮชชุดอ้างอิง](evidence/2026-12-13-detach-high-scores/reference.manifest.json)

## ผลตรวจ

- ตัวตรวจส่งคีย์ผ่าน X11 ให้เกมที่เปิดตามปกติ ใช้ระยะห่างระหว่างรอบอ่านล่าสุดเป็นตัวกำหนดจังหวะเริ่มกดที่ 5%, 50% และ 90% ตรวจจาก trace ว่ามี make, break, การเข้าเส้นทางออก และการคืนสถานะให้ RALLY อย่างละครั้งต่อการเข้าตาราง พร้อมตรวจ SHA-256 ของภาพเมนูทั้งเฟรมหลังกลับ หลังลง และหลังขึ้น เทียบกับตำแหน่งเดียวกันก่อนเข้า ภาพคะแนนต้องมีหัวตารางสีทองและตัวอักษรอันดับสีเขียวครบสี่ช่อง [ตัวตรวจ](evidence/2026-12-13-detach-high-scores/verify_scores.py)
- บิลด์ใน workspace ที่รวมตัววาดแบบแยกเธรด (`7884797e5be2c13526714917448a2627180fc30e18f69d237eec92dd16f7e3ed`) ผ่านสามรอบ วัดการกดได้ 250.2 มิลลิวินาทีทั้งสามรอบ รอบที่ 1 และ 3 ปล่อยก่อนเกมอ่าน และรอบที่ 2 เกมอ่านทันขณะยังกด แต่ละรอบอ่าน HISCORE.DAT 512 ไบต์, FLG_TILE.RAW 8,992 ไบต์, PORT16.RAW 4,384 ไบต์ และอ่านถึงข้อมูลตัวอย่างเสียงใน TRACK16 [ผลชุดทำงาน](evidence/2026-12-13-detach-high-scores/working-result.json) · [trace](evidence/2026-12-13-detach-high-scores/working.trace.gz)
- บิลด์ที่แยกเฉพาะข้อ 1.3 สำหรับ modern-os-port (`7a74441619a1585e6aa428f77515067d32a6c16fb1aedb679f30847d6c7987db`) ผ่านชุดอ้างอิงเดิม `--step 3.12` ทั้งการกลับจาก High Scores, เมนูว่างสองรอบ และเส้นทางขับพร้อมเสียง ตรวจพบเพลงและเสียงเครื่องยนต์ใน PCM และจับคู่สัญญาณจากอุปกรณ์ได้ 86 ช่วง ALSA รายงาน underrun และ dropped เป็นศูนย์ [ผลชุดอ้างอิง](evidence/2026-12-13-detach-high-scores/reference-3.12.log) · [trace คีย์และเมนู](evidence/2026-12-13-detach-high-scores/reference-menu.trace.gz) · [รายงานเสียง](evidence/2026-12-13-detach-high-scores/reference-3.12.json)
- ชุด C บน runner ที่ส่งขึ้น modern-os-port ผ่านทั้งสามจังหวะในโปรเซสเดียว วัดระยะกดได้ 250.2, 250.3, 250.2 มิลลิวินาทีตามลำดับ มี 2 รอบที่เกมอ่านหลังปล่อยคีย์แล้ว ภาพเมนูหลังกลับตรงกับภาพก่อนเข้าครบ 64,000 พิกเซลทั้งสามครั้ง [ผลชุด C](evidence/2026-12-13-detach-high-scores/candidate-result.json) · [trace เต็ม](evidence/2026-12-13-detach-high-scores/candidate.trace.gz)

จุดจับภาพอยู่หลังเฟดจนหัวตาราง Rookie อ่านได้ ก่อนส่ง Esc ในการเข้าครั้งแรก และหลัง START วาดตัวเลือกแรกอีกครั้ง [High Scores 320×200](evidence/2026-12-13-detach-high-scores/high-scores.png) · [เมนูหลัง Esc 320×200](evidence/2026-12-13-detach-high-scores/returned-menu.png)
