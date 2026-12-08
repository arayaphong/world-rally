.intel_syntax noprefix
.code32
.text
.global road_shadow_abi, road_impact_draw_abi, road_driver_draw_abi, road_conditional_blit
.extern road_draw_shadow, road_draw_impact, road_draw_driver

.macro entry name, routine
\name:
    pushad
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call \routine
    add esp, 4
    popad
    ret
.endm

entry road_shadow_abi, road_draw_shadow
entry road_impact_draw_abi, road_draw_impact
entry road_driver_draw_abi, road_draw_driver

/* The loaded asset consumes ESI (stream), EDI (destination) and EDX (stride). */
road_conditional_blit:
    pushad
    mov ebx, [esp + 36]
    mov esi, [esp + 40]
    mov edi, [esp + 44]
    mov edx, [esp + 48]
    call ebx
    cld
    popad
    ret

.section .note.GNU-stack,"",@progbits
