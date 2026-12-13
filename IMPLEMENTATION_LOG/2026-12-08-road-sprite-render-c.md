# ย้ายการเตรียมรายการวาดและตัวเดินรายการสองรอบของ ROAD เป็น C

งานที่ 5 ย้ายการเตรียมรายการวัตถุประจำสนาม การรวมรถและวัตถุเคลื่อนที่ และตัวเลือกสไปรต์ของสองรอบไปเป็น C ที่ทางเข้าจริงของ `ROAD.EXE` ใช้รูทีนฉายพิกัดและคัดพิกเซลสี่ชุดของเกมกับทรัพยากรชุดเดิม [เช็กลิสต์](ROAD_RENDER_C_PLAN.md) · [ดัชนีการวาด](2026-12-08-road-render-inventory.md)

## หลักฐานจาก LE

ตรวจไบนารี WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` โดยใช้ REA/Ghidra แบบ raw x86 และ GNU objdump ออฟเซ็ตไฟล์ของไบนารีนี้ลบ `0xDE00` เป็นพิกัดใน LE ออบเจ็กต์ 1 [ชุดข้อมูล REA](evidence/2026-12-08-road-sprite-render-c/rea-sprite-render-bundle.json) · [คำสั่งและไบต์ LE](evidence/2026-12-08-road-sprite-render-c/sprite-render-sites.asm)

| ส่วนที่อ่าน | ออฟเซ็ตไฟล์ | Evidence ID |
| --- | --- | --- |
| เตรียมรายการวัตถุประจำสนาม | `0x75724` | `ev_7e2874f1caa342291488369db0ed41c099f8fcb91f510167b672419159915582` |
| สลับเฟรมรถและรวมรายการรถตามระยะ | `0x51034` | `ev_975d8c7dba25c0d10a4195ca21e88c92c0c3b8de1fe505cea3fbc6f00724d13b` |
| เลื่อนตัวชี้วัตถุเคลื่อนที่เทียบระยะกล้อง | `0x66ED4` | `ev_e3863381c29a2da0e42f4608f46172e76ef2ba84aa9f6604e31abc10461617d7` |
| สร้างระเบียนวาดชั่วคราวของวัตถุเคลื่อนที่ | `0x66F84` | `ev_6b3b04055a890fa8765d28eccdf3a69785b19afd6c76d216441c2f77d3d2b6f1` |
| รวมระเบียนวัตถุเคลื่อนที่และล้างช่องชั่วคราว | `0x67030` | `ev_ad29975ccc7f42a3d8214a68a4a580340eb2c03cfa201c4f456ea18f03f4fcf6` |
| ผู้เรียกจากลูปแข่ง | `0x724C8` | `ev_07d759a320f91347354af7ce2959740d8d1df0571c815c552f3c37951b60127f` |
| ตัวเดินรายการและตัวเลือกชุดวาด | `0x72A16` | `ev_e4365a1d73a39d830c5ecee907516463c9a6618219452bac8d28f51102d10303` |
| จุดเข้าตัววาดวัตถุและผนัง | `0x422DC`, `0x369F9` | `ev_99b384ee3864afb637b9f833434c60857fa4c327257771fb811f0835410cc11c` · `ev_69158320b50443db3f7f7c0f99f62185ab5231ce1cf949ac7ade47e53ffa476a` |
| จุดเข้าตัววาดตัวถังกับ HERO/เอฟเฟกต์ | `0x513E0`, `0x54C20` | `ev_61e8bf58c38a3e5b2414a1c74e96121805ade6f67d7ea8ef33221172d4056381` · `ev_94980ea31f655790efeccaa44c00feaa2be16678accf98b67e0d496a798e4f1f` |
| ช่วงสร้างระเบียนรถก่อนนำมารวม | `0x5FE21`, `0x60436` | `ev_7ac16fe2bf840451fc3222e889e30bdb6fb4406fcef7ad931d81286bea729174` · `ev_d650940ab5adf4dcb0d6d622287e5140b87ded1bed870b855df178a133a73eed` |

## รายการวาดและลำดับ

- **ข้อมูลกลาง** ระเบียน 8 ไบต์ที่ `0x64CA4` มี word หมายเลขสไปรต์ ตำแหน่งข้าง ความสูง และระยะ ตัวชี้ท้ายที่ `0x64C98` เขียนเป็นแอดเดรสของช่องถัดไป C เก็บรูปแบบเดิมให้สองรอบวาดอ่านโดยตรง
- **วัตถุประจำสนาม `0x67924`** เริ่มจากกล้องถอยหลัง 10 หน่วย เมื่อข้ามแถวให้ลด MAP ทีละ 14 ไบต์และวนจากหัวกลับท้าย อ่าน word กลุ่มของแต่ละแถวจากตารางตัวชี้ `0x67AA4` จนพบตัวจบ `FFFFh` ตั้ง x เป็น `object_x + camera_x - 400` ตั้ง y เป็น `object_y + camera_y` และระยะเป็นระยะแถวบวกระยะในแถว เขียนเฉพาะช่วงระยะ `54 <= depth < 2624` และใช้เพดานรายการประจำสนามที่ `0x67724`
- **รถ `0x43234`** เพิ่มเวลาเฟรมรถจาก `0x14200` จำกัดสูงสุด 4 ติ๊ก สลับ word เฟรมที่ `0x43922` เมื่อค่าที่ `0x43924` ถึง 4 แล้วหัก 4 ตัวเตรียมรถส่งระเบียนผ่าน `0x432E0` กับตัวชี้ท้าย `0x432D4` C รวมรายการจากท้ายไปหัว รถที่ระยะเท่าระเบียนเดิมแทรกไว้ก่อนระเบียนเดิม
- **วัตถุเคลื่อนที่ `0x590D4`** ใช้ระเบียน 32 ไบต์ที่ `0x570B4` และตัวชี้ที่ `0x56C80` เทียบกับระยะกล้อง `(map_offset / 14) * 64 + subrow - 10` หากเดินถึงท้ายรายการให้วนกลับพร้อมบวกระยะสนามหนึ่งรอบ ยอมรับระยะสัมพัทธ์จาก 0 ถึงต่ำกว่า `view_distance - 64` แล้วบวก 54 เพื่อเขียนระเบียนวาดชั่วคราวที่ `0x56C84` ระยะเท่ากันแทรกหลังระเบียนเดิมและเขียน `FFFFFFFFh` สอง dword ทับช่องชั่วคราวเมื่อใช้แล้ว
- **วาดสองรอบ `0x64C16`** เริ่มจากท้ายรายการ เดินย้อนทีละระเบียน ไบต์ `0x64C5F` ของ LE เป็นทั้งตัวเลือกตารางขอบและ opcode กระโดดตามผลเทียบความสูง รอบแรก `0x7C` ข้ามเมื่อ `object_y - camera_y < 0` และใช้ขอบที่ `0x54334` รอบหลัง `0x7F` ข้ามเมื่อผลต่างมากกว่า 0 และเริ่มจากตัวชี้ตารางขอบ `[0x54318] - 4` อัปเดตตัวชี้ขอบทั้งสี่ที่ `0x5431C–0x54328` หมายเลขสไปรต์เลือก `0x344DC` สำหรับวัตถุ `0x28BF9` สำหรับผนัง `0x435E0` สำหรับตัวถัง และ `0x46E20` สำหรับ HERO/เอฟเฟกต์ ตัวเชื่อมส่ง ESI เป็นระเบียนและ EAX เป็นผลต่างความสูงให้รูทีนวาดเดิม [ซอร์ส C](../tools/decomp/src/dos/road_sprite_render.c) · [ตัวเชื่อม i386](../tools/decomp/src/dos/road_sprite_render_abi.S)

## บิลด์

ต่อจากบิลด์ฉากหลังและถนน SHA-256 `fd0f2b3fc6ffd57126b0ce8f9cd0671c0d9ca73a445ef33f4b959a0e021d52de` ใช้ GCC i386 แบบ freestanding และ GNU Binutils ต่อ payload 1,347 ไบต์รวม padding 2 ที่ LE `0x19FCA2` ได้ 417 หน้า คง fixup เดิม 4,613 จุด สแตกขนาดเดิมย้ายไปฐาน `0x1C0000` บิลด์ใช้งาน SHA-256 `20749f0fa5d003abc5f7b61a690cf7526e50fd13544ce2962b5efc6951e58245` [ตัวสร้าง](../tools/decomp/tools/build_road_sprite_render.py) · [รายงานแพตช์](evidence/2026-12-08-road-sprite-render-c/release-patch.json) · [คำสั่งจากบิลด์ C](evidence/2026-12-08-road-sprite-render-c/sprite-render-payload.asm)

| CALL ใน LE | ไบต์ก่อน → หลัง |
| --- | --- |
| `0x646D2` วัตถุประจำสนาม | `e84d320000` → `e8cdb51300` |
| `0x646D7` รถ | `e858ebfdff` → `e8e3b51300` |
| `0x646DC` วัตถุเคลื่อนที่ | `e8f349ffff` → `e8f9b51300` |
| `0x64701` วาดรอบแรก | `e810050000` → `e8efb51300` |
| `0x64717` วาดรอบหลัง | `e8fa040000` → `e8d9b51300` |

## ผลตรวจรับใน DOSBox

- **ตรงทุกไบต์ 10 คู่** โหมดกราฟิก 0 และ 1 โหมดละ 5 กรณี รวม 3,397,608 ไบต์ต่อบิลด์ จับรายการหลังเตรียมครบสามช่วง ลำดับระเบียนที่ถึงตัววาดทั้งสี่ พิกเซลก่อนและหลังทั้งสองรอบ พิกเซลหลังวาดพื้นถนน และพาเลต DAC เฟรมเริ่มฉากมีวัตถุประจำสนาม 529 ระเบียน หลังรวมรถเป็น 553 ระเบียน กรณีเพิ่มวัตถุเคลื่อนที่สองระเบียนได้ 555 ระเบียน และยืนยันว่าระเบียนใหม่ที่ระยะเท่ารถอยู่หลังระเบียนเดิม [กราฟิก 0](evidence/2026-12-08-road-sprite-render-c/graphics-0.json) · [กราฟิก 1](evidence/2026-12-08-road-sprite-render-c/graphics-1.json) · [ข้อมูลจับบีบอัด](evidence/2026-12-08-road-sprite-render-c/sprite-render-captures.bin.gz) · [ดัชนีออฟเซ็ต](evidence/2026-12-08-road-sprite-render-c/sprite-render-capture-index.json)
- **รถบังวัตถุ 629 พิกเซลตรงกัน** ใช้รายการจริงที่เฟรมพร้อมออกตัว 64 และกำหนดพื้นหลังทดสอบชุดเดียวกันก่อนเรียกแต่ละรอบ ในรอบแรกเข้าตัววาด HERO/เอฟเฟกต์ 8 ครั้งและไม่มีพิกเซลเปลี่ยน รอบหลังเปลี่ยน 37,766 พิกเซล ครอบคลุมขอบ x=0 และ 319 ภาพแยกกลุ่มรถเปลี่ยน 8,896 พิกเซล ภาพแยกกลุ่มวัตถุและผนังเปลี่ยน 29,499 พิกเซล ในจุดทับกันที่สองกลุ่มเขียนสีต่างกันทั้ง 629 จุด ภาพรวมแสดงสีของรถทั้งสองบิลด์ [รวมสองกลุ่ม](evidence/2026-12-08-road-sprite-render-c/both.png) · [รถ](evidence/2026-12-08-road-sprite-render-c/cars_only.png) · [วัตถุและผนัง](evidence/2026-12-08-road-sprite-render-c/objects_only.png)
- **บิลด์รวมผ่านทั้ง 4 โหมด** จับกราฟิกครบ 120 จุดจาก 8 รอบ DOSBox ภาพหลังวาดรอบแรกและรอบหลังเก็บจาก RAM ในเฟรม 64 ของโหมด 1 ส่วนรอบเปิดจากเมนูส่งผล Scotland ครบแปดคันไป `HISORT → GOV` และออกกลางคันกลับ `START` ได้ ทั้งสองรอบ RALLY รับ 219 ไบต์ตรงกับ ROAD [รายงานเรนเดอร์](evidence/2026-12-08-road-sprite-render-c/render-regression.json) · [หลังวาดรอบแรก](evidence/2026-12-08-road-sprite-render-c/first_sprites.png) · [หลังวาดรอบหลัง](evidence/2026-12-08-road-sprite-render-c/second_sprites.png) · [ผลจบ](evidence/2026-12-08-road-sprite-render-c/finish-report.json) · [ผล QUIT](evidence/2026-12-08-road-sprite-render-c/quit-report.json)

รอบทดลองแรกพบว่า C ใช้เงื่อนไขความสูงของรอบหลังซ้ำในรอบแรก จึงแก้ตาม opcode ที่ LE เปลี่ยนก่อนเรียกแต่ละรอบ โพรบฉากเริ่มต้นเปลี่ยนจุดปิดไฟล์มาที่หลังวาดรอบหลังเพื่อจับรายการได้ก่อนข้ามเฟรม การทดสอบด้วยระเบียนสไปรต์ที่กำหนดพิกัดเองพบ illegal read ทั้งใน LE และ C จึงใช้ระเบียนพร้อมออกตัวจริงเพื่อวัดการบังและตัดขอบ [บันทึกผลทดลอง](evidence/2026-12-08-road-sprite-render-c/probe-attempts.json)

## ทำซ้ำ

ใช้ชุดเกม WAV, GCC, GNU Binutils, Python ที่มี Pillow และ DOSBox Staging ชุดเปิดจากเมนูใช้งานผ่าน X11

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/render-sprites-c/recheck

python3 -B tools/decomp/tools/build_road_sprite_render.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_sprite_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/graphics-0" --mode 0
python3 -B tools/decomp/tools/check_road_sprite_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/graphics-1" --mode 1
python3 -B tools/decomp/tools/check_road_render_dosbox.py "$game" "$dosbox" "$handoff" "$out/render" --road "$out/release/ROAD.EXE"
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

โพรบย้ายจุดนับไปที่คำสั่งในรูทีนวาดสี่ชุด จึงเห็นทางเรียกทั้งจากตัวเดินรายการ LE และ C โดยใช้จุดเดียวกัน `SPRITES.OUT` มีหัว 12 ไบต์ก่อนรายการหลังวัตถุประจำสนาม หลังรวมรถ และหลังรวมวัตถุเคลื่อนที่ แต่ละรายการใช้ 8 ไบต์ต่อระเบียน ต่อท้ายด้วยหัว 12 ไบต์และบันทึกการเรียกตัววาด 12 ไบต์ต่อครั้ง ประกอบด้วยชนิดตัววาด รหัสรอบ และระเบียนที่ส่งเข้า `RENDER.OUT` ของโพรบนี้มีห้าเฟรมย่อย หัว 84 ไบต์และพิกเซล 64,000 ไบต์ต่อเฟรมย่อย ตามด้วยพาเลต 768 ไบต์และตัวอย่าง sampler 128 ไบต์ [โพรบ](../tools/decomp/tests/road_render_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_road_sprite_render_dosbox.py)

ภาพ 320×200 ขณะพร้อมออกตัวและขับมาจาก AVI รอบ QUIT ที่เฟรม 2566 และ 3350 ภาพแสดงผลก่อนส่งกลับมาจากเฟรม 3500 ของ AVI รอบจบ เวลาเริ่มจับภาพของรอบใหม่อาจเลื่อน ให้เลือกเหตุการณ์เดียวกัน [ภาพพร้อมออกตัว](evidence/2026-12-08-road-sprite-render-c/scotland-ready.png) · [ภาพขับ](evidence/2026-12-08-road-sprite-render-c/scotland-driving.png) · [ภาพผล](evidence/2026-12-08-road-sprite-render-c/scotland-finished.png) · [พิกัดและแฮชของเฟรม](evidence/2026-12-08-road-sprite-render-c/scotland-frames.json)
