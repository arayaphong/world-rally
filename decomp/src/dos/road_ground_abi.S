.intel_syntax noprefix
.code32
.text
.global road_ground_abi
.extern road_ground_update, road_ground_resume

road_ground_abi:
    /* Replace the displaced PUSHAD. The ground-contact continuation pops it. */
    pushad
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push eax
    push esi
    call road_ground_update
    add esp, 8
    mov edi, eax
    jmp road_ground_resume

.section .note.GNU-stack,"",@progbits
