.intel_syntax noprefix
.code32
.text
.global shown
.extern flip
shown:
    pushfd
    pushad
    base
    cld
    lea edi,[ebx+input]
    .irp k,0xcc3,0xcde,0xcfb,0xd0a,0xd12
        movzx eax,byte ptr [ebx+\k]
        stosd
    .endr
    popad
    popfd
    call flip
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+count]
    cmp dword ptr [ebx+count],1
    jne log
    lea edx,[ebx+file]
    mov ax,0x3d00
    int 0x21
    jc first
    mov [ebx+handle],eax
    call .Lclose_output
    mov dword ptr [ebx+file+3],0x5458454e
    mov byte ptr [ebx+photo+3],78
first:
    lea edx,[ebx+file]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+stream],eax
log:
    lea edi,[ebx+buf]
    .irp a,count,0x67b,0x148dc,0x69b,0x23e1c,0x68f,0x6a3,0x67f,0x697,0x248d8,0x248dc
        mov eax,[ebx+\a]
        stosd
    .endr
    movzx eax,byte ptr [ebx+0x23e31]
    stosd
    lea esi,[ebx+input]
    mov ecx,5
    rep movsd
    mov eax,[ebx+stream]
    mov [ebx+handle],eax
    lea edx,[ebx+buf]
    mov ecx,68
    call .Lwrite_chunk
    cmp dword ptr [ebx+count],80
    je pic
    cmp dword ptr [ebx+0x68f],0
    je done
    inc dword ptr [ebx+leaving]
    mov eax,[ebx+leaving]
    mov byte ptr [ebx+photo+4],49
    cmp eax,1
    je pic
    mov byte ptr [ebx+photo+4],50
    cmp eax,18
    je pic
    mov byte ptr [ebx+photo+4],51
    cmp eax,27
    jne done
pic:
    lea edx,[ebx+photo]
    call .Lpicture
done:
    popad
    popfd
    ret
count: .long 0
stream: .long 0
buf: .space 68
input: .space 20
leaving: .long 0
file: .asciz "C:\\MENU.OUT"
photo: .asciz "C:\\M0.VGA"
