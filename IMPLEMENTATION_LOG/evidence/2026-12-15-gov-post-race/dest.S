.intel_syntax noprefix
.code32
.text
.global shown
.extern flip
shown:
    call flip
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+count]
    cmp dword ptr [ebx+count],80
    jne 2f
    lea edx,[ebx+photo]
    call .Lpicture
    mov ax,0x4c00
    int 0x21
2:  popad
    popfd
    ret
count: .long 0
photo: .asciz "C:\\NEXT.VGA"
