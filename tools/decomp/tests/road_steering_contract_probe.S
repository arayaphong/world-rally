.intel_syntax noprefix
.code32
.text
.global steering_seed, steering_capture
.extern steering_coefficients, steering_clamp, steering_decay
.extern steering_update, steering_bypass, steering_shutdown

.equ CAR_DWORDS, 0x10c / 4
.equ INPUT_BYTES, 20 + 4 * CAR_DWORDS
.equ OUTPUT_BYTES, 4 + 4 * CAR_DWORDS

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

/* Stop the live update before its first motion call and use its car record. */
steering_seed:
    image_base
    mov [edi + saved_car], esi
    sub esp, INPUT_BYTES
    mov [edi + scratch], esp
    lea edx, [edi + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lfailure
    movzx eax, ax
    mov [edi + input_handle], eax
    lea edx, [edi + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfailure
    movzx eax, ax
    mov [edi + output_handle], eax

.Lnext:
    mov ebx, [edi + input_handle]
    mov edx, [edi + scratch]
    mov ecx, INPUT_BYTES
    mov ax, 0x3f00
    int 0x21
    jc .Lfailure
    test ax, ax
    jz .Ldone
    cmp ax, INPUT_BYTES
    jne .Lfailure

    mov edx, [edi + scratch]
    mov eax, [edx + 8]
    mov [edi + 0x14200], eax
    mov eax, [edx + 12]
    mov [edi + 0x4d29a], eax
    mov eax, [edx + 16]
    mov [edi + 0x4d2a2], eax
    mov ebp, [edx + 4]
    mov ebx, edi
    lea esi, [edx + 20]
    mov edi, [ebx + saved_car]
    mov ecx, CAR_DWORDS
    push es
    push ds
    pop es
    cld
    rep movsd
    pop es
    mov esi, [ebx + saved_car]
    lea edi, [ebx + 0x4d296]
    cmp dword ptr [esi + 0x14], 0
    je .Ldispatch
    add [esi + 0x14], ebx
.Ldispatch:
    mov eax, [edx]
    cmp eax, 0
    je .Lcoefficients
    cmp eax, 1
    je .Lclamp
    cmp eax, 2
    je .Ldecay
    cmp eax, 3
    je .Lupdate
    cmp eax, 4
    jne .Lfailure
    jmp steering_bypass
.Lcoefficients:
    jmp steering_coefficients
.Lclamp:
    jmp steering_clamp
.Ldecay:
    jmp steering_decay
.Lupdate:
    jmp steering_update

steering_capture:
    image_base
    mov ebx, edi
    mov edx, [ebx + scratch]
    mov [edx], ebp
    lea edi, [edx + 4]
    mov ecx, CAR_DWORDS
    push es
    push ds
    pop es
    cld
    rep movsd
    pop es
    cmp dword ptr [edx + 4 + 0x14], 0
    je .Lwrite
    sub [edx + 4 + 0x14], ebx
.Lwrite:
    mov edi, ebx
    mov ebx, [edi + output_handle]
    mov ecx, OUTPUT_BYTES
    mov ax, 0x4000
    int 0x21
    jc .Lfailure
    cmp ax, OUTPUT_BYTES
    jne .Lfailure
    jmp .Lnext

.Ldone:
    add esp, INPUT_BYTES
    mov ebx, [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfailure
    mov ebx, [edi + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfailure
    jmp steering_shutdown
.Lfailure:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
saved_car: .long 0
scratch: .long 0
input_handle: .long 0
output_handle: .long 0
input_name: .asciz "C:\\STEERING.IN"
output_name: .asciz "C:\\STEERING.OUT"

.section .note.GNU-stack,"",@progbits
