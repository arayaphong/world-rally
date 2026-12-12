.intel_syntax noprefix
.code32
.text
.global probe_locale, probe_locale_abort

probe_locale:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    mov ax, 0x3d00
    lea edx, [ebp + input_name]
    int 0x21
    jc fail
    movzx ebx, ax
    mov ax, 0x3f00
    mov ecx, 2
    lea edx, [ebp + selector]
    int 0x21
    jc fail
    cmp ax, 2
    jne fail
    mov ax, 0x3e00
    int 0x21

    /* Load the other option first, as a runtime locale switch does. */
    xor eax, eax
    cmp byte ptr [ebp + selector], 0
    jne 2f
    mov al, [ebp + value]
    xor al, 1
2:  mov [ebp + 0x42], al
    call read_language
    jc fail
    xor eax, eax
    cmp byte ptr [ebp + selector], 1
    jne 3f
    mov al, [ebp + value]
    xor al, 1
3:  mov [ebp + 0x43], al
    call read_keyboard
    jc fail
    mov dword ptr [ebp + 0x42f6], 9
    mov dword ptr [ebp + 0x42fa], 0
    mov dword ptr [ebp + 0xf752], 0x01020304

    movzx ecx, byte ptr [ebp + value]
    shl ecx, 5
    cmp byte ptr [ebp + selector], 0
    je language
    cmp byte ptr [ebp + selector], 1
    je keyboard
    call startup_refresh
    jmp snapshot
language:
    lea esi, [ebp + ecx + 0x12d0]
    call accept_language
    jmp snapshot
keyboard:
    lea esi, [ebp + ecx + 0x1334]
    call accept_keyboard

snapshot:
    setc byte ptr [ebp + carry]
    xor ecx, ecx
    mov ax, 0x3c00
    lea edx, [ebp + output_name]
    int 0x21
    jc fail
    movzx ebx, ax
    lea edx, [ebp + carry]
    mov ecx, 2
    call write
    lea edx, [ebp + 0x42]
    mov ecx, 2
    call write
    lea edx, [ebp + 0x42f6]
    mov ecx, 8
    call write
    lea edx, [ebp + 0xf752]
    mov ecx, 4
    call write
    lea edx, [ebp + 0x110]
    mov ecx, 4
    call write
    lea edx, [ebp + 0x130]
    mov ecx, 4
    call write
    mov edx, [ebp + 0x10c]
    mov ecx, 41
    call write
    mov edx, [ebp + 0x12c]
    mov ecx, 41
    call write
    mov ax, 0x3e00
    int 0x21
    mov ax, 0x4c00
    int 0x21

probe_locale_abort:
    mov byte ptr [ebp + aborted], 1
    ret
write:
    mov ax, 0x4000
    int 0x21
    jc fail
    cmp ax, cx
    jne fail
    ret
fail:
    mov ax, 0x4c5b
    int 0x21

input_name: .asciz "PROBE.IN"
output_name: .asciz "PROBE.OUT"
selector: .byte 0
value: .byte 0
carry: .byte 0
aborted: .byte 0
.section .note.GNU-stack,"",@progbits
