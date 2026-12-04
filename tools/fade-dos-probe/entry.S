.text
.code16
.global fade_probe_entry
fade_probe_entry:
    pushw %bp
    movw  %sp, %bp
    pushw %ds
    pushal

    # The original far caller supplies [offset, segment, first, count].
    # regparm(3) receives the offset plus DF in EAX, first in EDX, and count in ECX.
    movzwl %sp, %esp
    movzwl 6(%bp), %eax
    movw   8(%bp), %ds
    movzwl 10(%bp), %edx
    movzwl 12(%bp), %ecx
    pushfw
    popw   %si
    testw  $0x400, %si
    jz     1f
    orl    $0x10000, %eax
1:
    cld
    calll fade_write_palette
    testw $0x400, %si
    jz    2f
    std
2:
    # The pushal frame preserves upper halves and the 16-bit caller's other registers.
    movb  %al, -6(%bp)
    movw  $0x3c8, -14(%bp)
    movw  10(%bp), %ax
    addw  12(%bp), %ax
    movw  %ax, -18(%bp)
    movw  $1, -10(%bp)
    movl  -22(%bp), %esp
    subw  $32, %sp
    popal
    popw  %ds
    shrb  $2, %al
    decw  %cx
    leavew
    lretw

.section .note.GNU-stack,"",@progbits
