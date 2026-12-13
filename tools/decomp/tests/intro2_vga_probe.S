.intel_syntax noprefix
.code32
.text
.global test_intro2_vga, emit, call_rgb8, call_rgb6

test_intro2_vga:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    mov ax,0x13
    int 0x10
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp+filename]
    int 0x21
    jc failed
    mov [ebp+handle],ax
    push ebp
    call check_vga
    add esp,4
    push eax
    movzx ebx,word ptr [ebp+handle]
    mov ax,0x3e00
    int 0x21
    pop eax
    mov ah,0x4c
    int 0x21

.macro dac name, target
\name:
    push esi
    push edi
    mov eax,[esp+12]
    mov ecx,[esp+16]
    mov esi,[esp+20]
    mov edi,[esp+24]
    call \target
    mov [edi],eax
    mov [edi+4],ecx
    sub esi,[esp+20]
    mov [edi+8],esi
    pop edi
    pop esi
    ret
.endm
dac call_rgb8, rgb8
dac call_rgb6, rgb6

emit:
    pushad
    mov ebp,[esp+36]
    mov edx,[esp+40]
    mov ecx,[esp+44]
    movzx ebx,word ptr [ebp+handle]
    mov ax,0x4000
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    popad
    ret

failed:
    mov ax,0x4c5b
    int 0x21

filename: .asciz "VGA.OUT"
handle: .word 0
.section .note.GNU-stack,"",@progbits
