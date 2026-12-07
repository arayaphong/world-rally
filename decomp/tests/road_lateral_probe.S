.intel_syntax noprefix
.code32
.text
.global lateral_probe
.extern lateral_entry, lateral_shutdown

.equ CAR, 0x4f698
.equ CAR_BYTES, 0x148
.equ TRACK, 0x684fe
.equ TRACK_BYTES, 4 * 14
.equ HISTORY, 0x30ffc
.equ HISTORY_BYTES, 20 * 4
.equ INPUT_HEADER, 24
.equ OUTPUT_HEADER, 36
.equ INPUT_BYTES, INPUT_HEADER + TRACK_BYTES + HISTORY_BYTES + CAR_BYTES

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

.macro copy_seed target, source, size
    push edi
    lea esi, [edi + input + \source]
    add edi, \target
    mov ecx, \size / 4
    rep movsd
    pop edi
.endm

lateral_probe:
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

    mov eax, [edi + input + 4]
    mov [edi + 0x14200], eax
    mov al, [edi + input + 8]
    mov [edi + 0x481cf], al
    mov eax, [edi + input + 12]
    mov [edi + 0x30fec], eax
    mov eax, [edi + input + 16]
    mov [edi + 0x30ff4], eax
    mov eax, [edi + input + 20]
    mov [edi + 0x30fe0], eax
    lea eax, [edi + TRACK + TRACK_BYTES]
    mov [edi + 0x684f6], eax

    push es
    push ds
    pop es
    cld
    copy_seed TRACK, INPUT_HEADER, TRACK_BYTES
    copy_seed HISTORY, (INPUT_HEADER + TRACK_BYTES), HISTORY_BYTES
    copy_seed CAR, (INPUT_HEADER + TRACK_BYTES + HISTORY_BYTES), CAR_BYTES
    pop es

    lea esi, [edi + CAR]
    mov ebp, [edi + input]
    call lateral_entry

    push edi
    image_base
    mov [edi + output], eax
    mov [edi + output + 4], ebx
    mov [edi + output + 8], ecx
    mov [edi + output + 12], edx
    mov [edi + output + 16], ebp
    pop eax
    sub eax, edi
    mov [edi + output + 20], eax
    mov eax, [edi + 0x30fec]
    mov [edi + output + 24], eax
    mov eax, [edi + 0x30ff4]
    mov [edi + output + 28], eax
    mov eax, [edi + 0x30fe0]
    mov [edi + output + 32], eax

    lea edx, [edi + output]
    mov ecx, OUTPUT_HEADER
    call .Lwrite
    lea edx, [edi + HISTORY]
    mov ecx, HISTORY_BYTES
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
    jmp lateral_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
input: .space INPUT_BYTES
output: .space OUTPUT_HEADER
input_name: .asciz "C:\\LATERAL.IN"
output_name: .asciz "C:\\LATERAL.OUT"

.section .note.GNU-stack,"",@progbits
