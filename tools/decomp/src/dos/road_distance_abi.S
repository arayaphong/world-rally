.intel_syntax noprefix
.code32
.text
.global road_distance_abi, road_distance_idiv
.extern road_distance_update, road_distance_resume

road_distance_abi:
    pushad
    lea ecx, [esp + 16] /* EBX, EDX, ECX and EAX in the PUSHAD frame */
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push ecx
    push eax
    push ebp
    push esi
    call road_distance_update
    add esp, 16
    popad
    jmp road_distance_resume

/* The quotient and remainder are returned in the i386 EDX:EAX result pair. */
road_distance_idiv:
    mov eax, [esp + 4]
    mov edx, [esp + 8]
    idiv dword ptr [esp + 12]
    ret

.section .note.GNU-stack,"",@progbits
