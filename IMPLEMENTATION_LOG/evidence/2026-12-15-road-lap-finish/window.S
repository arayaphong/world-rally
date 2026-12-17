.text
/* At this checkpoint the current frame has not yet been presented. */
.Lbefore_frame:
    pushad
    movzx eax,word ptr [ebx+CARS+0xa2]
    test eax,eax
    jz 3f
    cmp eax,9
    ja 3f
    cmp eax,[ebx+previous]
    je 3f
    mov edx,[ebx+FRAME]
    mov [ebx+cross_frame],edx
    mov dword ptr [ebx+since_cross],0
    mov dword ptr [ebx+saved_hud],0
    add al,48
    mov [ebx+pre_file+6],al
    mov [ebx+post_file+7],al
    mov [ebx+hud_file+6],al
    lea edx,[ebx+pre_file]
    call .Lpicture
3:  popad
    ret

.Lafter_frame:
    mov eax,[ebx+FRAME]
    sub eax,[ebx+cross_frame]
    jle 4f
    cmp dword ptr [ebx+cross_frame],-1
    je 4f
    cmp eax,1
    jne 3f
    lea edx,[ebx+post_file]
    call .Lpicture
3:  mov eax,[ebx+0x14200]
    add [ebx+since_cross],eax
    cmp dword ptr [ebx+since_cross],36
    jb 4f
    cmp dword ptr [ebx+saved_hud],0
    jne 4f
    inc dword ptr [ebx+saved_hud]
    lea edx,[ebx+hud_file]
    call .Lpicture
4:  ret
pre_file: .asciz "C:\\PRE0.VGA"
post_file: .asciz "C:\\POST0.VGA"
hud_file: .asciz "C:\\HUD0.VGA"
.balign 4
cross_frame: .long -1
since_cross: .long 0
saved_hud: .long 0
