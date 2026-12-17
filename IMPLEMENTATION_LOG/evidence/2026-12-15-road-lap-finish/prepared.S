/* Controlled finish variants. Keep these writes out of ordinary grid builds. */
.text
.global decision
.extern original_decision
.Lseed:
    cmp dword ptr [ebx+seeded],-1
    jne .Lseed_done
    mov eax,[ebx+FRAME]
    mov [ebx+seeded],eax
    mov ax,[ebx+0x5954e]
    lea edi,[ebx+CARS]
    mov ecx,8
.if MODE==4 || MODE==6
    add edi,0x148
    mov ecx,3
.elseif MODE==8
    mov ecx,4
.elseif MODE==2 || MODE==3 || MODE==7
    mov ecx,3
.endif
.Lset_lap:
    mov [edi+0xa2],ax
    add edi,0x148
    loop .Lset_lap
.if MODE==7
    add dword ptr [ebx+CARS+2*0x148+0x24],-550
.endif
.if MODE==2
    mov eax,[ebx+0x684f6]
    sub eax,ebx
    sub eax,0x684fe
    cdq
    mov ecx,14
    div ecx
    imul eax,eax,64
    sub eax,100
    mov [ebx+CARS+0x24],eax
.endif
.Lseed_done:
    ret

decision:
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+gates], LIMIT
    jae .Lerror
    imul edi,[ebx+gates],28
    lea edi,[ebx+decisions+edi]
    put FRAME
    xor edx,edx
    mov ecx,8
    lea esi,[ebx+CARS]
.Lcount:
    cmp dword ptr [esi+0xe4],-1
    je .Lmore
    inc edx
.Lmore:
    add esi,0x148
    loop .Lcount
    mov eax,edx
    stosd
    put 0x6805c
.if MODE==4
    cmp edx,3
    jb .Lnatural
.elseif MODE==6
    cmp edx,2
    jb .Lnatural
.elseif MODE==5
    cmp dword ptr [ebx+CARS+0xe4],-1
    je .Lnatural
.else
    jmp .Lnatural
.endif
    cmp dword ptr [ebx+adjusted],0
    jne .Lnatural
    mov dword ptr [ebx+adjusted],1
.if MODE==4
    mov dword ptr [ebx+0x6805c],41999
.else
    mov dword ptr [ebx+0x6805c],42000
.endif
.Lnatural:
.if MODE==4
    cmp dword ptr [ebx+adjusted],1
    jne .Lready
    cmp dword ptr [ebx+0x6805c],41999
    jbe .Lready
    mov dword ptr [ebx+adjusted],2
    mov dword ptr [ebx+0x6805c],42000
.Lready:
.endif
    put 0x6805c
    wordval 0x59552
    popad
    popfd
    call original_decision
    pushfd
    pushad
    base
    cld
    imul edi,[ebx+gates],28
    lea edi,[ebx+decisions+edi+20]
    wordval 0x59550
    wordval 0x59552
    inc dword ptr [ebx+gates]
    popad
    popfd
    ret
.Lsave_gate:
    lea edx,[ebx+gate_name]
    call .Lopen_output
    lea edx,[ebx+seeded]
    imul edi,[ebx+gates],28
    add edi,12
    call .Lwrite_all
    jmp .Lclose_output
gate_name: .asciz "C:\\GATE.OUT"
.balign 4
seeded: .long -1
adjusted: .long 0
gates: .long 0
decisions: .space 28*LIMIT
