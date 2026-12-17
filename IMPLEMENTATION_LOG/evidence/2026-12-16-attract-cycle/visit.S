/* One trace and one set of VGA samples per visit in the same DOS shell. */
.intel_syntax noprefix
.code32
.text
.global shown
.extern original
shown:
    call original
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+counter]
    cmp dword ptr [ebx+counter],1
    jne log
find_slot:
    lea edx,[ebx+file]
    mov ax,0x3d00
    int 0x21
    jc first
    mov [ebx+handle],eax
    call .Lclose_output
    inc byte ptr [ebx+file+4]
    cmp byte ptr [ebx+file+4],58
    jne find_slot
    mov byte ptr [ebx+file+4],65
    jmp find_slot
first:
    mov al,[ebx+file+4]
    mov [ebx+photo+4],al
    lea edx,[ebx+file]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+stream],eax
log:
    lea edi,[ebx+buf]
    mov eax,[ebx+counter]
    stosd
.if KIND==77
    .irp a,0x67b,0x148dc,0x69b,0x23e1c,0x68f,0x6a3,0x67f,0x697,0x248d8,0x248dc
        mov eax,[ebx+\a]
        stosd
    .endr
    movzx eax,byte ptr [ebx+0x23e31]
    stosd
    mov edx,[ebx+0x68f]
.elseif KIND==72
    .irp a,0x448e6,0x459cf,0x459d3,0x2455e,0x24562,0x2381d,0x242d9,0x1451c
        mov eax,[ebx+\a]
        stosd
    .endr
    .irp a,0x14518,0x903,0x22cf1
        movzx eax,byte ptr [ebx+\a]
        stosd
    .endr
    mov edx,[ebx+0x2455e]
.elseif KIND==66
    .irp a,0,0x14518,0x6b837,0x21cc8,0x21cd0,0x26d78,0x26d7c,0x26d84,0x26d88
        mov eax,[ebx+\a]
        stosd
    .endr
    .irp a,0x14514,0x22ced
        movzx eax,byte ptr [ebx+\a]
        stosd
    .endr
    movzx edx,byte ptr [ebx+0x22ced]
.else
    .irp a,0x646c0,0x14200,0x67fe0,0x5934e,0x219f8,0x59352,0x59eec,0x6847a
        mov eax,[ebx+\a]
        stosd
    .endr
    movzx eax,byte ptr [ebx+0x141fc]
    stosd
    movzx eax,word ptr [ebx+0x594c2]
    stosd
    mov edx,eax
    mov eax,[ebx+0x4f5e4+0x24]
    stosd
.endif
    mov [ebx+exit_flag],edx
    mov eax,[ebx+stream]
    mov [ebx+handle],eax
    lea edx,[ebx+buf]
    mov ecx,48
    call .Lwrite_chunk
    cmp dword ptr [ebx+exit_flag],0
    je regular
    cmp dword ptr [ebx+ending],0
    jne regular
    inc dword ptr [ebx+ending]
    jmp picture
regular:
    mov eax,[ebx+counter]
    cmp eax,11
    je picture
    cmp eax,80
    je picture
.if KIND==68
    cmp eax,721
    je picture
.elseif KIND==66
    cmp eax,600
    je picture
    cmp eax,1100
    je picture
.elseif KIND==72
    cmp eax,25
    je picture
    cmp eax,140
    je picture
    cmp eax,320
    je picture
    cmp eax,600
    je picture
    cmp eax,860
    je picture
.endif
    jmp done
picture:
    mov eax,[ebx+counter]
    lea edi,[ebx+photo+8]
    mov ecx,4
    mov esi,10
digit:
    xor edx,edx
    div esi
    add dl,48
    mov [edi],dl
    dec edi
    loop digit
    lea edx,[ebx+photo]
    call .Lpicture
done:
    popad
    popfd
    ret
file: .asciz "C:\\X0.OUT"
photo: .asciz "C:\\X00000.VGA"
stream: .long 0
counter: .long 0
exit_flag: .long 0
ending: .long 0
buf: .space 48
