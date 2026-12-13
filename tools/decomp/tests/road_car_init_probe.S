.intel_syntax noprefix
.code32
.text
.global observe_car_init, probe_car_template_error, probe_rally_state_error
.ifdef OVERRIDE_MAGIC
.global override_rally_magic
.extern probe_rally_entry
.endif
.ifdef OVERRIDE_COURSE
.global override_lap_selector
.extern probe_lap_entry
.endif

.macro write_field address, length
    lea edx, [ebx + \address]
    mov ecx, \length
    call .Lwrite
.endm

.ifdef OVERRIDE_MAGIC
/* Change the signature after the separate course reader has used it. */
override_rally_magic:
    pushfd
    push eax
    push edx
    call 1f
1:
    pop eax
    sub eax, offset 1b
    mov edx, 0xafa00
    sub edx, [eax + 0x155]
    mov dword ptr [edx + 0xd3], 0
    pop edx
    pop eax
    popfd
    jmp probe_rally_entry
.endif

.ifdef OVERRIDE_COURSE
override_lap_selector:
    push eax
    call 1f
1:
    pop eax
    sub eax, offset 1b
    mov dword ptr [eax + 0x593da], 0
    pop eax
    jmp probe_lap_entry
.endif

/* Replace the first opponent setup call after car, lap and grid initialization. */
observe_car_init:
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
    cld
    lea edx, [ebx + filename]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    mov [ebx + handle], ax

    lea edi, [ebx + scratch]
    mov eax, [ebx + 0x593da]
    stosd
    mov eax, [ebx + 0x684fa]
    stosd
    movzx eax, word ptr [ebx + 0x5954e]
    stosd
    mov eax, [ebx + 0x246ae]
    and eax, 0xffffff
    stosd
    mov eax, [ebx + 0x2499c]
    stosd
    movzx eax, byte ptr [ebx + 0x5cac0]
    stosd
    mov esi, 0xafa00
    sub esi, [ebx + 0x155]
    mov eax, [esi + 0xd3]
    stosd
    mov eax, [ebx + 0x52775]
    stosd
    movzx eax, byte ptr [ebx + 0x4660d]
    stosd
    mov eax, [ebx + 0x5266a]
    stosd
    mov eax, [ebx + 0x511da]
    stosd
    mov eax, [ebx + 0x511de]
    stosd
    mov eax, [ebx + 0x511e2]
    stosd
    mov eax, [ebx + 0x52771]
    stosd
    mov eax, [ebx + 0x23d6a]
    stosd
    write_field scratch, 60
    write_field 0x4f698, 8*0x148
    write_field 0x527b8, 32

    lea esi, [ebx + 0x5c3a4]
    lea edi, [ebx + scratch]
    mov ecx, 8
.Lmetadata:
    lodsd
    sub eax, ebx
    stosd
    movsd
    movsd
    movsd
    loop .Lmetadata
    write_field scratch, 128

    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    mov ax, 0x4c00
    jmp .Lexit

probe_car_template_error:
    mov ax, 0x4c73
    jmp .Lexit
probe_rally_state_error:
    mov ax, 0x4c74
    jmp .Lexit
.Lfail:
    mov ax, 0x4c7f
.Lexit:
    int 0x21
    hlt

.Lwrite:
    push ebx
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lfail
    cmp ax, cx
    jne .Lfail
    ret

filename: .asciz "C:\\CARS.OUT"
handle: .word 0
scratch: .space 128

.section .note.GNU-stack,"",@progbits
