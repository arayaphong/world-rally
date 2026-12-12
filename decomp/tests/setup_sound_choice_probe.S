.intel_syntax noprefix
.code32
.text
.global probe_main, probe_rows, observe_refresh

probe_main:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp + filename]
    int 0x21
    jc failed
    mov [ebp + handle],ax
    lea edi,[ebp + probe_rows]
next_case:
    movzx esi,word ptr [edi]
    test esi,esi
    jz done
    add esi,ebp
    mov dword ptr [ebp],0x0260220b
    mov dword ptr [ebp + 4],0x2b110309
    mov dword ptr [ebp + 8],0x0266a55a
    mov dword ptr [ebp + 12],0x1122333c
    mov dword ptr [ebp + 0x42f6],0x11223344
    mov dword ptr [ebp + 0x42fa],0x55667788
    pushad
.if PROBE_CANDIDATE
    push 0
    push esi
    push esi
    push ebp
    call probe_dispatcher
    add esp,16
.else
    call [esi + 12]
.endif
    mov esi,ebp
    lea edi,[ebp + record]
    mov ecx,4
    rep movsd
    lea esi,[ebp + 0x42f6]
    movsd
    movsd
    mov ax,0x4000
    movzx ebx,word ptr [ebp + handle]
    mov ecx,24
    lea edx,[ebp + record]
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    popad
    add edi,2
    jmp next_case
done:
    mov ax,0x3e00
    movzx ebx,word ptr [ebp + handle]
    int 0x21
    jc failed
    mov ax,0x4c00
    int 0x21
failed:
    mov ax,0x4c16
    int 0x21

observe_refresh:
    /* Keep the refresh routine's selection write without loading menu strings. */
    push eax
    call 1f
1:  pop eax
    sub eax,offset 1b
    mov dword ptr [eax + 0x42f6],1
    pop eax
    ret

record: .space 24
handle: .word 0
filename: .asciz "CHOICE.OUT"
probe_rows: .space (ROW_COUNT + 1) * 2  /* Terminated object offsets filled by the checker. */

.section .note.GNU-stack,"",@progbits
