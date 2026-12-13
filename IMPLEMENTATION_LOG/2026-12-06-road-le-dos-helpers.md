# ROAD.EXE · Pseudocode ของรูทีนไฟล์ DOS

ตรวจจากคำสั่ง x86 ที่ file offset ของ LE โดยตรงใน `ROAD.EXE` ชุด WAV SHA-256 `3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a` รูทีนทั้งสี่ใช้ช่องเก็บ handle ที่ LE object 1 offset `0x1A0` หรือ file offset `0xDFA0` [assembly และพาธในไฟล์](evidence/2026-12-06-road-le-functions/dos-file-helpers.asm)

| LE offset | File offset | อินพุตและผลที่ผู้เรียกเห็น |
| --- | --- | --- |
| `0x1BA` | `0xDFBA` | รับพาธใน `EDX` และเปิดแบบอ่านอย่างเดียวด้วย `INT 21h AX=3D00h` เมื่อเปิดได้ เก็บ handle และคืนด้วย carry จาก DOS |
| `0x242` | `0xE042` | ใช้ handle ที่เก็บไว้ ปิดด้วย `AX=3E00h` คืนค่า `EAX` และ `EBX` เดิม โดย carry มาจาก DOS |
| `0x254` | `0xE054` | ใช้ handle ที่เก็บไว้ หาขนาดตามตำแหน่งท้ายไฟล์ คืนค่าใน `EAX` และคืนตำแหน่งอ่านเดิมด้วย DOS seek |
| `0x295` | `0xE095` | รับบัฟเฟอร์จาก `EDX` และขนาดจาก `ECX` อ่านด้วย `AX=3F00h` คืน `EAX` เดิม โดย carry มาจาก DOS |

## Pseudocode

```text
open(path):
    result = DOS.open_read_only(path)
    if carry:
        scan to the end of path, scanning at most 512 bytes
        scan backward at most 14 bytes for the last backslash
        result = DOS.open_read_only(address after that scan)
    if carry:
        switch to text mode
        show the error and the original path
        DOS.exit(2)
    saved_handle = result

close():
    DOS.close(saved_handle)

size():
    cursor = DOS.seek(saved_handle, relative_to_current, 0)
    end = DOS.seek(saved_handle, relative_to_end, 0)
    DOS.seek(saved_handle, relative_to_beginning, cursor)
    return end

read(buffer, length):
    DOS.read(saved_handle, buffer, length)
    restore the caller's EAX and EBX
    return with the carry from DOS
```

ที่ `0x311CD` ผู้เรียกเปิด `setup\setup.cfg` แล้วที่ `0x311DE` ขออ่าน `0x44` ไบต์เข้าบัฟเฟอร์ LE offset `0x22EF9` ก่อนปิดที่ `0x311E3` รูทีนอ่านคืน `EAX` เดิม จึงไม่มีจำนวนไบต์ที่ DOS คืนให้ผู้เรียกทาง `AX` ในจุดนี้ บริบทที่อ่านได้จากลำดับคำสั่งคือผู้เรียกเดินต่อจากอ่านไปปิดไฟล์ทันที

ทางเปิดสำรองตั้ง `DF` ให้สแกนย้อนแล้วล้าง `DF` ก่อนเรียก DOS รอบสอง พฤติกรรมเมื่อการสแกนย้อนสิ้นสุดโดยไม่พบแบ็กสแลชยังไม่ได้ไล่จากอินพุตจริง รูทีนหาขนาดมีการเรียก DOS seek สามครั้งต่อกัน ส่วนผลเมื่อ seek ระหว่างทางคืน carry ยังต้องแยกศึกษาเมื่อมีกรณีใช้จริง

## ทำซ้ำ

```sh
road=build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE
evidence=IMPLEMENTATION_LOG/evidence/2026-12-06-road-le-functions
bash "$evidence/read-dos-helpers.sh" "$road"
python3 -B tools/decomp/tools/index_road_le_functions.py \
  "$road" "$evidence/checkpoints.json" build/road-functions-recheck.csv
```

รอบนี้เพิ่มหลักฐาน `static` สี่จุดในดัชนี จุดตรวจคือพิกัด ค่าที่ผู้เรียกส่ง และผลที่อ่านได้จาก assembly [ดัชนีฟังก์ชัน LE](evidence/2026-12-06-road-le-functions/road-functions.csv)
