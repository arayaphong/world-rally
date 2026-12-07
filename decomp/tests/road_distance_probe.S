.intel_syntax noprefix
.code32
.text
.global distance_probe
.extern distance_entry, distance_shutdown

.equ CAR, 0x4f698
.equ CAR_BYTES, 0x148
.equ RANK_TAIL, 0x5c39c
.equ HEADER_BYTES, 20
.equ RECORD_BYTES, HEADER_BYTES + CAR_BYTES

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

/* Run after ROAD has loaded Scotland, using the same entry the live car update uses. */
distance_probe:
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
    lea edx, [edi + buffer]
    mov ecx, RECORD_BYTES
    mov ebx, [edi + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    test ax, ax
    jz .Ldone
    cmp ax, RECORD_BYTES
    jne .Lfail

    mov ebp, [edi + buffer]
    mov eax, [edi + buffer + 4]
    mov [edi + 0x14200], eax
    lea eax, [edi + CAR]
    cmp dword ptr [edi + buffer + 8], 0
    jne .Lranked
    add eax, CAR_BYTES
.Lranked:
    mov [edi + RANK_TAIL], eax
    mov eax, [edi + buffer + 12]
    mov [edi + RANK_TAIL - 4], eax
    mov eax, [edi + buffer + 16]
    mov [edi + RANK_TAIL + 4], eax

    push edi
    lea esi, [edi + buffer + HEADER_BYTES]
    add edi, CAR
    mov ecx, CAR_BYTES / 4
    push es
    push ds
    pop es
    cld
    rep movsd
    pop es
    pop edi
    lea esi, [edi + CAR]
    call distance_entry

    image_base
    mov [edi + buffer], eax
    mov [edi + buffer + 4], ebx
    mov [edi + buffer + 8], ecx
    mov [edi + buffer + 12], edx
    mov [edi + buffer + 16], ebp
    lea edx, [edi + buffer]
    mov ecx, HEADER_BYTES
    call .Lwrite
    lea edx, [edi + CAR]
    mov ecx, CAR_BYTES
    call .Lwrite
    jmp .Lnext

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
    jmp distance_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
buffer: .space RECORD_BYTES
input_name: .asciz "C:\\DISTANCE.IN"
output_name: .asciz "C:\\DISTANCE.OUT"

.section .note.GNU-stack,"",@progbits
