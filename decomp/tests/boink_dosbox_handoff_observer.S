/* Test-only overlay at the original RALLY DOS EXEC call site. */
.intel_syntax noprefix
.code16
.section .text
.global observe_exec
.extern resume_exec
observe_exec:
    pushf
    pushad
    push ds
    push es
    mov si, dx
    mov di, si
    mov cx, 128
    cld
scan_path:
    lodsb
    test al, al
    jz inspect_name
    cmp al, '\\'
    jne next_char
    mov di, si
next_char:
    loop scan_path
    jmp restore

inspect_name:
    sub si, di
    cmp si, 10                     /* BOINK.EXE plus NUL */
    jne try_road
    mov eax, [di]
    or eax, 0x20202020
    cmp eax, 0x6e696f62             /* boin */
    jne restore
    mov ax, [di + 4]
    or ax, 0x0020
    cmp ax, 0x2e6b                 /* k. */
    jne restore
    add di, 6
    lea si, [boink_state_name]
    jmp inspect_extension

try_road:
    cmp si, 9                      /* ROAD.EXE plus NUL */
    jne restore
    mov eax, [di]
    or eax, 0x20202020
    cmp eax, 0x64616f72             /* road */
    jne restore
    cmp byte ptr [di + 4], '.'
    jne restore
    add di, 5
    lea si, [road_state_name]

inspect_extension:
    mov eax, [di]
    or eax, 0x00202020
    cmp eax, 0x00657865             /* exe */
    jne restore
    push cs
    pop ds
    mov dx, si
    mov ax, 0x3c00
    xor cx, cx
    int 0x21
    jc restore
    mov bx, ax
    mov ax, 0xa000
    mov ds, ax
    mov ax, 0x4000
    mov dx, 0xfa00
    mov cx, 219
    int 0x21
    push cs
    pop ds
    mov ax, 0x3e00
    int 0x21
    cmp si, offset road_state_name
    jne restore

    /* At this EXEC boundary, the visible VGA plane is BOINK's last frame. */
    mov ax, 0x0040
    mov es, ax
    cmp byte ptr es:[0x0049], 0x13
    jne restore
    lea dx, [boink_frame_name]
    mov ax, 0x3c00
    xor cx, cx
    int 0x21
    jc restore
    mov bx, ax
    mov dx, 0x3c7
    xor al, al
    out dx, al
    mov dx, 0x3c9
    push ds
    pop es
    lea di, [palette]
    mov cx, 768
    rep insb
    lea dx, [palette]
    mov cx, 768
    mov ax, 0x4000
    int 0x21
    mov ax, 0xa000
    mov ds, ax
    xor dx, dx
    mov cx, 64000
    mov ax, 0x4000
    int 0x21
    mov ax, 0x3e00
    int 0x21

restore:
    pop es
    pop ds
    popad
    popf
    mov ax, 0x4b00
    int 0x21
    jmp resume_exec

boink_state_name: .asciz "C:\\BOINK.IN"
road_state_name: .asciz "C:\\ROAD.IN"
boink_frame_name: .asciz "C:\\BOINK.VGA"
palette: .space 768
