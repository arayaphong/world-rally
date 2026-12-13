# ออกจากการแข่งขัน Scotland ผ่านเมนู QUIT ใน DOSBox

6 ธันวาคม 2026 (Asia/Bangkok) · คำค้น ROAD.EXE, pause menu, QUIT, Scotland, LEVEL00.MAP, A000:FA00, RALLY.EXE, START.EXE

จุดตรวจของเฟส 1.3.9 คือขับให้เริ่มรอบแรก กด `Esc` เลือก `QUIT` แล้วให้ `ROAD.EXE` คืนสถานะจน `RALLY.EXE` เปิด `START.EXE` รอบใหม่ ชุดทดสอบใช้ ROAD รุ่นแพตช์ WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` และ BOINK ที่บิลด์จาก C SHA-256 `cf06358fbf91310badfb076e69e43a399a45e5a792e288a7d463293c97c539d7` สคริปต์ส่งคีย์ไปยังหน้าต่างของ DOSBox Staging `0.83.1 (8888e)` ตาม PID [แผนเฟส 1.3.9](ROAD_PHASE_1_3_9_PLAN.md) · [สคริปต์ทดสอบ](../tools/decomp/tools/check_road_quit_dosbox.py)

## ทางกดออกและการวัดผล

| จุดตรวจ | ตำแหน่ง | พฤติกรรมที่อ่านจากคำสั่ง |
| --- | --- | --- |
| เปิดเมนูพัก | ROAD LE object 1 `0x59DBD` / file `0x67BBD` | เมื่อตัวนับหลังออกตัวถึงเกณฑ์จึงรับ `Esc` จาก `DS:[0x5E4]` แล้วเปิดเมนูโดยตั้งรายการเป็น 0 (`CONTINUE`) |
| เลื่อนขึ้นจากรายการแรก | ROAD LE object 1 `0x59EED`, `0x59F40` / file `0x67CED`, `0x67D40` | สแกนโค้ด `0x48` ผ่าน `DS:[0x62B]` ลดดัชนีจาก 0 และวนไป 2 (`QUIT`) |
| ยืนยัน `QUIT` | ROAD LE object 1 `0x59E5A` / file `0x67C5A` | ตั้งสถานะสิ้นสุดเป็น 2, ธง quit ที่ `DS:[0x59E77]` เป็น 1 และตัวนับเฟดเป็น `0xC8` |
| เขียนผล | ROAD LE object 1 `0x2471D` → `0x246B1` / file `0x3251D` → `0x324B1` | ตรวจธง quit แล้วบันทึก DWORD `1` ที่ `A000:FA00 + 0xCB` และ magic `0x12345678` ที่ `+0xD3` |
| คืนเมนู | RALLY MZ image offset `0x0C99` / file `0x0E99` | หลังเรียกตัวคัดลอกไปที่ `DS:0610` จึงอ่าน `DS:06DB` แล้วเขียน AL ลง `DS:04F1` ที่ file offset `0x0EB3` ค่า `1` เลือก `START.EXE` |

อ้างตำแหน่งในไฟล์ที่ใช้รันด้วย `objdump` โค้ด ROAD อยู่ในโครงสร้าง MZ+LE ของเดิม พิกัด object 1 มาจากผังเพจของรุ่น WAV [คำสั่งและไบต์ของแต่ละจุด](evidence/2026-12-06-road-quit-dosbox/quit-sites.asm) · [ผัง MZ+LE](2026-12-06-road-le.md) · [ตัวสลับโปรแกรมของ RALLY](2026-12-02-rally-dispatch.md)

ช่วงเข้าแข่งใช้ BOINK จาก C และ ROAD รุ่นแพตช์ WAV ที่ตรวจแฮชแล้ว เครื่องมือวัดเพิ่มเฉพาะในสำเนา RALLY โดยใช้โพรบเดียวกับการทดสอบจบปกติ ที่ file offset `0x0E99` เปลี่ยน `E8 61 FC` เป็น `E8 C4 05` เพื่อเรียกโพรบ โพรบเรียกตัวคัดลอกเดิม ถ่ายบล็อก 219 ไบต์จาก VGA และบัฟเฟอร์ของ RALLY ด้วย DOS file write แล้วคืนรีจิสเตอร์และ flags ให้ทางเลือกโปรแกรมถัดไป ส่วนโพรบ 136 ไบต์ต่อท้ายที่ `0x1460` และ MZ header ตำแหน่ง `0x02` เปลี่ยน `60 00 0B 00` เป็น `E8 00 0B 00` แฮชต้นทางของ RALLY คือ `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` [ซอร์สโพรบ](../tools/decomp/tests/rally_road_result_probe.S) · [รอบจบการแข่งขันก่อนหน้า](2026-12-06-road-finish-dosbox.md)

## ผลจาก DOSBox

- รถข้ามเส้นเริ่มถึงรอบ 1/4 แล้วเมนูพักแสดงเคอร์เซอร์ที่ `QUIT` การกด Enter เริ่มที่ 52.675 วินาทีหลังเปิด DOSBox และตัวเฝ้าไฟล์เห็นการอ่าน `START.EXE` รอบที่สองที่ 53.943 วินาที จอแสดงเมนูหลักอีกครั้งและ log ไม่มีรายงาน illegal read หรือ write [ลำดับอ่านและกดคีย์](evidence/2026-12-06-road-quit-dosbox/quit-report.json)
- ผลจาก `A000:FA00` และหลัง RALLY คัดลอกไปที่ `DS:0610` ตรงกันครบ 219 ไบต์ ค่า `01 00 00 00` ที่ `0xCB` และ `78 56 34 12` ที่ `0xD3` ตรงกับทาง `QUIT` ค่า SHA-256 ของทั้งสองไฟล์คือ `2510ee7c42bebd171027313a566369dc4ad6b73b33d806c55d88b80e0e5571f0` [ผลจาก ROAD](evidence/2026-12-06-road-quit-dosbox/road.out) · [ผลหลัง RALLY คัดลอก](evidence/2026-12-06-road-quit-dosbox/rally.out)
- ภาพ VGA 320×200 มาจาก `build/road/phase-1-3-9/quit/recheck/capture/video0001.avi` เฟรม 3650 นับจากศูนย์เป็น `QUIT` ก่อนกดยืนยัน แฮช RGB `b4587e545d8af09de5bc6f06606bfe14084b75af6668449e9ee38ebb0b61a826` เฟรม 3890 เป็นเมนูหลักหลังกลับถึง START แฮช RGB `510c4376f59dac6d38dad26a1d551c40d9dfa77d5a3df007d7202b65061ec258` [จุดเลือก QUIT](evidence/2026-12-06-road-quit-dosbox/scotland-quit.png) · [เมนูหลักหลังกลับ](evidence/2026-12-06-road-quit-dosbox/start-return.png)
- รันซ้ำในสำเนาชุดเกมใหม่ด้วยคีย์และ config เดียวกัน ได้ transition `1` และแฮชของบล็อก 219 ไบต์เหมือนรอบยืนยันครั้งแรก DOSBox อ่าน `START.EXE` รอบใหม่ที่ 53.904 วินาทีและไม่มีรายงาน illegal read หรือ write [ผลรันซ้ำ](evidence/2026-12-06-road-quit-dosbox/repeat-report.json) · [บล็อก ROAD](evidence/2026-12-06-road-quit-dosbox/repeat-road.out) · [บัฟเฟอร์ RALLY](evidence/2026-12-06-road-quit-dosbox/repeat-rally.out)

## ทำซ้ำ

บน Linux/X11 ใช้ Python 3, `xprop`, GNU Binutils (`as`, `ld`, `nm`) และ DOSBox ที่มี `autotype` และ AVI capture ต้องใช้ชุดเกมที่เตรียม `WorldRal/` กับ `wrf/` ครบ ระบุโฟลเดอร์ผลลัพธ์ใหม่สำหรับแต่ละรอบ

```sh
python3 tools/decomp/tools/check_road_quit_dosbox.py \
  build/boink/rebuild/verified-c/game \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox \
  build/boink/dosbox-1-3-8/verified/BOINK.EXE \
  build/road/phase-1-3-9/quit/recheck
```

สคริปต์เริ่ม RALLY และกด Enter ตามลำดับการเข้า Scotland ที่ใช้ทดสอบอยู่ เมื่อ DOSBox อ่าน `TRACK05.WAV` จะรอ 8 วินาที ค้าง `KP_Up` 7 วินาที แล้วกด `Esc`, `KP_Up` และ `Enter` ทีละปุ่มโดยค้างปุ่มละประมาณ 220 มิลลิวินาที การจับเหตุการณ์อ่านไฟล์ใช้ inotify และเวลาที่ตัวทดสอบเห็นคิว ส่วนเวลาคีย์เก็บหลังส่งไปยังหน้าต่าง DOSBox

ผลที่คาดคือ `quit-report.json` แสดงการอ่าน `START → BOINK → ROAD → LEVEL00.MAP → TRACK05.WAV → START` และ `ROAD.OUT` ตรงกับ `RALLY.OUT` ทั้ง 219 ไบต์ โดยค่า transition เป็น `1` และ magic เป็น `0x12345678` ภาพจาก DOSBox อยู่ใน `capture/video0001.avi`

ใช้ `ffmpeg -i capture/video0001.avi -vf 'select=eq(n\,3650)' -frames:v 1 scotland-quit.png` จากโฟลเดอร์ผลลัพธ์เพื่อดึงเฟรมในรอบที่แนบ ตรวจเวลาคีย์กับ AVI ของรอบนั้นก่อนเลือกเลขเฟรมใหม่เมื่อรันซ้ำ

## รอบที่ใช้หาจังหวะคีย์

การลองเดิมใช้ `autotype` ตลอดถึง `escape … down down enter` และหยุดที่ 67 วินาทีโดยยังไม่เห็น START รอบใหม่ รอบตรวจเบื้องต้นจึงแยกทดสอบความยาวของการกดคีย์ใน DOSBox โดยเรียก ROAD จากโพรบรับบล็อก Scotland ได้ภาพเมนูพักที่ `LAP 1/4` ก่อนนำเวลาค้างปุ่มมาใช้ทั้งเส้นทาง โพรบเบื้องต้นนี้ใช้ตรวจวิธีส่งคีย์ ส่วนผลคืน RALLY ใช้การเรียกจากเมนูตามคำสั่งด้านบน [การทดลองเดิม](2026-12-02-road-race-flow.md) · [เวลาส่งคีย์เบื้องต้น](evidence/2026-12-06-road-quit-dosbox/pause-probe-capture.json) · [เฟรมเบื้องต้น](evidence/2026-12-06-road-quit-dosbox/pause-probe-pause.png)

รอบแรกที่ทดสอบทั้งเส้นทางใช้ `autotype` เข้าเมนู 20 ชุด AVI แสดง `CONTINUE` ในรอบ 1/4 ที่เฟรม 3498 แล้วกลับไปขับที่เฟรม 3540 ก่อนเวลาที่สคริปต์จะส่ง `KP_Up` เพื่อเลือก `QUIT` ตัวทดสอบรอครบ 105 วินาทีโดยยังไม่มีบล็อกขากลับ จังหวะดังกล่าวสอดคล้องกับ Enter ที่ยังเหลือจากการเข้าเมนู จึงลดชุด `autotype` เหลือ 13 ในรอบถัดไป [รายงานรอบแรก](evidence/2026-12-06-road-quit-dosbox/first-attempt.json) · [เมนูพัก](evidence/2026-12-06-road-quit-dosbox/first-pause.png) · [หลังกลับไปขับ](evidence/2026-12-06-road-quit-dosbox/first-resumed.png)
