.text
.code16
.global vga_retrace_entry
vga_retrace_entry:
    pushw %bp
    movw %sp, %bp
    pushw %es
    pushal
    movzwl %sp, %esp

    # Read the active CRT base from the BIOS data area at 0040:0063.
    movw $0x40, %ax
    movw %ax, %es
    movzwl %es:0x63, %eax
    calll vga_wait_retrace

    # The last status test set ZF and PF and cleared CF, OF, and SF.
    movl -22(%bp), %esp
    leaw -34(%bp), %sp
    testb $0, %al
    popal
    popw %es
    leavew
    lretw

.section .note.GNU-stack,"",@progbits
