/* Start the post-race handler with the exact GOV input from a DOSBox race. */
.global begin, observe
.extern readback
begin:
    pushad
    mov dx,offset seed
    mov ax,0x3d00
    int 0x21
    jc fail
    mov bx,ax
    mov dx,0x610
    mov cx,219
    mov ah,0x3f
    int 0x21
    jc fail
    cmp ax,cx
    jne fail
    mov ah,0x3e
    int 0x21
    mov byte ptr [0x8fb],0
    mov byte ptr [0x4f1],6
    popad
    ret
observe:
    call readback
    pushf
    pushad
    mov dx,offset block
    mov si,0x610
    mov di,219
    call write
    popad
    popf
    ret
seed: .asciz "C:\\STATE.BIN"
block: .asciz "C:\\RALLY.OUT"
