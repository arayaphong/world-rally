# ปลายทาง Git ของแผน detach-dos

13 ธันวาคม 2026 · งาน High Scores และโมดูล native สามข้อมีคอมมิตในสาขา `detach-dos` ของเครื่องอยู่แล้ว แต่ขั้นตอนเผยแพร่ตามกติกาเดิมใน AGENTS.md ดันแพตช์ทั้งสามไปที่ `origin/modern-os-port` ตอนตรวจพบ `origin/detach-dos` ยังอยู่ที่ `b147d0e2` ผู้ใช้ยืนยันให้ทำงานบน `detach-dos` จึงแก้ [กติกาของแผน](../AGENTS.md) และใช้ `git push origin detach-dos:detach-dos` เผยแพร่คอมมิตจากสาขานี้โดยตรง

| งาน | คอมมิตบน detach-dos | คอมมิตที่เผยแพร่ก่อนหน้าบน modern-os-port |
| --- | --- | --- |
| 1.3 รับ Esc ใน High Scores | `6e8e8abb` | `d7cafb56` |
| 2.1 โหลดโมดูลผ่าน C ABI | `d87880e1` | `8de4f1c6` |
| 2.2 เปิดภาพ START จาก RAW | `43e8adf3` | `70fe6355` |

ตรวจด้วย `git log --left-right --cherry-mark --oneline 43e8adf3...70fe6355` ได้เครื่องหมาย `=` ครบสามคู่ และ `git diff --exit-code 43e8adf3 70fe6355 -- runner scripts modules` คืน 0 ตรวจปลายทางหลังดันด้วย `git ls-remote --heads origin detach-dos modern-os-port` แล้วเทียบหัวสาขาแรกกับ `git rev-parse detach-dos`
