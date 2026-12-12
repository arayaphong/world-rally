.intel_syntax noprefix
.code32
.text
.global intro2_draw_text_abi

/* The COD call receives EAX = text and EDI = destination. The former
 * routine restored all registers and left flags from the final comparison. */
intro2_draw_text_abi:
    pushad
    cld
    call 1f
1:  pop edx
    sub edx, offset 1b
    push edi
    push eax
    push edx
    call hiscore_draw_text
    add esp, 12
    cmp al, 0
    popad
    ret

.section .note.GNU-stack,"",@progbits
