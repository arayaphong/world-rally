# รวมเอกสาร VGA และวิธีอ่านภาพไปยังสาขาอื่น

3 ธันวาคม 2026 (Asia/Bangkok) ผู้ใช้ขอรวมเอกสารจาก `main` ไปยังสาขาอื่นของ `arayaphong/world-rally` หลังเผยแพร่คอมมิต `3fe0c26` เรื่อง framebuffer และ `9dde571` เรื่องโครงสร้างไฟล์ภาพ ก่อนรวม `main` อยู่ที่ `9dde5717b6d7e380b0a75fab7d6742aefa2d5a34` ส่วน `migrate-to-sdl` ในเครื่องและ `re-knowledge` บน GitHub อยู่ที่ `b3cd21d7e7eb8c07247ab4fd1d49bab23f035700` ทั้งคู่

## วิธีทำซ้ำ

เริ่มใน checkout ของ `main` ที่คอมมิต `9dde571` โดยมี `origin` เป็นคลัง GitHub ของโปรเจกต์ ตรวจว่าสาขาปลายทางเป็นบรรพบุรุษของ `main` แล้วเลื่อนตัวชี้แบบ fast-forward การใช้ refspec ของ `git fetch` สำหรับสาขาในเครื่องทำให้ดำเนินการได้ขณะอยู่บน `main`

```sh
git merge-base --is-ancestor migrate-to-sdl main
git merge-base --is-ancestor origin/re-knowledge main
git fetch --no-tags --no-write-fetch-head . refs/heads/main:refs/heads/migrate-to-sdl
git push origin refs/heads/main:refs/heads/re-knowledge
git rev-parse main migrate-to-sdl origin/re-knowledge
git ls-remote --exit-code --heads origin re-knowledge
python3 scripts/verify_re_knowledge_docs.py --phase 4 --docs docs
```

## ผลที่ตรวจได้

ทั้งสองสาขาเลื่อนจาก `b3cd21d` เป็น `9dde571` แบบ fast-forward และได้รับคอมมิตเอกสารทั้งสองรายการ `git ls-remote` ยืนยัน `re-knowledge` บน GitHub ที่คอมมิตเดียวกัน ส่วน `migrate-to-sdl` เป็นสาขาในเครื่อง การตรวจเอกสารผ่าน 9 หน้า 64 ลิงก์ภายใน [คอมมิต VGA](https://github.com/arayaphong/world-rally/commit/3fe0c26281b9ed2f063d8383aa78f96976c635cd) · [คอมมิตวิธีอ่านภาพ](https://github.com/arayaphong/world-rally/commit/9dde5717b6d7e380b0a75fab7d6742aefa2d5a34)
