.intel_syntax noprefix
.code32
.text
.global road_speed_abi, road_speed_request_brake_effect
.extern road_speed_update, road_speed_resume, road_brake_effect

road_speed_abi:
    pushad
    call .Lbase
.Lbase:
    pop eax
    sub eax, offset .Lbase
    push dword ptr [eax + 0x593de]
    push dword ptr [eax + 0x14200]
    lea eax, [eax + 0x511da]
    push eax
    push ebp
    push esi
    call road_speed_update
    add esp, 20
    popad
    /* The original continuation starts by setting flags with CMP. */
    jmp road_speed_resume

road_speed_request_brake_effect:
    push esi
    mov esi, [esp + 8]
    call road_brake_effect
    pop esi
    ret

.section .note.GNU-stack,"",@progbits
