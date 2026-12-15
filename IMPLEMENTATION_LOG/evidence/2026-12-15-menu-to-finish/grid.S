    /* At 22500 cycles, frame 65 normally shows the starting lights. */
    cmp dword ptr [ebx+FRAME],65
    jne 5f
    lea edx,[ebx+grid_file]
    call .Lpicture
5:  cmp dword ptr [ebx+0x593de],0
    jg 6f
    cmp dword ptr [ebx+green_taken],0
    jne 6f
    inc dword ptr [ebx+green_taken]
    lea edx,[ebx+green_file]
    call .Lpicture
6:  jmp 7f
grid_file: .asciz "C:\\GRID.VGA"
green_file: .asciz "C:\\GREEN.VGA"
.balign 4
green_taken: .long 0
7:
