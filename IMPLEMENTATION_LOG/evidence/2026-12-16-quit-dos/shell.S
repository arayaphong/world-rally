/* DOS .COM observer. First argument names the sample. Only B selects a starting mode. */
.intel_syntax noprefix
.code16
.text
.global entry
entry:
    mov sp,0x3ff0
    mov bx,0x400
    mov ah,0x4a
    int 0x21
    jc error
    mov al,[0x82]
    mov [path+3],al
    cmp al,'B'
    jne capture
.if MODE
    mov ax,MODE
    int 0x10
.endif
capture:
    cld
    mov ah,0x0f
    int 0x10
    mov [mode],ax
    mov [page],bh
    mov ah,3
    int 0x10
    mov [cursor],dx
    mov [shape],cx
    mov ah,0x19
    int 0x21
    mov [drive],al
    mov si,offset cwd
    xor dl,dl
    mov ah,0x47
    int 0x21
    jc error
    mov bx,0xffff
    mov ah,0x48
    int 0x21
    jnc error
    mov [largest],bx
    mov ax,0x40
    mov es,ax
    mov eax,es:[0x6c]
    mov [tick],eax
    mov al,es:[0x84]
    inc al
    mov [rows],al
    mov al,es:[0x85]
    mov [height],al
    mov ax,es:[0x1a]
    mov [head],ax
    mov ax,es:[0x1c]
    mov [tail],ax
    mov ax,es:[0x17]
    mov [shift],ax
    push ds
    pop es
    mov di,offset vectors
    xor ax,ax
    mov ds,ax
    .irp n,8,9,0x10,0x16,0x1c,0x21,0x2f,0x33
        mov eax,[4*\n]
        stosd
    .endr
    push cs
    pop ds
    mov ax,0x1130
    mov bh,6
    int 0x10
    mov si,bp
    push es
    pop ds
    push cs
    pop es
    mov di,offset font
    mov cx,2048
    rep movsw
    mov ax,0xb800
    mov ds,ax
    xor si,si
    mov di,offset screen
    mov cx,2000
    rep movsw
    push cs
    pop ds
    mov dx,offset path
    xor cx,cx
    mov ah,0x3c
    int 0x21
    jc error
    mov bx,ax
    mov dx,offset mode
    mov cx,finish-mode
    mov ah,0x40
    int 0x21
    jc error
    cmp ax,finish-mode
    jne error
    mov ah,0x3e
    int 0x21
    mov ax,0x4c00
    int 0x21
error:
    mov ax,0x4cfe
    int 0x21
path: .asciz "C:\\B.DOS"
mode: .byte 0
cols: .byte 0
page: .byte 0
drive: .byte 0
rows: .byte 0
height: .byte 0
cursor: .word 0
shape: .word 0
largest: .word 0
head: .word 0
tail: .word 0
shift: .word 0
tick: .long 0
cwd: .space 66
vectors: .space 32
font: .space 4096
screen: .space 4000
finish:
