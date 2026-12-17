    /* Keep the interrupted dispatch only for a naturally occurring 11-sample
       second block. Otherwise restore the slot and wait for another event.
       No writes to the sample buffer or channel descriptors. */
    lea edi,[ebp+0x8cec0-317*14]
    cmp eax,edi
    jne retry
    lea esi,[ebp+0x81d40+74]
    movzx ecx,byte ptr [esi+2]
    add cl,0x18
    mov edx,[ebp+ecx*4+0x82b4c]
    cmp edx,[ebp+ecx*4+0x82c4c]
    je retry
    cmp byte ptr [esi],0xe8
    je retry
    mov eax,[esi+8]
    sub eax,[esi+4]
    cmp eax,0x40000
    jae retry
    mov ecx,[esi+16]
    add ecx,0x3f183f18
    cmp ecx,0x40000000
    jb retry
    xor edx,edx
    shld edx,eax,16
    shl eax,16
    div ecx
    cmp eax,11
    jne retry
    mov eax,[ebp+inner]
    jmp keep
retry:
    mov eax,[ebp+before]
    mov [ebp+0x89bd9],eax
    mov dword ptr [ebp+fired],0
    jmp done
