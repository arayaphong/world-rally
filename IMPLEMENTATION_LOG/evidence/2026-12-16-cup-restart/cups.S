.intel_syntax noprefix
.code32
.text
.global shown
.extern present
/* Observe the menu after presentation. Drive only the keyboard table. */
shown:
    call present
    pushfd
    pushad
    push es
    push ds
    pop es
    base
    cld
    inc dword ptr [ebx+tick]
    cmp dword ptr [ebx+tick],1
    jne ready
    lea edx,[ebx+loaded]
    call .Lopen_output
    lea edx,[ebx+0x23575]
    mov ecx,68
    call .Lwrite_chunk
    call .Lclose_output
    lea edx,[ebx+trace]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+trace_fd],eax
ready:
    mov byte ptr [ebx+0xc04],0
    mov byte ptr [ebx+0xc1f],0
    mov byte ptr [ebx+0xc3c],0
    mov byte ptr [ebx+0xc4e],0
    mov byte ptr [ebx+0xc50],0
    mov dword ptr [ebx+scan],0
    cmp dword ptr [ebx],1
    je driver
    cmp dword ptr [ebx+0x2d8c8],1
    jne record
    inc dword ptr [ebx+age]
    mov eax,[ebx+age]
    cmp eax,12
    jne 1f
    lea edx,[ebx+initial]
    jmp photo
1:  cmp eax,98
    jne 1f
    lea edx,[ebx+cup]
    jmp photo
1:  cmp eax,160
    jne 1f
    lea edx,[ebx+late]
    jmp photo
1:
.if CUP == 3
    cmp eax,20
    jne 1f
    mov eax,0x4b
    jmp press
1:
.elseif CUP != 0
    cmp eax,20
    je 2f
.if CUP == 2
    cmp eax,58
    je 2f
.endif
    jmp 1f
2:  mov eax,0x4d
    jmp press
1:
.endif
    cmp eax,100
    je enter
    cmp eax,136
    jne 1f
    mov eax,0x39
    jmp press
1:  cmp eax,180
    jne record
    mov eax,1
    jmp press
driver:
    cmp dword ptr [ebx+0x25eba],0
    jne record
    inc dword ptr [ebx+elapsed]
    mov eax,[ebx+elapsed]
    cmp eax,12
    jne 1f
    lea edx,[ebx+face]
    jmp photo
1:  test eax,31
    jne record
enter:
    mov eax,0x1c
press:
    mov [ebx+scan],eax
    mov byte ptr [ebx+eax+0xc03],0x80
    jmp record
photo:
    call .Lpicture
record:
    lea edi,[ebx+row]
    .irp field, tick,age,elapsed,scan,0,0x2d8c8,0x2dd14,0x2dd18,0x2d716,0x2d71a,0x2d81f,0x2d823,0x25eba,0x2c4ea,0x2cc53,0x2cc67
        mov eax,[ebx+\field]
        stosd
    .endr
    movzx eax,word ptr [ebx+0x235ae]
    stosd
    mov eax,[ebx+trace_fd]
    mov [ebx+handle],eax
    lea edx,[ebx+row]
    mov ecx,68
    call .Lwrite_chunk
    cmp dword ptr [ebx+tick],1100
    ja .Lerror
    pop es
    popad
    popfd
    ret
loaded: .asciz "C:\\LOADED.CFG"
trace: .asciz "C:\\CUPS.OUT"
initial: .asciz "C:\\FIRST.VGA"
cup: .asciz "C:\\CUP.VGA"
late: .asciz "C:\\LATE.VGA"
face: .asciz "C:\\DRIVER.VGA"
.balign 4
tick: .long 0
age: .long 0
elapsed: .long 0
scan: .long 0
trace_fd: .long 0
row: .space 68
