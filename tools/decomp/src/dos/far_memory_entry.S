.text
.code16

.macro enter_far
    pushw %bp
    movw %sp, %bp
    pushfw
    pushal
    pushw %es
    pushw %fs
    movzwl %sp, %esp
    movw %dx, %es

    # Convert the caller's DF into a byte displacement. GCC requires DF clear.
    movzwl -2(%bp), %esi
    andl $0x400, %esi
    shrl $8, %esi
    movl $2, %edi
    subl %esi, %edi
    pushl %edi
    cld
.endm

.macro return_far count, pop_bytes
    # REP leaves CX zero, and ADC CX,CX produced zero or one by count parity.
    andw $0xf72a, -2(%bp)
    testw $1, \count(%bp)
    jnz 1f
    orw $0x44, -2(%bp)
1:
    movl -22(%bp), %esp
    leaw -38(%bp), %sp
    popw %fs
    popw %es
    popal
    popfw
    movw $0, %cx
    popw %bp
    lretw $\pop_bytes
.endm

.global dos_far_fill_entry
dos_far_fill_entry:
    enter_far
    movzwl %ax, %eax
    movzbl %bl, %edx
    movzwl %cx, %ecx
    calll dos_far_fill
    return_far -10, 0

.global dos_far_copy_entry
dos_far_copy_entry:
    enter_far
    movw %cx, %fs
    movzwl %ax, %eax
    movzwl %bx, %edx
    movzwl 6(%bp), %ecx
    calll dos_far_copy
    return_far 6, 2

.section .note.GNU-stack,"",@progbits
