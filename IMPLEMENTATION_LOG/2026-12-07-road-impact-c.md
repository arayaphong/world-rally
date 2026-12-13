# ย้ายการตอบสนองต่อการชนและปรับความเร็วของ ROAD.EXE เป็น C

7 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, Scotland, collision response, lateral impulse, queued speed, LE, DOSBox

งาน 9 ย้ายช่วงที่นำธงจากการชนมาคำนวณแรงผลักด้านข้าง ลดความเร็ว และใช้ความเร็วที่รออยู่ งาน 7 และ 8 เป็นผู้ตั้งค่าที่ช่วงนี้อ่าน รอบอัปเดตรถเรียกช่วงใหม่ก่อนใช้ความเร็วกับภาพเคลื่อนไหว เสียง และการสะสมตำแหน่ง บิลด์ใช้งานรวม C ของงาน 1–9 [เช็กลิสต์](ROAD_SCOTLAND_C_PLAN.md) · [ผังลูปแข่ง](2026-12-06-road-drive-call-map.md) · [งานตรวจคู่รถ](2026-12-07-road-car-contact-c.md) · [งานตรวจวัตถุสนาม](2026-12-07-road-object-contact-c.md)

## สัญญาข้อมูลและลำดับการคำนวณ

ตรวจ ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` ด้วย REA/Ghidra 12.2 ในโหมด raw x86 32 บิตฐาน 0 หลักฐาน `ev_e99ee47c183bff59d89d0a54de3752eccd12fb17a9c6972e1f985dc4eef70097` เก็บ 700 ไบต์ที่ file `0x5F36E` ถึงก่อน `0x5F62A` จากนั้นเทียบ branch targets กับ assembly ที่บันทึกในผังทางเรียก จุดเข้า LE `0x5156E` รับระเบียนรถใน `ESI` และ flags ที่ลูปกำลังใช้ใน `EBP` พิกัด LE `0x516A2` และ `0x517D6` เป็นจุดเปลี่ยนช่วงภายใน ขาออกที่ `0x5182A` ไปตรวจความเร็ว [หลักฐาน REA](evidence/2026-12-07-road-impact-c/rea-impact-bundle.json) · [assembly อ้างอิง](evidence/2026-12-06-road-drive-call-map/call-sites.asm)

| ช่วง | พฤติกรรมที่อ่านได้จาก LE และใช้ใน C |
| --- | --- |
| ตั้งแรงผลักตามธง | บิต `0x400000` ใน `EBP` เริ่มทางพิกัดบวกก่อน บิต `0x200000` เริ่มทางพิกัดลบในช่วงถัดมา ถ้าบิต `0x20000` อยู่ด้วย ให้เริ่มอัตราส่วนที่ศูนย์ และเปลี่ยน `รถ+0x4C` เป็น `±0x10000` เมื่อทิศเลี้ยวสวนแรงผลัก ทางทั่วไปใช้ผลหาร signed ของ `abs(รถ+0x4C) × 65536` ด้วย `รถ+0x54` โดยใช้ผลหารที่อยู่ในช่วง signed 32 บิตตามสัญญาของบล็อกเดิม เพิ่ม `0x4000` เสมอ และเพิ่ม `0x8333` เมื่อ `+0x100` ต่างจาก `FFFFFFFFh` จำกัดบนที่ `0x18000` แล้วคูณด้วย `240` หรือ `-240` เก็บเป้าที่ `+0xBC` และล้างค่าที่ใช้ไป `+0xC0` |
| ลดความเร็วและคิวเอฟเฟกต์ | ล้างธงชนด้านที่ใช้ใน `รถ+0xCC` ลด `+0x2C` และ `+0x40` โดยหักค่าเดิมที่เลื่อนขวา signed หนึ่งบิต ยกเว้นเมื่อ word signed `+0x11C > 0` และบิต `0x4000` ใน `EBP` อยู่พร้อมกัน รถที่มีบิตผู้เล่นใน `+0xCC` เขียนตัวชี้ cue จาก LE `0x684EA` ไปที่ `0x684D8` |
| สะสมแรงผลักข้าง | ใช้เป้าจากธงใหม่หรือเป้าที่ยังเหลือจาก tick ก่อน เฉพาะเครื่องหมายที่ตรงกับช่วงนั้น ล้าง `+0x108`, word `+0x98`, `+0x74` และ `+0x8C` ใช้ delta ที่ LE `0x14200` เพิ่มค่าที่ใช้ไปด้วย `(เป้า − ค่าที่ใช้ไป) / 10` แบบ signed แล้วบวกผลเดียวกันเข้าพิกัดด้านข้างแบบ fixed point ที่ `+0x44/+0x48` โดยทดเศษ ช่วงนี้ทำก้าวแรกก่อนลด delta และหยุดทันทีเมื่อค่าที่ใช้ไปเข้าเกณฑ์ระยะ `0x20000` จากเป้า |
| ใช้ความเร็วที่รออยู่ | ล้างบิต `0x600000`, `0x20000` และ `0x4000` ใน `รถ+0xCC` และคืน `+0x100` เป็น `FFFFFFFFh` เมื่อ signed `+0x104 >= 0` ใช้เป็นความเร็วโดยจำกัดบนที่ `0xA0000` ล้างแรงหน่วง `+0x40` และคืน `+0x104` เป็น `FFFFFFFFh` ทางค่าติดลบคงความเร็วและช่องรอความเร็ว ขาออก `EAX` มีค่าความเร็วที่เลือกใช้หรือค่าที่อ่านจากช่องรอถ้าค่าติดลบ ส่วน `EBP` คง flags เดิมของลูป |

การหารอัตราส่วนใน C หาส่วนจำนวนเต็มแล้วต่อผลหารอีก 16 บิตจากเศษ เพื่อคงการตัดเศษเข้าศูนย์โดยใช้เฉพาะเลข 32 บิต แรงผลักใช้การบวกแบบ modulo 32 บิตในฟิลด์ที่ assembly เก็บลง dword [ซอร์ส C](../tools/decomp/src/dos/road_impact.c) · [ตัวเชื่อม LE/C](../tools/decomp/src/dos/road_impact_abi.S)

## บิลด์และแพตช์

บิลด์ด้วย GCC i386 แบบ freestanding และ GNU Binutils เปลี่ยนสิบไบต์ที่ LE `0x5156E` จาก `0F BA E5 16 0F 83 A7 00 00 00` เป็น `E9 89 A8 14 00 90 90 90 90 90` ตัวเชื่อมหาฐานโหลดด้วย call/pop แล้วส่งระเบียนรถและ flags ให้ C รักษารีจิสเตอร์ของผู้เรียกและเขียนค่า `EAX` ขากลับก่อนกระโดดไป `0x5182A` ในบิลด์รวม พิกัดแพตช์ในไฟล์ย้ายจาก `0x5F76E` เป็น `0x5F96E` เพราะเพิ่มหน้า LE หนึ่งหน้า พิกัดภายในออบเจ็กต์และ fixup เดิม 4,613 จุดคงเดิม ตัวเชื่อมอยู่ที่ LE `0x19BDFC` และตัว C เริ่มที่ `0x19BF2C` ขนาดที่เพิ่ม 767 ไบต์รวมไบต์จัดแนว 3 ไบต์ บิลด์ใช้งาน SHA-256 `625fc57b8d1e61651ec608349848f70735d3b9c192bc27276d3d05d3c083e8ef` [ตัวบิลด์](../tools/decomp/tools/build_road_impact.py) · [diff ไบต์และแฮช](evidence/2026-12-07-road-impact-c/release-patch.json) · [assembly หลังบิลด์](evidence/2026-12-07-road-impact-c/impact-payload.asm)

## ผล DOSBox

โพรบเริ่มหลังโหลด Scotland จาก call site ของลูปฉากที่ LE `0x646C3` และเรียกช่วงตอบสนองที่ `0x5156E` ป้อน `IMPACT.IN` กรณีละ 340 ไบต์ ได้แก่ flags ที่จะโหลดใน `EBP`, delta, cue ตั้งต้น และระเบียนรถเต็ม 328 ไบต์ ที่จุดกลับ `0x5182A` เก็บ `EAX`, `EBP`, cue แบบ LE offset และระเบียนรถใน `IMPACT.OUT` กรณีละ 340 ไบต์ [โพรบ](../tools/decomp/tests/road_impact_probe.S) · [ตัวทดสอบ](../tools/decomp/tools/check_road_impact_dosbox.py) · [อินพุต](evidence/2026-12-07-road-impact-c/impact.in)

บิลด์รวม C และบิลด์ LE อ้างอิงผ่าน **32/32 กรณี** ผลตรงกันทุกไบต์รวม 10,880 ไบต์ SHA-256 `f931fdadd1755a7a3bc194626d4543e3cf0d8e725e0b1547df5cc784732c0e8d` ครอบคลุมผลักสองด้านและชนทั้งสองด้านใน tick เดียว ลดความเร็วแบบ signed การป้องกันเฉพาะชนรถ การทดเศษและหยุดแรงผลักกลางลูป รวมถึงความเร็วรอใช้ที่เป็นศูนย์ ติดลบ และเกินเพดาน รอบแรกของโพรบแยกขั้น C ให้ผลดิบตรงกับ LE แต่ค่าคาดหวังกรณีอัตราส่วน `65536 / 30` คิดผิด ค่า `2184` ทำให้เป้าเป็น `0x43FF80` และก้าวแรกเป็น `0x6CCC0` จึงแก้ค่าคาดหวังก่อนยืนยันกับบิลด์รวม [ผล C](evidence/2026-12-07-road-impact-c/impact-c-report.json) · [ผล LE](evidence/2026-12-07-road-impact-c/impact-le-report.json) · [ผลดิบ](evidence/2026-12-07-road-impact-c/impact.out) · [ผลก่อนแก้ค่าคาดหวัง](evidence/2026-12-07-road-impact-c/initial-fractional-quotient-expectation.json)

บิลด์รวมขับบน Scotland ถึงรอบ 1/4 มาตรวัดขึ้นจาก 0 เป็น 130 กม./ชม. และเบรกจนหยุด โพรบการขับเก็บ 93 ตัวอย่างและยืนยันการเลี้ยวซ้ายขวา ภาพ VGA 320×200 พิกเซลมาจากเฟรม 1134 ที่ 16.180 วินาทีใน AVI ของบิลด์ใช้งาน นับเฟรมจากศูนย์ เมื่อออกด้วย `QUIT` กรณีต่อเนื่องอีกชุด RALLY รับ transition `1` และบล็อก 219 ไบต์ตรงกับที่ ROAD ส่ง ก่อนเปิด `START.EXE` [รายงานขับ](evidence/2026-12-07-road-impact-c/impact-driving-report.json) · [trace](evidence/2026-12-07-road-impact-c/driving-motion.bin) · [ภาพขณะเร่ง](evidence/2026-12-07-road-impact-c/scotland-accelerate.png) · [รายงาน QUIT](evidence/2026-12-07-road-impact-c/quit-report.json) · [บล็อก ROAD](evidence/2026-12-07-road-impact-c/quit-road.out) · [บล็อก RALLY](evidence/2026-12-07-road-impact-c/quit-rally.out)

## ทำซ้ำ

รันจากรากโปรเจกต์ด้วยชุดเกม WAV ที่เตรียมไว้, Python 3, GCC, GNU Binutils และ DOSBox Staging `0.83.1 (8888e)` การขับและ QUIT ใช้ X11 และการอ่านเฟรมใช้ FFmpeg กับ Pillow ใช้ไดเรกทอรีผลใหม่

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
handoff=IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json
boink=build/boink/dosbox-1-3-8/verified/BOINK.EXE
out=build/road/phase-1-3-9/impact-c/recheck

python3 -B tools/decomp/tools/build_road_impact.py "$game/WorldRal/ROAD.EXE" "$out/release"
python3 -B tools/decomp/tools/check_road_impact_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-c" --implementation c
python3 -B tools/decomp/tools/check_road_impact_dosbox.py "$game" "$dosbox" "$handoff" "$out/cases-le" --implementation le
cmp "$out/cases-c/dosbox/IMPACT.OUT" "$out/cases-le/dosbox/IMPACT.OUT"
python3 -B tools/decomp/tools/check_road_keyboard_dosbox.py "$game" "$dosbox" "$handoff" "$out/driving" --impact
python3 -B tools/decomp/tools/check_road_quit_dosbox.py "$game" "$dosbox" "$boink" "$out/quit" --road "$out/release/ROAD.EXE"
```

ผลที่คาดคือรายงานโพรบทั้งสองชุดผ่าน 32 กรณีและ `cmp` คืนศูนย์ รายงานรอบขับมี HUD และ trace ส่วนรายงาน QUIT ยืนยันบล็อก ROAD/RALLY ตรงกัน 219 ไบต์
