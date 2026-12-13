.intel_syntax noprefix
.code32
.text
.global road_rank_abi, road_lap_abi
.extern road_rank_update, road_lap_update, road_lap_resume

.macro image_base
    call 1f
1:
    pop eax
    sub eax, offset 1b
.endm

/* The original CMP before the hook controls the frozen ranking path. */
road_rank_abi:
    jne .Lrank_return
    pushad
    mov ecx, esp
    image_base
    push ecx
    push eax
    call road_rank_update
    add esp, 8
    popad
.Lrank_return:
    ret

/* EAX is the size of the loaded track data, calculated by the original LE instructions. */
road_lap_abi:
    pushad
    mov ecx, esp
    image_base
    push ecx
    push eax
    push ebp
    push esi
    call road_lap_update
    add esp, 16
    popad
    jmp road_lap_resume

.section .note.GNU-stack,"",@progbits
