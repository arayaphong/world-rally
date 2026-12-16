.intel_syntax noprefix
.code32
.text
.global shown
.extern flip
.equ SIZE,64
.equ LIMIT,16384
shown:
    call flip
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+frame]
    cmp dword ptr [ebx+frame],LIMIT
    ja .Lerror
    mov eax,[ebx+0xbb5]
    cmp eax,[ebx+last]
    je same
    mov [ebx+last],eax
    mov dword ptr [ebx+age],0
same:
    inc dword ptr [ebx+age]
    /* Release keys driven on the previous update only. */
    mov eax,[ebx+key]
    test eax,eax
    je choose
    mov byte ptr [ebx+0x1177+eax],0
choose:
    mov dword ptr [ebx+key],0
    lea esi,[ebx+script]
next_input:
    lodsd
    cmp eax,-1
    je log
    cmp eax,[ebx+last]
    jne skip
    mov ecx,[ebx+age]
    cmp ecx,[esi]
    jb skip
    cmp ecx,[esi+4]
    ja skip
    mov eax,[esi+8]
    mov [ebx+key],eax
    mov byte ptr [ebx+0x1177+eax],0x80
    jmp log
skip:
    add esi,12
    jmp next_input
log:
    cmp dword ptr [ebx+frame],1
    jne 1f
    lea edx,[ebx+output]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+log_handle],eax
1:  lea edi,[ebx+rows]
    .irp field,frame,last,age,key,0x14d94,0xbb9,0x5b1,0x23a77,0x23a7b
        mov eax,[ebx+\field]
        stosd
    .endr
    mov eax,[ebx+0x5ad]
    sub eax,ebx
    stosd
    .irp field,0x23a8b,0x1193,0x11b0,0x1178,0x22584
        movzx eax,byte ptr [ebx+\field]
        stosd
    .endr
    movzx eax,word ptr [ebx+0x21bf5]
    stosd
    mov eax,[ebx+log_handle]
    mov [ebx+handle],eax
    lea edx,[ebx+rows]
    mov ecx,SIZE
    call .Lwrite_chunk
    mov ecx,[ebx+age]
    cmp ecx,1
    je photo
    cmp ecx,2
    je photo
    cmp ecx,12
    je photo
    cmp ecx,80
    je photo
    cmp ecx,100
    je photo
    cmp dword ptr [ebx+last],2
    jne scrolling
    cmp dword ptr [ebx+0xbb9],2
    jbe photo
scrolling:
    cmp dword ptr [ebx+last],0
    jne done
    cmp dword ptr [ebx+key],0
    jne photo
    mov eax,ecx
    xor edx,edx
    mov ecx,240
    div ecx
    test edx,edx
    jnz done
photo:
    mov eax,[ebx+frame]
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
    ret

name: .asciz "C:\\F00000.VGA"
output: .asciz "C:\\ROLL.OUT"
.balign 4
frame: .long 0
age: .long 0
last: .long -1
key: .long 0
log_handle: .long 0
rows: .space SIZE
script:
