# ผังโฟลเดอร์ซอร์ส native

13 ธันวาคม 2026 · ผังที่ตกลงใช้ · ฐาน `6a2d6075`

ใช้ `src/native/` เป็นจุดเริ่มหาซอร์สเกม native จัดฉากตามโมดูล `.so` ที่บิลด์จริง และจัดส่วนที่ตัวรันกับฉากต้องรู้ร่วมกันไว้ใต้ `abi/`

```text
world-rally/
├── src/
│   ├── native/
│   │   ├── abi/
│   │   │   ├── module_abi.h
│   │   │   └── scene_ids.h
│   │   ├── host/
│   │   │   ├── native_main.cpp
│   │   │   ├── module_loader.cpp / .h
│   │   │   ├── module_services.cpp / .h
│   │   │   ├── native_frontend.cpp / .h
│   │   │   └── native_mixer.cpp / .h
│   │   ├── scenes/
│   │   │   ├── opening/
│   │   │   │   └── opening.c
│   │   │   ├── front/
│   │   │   │   ├── front.c / .h
│   │   │   │   ├── front_bigi.c
│   │   │   │   ├── front_scores.c
│   │   │   │   └── front_setup.c
│   │   │   ├── selection/
│   │   │   │   └── selection.c
│   │   │   ├── road/
│   │   │   │   ├── road.cpp / .h
│   │   │   │   ├── road_assets.cpp
│   │   │   │   ├── road_ground.cpp / .h
│   │   │   │   ├── road_physics.c
│   │   │   │   ├── road_render.cpp
│   │   │   │   ├── road_view.cpp
│   │   │   │   └── road_walls.inc
│   │   │   └── common/
│   │   │       └── front_font.c / .h
│   │   ├── compat/
│   │   │   ├── scotland_checkpoint.h
│   │   │   └── setup_keys.h
│   │   └── tests/
│   │       └── probe.c
│   ├── runner/                ซอร์สตัวรันที่ใช้ทดสอบเทียบ
│   └── shared/                ซอร์สที่หลายส่วนใช้ร่วมกัน
│       ├── audio_output.cpp / .h
│       └── indexed_media.c / .h
├── scripts/                    สคริปต์บิลด์ แพ็ก และทดสอบ
├── tools/
│   └── decomp/                 งานถอดโค้ดและเครื่องมือฝั่ง DOS
└── build/
    ├── native-game/            ชุด native ที่เปิดได้
    └── rally                   ไบนารีที่ใช้ทดสอบเทียบ
```

- `src/native/host/` เปิดเกม โหลดโมดูล ให้บริการอ่านไฟล์ รับปุ่ม ส่งภาพ X11 และผสมเสียง ส่วน `src/native/abi/` ประกาศสัญญาระหว่างโฮสต์กับโมดูล
- ภายใต้ `src/native/scenes/` มีหนึ่งโฟลเดอร์ต่อโมดูลที่ส่งมอบ `opening` คือฉากทดสอบเปิดตรง `front` คือฉากเริ่มเกม เมนู SETUP และ High Scores `selection` คือเลือกถ้วย นักขับ ชื่อ และฉากก่อนแข่ง `road` คือการขับ ฟิสิกส์ และวาดสนาม
- `src/native/scenes/common/` เก็บตัวอ่านและวาดฟอนต์ที่ `front.so`, `selection.so` และ `road.so` ใช้ร่วมกัน ส่วน `src/native/compat/` เก็บตัวแปลงไฟล์จุดตรวจ 219 ไบต์และปุ่มจาก `SETUP.CFG`
- `src/shared/audio_output.*` ใช้ร่วมกันระหว่าง native กับ emulator ส่วน `src/shared/indexed_media.*` ใช้โดยฉาก native และเครื่องมือใน `tools/decomp/`

## ขอบเขตเมื่อลงมือ

ย้ายซอร์สตามผังและแก้พาธ include กับรายการไฟล์ในสคริปต์บิลด์ อัปเดตสคริปต์ตรวจที่ประกอบต้นไม้ซอร์สและอ้างพาธจริง ชื่อโปรแกรม ชื่อโมดูล พาธชุดติดตั้ง และคำสั่งเปิดเกมใช้ตามเดิม

บิลด์ทั้งสองชุดจาก checkout ที่จัดใหม่ รันตัวตรวจ native ตั้งแต่เปิดหน้าต่างและโหลดโมดูลไปจนขับที่ Scotland แล้ว Quit ทดสอบ `run.sh` ฝั่ง emulator ถึงเมนู START และตรวจว่าต้นไม้ซอร์ส native ที่ประกอบแยกยังบิลด์ได้

[สคริปต์ตรวจซ้ำ](../scripts/verify_source_layout.py) · [ผลการย้ายและทดสอบ](2026-12-13-native-source-layout.md)
