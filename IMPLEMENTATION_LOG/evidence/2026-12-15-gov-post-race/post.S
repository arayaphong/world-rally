.intel_syntax noprefix
.code32
.text
.global received,shown,returned
.extern reader,flip,writer
.equ BLOCK,0x23295
.equ LIMIT,4500
.equ SIZE,464
received:
    call reader
    pushfd
    pushad
    base
    lea edx,[ebx+incoming]
    call .Lopen_output
    lea edx,[ebx+BLOCK]
    mov ecx,219
    call .Lwrite_chunk
    call .Lclose_output
    popad
    popfd
    ret

shown:
    call flip
    pushfd
    pushad
    base
    cld
    mov eax,[ebx+0x31c]
    test eax,eax
    jne phase
    cmp dword ptr [ebx+0x318],1
    jne phase
    mov eax,4
phase:
    cmp eax,4
    ja .Lerror
    cmp eax,[ebx+last]
    je same
    mov [ebx+last],eax
    mov dword ptr [ebx+age],0
same:
    inc dword ptr [ebx+age]
    mov ecx,[ebx+age]
    cmp ecx,80
    jne keys
    mov al,[ebx+tags+eax]
    mov [ebx+photo+3],al
    lea edx,[ebx+photo]
    call .Lpicture
keys:
    xor edx,edx
    mov eax,[ebx+last]
    cmp eax,2
    je inject
    cmp eax,1
    jne rankkey
.if ACTION == 1
    jmp inject
.elseif ACTION == 2
    cmp ecx,100
    jne inject
    mov edx,1
    jmp inject
.elseif ACTION == 3
    cmp ecx,100
    jb inject
    test ecx,7
    jne inject
    mov edx,0x4d
    jmp inject
.endif
rankkey:
.if ACTION == 4
    jmp inject
.endif
    cmp ecx,100
    jne inject
    mov edx,0x1c
.if ACTION == 5
    mov edx,0x39
.endif
inject:
    mov byte ptr [ebx+0x93f],0
    mov byte ptr [ebx+0x95c],0
    mov byte ptr [ebx+0x924],0
    mov byte ptr [ebx+0x970],0
    test edx,edx
    jz record
    mov byte ptr [ebx+0x923+edx],1
record:
    cmp dword ptr [ebx+count],LIMIT
    jae .Lerror
    imul edi,[ebx+count],SIZE
    lea edi,[ebx+records+edi]
    stosd
    mov eax,[ebx+age]
    stosd
    mov eax,edx
    stosd
    lea esi,[ebx+0x304]
    mov ecx,9
    rep movsd
    mov eax,[ebx+0x36787]
    stosd
    lea esi,[ebx+BLOCK]
    mov ecx,219
    rep movsb
    inc edi
    lea esi,[ebx+0x35254]
    mov ecx,48
    rep movsd
    inc dword ptr [ebx+count]
    popad
    popfd
    ret

returned:
    call writer
    pushfd
    pushad
    base
    lea edx,[ebx+outgoing]
    call .Lopen_output
    mov edx,0xafa00
    sub edx,[ebx+0x4be]
    mov ecx,219
    call .Lwrite_chunk
    call .Lclose_output
    lea edx,[ebx+trace]
    call .Lopen_output
    lea edx,[ebx+records]
    imul edi,[ebx+count],SIZE
    call .Lwrite_all
    call .Lclose_output
    popad
    popfd
    ret
incoming: .asciz "C:\\GOV.IN"
outgoing: .asciz "C:\\GOV.OUT"
trace: .asciz "C:\\POST.OUT"
photo: .asciz "C:\\R.VGA"
tags: .ascii "RCGWF"
.balign 4
last: .long -1
count: .long 0
age: .long 0
records: .space SIZE*LIMIT
