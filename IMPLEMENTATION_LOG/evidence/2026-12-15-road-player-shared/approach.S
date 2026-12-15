    /* Once per run, brake for 6 updates on first reaching the target on lap 1. */
    cmp word ptr [esi+0xa2],1
    jne .Lapproach_done
    cmp dword ptr [esi+0x24],4620
    jb .Lapproach_done
    cmp dword ptr [ebx+approach_left],0
    je .Lapproach_done
    dec dword ptr [ebx+approach_left]
    and dword ptr [ebx+pressed],~1
    or dword ptr [ebx+pressed],2
    jmp .Lapproach_done
approach_left: .long 6
.Lapproach_done:
