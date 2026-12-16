/* Instrument the silent fill, after the mixer computed its indirect target.
   Keep all offsets relative to the load base. */
.intel_syntax noprefix
.code32
.text
.global marker,observe,spin,after
.extern worker,dispatch
marker: .ascii "L15TEST!"
.long MODE, FRAME
fired: .long 0
tick: .long 0
before: .long 0
inner: .long 0
resume: .long 0
saved: .space 32
left: .long 0
voices: .space 16
sample: .space 32
matches: .long 0
.space 4
observe:
    pushfd
    pushad
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    cmp dword ptr [ebp+fired],0
    jne done
    lea eax,[ebp+0x82e14+5*74]
    cmp eax,ebx
    jne done
    cmp dword ptr [ebp+0x6473c],FRAME
    jb done
    cmp byte ptr [ebx+148],0
    je done
    cmp dword ptr [ebx+148+16],0
    je done
    mov eax,[ebx+148+8]
    sub eax,[ebx+148+4]
    cmp eax,1024
    jb done
    inc dword ptr [ebp+matches]
    cmp dword ptr [ebp+marker+8],3
    jb trigger
    cmp dword ptr [esp+8],0x0ba703ca
    jne done
    cmp dword ptr [esp+4],0x740008
    jne done
trigger:
    inc dword ptr [ebp+fired]
    mov eax,[ebp+0x6473c]
    mov [ebp+tick],eax
    cld
    mov esi,esp
    lea edi,[ebp+saved]
    mov ecx,8
    rep movsd
    mov eax,[esp+36+4]
    mov [ebp+left],eax
    mov eax,[ebx+74]
    mov [ebp+voices],eax
    mov eax,[ebx+74+4]
    mov [ebp+voices+4],eax
    mov eax,[ebx+148]
    mov [ebp+voices+8],eax
    mov eax,[ebx+148+4]
    mov [ebp+voices+12],eax
    mov eax,[ebp+0x89bd9]
    mov [ebp+before],eax
    cmp dword ptr [ebp+marker+8],3
    jae wait_irq
    mov dword ptr [esp+8],0xba703ca
    mov dword ptr [esp+4],0x740008
    mov dword ptr [esp+20],0x22e
    cmp dword ptr [ebp+marker+8],0
    je after
    call worker
    jmp after
wait_irq:
    mov ecx,2000000
spin:
    cmp eax,[ebp+0x89bd9]
    jne after
    loop spin
after:
    mov eax,[ebp+0x89bd9]
    mov [ebp+inner],eax
    cmp dword ptr [ebp+marker+8],2
    je repair
    cmp dword ptr [ebp+marker+8],4
    jne keep
repair:
    mov eax,[ebp+before]
    mov [ebp+0x89bd9],eax
keep:
    mov [ebp+resume],eax
    lea esi,[ebp+0x81d40+74]
    lea edi,[ebp+sample]
    mov ecx,8
    rep movsd
done:
    popad
    popfd
    mov ax,0x80
    jmp dispatch
