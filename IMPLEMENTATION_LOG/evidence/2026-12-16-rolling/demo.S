.intel_syntax noprefix
.code32
.text
.global before,shown
.extern cars,flip
before:
    pushfd
    pushad
    base
    cld
    mov ecx,[ebx+0x646c0]
    movzx eax,byte ptr [ebx+0x141fc]
    mov [ebx+incoming],eax
    movzx eax,byte ptr [ebx+0x141fc]
    mov [ebx+effective],eax
    mov eax,[ebx+0x67fe0]
    mov [ebx+elapsed],eax
    mov eax,[ebx+0x5934e]
    mov [ebx+lights],eax
    popad
    popfd
    jmp cars
shown:
    call flip
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+0x646c0],0
    jne log
    lea edx,[ebx+file]
    call .Lopen_output
    mov eax,[ebx+handle]
    mov [ebx+stream],eax
log:
    lea edi,[ebx+buf]
    .irp a,0x646c0,0x14200,elapsed,lights,incoming,effective,0x219f8,0x59352,0x59eec,0x6847a
        mov eax,[ebx+\a]
        stosd
    .endr
    .irp a,0x21061,0x594be,0x594c0,0x594c2
        movzx eax,word ptr [ebx+\a]
        stosd
    .endr
    movzx eax,byte ptr [ebx+0x500ac]
    stosd
    movzx eax,byte ptr [ebx+0x141fc]
    stosd
    lea esi,[ebx+0x4f5e4]
    mov ecx,8
car:
    .irp a,0x24,0x28,0x2c,0x44,0x48,0x60,0x78,0x7c,0xbc,0xcc,0xd0,0xd4,0xd8,0xe4,0x114
        mov eax,[esi+\a]
        stosd
    .endr
    movzx eax,word ptr [esi+0xa2]
    stosd
    add esi,0x148
    loop car
    mov eax,[ebx+stream]
    mov [ebx+handle],eax
    lea edx,[ebx+buf]
    mov ecx,576
    call .Lwrite_chunk
    mov eax,[ebx+0x646c0]
    cmp eax,1
    jbe photo
    cmp eax,10
    je photo
    cmp eax,32
    je photo
    cmp eax,80
    je photo
    cmp eax,120
    je photo
    cmp eax,200
    je photo
    cmp word ptr [ebx+0x594c2],0
    je regular
    cmp dword ptr [ebx+ending],0
    jne regular
    mov dword ptr [ebx+ending],1
    jmp photo
regular:
    xor edx,edx
    mov ecx,240
    div ecx
    test edx,edx
    jnz done
photo:
    mov eax,[ebx+0x646c0]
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
done:
    popad
    popfd
    ret
file: .asciz "C:\\DEMO.OUT"
photo_name: .asciz "C:\\D00000.VGA"
stream: .long 0
incoming: .long 0
effective: .long 0
elapsed: .long 0
lights: .long 0
ending: .long 0
buf: .space 576
