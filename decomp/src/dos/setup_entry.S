.code32
.section .text.entry, "ax"
.global setup_entry
setup_entry:
    jmp setup_start

.section .text.startup, "ax"
setup_start:
    cld
    # PMODE/W relocates this absolute pointer to the application's load address.
    movl $setup_main, %eax
    call *%eax
    movb $0x4c, %ah
    int $0x21
    hlt

.section .note.GNU-stack,"",@progbits
