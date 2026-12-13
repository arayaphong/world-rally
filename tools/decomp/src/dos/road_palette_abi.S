.intel_syntax noprefix
.code32
.text
.global road_enter_palette_abi, road_setup_palette_abi, road_wait_palette_abi
.global road_seed_palette_abi, road_exit_palette_abi, road_track_palette_abi
.extern road_palette_enter, road_palette_setup, road_palette_wait_retrace
.extern road_palette_seed, road_palette_exit_tick, road_palette_track, road_publish_result, road_resume_track_palette

.macro bridge routine
    pushad
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call \routine
    add esp, 4
.endm

.macro normal name, routine
\name:
    bridge \routine
    popad
    ret
.endm

normal road_enter_palette_abi, road_palette_enter
normal road_setup_palette_abi, road_palette_setup
normal road_wait_palette_abi, road_palette_wait_retrace
normal road_seed_palette_abi, road_palette_seed

road_track_palette_abi:
    bridge road_palette_track
    popad
    jmp road_resume_track_palette

/* The existing result call and its continuation own the handoff to RALLY. */
road_exit_palette_abi:
    bridge road_palette_exit_tick
    test eax, eax
    jne .Lpublish
    popad
    ret
.Lpublish:
    popad
    jmp road_publish_result

.section .note.GNU-stack,"",@progbits
