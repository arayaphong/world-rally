# เฟส 1.2 · ให้ RALLY.EXE อ่าน ROOTS.DIR

3 ธันวาคม 2026 · สาขา `migrate-to-sdl` [แผนลงมือเฟส 1](LEAN_GAME_RUNNER_PHASE_1_PLAN.md) · [ผลขั้น 1.1](2026-12-03-runner-phase-1-1.md)

## วิธีสร้างและตรวจซ้ำ

ใช้ Bash, C++17 และ Python 3 กับ `WorldRal/RALLY.EXE` รุ่น SHA-256 `e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b` และ `WorldRal/ROOTS.DIR` รุ่น SHA-256 `1641f75281e9f35fe8b6bfe2ec3208283de2b135d00908b3ce5209097bd52327` จากโฟลเดอร์ชุดเล่น เรียกคำสั่งต่อไปนี้จากโฟลเดอร์โครงการ

```sh
./scripts/build_runner.sh
python3 scripts/verify_runner.py --game-root . --step 1.1
python3 scripts/verify_runner.py --game-root . --step 1.2
```

สคริปต์ใช้สำเนาชั่วคราวสำหรับทั้งสองขั้น คำสั่งตรงของขั้น 1.2 คือ `./build/rally --step 1.2 WorldRal/RALLY.EXE` ตัวรันใช้โฟลเดอร์ที่มี EXE เป็นไดเรกทอรีปัจจุบันของ DOS [สคริปต์สร้าง](../scripts/build_runner.sh) · [สคริปต์ตรวจ](../scripts/verify_runner.py)

## สิ่งที่เพิ่มในตัวรัน

- ตัวโหลด MZ ตั้ง DS และ ES ไปยัง PSP ที่ segment `0FF0h` อยู่ก่อน load segment `1000h` 256 ไบต์ ต้นแบบใส่ `INT 20h` ที่ต้น PSP และ CR ของ command tail ว่าง RALLY ตั้ง DS เป็น CS แล้วเก็บค่า ES แรกไว้ที่ `DS:08F9h` ตามคำสั่งของมัน [ตัวโหลดและจุดตรวจ](../src/runner/main.cpp)
- แยกตัวประมวลผล real mode จากตัวโหลด รองรับคำสั่งและรูปแบบตัวถูกดำเนินการที่พบในเส้นทางนี้ รวมรีจิสเตอร์ 8/16/32 บิต คำนำหน้า `66h` สำหรับคำสั่งที่ใช้จริง การเรียกและคืนจากรูทีน สแตก `PUSHAD/POPAD` และการสแกนด้วย `REPNE SCASB` การสแกนใช้ DI และ CX แบบ 16 บิต แม้โค้ดใช้ ECX สำหรับคำนวณระยะ ตัวประมวลผลส่งหมายเลข `INT` ให้ชั้น DOS [ซอร์สตัวประมวลผล](../src/runner/real_mode.cpp)
- ชั้น DOS รองรับ `INT 21h` สำหรับเปิด อ่าน และปิดไฟล์ (`AH=3Dh/3Fh/3Eh`) พิมพ์ข้อความที่จบด้วย `$` (`AH=09h`) และออกด้วยรหัสใน AL (`AH=4Ch`) การเปิดใช้ชื่อที่เกมส่งจากหน่วยความจำ รองรับชื่อไฟล์ในไดเรกทอรีปัจจุบันแบบไม่สนตัวพิมพ์และใช้ handle หนึ่งช่อง เมื่อหาไฟล์ไม่พบ การตอบกลับจาก DOS คือ CF=1 และ AX=2 จากนั้นโค้ดของเกมคำนวณรหัสออก 9 เอง [ซอร์สบริการ DOS](../src/runner/dos.cpp) · [ตัวจัดการ INT 21h ของ DOSBox](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/dos/dos.cpp)
- จุดตรวจความสำเร็จอยู่ที่ `CS:IP=1000:0FA3` หลังเกมคืนจากรูทีนอ่านไฟล์และผ่านเงื่อนไข carry ตัวรันอ่านสตริงจากพอยน์เตอร์ที่เกมเขียนไว้ที่ `DS:08F5h` และ `DS:08F7h` กรณีผิดพลาดเดินต่อจนถึง `AH=4Ch` แล้วส่งรหัสของเกมออกเป็นสถานะโปรเซส [ตัวรันและปลายทางของทั้งสองกรณี](../src/runner/main.cpp)

```diff
- c++ ... src/runner/main.cpp -o build/rally
+ c++ ... src/runner/main.cpp src/runner/real_mode.cpp src/runner/dos.cpp -o build/rally
+ build/rally --step 1.2 WorldRal/RALLY.EXE
```

## หลักฐานจากไบนารีและผลรัน

พิกัดด้านล่างใช้ฐานวิเคราะห์ `10000h` ตรวจด้วย GNU objdump และเทียบกับระเบียน REA ของรูทีนอ่านไฟล์ `ev_03cc14bbd26bf106d6f48516563d68f010cbbf9a7d2d50bb95579e895c7f7a13` และทางเข้าของ RALLY `ev_090f6a7bdfb83ebcb386f78d57ca6492859d08b37de1764770a83c57f49d3274` [บันทึก dispatch เดิม](2026-12-02-rally-dispatch.md) · [ระเบียน REA](logs/roots-dir-analysis.json)

| จุด | พฤติกรรมใน RALLY |
| --- | --- |
| `10941h` | สแกนหา NUL เพื่อคำนวณขอบเขตแล้วสแกนหา CR ในสตริง |
| `1099Fh → 109B5h → 109C0h` | เปิดไฟล์ด้วย AX=`3D02h` ขออ่านสูงสุด `200h` ไบต์ แล้วปิด handle |
| `109C5h / 109D6h` | เก็บพอยน์เตอร์สองบรรทัดที่ `DS:08F5h` และ `DS:08F7h` หลังจากนั้นผู้เรียกเดินถึง `10FA3h` |
| `10F9Ah → 11044h → 1105Bh` | เมื่อเปิดไฟล์ล้มเหลว เก็บรหัส 9 พิมพ์ข้อความของเกม และออกผ่าน DOS |

```sh
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x10941 --stop-address=0x109eb WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x10f7f --stop-address=0x1105d WorldRal/RALLY.EXE
```

- ไฟล์จริงอ่านได้ 22 ไบต์ เกมแยกพาธเป็น `C:\WorldRal` และ `C:\wrf\` แล้วถึง `1000:0FA3` ด้วยสถานะโปรเซส 0
- สำเนาชื่อ `rOoTs.DiR` ที่ใส่พาธ `C:\ALTERNATE` กับ `C:\OTHER\` ให้ค่าพาธใหม่จากหน่วยความจำของเกมตามที่ใส่
- เมื่อลบไฟล์จากสำเนาทดสอบ เกมพิมพ์ `WRF loader error #9: file "roots.dir" not found. run "install.exe".` และโปรเซสคืนรหัส 9 สคริปต์ตรวจทั้งข้อความและรหัสจริง
- สคริปต์ตรวจขั้น 1.1 ผ่านกับตัวประมวลผลที่แยกใหม่ทั้งไฟล์จริงและกรณีแก้หัว MZ กับระยะกระโดด
