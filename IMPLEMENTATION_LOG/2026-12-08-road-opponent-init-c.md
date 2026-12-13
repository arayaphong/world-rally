# ย้ายการตั้งค่ารถคู่แข่งก่อนเริ่มแข่งของ ROAD เป็น C

`ROAD.EXE` เรียก C เพื่อจัดลำดับรถคู่แข่ง ตั้งค่าเฉพาะสนาม และกำหนดเพดานความเร็วตั้งต้นของแต่ละคัน หลังการจัดกริดจาก RALLY รูทีนจัดอันดับที่ย้ายเป็น C ไว้แล้วส่งระยะและอันดับผู้เล่นให้ขั้นนี้ [แผนเฟส 1.3.9](ROAD_PHASE_1_3_9_PLAN.md) · [การตั้งกริด](2026-12-08-road-car-init-c.md) · [รูทีนจัดอันดับ](2026-12-07-road-lap-c.md)

## หลักฐานและรอยต่อ

ตรวจ ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra แบบ raw x86 ฐาน 0 และ GNU objdump พิกัด LE ของออบเจ็กต์ 1 เท่ากับออฟเซ็ตไฟล์ลบ `0xDE00` ในไฟล์นี้ ผังเรียกเริ่มที่ LE `0x645D3` และเข้า `0x5BEB4` ก่อนช่วงเตรียมฉากถัดไปที่ `0x645D8` [assembly และข้อมูลตาราง](evidence/2026-12-08-road-opponent-init-c/opponent-init-sites.asm) · [หลักฐาน REA](evidence/2026-12-08-road-opponent-init-c/rea-opponent-init-bundle.json)

| ส่วนที่อ่าน | ออฟเซ็ตไฟล์ ขนาด และ Evidence ID |
| --- | --- |
| จุดเรียกและเตรียมฉากถัดไป | `0x723D3` · 65 · `ev_5f1b005046ce71b09ac22d2afc320f6a1e70c12db3d1cc8628a01280244669c7` |
| ตัวตั้งต้นรถคู่แข่ง | `0x69CB4` · 107 · `ev_7c2274cedc20113d13cf8668d8e8ce241786f766c46d1c04f828ededb11931bb` |
| ตั้งตัวนับเหตุการณ์และจุดใช้งานต่อ | `0x6A269` · 900 · `ev_7812b514699d926f10f324ebdf39b8e9c86f76673080bd3ce0b0e323eb52241b` |
| ตั้งค่ารถคู่แข่งและตารางประกอบ | `0x6A644` · 371 · `ev_b82e4859b560a7ab8d0df51578ea011794cea7a56b544c31e89cdbf5ae3f936f` |
| จัดอันดับรถและแสดงอันดับผู้เล่น | `0x6A085` · 159 · `ev_09450f9867978a1a3c4d3c6809a12b18d2dc37ee4e99d93a47d35e6535d646a1` |
| เรียงระเบียนตามค่าเริ่มต้น | `0x6A68A` · 111 · `ev_6ab5868ebdcdc73829eb0b353636b8e0f3504c1cc8dad8c8542e66fe092df9a5` |
| เติมระยะจากตารางอันดับ | `0x6A6F9` · 45 · `ev_80942bfef36f564e1664ba8025d51e14d085d7e65169f0449f728c93abba64fa` |
| เรียงระยะเมื่อค่าเริ่มต้นเท่ากัน | `0x6A726` · 78 · `ev_284961e60b9b389edf0d01d0dc16121c43cf4b9965da6b046d28c891a9b6e914` |
| เพดานความเร็วและตัวคูณตามสนาม | `0x6A774` · 115 · `ev_1fa84492b6b343d1368e32dace66085e13c20018874140a5cc057ba267f2b44b` |
| ข้อมูลที่ตัวตั้งต้นใช้ | `0x6A7E8` · 333 · `ev_1451870f335275120a84dc5102bf1f6ce0e82e0e848244ea54d08cbd7a088548` |

1. **ค่าตามสนามและตัวนับเหตุการณ์** กลับบิตตัวเลือกสนามที่ `0x593DA` ใช้ไบต์สูงคูณ 5 บวกไบต์ต่ำเป็นดัชนี โดยขั้นเลือกจำนวนรอบก่อนหน้ายืนยันช่วงตัวเลือกแล้ว คัดไบต์จากตาราง `0x5C9E8` ไป `0x5C9E7` ซึ่งรูทีนคู่แข่งใช้เลือกพฤติกรรม ตั้ง `0x5C570` และ `0x5C45D` เป็น `FFFFFFFFh` ตั้ง `0x5C56C` และ `0x5C83C` เป็นศูนย์ ตั้ง `0x5CA6C` จาก dword ในตาราง `0x5CA70` บวกจำนวนแถว MAP ลบ 10 หน้าที่ของตัวนับนี้เห็นได้จากทางที่ลดค่าระหว่างแข่งและอ่านก่อนตั้งเหตุการณ์รถคู่แข่ง การยืนยันชื่อเหตุการณ์ย่อยอยู่ในงานลูปถัดไป
2. **ค่าเริ่มต้นที่เขียนเฉพาะรถคู่แข่ง** อ่านธง bit 0 ที่รถ `+0xCC` ถ้าเป็น 0 เขียน dword ที่ `+0x38`, `+0x54`, `+0x58`, `+0x84` เป็น `0xA00`, `0x70000`, `0x8000`, `0x100000` ตามลำดับ รถที่ควบคุมเองใช้ค่าจากแม่แบบ ขั้นจัดอันดับเข้าจุดรวม `0x5C285` ที่เรียก C จากงานนับรอบและจัดอันดับเดิม
3. **ลำดับรถและระยะที่ใช้ตัดสินเมื่อค่าเท่ากัน** ระเบียน `0x5C3A4` ขนาด 16 ไบต์มีตัวชี้รถ ค่า RALLY ระยะตามอันดับ และเพดานความเร็ว หากเป็นสนามแรกในกลุ่มให้สร้างคู่ตัวชี้รถเรียงตามดัชนีโดยใช้ค่าเริ่มต้น 0 สนามถัดไปใช้การเลือกค่าสูงสุดแบบ signed จากระเบียนถัดไปมาสลับเฉพาะตัวชี้และค่า จากนั้นคัดระยะของรถจากตารางอันดับ `0x5C364` ใช้ช่องที่แปดเมื่อค้นไม่พบในเจ็ดช่องแรก เมื่อค่า RALLY เท่ากันจึงเรียงระยะจากมากไปน้อย โดยสลับสามฟิลด์แรก สนาม Scotland ใช้ลำดับ `1 2 3 4 5 6 7 0` สำหรับกริดที่จับจากเมนู
4. **เพดานความเร็วเริ่มต้น** คัด dword ตัวคูณจาก `0x5CAC5` ไป `0x5CAC1` คัดเพดานตั้งต้นตามสนามจาก `0x5CA00` ลบ `0x8000` เมื่อไบต์ตัวเลือกที่ `0x5CAC0` เป็นศูนย์ เก็บค่าไว้ที่ `0x5C9FC` เดินตารางรถตามลำดับในข้อก่อนหน้า เขียนเพดานให้รถคู่แข่งที่ระเบียน `+0xC` และตัวรถ `+0x34` ลดค่าคันถัดไปตามตาราง `0x5CA50` รถที่ผู้เล่นควบคุมข้ามทั้งการตั้งค่าและการเลื่อนค่าลดเพดาน รอบสังเคราะห์ที่ปล่อยให้ทั้งแปดคันเป็นรถคู่แข่งตรวจผลถึงเพดานคันสุดท้ายด้วย

## การบิลด์และผลตรวจ

ขั้น build ต่อ GCC i386 แบบ freestanding กับ ABI assembly จากบิลด์ตั้งกริดเดิม SHA-256 `13d5c5e881b99d55ed3a8d63a70b6eed6d20abc8fa69a534d6df5f81eecc4028` เพิ่ม 672 ไบต์รวม padding 3 ที่ LE `0x19E3D5` ใช้ 415 หน้าและ 4,613 fixup เหมือนเดิม เปลี่ยน CALL ที่ LE `0x645D3` ออฟเซ็ตไฟล์บิลด์ `0x72DD3` จาก `e8dc78ffff` เป็น `e8009e1300` ABI ใช้ตัวจัดอันดับ C ที่มีอยู่ระหว่างสองช่วงของ C บิลด์ใช้งาน SHA-256 `1d17a56ec2a89d3dafcb1d94cdbff15d15ecdc4975634eea89f846e7c23e8897` [ซอร์ส C](../tools/decomp/src/dos/road_opponent_init.c) · [ABI](../tools/decomp/src/dos/road_opponent_init_abi.S) · [สคริปต์บิลด์](../tools/decomp/tools/build_road_opponent_init.py) · [รายงานแพตช์](evidence/2026-12-08-road-opponent-init-c/release-patch.json) · [assembly บิลด์ C](evidence/2026-12-08-road-opponent-init-c/opponent-init-payload.asm)

- **สถานะตั้งต้นตรงกัน 36 ชุด** DOSBox Staging `0.83.1 (8888e)` รัน 16 สนามด้วยไบต์ตัวเลือกทั้งสองค่า และกรณีจำลองอีกสี่แบบ ตรวจการล้างค่าที่ส่งจาก RALLY ในสนามแรก ค่าที่ต้องอ่านแบบ signed และการตัดสินค่าที่เสมอ การข้ามรถผู้เล่นสองคัน และกรณีรถคู่แข่งทั้งแปดคัน จับหลังคืนจากการตั้งรถคู่แข่งที่ LE `0x645D8` ฝั่งอ้างอิงใช้บิลด์ C ตั้งกริดก่อนหน้าและรูทีนตั้งคู่แข่ง LE สแนปช็อตละ 2,868 ไบต์ ประกอบด้วยหัวข้อมูล 52 ไบต์ รถเต็มระเบียนแปดคัน 2,624 ไบต์ ตารางอันดับ 64 ไบต์ และตารางประกอบ 128 ไบต์ ตัวชี้รถถูกเก็บเป็นออฟเซ็ตจากฐาน LE รวมตรงกัน 103,248 ไบต์ SHA-256 `db9a3fcc808c26ee59b5894365568b53da884cfe580e93307d0cbc00a4f1aaa2` [รายงาน C](evidence/2026-12-08-road-opponent-init-c/opponent-init-c-report.json) · [รายงาน LE](evidence/2026-12-08-road-opponent-init-c/opponent-init-le-report.json) · [ดัชนีสแนปช็อต](evidence/2026-12-08-road-opponent-init-c/opponent-comparison.json) · [ข้อมูลจับดิบ](evidence/2026-12-08-road-opponent-init-c/init-snapshots.bin.gz)
- **ออกตัวจริงใน Scotland โดยไม่ส่งปุ่ม** โพรบเก็บรถทั้งแปดคันที่ LE `0x6471C` หลังอัปเดตรถและก่อนวาดผลรอบนั้น จับครั้งแรกเมื่อเฟรมลูปเป็น 2 และอีกครั้งเมื่อรถคู่แข่งทั้งเจ็ดคันข้ามเส้นเริ่ม พบทั้งสองบิลด์เริ่มจากความเร็ว 0 และข้ามเส้นครบที่เฟรมลูป 292 ตัวนับ `0x6805C` เท่ากับ 584 รถเหล่านั้นอยู่รอบ 1 และรถผู้เล่นยังจอดอยู่รอบ 0 ไฟล์จับ 288 ไบต์ตรงกัน SHA-256 `799b0a444a7d8c54183b0890acc12b241d2bd9a227514f8277576990e29d0889` [โพรบ](../tools/decomp/tests/road_opponent_init_probe.S) · [ตัวตรวจ DOSBox](../tools/decomp/tools/check_road_opponent_init_dosbox.py) · [ข้อมูลออกตัว C](evidence/2026-12-08-road-opponent-init-c/scotland-start-c.bin) · [ข้อมูลออกตัว LE](evidence/2026-12-08-road-opponent-init-c/scotland-start-le.bin)
- **บิลด์รวมผ่านเส้นทางเมนู Scotland** เฟรมพร้อมออกตัวตรงกับภาพอ้างอิงทุกพิกเซล เฟรมไฟเขียวจาก AVI รอบ QUIT คือเฟรม 2753 เวลา 39.280 วินาที เฟรมผล 320×200 ก่อนเปลี่ยน EXE คือเฟรม 3317 เวลา 47.327 วินาที ใน AVI รอบจบจากสถานะทดสอบรอบสุดท้าย รถจบครบแปดคันและเปิด HISORT ตามด้วย GOV รอบ QUIT กลับ START ด้วย transition 1 ผลจาก RALLY ตรงกับ ROAD ครบ 219 ไบต์ทั้งสองทาง ชุด DOSBox ไม่มีรายงานอ่านเขียนหน่วยความจำผิด [ภาพไฟเขียว](evidence/2026-12-08-road-opponent-init-c/scotland-green.png) · [ภาพก่อนส่งต่อ](evidence/2026-12-08-road-opponent-init-c/scotland-finished.png) · [พิกัดเฟรม](evidence/2026-12-08-road-opponent-init-c/scotland-frames.json) · [ผลจบ](evidence/2026-12-08-road-opponent-init-c/finish-report.json) · [ผล QUIT](evidence/2026-12-08-road-opponent-init-c/quit-report.json)

โพรบรอบแรกเลือก LE `0x646B4` โดยใช้ลายเซ็น CALL จาก WAV ต้นทาง ตัวตรวจแพตช์หยุดก่อนเปิด DOSBox เพราะบิลด์รวมใช้ตำแหน่งนั้นเรียก C อัปเดตวัตถุเคลื่อนที่แล้ว ย้ายจุดสังเกตไป `0x6471C` หลังการอัปเดตรถและรันซ้ำผ่านทั้งสองบิลด์ การย้ายงานนี้จบที่สถานะก่อนลูปแข่ง ส่วนการปรับเพดานและเลือกเหตุการณ์ของรถคู่แข่งระหว่างแข่งเริ่มที่ LE `0x5C59A` [ผลการเตรียมโพรบรอบแรก](evidence/2026-12-08-road-opponent-init-c/probe-first-attempt.json) · [ตัวสร้างวัตถุเคลื่อนที่](../tools/decomp/tools/build_road_moving.py)

## ทำซ้ำ

ใช้เกมชุด WAV และ BOINK รุ่นที่ผ่านเฟส 1.3.8 รันจากรากโปรเจกต์ รอบผ่านเมนูใช้ X11 ส่งปุ่มไป DOSBox

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/opponent-init-c/recheck

python3 -B tools/decomp/tools/build_road_opponent_init.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_opponent_init_dosbox.py "$game" "$dosbox" "$handoff" "$out/c"
python3 -B tools/decomp/tools/check_road_opponent_init_dosbox.py "$game" "$dosbox" "$handoff" "$out/le" --implementation le
for snapshot in "$out/c"/*/OPPONENT.OUT
do
  cmp "$snapshot" "$out/le/${snapshot#"$out/c/"}" || exit 1
done
python3 -B tools/decomp/tools/check_road_finish_dosbox.py "$game" "$dosbox" "$boink" "$out/finish" --road "$out/release/ROAD.EXE" --verify-gov
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

คาดว่าการตรวจผ่าน 37 กรณีต่อบิลด์ ทั้ง 36 ชุดก่อนออกตัวและชุดข้ามเส้นใน Scotland ตรงกัน ผลส่งต่อจาก ROAD และ RALLY ตรงกันทั้งทางจบและ QUIT ใช้ `ffmpeg` แยกเฟรม 320×200 จาก AVI และตรวจหลอดไฟเขียวตามพิกัดใน `measure_road_dosbox_replay.py` เลขเฟรมของ AVI อาจเปลี่ยนตามเวลาส่งปุ่มในรอบทดสอบ
