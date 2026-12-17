/* Observe ROAD's own finish decision. No timer or car writes. */
.global decision
.extern original_decision
decision:
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+gates], LIMIT
    jae .Lerror
    imul edi,[ebx+gates],28
    lea edi,[ebx+decisions+edi]
    put FRAME
    xor edx,edx
    mov ecx,8
    lea esi,[ebx+CARS]
1:  cmp dword ptr [esi+0xe4],-1
    je 2f
    inc edx
2:  add esi,0x148
    loop 1b
    mov eax,edx
    stosd
    put 0x6805c
    wordval 0x59552
    popad
    popfd
    call original_decision
    pushfd
    pushad
    base
    cld
    imul edi,[ebx+gates],28
    lea edi,[ebx+decisions+edi+16]
    put 0x6805c
    wordval 0x59550
    wordval 0x59552
    inc dword ptr [ebx+gates]
    popad
    popfd
    ret

.Lshots:
    mov eax,[ebx+next_shot]
    cmp eax,7
    jae 1f
    mov ecx,[ebx+thresholds+eax*4]
    cmp [ebx+0x6805c],ecx
    jb 1f
    inc dword ptr [ebx+next_shot]
    add al,48
    mov [ebx+shot_name+6],al
    lea edx,[ebx+shot_name]
    call .Lpicture
1:  ret

.Lsave_gate:
    lea edx,[ebx+gate_name]
    call .Lopen_output
    lea edx,[ebx+gates]
    imul edi,[ebx+gates],28
    add edi,4
    call .Lwrite_all
    jmp .Lclose_output
/* Preserve the recorded drive-relative names. ROAD runs in C:\wrf.
   Offset six replaces the dot in CLK0.VGA, producing CLK00VGA to CLK06VGA. */
gate_name: .asciz "C:GATE.OUT"
shot_name: .asciz "C:CLK0.VGA"
.balign 4
thresholds: .long 120,10500,21000,31500,41930,42000,42070
next_shot: .long 0
gates: .long 0
decisions: .space 28*LIMIT
