.intel_syntax noprefix
.code16
.text
.global sample
sample:
    add sp,8
    inc word ptr [bp-10]
    pushf
    pusha
    push ds
    push es
    cld
    push cs
    pop ds
    push cs
    pop es
    mov ax,cs
    add ax,0x80
    mov [resume+3],ax
    inc word ptr [count]
    mov ax,[bp-10]
    mov [step],ax
    in al,0x60
    mov [scan],al
    mov ah,0
    int 0x1a
    mov [ticks],dx
    mov dx,0x3c7
    xor al,al
    out dx,al
    mov dx,0x3c9
    mov di,offset palette
    mov cx,768
    rep insb
    cmp word ptr [count],1
    jne log
    mov dx,offset filename
    call open
    mov [stream],ax
log:
    mov bx,[stream]
    mov dx,offset count
    mov cx,776
    call write
    mov ax,[count]
    cmp ax,101
    je photo
    cmp ax,301
    je photo
    cmp ax,1
    je photo
    xor dx,dx
    mov cx,50
    div cx
    test dx,dx
    jnz done
photo:
    mov ax,[count]
    mov di,offset name+6
    mov cx,3
    mov si,10
digit:
    xor dx,dx
    div si
    add dl,48
    mov [di],dl
    dec di
    loop digit
    mov dx,offset name
    call open
    mov bx,ax
    push ds
    mov ax,0xa000
    mov ds,ax
    xor dx,dx
    mov cx,32000
    call write
    mov dx,32000
    mov cx,32000
    call write
    pop ds
    mov dx,offset palette
    mov cx,768
    call write
    mov ah,0x3e
    int 0x21
done:
    pop es
    pop ds
    popa
    popf
resume:
    .byte 0xea
    .word 0x246,0
open:
    mov ah,0x3c
    xor cx,cx
    int 0x21
    ret
write:
    mov ah,0x40
    int 0x21
    ret
filename: .asciz "C:\\FADE.OUT"
name: .asciz "C:\\F000.VGA"
stream: .word 0
count: .word 0
step: .word 0
scan: .word 0
ticks: .word 0
palette: .space 768
