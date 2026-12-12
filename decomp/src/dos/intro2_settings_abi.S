.intel_syntax noprefix
.code32
.text

.global intro2_read_settings_abi
intro2_read_settings_abi:
    pushad
    cld
    call 1f
1:  pop eax
    sub eax,offset 1b
    push eax
    call intro2_read_settings
    add esp,4
    cmp eax,1
    popad
    ret

.global intro2_open_config
intro2_open_config:
    mov edx,[esp+4]
    jmp intro2_dos_open

.global intro2_select_media_root
intro2_select_media_root:
    pushad
    mov edx,[esp+36]
    call intro2_dos_select_directory
    setnc al
    movzx eax,al
    mov [esp+28],eax
    popad
    ret

.section .note.GNU-stack,"",@progbits
