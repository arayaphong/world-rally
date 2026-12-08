.intel_syntax noprefix
.code32
.text
.global road_opponents_init_abi
.extern road_opponents_prepare, road_opponents_finish_init, road_opponents_rank_entry

road_opponents_init_abi:
    pushad
    call 1f
1:
    pop eax
    sub eax, offset 1b
    cld
    push eax
    call road_opponents_prepare
    /* Ranking is already routed to C through this shared LE entry. */
    call road_opponents_rank_entry
    call road_opponents_finish_init
    add esp, 4
    popad
    ret

.section .note.GNU-stack,"",@progbits
