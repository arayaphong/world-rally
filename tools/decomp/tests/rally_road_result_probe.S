/* Observe the original RALLY readback after ROAD returns, then resume it. */
.intel_syntax noprefix
.code16
.section .text
.global observe_road_result
.extern rally_readback

observe_road_result:
    call rally_readback
    pushf
    pushad
    push ds
    push es
    push cs
    pop ds
    mov dx, offset rally_copy
    mov si, 0x0610
    mov di, ds
    call save_state
    mov dx, offset road_copy
    mov si, 0xfa00
    mov di, 0xa000
    call save_state
    pop es
    pop ds
    popad
    popf
    ret

save_state:
    mov ax, 0x3c00
    xor cx, cx
    int 0x21
    jc .done
    mov bx, ax
    push ds
    mov ds, di
    mov dx, si
    mov cx, 219
    mov ax, 0x4000
    int 0x21
    pop ds
    mov ax, 0x3e00
    int 0x21
.done:
    ret

rally_copy: .asciz "C:\\RALLY.OUT"
road_copy: .asciz "C:\\ROAD.OUT"

.section .note.GNU-stack,"",@progbits
