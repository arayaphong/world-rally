.intel_syntax noprefix
.code32
.text
.global road_prepare_rows_abi, road_draw_sky_abi, road_draw_surface_abi
.extern road_prepare_rows, road_draw_sky, road_draw_surface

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

entry road_prepare_rows_abi, road_prepare_rows
entry road_draw_sky_abi, road_draw_sky
entry road_draw_surface_abi, road_draw_surface

.section .note.GNU-stack,"",@progbits
