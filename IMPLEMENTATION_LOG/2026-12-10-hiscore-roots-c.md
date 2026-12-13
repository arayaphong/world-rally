# 1.3.10.3 · ย้ายตัวอ่าน ROOTS.DIR ของ HISCORE เป็น C

10 ธันวาคม 2026 · `HISCORE.EXE`, `ROOTS.DIR`, `SETUP.CFG`, program root, resource root · [แผนหลัก](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน) · [ตัวอ่าน SETUP.CFG](2026-12-10-hiscore-setup-c.md)

| ไฟล์ | SHA-256 |
| --- | --- |
| `WorldRal/HISCORE/HISCORE.EXE` จากชุดเกม WAV | `514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d` |
| บิลด์ C ของข้อ 1.3.10.2 | `d2240400f39ceefcfc3e44f2615094c125af20ba084c9db70bd3da5861c0e0ea` |
| บิลด์ C ของข้อ 1.3.10.3 | `ddcacc436897994333fdd952546daa1e3d69502431c3f22d4cf878b02f501eeb` |

## พฤติกรรมที่พบและทางเรียกใหม่

REA 6.10.1 กับ Ghidra 12.2 วิเคราะห์ตัวอ่านที่พิกัด `0x3354b` ใน ELF ที่แปลงจาก LE อ้างอิง SHA-256 `5ef9407eff6709e333193b63133ccd0372bd05e9097a6732d1ea5cb04f3431c4` พิกัดใน ELF บวก `0x10000` จาก offset ของ LE object 1 ตรวจขอบเขตของตัวค้น CR จาก assembly เพราะ pseudocode แสดงผลคืนจากตัวค้นเป็น pointer โดยไม่มีเงื่อนไขเมื่อหา CR ไม่พบ ตัวอ่าน C ถูก inline ใน `hiscore_read_setup 0x150e0f` ของ ELF payload SHA-256 `d20fdc605d214e48695ad9a84e395bc7e9bf15c7d640c56a148b3443ad70d9f4` [REA ของตัวอ่านเดิม `ev_49550a007be34d480177622526d025d80ce70ac5c687ecb85e8bf689060b2eff`](evidence/2026-12-10-hiscore-roots/reference-roots.rea.json.gz) · [REA ของบิลด์ C `ev_bf9cdcf1d80ae4d275b109053fba919e9ac0794cebe804e1f4d4d0b32742858f`](evidence/2026-12-10-hiscore-roots/candidate-roots.rea.json.gz) · [คำสั่ง assembly](evidence/2026-12-10-hiscore-roots/reference-sites.asm)

- รูทีนเดิม `0x2354b` เปิดชื่อ `roots.dir` ที่ `0x2332d` ผ่าน DOS `3D00h` อ่านสูงสุด `200h` ไบต์เข้า `0x2312d` ด้วย `3Fh` แล้วปิดด้วย `3Eh` ตัวค้น `0x23370` หา CR ในช่วงสูงสุด `400h` ไบต์ต่อครั้ง ตัวอ่านแทน CR แรกด้วยศูนย์ ข้ามสองไบต์ไปยังต้นบรรทัดถัดไป แล้วแทน CR ที่สองด้วยศูนย์ เก็บตัวชี้สองค่าไว้ที่ `0x23337` และ `0x2333b` ตัวอ่านคะแนนใช้ทั้งสองค่า ตัวอ่าน SETUP ใช้ตัวชี้ทรัพยากรตอนย้ายไปไดเรกทอรีข้อมูล
- C ใช้ DOS และบัฟเฟอร์เดิม อ่านก่อน `SETUP.CFG` จำกัดการค้นทั้งสองบรรทัดตามจำนวนไบต์ที่อ่านจริง รองรับบรรทัดพาธทรัพยากรที่จบตรง EOF เมื่อมีพื้นที่ในบัฟเฟอร์สำหรับไบต์ศูนย์ตามแบบที่ RALLY รองรับ ไฟล์หาย อ่านไม่ได้ มีพาธไม่ครบ หรือไม่มีที่ว่างสำหรับไบต์จบ ส่ง DOS 2 ผ่านตัวรายงานข้อผิดพลาดทรัพยากร การรับ EOF กับการระบุไฟล์ผิดรูปแบบเป็นพฤติกรรมที่เลือกสำหรับบิลด์ C [ซอร์ส C](../tools/decomp/src/dos/hiscore_runtime.c) · [ตัวอ่าน ROOTS ของ RALLY](../tools/decomp/src/dos/rally_main.c)
- ทางเชื่อมที่ `0x22b99` ยังใช้ไบต์ `E8 CB CC 12 00` จากข้อก่อนและไป `0x14f869` เหมือนเดิม การเปลี่ยนอยู่ใน payload ตัวอ่าน C โดยนำการเรียกเดิม `CALL 0x2354b` ที่ `0x150e19` ไบต์ `E8 2D 27 ED FF` ออกจากทางเดิน ตัวตรวจยืนยัน LE fixup 1,327 รายการ [ตำแหน่งแพตช์และสัญลักษณ์](evidence/2026-12-10-hiscore-roots/patch.json) · [คำสั่ง C หลังลิงก์](evidence/2026-12-10-hiscore-roots/candidate-sites.asm) · [บัญชีรูทีน](evidence/2026-12-10-hiscore-roots/procedures.csv)

## ทำซ้ำและผลตรวจ DOSBox

ใช้ GCC 16.2.1, GNU Binutils 2.47, Python 3 พร้อม Pillow, FFmpeg/ffprobe และ DOSBox Staging 0.83.1 รันจากรากโครงการที่มีชุดเกม WAV ใน `WorldRal/` และ `wrf/` เลือกไดเรกทอรีเอาต์พุตใหม่ [สคริปต์ตรวจรับ](../tools/decomp/tools/verify_hiscore_runtime.sh)

```sh
bash tools/decomp/tools/verify_hiscore_runtime.sh build/hiscore/roots-repro \
  runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
```

- บิลด์ซ้ำสองครั้งได้ไฟล์ตรงกัน ตรวจ 20 กรณี แบ่งเป็น 17 กรณีที่เทียบกับอ้างอิงและ 3 กรณีที่ตรวจพฤติกรรมไฟล์ขอบเขตของบิลด์ C โพรบจับ pointer เป็น offset จากบัฟเฟอร์และอ่านกลับเป็นพาธ กรณีไฟล์ 512 ไบต์ที่มีพาธตัวพิมพ์เล็กและย้ายข้อมูลไป `c:\other\` ให้พาธและผล DOS ตรงกัน กรณีไม่มี `ROOTS.DIR` ส่ง DOS 2 พร้อมชื่อไฟล์ตรงกันทั้งสองบิลด์ [โพรบ](../tools/decomp/tests/hiscore_setup_probe.S) · [ตัวตรวจ](../tools/decomp/tools/check_hiscore_runtime_dosbox.py) · [ผลตรวจรันไทม์](evidence/2026-12-10-hiscore-roots/runtime-report.json)
- บิลด์ C ผ่านเมื่อไฟล์จบหลังพาธที่สองโดยไม่มี CR สุดท้าย และส่ง DOS 2 เมื่อขาดพาธที่สองหรือพาธไม่จบในบัฟเฟอร์ 512 ไบต์ ตรวจกรณีเหล่านี้กับบิลด์ C โดยตรงจากสัญญาขอบเขตใหม่
- บิลด์จริงเปิด High Scores ผ่าน START แล้วกลับเมนูด้วย Escape ตรวจภาพ VGA, DAC, สถานะ 219 ไบต์ และเสียง PCM กับฐานอ้างอิง ภาพจุดตรวจเป็น framebuffer 320×200 ที่จับตอนพบ Escape ก่อนเฟดออก [ผลเส้นทางเมนู](evidence/2026-12-10-hiscore-roots/release-report.json) · [ผลภาพและสถานะ](evidence/2026-12-10-hiscore-roots/lifecycle-report.json) · [ภาพก่อนเฟด](evidence/2026-12-10-hiscore-roots/before-escape-fade.png) · [ผลเสียง](evidence/2026-12-10-hiscore-roots/audio-report.json)

งานค้างของ 1.3.10 ยังรวม `0x234fc` และ `0x2352d` สำหรับเปลี่ยน drive/directory ตลอดจนการตรวจ VGA การตั้งจังหวะภาพ และไดรเวอร์อินพุตเสริม ชุดเกมใน workspace ไม่มีไฟล์ไดรเวอร์ `*.FSD` การทดสอบทางไดรเวอร์พร้อมใช้งานจึงใช้โพรบจำลอง [บัญชี LE](evidence/2026-12-10-hiscore-roots/coverage.json)
