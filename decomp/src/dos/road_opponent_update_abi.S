.intel_syntax noprefix
.code32
.text
.global road_opponents_update_abi
.extern road_opponents_update

road_opponents_update_abi:
    pushad
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call road_opponents_update
    add esp, 4
    popad
    ret

.section .note.GNU-stack,"",@progbits
