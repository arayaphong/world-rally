# Modern OS Port 1.3 · บัญชี FADE และการตรวจ VGA retrace

5 ธันวาคม 2026 · `modern-os-port` · คำค้น FADE, vertical retrace, VGA status, BIOS Data Area, `0040:0063`, `3DAh`, `3BAh`, `RETF` · [แผนขั้น 1.3](MODERN_OS_PORT_PLAN.md#13-ถอดและแปลทีละฟังก์ชัน)

## บัญชีของ FADE

ใช้ `WorldRal/LOGO/FADE.EXE` จากชุดที่ `.pyz` เตรียมใหม่ในขั้น 1.2 มี SHA-256 `716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4` เปิดด้วย REA 6.10.1 และ Ghidra 12.2 โหมด `x86:LE:16:Real Mode` พบ 93 จุดเข้า รวมทางกระโดดต่อ 3 จุด บัญชีระบุ address ของตัววิเคราะห์, offset ใน image และในไฟล์, เป้าหมายของ thunk และลิงก์ตามชื่อรายงานทดสอบ สถานะ `verified` ต้องมีรายงานผลที่ตรงกับ SHA-256 และ offset ของไฟล์ มี 2 รูทีนที่ผ่านเงื่อนไขนี้ ได้แก่เขียน DAC ที่ `0x1026D` และรอ retrace ที่ `0x102A0` จุดที่เหลือมีสถานะ `listed` ตามหลักฐาน static [บัญชี CSV](evidence/2026-12-05-modern-os-port-1-3/fade-procedures.csv) · [รายงานพาเลตเดิม](evidence/2026-12-05-modern-os-port-1-2/palette-tests.json)

REA ให้หลักฐานบัญชีที่ `ev_8fb2be92dc2b68ef369f35234fc9ac108f90aa1a0199b5ad3cc03c9df113a8cd` ตรงกับรอบส่งออก pseudo-C 93 รายการที่มีอยู่ ฐานโหลดของตัววิเคราะห์คือ `0x10000` และหัว MZ ยาว `0x240` สำหรับตำแหน่งเหล่านี้ คำนวณ file offset โดยลบฐานโหลดจาก address แล้วบวกความยาวหัว MZ การนับนี้เป็นจำนวนรายการที่ Ghidra ตรวจพบ เป้าหมายของการเรียกแบบ indirect และขอบเขตของฟังก์ชันที่ตัววิเคราะห์ยังไม่พบต้องตรวจจากหลักฐานเพิ่ม [ชุดหลักฐาน REA](evidence/2026-12-05-modern-os-port-1-3/fade.rea.json) · [รอบส่งออก pseudo-C](2026-12-05-fade-rea-decompile.md)

## สัญญาของรูทีนรอ retrace

- รูทีนเริ่มที่ image offset `0x02A0` หรือ file offset `0x04E0` ยาว 30 ไบต์จนถึง `RETF` ตรวจตาราง relocation แล้วไม่มีรายการทับช่วงนี้ REA เห็น caller โดยตรงที่ `0x101A8` จากหลักฐาน caller `ev_3e71b40cdcb694d910870edccc2441af236931be4e0f3b5478dd911173572d96` ส่วน assembly คือ `ev_4e88f66c671fc2cf34aa3707d5d1f9f9df17fd52a998df5edb2e1d1d76c215c0` [ชุดหลักฐาน REA](evidence/2026-12-05-modern-os-port-1-3/fade.rea.json)
- far call ไม่มีพารามิเตอร์ อ่านฐาน CRT เป็น word จาก BIOS Data Area ที่ `0040:0063` แล้วบวก 6 เฉพาะไบต์ต่ำ วงแรกอ่านจากพอร์ตนั้นจนบิต 3 เป็น 1 วงที่สองอ่านจนบิต 3 เป็น 0 ถ้าวงแรกเห็นบิต 3 เป็น 1 ตั้งแต่ครั้งแรก จะรอให้ช่วง retrace ที่กำลังเกิดอยู่จบก่อนกลับ [ซอร์ส C](../tools/decomp/src/dos/vga_retrace.c)
- รีจิสเตอร์และตำแหน่งสแตกขากลับคงค่าเดิมตาม far ABI รวมถึง AX, DX และ ES คำสั่ง `TEST` ครั้งสุดท้ายให้ `ZF=1`, `PF=1`, `CF=0`, `OF=0`, `SF=0` โดย AF ไม่มีค่าที่กำหนด ตรวจ DF และ IF ว่าคงอยู่ตามสถานะเรียก ตัวเชื่อมอ่าน BDA เรียก C ที่คอมไพล์ด้วย GCC `-m16` แล้วคืนรีจิสเตอร์และแฟล็กที่รูทีนรับรอง [ตัวเชื่อม assembly](../tools/decomp/src/dos/vga_retrace_entry.S)

## ผลตรวจ

- ชุด COM ฉบับแรกฝัง 30 ไบต์จาก EXE ที่ตรวจแฮชแล้ว ฉบับที่สองฝัง C และตัวเชื่อมที่บิลด์ได้ 68 ไบต์ ตัวตรวจ libx86emu ใช้ COM และสแตกเดียวกับชุดตรวจพาเลต ป้อน CRT base และสถานะพอร์ตที่กำหนดล่วงหน้าให้ทั้งสองฉบับ ตรวจพอร์ต รวมลำดับการอ่านและการคืนถึง caller โดยเทียบครบ 6 กรณี ได้แก่ retrace ทำงานอยู่แล้ว หน่วงทั้งสองช่วง บิตสถานะอื่นเปลี่ยน พอร์ตขาวดำ การบวกที่ล้นไบต์ต่ำ และ `DF=1` [ผลตรวจ](evidence/2026-12-05-modern-os-port-1-3/retrace-tests.json) · [ตัวตรวจ I/O](../tools/decomp/tests/dos_far_trace.c)
- เพิ่มกรณีสัญญาณค้างต่ำและค้างสูง ทั้งสองฉบับยังขออ่านครั้งที่สี่หลังส่งค่าเดิมติดต่อกันสามครั้ง ตัวตรวจจบตรงคำขอที่เกินชุดอินพุต ผลนี้ตรวจว่ารูทีนยังรอเมื่อไม่เห็นขอบสัญญาณ [ผลจากสคริปต์](evidence/2026-12-05-modern-os-port-1-3/retrace-output.txt)
- ใน DOSBox ทั้งสองฉบับใช้ BDA และสถานะ VGA ที่ DOSBox จัดให้หลังเปิดโหมด 13h ตรวจการกลับจาก far call สแตก รีจิสเตอร์ แฟล็ก และ DAC ที่คงเดิม กรณี CRT ขาวดำและฐานทดสอบ `0x03FE` ใช้ค่าที่ป้อนใน libx86emu จุดตรวจของรอบนี้คือ far return และ VGA DAC readback [บันทึก DOSBox](evidence/2026-12-05-modern-os-port-1-3/dosbox-retrace.log)
- รอบแรกตัวตรวจคาดแฟล็ก `0x44` แต่รูทีนเดิมคืน `0x244` เพราะตัวตรวจเปิด IF ตั้งแต่ต้น แก้ค่าอ้างอิงให้รวม IF และแยก AF ซึ่งไม่มีค่าที่กำหนดหลัง `TEST` หลังขยายตัวตรวจให้รับ `IN` รันการตรวจพาเลตซ้ำครบทั้ง 7 กรณีและรายงาน JSON ตรงกับขั้น 1.2 ทุกไบต์

## ทำซ้ำ

ใช้ชุดพร้อมเล่นที่เตรียมตาม [ขั้น 1.2](2026-12-05-modern-os-port-1-2.md#ทำซ้ำ) กับ GCC, GNU Binutils, Python 3, libx86emu และ DOSBox Staging เวอร์ชันเดียวกัน คำสั่งแรกพิมพ์ผลทดสอบ 6 กรณีที่กลับจากรูทีน 2 กรณีที่รอต่อ และผล DOSBox คำสั่งที่สองสร้าง CSV ที่มี 93 แถวข้อมูล

```sh
wrf_game=/tmp/wrf-prepared
wrf_dosbox="$PWD/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox"
wrf_log=IMPLEMENTATION_LOG/evidence
python3 tools/decomp/tools/run_retrace_tests.py \
    "$wrf_game/WorldRal/LOGO/FADE.EXE" "$wrf_dosbox" /tmp/wrf-retrace-results
python3 tools/decomp/tools/index_fade_procedures.py \
    "$wrf_game/WorldRal/LOGO/FADE.EXE" "$wrf_log/2026-12-05-modern-os-port-1-3/fade.rea.json" \
    "$wrf_log/2026-12-05-modern-os-port-1-2/palette-tests.json" \
    /tmp/wrf-retrace-results/retrace-tests.json /tmp/wrf-fade-procedures.csv
```

เก็บหลักฐาน REA ใหม่ได้ด้วย `open_binary` ใช้ provider `ghidra` ตามด้วย `list_procedures` แบบ `complete`, `procedure_assembly` และ `procedure_callers` ที่ `0x102a0` แล้วใช้ `export_evidence_bundle` สร้าง JSON สำหรับสคริปต์ทำบัญชี
