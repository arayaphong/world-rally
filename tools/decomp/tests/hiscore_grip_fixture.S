/* Synthetic code segment for the DOSBox GrIP loader tests. */
.intel_syntax noprefix
.code16
.text
.global dispatch
.long 0, 0, dispatch, 0, 0, 0

dispatch:
    cmp ax, 0x8490
    je success
    cmp ax, 0x8491
    je success
    cmp ax, 0x84a1
.ifdef REJECT_INIT
    je empty
.else
    je success
.endif
    cmp ax, 0x84a2
    je success
    cmp ax, 0x84a0
    je success
    cmp ax, 0x84b0
    je device_map
    cmp ax, 0x84b4
    je axis_range
    cmp ax, 0x84c1
    je buttons
    cmp ax, 0x84c0
    je axis
empty:
    xor eax, eax
    data32 retf
success:
    mov eax, 1
    data32 retf
device_map:
.ifdef NO_DEVICE
    jmp empty
.else
    mov eax, 0x12
    data32 retf
.endif
axis_range:
    cmp bx, 0x102
    jne empty
    mov eax, 100
    data32 retf
buttons:
    cmp bx, 0x101
    jne empty
    cmp cx, 7
    jne empty
    mov eax, 0xa5
    data32 retf
axis:
    cmp bx, 0x102
    jne empty
    mov eax, 50
    test ch, ch
    jz .done
    mov eax, 90
.done:
    data32 retf

.section .note.GNU-stack,"",@progbits
