# DOS COM fixture. INPUT.BIN contains kind, target, source, count, value and flags.
.text
.code16
.global dos_entry, fixture_start, fixture_input, fixture_return, fixture_result
dos_entry:
    pushw %cs
    popw %ds
    movw $input_name, %dx
    movw $0x3d00, %ax
    int $0x21
    jc failure
    movw %ax, %bx
    movw $fixture_input, %dx
    movw $12, %cx
    movb $0x3f, %ah
    int $0x21
    jc failure
    cmpw $12, %ax
    jne failure
    movb $0x3e, %ah
    int $0x21
    jc failure

fixture_start:
    movl $0xabcd7ffc, %esp
    cld
    pushw %cs
    popw %ds

    movw %cs, %ax
    addw $0x1000, %ax
    movw %ax, %es
    movw %ax, dst_segment
    movb $0x5a, %bl
    callw seed_memory
    movw dst_segment, %ax
    addw $0x1000, %ax
    movw %ax, %es
    movb $0xa5, %bl
    callw seed_memory
    movw %es, source_segment

    movw %cs, fill_target+2
    movw %cs, copy_target+2
    movw %cs, %ax
    addw $0x0200, %ax
    movw %ax, %fs
    addw $0x0100, %ax
    movw %ax, %es
    movl $0x13570000, %eax
    movw fixture_input+2, %ax
    movl $0x24680000, %ebx
    movl $0x89ab0000, %ecx
    movl $0x76540000, %edx
    movw dst_segment, %dx
    movl $0x89abcdef, %esi
    movl $0x01234567, %edi
    movl $0x98765432, %ebp

    cmpw $0, fixture_input
    jne 1f
    movw fixture_input+8, %bx
    movw fixture_input+6, %cx
    pushw fixture_input+10
    popfw
    lcallw *fill_target
    jmp fixture_return

1:
    movw fixture_input+4, %bx
    movw source_segment, %cx
    cmpw $2, fixture_input
    jne 2f
    movw %dx, %cx
2:
    pushw fixture_input+6
    pushw fixture_input+10
    popfw
    lcallw *copy_target

fixture_return:
    movl %eax, %cs:fixture_result
    movl %ebx, %cs:fixture_result+4
    movl %ecx, %cs:fixture_result+8
    movl %edx, %cs:fixture_result+12
    movl %esi, %cs:fixture_result+16
    movl %edi, %cs:fixture_result+20
    movl %ebp, %cs:fixture_result+24
    movl %esp, %cs:fixture_result+28
    movw %cs, %cs:fixture_result+32
    movw %ds, %cs:fixture_result+34
    movw %es, %cs:fixture_result+36
    movw %fs, %cs:fixture_result+38
    pushfw
    popw %cs:fixture_result+40
    movzwl %sp, %esp
    sti
    cld
    pushw %cs
    popw %ds
    movw $output_name, %dx
    movw $0x3c00, %ax
    xorw %cx, %cx
    int $0x21
    jc failure
    movw %ax, %bx
    movw $fixture_result, %dx
    movw $42, %cx
    callw write
    movw %cs:dst_segment, %ax
    callw write_segment
    movw %cs:source_segment, %ax
    callw write_segment
    movw $0x3e00, %ax
    int $0x21
    jc failure
    movw $0x4c00, %ax
    int $0x21

failure:
    movw $0x4c01, %ax
    int $0x21

seed_memory:
    xorw %di, %di
    xorw %cx, %cx
1:
    movw %di, %ax
    xorb %ah, %al
    xorb %bl, %al
    stosb
    loop 1b
    retw

write_segment:
    movw %ax, %ds
    xorw %dx, %dx
    movw $0x8000, %cx
    callw write
    movw $0x8000, %dx
    movw $0x8000, %cx
    # Fall through to write the second half of the segment.
write:
    pushw %cx
    movw $0x4000, %ax
    int $0x21
    popw %cx
    jc failure
    cmpw %cx, %ax
    jne failure
    retw

input_name: .asciz "INPUT.BIN"
output_name: .asciz "RESULT.BIN"
fill_target: .word fill_impl + fill_entry_offset, 0
copy_target: .word copy_impl + copy_entry_offset, 0
dst_segment: .word 0
source_segment: .word 0
fixture_input: .space 12
fixture_result: .space 42

.org 0x700
fill_impl:
    .incbin "fill.bin"
.org 0x900
copy_impl:
    .incbin "copy.bin"
.org 0xb00
