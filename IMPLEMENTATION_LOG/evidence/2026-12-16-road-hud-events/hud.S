    /* Extra fields at PAUSE.OUT +2944, after the original flip. */
    d 0x68068
    w 0x68060
    w 0x5954e
    d 0x6806e
    d 0x68072
    d 0x68076
    d 0x49dc5
    d 0x5266a
    d 0x4a0b8
    d 0x4a189
    xor eax,eax
    stosd

    /* Save the first frame crossing each light threshold. */
    mov eax,[ebx+LIGHTS]
    mov ecx,[ebx+light_slot]
    cmp ecx,7
    jae .Lpickup
    cmp eax,[ebx+thresholds+ecx*4]
    jg .Lpickup
    mov al,[ebx+names+ecx]
    inc dword ptr [ebx+light_slot]
    jmp .Llabel
.Lpickup:
    cmp dword ptr [ebx+step],-1
    jne .Lcollision
    cmp dword ptr [ebx+CARS+0x114],-1
    je .Lcollision
    mov ecx,[ebx+pickup_slot]
    cmp ecx,3
    jae .Lcollision
    inc dword ptr [ebx+pickup_slot]
    lea eax,[ecx+53]
    jmp .Llabel
.Lcollision:
    cmp dword ptr [ebx+contact_seen],0
    jne .Lreaction
    test dword ptr [ebx+CARS+0xcc],0x600000
    jz .Lreaction
    inc dword ptr [ebx+contact_seen]
    mov al,'T'
    jmp .Llabel
.Lreaction:
    cmp dword ptr [ebx+CARS+0xbc],0
    je .Lrelaxed
    mov ecx,[ebx+hit_slot]
    cmp ecx,3
    jae .Lnormal
    inc dword ptr [ebx+hit_slot]
    lea eax,[ecx+88]
    jmp .Llabel
.Lrelaxed:
    cmp dword ptr [ebx+hit_slot],3
    jne .Lnormal
    inc dword ptr [ebx+hit_slot]
    mov al,87
.Llabel:
    mov [edi-4],al
    mov [ebx+photo_name+3],al
    lea edx,[ebx+photo_name]
    call .Lpicture
.Lnormal:
    jmp .Lcount_hud
contact_seen: .long 0
light_slot: .long 0
pickup_slot: .long 0
hit_slot: .long 0
thresholds: .long 200,130,60,0,0,0,-70
names: .ascii "0123894"
.Lcount_hud:
