.intel_syntax noprefix
.code32
.text
.global road_present_abi, road_present_rank, road_present_lap, road_present_speed
.extern road_present_frame, road_rank_renderer, road_lap_renderer, road_speed_renderer

road_present_abi:
    pushad
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call road_present_frame
    add esp, 4
    popad
    ret

.macro hud name, renderer
\name:
    pushad
.global \name\()_call
\name\()_call:
    call \renderer
    popad
    ret
.endm

hud road_present_rank, road_rank_renderer
hud road_present_lap, road_lap_renderer
hud road_present_speed, road_speed_renderer

.section .note.GNU-stack,"",@progbits
