# รวมเอกสารสถาปัตยกรรมเกมเข้า `main`

วันที่ 2 ธันวาคม 2026 ผู้ใช้ขอเผยแพร่เอกสารทั้งสี่เฟสบน `main` ของ `arayaphong/world-rally` ก่อนรวมสาขา GitHub รายงานว่า `main` อยู่ที่ `4e0106d40986efebfad08d09e63709edfa1bdac5` และ `re-knowledge` อยู่ที่ `b3cd21d7e7eb8c07247ab4fd1d49bab23f035700`

## วิธีทำซ้ำ

เริ่มจาก checkout สะอาดของคลังนี้ที่มี `origin` ชี้ไปยัง GitHub แล้วรันคำสั่งตามลำดับ ตัวเลือก `--ff-only` จะเลื่อน `main` ไปยังคอมมิตปลายทางเมื่อประวัติสาขาต่อกันโดยตรง

```sh
git fetch origin
git switch main
git merge --ff-only origin/main
git merge --ff-only origin/re-knowledge
git push origin main
git ls-remote --heads origin main re-knowledge
```

ผลที่คาดสำหรับการรวมครั้งนี้คือ `refs/heads/main` และ `refs/heads/re-knowledge` ชี้ไปที่ `b3cd21d7e7eb8c07247ab4fd1d49bab23f035700` ทั้งคู่ ตรวจเนื้อหาเพิ่มเติมได้โดยรัน `scripts/verify_re_knowledge_docs.py --phase 4 --docs <โฟลเดอร์ docs จาก main>` ด้วย Python 3 ในโฟลเดอร์งาน ชุดเอกสารฉบับนี้มี 9 หน้าและลิงก์ภายใน 57 ลิงก์

## ผลที่ตรวจได้

รวมแบบ fast-forward และ push เข้า `main` สำเร็จ ตรวจจาก GitHub แล้วทั้งสองสาขาชี้ไปที่ `b3cd21d7e7eb8c07247ab4fd1d49bab23f035700` จากนั้น clone `main` ลงโฟลเดอร์ว่างและรันสคริปต์ตรวจเอกสาร พบครบ 9 หน้าและผ่านทั้ง 57 ลิงก์ [สารบัญบน main](https://github.com/arayaphong/world-rally/blob/main/docs/README.md)
