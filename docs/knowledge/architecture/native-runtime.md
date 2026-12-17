# จากโปรแกรม DOS หลายตัวสู่โมดูล native

[สารบัญ](../README.md) · [แผนผังฉาก](../scenes/README.md) · [วิธีเทียบกับ DOS](../evidence.md#native)

ใน DOS โปรแกรมลูกจบแล้วคืนการควบคุมให้ [RALLY.EXE](game-runtime.md#dispatch) ใน native ตัวรัน `rally` อยู่ตลอดการเล่นและโหลดไลบรารีซ้ำจากแคช การเข้าเมนูรอบใหม่จึงต้องสร้างสถานะฉากใหม่แม้ใช้ไฟล์เดียวกับรอบก่อน

## อายุของข้อมูล

| อายุ | เจ้าของและเหตุผล |
| --- | --- |
| ตลอดการเล่น | `src/host/module_loader.cpp` ถือแคชโมดูลกับ `wrf_state_v2` ซึ่งเก็บชื่อ กริด ผลแข่ง และสถานะถ้วย ตัวเลือกฉากอยู่ใน `src/abi/scene_ids.h` เลขเหล่านี้เป็นคนละชุดกับตารางกระโดด DOS |
| ตั้งแต่เข้าไปจนออกจากฉาก | `enter` สร้าง instance ส่งให้ `update` แล้ว `leave` คืนทรัพยากรแม้การอัปเดตเกิดข้อผิดพลาด ระวังตัวแปร global ที่อาจทำให้คีย์ค้างหรือสถานะเกมเก่าติดมาจากรอบก่อน |
| ข้ามการเปิดเกม | `src/host/module_services.cpp` รับเขียน `SETUP.CFG` 68 ไบต์กับ `HISCORE.DAT` 512 ไบต์ และเปลี่ยนข้อมูลในแคชเมื่อเขียนสำเร็จ ดู [โครงสร้างเซฟ](../scenes/saves-and-results.md) การแก้ไฟล์จากโปรแกรมอื่นขณะเล่นอาจยังไม่ปรากฏจนกว่าจะเปิดใหม่ |

`wrf_get_scene` คืนตัวบรรยาย `wrf_scene_v3` ตาม `src/abi/module_abi.h` เลข 3 ระบุสัญญาการสร้างและส่ง instance ผ่าน C ABI แม้ชื่อชนิดข้อมูลร่วมอย่าง `wrf_host_v2` และ `wrf_state_v2` ยังลงท้ายด้วย 2 เมื่อเปลี่ยน ABI ต้องบิลด์ตัวรันและโมดูลพร้อมกัน

```mermaid
flowchart LR
    front["front.so · เปิดเกมและ START"] -->|START| select["selection.so · ถ้วย นักขับ ชื่อ และก่อนแข่ง"]
    select -->|กริดพร้อม| road["road.so · แข่ง"]
    road -->|ส่งผล| result["selection.so · HISORT และ GOV"]
    road -->|QUIT| front
    result -->|สนามถัดไป| select
    front -->|รอที่เมนู| demo["road.so · ROLLING"]
    demo --> front
```

### เทียบการส่งต่อกับ DOS

`scripts/verify_native_routes.py` จับคู่การเข้าและออกของโปรแกรมลูกกับ `native_handoff` ใน trace โดยรวม CUP → DRIVER → NAME ให้มีขอบเขตเดียวกับ INTRO2 ใน DOS ใช้ [บล็อก 219 ไบต์](game-runtime.md#shared-state) เป็นตัวเทียบความหมาย ห้ามอ่านเป็นโครงสร้าง C ตรง ๆ เพราะขนาด การจัดแนว และการเข้ารหัสต่างกัน

ตัวอย่างกริดพร้อมแข่งมีค่า little-endian `0x12345678` ที่ `+0xD3` ชื่อสามไบต์อยู่ที่ `+0xC0` และเครดิตต้องกลับบิตไบต์ที่ `+0xC3` ค่า `0xFF` ที่ `+0xCF` หมายถึงสามรอบ กรณีอื่นในตัวตรวจใช้สี่รอบ เมื่อออกจากสนามด้วย QUIT ให้ตรวจว่า ROAD ใช้กริดแล้วและขอเฟดกลับเมนู (`grid_ready=0`, `fade_in_menu=1`)

## เมื่อลูปตามเวลาไม่ทัน

ตัวรันกำหนด 70 tick ต่อวินาทีด้วยนาฬิกา monotonic หนึ่ง tick ประมาณ 14.29 ms หากสะดุดจะเรียก `update` ชดเชยสูงสุดห้าครั้งต่อรอบ แล้วเลื่อนเส้นตายที่ยังค้างไปหลังเวลาปัจจุบันหนึ่ง tick จึงไม่เกิดการเร่งจำลองยาวหลังพักเครื่อง วัดเวลารถด้วยจำนวน tick ในการแข่ง การนับภาพที่เห็นบนจอหรือจำนวนครั้งที่ลูปตื่นอาจให้ผลต่างกัน

ใน ROAD ฟิสิกส์สร้างเหตุการณ์ก่อนส่งให้ส่วนเสียงและภาพ `handle_events` ย้ายรายการออกจากคิวแล้วล้างคิว การวาดซ้ำจึงไม่ควรทำให้เสียงชนดังซ้ำ ตรวจการชนที่ [ลำดับสัมผัสและอาวุธ](../scenes/road/combat.md) และตรวจว่ามิกเซอร์เลือกเล่นเสียงใดที่ [ระบบเสียง](../subsystems/sound.md#native-audio)

<a id="verification"></a>

## ตรวจจาก ZIP ในโฟลเดอร์ใหม่

ใช้ Linux x86-64 พร้อมเครื่องมือบิลด์ใน README ของโปรเจกต์ ติดตั้ง binutils, Pillow และ NumPy สำหรับตัวตรวจ รันจากรากโปรเจกต์

```sh
mkdir -p build
work=$(mktemp -d build/check.XXXXXX)
python3 scripts/prepare_native_resources.py game/World_Rally_Fever_-_Born_on_the_Road_1996.zip "$work/resources"
WRF_HEADLESS=1 WRF_AUDIO_DEVICE=null python3 scripts/verify_source_layout.py "$work/resources" "$work/report"
```

- `native-boundary.json` ต้องรายงาน `isolated_build_matches_install=true` ตัวตรวจคัดเฉพาะซอร์ส สคริปต์บิลด์และทรัพยากรไปสร้างซ้ำ ตรวจ ELF และห้ามมีโปรแกรม DOS ปนในชุดติดตั้ง
- `routes/report.json` ต้องมี `pass=true` ตัวตรวจย้ายชุดติดตั้ง เปิดจากโฟลเดอร์ว่าง เข้า Scotland เร่ง เลี้ยวสองทิศ ปล่อยรถหยุด พักเกม ออกกลับ START แล้วปิดเกม ดู [ความหมายของผลภาพและเสียง](../evidence.md#native) เมื่อตรวจ High Scores เพิ่ม `--with-hiscore` ท้ายคำสั่งที่สอง
- เมื่อต้องตรวจ X11 และ ALSA ของเครื่อง ให้ละตัวแปรสภาพแวดล้อมทั้งสอง โหมด headless ตรวจภาพและ PCM ในโปรแกรมได้ แต่ไม่ได้วัดการแสดงผลหรือเวลาหน่วงที่อุปกรณ์จริง
- ทดสอบกลไกแยกด้วย `python3 scripts/run_native_tests.py --fast` หลังติดตั้งชุดเล่นแล้ว ใช้ `tests/native/cases.csv` หาไฟล์ทดสอบตามหัวข้อ ถ้าต้องการตรวจเส้นทางเล่นเพิ่มเติมให้เอา `--fast` ออก
