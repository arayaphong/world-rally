/* Record the settings at the return from the setup reader, before scene entry. */
.intel_syntax noprefix
.code32
.text
.global observe_setup, simulate_input_driver
.extern setup_reader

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
    mov eax, [ebp + 0x22b75]
    mov [ebp + saved_status], eax
    mov dword ptr [ebp + 0x22b75], SETUP_TEST_STATUS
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
    mov [ebp + 0x22b75], eax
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
    jc .restore
    mov ebx, eax
    write_settings observed_carry, 2
    write_settings 0x230d9, 0x44
    write_settings 0x223b6, 1
    write_settings 0x3d, 6
    write_settings 0x21ccc, 4
    write_settings 0x21cfc, 12
    write_settings 0x21361, 17
    write_settings 0x21397, 12
    write_settings 0x22, 15
    write_settings 0x14520, 4
    lea ecx, [ebp + 0x2312d]
    mov eax, [ebp + 0x23337]
    sub eax, ecx
    mov [ebp + program_root_offset], eax
    mov eax, [ebp + 0x2333b]
    sub eax, ecx
    mov [ebp + asset_root_offset], eax
    write_settings program_root_offset, 8
    write_settings 0x2312d, 0x200
    write_settings current_drive, 66
    write_settings observed_video_mode, 1
    mov eax, 0x3e00
    int 0x21
.restore:
    cmp byte ptr [ebp + mock_installed], 0
    je .done
    mov dword ptr [ebp + 0x21ccc], 0
.done:
    popad
    popfd
    ret

/* Replaces the driver's open check in one fixture. Simulate the successful
   driver's outputs and bypass the rest of its hardware-dependent setup. */
simulate_input_driver:
    add esp, 4
    image_base
    mov byte ptr [ebp + mock_installed], 1
    mov dword ptr [ebp + 0x21ccc], 1
    in al, 0x21
    xor al, 0x20
    out 0x21, al
    popad
    ret

result_path: .asciz "D:\\SETUP.OUT"
initial_pic: .byte 0
observed_carry: .byte 0
pic_changes: .byte 0
mock_installed: .byte 0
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
