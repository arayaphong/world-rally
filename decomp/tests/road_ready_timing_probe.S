.intel_syntax noprefix
.code32
.text
.global observe_ready_timing
.extern present

.equ FIRST_FRAME, 2
.equ END_FRAME, 314
.equ FRAME, 0x6473c
.equ RECORD_BYTES, 32
.equ CAPTURE_BYTES, (END_FRAME - FIRST_FRAME) * RECORD_BYTES

.macro emit offset
    mov eax, [ebx + \offset]
    stosd
.endm

/* Observe the assembled frame before it is presented. Defer DOS I/O until
   all samples are in memory so the probe does not delay individual frames. */
observe_ready_timing:
    pushfd
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
    mov ecx, [ebx + FRAME]
    cmp ecx, END_FRAME
    jae .dump
    lea edi, [ebx + samples]
    sub ecx, FIRST_FRAME
    shl ecx, 5
    add edi, ecx
    cld
    emit 0x14200
    emit 0x593de
    emit 0x43922
    emit 0x45bb3
    emit 0x45bbd
    emit 0x4f6bc
    emit 0x4f804
    emit 0x491dc
    popad
    popfd
    jmp present

.dump:
    lea edx, [ebx + filename]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .failure
    lea edx, [ebx + samples]
    mov ebx, eax
    mov ecx, CAPTURE_BYTES
    mov ax, 0x4000
    int 0x21
    jc .failure
    cmp eax, CAPTURE_BYTES
    jne .failure
    mov ax, 0x3e00
    int 0x21
    jc .failure
    mov ax, 0x4c00
    int 0x21
.failure:
    mov ax, 0x4c01
    int 0x21

filename: .asciz "C:\\CLOCK.OUT"
.balign 4
samples: .zero CAPTURE_BYTES

.section .note.GNU-stack,"",@progbits
