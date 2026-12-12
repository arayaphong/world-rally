.intel_syntax noprefix
.code32
.text

.global setup_accept_sound_abi
setup_accept_sound_abi:
    pushad
    cld
    call 1f
1:  pop eax
    sub eax,offset 1b
    push eax
    call setup_accept_sound
    add esp,4
    cmp al,1
    popad
    jne 2f
    ret
2:  /* The original error dialog restores the callback's saved EAX. */
    push eax
    jmp setup_sound_error_dialog

.section .note.GNU-stack,"",@progbits
