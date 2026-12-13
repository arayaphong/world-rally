# DOSBox Staging ส่งภาพและเสียงออกเครื่องอย่างไร

3 ธันวาคม 2026 · สำรวจซอร์สของรุ่นที่ `play-world-rally.sh` เรียกใช้ คือ DOSBox Staging `v0.83.1` คอมมิต `8888ea1b2578a0ee099600eb6aba1eb85542078f` บน Linux ระบบ build ระบุ dependency ชื่อ `sdl2` รุ่นตั้งแต่ 2.0.5 และต่ำกว่า 3 [ตัวเรียก DOSBox ปัจจุบัน](../game/dosbox/run.sh) · [การเลือก SDL ใน Meson](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/meson.build#L639-L645)

| ทางออก | สิ่งที่ยืนยันจากโค้ดเวอร์ชันนี้ |
| --- | --- |
| ภาพ | SDL2 สร้างหน้าต่าง ทาง OpenGL ส่งเฟรมด้วย `glTexSubImage2D` แล้วแสดงด้วย `SDL_GL_SwapWindow` ทาง `texture` ใช้ `SDL_UpdateTexture`, `SDL_RenderCopy` และ `SDL_RenderPresent` ค่าเริ่มต้นเป็น OpenGL เมื่อ build รองรับ ส่วน config เกมเว้นค่า `output` ไว้ การตรวจครั้งนี้ครอบคลุมการเลือกในซอร์ส ยังไม่ได้วัดว่าแต่ละเครื่องเลือกทางใดขณะเล่น [การเลือกโหมด](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/gui/sdl_gui.cpp#L2656-L2668) · [ทาง OpenGL](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/gui/render/opengl_renderer.cpp#L422-L463) · [ทาง SDL texture](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/gui/render/sdl_renderer.cpp#L324-L357) · [config เกม](../tools/dosbox/dosbox-world-rally.conf) |
| เสียง | ตัวจำลอง Sound Blaster ลงทะเบียนช่องเสียงกับมิกเซอร์ของ DOSBox มิกเซอร์เปิดอุปกรณ์เล่นด้วย `SDL_OpenAudioDevice` และตั้ง `mixer_callback` ให้ดึง PCM สเตอริโอ float 32 บิตจากคิวสุดท้ายไปใส่บัฟเฟอร์ที่ SDL2 ขอ [ช่อง Sound Blaster](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/hardware/audio/soundblaster.cpp#L3629-L3639) · [callback](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/audio/mixer.cpp#L2580-L2610) · [การเปิดอุปกรณ์](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/audio/mixer.cpp#L2753-L2801) |

สำหรับการเทียบแบบคร่าว ๆ ใน 1A มีจุดเก็บข้อมูลอยู่ก่อนออกหน้าจอและลำโพง เมื่อเปิดการบันทึก เส้นทางภาพอ่านพิกเซลจาก `render.scale.cache` พร้อม `render.palette.rgb` แล้วส่งให้ `CAPTURE_AddFrame` ส่วนเส้นทางเสียงส่งตัวอย่างจากมิกเซอร์ให้ `CAPTURE_AddAudioData` จุดทั้งสองเป็นตัวเลือกสำหรับเก็บตัวอย่างในอนาคต [จุดเก็บภาพ](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/gui/render/render.cpp#L287-L320) · [จุดเก็บเสียง](https://github.com/dosbox-staging/dosbox-staging/blob/v0.83.1/src/audio/mixer.cpp#L2539-L2579)

ตรวจซ้ำได้ในซอร์ส checkout ของ tag `v0.83.1` ด้วยคำสั่งต่อไปนี้

```sh
rg -n 'SDL_GL_SwapWindow|SDL_RenderPresent|CAPTURE_AddFrame' src/gui/render
rg -n 'SDL_OpenAudioDevice|desired.callback|CAPTURE_AddAudioData' src/audio/mixer.cpp
```
