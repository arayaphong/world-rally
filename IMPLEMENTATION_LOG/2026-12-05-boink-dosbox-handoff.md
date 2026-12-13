# BOINK ส่งต่อ Scotland ให้ ROAD บน DOSBox

ผลของบิลด์ที่ใช้ปิดเฟสและแฮชล่าสุดอยู่ใน [บันทึกตรวจรับ 1.3.8](2026-12-05-boink-dosbox-validation.md#หลักฐานบิลด์รวม)

ใช้ชุดเกมที่เตรียมแล้วด้วย `prepare-world-rally.pyz` เปิด `RALLY.EXE` ใน DOSBox Staging 0.83.1 (8888e) และส่ง Enter ผ่าน `AUTOTYPE` ให้เมนูเดิมเลือก START, Rookie, นักขับเริ่มต้น และชื่อ `AAA` ทดสอบ `BOINK.EXE` อ้างอิง SHA-256 `7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25` กับบิลด์ C SHA-256 `5de88da7a5d39241ef69513e21049faf7943d7fe6d86ef45ef54cfe45030f801` ที่ `cpu_cycles=30000`, `cpu_cycles_protected=60000`, `sbtype=sbpro2`, พอร์ต `220h`, IRQ 7 และ DMA 1

- รอบ `RALLY.EXE` จากชุดเกมโดยตรง ทั้งสองฝั่งเปิดและอ่าน `BOINK.EXE → ROAD.EXE → MAP\LEVEL00.MAP → MUSIC\TRACK05.WAV` ตามลำดับ ตัวตรวจเก็บ `IN_OPEN` และ `IN_ACCESS` จากไฟล์ในชุดเกมส่วนตัวที่ DOSBox mount แผนที่มี SHA-256 `5b666cf200dc4b2c89fc1e16f39d25059db59ea920de02aeb7a0bae9ec398857` และ `ROAD.EXE` แฮชตรงกันทั้งคู่ [ผลรัน RALLY เดิม](evidence/2026-12-05-boink-dosbox-handoff/rally-stock.json)
- รอบที่เก็บสถานะจากสำเนา `RALLY.EXE` โปรแกรมตรวจอ่านบล็อก `A000:FA00` ก่อนเรียก BOINK และ ROAD โดยใช้ DOS EXEC เดิม บล็อกทั้งสี่ชุดตรงกันทุกไบต์และมี SHA-256 `1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a` ชื่อ `aaa` อยู่ที่ `+0xC0` และตัวเลือกสนาม `FFFFFFFFh` อยู่ที่ `+0xC7` [บล็อกและผลรัน](evidence/2026-12-05-boink-dosbox-handoff/rally-observed.json)
- ภาพ BOINK ก่อน `RALLY.EXE` เรียก ROAD มาจาก DAC 768 ไบต์และดัชนี VGA ที่ `A000:0000` อีก 64,000 ไบต์ ข้อมูลดิบและ RGB ทุกพิกเซลตรงกัน SHA-256 ของ RGB คือ `940ac9afb543b6fbaf7875e5336675fcd07cd4c8c739250dfbefbb575b11e6ff` [ภาพ BOINK ก่อนส่งต่อ](evidence/2026-12-05-boink-dosbox-handoff/boink-before-road.png)
- ก่อนเริ่มขับ เฟรมพร้อมออกตัวของ Scotland จาก AVI ที่ DOSBox บันทึกมี RGB ตรงทุกพิกเซลที่ขนาด 320×200 แฮช `f61652a7663c4571f5b02cd9e22b57354199fe4f2fc6c5b4e28c2b991fd5b942` ตรงกันในรอบ RALLY เดิมและรอบเก็บสถานะ ทั้งสี่รอบจบช่วงตรวจโดยตัวรันยังทำงาน ไม่มีรายงาน illegal read หรือ illegal write จาก DOSBox ในช่วงที่ตรวจ [ดัชนีเฟรม RALLY เดิม](evidence/2026-12-05-boink-dosbox-handoff/rally-stock-ready.json) · [ดัชนีเฟรมรอบเก็บสถานะ](evidence/2026-12-05-boink-dosbox-handoff/rally-observed-ready.json) · [ภาพ Scotland พร้อมออกตัว](evidence/2026-12-05-boink-dosbox-handoff/scotland-ready.png)

## พิกัดและข้อสังเกต

ใช้หลักฐาน REA `ev_b25691cb8cd766b68aba8c9fd6eb0b1c14baaadc45ac96ba8f0cbdba1bf49a21` ของต้นฉบับ `RALLY.EXE` SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` เลือกจุดก่อน DOS EXEC ที่ image offset `0x0A14` และตรวจ `B8 00 4B CD 21` ด้วย GNU objdump ตัวสคริปต์ต่อโค้ดของโปรแกรมตรวจที่ image `0x1260` ในสำเนา RALLY แทนห้าไบต์ดังกล่าวด้วย `E9 49 08 90 90` และอัปเดตความยาว MZ ตัวตรวจเก็บรีจิสเตอร์และสถานะแล้วทำ `MOV AX,4B00h` กับ `INT 21h` ตามเดิม ก่อนกระโดดกลับ `0x0A19` ให้ RALLY กู้ stack เดิม โค้ดนี้ใช้เฉพาะรอบเก็บบล็อก ส่วนรอบยืนยันการอ่านแผนที่และภาพพร้อมออกตัวแยกรันจาก `RALLY.EXE` เดิม [หลักฐาน REA](evidence/2026-12-05-rally-rebuild/exec.rea.json) · [assembly ก่อนแพตช์](evidence/2026-12-05-boink-dosbox-handoff/rally-exec-original.asm) · [assembly ของจุดตรวจ](evidence/2026-12-05-boink-dosbox-handoff/rally-exec-probe.asm) · [ซอร์สโปรแกรมตรวจ](../tools/decomp/tests/boink_dosbox_handoff_observer.S)

ทดลองติดตั้งโปรแกรมตรวจแบบ COM resident ที่ดัก `INT 21h` ก่อนเลือกจุดตรวจใน RALLY รอบต้นฉบับหลายครั้งวาด BOINK ถึงภาพท้ายฉากและรีเซ็ต DSP แต่หมดเวลาก่อนเปิด ROAD รอบควบคุมที่ใช้ RALLY ตรงจากชุดเกมอ่าน `LEVEL00.MAP` ได้ และ COM resident รอบที่เปลี่ยน protected cycles เป็น 55,000 ก็เก็บบล็อกครบ ผลที่สังเกตได้คืออาการไวต่อสภาพการรัน สาเหตุระดับคำสั่งในรอบ COM ยังไม่ได้ยืนยัน จึงใช้จุดตรวจ DOS EXEC ในสำเนา RALLY และรันควบคุม RALLY เดิมที่ config เดียวกันแทน

## ทำซ้ำ

รันจากรากโครงการด้วย GNU Binutils, Python และ DOSBox Staging ใช้ `ffmpeg` เมื่อถอดเฟรมจาก AVI คำสั่งด้านล่างสร้างผลลัพธ์คนละไดเรกทอรี เก็บรายงาน JSON, config, `dosbox.log` และ AVI รายงานรอบเก็บสถานะยังระบุ SHA-256 ของภาพ BOINK ก่อนส่งต่อ ข้อมูลบล็อก และผลอ่านจริงจากไฟล์สนาม ระบุไดเรกทอรีผลลัพธ์ชื่อใหม่ทุกครั้ง

```sh
game=build/boink/rebuild/verified-c/game
dosbox=runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
candidate=build/boink/dosbox-1-3-8/candidate-check/BOINK.EXE
python3 -B tools/decomp/tools/check_boink_dosbox_handoff.py \
  "$game" "$dosbox" "$candidate" build/boink/dosbox-1-3-8/recheck-observed \
  --timeout 57 --retry-reference --video-seconds 7
python3 -B tools/decomp/tools/check_boink_dosbox_handoff.py \
  "$game" "$dosbox" "$candidate" build/boink/dosbox-1-3-8/recheck-stock \
  --timeout 57 --retry-reference --unmodified-rally --video-seconds 7
python3 -B IMPLEMENTATION_LOG/evidence/2026-12-05-boink-dosbox-handoff/check_ready_frames.py \
  build/boink/dosbox-1-3-8/recheck-stock
```

ตัวตรวจภาพใช้ Pillow อ่าน HUD จากภาพตัวอย่างขนาด 320×200 แล้วค้นเฟรมที่มี HUD เดียวกันในช่วงท้ายของ AVI ทั้งสองฝั่ง แฮช RGB ที่ตรงกันต้องครอบคลุมทั้งเฟรม ตัวอย่างการอ่านเฟรมรายงานรอบ RALLY เดิมด้านล่างใช้ดัชนีเริ่มจากศูนย์ ดัชนีในการจับรอบใหม่อาจเลื่อนได้ตามเวลาตอบรับอินพุต

```sh
race=build/boink/dosbox-1-3-8/rally-stock
ffmpeg -v error -i "$race/reference/capture/video0001.avi" \
  -vf 'select=eq(n\,2580)' -pix_fmt rgb24 -frames:v 1 -f rawvideo "$race/reference-ready.rgb"
ffmpeg -v error -i "$race/rebuilt/capture/video0001.avi" \
  -vf 'select=eq(n\,2568)' -pix_fmt rgb24 -frames:v 1 -f rawvideo "$race/rebuilt-ready.rgb"
cmp "$race/reference-ready.rgb" "$race/rebuilt-ready.rgb"
```
