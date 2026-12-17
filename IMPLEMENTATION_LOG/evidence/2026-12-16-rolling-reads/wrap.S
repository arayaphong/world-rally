/* ROLLING experiment. Observe the zero-length branch and the following loop.
   Each row = 20 dwords. No DOS calls from the IRQ. */
.intel_syntax noprefix
.code32
.text
.global header,zero,restore,finish
.extern loop_start,volume,post
header: .ascii "WRAPREAD"
count: .long 0
active: .long 0
seed: .long SEED
fix: .long FIX
fired: .long 0
.space 4
rows: .space 128*80
.macro begin
    pushfd
    pushad
    call 1f
1:  pop esi
    sub esi,offset 1b
.endm
.macro end
    popad
    popfd
.endm
zero:
    begin
    mov eax,[esi+count]
    mov dword ptr [esi+active],0
    cmp eax,128
    jae zero_done
    inc dword ptr [esi+count]
    imul edi,eax,80
    lea edi,[edi+esi+rows]
    mov [esi+active],edi
    mov eax,[esi+0x646c0]
    mov [edi],eax
    mov [edi+4],ebx
    movzx ecx,byte ptr [ebx+2]
    mov [edi+8],ecx
    mov eax,[ebx+4]
    mov [edi+12],eax
    mov eax,[ebx+8]
    mov [edi+16],eax
    mov eax,[ebx+16]
    mov [edi+20],eax
    mov eax,[esi+ecx*4+0x8294c]
    mov [edi+24],eax
    mov eax,[esi+ecx*4+0x82b4c]
    mov [edi+28],eax
    mov eax,[esi+ecx*4+0x82c4c]
    mov [edi+32],eax
    mov [edi+36],ebp
    mov [edi+40],edx
    mov eax,[esp+36+8+8]
    mov [edi+44],eax
    lea eax,[esi+0x82e14+6*74]
    cmp eax,ebx
    jne zero_done
    cmp dword ptr [esi+seed],0
    je zero_done
    cmp dword ptr [esi+fired],0
    jne zero_done
    mov eax,[esi+count]
    mov [esi+fired],eax
    mov eax,[esi+seed]
    mov [esp+8],eax
zero_done:
    end
    jmp loop_start
restore:
    pop ebp
    pop edx
    begin
    mov edi,[esi+active]
    test edi,edi
    jz restored
    cmp ebx,[edi+4]
    jne restored
    mov eax,[esp+4]
    mov [edi+48],eax
    mov eax,[esp]
    mov [edi+52],eax
    mov [edi+56],ebp
    mov [edi+60],edx
    cmp dword ptr [esi+fix],0
    je keep
    mov ebp,[ebx+16]
    mov edx,ebp
    shr ebp,16
    shl edx,16
    mov [esp+8],ebp
    mov [esp+20],edx
keep:
    mov [edi+64],ebp
    mov [edi+68],edx
restored:
    end
    shl ax,8
    jmp volume
finish:
    pop bx
    begin
    mov edi,[esi+active]
    test edi,edi
    jz finished
    cmp ebx,[edi+4]
    jne finished
    mov eax,[esp+4]
    mov [edi+72],eax
    mov eax,[esp]
    mov [edi+76],eax
    mov dword ptr [esi+active],0
finished:
    end
    movzx ecx,byte ptr [ebx+2]
    jmp post

.if FORCE
.global edge
.extern subtract_done
edge:
    begin
    lea eax,[esi+0x82e14+6*74]
    cmp ebx,eax
    jne leave_edge
    cmp dword ptr [esi+0x646c0],100
    jb leave_edge
    cmp dword ptr [esi+fired],0
    jne leave_edge
    cmp dword ptr [ebx+16],0x10000
    jbe leave_edge
    mov eax,[ebx+4]
    mov [esi+header+28],eax
    mov eax,[ebx+8]
    dec eax
    mov [ebx+4],eax
leave_edge:
    end
    mov eax,[ebx+8]
    sub eax,[ebx+4]
    jmp subtract_done
.endif
