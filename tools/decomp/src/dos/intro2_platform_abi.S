.intel_syntax noprefix
.code32
.text

.global intro2_keyboard_irq, intro2_timer_keyboard

/* IRQ1 enters with an interrupt frame and exits through the original EOI.
   IRQ0 already read the keyboard port before the short branch here. */
intro2_keyboard_irq:
    pushad
    in al,0x60
    call update_keyboard
    jmp intro2_keyboard_ack

intro2_timer_keyboard:
    pushad
    call update_keyboard
    popad
    jmp intro2_timer_resume

update_keyboard:
    cld
    movzx edx,al
    call 1f
1:  pop eax
    sub eax,offset 1b
    push edx
    push eax
    call hiscore_key_event
    add esp,8
    ret

.section .note.GNU-stack,"",@progbits
