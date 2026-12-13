.intel_syntax noprefix
.code32
.text
.global road_moving_abi, road_moving_reserve, road_moving_remove, road_moving_place
.extern road_moving_update, road_le_reserve_object, road_le_remove_object, road_le_place_object

road_moving_abi:
    pushad
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call road_moving_update
    add esp, 4
    popad
    ret

road_moving_reserve:
    push esi
    mov esi, [esp + 8]
    mov ecx, [esp + 12]
    call road_le_reserve_object
    xor eax, eax
    test ecx, ecx
    setz al
    pop esi
    ret

road_moving_remove:
    push edi
    push esi
    push ebx
    mov esi, [esp + 16]
    call road_le_remove_object
    pop ebx
    pop esi
    pop edi
    ret

road_moving_place:
    push edi
    push esi
    push ebx
    mov esi, [esp + 16]
    call road_le_place_object
    pop ebx
    pop esi
    pop edi
    ret

.section .note.GNU-stack,"",@progbits
