.intel_syntax noprefix
.code32
.text
.global road_car_contact_abi, road_car_contact_effect
.extern road_car_contact_detect, road_le_car_contact_effect

/* The original relocated MOV immediately before the hook puts the cars in ESI. */
road_car_contact_abi:
    pushad
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push eax
    push esi
    call road_car_contact_detect
    add esp, 8
    popad
    add esi, 8 * 0x148
    mov ecx, 0
    ret

road_car_contact_effect:
    push esi
    mov esi, [esp + 8]
    call road_le_car_contact_effect
    pop esi
    ret

.section .note.GNU-stack,"",@progbits
