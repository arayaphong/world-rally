.intel_syntax noprefix
.code32
.text
.global hud_probe
.extern hud_entry, hud_shutdown

.equ HUD, 0x68060
.equ CAR, 0x4f698
.equ HUD_BYTES, 26
.equ CAR_BYTES, 0x148
.equ INPUT_BYTES, 4 + HUD_BYTES + CAR_BYTES
.equ REGISTER_BYTES, 20

/* Run after Scotland is loaded, and stop the player path before it enters the icon update. */
hud_probe:
    call 1f
1:
    pop edi
    sub edi, offset 1b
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

    mov ebx, edi
    push es
    push ds
    pop es
    cld
    lea esi, [ebx + buffer + 4]
    lea edi, [ebx + HUD]
    mov ecx, HUD_BYTES
    rep movsb
    lea edi, [ebx + CAR]
    mov ecx, CAR_BYTES / 4
    rep movsd
    pop es
    mov edi, ebx
    lea esi, [edi + CAR]
    mov ebp, [edi + buffer]
    mov eax, 0x10203040
    mov ebx, 0x11223344
    mov ecx, 0x12345678
    mov edx, 0x23456789
    call hud_entry

    mov [edi + buffer], eax
    mov [edi + buffer + 4], ebx
    mov [edi + buffer + 8], ecx
    mov [edi + buffer + 12], edx
    mov [edi + buffer + 16], ebp
    lea edx, [edi + buffer]
    mov ecx, REGISTER_BYTES
    call .Lwrite
    lea edx, [edi + HUD]
    mov ecx, HUD_BYTES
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
    jmp hud_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
buffer: .space INPUT_BYTES
input_name: .asciz "C:\\HUD.IN"
output_name: .asciz "C:\\HUD.OUT"

.section .note.GNU-stack,"",@progbits
