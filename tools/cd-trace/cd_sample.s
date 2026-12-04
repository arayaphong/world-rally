# Play a short HSG/LBA interval on D: so the SDL capture is an independent
# reference from DOSBox's CD decoder. START_LBA is supplied by the build.
.intel_syntax noprefix
.code16
.global _start
_start:
    mov ax, 0x1510
    mov cx, 3
    mov bx, offset packet
    int 0x2f
    test word ptr [packet+3], 0x8000
    jnz fail
    xor ah, ah
    int 0x1a
    mov si, dx
waiting:
    xor ah, ah
    int 0x1a
    sub dx, si
    cmp dx, 60
    jb waiting
    mov ax, 0x4c00
    int 0x21
fail:
    mov ax, 0x4c01
    int 0x21
packet:
    .byte 22, 0, 0x84
    .space 10
    .byte 0
    .long START_LBA, 225
