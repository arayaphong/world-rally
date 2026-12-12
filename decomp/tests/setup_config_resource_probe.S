.intel_syntax noprefix
.code32
.text
.global observe_resources
observe_resources:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    mov ax,0x3d00
    lea edx,[ebp+input_name]
    int 0x21
    jc fail
    movzx ebx,ax
    mov ax,0x3f00
    mov ecx,2
    lea edx,[ebp+selector]
    int 0x21
    jc fail
    cmp ax,2
    jne fail
    mov ax,0x3e00
    int 0x21
    movzx eax,byte ptr [ebp+selector]
    cmp byte ptr [ebp+selector+1],0
    jne keyboard
    call read_language
    setc byte ptr [ebp+carry]
    mov eax,[ebp+0x37d25]
    jmp output
keyboard:
    call read_keys
    setc byte ptr [ebp+carry]
    mov eax,[ebp+0x38621]
output:
    mov [ebp+length],eax
    xor ecx,ecx
    mov ax,0x3c00
    lea edx,[ebp+output_name]
    int 0x21
    jc fail
    movzx ebx,ax
    lea edx,[ebp+carry]
    mov ecx,5
    call write
    lea edx,[ebp+0x13a1]
    mov ecx,0x3ecb-0x13a1
    call write
    mov ax,0x3e00
    int 0x21
    mov ax,0x4c00
    int 0x21
write:
    mov ax,0x4000
    int 0x21
    jc fail
    cmp ax,cx
    jne fail
    ret
fail:
    mov ax,0x4c5b
    int 0x21

input_name: .asciz "PROBE.IN"
output_name: .asciz "PROBE.OUT"
selector: .byte 0,0
carry: .byte 0
length: .long 0
.section .note.GNU-stack,"",@progbits
