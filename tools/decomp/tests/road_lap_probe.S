.intel_syntax noprefix
.code32
.text
.global lap_probe
.extern lap_entry, rank_entry, lap_shutdown

.equ CARS, 0x4f698
.equ CAR_BYTES, 0x148
.equ CARS_BYTES, 8 * CAR_BYTES
.equ RANK, 0x5c364
.equ RANK_BYTES, 8 * 8
.equ INPUT_HEADER, 24
.equ OUTPUT_HEADER, 32
.equ INPUT_BYTES, INPUT_HEADER + RANK_BYTES + CARS_BYTES

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

lap_probe:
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
    lea edx, [edi + input]
    mov ecx, INPUT_BYTES
    mov ebx, [edi + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    test ax, ax
    jz .Ldone
    cmp ax, INPUT_BYTES
    jne .Lfail

    mov eax, [edi + input + 8]
    mov [edi + 0x14200], eax
    mov eax, [edi + input + 12]
    lea eax, [edi + eax + 0x684fe]
    mov [edi + 0x684f6], eax
    mov ax, [edi + input + 16]
    mov [edi + 0x5954e], ax
    mov ax, [edi + input + 20]
    mov [edi + 0x59552], ax
    mov word ptr [edi + 0x6806c], 99
    mov dword ptr [edi + 0x49dc5], 0x111
    mov dword ptr [edi + 0x5266a], 0x222

    lea esi, [edi + input + INPUT_HEADER]
    lea edx, [edi + RANK]
    mov ecx, 8
.Lrank_seed:
    imul eax, [esi], CAR_BYTES
    lea eax, [edi + eax + CARS]
    mov [edx], eax
    mov eax, [esi + 4]
    mov [edx + 4], eax
    add esi, 8
    add edx, 8
    loop .Lrank_seed

    push edi
    lea esi, [edi + input + INPUT_HEADER + RANK_BYTES]
    add edi, CARS
    mov ecx, CARS_BYTES / 4
    push es
    push ds
    pop es
    cld
    rep movsd
    pop es
    pop edi

    lea esi, [edi + CARS]
    mov ebp, [edi + input + 4]
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx
    cmp dword ptr [edi + input], 0
    jne .Lrank
    call lap_entry
    jmp .Lcapture
.Lrank:
    call rank_entry

.Lcapture:
    image_base
    lea esi, [edi + RANK]
    cmp ebx, esi
    jb .Lregisters
    add esi, RANK_BYTES
    cmp ebx, esi
    ja .Lregisters
    sub ebx, edi
.Lregisters:
    mov [edi + output], eax
    mov [edi + output + 4], ebx
    mov [edi + output + 8], ecx
    mov [edi + output + 12], edx
    mov [edi + output + 16], ebp
    movzx eax, word ptr [edi + 0x6806c]
    mov [edi + output + 20], eax
    mov eax, [edi + 0x49dc5]
    mov [edi + output + 24], eax
    mov eax, [edi + 0x5266a]
    mov [edi + output + 28], eax

    lea esi, [edi + RANK]
    mov ecx, 8
.Lnormalize_rank:
    sub [esi], edi
    add esi, 8
    loop .Lnormalize_rank

    lea edx, [edi + output]
    mov ecx, OUTPUT_HEADER
    call .Lwrite
    lea edx, [edi + RANK]
    mov ecx, RANK_BYTES
    call .Lwrite
    lea edx, [edi + CARS]
    mov ecx, CARS_BYTES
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
    jmp lap_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
input: .space INPUT_BYTES
output: .space OUTPUT_HEADER
input_name: .asciz "C:\\LAPTEST.IN"
output_name: .asciz "C:\\LAPTEST.OUT"

.section .note.GNU-stack,"",@progbits
