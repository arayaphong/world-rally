.intel_syntax noprefix
.code32
.text

.global intro2_name_frame_abi
intro2_name_frame_abi:
    pushad
    call 1f
1:  pop eax
    sub eax,offset 1b
    push eax
    call intro2_update_name
    add esp,4
    bt eax,0
    popad
    ret

.global intro2_name_sound
intro2_name_sound:
    pushad
    mov edx,[esp+36]
    mov edx,[edx+0x4399d]
    mov al,[esp+40]
    mov bx,0x154
    xor cx,cx
    call intro2_name_legacy_sound
    popad
    ret

.section .note.GNU-stack,"",@progbits
