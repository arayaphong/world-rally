.intel_syntax noprefix
.code32
.text
.global road_powerup_abi, road_powerup_reserve, road_powerup_place
.extern road_powerup_dispatch, road_powerup_resume
.extern road_le_reserve_object, road_le_place_object

/* The LE entry executes PUSHAD before branching here. */
road_powerup_abi:
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push eax
    push ebp
    push esi
    call road_powerup_dispatch
    add esp, 12
    jmp road_powerup_resume

road_powerup_reserve:
    push esi
    mov esi, [esp + 8]
    mov ecx, 1
    call road_le_reserve_object
    xor eax, eax
    test ecx, ecx
    setz al
    pop esi
    ret

road_powerup_place:
    push ebx
    push esi
    push edi
    mov esi, [esp + 16]
    call road_le_place_object
    pop edi
    pop esi
    pop ebx
    ret

.section .note.GNU-stack,"",@progbits
