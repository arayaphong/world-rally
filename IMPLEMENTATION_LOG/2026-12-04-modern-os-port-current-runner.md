# เส้นทางรันโปรแกรม DOS ก่อนเริ่ม modern-os-port

4 ธันวาคม 2026 · `modern-os-port` ที่คอมมิต `b5efff15ebf4426b937fd427a13b75bebc1352d4` · คำค้น `RealMode::step`, DOS EXEC, MZ, PMODE/W, LE, `libx86emu`, VGA, PIT, PIC, DMA

คำถามคือโค้ด Linux ทำงานส่วนใดเอง โค้ด DOS ส่วนใดยังรันเป็นคำสั่ง x86 และตัวรันส่งการควบคุมและสถานะข้ามขอบเขตนั้นอย่างไร ใช้การอ่านซอร์สตัวรันเทียบกับ trace ของชุดเกมที่ติดตั้งจริง และเชื่อมกับผลตรวจตำแหน่งและภาพเดิม [แผนตัวรัน](LEAN_GAME_RUNNER_PLAN.md) · [การถอด LZEXE](2026-12-04-remove-lzexe.md) · [เฟรม VGA จากชุดติดตั้ง](2026-12-04-fade-framebuffer.md)

## สิ่งที่พบในซอร์ส

| ส่วน | หน้าที่และขอบเขต |
| --- | --- |
| ตัวเรียกจาก Linux | `run.sh` เรียก `play-world-rally.sh` ซึ่ง `exec` ไฟล์ ELF `rally` พร้อม `--play` และพาธ `WorldRal/RALLY.EXE` ในชุดติดตั้ง ELF ใช้ `libx86emu.so.3`, X11 และ ALSA [ตัวเรียกเกม](../play-world-rally.sh) |
| ตัวโหลด `load_mz()` | อ่านขนาด image, relocation, CS:IP และ SS:SP จากหัว MZ จัดโปรแกรมใน `RealMode::memory` ที่ `PSP + 0x10` พารากราฟ บวก load segment เข้ากับ word ตาม relocation แล้วตั้ง `DS`, `ES` ให้ชี้ PSP พื้นที่จำลองเริ่มที่ 1 MiB ส่วน conventional memory สิ้นสุดที่ segment `A000h` [ตัวโหลด MZ](../runner/mz.cpp) · [หน่วยความจำและรีจิสเตอร์](../runner/real_mode.h) |
| CPU ของโปรแกรมแม่ | `run_startup()` วนเรียก `RealMode::step()` ตัวแปล C++ ดึง opcode จาก CS:IP แล้วปรับรีจิสเตอร์ แฟล็ก สแตก และ RAM ตามคำสั่งที่รองรับ เมื่อเจอ `INT` จะส่งหมายเลข interrupt ให้ลูปด้านนอกจัดการ เช่น `INT 10h` ให้ `VideoBios` และ `INT 21h` ให้ `Dos` [ลูปตัวรัน](../runner/main.cpp) · [ตัวแปลคำสั่ง](../runner/real_mode.cpp) |
| DOS EXEC และการคืนผล | `INT 21h / AX=4B00h` รับชื่อจาก `DS:DX` ลูปอ่านขั้นที่ `DS:04F1h` เพื่อเลือกฟังก์ชันที่รองรับ `Dos::execute()` แปลงชื่อ DOS เป็นไฟล์ Linux เก็บ CPU/PSP/ขอบเขตหน่วยความจำ/DTA ของแม่ แล้วสร้าง PSP กับ environment ให้ลูกใน RAM เดียวกัน เมื่อลูกจบผ่าน `AH=4Ch` ทางที่กลับแม่จะกู้สถานะเดิมโดย `Dos::resume_parent()` และส่งรหัสผ่าน `AH=4Dh` เกมคัดลอกสถานะฉาก 219 ไบต์ผ่าน `A000:FA00` เอง ส่วนทาง `ROAD` ปัจจุบันคืนค่าจาก `run_startup()` โดยตรง [DOS EXEC](../runner/dos.cpp) · [การส่งต่อระหว่างฉาก](../docs/architecture/game-runtime.md#shared-state) |
| CPU ของโปรแกรมลูก | `start_guest_cpu()` สร้าง CPU ของ `libx86emu` ชี้ page เข้า RAM ชุดเดิม เติมรีจิสเตอร์ และติด callback สำหรับ interrupt กับ I/O `FADE` ที่คลายแล้วใช้ทางนี้ใน real mode ส่วน `SETUP`, `SPLIT`, `BIGI`, `START`, `HISCORE`, `INTRO2`, `BOINK` และ `ROAD` ผ่าน `start_pmode_child()` ซึ่งขยาย RAM เป็น 16 MiB และติด real-mode DOS bridge โค้ด PMODE/W ที่ติดมากับ EXE เป็นผู้เข้า protected mode โหลด LE และทำ fixup ตัวรันตรวจ descriptor และจุดส่งเข้าโค้ด 32 บิต [CPU ของลูก, PMODE/W และ LE](../runner/protected_mode.cpp) |
| การเชื่อม DOS และอุปกรณ์ | `INT 21h` ใน protected mode ส่งเข้าตัวจัดการใน IDT ของ guest ส่วนบริการ DOS ที่ผ่าน real-mode bridge มาถึง `Dos::interrupt()` ซึ่งใช้ไฟล์บน Linux แล้วส่งค่าและ carry กลับ `IN`/`OUT` ผ่าน callback ที่ตอบพอร์ต VGA, PIT, PIC, คีย์บอร์ด และ Sound Blaster/DMA ฝั่งแสดงผลใช้ดัชนีจาก `A0000h` 64,000 ไบต์กับ DAC ทำ RGB 320×200 ให้ X11 ปุ่ม X11 แปลงเป็น scan code ที่ guest อ่านจาก `60h` ส่วน ROAD ใช้ PCM ที่ DMA จำลองอ่านจาก RAM ส่งต่อให้ ALSA [callback และ IRQ](../runner/protected_mode.cpp) · [ภาพและปุ่ม](../runner/frontend.cpp) · [เสียงออกจากโฮสต์](../runner/audio_output.cpp) |

## การตรวจจากชุดติดตั้ง

| ไฟล์ | SHA-256 |
| --- | --- |
| `runtime/rally` | `b99ec767e153dab00520b8d077f1da6b582f5c768157dcb2554b6b8bc7d81f7f` |
| `WorldRal/RALLY.EXE` | `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` |
| `WorldRal/SETUP/SETUP.EXE` | `58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8` |
| `WorldRal/LOGO/FADE.EXE` | `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` |
| `WorldRal/ROAD.EXE` | `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` |

ตัวอย่างคำสั่งจากโฟลเดอร์ชุดพร้อมเล่น

```sh
readelf -d runtime/rally
./runtime/rally WorldRal/RALLY.EXE
./run.sh --step 2.11 > boot-to-start.trace
```

รอบตรวจคำสั่งแรกได้ `1000:0000` และคำสั่ง `E9 7C 0F` ไป `1000:0F7F` รอบเปิดเกมพบ EXEC ที่ `1000:0A17` สำหรับ SETUP ซึ่งเข้า MZ ที่ `1283:005E` การเขียน CR0 เกิดที่ `1283:09E6` แล้วเข้า LE ที่ selector:offset `0860:0002EF70` ด้วย code segment 32 บิต หลัง SETUP จบ แม่กลับมาที่ `1000:0A19` และเรียก FADE ใน real mode ที่ MZ entry สัมพัทธ์ `0000:0CC8h` FADE คืนรหัส `0` แล้ว RALLY เรียก SPLIT, BIGI และ START จนถึงลูปรอที่ LE object 1 + `231E1h` เฟรมเมนูได้ FNV-1a ของดัชนีพิกเซล `141B4EC8h` ตัวตรวจ `scripts/verify_runner.py --step 2.2` ผ่านการตรวจ relocation ของ FADE ที่ load segment สองค่า [trace จากตัวรันชุดติดตั้ง](evidence/2026-12-04-modern-os-port-current-runner/boot-to-start.trace)

## ข้อสรุปสำหรับขอบเขตงานพอร์ต

ขอบเขตการถอดการจำลอง CPU มีทั้งตัวแปลของ RALLY และ `libx86emu` ของฉากลูก ฟังก์ชัน C++ อย่าง `run_fade()` เป็นทางเข้าไปขับ CPU ของ guest ในแบบเดิม การเรียกฉากโดยตรงบนโฮสต์จึงต้องมีตัวฉากที่ทำงานเป็นโค้ด native พร้อมข้อตกลงการรับส่งสถานะ ผลออก และบริการภาพ เวลา อินพุต ไฟล์ และเสียง จุดตรวจรอบนี้อยู่ที่เมนู START และใช้ trace แบบไม่มีหน้าต่าง ส่วนทางวิ่งสนามอ้างจากซอร์สและผลตรวจเดิม [ชุดตรวจสนามและเสียงเดิม](2026-12-03-runner-phase-3E.md)
