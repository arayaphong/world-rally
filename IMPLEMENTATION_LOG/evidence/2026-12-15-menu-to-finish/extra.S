/* Additional real-mode observations. The dispatcher still chooses each child. */
.global read_result
.extern readback
read_result:
    call readback
    pushf
    pushad
    mov dx,offset road_out
    cmp byte ptr [0x4f1],0
    je 1f
    mov dx,offset hisort_out
1:  mov si,0x610
    mov di,219
    call write
    popad
    popf
    ret

capture_boink:
    cmp byte ptr [stage],0
    jne 2f
    mov ax,0xa000
    mov es,ax
    xor si,si
    mov di,64000
    mov dx,offset boink_name
    xor cx,cx
    mov ax,0x3c00
    int 0x21
    jc fail
    mov bx,ax
    push ds
    push es
    pop ds
    xor dx,dx
    mov cx,64000
    mov ah,0x40
    int 0x21
    pop ds
    jc fail
    cmp ax,cx
    jne fail
    push ds
    pop es
    mov di,offset palette
    mov dx,0x3c7
    xor al,al
    out dx,al
    mov dx,0x3c9
    mov cx,768
    rep insb
    mov dx,offset palette
    mov cx,768
    mov ah,0x40
    int 0x21
    jc fail
    cmp ax,cx
    jne fail
    mov ah,0x3e
    int 0x21
2:  ret

fail:
    mov ax,0x4cfc
    int 0x21
write:
    xor cx,cx
    mov ax,0x3c00
    int 0x21
    jc fail
    mov bx,ax
    mov cx,di
    mov dx,si
    mov ah,0x40
    int 0x21
    jc fail
    cmp ax,cx
    jne fail
    mov ah,0x3e
    int 0x21
    ret
road_out: .asciz "C:\\RALLY.OUT"
hisort_out: .asciz "C:\\AFTER.OUT"
boink_name: .asciz "C:\\BOINK.VGA"
palette: .space 768
