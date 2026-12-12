.intel_syntax noprefix
.code32
.text
.global test_transfer, transfer_in, transfer_out
test_transfer:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    push ebp
    call check_transfer
    add esp,4
    mov ah,0x4c
    int 0x21

transfer_in:
    jmp copy_from_vga
transfer_out:
    jmp copy_to_vga
.section .note.GNU-stack,"",@progbits
