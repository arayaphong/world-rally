.intel_syntax noprefix
.code32
.text

.global setup_button_binding_abi
setup_button_binding_abi:
    pushad
    cld
    push esi                       /* Row supplied by the shipped menu table. */
    call 1f
1:  pop eax
    sub eax,offset 1b
    push eax
    call setup_button_binding
    add esp,8
    popad
    ret

.section .note.GNU-stack,"",@progbits
