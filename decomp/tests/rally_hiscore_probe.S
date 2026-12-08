.intel_syntax noprefix
.code16
.text
.global observe_hiscore_status
.extern rally_status

observe_hiscore_status:
    call rally_status
    pushf
    pushad
    push ds
    push cs
    pop ds
    mov [status_word], ax
    mov al, [0x4f1]
    mov [next_stage], al
    mov dx, offset status_path
    mov ax, 0x3d02
    int 0x21
    jnc .opened
    mov ax, 0x3c00
    xor cx, cx
    int 0x21
    jc .done
.opened:
    mov bx, ax
    xor cx, cx
    xor dx, dx
    mov ax, 0x4202
    int 0x21
    mov dx, offset status_word
    mov cx, 3
    mov ax, 0x4000
    int 0x21
    mov ax, 0x3e00
    int 0x21
.done:
.ifdef EXIT_AFTER_HISCORE
    cmp byte ptr [next_stage], 1
    jne .resume
    /* Retain Mode 13h after the child has stopped sound so the native AVI
       records the silent tail and closes without a video mode change. */
    mov cx, 100
    mov dx, 0x3da
.retrace_end:
    in al, dx
    test al, 8
    jnz .retrace_end
.retrace_start:
    in al, dx
    test al, 8
    jz .retrace_start
    loop .retrace_end
    mov ax, [status_word]
    mov ah, 0x4c
    int 0x21
.resume:
.endif
    pop ds
    popad
    popf
    ret

status_path: .asciz "C:\\CHILD.OUT"
status_word: .word 0
next_stage: .byte 0

.section .note.GNU-stack,"",@progbits
