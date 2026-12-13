# รวมโฟลเดอร์ที่ราก checkout

13 ธันวาคม 2026 · `detach-dos` · ฐาน `5c8c38f8`

ราก checkout ลดจาก 10 เหลือ 6 โฟลเดอร์ โดยรวม `native/`, `runner/` และ `shared/` ใต้ `src/` ย้ายงานถอดโค้ดไป `tools/decomp/` และย้ายคู่มือไป `IMPLEMENTATION_LOG/docs/` ปรับพาธ include และสคริปต์บิลด์ native ตัวรันอ้างอิง และตัวตรวจที่คัดลอกแหล่งซอร์สไปไดเรกทอรีชั่วคราว รวมถึงลิงก์ในคู่มือและบันทึก

## ตรวจซ้ำ

เรียกจากราก checkout ใช้ Python ที่มี Pillow และ NumPy สำหรับตัวตรวจเส้นทาง native ใช้ X11 หรือ XWayland และทรัพยากรเกมเดิมใน `game/`

```sh
out=$(mktemp -d)
./scripts/run_native.py --version
python3 -B scripts/verify_native_routes.py build/native-game "$out/native"
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-13-native-dos-boundary/check_native_boundary.py build/native-game
./game/dosbox/run.sh
python3 -B scripts/verify_re_knowledge_docs.py --phase 4
bash scripts/build_prepare_bundle.sh "$out/reference.pyz"
cmp "$out/reference.pyz" tools/prepare-world-rally/prepare-world-rally.pyz
```

รอบแรกของบิลด์ native หยุดที่ตัวแปร shell ที่อ้างพาธผิดระหว่างย้ายซอร์ส หลังแก้พาธไปยัง `src/native/` แล้ว ตัวเปิดคำสั่งเดียวเตรียมและบิลด์ผ่าน ตัวตรวจบิลด์จากต้นไม้ซอร์ส native แบบแยกได้ ELF ตรงกับชุดติดตั้ง

เส้นทาง native ผ่าน High Scores และขับที่ Scotland จนกด Quit ตัวเรียก DOSBox เปิดจาก working directory `/tmp` ถึงเมนู START และปิดด้วยรหัส 0 ตัวตรวจคู่มือตรวจ 88 ลิงก์ใน 9 หน้า ชุดอ้างอิงที่บิลด์ซ้ำตรงกับ zipapp เดิมทุกไบต์ เครื่องมือที่ย้ายไป `tools/decomp/` ตรวจ RALLY dispatch ได้ 252 กรณี และตัวตรวจภาพอ่าน RAW 8 ไฟล์กับ PAR 14 ไฟล์ได้ทั้งบนโฮสต์และ DOSBox

[ผลตรวจ](evidence/2026-12-13-compact-root/report.json) · [ภาพ 320×200 ขณะขับ native](evidence/2026-12-13-compact-root/native-driving.png) · [ภาพ 320×200 เมนู DOSBox](evidence/2026-12-13-compact-root/dosbox-menu.png)
