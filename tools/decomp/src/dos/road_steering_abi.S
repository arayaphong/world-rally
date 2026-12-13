.intel_syntax noprefix
.code32
.text
.global road_steering_coefficients_abi, road_steering_clamp_abi, road_steering_decay_abi
.global road_steering_abi, road_steering_bypass_abi, road_steering_idiv
.extern road_steering_coefficients, road_steering_clamp_drag, road_steering_decay, road_steering_update
.extern road_steering_coefficients_resume, road_steering_clamp_resume, road_steering_decay_resume
.extern road_steering_resume

road_steering_coefficients_abi:
    pushad
    push ebp
    push esi
    call road_steering_coefficients
    add esp, 8
    popad
    jmp road_steering_coefficients_resume

road_steering_clamp_abi:
    pushad
    push esi
    call road_steering_clamp_drag
    add esp, 4
    popad
    mov eax, [esi + 0x2c]
    jmp road_steering_clamp_resume

road_steering_decay_abi:
    pushad
    call .Ldecay_base
.Ldecay_base:
    pop eax
    sub eax, offset .Ldecay_base
    push dword ptr [eax + 0x14200]
    push edi
    push esi
    call road_steering_decay
    add esp, 12
    popad
    jmp road_steering_decay_resume

road_steering_abi:
    pushad
    push 1
    jmp .Lupdate
road_steering_bypass_abi:
    pushad
    push 0
.Lupdate:
    call .Lupdate_base
.Lupdate_base:
    pop eax
    sub eax, offset .Lupdate_base
    push dword ptr [eax + 0x14200]
    push edi
    push ebp
    push esi
    call road_steering_update
    add esp, 20
    mov [esp + 8], eax
    popad
    jmp road_steering_resume

/* cdecl signed EDX:EAX / divisor with the original i386 quotient width. */
road_steering_idiv:
    mov eax, [esp + 4]
    mov edx, [esp + 8]
    idiv dword ptr [esp + 12]
    ret

.section .note.GNU-stack,"",@progbits
