# Real-mode MSCDEX monitor for an isolated DOSBox session.
.intel_syntax noprefix
.code16
.global _start
_start:
    mov ax, 0x352f
    int 0x21
    mov [old_vector], bx
    mov [old_vector+2], es
    mov ax, 0x3521
    int 0x21
    mov [old_dos], bx
    mov [old_dos+2], es
    mov ah, 0x34
    int 0x21
    mov [indos], bx
    mov [indos+2], es
    mov dx, offset path
    xor cx, cx
    mov ah, 0x3c
    int 0x21
    jc error
    mov bx, ax
    mov ah, 0x3e
    int 0x21
    mov dx, offset ioctl_monitor
    mov ax, 0x2521
    int 0x21
    mov dx, offset monitor
    mov ax, 0x252f
    int 0x21
    mov dx, offset resident_end
    add dx, 15
    shr dx, 4
    mov ax, 0x3100
    int 0x21
error:
    mov ax, 0x4c01
    int 0x21

ioctl_monitor:
    pushf
    cmp ax, 0x4402
    jne dos_chain
    cmp cx, 7
    jne dos_chain
    cmp byte ptr cs:[busy], 0
    jne dos_chain
    push bx
    mov bx, dx
    cmp byte ptr [bx], 0x0b
    pop bx
    jne dos_chain
    popf
    mov cs:[request], dx
    mov cs:[request+2], ds
    mov byte ptr cs:[busy], 1
    pushf
    call far ptr cs:[old_dos]
    # DOS IOCTL returns CF through the caller's interrupt frame.
    push bp
    mov bp, sp
    jc ioctl_failed
    and word ptr [bp+6], 0xfffe
    jmp ioctl_result
ioctl_failed:
    or word ptr [bp+6], 1
ioctl_result:
    pop bp
    pushf
    pushad
    push ds
    push es
    cld
    push cs
    pop ds
    mov [status], ax
    les bx, [request]
    mov byte ptr [cmd], 3
    mov byte ptr [mode], 11
    movzx eax, byte ptr es:[bx+1]
    mov [arg1], eax
    mov eax, es:[bx+2]
    mov [arg2], eax
    jmp save
dos_chain:
    popf
    jmp far ptr cs:[old_dos]

monitor:
    pushf
    cmp ax, 0x1510
    jne chain
    cmp byte ptr cs:[busy], 0
    jne chain
    popf
    # Keep the request pointer even if the real handler changes ES:BX.
    mov cs:[request], bx
    mov cs:[request+2], es
    mov byte ptr cs:[busy], 1
    pushf
    call far ptr cs:[old_vector]
    pushf
    pushad
    push ds
    push es
    cld
    push cs
    pop ds
    les bx, [request]
    mov al, es:[bx+2]
    mov [cmd], al
    mov ax, es:[bx+3]
    mov [status], ax
    mov byte ptr [mode], 0
    mov dword ptr [arg1], 0
    mov dword ptr [arg2], 0
    cmp byte ptr [cmd], 0x84
    je play
    cmp byte ptr [cmd], 0x85
    je save
    cmp byte ptr [cmd], 0x88
    je save
    jmp done
play:
    mov al, es:[bx+13]
    mov [mode], al
    mov eax, es:[bx+14]
    mov [arg1], eax
    mov eax, es:[bx+18]
    mov [arg2], eax
save:
    les bx, [indos]
    cmp byte ptr es:[bx], 0
    jne done
    mov ah, 0x62
    int 0x21
    dec bx
    mov es, bx
    mov eax, es:[8]
    mov [owner], eax
    mov eax, es:[12]
    mov [owner+4], eax
    mov dx, offset path
    mov ax, 0x3d01
    int 0x21
    jc done
    mov bx, ax
    mov ax, 0x4202
    xor cx, cx
    xor dx, dx
    int 0x21
    jc close
    mov dx, offset record
    mov cx, end_record-record
    mov ah, 0x40
    int 0x21
close:
    mov ah, 0x3e
    int 0x21
done:
    mov byte ptr [busy], 0
    pop es
    pop ds
    popad
    popf
    iret
chain:
    popf
    jmp far ptr cs:[old_vector]
old_vector: .long 0
old_dos: .long 0
indos: .long 0
request: .long 0
busy: .byte 0
path: .asciz "C:\\CDTRACE.LOG"
record:
owner: .space 8
cmd: .byte 0
mode: .byte 0
status: .word 0
arg1: .long 0
arg2: .long 0
end_record:
resident_end:
