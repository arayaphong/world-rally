# รุ่นไฟล์ หลักฐาน และวิธีตรวจ

เริ่มจาก [วิธีตรวจ native](#native) หรือ [การตรวจตำแหน่ง ROAD ใน DOSBox](#dos-check) ส่วนตัวอย่างที่ใช้ `WorldRal/` กับ `wrf/` ในระเบียน DOS อ้างถึงชุดแพตช์ WAV ชื่อ `run.sh` เป็นตัวเปิดของชุดอ้างอิงเดิม ใช้ผลการรันแยกจากข้อสรุปที่ได้จากการอ่านไบนารี และตรวจ SHA-256 ก่อนเทียบพิกัดเสมอ [สารบัญ](README.md)

<a id="native"></a>

## ตรวจการแปลงจากแผ่นและผลของ native

| ข้อมูล | SHA-256 ที่ใช้ตรวจ |
| --- | --- |
| ZIP รุ่นขายปลีก | `8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374` |
| `WorldRal/WRF.GOG` หรือ BIN ที่คัดมาทั้งไฟล์ | `85318a39fd39cb89e08538c90e1ea3c5aca01ff5aec85617cc7e57630f7bde24` |
| CUE หลังเปลี่ยนชื่อในบรรทัด FILE เป็น `WRF.bin` | `1da52f377ded60ab020c9f7a3beb6218c6b51b6c45e220e4c6513fdeff5c0d4c` |
| `ROAD.EXE` จาก ZIP ก่อนแพตช์ | `90e8e41b25f4b8643e1e3e0443d45b1833c797c3ec599b49c9bd7f76e6dfbcf3` |

[ขั้นตอนตรวจบิลด์](architecture/native-runtime.md#verification) ใช้ `tests/native/fixtures/` เป็นข้อมูลคงที่สำหรับเทียบกับ DOS ที่สร้างจากโค้ด C การบันทึกอ้างอิงเก็บเฉพาะเหตุการณ์เข้าออกฉาก พาธ และสถานะใน `handoff.json` รวม 15 จุดสำหรับ Scotland และ 13 จุดสำหรับ High Scores ชื่อไฟล์ที่ขึ้นต้นด้วย `candidate-` หมายถึงภาพจากรุ่น C ที่ใช้เทียบ

- **สถานะ** ตรวจลำดับฉากและแปลฟิลด์ที่จำเป็นจากบล็อก 219 ไบต์ เส้นทาง Scotland ตรวจเพิ่มว่ารถขยับทั้งซ้ายและขวา เริ่มรอบแรก แล้วหยุดเมื่อปล่อยคันเร่ง ข้อมูลแต่ละช่วงอยู่ใน `routes/report.json`
- **สนามและค่าตั้ง** รัน `python3 scripts/run_native_tests.py --fast` หลังบิลด์ ชุด `courses_cups_audio_headless` ส่งกริดจาก PRERACE ทั้ง 16 สนามเข้า ROAD แล้วตรวจจำนวนรอบและเพลง ชุด `road_ai_pace_headless` ตรวจ [ความเร็วตามจำนวนรอบ](scenes/road/simulation.md#finish-gate) และ `front_full_headless` ตรวจ [ขนาดและรุ่นของ SETUP.CFG](scenes/saves-and-results.md#setup)
- **[แคชทรัพยากร](architecture/native-runtime.md#resources)** ในชุด `--fast` ข้างต้น `courses_cups_audio_headless` เข้าสนามละสองครั้ง ตรวจจำนวนครั้งที่ร้องขอภาพรถและนักขับจากโฮสต์ เปิดฝุ่นเมื่อเข้า Scotland ครั้งที่สอง แล้วเทียบภาพและพาเลตที่ tick 356 ของแต่ละคู่ ชุด `resource_cache` ตรวจลำดับการนำไฟล์ออก เพดานไบต์และจำนวนไฟล์ ส่วน `resource_cache_headless` ตรวจการอ่านท้ายไฟล์ขนาดใหญ่และการอ่านค่าตั้งหลังบันทึกทับ
- **ปุ่มและผู้ควบคุม** รัน `WRF_HEADLESS=1 WRF_AUDIO_DEVICE=null python3 tests/native/verify_keybind.py build/native-game build/verify-keybind` เพื่อตรวจ [การกดค้างข้ามฉาก](architecture/native-runtime.md#held-keys) ด้วยปุ่มขึ้นและปุ่ม C รวมการเสียโฟกัสหลังไฟเขียว ชุด `road_symmetric_controller_headless` ตรวจ [การแยกคำสั่งขับและยิง](scenes/road/combat.md#ai) เมื่อสลับผู้ควบคุมและเมื่อ AI หลบกับดักใน tick เดียวกัน
- **[ผังจอย Native](scenes/saves-and-results.md#setup)** รัน `python3 scripts/run_native_tests.py --suite front_full_headless` ตรวจการย้ายปุ่มซ้ำ การบันทึกแถวว่างหลายแถว การยกเลิกและการเก็บผังสี่ไบต์แยกจาก RUMBLE ใน SETUP.CFG รุ่น `0B` ใช้ `--suite road_input` ตรวจการแปลงปุ่ม Linux เป็นคำสั่งขับก่อนและหลังเปลี่ยนผัง และ `--suite road_lifecycle_headless` ตรวจ Start เปิดและปิดเมนูพัก A ยืนยันและ B ไม่ย้อนกลับ ชุดทดสอบใช้ข้อมูลจอยจำลอง ไม่ได้วัดปุ่มที่กดบนอุปกรณ์จริง
- **[แรงสั่นจอย](architecture/native-runtime.md#rumble)** ใช้ `--suite road_camera_feedback_headless` แยก[รถถูกดัน รถเสียความเร็ว และรถหยุด](scenes/road/combat.md#rumble) ใช้ `--suite road_moving_headless` เทียบเขี่ยถังช้าและเร็ว ชนด้านหน้า และเบียดกำแพงซ้ายใน Scotland จากระยะ 18485 พิกัดข้าง −474 ใช้ `--suite road_weapon_table_owner_headless` ตรวจชนกับระเบิด และ `--suite road_terrain_headless` ตรวจว่าการโดดบนทางราบใน Scotland สั่นทุกครั้งที่แตะพื้นที่ step 68, 96 และ 110 เมื่อเปิด `WRF_TRACE=1` และ RUMBLE ให้เทียบ `road_rumble` กับ `road_jump_land` หรือ `road_contact` และตรวจ `strength=100` ใน tick ที่เกิด `road_collision_stop` นี่คือคำสั่งของเกม ไม่ใช่ผลวัดมอเตอร์จริง
- **[การชดเชยเวลา](architecture/native-runtime.md#catch-up)** ชุด `road_lifecycle_headless` ใช้นาฬิกาจำลองเปรียบเทียบ `update` แบบเดิมกับ `advance` และ `render` ใน Scotland ตรวจภาพ พาเลต ลำดับเสียงเครื่องยนต์และเอฟเฟกต์ การเปลี่ยนปุ่มกลางชุด และเพดานห้า tick เมื่อครบกำหนดเก้า tick รวมถึงตรวจว่าการยอมแพ้และการเฟดดำของเดโมฝรั่งเศสจบตรง tick ที่เปลี่ยนฉาก
- **ลำดับใน ROAD** ชุด `race_progress` ตรวจ [การจับเวลาและจบสนาม](scenes/road/simulation.md#finish-gate) รวมกรณีรถหลายคันจบใน tick เดียวกันและผู้เล่นจบตรงเกณฑ์หมดเวลา ส่วน `road_lifecycle_headless` ตรวจภาพและผลแข่งที่ส่งต่อ ชุด `contact_render_audio_headless` ตรวจ [การชนในสนาม](scenes/road/README.md) โดยให้รถชนสิ่งกีดขวางเดิมต่อเนื่องแล้วแยกออก
- **ภาพ** เก็บ `prerace.png` หลัง `native_prerace_final=1` ก่อนเปลี่ยนฉาก, `ready.png` หลังไฟแดงแรก และ `driving.png` ขณะเร่งหลังเลี้ยว ภาพทุกใบขนาด 320×200 ค่า `changed_vga6_pixels` เปรียบเทียบหลังตัดสองบิตล่างของแต่ละช่องสี เฟรมเคลื่อนไหวอาจต่างตามจังหวะจับภาพ ตัวตรวจบังคับความตรงระดับ VGA ของภาพเมนูก่อนและหลังกลับจากหน้าคะแนน ส่วนภาพแข่งรายงานจำนวนพิกเซลต่างเพื่อวิเคราะห์
- **เสียง** ตรวจว่า ALSA รับตัวอย่างครบและใช้การจับคู่คลื่นของ TRACK05 กับตัวอย่างเครื่องยนต์ในช่วงเดียวกัน การถอด Vorbis เป็น PCM ควรใช้ตัวถอดรหัสเดียวกับเกมเมื่อเทียบรายไบต์ การเทียบกับ WAV ก่อนเข้ารหัสเหมาะกับการวัดความสัมพันธ์ของคลื่น
- **คะแนน** เมื่อเปิดตัวเลือกทดสอบ ให้ใช้ `high-scores/HISCORE.DAT` ที่มี 64 ระเบียนต่างกันในสำเนาทดสอบเท่านั้น `high-scores/vga.json` เก็บ SHA-256 ของสี่หน้าคะแนน รวมถึงดัชนีสีและ DAC ของเฟรมที่ 40 จากรุ่น DOS อ้างอิง ใช้ตรวจแบบกำหนด tick ใน `scripts/verify_front_scores.py`

<a id="versions"></a>

## รุ่นอ้างอิงและวิธีอ่านตำแหน่ง

ชุดอ้างอิงมี `FADE.EXE` แบบ DOS MZ ที่คลายแล้วและเปิดเกมผ่าน `rally` รายการด้านล่างระบุ SHA-256 ของไฟล์เกมที่ใช้ตรวจ ส่วนผลวัดเสียงที่ระบุ DOSBox มาจากชุดอ้างอิงก่อนหน้าที่รันด้วย DOSBox Staging 0.83.1 [การวัดเสียงใน Scotland](#sound)

ตรวจ SHA-256 ของไฟล์หลักจากโฟลเดอร์ชุดพร้อมเล่นได้ด้วยคำสั่งนี้

```sh
sha256sum -c <<'HASHES'
e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b  WorldRal/RALLY.EXE
58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8  WorldRal/SETUP/SETUP.EXE
3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a  WorldRal/ROAD.EXE
1641f75281e9f35fe8b6bfe2ec3208283de2b135d00908b3ce5209097bd52327  WorldRal/ROOTS.DIR
5da3992b8dd44da72d38b25dfb012dca00b08be02920d880ab79d98656e22ad9  WorldRal/LOGO/LOGO.DAT
08fe2346926343d1fc311e0433633e510dde8847787a5610a0a6220582c3f140  wrf/LOGO/SPLIT.RAW
5b666cf200dc4b2c89fc1e16f39d25059db59ea920de02aeb7a0bae9ec398857  wrf/MAP/LEVEL00.MAP
818d5f2e9e5af133fdb946f9a51a5510cf37b365a3d6627cd362e47566b66d49  wrf/BACK/SKY00AP1.RAW
52b2d699a4287b15425cf2fad8307c832ee970570dc72ecf968487a9a5360df0  wrf/BACK/SKY00AP2.RAW
dbf10aaa8602fb106915c254ee8a9e4505914e977a0cc82359079823d6bc6359  wrf/DATA/CARS.MAW
6d834db71975db687ae83ee5a3bcc85fa1c101d8f2cd852b21bc455495c7298c  wrf/DATA/HERO0A.MAW
98521b6ed3c4fc2d3ceae3e8c9fbe1d031a5e360f9eb5d17b7df7f6d28897ea7  wrf/DATA/HERO0B.MAW
3bddb20155749f2ae6be0a9a8ac5e700bd4bf4e43b06a0aa2a2e16a47164ca3d  wrf/SPL/ENGLAND.MOD
85fc7900f43a440e935a6850519eb7dfb1b6e56d1eb78e8b8afd2ac8957cf5a9  wrf/MUSIC/TRACK05.WAV
HASHES
```

<details>
<summary>ตรวจ SHA-256 ของโปรแกรมฉากและทรัพยากรอื่นที่ใช้เทียบลำดับการรัน</summary>

```sh
sha256sum -c <<'HASHES'
6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb  WorldRal/BIGI/BIGI.EXE
022249c24093a52e9acf5ba41a6f23ec60fa81ca99ffe77d06f3123517eb32f0  WorldRal/CREDITS/CREDITS.EXE
7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25  WorldRal/GO/BOINK.EXE
02afe34090944bc49358f0ff0342570ed6b0c39738de940d7fa2d9f8a65e7e77  WorldRal/GO/GOV.EXE
e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c  WorldRal/GO/INTRO2.EXE
514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d  WorldRal/HISCORE/HISCORE.EXE
cdabc16d200fcd9650fc507ae98296151c43de67c7b7e4d5eb08130e75137e53  WorldRal/HISCORE/HISORT.EXE
716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4  WorldRal/LOGO/FADE.EXE
1bbbe4123680306de2f30171a8ff6abffe86783fb08bd6a1a7be73169f3c7fac  WorldRal/LOGO/SPLIT.EXE
dc9641c0929ada856063ff0be34acb9777292b53fca4f941a3c07198a13748c1  WorldRal/ROLLING.EXE
58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8  WorldRal/SETUP/SETUP.EXE
3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a  WorldRal/START/START.EXE
bc11135c6fb619f2ac7a8e9ccc3eb62b0496721ba0cbf23af4400279494664f2  wrf/BIGI/INTROBCK.RAW
e6a04d3cc870b4ea0d8c59d782393e0109a810b9cc74503604d3f98a598496c2  wrf/BIGI/TITLE.RAW
ffe180b6f66267c674d4a48bf73dbe3cef68e24b2089ab06ea7b1c025fee8cf6  wrf/START/BG_LOGO.RAW
6233484f25ca545cc27bd1a296d8f5996a1deb02a71d63d5d0704d928746e2d6  wrf/SPL/EXTRA.MOD
c3b7c3985256344ef120290d79763a513576c3cce9ddea2fe546cbec2ce27b18  wrf/GO/CUPBCK.RAW
5e1459bc2bcae972c4efe3623e6328a063e2b12814cfe2bc5334af7901779118  wrf/GO/DRVBCK.RAW
44c944555906660a624d529c43af0bcbbd822dbd5f11db4408f4179543104878  wrf/GO/INTENGL.RAW
ace53f6915194ef335aa5adc621d4f085976f8f31d58856b9f83e4193fbd59ab  wrf/MAP/LEVEL00.COD
3d3da373750a63b085ceadf3f1e26a60ce9c7a2c66226b7ba1c033cebb4548da  wrf/MAP/LEVEL00.POS
47e944e5574c71b1cd8f1d934695bea138e7a095989c8be0e914990f3ebb7d72  wrf/MAP/LEVEL00.OBJ
61af7b7f13018a8f29890377b72fdb5bbd4a7f71a059c0375cb2e2976f823c0c  wrf/BACK/BLOX00.RAW
ed540fc5c93b8c3ce4f7e7cb8c445a173790cf845407bc145d1ad52a248a923f  wrf/OBJS/OBJS00.MAW
6585fd888db099e32fe6ad70ac6e16d9197832df4db6f94f836d2b2a18b6c402  wrf/TEXT/TEXT00.MAW
d9ea3d0d8c41855cb1f7ed44b35936cd6939d28f07d62064b03acb49e324ec3c  wrf/MUSIC/TRACK03.WAV
2700ae99935599c39ace72fb57bab369b87b51bc25f5eaf7f260760a12b1343b  wrf/MUSIC/TRACK12.WAV
596090c661027a96e642860c2b4fe909b17d7e3bca4830959980dc26282e7c87  wrf/MUSIC/TRACK15.WAV
b150fe04900e26e62fae90550e060bdfe2d2c38b1c14af4db8920a87b618761a  wrf/MUSIC/TRACK19.WAV
HASHES
```

</details>

| พิกัดที่ใช้ในเอกสาร | วิธีหาในรุ่นอ้างอิง |
| --- | --- |
| ที่อยู่คำสั่งของ `RALLY.EXE` (DOS MZ 16 บิต) | ใช้ฐานวิเคราะห์ `0x10000` และส่วนหัว MZ ยาว `0x200` ไบต์ ดังนั้นที่อยู่คำสั่งลบ `0xFE00` จะได้ตำแหน่งจากต้นไฟล์ เช่น ตารางที่ `0x104F3` อยู่ในไฟล์ที่ `0x6F3` |
| ที่อยู่คำสั่งของ `SETUP.EXE` | ส่วน MZ มีหัวขนาด `0x40` จุดเข้า `0000:005E` ที่นับจาก load segment จึงตรงกับ file offset `0x9E` หัว LE อยู่ที่ `0x2728` และหน้าแรกของ object 1 อยู่ที่ `0x8C00` ใช้ file offset หาตำแหน่งใน EXE และใช้ object-relative offset เมื่ออธิบายปลายทางหลังโหลด |
| ที่อยู่คำสั่งของ `ROAD.EXE` (LE 32 บิต) | เว้นแต่กำกับว่า LE ตัวเลขตำแหน่งคำสั่งในบท ROAD เป็น **file offset ของ EXE หลังแพตช์** เปิดตำแหน่งนั้นจากต้นไฟล์ได้เลย ส่วนหัว LE อยู่ที่ `0x2CF8` และฟิลด์ LE `+0x80` ระบุจุดเริ่ม data pages ที่ `0xDE00` เช่น `0x308FF` ในไฟล์ตรงกับ offset `0x22AFF` ภายใน object แรกของรุ่นนี้ |
| `DS:[…]`, `[ESI+…]` และ `A000:FA00` | เป็นพิกัดขณะรัน สองแบบแรกระบุตำแหน่งในเซกเมนต์ข้อมูลหรือภายในระเบียนที่รีจิสเตอร์ชี้ ส่วน `A000:FA00` คือ segment:offset ของบล็อกที่ฉากใช้ร่วมกัน |

<a id="dos-check"></a>

## สร้างจุดตรวจ ROAD จาก ZIP

ตำแหน่งใน LE ต้องระบุฐานเสมอ `ROAD.EXE` รุ่นขายปลีกเริ่มหน้าแรกที่ `0xD400` ส่วนรุ่น WAV เริ่มที่ `0xDE00` ตัวอย่างในรุ่น WAV จุดเข้าออบเจ็กต์ 1 กระโดดไป `+0x2289D` หรือ file offset `0x3069D` ส่วนจุดแก้ที่ `+0x1F` ชี้ไป `+0x159` เมื่อตัวโหลดวางออบเจ็กต์ที่ `0x101000` จึงได้ที่อยู่ `0x101159`

`tools/decomp/tools/le_image.py` อ่านตารางออบเจ็กต์ หน้า 4 KiB และ fixup ก่อนเทียบคำสั่ง บัญชีจากการวิเคราะห์ด้วย Ghidra ใน `tools/decomp/tests/fixtures/` เก็บจุดเข้าและตำแหน่งเรียกทางอ้อมที่ตัวตรวจใช้ การพบจุดเริ่มฟังก์ชันยังไม่ยืนยันว่ารันผ่านจุดนั้นหรือขอบเขตฟังก์ชันถูกต้อง โดยเฉพาะส่วนที่มีข้อมูลปนกับโค้ด

ตัวอย่างนี้เตรียมเฉพาะไฟล์ที่ต้องใช้จนถึงจุดรับสนาม ใช้ DOSBox Staging 0.83.1, GCC และ GNU Binutils จากรากโปรเจกต์ ปรับ `DOSBOX_BIN` หากติดตั้งคนละตำแหน่ง

```sh
set -e
mkdir -p build
work=$(mktemp -d build/road-le.XXXXXX)
dosbox=${DOSBOX_BIN:-game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox}
cp tools/dosbox/dosbox-world-rally.conf "$work/"
PYTHONPATH=scripts python3 -B - "$work" <<'PY'
import json, sys
from pathlib import Path
from zipfile import ZipFile
from apply_wav_patch import MODULES
from disc import extract
root = Path(sys.argv[1])
with ZipFile("game/World_Rally_Fever_-_Born_on_the_Road_1996.zip") as game:
    for name in [*MODULES, "SETUP/SETUP.CFG", "WRF.GOG"]:
        game.extract("WorldRal/" + name, root)
image = root / "WorldRal/WRF.GOG"
extract(image, root / "wrf")
image.unlink()
(root / "WorldRal/ROOTS.DIR").write_bytes(b"C:\\WorldRal\r\nC:\\wrf\\\r\n")
row = json.loads(Path("tests/native/fixtures/scotland/handoff.json").read_text())[-1]
assert row["path"] == "road.exe" and row["event"] == "exec"
(root / "handoff.json").write_text(json.dumps({"rebuilt": {"road_in_hex": row["state_hex"]}}))
PY
python3 -B scripts/apply_wav_patch.py --root "$work" --report "$work/patch.json"
python3 -B tools/decomp/tools/check_road_le_checkpoints.py "$work" "$dosbox" "$work/handoff.json" "$work/check"
python3 -B tools/decomp/tools/index_road_le_functions.py "$work/WorldRal/ROAD.EXE" "$work/check/checkpoints.json" "$work/check/road-functions.csv"
```

คาดว่ากรณีปกติให้รหัส 93 ที่ไฟล์ `0x671F8` กรณีบังคับออกและกรณีเวอร์ชันตั้งค่าผิดให้ 94 ที่ `0xE0E1` ส่วนกรณีบังคับออกโดยไม่ใส่จุดตรวจให้ 1 หากได้ 2 พร้อมข้อความเปิด `data\font8x82.cod` ไม่ได้ ให้ตรวจว่าได้แตกแทร็กข้อมูลและตั้ง `ROOTS.DIR` แล้ว เพราะ ROAD โหลดฟอนต์ก่อนรับสนาม ดัชนีที่ได้มี 308 รายการ แยก `candidate` จากตารางเดิม, `static` จากลายเซ็นจุดเข้า และ `dosbox` เมื่อมีผลรันยืนยันตามเงื่อนไขของโพรบ

<a id="dispatch"></a>

## ตัวควบคุมเกมและการส่งสถานะ

**จากไบนารี** ตารางตัวจัดการที่ file offset `0x6F3` มี 16 ช่อง ช่องละสองไบต์แบบ little-endian ช่อง 0 เริ่มด้วย `87 0c` จึงเลือกตัวจัดการที่ `0x10C87` เมื่อถึงคำสั่ง `CALL BX` ที่ `0x10FFE` ตัวช่วยโหลด EXE มีไบต์ `b8 00 4b cd 21` ที่ `0x10A14` ซึ่งเรียก DOS EXEC ส่วน `b4 4d cd 21` ที่ `0x10AA2` อ่านรหัสออกของลูก

```sh
od -An -tx1 -j 1779 -N 32 WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x108fd --stop-address=0x10940 WorldRal/RALLY.EXE
```

รูทีน `0x1091F` และ `0x108FD` คัดบล็อกไปและกลับระหว่าง `DS:0610h` กับ `A000:FA00` ขนาดรวม 219 ไบต์ (ระเบียนรถ 8 × 24 ไบต์ และส่วนควบคุม 27 ไบต์) ค่าเลือกฉากอยู่ที่ `+0x0B` จากต้นส่วนควบคุม หรือ `+0xCB` จากต้นบล็อก ในตัวจัดการของ ROAD ที่ `0x10CAB` มี `3c 06 75 04 90 90 b0 0b` ซึ่งเปรียบเทียบสถานะกับ 6 แล้วเปลี่ยนเป็นขั้น 11 เมื่อเท่ากัน จึงเข้าขั้นจัดอันดับก่อน GOV [วิธีเลือกฉากและอ่านผล](architecture/game-runtime.md#dispatch)

**จากไบนารี** คำขอปรับหน่วยความจำก่อนเลือกฉากแรกอยู่ที่ `0x10FB3` และชุดคำสั่งที่ `0x10FB6` ใช้ `CMP BX,6400h` ตามด้วย `JA` ตัวจัดการขั้น 2 เรียกคัดบล็อกกลับหลัง EXEC แล้วเทียบ dword ที่ `DS:06DBh` กับ `1` ที่ `0x10BFB` ทางที่เท่ากันล้าง dword เป็น `0` และเขียน `0Ah` ลงในหมายเลขขั้นที่ `DS:04F1h` ณ `0x10C1C` ทางที่ต่างกันเขียน `1` ลงทั้ง dword และหมายเลขขั้น

```sh
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x10bdf --stop-address=0x10c24 WorldRal/RALLY.EXE
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
  --start-address=0x10fa3 --stop-address=0x11014 WorldRal/RALLY.EXE
```

**จากการรันถึงคำขอ FADE** เมื่อ SETUP ส่ง `AX=4C00h` RALLY กลับมาที่ `1000:0A19h` หลังคำสั่ง EXEC แล้วคัดบล็อกกลับครบ 219 ไบต์ โดย dword ที่ `+0xCB` เป็น `1` หลังตัวจัดการเลือกขั้น 10 ลูปอ่านรหัสออกผ่าน `AH=4Dh` และได้ `AL=0` คำขอ DOS EXEC ถัดไปอยู่ที่ `1000:0A17h` ด้วย `AX=4B00h` และพาธ `C:\WorldRal\logo\fade.exe` จุดสิ้นสุดของการตรวจครั้งนี้คือคำขอ EXEC ก่อนโหลด FADE [การส่งสถานะหลัง SETUP](architecture/game-runtime.md#shared-state)

<a id="scenes"></a>

## โปรแกรมฉากตั้งแต่เปิดเกมถึง Scotland

**จากการรัน** สรุปลำดับเปิดไฟล์สำเร็จด้านล่างโดยรวมการเปิด EXE ชื่อเดิมที่ติดกันไว้ในแถวเดียว แต่ละแถวมีทรัพยากรที่พบระหว่างเปิด EXE นั้นกับ EXE ถัดไป

| ลำดับ EXE | ตัวอย่างไฟล์ที่เปิด |
| --- | --- |
| RALLY → SETUP | `WorldRal/ROOTS.DIR` และ `WorldRal/SETUP/SETUP.CFG` ตามลำดับ |
| FADE → SPLIT → BIGI | FADE เปิด `LOGO/LOGO.DAT` สองครั้ง ต่อมา SPLIT เปิด `wrf/LOGO/SPLIT.RAW` และ BIGI เปิด `wrf/BIGI/TITLE.RAW` กับ `wrf/MUSIC/TRACK19.WAV` |
| START → INTRO2 → BOINK | START เปิด `BG_LOGO.RAW` ส่วน INTRO2 เปิดภาพถ้วยและ `TRACK12.WAV` จากนั้น BOINK เปิดชุดภาพรถและ `TRACK15.WAV` |
| ROAD | เปิดกลุ่มไฟล์สนาม `LEVEL00` ตามด้วยทรัพยากรภาพ เสียงรถ และ `TRACK05.WAV` |

ตรวจลำดับบน Linux ด้วย `strace` จากโฟลเดอร์ชุดพร้อมเล่น เปิดเกม เลือกแข่งที่ Scotland แล้วออกจากเกมตามปกติเพื่อกลับมาดูผล

```sh
wrf_trace=$(mktemp)
strace -f -qq -e trace=openat -o "$wrf_trace" ./run.sh
grep -Ei '"[^"]*/(WorldRal|wrf)/[^"]*\.(EXE|DAT|RAW|MAP|MOD|WAV)".*= [0-9]+' "$wrf_trace"
```

**จากข้อมูลภาพและการรัน** การถอด `LOGO.DAT` ระบุภาพ MicroProse และ Team17 ที่ต้นระเบียน `0x0000` และ `0x4544` การรันผ่านหน้าก่อนแข่งยืนยันลำดับหน้าเลือกถ้วย เลือกนักขับ ใส่ชื่อ และภาพนำสนามของ Scotland เงื่อนไขคืนผลหลังเส้นชัยอ้างจากไบนารี [โปรแกรมฉาก](scenes/README.md) · [คำสั่งคืนผล](#road)

<a id="opening-runtime"></a>

### จากโลโก้ถึงเมนูและหน้าคะแนน

| โปรแกรม | หลักฐานจากการรันชุดแพตช์ |
| --- | --- |
| `FADE.EXE` | พิกเซลของ MicroProse และ Team17 ที่ VGA offsets `0x5B40` และ `0x2580` ตรงกับไฟล์ต้นทาง ดัชนีสีของแต่ละภาพคงเดิมในสองตัวอย่าง แต่ RGB ที่ได้จากพาเลตเปลี่ยน รูทีนใน image หลังคลายที่ `0x0276–0x0299` เขียน mask ที่ `0x3C6` และพาเลตผ่าน `0x3C8/0x3C9` รูทีนที่ `0x02A8–0x02BA` รอ vertical retrace |
| `SPLIT.EXE` | ดัชนีพิกเซล 64,000 ไบต์จาก `A000:0000` ตรงกับ `SPLIT.RAW` ตั้งแต่ไบต์ 800 จากนั้นออกด้วยรหัส `0` และ RALLY เลือก BIGI ขั้น 5 |
| `BIGI.EXE` | หลังอ่าน `TITLE.RAW` พบ VGA สองเฟรมที่พิกเซลต่างกัน DMA ช่อง 1 อ่าน PCM จาก `TRACK19.WAV` ก่อน BIGI ออกด้วยรหัส `0` แล้ว RALLY เรียก START ขั้น 1 [ค่าที่วัดได้จาก DMA](#sound) |
| `START.EXE` | พิกัดนับจาก LE object 1 หลัง `REP MOVSD` ที่ `0x2494D` เห็นพื้นหลังกับตัวเลือกครบใน VGA ลูปที่ `0x231E1` เดินตาม PIT และลดตัวนับเข้าเดโม `DS:[0x067B]` ขณะไม่มีอินพุต IRQ0 อ่านพอร์ต `0x60` ที่ `0x23377` แล้วอัปเดตตารางปุ่มที่ `0x233DE` เมื่อกดและปล่อย Down แล้ว Up ตัวเลือกเป็น `0 → 1 → 0` |
| `HISCORE.EXE` | START เขียน `0x0C` ที่ `+0xCB` ของบล็อก `A000:FA00` แล้ว RALLY เรียก HISCORE เกมอ่านตารางคะแนน 512 ไบต์ พบเฟรมที่ LE object 1 + `0x4E5D7` หลังคัดลง VGA เมื่อ Esc เข้าทาง `0x45B23` โปรแกรมออกด้วยรหัส `0` แล้วเมนู START กลับมาที่รายการแรก |

<a id="prerace-runtime"></a>

### การเลือกและส่งสนามก่อนเข้า ROAD

**จากการรัน** รอบ Rookie กับนักขับเริ่มต้นของ INTRO2 ผ่านการยืนยันถ้วยที่ LE object 1 + `0x2D7A6` ยืนยันนักขับที่ `0x2C470` และช่องใส่ชื่อที่ใช้ตัวนับ `DS:[0x2CC67]` ชื่อ `aaa` อยู่ที่ `+0xC0–+0xC2` ของบล็อกร่วม พร้อมรหัสสนาม `0xFFFFFFFF` ที่ `+0xC7` และเครื่องหมาย `0x12345678` ที่ `+0xD3` โปรแกรมออกด้วยรหัส `0` แล้ว RALLY เรียก BOINK ขั้น 4

**จากการรัน** BOINK อ่าน `INTENGL.RAW` ชุดภาพรถและควัน และข้อมูลเสียงจาก `TRACK15.WAV` พบเฟรม VGA ต่างกันหลังคัดภาพที่ LE object 1 + `0x3DBCF` เมื่อตัวนับ `DS:[0x23977]` ถึง `0x190` โปรแกรมเริ่มจบฉากและส่งบล็อก 219 ไบต์กลับโดยคงรหัสสนามเดิม RALLY เลือก ROAD ขั้น 0

<a id="setup"></a>

### การเริ่มต้นและไฟล์ตั้งค่าของ SETUP.EXE

| หลักฐาน | พฤติกรรมที่ยืนยัน |
| --- | --- |
| **จากไบนารีและการรัน** หัว LE ที่ `0x2728` และไบต์ `E9 EF 87 02 00` ที่ file offset `0x18B70` | PMODE/W โหลดส่วน LE แล้วส่งการควบคุมให้โค้ด 32 บิตที่ object 1 + `FF70h` คำสั่งแรกบวก displacement `287EFh` เข้ากับ offset หลังคำสั่ง `FF75h` ได้ object 1 + `38764h` |
| **จากไบนารี** file offsets `0x18F60`, `0x18FB8–0x18FD6` และ `0x3BC72` | SETUP ตั้ง PIT ผ่านพอร์ต `43h` รอให้บิต 3 ของสถานะ VGA ที่พอร์ต `3DAh` เปลี่ยนแล้วอ่าน PIT ที่ `40h` รูทีน IRQ0 เพิ่มตัวนับที่ `DS:[2416Eh]` |
| **จากการรัน** หมายเลขบริการใน `AH` ของ DOS `INT 21h` กับไฟล์อ้างอิง 68 ไบต์ | `3Dh → 3Eh` เปิดแล้วปิดครั้งแรก จากนั้น `3Dh → 3Fh → 3Eh` เปิด อ่าน 68 ไบต์ และปิด แล้ว `3Ch → 40h → 3Eh` เปิดแบบล้าง เขียน 68 ไบต์ และปิดสำเร็จ |
| **จากโฮสต์และการเปรียบเทียบไฟล์** `IN_MODIFY` ตามด้วย `IN_CLOSE_WRITE` | สำเนาของ CFG ถูกเขียนและปิดจริง เนื้อหาก่อนและหลังมี SHA-256 `c69968bd80fbafe2fd17275c8ef5a869d4639d96927e79727c3ef154f056995c` เมื่อเติมข้อมูลท้ายสำเนา 288 ไบต์แล้วทดสอบซ้ำ ไฟล์ถูกล้างและกลับมาเหลือ 68 ไบต์ |
| **จากไบนารีและการรัน** file offset `0x18E4F` | SETUP เรียก `INT 21h` ด้วย `AX=4C00h` เพื่อจบโปรแกรม แล้ว RALLY อ่านรหัสออกได้ `0` [ผลต่อการเลือกฉาก](#dispatch) |

อ่านฟิลด์จุดเข้าในหัว LE และตรวจคำสั่งของ SETUP จากชุดพร้อมเล่นด้วยคำสั่งเหล่านี้

```sh
setup_exe=WorldRal/SETUP/SETUP.EXE
od -An -tx1 -j 0x2728 -N 2 "$setup_exe"
od -An -tx4 -j 0x2740 -N 8 "$setup_exe"
objdump -D -b binary -m i386 -M intel --start-address=0x18b70 --stop-address=0x18b75 "$setup_exe"
objdump -D -b binary -m i386 -M intel --start-address=0x18f5e --stop-address=0x18fdb "$setup_exe"
objdump -D -b binary -m i386 -M intel --start-address=0x3bc72 --stop-address=0x3bc79 "$setup_exe"
objdump -D -b binary -m i386 -M intel --start-address=0x18e4d --stop-address=0x18e51 "$setup_exe"
```

<a id="fade"></a>

### หัว MZ และ relocation ของ FADE.EXE

**จากไบนารีของชุดพร้อมเล่น** `WorldRal/LOGO/FADE.EXE` มีหัว MZ ยาว `0x240` ไบต์ ตาราง relocation 136 รายการเริ่มที่ `0x1C` และ load image ยาว `0x154F6` ไบต์ จุดเข้าคือ `0000:0CC8h` และสแตก `1551:0800h` สัมพัทธ์กับ load segment ดังนั้น `E9 A4 00` ที่ file offset `0xF08` คือคำสั่งแรกของฉาก [รายการ SHA-256](#versions)

**จากการรัน** ที่ load segment `1283h` และ `1291h` image ที่ MZ โหลดและปรับ relocation แล้วตรงทุกไบต์กับ RAM ที่จับหลังตัวคลาย LZEXE 0.91 ของรุ่นก่อนแพตช์ส่งการควบคุมและก่อนเริ่มคำสั่งแรกของฉาก ค่าตรวจ FNV-1a คือ `3A2189B8h` และ `8D2BCBE0h` ตามลำดับ ในทั้งสองรอบคำสั่งแรกกระโดดไป `0000:0D6Fh` โดยยังอยู่ใน real mode

ตรวจหัว MZ ไบต์คำสั่งแรก และแฮชของ `FADE.EXE` ที่ RALLY เรียกจากโฟลเดอร์ชุดพร้อมเล่น

```sh
fade_exe=WorldRal/LOGO/FADE.EXE
od -An -tx1 -N 32 "$fade_exe"
od -An -tx1 -j 0xf08 -N 3 "$fade_exe"
sha256sum "$fade_exe"
```

**จากการรันฉากเปิดของชุดที่คลายแล้ว** จุดตรวจ `2.4` ยืนยันเฟรม MicroProse และ Team17 พร้อมการเปลี่ยนพาเลต จุดตรวจ `2.5` ยืนยันว่า FADE คืนรหัส `0` แล้ว RALLY ขอโหลด SPLIT ขั้น `8` และจุดตรวจ `2.11` ยืนยันว่าลำดับเปิดเกมไปถึงเมนู START [ผลสังเกตพิกเซลและพาเลต](#opening-runtime)

<a id="road"></a>

## ลูปของ ROAD รถหนึ่งคัน และผลของทั้งสนาม

**จากไบนารีหลังแพตช์** เปิดตัวอย่างจากต้นคำสั่งด้วย GNU objdump โดยอ่านเป็น x86 32 บิต

```sh
objdump -D -b binary -m i386 -M intel --start-address=0x7247a --stop-address=0x724f5 WorldRal/ROAD.EXE
```

| สิ่งที่ตรวจ | ตำแหน่งและความหมาย |
| --- | --- |
| รับสนาม | ที่ `0x67208` เปรียบเทียบเครื่องหมาย `0x12345678` ในส่วนควบคุม ถ้าตรงจะอ่าน `[ESI+0x07]` แล้วเก็บใน `DS:[0x593DA]` ส่วน `0x67F12` นำไปเลือกชุดทรัพยากร |
| ลำดับงาน | `0x308FA` เรียกตัวรอเวลา แล้ว `0x308FF` เรียกส่วนเติมเพลงที่พาเข้าสู่ `0x7244C` เมื่อเข้าเงื่อนไข จุดเรียกงานจอ `0x72483` อยู่ก่อนจุดวนรถ `0x72496` และจุดตรวจจบ `0x724E6` |
| จากปุ่มถึงอันดับ | `0x5DED8` วนรถ 8 คัน โดยเลื่อนระเบียนครั้งละ `0x148` ไบต์ การอ่านปุ่มที่ `0x5DF19` กับทางเรียก `0x69D1F` แยกตามบิตใน `[ESI+0xCC]` เมื่อระยะครบรอบ `0x5F8F9` เพิ่มตัวนับรอบ ส่วน `0x5F9C3` เขียนอันดับของรถหนึ่งคัน |
| คืนผล | `0x32672–0x32681` คัดเวลารวมและเวลารอบดีที่สุดไปช่อง `+0x10` และ `+0x14` ของระเบียนผล แล้ว `0x326A9` เขียน `c7 47 0b 06 00 00 00` (ค่า 6) ส่วนทางออกกลางคันที่ `0x324D3` เขียน `c7 47 0b 01 00 00 00` (ค่า 1) |

ตัวตรวจจบทั้งสนามที่ `0x67D84` พิจารณาอันดับของรถหลายคันและสถานะผู้เล่น ก่อนที่ทางปิดฉากจะส่งผลให้ RALLY การตีความ `0x69D1F` ว่าเป็นทางควบคุมคู่แข่งมาจากแขนงที่แยกออกจากการอ่านปุ่ม [วงจรการแข่งขัน](scenes/road/README.md) · [การจำลองรถและเวลา](scenes/road/simulation.md)

**จากการรัน Scotland** ก่อนอ่านแผนที่มีค่า `0xFFFFFFFF` ที่ `DS:[0x593DA]` และนับถอยหลังเริ่มที่ 210 ใน `DS:[0x593DE]` ที่ลูป `0x308F0` รอบพร้อมขับพบตัวนับติดลบและภาพสนาม หลังคืนจากรูทีนวนรถที่ `0x7249B` อ่านระเบียนผู้เล่นจากตาราง `DS:[0x4F698]` โดยเลือกช่องที่บิตต่ำสองบิตของแฟล็ก `+0xCC` ติดทั้งคู่ รอบตรวจ 3.12 กดขึ้นแล้วระยะ `+0xC8` เพิ่มจาก 0 เป็น 63 กดขวาร่วมด้วยแล้วตำแหน่งด้านข้าง `+0x44` เปลี่ยนจาก -135 เป็น -63 หลังเกมอ่าน `E0 C8` ที่พอร์ต `0x60` บิตคำสั่งกลับเป็นศูนย์ รอบทดลองพบค่าศูนย์ระหว่างค้างปุ่มด้วย

<a id="resources"></a>

## รากไฟล์ แผนที่ ภาพ และชื่อเพลง

**จากไฟล์และการรัน** `WorldRal/ROOTS.DIR` มี 22 ไบต์ เป็น `C:\WorldRal` กับ `C:\wrf\` ลงท้ายแต่ละบรรทัดด้วย CRLF ใน Scotland พบชุด `MAP/LEVEL00.MAP`, `.COD`, `.POS`, `.OBJ` แล้วจึงพบ `BACK/SKY00AP1.RAW`, `BACK/SKY00AP2.RAW`, `DATA/CARS.MAW`, `SPL/ENGLAND.MOD` และ `MUSIC/TRACK05.WAV` ตามลำดับที่คัดมา

```sh
od -An -tx1 -v WorldRal/ROOTS.DIR
LC_ALL=C grep -aobF 'C:\wrf\MUSIC\TRACK00.WAV' WorldRal/ROAD.EXE
```

คำสั่งที่สองพบชื่อเต็มที่ตำแหน่ง 685680 (`0xA7670`) กลไกเลือกเพลงมีสองขั้น ที่ `0x680D8` เกมอ่านค่าสนามเพื่อเลือกเลขเพลงจากตาราง จากนั้นตัวเล่นแทนตัวเลขสองหลักในชื่อแม่แบบนี้แล้วขอให้ DOS เปิดไฟล์ การเปลี่ยนรากทรัพยากรใน `ROOTS.DIR` จึงย้ายไฟล์ภาพได้ตามเส้นทางที่ฉากใช้ แต่เพลงยังอ้างพาธที่ฝังไว้ [การโหลดทรัพยากร](subsystems/resource-loading.md)

<a id="graphics"></a>

## จากภาพดัชนีสีถึง VGA

<a id="image-formats"></a>

### จากระเบียนภาพในไฟล์เกมเป็น PNG

**จากพิกเซลในไฟล์** ระเบียนที่ขึ้นต้นด้วย `mhwanh` ในตารางเก็บความกว้างและความสูงแบบ unsigned 16 บิต big-endian ที่ +8 และ +10 ของระเบียน ส่วนระเบียน HERO เก็บค่าแบบเดียวกันที่ +0 และ +2 พิกเซลใช้หนึ่งไบต์ต่อจุด จำนวน `w × h` ไบต์

| ไฟล์ใต้ `wrf/` | วิธีหาต้นระเบียน | ออฟเซ็ตพิกเซลจากต้นระเบียน | พาเลต |
| --- | --- | --- | --- |
| `DATA/CARS.MAW` | เริ่มที่ 0 เดิน 27 ระเบียน ระเบียนถัดไปอยู่ที่ `start + 12 + w × h + 6 × h` | +12 | ตัวอย่างใช้ BLOX |
| `DATA/HERO[0-7][AB].MAW` | เริ่มที่ 0 เดินไฟล์ละ 27 ระเบียน ระเบียนถัดไปอยู่ที่ `start + 4 + w × h` | +4 | ตัวอย่างใช้ BLOX |
| `OBJS/OBJS00.MAW` | จำนวน 29 อยู่ที่ไบต์ 0–3 รายการออฟเซ็ตเริ่มที่ไบต์ 4 ทั้งสองใช้ 32 บิต little-endian บวกแต่ละออฟเซ็ตกับ `0x78` | +800 | RGB 768 ไบต์ตั้งแต่ +32 |
| `TEXT/TEXT00.MAW` | จำนวนช่อง 32 อยู่ที่ไบต์ 0–3 รายการออฟเซ็ตเริ่มที่ไบต์ 4 ทั้งสองใช้ 32 บิต little-endian บวกแต่ละออฟเซ็ตกับ `0x198` ชุดนี้พบ 20 รายการก่อนตัวจบ `0xFFFFFFFF` | +72 | ตัวอย่างใช้ BLOX |
| `BACK/BLOX00.RAW`, `BACK/SKY00AP1.RAW`, `BACK/SKY00AP2.RAW` | ภาพเดี่ยวเริ่มที่ 0 ที่ +12 เก็บจำนวนสีแบบ unsigned 16 บิต big-endian มีค่า 256 | +800 | RGB 768 ไบต์ตั้งแต่ +32 |

ท้ายแต่ละเฟรมของ `CARS.MAW` มีค่า 16 บิต little-endian สามค่าต่อแถว จาก 1,325 แถวที่ตรวจ ผลรวมทั้งสามค่าเท่ากับความกว้างและช่วงพิกเซลริมซ้ายกับขวาตามค่าสองข้างเป็นศูนย์ สอดคล้องกับตารางกำกับช่วงวาด การใช้งานตารางจริงและพาเลตของภาพตัวอย่างที่ใช้ BLOX ยังต้องตรวจที่รูทีนวาด [ภาพที่ถอดจากฉากแข่ง](scenes/road/rendering.md)

คำสั่งนี้ใช้ Python 3 กับ Pillow เพื่อถอดภาพแรกของแต่ละชุดและภาพฉากหลังทั้งสองเป็น PNG ดัชนีสี โดยเก็บไว้ในโฟลเดอร์ชั่วคราว

```sh
wrf_image_dir=$(mktemp -d)
python3 - "$wrf_image_dir" <<'PY'
from pathlib import Path
from struct import unpack_from
import sys

from PIL import Image

root = Path("wrf")
output = Path(sys.argv[1])
blox = (root / "BACK/BLOX00.RAW").read_bytes()
preview_palette = blox[32:800]

# File, record start, pixel offset within the record, embedded palette
samples = (
    ("DATA/CARS.MAW", 0, 12, False),
    ("DATA/HERO0A.MAW", 0, 4, False),
    ("OBJS/OBJS00.MAW", 0x78, 800, True),
    ("TEXT/TEXT00.MAW", 0x198, 72, False),
    ("BACK/BLOX00.RAW", 0, 800, True),
    ("BACK/SKY00AP1.RAW", 0, 800, True),
    ("BACK/SKY00AP2.RAW", 0, 800, True),
)
for name, record, offset, embedded_palette in samples:
    data = (root / name).read_bytes()
    size_offset = record + 8 if data[record:record + 6] == b"mhwanh" else record
    width, height = unpack_from(">2H", data, size_offset)
    start = record + offset
    pixels = data[start:start + width * height]
    colors = data[record + 32:record + 800] if embedded_palette else preview_palette
    image = Image.frombytes("P", (width, height), pixels)
    image.putpalette(colors)
    image.save(output / f"{Path(name).stem}.png")
PY
printf '%s\n' "$wrf_image_dir"
```

ผลที่ตรวจได้คือ `CARS.png` 130 × 38, `HERO0A.png` 61 × 22, `OBJS00.png` 80 × 55, `TEXT00.png` 64 × 224, `BLOX00.png` 640 × 512 และ `SKY00AP1.png` กับ `SKY00AP2.png` 320 × 100 ดัชนีพิกเซลใน PNG ตรงกับช่วงข้อมูลในไฟล์เกม สำหรับภาพโลโก้ใน `LOGO.DAT` ต้นระเบียนอยู่ที่ `0x0000` และ `0x4544` ขนาดอ่านแบบ little-endian และพิกเซลเริ่มที่ +772 หลังพาเลตของแต่ละภาพ [โครงสร้างภาพฉากเปิด](scenes/README.md#opening)

### จากบัฟเฟอร์ภาพและพาเลตไปยัง VGA

**จากคำสั่งแสดงผล** ตรวจรุ่น EXE ตาม SHA-256 ด้านบนก่อนใช้พิกัดในตาราง สำหรับ `RALLY.EXE` ตัวอย่างคำสั่งใช้ `--adjust-vma=0xfe00` เพื่อแสดงพิกัดวิเคราะห์ตามตาราง ส่วนพิกัดของ `ROAD.EXE` นับจากต้นไฟล์

| ตำแหน่ง | สิ่งที่พบ |
| --- | --- |
| RALLY `0x10FCE–0x10FD2` | `MOV AX,0x13` ตามด้วย `INT 10h` ตั้ง Mode `13h` |
| ROAD `0x57644–0x57678` | ตั้งปลายทางจากฐาน VGA `0xA0000` หักฐานเซกเมนต์ข้อมูล แล้วบวก `0x140` อ่านตัวชี้ back buffer จาก `DS:[0x665]` และเริ่มอ่านที่ตัวชี้บวก `0x140 + 4 × EBX` คำสั่ง `0x57670: f3 a5` (`REP MOVSD`) คัด `0x3DE0 − EBX` หน่วย หน่วยละ 4 ไบต์ แล้ว `0x57676: f3 ab` (`REP STOSD`) เติมดัชนีสี 0 อีก `EBX` หน่วย เขียนรวม `0x3DE0 × 4 = 63,360` ไบต์ |
| ROAD `0x575FE–0x5760A`, `0x560B3–0x560CA`, `0x56616–0x567E6` | เมื่อ `DS:[0x481CE]` มีค่าต่างจากศูนย์ โค้ดแยกไปที่ `0x56067` และเก็บตัวชี้ต้นภาพ `DS:[0x665] + 0x280` รูทีนที่ `0x56616` ตั้งปลายทางที่แถวที่สองของ VGA ส่วน `0x567B4` คำนวณตำแหน่งอ่านรายแถว จุด `0x56727`, `0x5675E` และ `0x56797` เปลี่ยนตัวชี้ `DS:[0x665]` ให้ชี้ VGA ชั่วคราว ก่อนเรียกรูทีนวาดแล้วคืนค่าเดิม |
| ROAD `0x6732C–0x6734D`, `0xE178–0xE199` | เรียกรูทีนตรวจบิต 3 ของพอร์ต `0x3DA` เพื่อรอ vertical retrace แล้วส่งดัชนีเริ่มต้น 0 ไปพอร์ต `0x3C8` ที่ `0x6733D` ลูปที่ `0x67348` ส่งพาเลต RGB 768 ไบต์ไปพอร์ต `0x3C9` |
| ROAD `0x31086–0x310BF` | รอให้บิต 3 ของ `0x3DA` เปลี่ยนจาก 0 เป็น 1 แล้วใช้ `REP MOVSD` คัดจากบัฟเฟอร์ไปฐาน VGA ช่วงนี้เข้าถึงตัวนับ PIT ผ่านพอร์ต `0x40` ก่อนและหลังการคัดลอก ซึ่งสอดคล้องกับการวัดเวลาคัดภาพ |

```sh
sha256sum WorldRal/RALLY.EXE WorldRal/ROAD.EXE
objdump -D -b binary -m i8086 -M intel --adjust-vma=0xfe00 \
    --start-address=0x10fc7 --stop-address=0x10fd3 WorldRal/RALLY.EXE
for range in 575fe:57679 56067:560d0 56616:567fa e178:e19a 31086:310c0 6732c:6734e; do
    objdump -D -b binary -m i386 -M intel \
        --start-address="0x${range%:*}" --stop-address="0x${range#*:}" WorldRal/ROAD.EXE
done
```

ผลจากการอ่านไบนารียืนยันว่าทางแสดงผลที่ตรวจใช้บัฟเฟอร์ภาพแยกจากพื้นที่ VGA และเขียนพิกเซลลง framebuffer ของจอ หลักฐานการตรวจ retrace ครอบคลุมรูทีนอัปเดตพาเลตและชุดคำสั่งวัดเวลาคัดลอก จังหวะที่แต่ละแขนงถูกเรียกระหว่างแข่งและจังหวะแสดงผลรายเฟรมยังต้องตรวจขณะรัน [การสร้างภาพของสนาม](scenes/road/rendering.md)

<a id="sound"></a>

## จาก WAV และตัวอย่าง Engine ถึงเสียงที่วัดได้

**จากไฟล์และไบนารี** `TRACK05.WAV` เป็น PCM สเตอริโอ 16 บิต 44,100 Hz มี 13,719,216 เฟรม ส่วน `ENGLAND.MOD` มีลายเซ็น `M.K.` ที่ไบต์ 1080 ชื่อตัวอย่างลำดับที่สองเริ่มที่ไบต์ 50 เป็น `Engine` ในไฟล์รุ่นนี้ข้อมูลเสียงตัวอย่างดังกล่าวเริ่มที่ไบต์ 15,022 ยาว 12,394 ไบต์ ที่ `0x96CB8` รูทีน IRQ เรียกตัวเชื่อม `0xA6A75` ซึ่งเรียกมิกเซอร์เอฟเฟกต์ที่ `0x97A08` ก่อนเรียกตัวผสมเพลงที่ `0xA7177` ด้วยตัวชี้บัฟเฟอร์ DMA เดียวกัน

**จาก PCM ที่ DMA อ่าน** BIGI แปลง `TRACK19.WAV` เป็น PCM โมโน 8 บิต 22,222 Hz และใช้วงแหวน 16,384 ไบต์ ในรอบเปิดเกม DMA ช่อง 1 อ่าน 6,059 ไบต์ก่อนหยุด ตัวอย่าง 1,024 ไบต์แรกตรงกับผลแปลงอ้างอิงที่ FNV-1a `0x30ED5923`

**จาก IRQ7 และ DMA ของ ROAD ขณะขับ Scotland** ตัวจัดการที่ file offset `0x96BF6` ตอบรับ DSP ที่ `0x22E` และ PIC ที่ `0x20` ก่อนเข้าทางสลับครึ่งบัฟเฟอร์ที่ `0x96C7D` ตัวชี้สลับระหว่าง linear `0x20010` กับ `0x2014D` ในรอบอ้างอิง DMA ช่อง 1 อ่าน PCM โมโน unsigned 8 บิตที่ 22,222 Hz ทีละ 317 ไบต์ รอบตรวจ 3.10 มี 1,318 IRQ7 และ 1,318 การเติมบัฟเฟอร์ พบเพลงกับเครื่องยนต์ในช่วงเดียวกัน 73.33 มิลลิวินาที หลังหักส่วนเพลงแล้วได้ NCC ของ Engine 0.9772 รอบควบคุมที่แทนข้อมูล PCM ของเพลงด้วยความเงียบยังพบ Engine ที่ NCC 0.9945

```sh
od -An -tc -j 50 -N 22 wrf/SPL/ENGLAND.MOD
objdump -D -b binary -m i386 -M intel --start-address=0xa6a75 --stop-address=0xa6ab4 WorldRal/ROAD.EXE
```

**จากการวัดเสียง** ตั้งต้นเวลาที่ตรวจพบการเปิด `TRACK05.WAV` ใน Scotland จับเสียงออกของ DOSBox เป็นสเตอริโอ 48 kHz เปรียบเทียบสัญญาณโมโนที่ลดอัตราเป็น 3 kHz กับเพลงอ้างอิง แล้วเทียบส่วนที่เหลือหลังหักเพลงกับตัวอย่าง `Engine` ที่ปรับอัตราการเล่น

| เงื่อนไข | สิ่งที่วัดได้ |
| --- | --- |
| เพลงและเอฟเฟกต์ทำงานระหว่างขับ | ในเสียง 21 วินาทีพบ 27 หน้าต่างที่ตรงกับแนวเวลาของเพลง กินระยะ 15 วินาที ที่เวลา 7.0607 วินาทีพบทั้งสองแหล่งในหน้าต่างเดียวกันยาว 73.33 มิลลิวินาที ค่าสหสัมพันธ์แบบปรับมาตรฐาน (NCC) ของเสียงเครื่องยนต์หลังหักส่วนเพลงเท่ากับ 0.9651 |
| ใช้สำเนาเกมแล้วแทนเฉพาะข้อมูลเสียงใน TRACK05 ด้วยความเงียบ | เครื่องตรวจหาแนวเวลาเพลงไม่พบ แต่ยังจับคู่เครื่องยนต์กับตัวอย่างเดิมได้ NCC 0.9825 |

ในชุดอ้างอิงที่ใช้ DOSBox Staging 0.83.1 จับเสียงด้วย `SDL_AUDIODRIVER=disk SDL_DISKAUDIOFILE="$PWD/scotland.f32le" ./run.sh` ในสำเนาชุดเกม เลือกขับที่ Scotland แล้วออก ไฟล์ที่เขียนเป็นเสียงดิบ float32 little-endian สเตอริโอ 48 kHz เวลาเริ่มเพลงขึ้นกับจังหวะเข้าเมนูของรอบนั้น จึงควรจับเวลาเปิด WAV ควบคู่กัน ผลวัดในตารางใช้สำหรับช่วงขับของสนามนี้ [ระบบเสียงและมิกเซอร์ของเกม](subsystems/sound.md)

<a id="ld-exception-table"></a>

## ตาราง exception ที่หายตอนลิงก์

**ที่วัดได้** ชุดทดสอบ `setup` ที่บิลด์ด้วย g++ 16.2.0 และ `-O2 -D_GLIBCXX_ASSERTIONS -fsanitize=address,undefined` รั่ว 9,019 ก้อน เท่ากับจำนวนไฟล์เสียที่ `Setup::load` ปฏิเสธพอดี debugger แสดงว่า exception ข้ามจาก `__cxa_throw` ไปถึงผู้เรียกโดยไม่แวะ destructor ใน `Setup::load` ไฟล์ออบเจกต์ชุดเดียวกันที่ลิงก์กับตัวทดสอบซึ่งต่างกันเล็กน้อยไม่รั่ว และตัววัดที่นับ `operator new` เองก็ไม่พบรั่ว

**สาเหตุ** ช่อง LSDA ใน `.eh_frame` เก็บระยะจากตัวมันเองถึงตารางใน `.gcc_except_table` ใน link map ของโปรแกรมที่รั่ว ช่องของ `Setup::load` อยู่ที่ `0x3bb8d1` ก่อน ld ย่อ `.eh_frame` และตารางก็อยู่ที่ `0x3bb8d1` ระยะจึงเป็น 0 ซึ่งมีความหมายเดียวกับ "ไม่มีตาราง" หลังย่อแล้วช่องยังเป็น 0 ทั้งที่ระยะจริงเปลี่ยนไป ช่องอื่นถูกต้องทั้งหมด ผลเหมือนกันทั้ง GNU ld 2.42 และ 2.46.1

**วิธีตรวจ** เปลี่ยนการจัดวางเพียงเล็กน้อยก็ทำให้อาการย้ายหรือหายได้ จึงต้องตรวจไฟล์ที่ลิงก์แล้ว

```sh
python3 -B scripts/exception_tables.py build/native-game/rally build/native-game/modules/*.so
```

`build_native_game.sh` รันตัวตรวจนี้ทุกครั้ง ส่วนชุดทดสอบลิงก์ใหม่ด้วยลำดับไฟล์อื่นเมื่อพบอาการ ข้อจำกัดคืออ่านเฉพาะ ELF 64 บิตที่ลิงก์ด้วย GNU ld เว็บและ APK ใช้ลิงเกอร์ของ LLVM และยังไม่พบอาการนี้
