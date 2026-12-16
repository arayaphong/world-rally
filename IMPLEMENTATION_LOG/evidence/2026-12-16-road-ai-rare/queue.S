
.text
/* Only seed the queue, never set a car request bit or its selector. */
.Lprepare:
    movzx eax,byte ptr [ebx+program]
    shr eax,5
    jz .Lrare_done
    mov ecx,[ebx+step]
    lea edi,[ebx+CARS+328]
    cmp eax,4
    ja .Lcooldown
    mov edx,4
    cmp ecx,1
    je .Lseed
    cmp eax,1
    je .Lrare_done
    test byte ptr [ebx+program+2],32
    jnz .Lchecktime
    add edi,328
.Lchecktime:
    cmp ecx,2
    je .Lsecond
    cmp ecx,100
    jne .Lrare_done
    cmp eax,3
    jne .Lrare_done
    jmp .Lseed
.Lsecond:
    cmp eax,4
    jne .Lseed
    mov edx,7
    jmp .Lseed
.Lcooldown:
    cmp ecx,1
    jne .Llater
    mov edx,3
    cmp eax,5
    je .Lseed
    mov dword ptr [edi+0x10c],1
    cmp eax,6
    je .Lseed
    mov dword ptr [edi+0x10c],48
    jmp .Lseed
.Llater:
    mov edx,5
    cmp ecx,4
    je .Lseed
    cmp ecx,100
    je .Lseed
    cmp ecx,8
    jne .Lrare_done
    cmp eax,5
    je .Lrare_done
    mov dword ptr [edi+0x10c],0
    ret
.Lseed:
    mov dword ptr [ebx+0x5c45d],0
    mov [ebx+0x5c461],edi
    mov [ebx+0x5c465],edx
.Lrare_done:
    ret
