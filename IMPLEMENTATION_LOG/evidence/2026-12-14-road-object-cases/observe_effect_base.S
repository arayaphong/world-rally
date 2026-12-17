.intel_syntax noprefix
.code32
.text
.global observe_effect_base
.extern original_setup_oscillators
.equ EFFECT_BASE, 0x5a2f4
.equ DESCRIPTORS, 0x4bcee
.equ DESC_BYTES, 36

observe_effect_base:
    call original_setup_oscillators
    call 1f
1:
    pop esi
    sub esi, offset 1b
    mov edi, [esi + EFFECT_BASE]
    cmp edi, 29
    ja .Lfail
    lea edx, [esi + buffer]
    mov [edx], edi
    imul edi, edi, DESC_BYTES
    mov ax, [esi + edi + DESCRIPTORS]
    mov [edx + 4], ax
    mov ax, [esi + edi + DESCRIPTORS + 4 * DESC_BYTES]
    mov [edx + 6], ax
    mov ax, [esi + edi + DESCRIPTORS + 9 * DESC_BYTES]
    mov [edx + 8], ax

    lea edx, [esi + filename]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    movzx ebx, ax
    lea edx, [esi + buffer]
    mov ecx, 10
    mov ax, 0x4000
    int 0x21
    jc .Lfail
    cmp ax, 10
    jne .Lfail
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    mov ax, 0x4c00
    jmp .Lexit
.Lfail:
    mov ax, 0x4cff
.Lexit:
    int 0x21
    hlt

.balign 4
buffer: .space 10
filename: .asciz "C:\\FXBASE.OUT"
.section .note.GNU-stack,"",@progbits
