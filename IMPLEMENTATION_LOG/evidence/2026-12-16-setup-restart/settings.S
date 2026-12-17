.intel_syntax noprefix
.code32
.text
.global shown
shown:
    rep movsd
    pop edi
    pop esi
    pop ecx
    pushfd
    pushad
    base
    cld
    sub esi,ebx
    mov [ebx+menu],esi
    inc dword ptr [ebx+count]
    cmp dword ptr [ebx+count],1
    jne log
    lea edx,[ebx+file]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+stream],eax
log:
    lea edi,[ebx+buf]
    .irp a,count,menu,0x42f6,0x42fa,0x24170,0x3165a
        mov eax,[ebx+\a]
        stosd
    .endr
    movzx eax,byte ptr [ebx+0x2416c]
    mov [ebx+code],eax
    stosd
    mov esi,ebx
    mov ecx,17
    rep movsd
    mov eax,[ebx+stream]
    mov [ebx+handle],eax
    lea edx,[ebx+buf]
    mov ecx,96
    call .Lwrite_chunk
    mov eax,[ebx+code]
    xchg eax,[ebx+last]
    cmp dword ptr [ebx+count],50
    je photo
    cmp eax,[ebx+code]
    je done
    test byte ptr [ebx+code],128
    jnz done
photo:
    mov eax,[ebx+count]
    lea edi,[ebx+name+8]
    mov ecx,5
    mov esi,10
digit:
    xor edx,edx
    div esi
    add dl,48
    mov [edi],dl
    dec edi
    loop digit
    lea edx,[ebx+name]
    call .Lpicture
done:
    popad
    popfd
    popad
    ret
file: .asciz "C:\\OPTIONS.OUT"
name: .asciz "C:\\U00000.VGA"
stream: .long 0
count: .long 0
last: .long 0
code: .long 0
menu: .long 0
buf: .space 96
.global loaded,automatic,manual
.extern read_cfg,write_cfg
loaded:
    call read_cfg
    pushfd
    pushad
    base
    lea edx,[ebx+readname]
    mov ax,0x3d00
    int 0x21
    jc firstread
    mov [ebx+handle],eax
    call .Lclose_output
    lea edx,[ebx+secondname]
    jmp capture
firstread:
    lea edx,[ebx+readname]
    jmp capture
automatic:
    call write_cfg
    pushfd
    pushad
    base
    lea edx,[ebx+autoname]
    jmp capture
manual:
    call write_cfg
    pushfd
    pushad
    base
    lea edx,[ebx+savename]
capture:
    cld
    call .Lopen_output
    mov edx,ebx
    mov ecx,68
    call .Lwrite_chunk
    call .Lclose_output
    popad
    popfd
    ret
readname: .asciz "C:\\BOOT.OUT"
secondname: .asciz "C:\\OPEN.OUT"
autoname: .asciz "C:\\AUTO.OUT"
savename: .asciz "C:\\SAVE.OUT"
