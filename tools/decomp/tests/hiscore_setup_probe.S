/* Record the settings at the return from the setup reader, before scene entry. */
.intel_syntax noprefix
.code32
.text
.global observe_setup
.extern setup_reader

.ifndef SCENE_LATE_SHIFT
.set SCENE_LATE_SHIFT, 0
.endif
.ifndef SCENE_EARLY_SHIFT
.set SCENE_EARLY_SHIFT, 0
.endif

.ifdef START_RUNTIME
.set PROBE_STATUS, 0x22f75
.set PROBE_SETUP, 0x23631
.set PROBE_MUSIC, 0x227b6
.set PROBE_DRIVER, 0x220cc
.set PROBE_MAP, 0x220fc
.set PROBE_JOYSTICK, 0x21721
.set PROBE_CALIBRATION, 0x21757
.set PROBE_MIN_TICKS, 0x148e0
.set PROBE_ROOTS_BUFFER, 0x23685
.set PROBE_PROGRAM_ROOT, 0x2388f
.set PROBE_ASSET_ROOT, 0x23893
.set PROBE_GRIP_LINKED, 0x220a3
.set PROBE_KEYS, 0xcc2
.set PROBE_SOUND, 0x3a
.set PROBE_DISPLAY, 0x1f
.else
.set PROBE_STATUS, (0x22b75 - SCENE_LATE_SHIFT)
.set PROBE_SETUP, (0x230d9 - SCENE_LATE_SHIFT)
.set PROBE_MUSIC, (0x223b6 - SCENE_LATE_SHIFT)
.set PROBE_DRIVER, (0x21ccc - SCENE_LATE_SHIFT)
.set PROBE_MAP, (0x21cfc - SCENE_LATE_SHIFT)
.set PROBE_JOYSTICK, (0x21361 - SCENE_LATE_SHIFT)
.set PROBE_CALIBRATION, (0x21397 - SCENE_LATE_SHIFT)
.set PROBE_MIN_TICKS, (0x14520 - SCENE_LATE_SHIFT)
.set PROBE_ROOTS_BUFFER, (0x2312d - SCENE_LATE_SHIFT)
.set PROBE_PROGRAM_ROOT, (0x23337 - SCENE_LATE_SHIFT)
.set PROBE_ASSET_ROOT, (0x2333b - SCENE_LATE_SHIFT)
.set PROBE_GRIP_LINKED, (0x21ca3 - SCENE_LATE_SHIFT)
.set PROBE_KEYS, (0x902 - SCENE_EARLY_SHIFT)
.set PROBE_SOUND, 0x3d
.set PROBE_DISPLAY, 0x22
.endif

.macro image_base
    call 1f
1:
    pop ebp
    sub ebp, offset 1b
.endm

.macro write_settings offset, length
    lea edx, [ebp + \offset]
    mov ecx, \length
    mov eax, 0x4000
    int 0x21
.endm

observe_setup:
    pushfd
    pushad
    image_base
    in al, 0x21
    mov [ebp + initial_pic], al
.ifdef SETUP_TEST_STATUS
    mov eax, [ebp + PROBE_STATUS]
    mov [ebp + saved_status], eax
    mov dword ptr [ebp + PROBE_STATUS], SETUP_TEST_STATUS
.endif
    popad
    popfd

    call setup_reader
    pushfd
    pushad
    setc bl
    image_base
    mov [ebp + observed_carry], bl
    in al, 0x21
    xor al, [ebp + initial_pic]
    mov [ebp + pic_changes], al
.ifdef SETUP_TEST_STATUS
    mov eax, [ebp + saved_status]
    mov [ebp + PROBE_STATUS], eax
.endif
.ifdef SETUP_TEST_VIDEO_MODE
    push es
    mov eax, SETUP_TEST_VIDEO_MODE
    int 0x10
    pop es
.endif
    push es
    mov eax, 0x0f00
    int 0x10
    pop es
    mov [ebp + observed_video_mode], al

    mov eax, 0x1900
    int 0x21
    mov [ebp + current_drive], al
    xor edx, edx
    lea esi, [ebp + current_directory]
    mov eax, 0x4700
    int 0x21
    setc byte ptr [ebp + directory_error]

    xor ecx, ecx
    lea edx, [ebp + result_path]
    mov eax, 0x3c00
    int 0x21
    jc .setup_recorded
    mov ebx, eax
    write_settings observed_carry, 2
    write_settings PROBE_SETUP, 0x44
    write_settings PROBE_MUSIC, 1
    write_settings PROBE_SOUND, 6
    write_settings PROBE_DRIVER, 4
    write_settings PROBE_MAP, 12
    write_settings PROBE_JOYSTICK, 17
    write_settings PROBE_CALIBRATION, 12
    write_settings PROBE_DISPLAY, 15
    write_settings PROBE_MIN_TICKS, 4
    lea ecx, [ebp + PROBE_ROOTS_BUFFER]
    mov eax, [ebp + PROBE_PROGRAM_ROOT]
    sub eax, ecx
    mov [ebp + program_root_offset], eax
    mov eax, [ebp + PROBE_ASSET_ROOT]
    sub eax, ecx
    mov [ebp + asset_root_offset], eax
    write_settings program_root_offset, 8
    write_settings PROBE_ROOTS_BUFFER, 0x200
    write_settings current_drive, 66
    write_settings observed_video_mode, 1
    mov eax, 0x3e00
    int 0x21
.setup_recorded:
.ifdef GRIP_AUDIT
    call record_grip_poll
.endif
    popad
    popfd
    ret

.ifdef GRIP_AUDIT
.global observe_grip_stop
.extern original_grip_poll, original_grip_stop

record_grip_poll:
    mov eax, 0x80808080
    mov ecx, 32
    lea edi, [ebp + PROBE_KEYS]
    rep stosd
    call original_grip_poll
    lea edx, [ebp + grip_poll_path]
    mov eax, 0x3c00
    xor ecx, ecx
    int 0x21
    jc .poll_done
    mov ebx, eax
    write_settings PROBE_GRIP_LINKED, 4
    write_settings PROBE_DRIVER, 0x2d
    write_settings PROBE_KEYS, 128
    mov eax, 0x3e00
    int 0x21
.poll_done:
    ret

observe_grip_stop:
    pushad
    image_base
    mov eax, [ebp + PROBE_DRIVER]
    mov [ebp + grip_before_active], eax
    mov eax, [ebp + PROBE_GRIP_LINKED]
    mov [ebp + grip_before_linked], eax
    popad
.ifdef C_GRIP
    push dword ptr [esp + 4]
.endif
    call original_grip_stop
.ifdef C_GRIP
    add esp, 4
.endif
    pushad
    image_base
    lea edx, [ebp + grip_close_path]
    mov eax, 0x3c00
    xor ecx, ecx
    int 0x21
    jc .close_done
    mov ebx, eax
    write_settings grip_before_active, 8
    write_settings PROBE_DRIVER, 4
    write_settings PROBE_GRIP_LINKED, 4
    mov eax, 0x3e00
    int 0x21
.close_done:
    popad
    ret
.endif

result_path: .asciz "D:\\SETUP.OUT"
initial_pic: .byte 0
observed_carry: .byte 0
pic_changes: .byte 0
.ifdef GRIP_AUDIT
grip_poll_path: .asciz "D:\\GRIP.OUT"
grip_close_path: .asciz "D:\\GRIPCLOS.OUT"
grip_before_active: .long 0
grip_before_linked: .long 0
.endif
program_root_offset: .long 0
asset_root_offset: .long 0
current_drive: .byte 0
directory_error: .byte 0
current_directory: .zero 64
observed_video_mode: .byte 0
.ifdef SETUP_TEST_STATUS
saved_status: .long 0
.endif

.section .note.GNU-stack,"",@progbits
