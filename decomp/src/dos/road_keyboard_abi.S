.intel_syntax noprefix
.code32
.text
.global road_keyboard_abi
.extern road_keyboard_read, road_resume_controls

/* The displaced JNC still tests bit 1 of the car flags in CF. */
road_keyboard_abi:
    jnc .Lresume
    sub esp, 16
    mov edx, esp
    call .Lbase
.Lbase:
    pop ebx
    sub ebx, offset .Lbase
    push edx
    lea ecx, [ebx + 0x59550]
    push ecx
    lea ecx, [esi + 0x11a]
    push ecx
    lea ecx, [ebx + 0x5e3]
    push ecx
    lea ecx, [ebx + 0x52914]
    push ecx
    push eax
    call road_keyboard_read
    add esp, 24
    mov eax, dword ptr [esp]
    mov ecx, dword ptr [esp + 4]
    mov edx, dword ptr [esp + 8]
.ifdef ROAD_TRACE_KEYS
    mov dword ptr [ebx + road_trace_mask], eax
.endif
    mov ebx, dword ptr [esp + 12]
    lea esp, [esp + 16]
.Lresume:
    jmp road_resume_controls

.section .note.GNU-stack,"",@progbits
