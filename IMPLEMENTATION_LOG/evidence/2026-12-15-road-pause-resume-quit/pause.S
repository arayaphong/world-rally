.intel_syntax noprefix
.code32
.text
.global menu, drive, present, result
.extern begin_frame, cars, flip, writer
.equ CARS,0x4f698
.equ FRAME,0x6473c
.equ LIGHTS,0x593de
.equ PAUSED,0x59f80
.equ KEYS,0x5e3
.equ DELTA,0x14200
.equ ROW,2944
.equ LIMIT,1400

.macro d addr
    mov eax,[ebx+\addr]
    stosd
.endm
.macro w addr
    movzx eax,word ptr [ebx+\addr]
    stosd
.endm
.macro b addr
    movzx eax,byte ptr [ebx+\addr]
    stosd
.endm

menu:
    call begin_frame
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+count],LIMIT
    jae .Lerror
    cmp dword ptr [ebx+count],0
    jne .Lplan
    lea edx,[ebx+input_name]
    mov ax,0x3d00
    int 0x21
    jc .Lerror
    lea edx,[ebx+threshold]
    push ebx
    movzx ebx,ax
    mov ecx,1032
    mov ax,0x3f00
    int 0x21
    jc .Lerror
    cmp ax,1032
    jne .Lerror
    mov ax,0x3e00
    int 0x21
    pop ebx
.Lplan:
    lea esi,[ebx+CARS]
    xor edx,edx
    mov dword ptr [ebx+updated],0
    mov dword ptr [ebx+buttons],0
    mov eax,[ebx+step]
    cmp eax,-1
    jne .Ladvance
    mov ecx,[ebx+threshold]
    test ecx,ecx
    jns .Lrunning
    cmp dword ptr [ebx+0x30fc0],0x20000
    ja .Linput
    cmp ecx,-1
    jne .Lforce
    /* Press Esc every frame from the red light until it is accepted. */
    cmp dword ptr [ebx+LIGHTS],-70
    jle .Ladvance
    mov edx,1
    jmp .Linput
.Lforce:
    mov [ebx+LIGHTS],ecx
    jmp .Ladvance
.Lrunning:
    cmp dword ptr [esi+0xd4],ecx
    jb .Linput
    mov ecx,[ebx+item]
    cmp ecx,-1
    je .Ladvance
    cmp ecx,-2
    jne .Lnormal_item
    /* Keep a queue and a player cooldown active across this pause. */
    mov dword ptr [ebx+0x5c45d],35
    lea ecx,[esi+328]
    mov [ebx+0x5c461],ecx
    mov dword ptr [ebx+0x5c465],2
    mov dword ptr [esi+0x114],2
    mov dword ptr [esi+0x10c],45
    jmp .Ladvance
.Lnormal_item:
    mov [esi+0x114],ecx
    mov dword ptr [esi+0x10c],0
.Ladvance:
    inc eax
    mov [ebx+step],eax
    cmp eax,512
    jae .Linput
    movzx edx,word ptr [ebx+program+eax*2]
.Linput:
    mov [ebx+command],edx
    bt edx,0
    setc byte ptr [ebx+KEYS+1]
    bt edx,1
    setc byte ptr [ebx+KEYS+0x48]
    bt edx,2
    setc byte ptr [ebx+KEYS+0x50]
    bt edx,3
    setc byte ptr [ebx+KEYS+0x1c]
    movzx eax,byte ptr [ebx+0x52914+5]
    bt edx,4
    setc byte ptr [ebx+KEYS+eax]
    imul edi,[ebx+count],ROW
    lea edi,[ebx+records+edi]
    d FRAME
    d step
    d command
    d LIGHTS
    d DELTA
    d PAUSED
    d 0x59f7c
    d 0x6805c
    popad
    popfd
    ret

drive:
    pushfd
    pushad
    base
    mov dword ptr [ebx+updated],1
    xor eax,eax
    cmp dword ptr [ebx+LIGHTS],0
    jg .Lbuttons
    inc eax
    test byte ptr [ebx+command],16
    jz .Lbuttons
    or eax,32
.Lbuttons:
    mov [ebx+buttons],eax
    xor ecx,ecx
.Lkey:
    movzx edx,byte ptr [ebx+0x52914+ecx]
    bt eax,ecx
    setc byte ptr [ebx+KEYS+edx]
    inc ecx
    cmp ecx,6
    jb .Lkey
    popad
    popfd
    jmp cars

present:
    call flip
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+count],LIMIT
    jae .Lerror
    imul edi,[ebx+count],ROW
    lea edi,[ebx+records+edi+32]
    d DELTA
    d PAUSED
    d 0x59f7c
    d 0x59f78
    b 0x59e78
    b 0x59e77
    b 0x59cd0
    w 0x59552
    d 0x593e2
    d 0x6805c
    d LIGHTS
    d updated
    d buttons
    d 0x5c45d
    d 0x5c461
    d 0x5c465
    d 0x5ca6c
    d 0x5c56c
    d 0x5c570
    d 0x5294c
    w 0x529ca
    d 0x4cea2
    w 0x6806c
    d 0x30fc0
    lea esi,[ebx+CARS]
    mov ecx,8*328/4
    rep movsd
    lea esi,[ebx+0x5c364]
    mov ecx,192/4
    rep movsd
    inc dword ptr [ebx+count]
    mov al,[ebx+command+1]
    test al,al
    jz .Ldone
    mov [ebx+photo_name+3],al
    lea edx,[ebx+photo_name]
    call .Lpicture
.Ldone:
    popad
    popfd
    ret

result:
    pushfd
    pushad
    base
    lea edx,[ebx+before_name]
    call .Lblock
    popad
    popfd
    call writer
    pushfd
    pushad
    base
    lea edx,[ebx+road_name]
    call .Lblock
    lea edx,[ebx+trace_name]
    call .Lopen_output
    lea edx,[ebx+records]
    imul edi,[ebx+count],ROW
    call .Lwrite_all
    call .Lclose_output
    popad
    popfd
    ret
.Lblock:
    call .Lopen_output
    mov edx,0xafa00
    sub edx,[ebx+0x155]
    mov ecx,219
    call .Lwrite_chunk
    jmp .Lclose_output

input_name: .asciz "C:\\PLAN.BIN"
photo_name: .asciz "C:\\X.VGA"
before_name: .asciz "C:\\PRIOR.BIN"
road_name: .asciz "C:\\ROAD.OUT"
trace_name: .asciz "C:\\PAUSE.OUT"
.balign 4
threshold: .long 0
item: .long 0
program: .space 1024
step: .long -1
command: .long 0
buttons: .long 0
updated: .long 0
count: .long 0
records: .space ROW*LIMIT
