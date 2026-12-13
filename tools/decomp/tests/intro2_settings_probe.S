.intel_syntax noprefix
.code32
.text

.macro dump offset, size
    lea edx,[ebp+\offset]
    mov ecx,\size
    call write_record
.endm

.global observe_settings
observe_settings:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    mov byte ptr [ebp+0x23575],0
    call read_settings
    setc byte ptr [ebp+carry]
    xor edx,edx
    lea esi,[ebp+directory]
    mov ax,0x4700
    int 0x21
    jc failed

    xor ecx,ecx
    lea edx,[ebp+output]
    mov ax,0x3c00
    int 0x21
    jc failed
    movzx ebx,ax
    dump carry,65
    dump 0x23575,68
    dump 0x43983,0x22
    dump 0x226fa,1
    dump 0x4412e,1
    dump 0x44178,1
    dump 0x441c2,1
    dump 0x4420c,1
    dump 0x21665,17
    dump 0x2169b,12
    dump 0x22010,4
    dump 0x22040,12
    dump 0x42,6
    dump 0x27,15
    dump 0x14824,4
    mov ax,0x3e00
    int 0x21
    jc failed
    mov ax,0x4c00
    int 0x21

write_record:
    mov ax,0x4000
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    ret

failed:
    mov ax,0x4c53
    int 0x21

output: .asciz "C:\\CONFIG.OUT"
carry: .byte 0
directory: .space 64
.section .note.GNU-stack,"",@progbits
