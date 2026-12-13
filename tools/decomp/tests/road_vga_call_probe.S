.code32
.text
.global road_vga_check_abi, observe_vga_carry
.extern vga_mode_is_expected

# Preserve EAX and retain the BIOS register outputs the original caller sees.
# The internal DOS caller consumes CF, while the C helper returns a predicate.
road_vga_check_abi:
    pushl %eax
    movb $0x0f, %ah
    int $0x10
    movzbl %al, %eax
    pushl %eax
    call vga_mode_is_expected
    addl $4, %esp
    cmpl $1, %eax
    popl %eax
    ret

observe_vga_carry:
    setc %al
    addb $0x60, %al
    movb $0x4c, %ah
    int $0x21
    hlt

.section .note.GNU-stack,"",@progbits
