.intel_syntax noprefix
.code32
.text
.global sample
sample:
    in al,0x60
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+count]
    movzx eax,al
    mov [ebx+incoming],eax
.if AT
    cmp dword ptr [ebx+count],AT
    jne real
    mov al,SCAN
    mov byte ptr [esp+28],al
real:
.endif
    mov [ebx+effective],eax
    cmp dword ptr [ebx+count],1
    jne opened
    lea edx,[ebx+file]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+stream],eax
opened:
    lea edi,[ebx+buf]
    .irp addr,count,incoming,effective,0x14850,0x677,0x663,0x667,0x66f,0x22c55,0x22c65
    mov eax,[ebx+\addr]
    stosd
    .endr
    movzx eax,byte ptr [ebx+0x22c6a]
    stosd
    mov dx,0x3c7
    xor eax,eax
    out dx,al
    mov dx,0x3c9
    mov ecx,768
    rep insb
    mov eax,[ebx+stream]
    mov [ebx+handle],eax
    lea edx,[ebx+buf]
    mov ecx,812
    call .Lwrite_chunk
    mov eax,[ebx+count]
    cmp eax,1
    je photo
    cmp eax,12
    je photo
    cmp eax,70
    je photo
    cmp eax,200
    je photo
    cmp dword ptr [ebx+0x66f],2
    je photo
    cmp dword ptr [ebx+0x667],0
    jne done
    test byte ptr [ebx+effective],128
    jnz done
photo:
    lea edi,[ebx+name+6]
    mov ecx,3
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
    bt eax,7
    ret
file: .asciz "C:\\SPLIT.OUT"
name: .asciz "C:\\S000.VGA"
stream: .long 0
count: .long 0
incoming: .long 0
effective: .long 0
buf: .space 812
