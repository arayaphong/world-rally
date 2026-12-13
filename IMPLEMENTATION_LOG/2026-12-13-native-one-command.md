# ทางเปิด native และ DOSBox แยกกัน

13 ธันวาคม 2026 · `detach-dos`

- `./scripts/run_native.py` สกัดข้อมูลจาก `game/World_Rally_Fever_-_Born_on_the_Road_1996.zip` ลงพื้นที่ชั่วคราว สร้างชุด `build/native-game/` ย้ายไฟล์บิลด์เข้าชุดเดิมผ่านตัวติดตั้ง native และเปิด `rally` ด้วย `exec` หลังคืนพื้นที่ชั่วคราว อาร์กิวเมนต์ส่งต่อให้ `rally` เช่น `--version` ใช้ตรวจขั้นเตรียม บิลด์ และเรียก executable จากตำแหน่งอื่น
- `./game/dosbox/run.sh` ใช้โปรแกรม DOS และอิมเมจแผ่นที่แตกแยกไว้ ย้ายตัวเรียก `run.sh` เดิมไปเป็นเทมเพลตของเครื่องมือทดสอบเทียบใน `tools/prepare-world-rally/launcher/` ทางลัดเดสก์ท็อปในเครื่องชี้มาที่ตัวเรียก DOSBox [ตัวเรียก DOSBox](../game/dosbox/run.sh)

การสกัด native ใช้รายการเดียวกับสคริปต์แพ็กฉาก front, selection และ road แยกไฟล์ที่อยู่ในชุดติดตั้งโดยตรง แทร็ก CD ที่ต้องแปลงเป็น WAV และทรัพยากรที่อ่านจากแทร็กข้อมูล ข้อมูลที่ต้องใช้แต่หายทำให้ขั้นเตรียมหยุดก่อนเผยแพร่ชุดทรัพยากร `HISCORE.DAT` เป็นไฟล์ผู้เล่นที่สร้างภายหลังได้

## ตรวจซ้ำ

```sh
out=$(mktemp -d)
./scripts/run_native.py --version
python3 -B scripts/verify_native_routes.py build/native-game "$out/routes"
./game/dosbox/run.sh --version
bash scripts/build_prepare_bundle.sh "$out/reference.pyz"
cmp "$out/reference.pyz" tools/prepare-world-rally/prepare-world-rally.pyz
```

การตรวจชุดทรัพยากรใหม่จาก ZIP พบ 95 ไฟล์ตรงตามรายการของแพ็กฉาก รวมเพลงแทร็ก 05, 12, 15, 16 และ 19 การสร้างชุด native ใหม่รักษาไฟล์คะแนนและการตั้งค่าที่มีอยู่ในชุดติดตั้งตาม SHA-256 ชุด zipapp ที่ใช้เทียบผลบิลด์ได้ตรงกับชุดก่อนย้ายเทมเพลตทุกไบต์

เรียกสคริปต์ native จาก working directory `/tmp` แล้วเปิดถึงหน้า START และออกจากเกมด้วยสถานะ 0 ชุดที่สร้างผ่านตัวตรวจ High Scores และ Scotland จนกด Quit บันทึกเฟรม 320×200 ระหว่างขับจากหน้าต่าง XWayland [ภาพขณะขับ](evidence/2026-12-13-native-one-command/driving.png) · [ผลตรวจและแฮช](evidence/2026-12-13-native-one-command/report.json)
