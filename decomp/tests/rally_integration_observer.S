/* Observe RALLY's DOS EXEC inputs and child status without changing dispatch. */
.intel_syntax noprefix
.code16
.text
.global observe_exec, observe_return
.extern resume_exec, original_status

observe_exec:
    pushf
    pushad
    push ds
    push es
    cld
    push cs
    pop es
    mov si, dx
    mov di, offset path
    mov cx, 63
.path_byte:
    lodsb
    stosb
    test al, al
    jz .path_ready
    loop .path_byte
    mov byte ptr es:[di], 0
.path_ready:
    push cs
    pop ds
    mov byte ptr [kind], 0
    mov word ptr [status], 0xffff
    call write_event
    pop es
    pop ds
    popad
    popf
    mov ax, 0x4b00
    int 0x21
    jmp resume_exec

observe_return:
    call original_status
    pushf
    pushad
    push ds
    push es
    cld
    push cs
    pop ds
    /* The DOS status service also runs when no child was dispatched. */
    cmp byte ptr [path], 0
    je .restore
    mov [status], ax
    mov byte ptr [kind], 1
    call write_event
    mov byte ptr [path], 0
.restore:
    pop es
    pop ds
    popad
    popf
    ret

write_event:
    mov al, [0x4f1]
    mov [stage], al
    mov ax, 0x0040
    mov es, ax
    mov eax, dword ptr es:[0x006c]
    mov [bios_tick], eax
    mov ax, 0xa000
    mov ds, ax
    push cs
    pop es
    mov si, 0xfa00
    mov di, offset shared
    mov cx, 219
    rep movsb
    push cs
    pop ds

    mov dx, offset filename
    mov ax, 0x3d02
    int 0x21
    jnc .opened
    mov ax, 0x3c00
    xor cx, cx
    int 0x21
    jc .done
.opened:
    mov bx, ax
    xor cx, cx
    xor dx, dx
    mov ax, 0x4202
    int 0x21
    mov dx, offset kind
    mov cx, event_end - kind
    mov ax, 0x4000
    int 0x21
    mov ax, 0x3e00
    int 0x21
.done:
    ret

filename: .asciz "C:\\HANDOFF.BIN"
kind: .byte 0
stage: .byte 0
status: .word 0
bios_tick: .long 0
path: .space 64
shared: .space 219
event_end:

.section .note.GNU-stack,"",@progbits
