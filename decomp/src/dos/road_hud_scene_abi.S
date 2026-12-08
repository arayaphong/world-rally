.intel_syntax noprefix
.code32
.text
.global road_hud_minimap_abi, road_hud_notices_abi
.extern road_hud_draw_minimap, road_hud_draw_notices

.macro entry name, routine
\name:
    pushad
    cld
    mov ecx, esp
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push ecx
    push eax
    call \routine
    add esp, 8
    popad
    ret
.endm

entry road_hud_minimap_abi, road_hud_draw_minimap
entry road_hud_notices_abi, road_hud_draw_notices

.section .note.GNU-stack,"",@progbits
