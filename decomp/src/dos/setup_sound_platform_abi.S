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
    cmp al,1
    je 2f
    call setup_acknowledge_sound_warning
    stc
2:  lea esp,[esp+4]
    popad
    ret

.section .note.GNU-stack,"",@progbits
