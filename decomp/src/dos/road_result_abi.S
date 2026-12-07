.intel_syntax noprefix
.code32
.text
.global road_result_abi, road_result_rank
.extern road_result_write, road_result_rank_entry

road_result_abi:
    pushad
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call road_result_write
    add esp, 4
    popad
    ret

road_result_rank:
    push ebp
    push edi
    push esi
    push ebx
    call road_result_rank_entry
    pop ebx
    pop esi
    pop edi
    pop ebp
    ret

.section .note.GNU-stack,"",@progbits
