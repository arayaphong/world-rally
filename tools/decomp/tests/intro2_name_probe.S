.intel_syntax noprefix
.code32
.text

.global test_name, probe_name_initialize, probe_name_frame, probe_name_sound, probe_name_feedback, probe_name_write

test_name:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    mov ax,0x3d00
    lea edx,[ebp+input_filename]
    int 0x21
    jc failed
    movzx ebx,ax
    mov ax,0x3f00
    mov ecx,512
    lea edx,[ebp+inputs]
    int 0x21
    jc failed
    mov [ebp+input_count],ax
    mov ax,0x3e00
    int 0x21
    jc failed
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp+filename]
    int 0x21
    jc failed
    mov [ebp+handle],ax
    movzx eax,word ptr [ebp+input_count]
    push eax
    lea eax,[ebp+inputs]
    push eax
    push ebp
    call check_name
    add esp,12
    test eax,eax
    jnz failed
    movzx ebx,word ptr [ebp+handle]
    mov ax,0x3e00
    int 0x21
    jc failed
    mov ax,0x4c00
    int 0x21
failed:
    mov ax,0x4c01
    int 0x21

probe_name_initialize:
    jmp name_initialization

probe_name_frame:
    call name_frame
    setc al
    movzx eax,al
    ret

probe_name_sound:
    pushad
    call 1f
1:  pop edi
    sub edi,offset 1b
    inc dword ptr [edi+feedback]
    mov [edi+feedback+4],dl
    mov [edi+feedback+5],al
    mov [edi+feedback+6],bx
    mov [edi+feedback+8],cx
    popad
    ret

probe_name_feedback:
    mov eax,[esp+4]
    add eax,offset feedback
    ret

probe_name_write:
    pushad
    mov ebp,[esp+36]
    mov edx,[esp+40]
    mov ecx,[esp+44]
    movzx ebx,word ptr [ebp+handle]
    mov ax,0x4000
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    popad
    ret

.balign 4
feedback: .space 12
handle: .word 0
input_count: .word 0
filename: .asciz "NAME.OUT"
input_filename: .asciz "NAME.IN"
.balign 2
inputs: .space 512
.section .note.GNU-stack,"",@progbits
