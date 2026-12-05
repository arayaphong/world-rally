.code16
.section .text.entry,"ax"
.global slideshow_entry
slideshow_entry:
    jmp start

.text
start:
    cld
    sti
    movzwl %sp, %esp
    pushw %cs
    popw %ds
    pushw %cs
    popw %es
    calll slideshow_main
    movb $0x4c, %ah
    int $0x21
    hlt

.global slideshow_vga_fill, slideshow_vga_copy
slideshow_vga_fill:
    pushl %edi
    pushw %es
    movw $0xa000, %ax
    movw %ax, %es
    movb 10(%esp), %al
    xorw %di, %di
    movw $64000, %cx
    rep stosb
    popw %es
    popl %edi
    retl

slideshow_vga_copy:
    pushl %edi
    pushl %esi
    pushw %es
    movw $0xa000, %ax
    movw %ax, %es
    movw 14(%esp), %di
    movw 18(%esp), %si
    movw 22(%esp), %cx
    rep movsb
    popw %es
    popl %esi
    popl %edi
    retl

.section .note.GNU-stack,"",@progbits
