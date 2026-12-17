.intel_syntax noprefix
.code16
.text
.global begin, observe, follow
.extern readback, child_status
begin:
    pushad
    mov dx, offset input_name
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
.ifdef GOV_ONLY
    mov byte ptr [0x8fb],0
    mov byte ptr [0x4f1],6
.else
    mov byte ptr [0x4f1],0
.endif
    popad
    ret
fail:
    mov ax,0x4cfc
    int 0x21

observe:
    call readback
    pushf
    pushad
    mov dx,offset road
    cmp byte ptr [0x4f1],0
    je save
    mov dx,offset hisort
save:
    mov si,0x610
    mov di,219
    call write
    popad
    popf
    ret
follow:
    call child_status
    pushf
    pushad
    mov bx,[index]
    mov [events+bx],ax
    mov al,[0x4f1]
    mov [events+bx+2],al
    add bx,3
    mov [index],bx
    mov di,bx
    mov dx,offset log
    mov si,offset events
    call write
.ifdef GOV_ONLY
    cmp word ptr [index],3
.else
    cmp word ptr [index],9
.endif
    jae stop
    popad
    popf
    ret
stop:
    mov ax,0x4c00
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
input_name: .asciz "C:\\STATE.BIN"
road: .asciz "C:\\RALLY.OUT"
hisort: .asciz "C:\\AFTER.OUT"
log: .asciz "C:\\STAGES.OUT"
index: .word 0
events: .space 9
