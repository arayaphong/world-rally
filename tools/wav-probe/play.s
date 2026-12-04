# DOS .COM playback witness for MIX.U8. Fixed SB Pro at 220h, DMA1, IRQ7.
.intel_syntax noprefix
.code16
.global _start
_start:
    mov ax, 0x3d00
    mov dx, offset filename
    int 0x21
    jc error
    mov [handle], ax
    in al, 0x21
    mov [pic_mask], al
    or al, 0x80
    out 0x21, al
    # Choose one of two 4096-byte buffers that does not cross a DMA page.
    xor eax, eax
    mov ax, ds
    shl eax, 4
    add eax, offset buffer
    mov word ptr [buf_offset], offset buffer
    cmp ax, 0xf000
    jbe aligned
    add eax, 4096
    add word ptr [buf_offset], 4096
aligned:
    mov [physical], eax
    mov dx, 0x226
    mov al, 1
    out dx, al
    .rept 8
    in al, dx
    .endr
    xor al, al
    out dx, al
    mov dx, 0x22e
ready:
    in al, dx
    test al, 0x80
    jz ready
    mov dx, 0x22a
    in al, dx
    cmp al, 0xaa
    jne failure
    mov al, 0xd1
    call dsp
    mov al, 0x40
    call dsp
    mov al, 165                   # 1 MHz / 91 = 10989 Hz
    call dsp
read_block:
    mov bx, [handle]
    mov dx, [buf_offset]
    mov cx, 4096
    mov ah, 0x3f
    int 0x21
    jc failure
    test ax, ax
    jz success
    dec ax
    mov bx, ax
    mov al, 5
    out 0x0a, al
    out 0x0c, al
    mov al, 0x49
    out 0x0b, al
    mov ax, [physical]
    out 2, al
    mov al, ah
    out 2, al
    mov al, [physical+2]
    out 0x83, al
    mov ax, bx
    out 3, al
    mov al, ah
    out 3, al
    in al, 8
    mov al, 1
    out 0x0a, al
    mov al, 0x14
    call dsp
    mov al, bl
    call dsp
    mov al, bh
    call dsp
wait_dma:
    in al, 8
    test al, 2
    jz wait_dma
    mov dx, 0x22e
    in al, dx
    jmp read_block
success:
    mov al, 0xd3
    call dsp
    xor bx, bx
    jmp restore
failure:
    mov bx, 1
restore:
    mov al, [pic_mask]
    out 0x21, al
    mov ax, bx
    mov ah, 0x4c
    int 0x21
error:
    mov ax, 0x4c01
    int 0x21
dsp:
    push ax
    mov dx, 0x22c
wait_dsp:
    in al, dx
    test al, 0x80
    jnz wait_dsp
    pop ax
    out dx, al
    ret
filename: .asciz "MIX.U8"
handle: .word 0
pic_mask: .byte 0
physical: .long 0
buf_offset: .word 0
buffer: .space 8192
