    /* Read both distances, change pedals only. Aim to reach the next obstacle beside car 6. */
    cmp word ptr [ebx+CARS+0xa2],1
    jne .Lfollow_done
    mov eax,[ebx+CARS+0x24]
    cmp eax,4290
    jb .Lfollow_done
    cmp eax,4772
    jae .Lfollow_done
    mov ecx,[ebx+CARS+6*CAR_SIZE+0x24]
    cmp ecx,3750
    jb .Lfollow_done
    cmp ecx,4772
    jae .Lfollow_done
    sub eax,ecx
    cmp eax,0
    jle .Lfollow_done
    mov edx,4786
    sub edx,ecx
    mov ecx,[ebx+CARS+0x2c]
    cmp ecx,0x30000
    jl .Lfollow_done
    sub ecx,0x70000
    imul ecx,edx
    sar ecx,16
    imul eax,eax,7
    add eax,ecx
    cmp eax,42
    jle .Lfollow_done
    and dword ptr [ebx+pressed],~1
    or dword ptr [ebx+pressed],2
.Lfollow_done:
