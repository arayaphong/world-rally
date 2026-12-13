.intel_syntax noprefix
.code32
.text
.global moving_probe
.extern moving_entry, moving_shutdown

.equ POOL, 0x570b4
.equ SLOT_BYTES, 32
.equ POOL_BYTES, 256 * SLOT_BYTES
.equ TRACK, 0x684fe
.equ INPUT_HEADER, 32
.equ INPUT_BYTES, INPUT_HEADER + POOL_BYTES
.equ OUTPUT_HEADER, 4
.equ OUTPUT_BYTES, OUTPUT_HEADER + POOL_BYTES + SLOT_BYTES

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

moving_probe:
    image_base
    cld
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
    mov ecx, INPUT_BYTES
    mov ebx, [edi + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    test ax, ax
    jz .Ldone
    cmp ax, INPUT_BYTES
    jne .Lfail

    mov eax, [edi + buffer]
    mov [edi + 0x14200], eax
    imul eax, dword ptr [edi + buffer + 4], 14
    lea eax, [edi + TRACK + eax]
    mov [edi + 0x684f6], eax
    mov eax, [edi + buffer + 8]
    mov [edi + 0x4f698 + 0x24], eax
    mov eax, [edi + buffer + 12]
    mov [edi + 0x5a2f4], eax
    imul eax, dword ptr [edi + buffer + 16], SLOT_BYTES
    lea eax, [edi + POOL + eax]
    mov [edi + 0x56c80], eax
    mov eax, [edi + buffer + 20]
    mov [edi + passes], eax
    mov eax, [edi + buffer + 24]
    mov [edi + TRACK + 4], eax
    mov ax, [edi + buffer + 28]
    mov [edi + TRACK + 8], ax
    mov dword ptr [edi + POOL - SLOT_BYTES + 6], -1

    push edi
    lea esi, [edi + buffer + INPUT_HEADER]
    add edi, POOL
    mov ecx, POOL_BYTES / 4
    rep movsd
    mov eax, -1
    mov ecx, SLOT_BYTES / 4
    rep stosd
    pop edi
    lea esi, [edi + POOL]
.Linput_pointer:
    cmp word ptr [esi], -1
    je .Lrun
    cmp byte ptr [esi + 10], 4
    jne .Linput_frame
    cmp dword ptr [esi + 20], -1
    je .Lnext_input
    add [esi + 20], edi
    jmp .Lnext_input
.Linput_frame:
    cmp byte ptr [esi + 10], 6
    jne .Lnext_input
    add [esi + 16], edi
.Lnext_input:
    add esi, SLOT_BYTES
    jmp .Linput_pointer

.Lrun:
    call moving_entry
    image_base
    dec dword ptr [edi + passes]
    jnz .Lrun

    mov eax, [edi + 0x56c80]
    sub eax, edi
    sub eax, POOL
    sar eax, 5
    mov [edi + buffer], eax
    push edi
    lea esi, [edi + POOL]
    lea edi, [edi + buffer + OUTPUT_HEADER]
    mov ecx, (POOL_BYTES + SLOT_BYTES) / 4
    rep movsd
    pop edi
    lea esi, [edi + buffer + OUTPUT_HEADER]
.Loutput_pointer:
    cmp word ptr [esi], -1
    je .Lwrite
    cmp byte ptr [esi + 10], 4
    jne .Loutput_frame
    cmp dword ptr [esi + 20], -1
    je .Lnext_output
    sub [esi + 20], edi
    jmp .Lnext_output
.Loutput_frame:
    cmp byte ptr [esi + 10], 6
    jne .Lnext_output
    sub [esi + 16], edi
.Lnext_output:
    add esi, SLOT_BYTES
    jmp .Loutput_pointer

.Lwrite:
    lea edx, [edi + buffer]
    mov ecx, OUTPUT_BYTES
    mov ebx, [edi + output_handle]
    mov ax, 0x4000
    int 0x21
    jc .Lfail
    cmp ax, OUTPUT_BYTES
    jne .Lfail
    jmp .Lnext

.Ldone:
    mov ebx, [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    mov ebx, [edi + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    jmp moving_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
passes: .long 0
buffer: .space OUTPUT_BYTES
input_name: .asciz "C:\\MOVING.IN"
output_name: .asciz "C:\\MOVING.OUT"

.section .note.GNU-stack,"",@progbits
