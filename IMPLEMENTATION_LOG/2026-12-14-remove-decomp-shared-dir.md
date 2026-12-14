# ย้าย indexed_media เข้า tools/decomp/src/dos/ และลบโฟลเดอร์ shared/

14 ธันวาคม 2026 · สาขา `gameplay` · ฐาน `36d26271`

## ปัญหาและขอบเขต

หลังจากลบ `src/shared/` แล้ว ยังเหลือโฟลเดอร์ `tools/decomp/src/shared/` ซึ่งเก็บ `indexed_media.c` และ `indexed_media.h` อยู่เฉพาะงานฝั่ง `decomp` เท่านั้น จึงย้ายไฟล์ทั้งสองไปไว้ใน `tools/decomp/src/dos/` และลบโฟลเดอร์ `shared/` ออกทั้งหมด

## สิ่งที่แก้

- ย้าย `tools/decomp/src/shared/indexed_media.c` และ `indexed_media.h` → `tools/decomp/src/dos/`
- ลบโฟลเดอร์ `tools/decomp/src/shared/`
- อัปเดตพาธอ้างอิงทั้ง 4 จุด:
  - `tools/decomp/src/dos/boink_video.c` (`#include "indexed_media.h"`)
  - `tools/decomp/tests/indexed_media_probe.c` (`#include "../src/dos/indexed_media.h"`)
  - `tools/decomp/tools/build_boink_c.py` (`SOURCE / "indexed_media.c"`)
  - `tools/decomp/tools/check_indexed_media.py` (`SOURCE / "indexed_media.c"`)

## วิธีทำซ้ำและผลที่ตรวจได้

- `find src tools -name '*shared*'` ไม่พบโฟลเดอร์ `shared` เหลืออยู่
- `git grep -n "shared/indexed_media" tools/` ไม่พบการอ้างอิงค้าง
- `gcc -std=c17 -O2 -Wall -Wextra -Werror tools/decomp/tests/indexed_media_probe.c tools/decomp/src/dos/indexed_media.c -o /tmp/indexed_media_probe` ผ่านโดยไม่มี warning
- `python3 -B -m py_compile tools/decomp/tools/build_boink_c.py tools/decomp/tools/check_indexed_media.py` ผ่าน
