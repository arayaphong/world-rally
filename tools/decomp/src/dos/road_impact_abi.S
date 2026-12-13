.intel_syntax noprefix
.code32
.text
.global road_impact_abi
.extern road_impact_update, road_impact_resume

road_impact_abi:
    pushad
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push eax
    push ebp
    push esi
    call road_impact_update
    add esp, 12
    mov [esp + 28], eax
    popad
    jmp road_impact_resume

.section .note.GNU-stack,"",@progbits
