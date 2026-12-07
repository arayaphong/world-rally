.intel_syntax noprefix
.code32
.text
.global road_surface_abi
.extern road_surface_update, road_surface_resume

/* Enter before the old MOV EBP,[ESI+CC] with the loop's return address intact. */
road_surface_abi:
    pushad
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push eax
    push esi
    call road_surface_update
    add esp, 8
    mov [esp], eax
    mov eax, [esi + 0xcc]
    mov [esp + 8], eax
    popad
    jmp road_surface_resume

.section .note.GNU-stack,"",@progbits
