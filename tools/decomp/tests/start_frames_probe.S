/* Drive both real START frame handlers with the same timer and key bytes.
   The next child is ROLLING (idle timeout), via the actual shared VGA block. */
.intel_syntax noprefix
.code32
.text
.global observe_frame
observe_frame:
    pushfd
    pushad
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    inc dword ptr [ebp + number]
    mov edi, [ebp + number]
    cmp edi, 128
    ja failed
    cmp edi, 1
    jne timed
    mov ax, 0x3c00
    xor cx, cx
    lea edx, [ebp + filename]
    int 0x21
    jc failed
    movzx ebx, ax
    mov [ebp + handle], ebx
    mov dword ptr [ebp + 0x23e1c], 1
timed:
    mov eax, edi
    and eax, 3
    movzx ecx, byte ptr [ebp + intervals + eax]
    mov [ebp+0x148dc], ecx
    mov byte ptr [ebp+0xd12], 0
    /* Reach each selected row, then wrap back to START. */
    cmp edi, 12
    jb dispatch
    cmp edi, 27
    ja force_idle
    test edi, 3
    jnz dispatch
    mov byte ptr [ebp+0xd12], 1
    jmp dispatch
force_idle:
    cmp edi, 32
    jne dispatch
    mov dword ptr [ebp+0x67b], 1
dispatch:
    push ebp
    call run_frame
    pop ebp
    mov eax, [ebp+0x69b]
    mov [ebp+selected], eax
    mov eax, [ebp+0x23e1c]
    mov [ebp+effect], eax
    mov al, [ebp+0x23e31]
    mov [ebp+shade], al
    mov al, [ebp+0x2320a]
    mov [ebp+done], al
    mov dx, 0x3c7
    xor al, al
    out dx, al
    mov dx, 0x3c9
    lea edi, [ebp+dac]
    mov ecx, 768
    rep insb
    mov ebx, [ebp+handle]
    lea edx, [ebp+number]
    mov ecx, 16+768
    call write
    mov edx, 0xa0000
    sub edx, [ebp+0x85d]
    mov ecx, 64000
    call write
    mov edx, [ebp+0xd44]
    mov ecx, 64000
    call write
    cmp byte ptr [ebp+done], 1
    jne finish
    mov ax, 0x3e00
    int 0x21
    jc failed
finish:
    popad
    popfd
    ret
write:
    mov ax, 0x4000
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    ret
failed:
    mov ax, 0x4c5b
    int 0x21
intervals: .byte 1,2,3,1
filename: .asciz "C:\\FRAMES.BIN"
handle: .long 0
number: .long 0
selected: .long 0
effect: .long 0
shade: .byte 0
done: .byte 0
.short 0
dac: .space 768
.section .note.GNU-stack,"",@progbits
