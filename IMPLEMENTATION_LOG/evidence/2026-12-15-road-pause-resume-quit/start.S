.intel_syntax noprefix
.code32
.text
.global shown
.extern original_frame
shown:
    call original_frame
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+counter]
    cmp dword ptr [ebx+counter],80
    jne 1f
    lea edx,[ebx+title]
    call .Lpicture
    mov ax,0x4c00
    int 0x21
1:  popad
    popfd
    ret
counter: .long 0
title: .asciz "C:\\START.VGA"
