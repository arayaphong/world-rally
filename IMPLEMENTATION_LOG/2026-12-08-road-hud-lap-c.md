# ย้ายการวาดเลขรอบใน HUD ของ ROAD เป็น C

งานแรกในเช็กลิสต์วาดภาพย้ายการเลือกฟอนต์ การเลือกเลขรอบ และตำแหน่งวาดไปเป็น C โดยใช้ฟอนต์และตัววาด glyph ของเกมที่โหลดอยู่ ผลคือป้าย `LAP` กับตัวเลขและตัวคั่นเข้าทางเดิมได้ทั้งตอน HUD วาดใน RAM และตอนวาดลง VGA [เช็กลิสต์](ROAD_RENDER_C_PLAN.md) · [ดัชนีทางวาด](2026-12-08-road-render-inventory.md) · [ตัวส่งค่ารถให้ HUD](2026-12-07-road-hud-c.md)

## รอยต่อและพฤติกรรม

ตรวจ ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra แบบ raw x86 และ GNU objdump พิกัด LE ของออบเจ็กต์ 1 ในชุดนี้มาจากออฟเซ็ตไฟล์ลบ `0xDE00` [assembly ของช่วงวาดและตัวช่วย](evidence/2026-12-08-road-hud-lap-c/hud-lap-sites.asm) · [หลักฐาน REA](evidence/2026-12-08-road-hud-lap-c/rea-render-lap-bundle.json)

| ส่วนที่อ่าน | ออฟเซ็ตไฟล์ ขนาด และ Evidence ID |
| --- | --- |
| วาดเลขรอบและจุดเริ่มแผนที่ย่อ | `0x57BC9` · 265 · `ev_e380cbe2faf404b9b92898e8d5b8108fd1ebdb65719befc78baf338609699d80` |
| ตัวช่วยแปลงตัวเลขและวาด glyph | `0x220A5` · 136 · `ev_bc5f9e0c50ffafb899bf414bd72ea4dc33ecf9e1b069ae1f626981f0f4fa00ba` |
| ตัวช่วยวาดข้อความ | `0x2212D` · 94 · `ev_269dd197e7636375e79e59e88193901875797cd3281377a119e21c82fa7ceada` |
| ผู้เรียกที่ใช้ VGA | `0x5674C` · 36 · `ev_dd76fe9eaaaa352c11dd6f4960776ddc3fa888d51c49c2c2a260c1f7f022edd6` |
| ผู้เรียกที่ใช้ RAM | `0x57614` · 44 · `ev_f273feb3dbe819ecbfb5fc3bec8ebf91867b0dd9f7356121be51390540239265` |
| จุดส่งต่อไปยังแผนที่และข้อความ | `0x57CC1` · 17 · `ev_dfe8c0f124ab2ac57dc76a59f6c1ab47a1a3eaa89572d02eaa4469178b7e7568` |

1. อ่านตัวชี้ปลายทางจาก dword `0x665` ใช้ pitch 320 ไบต์ เลือกฟอนต์ข้อความ `0x14628` กว้าง 8 และ variant `0x63` ผ่าน dword `0x14389/0x1438D/0x14391` แล้ววาดสตริงที่ `0x49E09` ตำแหน่ง `(24,74)` เทียบกับตัวชี้ปลายทาง
2. อ่าน word รอบปัจจุบัน `0x68060` กับจำนวนรอบ `0x5954E` เทียบแบบ signed 16 บิต หากรอบปัจจุบันมากกว่าเพดานใช้ค่าเพดานสำหรับแสดงผล ขยายค่า word ที่เลือกเป็นบวก 32 บิตให้ตัวช่วยวาด เลือกฟอนต์ตัวเลข `0x16C18` กว้าง 8 และ variant `0x0B` วาดเลขรอบที่ `(24,83)` ด้วยจำนวนหลัก 1 วาดตัวคั่นจาก `0x4A0BC` ที่ `(32,83)` แล้วอ่านจำนวนรอบอีกครั้งเพื่อวาดที่ `(40,83)` ด้วยจำนวนหลัก 1
3. ตัวเชื่อม C ส่ง EAX เป็นจำนวนรอบและ EDI เป็นตำแหน่งตัวคั่น ก่อนกระโดดไป `0x49EC1` ซึ่งโหลดตัวแปรแผนที่ `0x4A0B8` ลง EDX เรียกแผนที่ย่อ และวาดข้อความคิวต่อจากทางเดิม ตัวช่วยข้อความใช้ LE `0x1432D` รับ EAX เป็นสตริงกับ EDI เป็นปลายทาง ตัวช่วยตัวเลข `0x142A5` รับ EAX เป็นค่า EBX เป็นจำนวนหลัก และ EDI เป็นปลายทาง

โหมด 0 เลื่อนตัวชี้ RAM `0x665` ไป 640 ไบต์ก่อนเรียกกลุ่ม HUD ตำแหน่งจริงบนเฟรมจึงอยู่ที่ `x=24–47, y=76–100` ส่วนทางย่อขยายวาดลง VGA ที่ `x=24–47, y=74–98` ตามช่วงที่จับได้ [ซอร์ส C](../tools/decomp/src/dos/road_hud_lap.c) · [ABI](../tools/decomp/src/dos/road_hud_lap_abi.S)

## บิลด์และตรวจรับ

ต่อจากบิลด์ปรับคู่แข่ง SHA-256 `05f1c7007794b994e91394caa3837acb37efe828d39866a95403c6e090b3cb24` ใช้ GCC i386 แบบ freestanding และ GNU Binutils ต่อโค้ด 301 ไบต์รวม padding 1 ที่ LE `0x19E90B` ใช้ LE 415 หน้าและ fixup 4,613 จุด บิลด์ใช้งาน SHA-256 `c5088d7bb330f030671aa1b88e464346bcadbd3a4503a581d11fb0576e06ce18` [ตัวสร้าง](../tools/decomp/tools/build_road_hud_lap.py) · [รายงานแพตช์](evidence/2026-12-08-road-hud-lap-c/release-patch.json) · [assembly ฝั่ง C](evidence/2026-12-08-road-hud-lap-c/hud-lap-payload.asm)

| CALL ใน LE | ไบต์ก่อน → หลัง |
| --- | --- |
| `0x49823` ทาง RAM | `e8a1050000` → `e8e4501500` |
| `0x48964` ทาง VGA | `e860140000` → `e8a35f1500` |

- **จับพิกเซลก่อนและหลังวาดใน DOSBox** โพรบเข้า CALL ตามทางจริงที่เฟรมลูป 65 ตั้งคู่ word รอบทดสอบ แล้วกำหนดพื้นหลังลายไบต์ `c3 3c a5 5a` ซ้ำทั้งเฟรมเพื่อให้เทียบงานวาดจากอินพุตเดียวกัน จุดจับหลังวาดคือ `0x49EC7` หลังโหลด EDX ก่อนแผนที่และข้อความ ใช้เจ็ดกรณีต่อทาง ได้แก่ `0/4`, `1/4`, `4/4`, `5/4` ที่ต้องวาดเหมือน `4/4`, ค่ารอบ `0xFFFF` กับเพดาน 4 สำหรับตรวจ signed compare และ `10/14` กับ `5/14` สำหรับตรวจหลักหน่วย ทั้งสองบิลด์ตรวจว่าพิกเซลเปลี่ยนอยู่ในสี่เหลี่ยม HUD และรีจิสเตอร์กับฟอนต์ที่ส่งต่อมีค่าตามสัญญา [โพรบ](../tools/decomp/tests/road_hud_lap_draw_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_road_hud_lap_draw_dosbox.py) · [รายงาน C](evidence/2026-12-08-road-hud-lap-c/hud-lap-draw-c-report.json) · [รายงาน LE](evidence/2026-12-08-road-hud-lap-c/hud-lap-draw-le-report.json) · [ดัชนีผลเปรียบเทียบ](evidence/2026-12-08-road-hud-lap-c/lap-comparison.json)
- **ข้อมูลจับตรงกันครบ 14 คู่** ทั้งพิกเซลก่อนและหลังวาด พาเลต และหัวข้อมูลรีจิสเตอร์ รวม 1,804,768 ไบต์ต่อบิลด์ SHA-256 `c279bb6997084b7e4007f3a35d54248efa42fb718168f0ebcce13d4a6d4fa8a8` พิกเซลเปลี่ยน 544 จุดต่อกรณีภายในขอบเขตของแต่ละทาง [ข้อมูลจับบีบอัด](evidence/2026-12-08-road-hud-lap-c/hud-lap-captures.bin.gz)
- **ชุดตรวจเรนเดอร์ทั้ง 4 โหมด** ปรับตัวตรวจให้ตาม CALL ของตัววาดเลขรอบที่อยู่ในบิลด์ที่ทดสอบ ผลผ่านทั้ง 8 รอบ DOSBox และเก็บ 120 จุดตามดัชนีเดิม พร้อมตรวจว่า HUD วาดลง RAM หรือ VGA ตามโหมด [ผลตรวจทั้งฉาก](evidence/2026-12-08-road-hud-lap-c/render-regression.json)
- **เปิด Scotland จากเมนูและตรวจทางออก** ภาพพร้อมออกตัวตรงกับภาพอ้างอิงทุกพิกเซล ภาพ `1/4` ในรอบขับที่ 124 กม./ชม. อยู่ที่เฟรม 3235 เวลา 46.157 วินาทีของ AVI รอบ QUIT เฟรมผล `4/4` ก่อนส่งต่ออยู่ที่เฟรม 3317 เวลา 47.327 วินาทีของ AVI รอบจบ รถจบครบ 8 คันก่อนเปิด HISORT และ GOV ส่วน `QUIT` กลับ START โดยทั้งสองทาง RALLY รับ 219 ไบต์ตรงกับ ROAD [ภาพรอบแรก](evidence/2026-12-08-road-hud-lap-c/scotland-driving.png) · [ภาพผลรอบสุดท้าย](evidence/2026-12-08-road-hud-lap-c/scotland-finished.png) · [พิกัดเฟรม](evidence/2026-12-08-road-hud-lap-c/scotland-frames.json) · [ผลจบ](evidence/2026-12-08-road-hud-lap-c/finish-report.json) · [ผล QUIT](evidence/2026-12-08-road-hud-lap-c/quit-report.json)

ตัวตรวจรอบแรกประเมินขอบล่างไว้ที่ 96 แต่รอยวาดจริงลงถึง 98 ใน VGA และ 100 ใน RAM จึงปรับตามพิกัดของแต่ละทาง เมื่อทดสอบอีกครั้ง พบว่าพื้นฉากของบางรอบที่เลขเฟรมเดียวกันยังต่างกันก่อนวาดเลขรอบ จึงกำหนดพื้นหลังเดียวกันเฉพาะในโพรบและเก็บรอบผ่านเมนูแยกเพื่อยืนยันภาพในฉากจริง [บันทึกรอบทดลอง](evidence/2026-12-08-road-hud-lap-c/probe-attempts.json)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV, GCC, GNU Binutils, Python ที่มี Pillow และ DOSBox Staging รอบเมนูใช้ X11

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/render-lap-c/recheck

python3 -B tools/decomp/tools/build_road_hud_lap.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_hud_lap_draw_dosbox.py "$game" "$dosbox" "$handoff" "$out/c"
python3 -B tools/decomp/tools/check_road_hud_lap_draw_dosbox.py "$game" "$dosbox" "$handoff" "$out/le" --implementation le
python3 -B tools/decomp/tools/check_road_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/render" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

คาดว่าจะผ่าน 14 กรณีต่อบิลด์ ค่า `before_pixel_sha256` และ `after_pixel_sha256` ในรายงานต้องตรงกันตามคู่โหมดและชื่อกรณี แต่ละ `LAPDRAW.OUT` มีหัวข้อมูล 72 ไบต์กับพิกเซล 64,000 ไบต์ก่อนวาด ทำซ้ำโครงสร้างเดียวกันหลังวาด แล้วต่อท้ายด้วยพาเลต 768 ไบต์ รวม 128,912 ไบต์
