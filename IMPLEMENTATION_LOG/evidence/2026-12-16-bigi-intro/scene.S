.intel_syntax noprefix
.code32
.text
.global shown
.extern scene
shown:
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+count]
    mov eax,[ebx]
    cmp eax,[ebx+last]
    je same
    mov [ebx+last],eax
    mov dword ptr [ebx+age],0
same:
    inc dword ptr [ebx+age]
    movzx eax,byte ptr [ebx+0x14514]
    mov [ebx+original],eax
.if SCAN
    cmp dword ptr [ebx+last],TARGET
    jne normal
    cmp dword ptr [ebx+age],AT
    jne normal
    mov byte ptr [ebx+0x14514],SCAN
normal:
.endif
    movzx eax,byte ptr [ebx+0x14514]
    mov [ebx+effective],eax
    mov eax,[ebx+0x14518]
    mov [ebx+elapsed],eax
    test byte ptr [ebx+effective],128
    jnz dispatch
    lea edx,[ebx+prior]
    call .Lpicture
dispatch:
    popad
    popfd
    call scene
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+count],1
    jne opened
    lea edx,[ebx+file]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+stream],eax
opened:
    lea edi,[ebx+buf]
    .irp addr,count,last,age,original,effective,elapsed,0,0x14518,0x6b837,0x21cc8,0x21cd0
    mov eax,[ebx+\addr]
    stosd
    .endr
    movzx eax,word ptr [ebx+0x21379]
    stosd
    .irp addr,0x22ceb,0x22ced,0x26d8c
    movzx eax,byte ptr [ebx+\addr]
    stosd
    .endr
    .irp addr,0x26d78,0x26d7c,0x26d84,0x26d88,0x27d74,0x27d78,0x27d7c,0x66989,0x66ad4,0x66ae4,0x66af4,0x66b80,0x66bc4,0x66c34,0x66c38,0x66c87,0x66c73,0x6ac27,0x6ac2f
    mov eax,[ebx+\addr]
    stosd
    .endr
    mov ecx,[ebx+last]
    mov eax,[ebx+ecx*4+0x668bc]
    stosd
    mov eax,[ebx+ecx*4+0x668d8]
    stosd
    mov eax,[ebx+stream]
    mov [ebx+handle],eax
    lea edx,[ebx+buf]
    mov ecx,36*4
    call .Lwrite_chunk
    cmp byte ptr [ebx+0x22ced],0
    je more
    lea edx,[ebx+final]
    call .Lpicture
    jmp done
more:
.if DETAIL
    mov eax,[ebx+last]
    cmp eax,[ebx]
    jne photo
    mov eax,[ebx+age]
    cmp eax,1
    je photo
    cmp eax,10
    je photo
    cmp eax,20
    je photo
    xor edx,edx
    mov ecx,40
    div ecx
    test edx,edx
    jnz done
photo:
    mov eax,[ebx+count]
    lea edi,[ebx+photo_name+8]
    mov ecx,5
    mov esi,10
digit:
    xor edx,edx
    div esi
    add dl,48
    mov [edi],dl
    dec edi
    loop digit
    lea edx,[ebx+photo_name]
    call .Lpicture
.endif
done:
    popad
    popfd
    ret
file: .asciz "C:\\SCENE.OUT"
photo_name: .asciz "C:\\B00000.VGA"
prior: .asciz "C:\\BEFORE.VGA"
final: .asciz "C:\\FINAL.VGA"
stream: .long 0
count: .long 0
last: .long -1
age: .long 0
original: .long 0
effective: .long 0
elapsed: .long 0
buf: .space 36*4
