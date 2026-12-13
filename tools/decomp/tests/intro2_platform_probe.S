.intel_syntax noprefix
.code32
.text
.global test_keyboard, inject_irq1, inject_irq0

test_keyboard:
    push ds
    pop es
    cld
    cli
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    push ebp
    call check_keyboard
    add esp,4
    sti
    mov ah,0x4c
    int 0x21

inject_irq1:
    mov eax,[esp+4]
    pushfd
    push cs
    call keyboard_irq
    ret

inject_irq0:
    /* The original decoder uses EBX before the parent IRQ restores registers. */
    push ebx
    mov eax,[esp+8]
    call timer_keyboard
    pop ebx
    ret

.section .note.GNU-stack,"",@progbits
