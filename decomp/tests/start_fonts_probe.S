/* Direct DOS startup in text mode. Observe the contiguous bank after all reads. */
.intel_syntax noprefix
.code32
.text
.global measure_fonts
measure_fonts:
.ifdef C_FONTS
    push dword ptr [esp + 4]
.endif
    call original_fonts
.ifdef C_FONTS
    add esp, 4
.endif
    pushfd
    pushad
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    lea edx, [ebp + name]
    xor ecx, ecx
    mov eax, 0x3c00
    int 0x21
    jc .end
    movzx ebx, ax
    lea edx, [ebp + 0x14d04]
    mov ecx, 0x21354 - 0x14d04
    mov eax, 0x4000
    int 0x21
    mov eax, 0x3e00
    int 0x21
.end:
    popad
    popfd
    ret
name: .asciz "C:\\FONT.BIN"
.section .note.GNU-stack,"",@progbits
