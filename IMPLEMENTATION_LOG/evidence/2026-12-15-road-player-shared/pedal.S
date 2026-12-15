    /* Override only the two pedal keys. No other input bits are touched. */
    mov eax,[ebx+FRAME]
    movzx ecx,word ptr [ebx+frames_after_use]
    sub eax,ecx
    movzx ecx,word ptr [ebx+frames_after_use+2]
    cmp eax,ecx
    jae .Lpedal_done
    and dword ptr [ebx+pressed],~1
    or dword ptr [ebx+pressed],2
.Lpedal_done:
