# 1.4.2 · ประกอบชุดเกมอ้างอิงและชุดบิลด์สำหรับ DOSBox

[แผนข้อ 1.4](MODERN_OS_PORT_1_4_PLAN.md) · [บัญชีบิลด์ข้อ 1.4.1](2026-12-11-modern-os-port-1-4-1-build-audit.md)

รากทดสอบอยู่ที่ `build/phase-1-4-2/reference/` และ `build/phase-1-4-2/candidate/` เมานต์รากที่ต้องการเป็น `C:` แล้วเริ่ม `RALLY.EXE` จาก `C:\WorldRal` ทั้งสองชุดมีไฟล์พาธเดียวกัน 473 ไฟล์ มี 463 ไฟล์ที่ขนาดและ SHA-256 ตรงกัน และต่างกันเฉพาะ EXE 10 พาธตามบัญชีข้อ 1.4.1 [manifest ชุดอ้างอิง](evidence/2026-12-11-modern-os-port-1-4-2/reference.manifest.json) · [manifest ชุดบิลด์](evidence/2026-12-11-modern-os-port-1-4-2/candidate.manifest.json) · [ผลเปรียบเทียบราก](evidence/2026-12-11-modern-os-port-1-4-2/assembly.json)

## อินพุตและวิธีประกอบ

| อินพุต | SHA-256 |
| --- | --- |
| `prepare-world-rally.pyz` | `a57ab9ff777cadb63e8b4316683ed501ab0d4436b28c62488681428601ed369e` |
| `World_Rally_Fever_-_Born_on_the_Road_1996.zip` | `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374` |

ใช้ `.pyz` รุ่นในโครงการปัจจุบัน เมื่อตรวจเนื้อหา zipapp เทียบกับรุ่นที่ใช้ในข้อ 1.1 พบความต่างที่ `runtime/rally` และรายการ runtime ใน `manifest.json` ตัวเตรียมเกมและ payload ของแพตช์ DOS ตรงกัน แฮชของ EXE อ้างอิงทั้ง 10 ไฟล์ที่เตรียมรอบนี้ตรงกับบัญชีข้อ 1.1 [หลักฐานข้อ 1.1](2026-12-05-modern-os-port-1-1.md)

1. คัดลอก `.pyz` เข้า `inbox/` และชี้ชื่อ ZIP ที่เครื่องมือคาดไว้ไปยัง ZIP ต้นทาง เรียกตัวเตรียมให้เขียนชุด WAV ลง `reference/` และตรวจว่า `ROOTS.DIR` ชี้ไป `C:\WorldRal` กับ `C:\wrf\` ตัวเตรียมลบสำเนา `.pyz` ใน inbox หลังสำเร็จ
2. เรียกตัวตรวจข้อ 1.4.1 ให้บิลด์จากไฟล์อ้างอิงชุดนี้สองรอบใน `build/first/` และ `build/repeat/` เทียบแฮชกับผลตรวจรับเดิมก่อนสร้างชุดทดลอง
3. คัดลอกรากเกมเป็น `candidate/` และวางผลบิลด์รอบแรกทับ 10 พาธใต้ `WorldRal/` จากนั้นอ่านไฟล์จากสองรากเพื่อตรวจชุดพาธ ขนาด และ SHA-256 ออก manifest แยกรากและรายงานส่วนต่าง บัญชีของไฟล์ร่วมที่นำมาคำนวณ `shared_inventory_sha256` เป็นอ็อบเจ็กต์ JSON ที่มีพาธเป็นคีย์ และขนาดกับแฮชเป็นค่า คำนวณจากผล `json.dumps(shared, sort_keys=True)` ที่เข้ารหัส UTF-8

รันจากรากโครงการด้วย Python 3.14.10, GCC 16.2.1, GNU Binutils 2.47 และ GNU `cp` ระบุไดเรกทอรีผลลัพธ์ใหม่ สคริปต์ส่งสถานะสำเร็จเมื่อบิลด์ครบและตรวจ manifest ผ่านทั้งสองราก ผลลัพธ์รวมไฟล์ `prepare.log` และผลตรวจบิลด์ที่ `build/report.json` [สคริปต์ประกอบชุด](../tools/decomp/tools/assemble_phase_1_4.py)

```bash
python3 -B tools/decomp/tools/assemble_phase_1_4.py \
  prepare-world-rally.pyz World_Rally_Fever_-_Born_on_the_Road_1996.zip \
  build/phase-1-4-2-repro
```

## ตรวจไฟล์ผ่าน DOSBox

ใช้ DOSBox Staging 0.83.1 (8888e) เมานต์แต่ละรากเป็น `C:` แบบอ่านอย่างเดียว ให้ DOS อ่านครบ 10 พาธจาก manifest แล้วคัดไฟล์ออกผ่านไดรฟ์ `D:` แยกต่างหาก ตรวจ SHA-256 ของไบต์ที่ DOS อ่านได้ พบว่าตรงกับ manifest ครบ 20 จาก 20 รายการ จุดตรวจของขั้นนี้คือพาธและไบต์ที่อ่านได้จาก DOS ซึ่งเป็นอินพุตให้การทดสอบเส้นทางเกมในข้อ 1.4.3 [ผลตรวจพาธจริงใน DOSBox](evidence/2026-12-11-modern-os-port-1-4-2/mount-check.txt)

```bash
set -euo pipefail
out=$(realpath build/phase-1-4-2-repro)
dosbox=$(realpath runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox)
for variant in reference candidate; do
    work="$out/mount-check/$variant"
    manifest="$out/$variant.manifest.json"
    mkdir -p "$work"
    jq -r '.executables[] | "copy " + .dos_path + " D:\\" + (.path | split("/") | last)' "$manifest" \
        | sed 's/$/\r/' > "$work/CHECK.BAT"
    SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy "$dosbox" --noprimaryconf --nolocalconf \
        -c "mount c \"$out/$variant\" -ro" -c "mount d \"$work\"" \
        -c 'd:' -c 'call check.bat' -c exit > "$work/dosbox.log" 2>&1
    jq -r '.executables[] | .sha256 + "  " + (.path | split("/") | last)' "$manifest" \
        | (cd "$work" && sha256sum -c -)
done
```

ทำซ้ำจากไดเรกทอรีว่างอีกครั้งได้ manifest ทั้งสองและ `assembly.json` ตรงกันทุกไบต์ งานปิดข้อ 1.3 ของ SETUP, BIGI, START และ INTRO2 ยังเป็นเงื่อนไขตรวจรับชุดรวม [รายการงานค้างข้อ 1.3](2026-12-11-modern-os-port-1-4-1-build-audit.md#งานที่ยังค้างตามเกณฑ์ข้อ-13)
