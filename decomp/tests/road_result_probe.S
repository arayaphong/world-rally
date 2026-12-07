.intel_syntax noprefix
.code32
.text
.global result_probe
.extern result_entry, result_shutdown

.equ CARS, 0x4f698
.equ CAR_BYTES, 8 * 0x148
.equ RANK, 0x5c364
.equ RANK_BYTES, 8 * 8
.equ AUX, 0x5c3a4
.equ AUX_BYTES, 8 * 16
.equ HEADER_BYTES, 16
.equ VGA_PHYSICAL, 0xafa00
.equ VGA_BYTES, 221
.equ INPUT_BYTES, HEADER_BYTES + CAR_BYTES + RANK_BYTES + AUX_BYTES + VGA_BYTES
.equ OUTPUT_BYTES, 4 + CAR_BYTES + RANK_BYTES + VGA_BYTES

.macro image_base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

/* The first scene update after Scotland is loaded supplies the real VGA mapping. */
result_probe:
    image_base
    cld
    lea edx, [ebx + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lfail
    mov [ebx + input_handle], ax
    lea edx, [ebx + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    mov [ebx + output_handle], ax

.Lnext:
    lea edx, [ebx + input]
    mov ecx, INPUT_BYTES
    movzx ebx, word ptr [ebx + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    image_base
    test ax, ax
    jz .Ldone
    cmp ax, INPUT_BYTES
    jne .Lfail

    lea esi, [ebx + input]
    mov al, [esi]
    mov [ebx + 0x59e77], al
    mov al, [esi + 1]
    mov [ebx + 0x5cac0], al
    mov ax, [esi + 2]
    mov [ebx + 0x59552], ax
    mov word ptr [ebx + 0x6806c], 0x6123
    mov eax, [esi + 4]
    mov [ebx + 0x2499c], eax
    mov eax, [esi + 8]
    mov [ebx + 0x593da], eax
    mov ax, [esi + 12]
    mov [ebx + 0x246ae], ax
    mov al, [esi + 14]
    mov [ebx + 0x246b0], al
    lea eax, [ebx + 0x684fe + 64 * 14]
    mov [ebx + 0x684f6], eax
    mov eax, VGA_PHYSICAL
    sub eax, [ebx + 0x155]
    dec eax
    mov [ebx + vga_start], eax

    add esi, HEADER_BYTES
    lea edi, [ebx + CARS]
    mov ecx, CAR_BYTES / 4
    rep movsd
    lea edi, [ebx + RANK]
    mov ecx, 8
.Lrank:
    imul eax, dword ptr [esi], 0x148
    lea eax, [ebx + CARS + eax]
    stosd
    add esi, 4
    movsd
    loop .Lrank
    /* AUX follows the ranking entries in the image. */
    mov ecx, 8
.Laux:
    imul eax, dword ptr [esi], 0x148
    lea eax, [ebx + CARS + eax]
    stosd
    add esi, 4
    movsd
    movsd
    movsd
    loop .Laux
    mov edi, [ebx + vga_start]
    mov ecx, VGA_BYTES
    rep movsb
    call result_entry
    image_base

    lea edi, [ebx + output]
    mov ax, [ebx + 0x59552]
    stosw
    mov ax, [ebx + 0x6806c]
    stosw
    lea esi, [ebx + CARS]
    mov ecx, CAR_BYTES / 4
    rep movsd
    lea esi, [ebx + RANK]
    mov ecx, 8
.Lsave_rank:
    lodsd
    sub eax, ebx
    sub eax, CARS
    stosd
    movsd
    loop .Lsave_rank
    mov esi, [ebx + vga_start]
    mov ecx, VGA_BYTES
    rep movsb

    lea edx, [ebx + output]
    mov ecx, OUTPUT_BYTES
    movzx ebx, word ptr [ebx + output_handle]
    mov ax, 0x4000
    int 0x21
    jc .Lfail
    cmp ax, OUTPUT_BYTES
    jne .Lfail
    image_base
    jmp .Lnext

.Ldone:
    push ebx
    movzx ebx, word ptr [ebx + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    pop ebx
    movzx ebx, word ptr [ebx + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    jmp result_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .word 0
output_handle: .word 0
vga_start: .long 0
input: .space INPUT_BYTES
output: .space OUTPUT_BYTES
input_name: .asciz "C:\\RESULT.IN"
output_name: .asciz "C:\\RESULT.OUT"

.section .note.GNU-stack,"",@progbits
