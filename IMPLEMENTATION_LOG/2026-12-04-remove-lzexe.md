# ถอด LZEXE ออกจาก FADE.EXE

4 ธันวาคม 2026 · คำค้น FADE.EXE, LZEXE 0.91, LZ91, DOS MZ, relocation, VGA · [แผน](REMOVE_LZEXE_PLAN.md) · [ตำแหน่งเดิมในชุดเกม](2026-12-04-lzexe-inventory.md) · [ผลเดิมจาก stub](2026-12-03-runner-phase-2-1-2.md)

## สิ่งที่เปลี่ยนและพิกัด

```diff
- DOS EXEC → MZ ที่ 0406:000Eh → stub LZEXE → โค้ด FADE ที่ 0000:0CC8h
+ ตอนติดตั้ง ตรวจ SHA-256 ต้นทาง → คลาย image และ relocation → เขียน FADE แบบ MZ
+ DOS EXEC → โหลด image และ apply ตาราง relocation → โค้ด FADE ที่ 0000:0CC8h
```

แก้ไฟล์ `WorldRal/LOGO/FADE.EXE` และ `wrf/LOGO/FADE.EXE` เป็น MZ ตัวเต็มรุ่นเดียวกัน ใช้ทางชื่อ EXE เดิมจาก RALLY และบริการ VGA, DOS และ real-mode interrupt ที่ฉากเรียก ตัวรันใช้ตำแหน่งเริ่มต้นจากหัว MZ จึงตัดทางรอ stub และ far JMP ออกจาก `run_fade()` ในตัวโหลด `load_mz()` ตรวจขอบเขตตารางและคำปลายทางใน image จากนั้นบวก load segment แบบ 16 บิตลงในสำเนาก่อนคัดเข้า RAM ของเกม [ตัวโหลด MZ](../src/runner/mz.cpp) · [ทางรัน FADE](../src/runner/protected_mode.cpp)

| ข้อมูล | ต้นทางจาก ZIP | ชุดหลังคลาย |
| --- | --- | --- |
| SHA-256 | `21812675bf6ccecc6265e24d53bb0f8924b09c2713cc1c28b6390a8e4f9c5abd` | `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` |
| จุดเข้าในหัว MZ | `0406:000Eh` | `0000:0CC8h` |
| สแตกในหัว MZ | `1581:0080h` | `1551:0800h` |
| ขนาดหัว MZ | `0x20` ไบต์ | `0x240` ไบต์ |
| จุดเริ่มตาราง relocation | `0x1C` มีลายเซ็น `LZ91` และ e_crlc เป็นศูนย์ | `0x1C` มี relocation 136 รายการ |
| คำสั่งแรก | `50h` ที่ offset `0x408E` | `E9 A4 00` ที่ offset `0xF08` กระโดดไป `0000:0D6Fh` |

Private header ของ LZEXE ในไฟล์นี้เริ่มที่ `0x4080` สตรีม image อยู่ที่ `0x20` และสตรีม relocation อยู่ที่ `0x41D8` หรือ private header + `0x158` ตัวคลาย Python อ่าน flag word ที่สอดประสานกับคำสั่ง literal หรือ back-reference แล้วสร้างคู่ offset และ segment จากผลรวมของ delta การตรวจพบ image ยาว `0x154F6` ไบต์ relocation แรกอยู่ที่ image + `0x30` และตัวท้ายที่ `0x154F4` ใช้ข้อมูลค่าเผื่อหน่วยความจำของต้นทางกับขนาด stub ในการคืน e_minalloc เป็น `0x82` พารากราฟ [โครงสร้าง LZEXE จากผู้เขียน](https://bellard.org/lzexe/) · [การอ่าน image และ relocation ใน UNLZEXE](https://github.com/mywave82/unlzexe/blob/master/unlzexe.c) · [ตัวคลายของชุดติดตั้ง](../tools/prepare-world-rally/unpack_fade.py)

## การเทียบกับ stub เดิม

ใช้บิลด์ตัวรันชั่วคราวจากรุ่นที่ยังมี `FadeCheckpoint::unpack` เพิ่มการ dump จาก `address(load, 0)` ยาว `0x16000` ภายหลัง `check_fade_unpack` ยืนยัน far JMP แล้วและก่อนคืนจากจุดตรวจ ขั้นแรกโหลดจากพาธเดิม ครั้งที่สองแก้ `RALLY.EXE` ในสำเนาทดสอบที่ file offset `0xBFD` จาก `82 02` เป็น `90 02` เพื่อเลื่อนฐานโหลดขึ้น `0xE` พารากราฟ นำเฉพาะช่วง load image `0x154F6` ไบต์มาเทียบกับ MZ ที่สร้าง แล้วนำแต่ละ word ใน relocation มาบวก load segment ก่อนเปรียบเทียบ

| Load segment | SHA-256 ของ image ที่ปรับ relocation แล้ว | FNV-1a | Word แรกหลัง relocation | ไบต์ที่ต่างจาก RAM หลังคลาย |
| --- | --- | --- | --- | --- |
| `1283h` | `1fcb7d07d1649c9783cbfdc8d5ec0b36acecbfc042c6edd25a4b58abc00eb324` | `3A2189B8h` | `17A1h` | 0 |
| `1291h` | `0f72245c8b42942b0612cf552919772220636d7a1dca6595ac66345fee86c8eb` | `8D2BCBE0h` | `17AFh` | 0 |

จุดตรวจ 2.2 ของตัวรันใหม่เปรียบเทียบ FNV-1a ของ image จริงใน RAM และ word แรกกับค่าข้างต้น ก่อนให้ CPU รันคำสั่งแรกใน real mode กรณีอินพุตทดสอบ ได้แก่ ตารางเริ่มชิดปลายหัวจนเกินพื้นที่ relocation ชี้ออกนอก image ไฟล์สิ้นสุดกลางตาราง และแก้ไบต์แรกที่จุดเข้าเป็น HLT การลองตัวตรวจครั้งแรกพบข้อความ error ที่คาดคลาดเคลื่อน ตัวโหลดปฏิเสธ target ที่เสียตามที่ออกแบบ จากนั้นแก้ข้อความที่ตัวตรวจคาดให้ตรงแล้วผ่าน

## สร้างและทดสอบซ้ำ

ดึง FADE ที่บีบอัดจาก ZIP ไปยังไดเรกทอรีชั่วคราว แล้วใช้คำสั่งนี้เขียน EXE ตัวเต็มทั้งสองสำเนา สคริปต์จะพิมพ์แฮช ขนาด image จำนวน relocation จุดเข้า และสแตก การสร้าง ZIP app เก็บตัวคลาย Python และแฮชของต้นทางกับผลลัพธ์ใน manifest format 3 ตัวติดตั้งตรวจว่าสำเนาสองไฟล์ตรงกันก่อนคลายระหว่างเตรียมพื้นที่ชั่วคราว

```sh
work=$(mktemp -d /tmp/wrf-fade.XXXXXX)
unzip -p World_Rally_Fever_-_Born_on_the_Road_1996.zip WorldRal/LOGO/FADE.EXE > "$work/FADE.packed.EXE"
python3 tools/prepare-world-rally/unpack_fade.py "$work/FADE.packed.EXE" WorldRal/LOGO/FADE.EXE
python3 tools/prepare-world-rally/unpack_fade.py "$work/FADE.packed.EXE" wrf/LOGO/FADE.EXE
cmp WorldRal/LOGO/FADE.EXE wrf/LOGO/FADE.EXE
./scripts/build_runner.sh
for step in 2.1 2.2 2.3 2.4 2.5 2.11; do
    python3 scripts/verify_runner.py --step "$step" || exit
done
./scripts/build_prepare_bundle.sh
python3 scripts/verify_prepare_bundle.py --output /tmp/wrf-fade-evidence
```

รอบ 2.4 ยืนยันดัชนีพิกเซล MicroProse และ Team17 ตรงกับ `LOGO.DAT` และพาเลตเปลี่ยนระหว่างตัวอย่าง 2.5 ยืนยัน FADE คืนรหัส 0 และ RALLY ขอ SPLIT ขั้น 8 จากนั้น 2.11 เข้าเมนู START พร้อมเสียง BIGI ที่ DMA อ่านจาก WAV ชุดตรวจย้อนหลัง 1.1–1.9 ผ่านครบ

รอบตรวจชุด `.pyz` แบบออฟไลน์ผ่านจากโฟลเดอร์ใหม่และย้ายเกมแล้ว ตรวจทั้งสองสำเนา FADE, WAV ทั้ง 18 ไฟล์ และตัวรันที่ `run.sh` เรียกจริง จากนั้นขับ Scotland และพบเพลงกับเครื่องยนต์ใน PCM เดียวกัน รวม 406,570 ตัวอย่างจาก DMA และช่วงตรงกัน 51 ช่วงในสัญญาณ monitor ลำโพง ไฟล์ `.pyz` ที่ตรวจมี SHA-256 `7ce3657b09b644affe070af60615ed7ee67f0c399e742e17e2477bd5179145ac`

เฟรม `world-rally-fade-microprose.png` และ `world-rally-fade-team17.png` เป็นพื้นที่วาด Mode `13h` ขนาด 320×200 ที่อ่านจาก X11 รอบแรกเก็บภาพช่วงต้นเฟดจึงเห็นโลโก้มืด รอบถัดไปใช้อินเด็กซ์สีสว่างสุดจากแต่ละระเบียนใน `LOGO.DAT` แล้วรอพิกเซลตัวอย่างถึง 70% ของความสว่างในพาเลตก่อนจับภาพ [หลักฐานและบทฉากเปิด](IMPLEMENTATION_LOG/docs/evidence.md#fade)
