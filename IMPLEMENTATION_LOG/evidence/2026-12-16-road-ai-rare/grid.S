/* Post-contact observation only. Store the 8 car states and count the active
   prefix of the object table, including the no-terminator case. */
.text
.equ AISTRIDE, 176
.Lai_row:
    pushad
    imul edi,[ebx+count],AISTRIDE
    lea edi,[ebx+ai_rows+edi]
    put FRAME
    put 0x5ca6c
    put 0x5c56c
    put 0x5c570
    put 0x5c45d
    mov eax,[ebx+0x5c461]
    sub eax,ebx
    sub eax,CARS
    stosd
    put 0x5c465
    put 0x5294c
    lea esi,[ebx+0x570b4]
    xor eax,eax
1:  cmp word ptr [esi],-1
    je 2f
    inc eax
    add esi,32
    cmp eax,256
    jb 1b
2:  stosd
    wordval 0x52f0d
    wordval 0x4cea2
    wordval 0x529ca
    lea esi,[ebx+CARS]
    mov ecx,8
3:  car 0x10c
    car 0x114
    car 0x118
    car 0x11c
    add esi,0x148
    loop 3b
    popad
    ret
.Lai_photo:
    cmp dword ptr [ebx+0x5c45d],35
    jne 1f
    cmp dword ptr [ebx+cues],9
    jae 1f
    inc dword ptr [ebx+cues]
    mov eax,[ebx+cues]
    add al,48
    mov [ebx+cuefile+6],al
    lea edx,[ebx+cuefile]
    call .Lpicture
1:  ret
.Lai_save:
    lea edx,[ebx+gatefile]
    call .Lopen_output
    lea edx,[ebx+ai_rows]
    imul edi,[ebx+count],AISTRIDE
    call .Lwrite_all
    jmp .Lclose_output
gatefile: .asciz "C:\\GATE.OUT"
cuefile: .asciz "C:\\CUE0.VGA"
.balign 4
cues: .long 0
ai_rows: .space LIMIT*AISTRIDE
