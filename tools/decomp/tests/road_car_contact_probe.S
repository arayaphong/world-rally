.intel_syntax noprefix
.code32
.text
.global car_contact_probe
.extern car_contact_entry, car_contact_shutdown

.equ CAR_TABLE, 0x4f698
.equ CARS_BYTES, 8 * 0x148
.equ CORRECTION_TABLE, 0x31228 - 19 * 2
.equ CORRECTION_BYTES, 39 * 2
.equ PAIR_SCRATCH, 0x4d266
.equ IMPACT, 0x64814
.equ HEADER_BYTES, 40

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

/* The scene calls this fixture after loading and updating its Scotland cars. */
car_contact_probe:
    image_base
    lea edx, [edi + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lfail
    movzx eax, ax
    mov [edi + input_handle], eax
    lea edx, [edi + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    movzx eax, ax
    mov [edi + output_handle], eax

.Lnext:
    lea edx, [edi + header]
    mov ecx, HEADER_BYTES
    call .Lread
    test ax, ax
    jz .Ldone
    cmp ax, HEADER_BYTES
    jne .Lfail

    mov eax, [edi + header]
    imul eax, eax, 14
    lea eax, [edi + eax + 0x684fe]
    mov [edi + 0x684f6], eax
    mov eax, [edi + header + 4]
    mov [edi + 0x30ff4], eax
    mov eax, [edi + header + 8]
    mov [edi + 0x30ff8], eax
    mov eax, [edi + header + 12]
    mov [edi + IMPACT], eax
    mov eax, [edi + header + 16]
    mov [edi + IMPACT + 4], eax
    mov eax, [edi + header + 20]
    mov [edi + IMPACT + 8], eax
    mov eax, [edi + header + 24]
    mov [edi + PAIR_SCRATCH], eax
    mov eax, [edi + header + 28]
    mov [edi + PAIR_SCRATCH + 4], eax
    mov eax, [edi + header + 32]
    mov [edi + PAIR_SCRATCH + 8], eax
    mov eax, [edi + header + 36]
    mov [edi + PAIR_SCRATCH + 12], eax
    lea edx, [edi + CORRECTION_TABLE]
    mov ecx, CORRECTION_BYTES
    call .Lread
    cmp ax, CORRECTION_BYTES
    jne .Lfail
    lea edx, [edi + CAR_TABLE]
    mov ecx, CARS_BYTES
    call .Lread
    cmp ax, CARS_BYTES
    jne .Lfail

    call car_contact_entry
    image_base
    lea edx, [edi + PAIR_SCRATCH]
    mov ecx, 16
    call .Lwrite
    lea edx, [edi + IMPACT]
    mov ecx, 12
    call .Lwrite
    lea edx, [edi + CAR_TABLE]
    mov ecx, CARS_BYTES
    call .Lwrite
    jmp .Lnext

.Lread:
    mov ebx, [edi + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    ret
.Lwrite:
    mov ebx, [edi + output_handle]
    mov ax, 0x4000
    int 0x21
    jc .Lfail
    cmp ax, cx
    jne .Lfail
    ret

.Ldone:
    mov ebx, [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    mov ebx, [edi + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    jmp car_contact_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
header: .space HEADER_BYTES
input_name: .asciz "C:\\CARPAIR.IN"
output_name: .asciz "C:\\CARPAIR.OUT"

.section .note.GNU-stack,"",@progbits
