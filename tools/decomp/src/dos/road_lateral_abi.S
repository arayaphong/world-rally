.intel_syntax noprefix
.code32
.text
.global road_lateral_abi
.extern road_lateral_update, road_lateral_resume

road_lateral_abi:
    pushad
    mov ecx, esp
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push ecx
    push eax
    push esi
    call road_lateral_update
    add esp, 12
    popad
    jmp road_lateral_resume

.section .note.GNU-stack,"",@progbits
