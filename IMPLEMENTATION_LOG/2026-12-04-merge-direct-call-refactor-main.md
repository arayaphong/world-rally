# เปลี่ยนชื่อสาขาและรวมงานตัวรันเข้า `main`

4 ธันวาคม 2026 · ก่อนรวมงาน `main` อยู่ที่ `9dde571` และ `migrate-to-sdl` อยู่ที่ `67ccc76` โดย `main` เป็นบรรพบุรุษของสาขางาน ผู้ใช้ขอเปลี่ยนชื่อ `migrate-to-sdl` เป็น `direct-call-refactor` แล้วรวมกลับเข้า `main`

งานที่นำเข้าคือซอร์สตัวรันและเครื่องมือเตรียมเกม สคริปต์เรียกเกม ชุด `.pyz` เอกสาร และหลักฐานการวิเคราะห์แบบข้อความ ไฟล์ ZIP ต้นฉบับ ไฟล์เกมที่แตกแล้ว ไบนารีจากการบิลด์ แคช และไฟล์เสียงที่จับไว้เป็นไฟล์ทำงานเฉพาะเครื่อง [ผลชุดส่งมอบ](2026-12-04-runner-phase-5.md) · [หลักฐาน FADE](2026-12-04-remove-lzexe.md) · [งานเฟส 4 ที่พักไว้](2026-12-04-runner-phase-4-deferred.md)

## ขั้นตอนและจุดตรวจ

1. ตรวจ `git merge-base --is-ancestor main migrate-to-sdl` แล้วเปลี่ยนชื่อด้วย `git branch -m migrate-to-sdl direct-call-refactor` ยกเลิกการติดตามรีโมตชื่อเดิมด้วย `git branch --unset-upstream direct-call-refactor`
2. ตรวจรายการใน `git diff --cached --name-only` แล้วคอมมิตงานของโปรเจกต์บน `direct-call-refactor`
3. ใช้ `git switch main` ตามด้วย `git merge --ff-only direct-call-refactor` แล้วตรวจด้วย `git rev-parse main direct-call-refactor` ทั้งสองชื่อควรชี้คอมมิตเดียวกันในเครื่อง

ตรวจเอกสารด้วย `python3 scripts/verify_re_knowledge_docs.py --phase 4` ได้ครบ 9 หน้าและ 88 ลิงก์ สร้างชุดส่งมอบใหม่ด้วย `./scripts/build_prepare_bundle.sh <ไฟล์ผลลัพธ์>` แล้ว `cmp` ตรงทุกไบต์กับ `prepare-world-rally.pyz` ขนาด 903,251 ไบต์ SHA-256 `7ce3657b09b644affe070af60615ed7ee67f0c399e742e17e2477bd5179145ac`

บิลด์ตัวรันด้วย `./scripts/build_runner.sh <ไฟล์ผลลัพธ์>` แล้วรัน `python3 scripts/verify_runner.py --runner <ไฟล์ผลลัพธ์> --step 2.2` และ `--step 2.11` ผ่านทั้งคู่ จุดตรวจคือ relocation ของ FADE ที่ตำแหน่งโหลดสองค่าและลูปรอของเมนู START ภาพ VGA ที่เมนูได้ FNV-1a `141B4EC8h` ในการตรวจแบบไม่มีหน้าต่าง
