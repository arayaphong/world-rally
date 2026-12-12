.intel_syntax noprefix
.code32
.text
.global font_probe_entry, font_probe_render

font_probe_entry:
    push ds
    pop es
    cld
    call 1f
1:  pop eax
    sub eax, offset 1b
    push eax
    call font_probe_main
    add esp, 4
    mov ah, 0x4c
    int 0x21

font_probe_render:
    push edi
    mov eax, [esp + 8]
    mov edi, [esp + 12]
    call original_draw_text
    sets dh
    setz dl
    movzx eax, dx
    pop edi
    ret

.section .note.GNU-stack,"",@progbits
