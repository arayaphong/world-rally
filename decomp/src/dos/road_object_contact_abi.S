.intel_syntax noprefix
.code32
.text
.global road_object_contact_abi, road_object_contact_sound, road_object_contact_flash
.extern road_object_contact_detect, road_le_object_contact_sound

/* The relocated MOV before the hook puts the cars in EBP. */
road_object_contact_abi:
    pushad
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push eax
    push ebp
    call road_object_contact_detect
    add esp, 8
    popad
    add ebp, 8 * 0x148
    mov ecx, 0
    ret

road_object_contact_sound:
    push ebp
    push esi
    mov ebp, [esp + 12]
    mov esi, [esp + 16]
    call road_le_object_contact_sound
    pop esi
    pop ebp
    ret

road_object_contact_flash:
    mov dx, 0x3c8
    xor eax, eax
    out dx, al
    inc dx
    mov al, 0x3f
    out dx, al
    xor eax, eax
    out dx, al
    out dx, al
    ret

.section .note.GNU-stack,"",@progbits
