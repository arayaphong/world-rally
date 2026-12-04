# DOS COM fixture. INPUT.BIN is four little-endian words: offset, first, count, DF.
.text
.code16
.global dos_entry, fixture_start, fixture_input, fixture_return
dos_entry:
    movl $0x7ffc, %esp
    pushw %cs
    popw %ds
    movw $input_name, %dx
    movw $0x3d00, %ax
    int $0x21
    jc failure
    movw %ax, %bx
    movw $fixture_input, %dx
    movw $8, %cx
    movb $0x3f, %ah
    int $0x21
    jc failure
    cmpw $8, %ax
    jne failure
    movb $0x3e, %ah
    int $0x21
    jc failure
    movw $0x0013, %ax
    int $0x10

    # BIOS mode 13h need not reset all 256 DAC entries between COM programs.
    movw $0x3c8, %dx
    xorb %al, %al
    outb %al, %dx
    incw %dx
    movw $768, %cx
1:
    outb %al, %dx
    loop 1b

fixture_start:
    pushw %cs
    popw %ds
    movw %cs, palette_target+2
    movw %cs, %ax
    addw $0x1000, %ax
    movw %ax, %es
    xorw %di, %di
    xorw %cx, %cx
    cld
1:
    movw %di, %ax
    xorb %ah, %al
    xorb $0x5a, %al
    stosb
    loop 1b

    pushw fixture_input+4
    pushw fixture_input+2
    pushw %es
    pushw fixture_input
    testw $0x400, fixture_input+6
    jz 2f
    std
2:
    movl $0x13572468, %eax
    movl $0x24681357, %ebx
    movl $0x89ab7654, %ecx
    movl $0x765489ab, %edx
    movl $0x89abcdef, %esi
    movl $0x01234567, %edi
    movl $0x98765432, %ebp
    stc
    lcallw *palette_target

fixture_return:
    movl %eax, %cs:result
    movl %ebx, %cs:result+4
    movl %ecx, %cs:result+8
    movl %edx, %cs:result+12
    movl %esi, %cs:result+16
    movl %edi, %cs:result+20
    movl %ebp, %cs:result+24
    movl %esp, %cs:result+28
    movw %ds, %cs:result+32
    movw %es, %cs:result+34
    pushfw
    popw %cs:result+36
    addw $8, %sp
    cld
    pushw %cs
    popw %ds
    pushw %cs
    popw %es

    # Read back the programmed pixel mask and the entire VGA DAC palette.
    movw $0x3c6, %dx
    inb %dx, %al
    movb %al, result+38
    incw %dx
    xorb %al, %al
    outb %al, %dx
    movw $0x3c9, %dx
    movw $palette, %di
    movw $768, %cx
3:
    inb %dx, %al
    stosb
    loop 3b

    movw $output_name, %dx
    xorw %cx, %cx
    movb $0x3c, %ah
    int $0x21
    jc failure
    movw %ax, %bx
    movw $result, %dx
    movw $807, %cx
    movb $0x40, %ah
    int $0x21
    jc failure
    cmpw $807, %ax
    jne failure
    movb $0x3e, %ah
    int $0x21
    jc failure
    movw $0x4c00, %ax
    int $0x21

failure:
    movw $0x4c01, %ax
    int $0x21

input_name: .asciz "INPUT.BIN"
output_name: .asciz "RESULT.BIN"
palette_target: .word palette_impl, 0
fixture_input: .space 8
result: .space 39
palette: .space 768

# Both binaries have the same caller layout and absolute addresses.
.org 0x700
palette_impl:
    .incbin "palette.bin"
.org 0x900
