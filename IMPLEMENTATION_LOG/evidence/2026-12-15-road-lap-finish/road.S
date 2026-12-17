.intel_syntax noprefix
.code32
.text
.global drive, before_wrap, rank_written, sample, present, result
.extern cars, contacts, flip, writer
.equ CARS, 0x4f698
.equ FRAME, 0x6473c
.equ TRACK_START, 0x684fe
.equ KEYMAP, 0x52914
.equ KEYS, 0x5e3
.equ ROW, 368
.equ LIMIT, 22000
.macro base
    call 1f
1:  pop ebx
    sub ebx, offset 1b
.endm
.macro put addr
    mov eax, [ebx + \addr]
    stosd
.endm
.macro wordval addr
    movzx eax, word ptr [ebx + \addr]
    stosd
.endm
.macro car addr
    mov eax, [esi + \addr]
    stosd
.endm
drive:
    pushfd
    pushad
    base
    lea esi, [ebx+CARS]
    mov dword ptr [ebx+pressed], 0
    cmp dword ptr [ebx+0x593de], 0
    jg .Lkeys
    cmp dword ptr [ebx+FRAME], WAIT_UNTIL
    jb .Lkeys
    mov dword ptr [ebx+pressed], 1
    mov edi, [esi+0x24]
    shr edi, 6
    xor ecx, ecx
    cmp word ptr [esi+0xa2], 0
    je .Lgrid_steer
    mov ecx, LANE
    cmp dword ptr [esi+0x114], 2
    jne .Lgrid_steer
    or dword ptr [ebx+pressed], 32
/* STEER */
.Lright:
    or dword ptr [ebx+pressed], 8
    jmp .Lkeys
.Lleft:
    or dword ptr [ebx+pressed], 4
.Lkeys:
    mov eax, [ebx+pressed]
    xor ecx, ecx
.Lkey:
    movzx edx, byte ptr [ebx+KEYMAP+ecx]
    bt eax, ecx
    setc byte ptr [ebx+KEYS+edx]
    inc ecx
    cmp ecx, 6
    jb .Lkey
    popad
    popfd
    jmp cars

/* LE 51ad8. Execute the displaced arithmetic and compare, keeping their flags. */
before_wrap:
    imul eax, eax, 64
    pushad
    base
    mov [ebx+road_length], eax
    mov eax, esi
    sub eax, ebx
    sub eax, CARS
    xor edx, edx
    mov ecx, 0x148
    div ecx
    cmp eax, 8
    jae .Lerror
    mov edx, [esi+0x24]
    mov [ebx+raw_distance+eax*4], edx
    bts [ebx+updated], eax
    popad
    cmp dword ptr [esi+0x24], eax
    ret

rank_written:
    mov dword ptr [esi+0xe4], eax
    pushfd
    pushad
    base
    mov eax, esi
    sub eax, ebx
    sub eax, CARS
    xor edx, edx
    mov ecx, 0x148
    div ecx
    cmp eax, 8
    jae .Lerror
    inc dword ptr [ebx+rank_writes+eax*4]
    popad
    popfd
    ret

sample:
    call contacts
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+count], LIMIT
    jae .Loverflow
    imul edi, [ebx+count], ROW
    lea edi, [ebx+records+edi]
    put FRAME
    put 0x14200
    put 0x593de
    put pressed
    put road_length
    wordval 0x5954e
    wordval 0x59552
    wordval 0x6806c
    put 0x49dc5
    put 0x5266a
    put updated
    put 0x6805c
    lea esi, [ebx+CARS]
    xor ecx, ecx
.Lcar:
    mov eax, [ebx+raw_distance+ecx*4]
    stosd
    car 0x24
    car 0x2c
    movzx eax, word ptr [esi+0xa2]
    stosd
    car 0xd4
    car 0xd8
    car 0xe0
    car 0xe4
    car 0xcc
    mov eax, [ebx+rank_writes+ecx*4]
    stosd
    add esi, 0x148
    inc ecx
    cmp ecx, 8
    jb .Lcar
    mov dword ptr [ebx+updated],0
    inc dword ptr [ebx+count]
    popad
    popfd
    ret
.Loverflow:
    call .Ldump
    jmp .Lerror

present:
    call flip
    pushfd
    pushad
    base
    cld
    movzx eax, word ptr [ebx+CARS+0xa2]
    cmp eax, [ebx+previous]
    je .Lcheck_end
    cmp eax,9
    ja .Lcheck_end
    mov [ebx+previous], eax
    add al, 48
    mov [ebx+lap_name+6], al
    lea edx, [ebx+lap_name]
    call .Lpicture
.Lcheck_end:
    cmp word ptr [ebx+0x59552],0
    je .Lresume
    mov eax, [ebx+0x14200]
    add [ebx+end_ticks],eax
    cmp dword ptr [ebx+end_ticks],48
    jb .Lresume
    cmp dword ptr [ebx+end_frame],-1
    jne .Lresume
    mov eax, [ebx+FRAME]
    mov [ebx+end_frame],eax
    lea edx, [ebx+end_name]
    call .Lpicture
.Lresume:
    popad
    popfd
    ret

result:
    call writer
    pushfd
    pushad
    base
    cld
    lea edx, [ebx+vga_name]
    call .Lopen_output
    mov edx, 0xafa00
    sub edx,[ebx+0x155]
    mov ecx,219
    call .Lwrite_chunk
    call .Lclose_output
    lea edx, [ebx+cars_name]
    call .Lopen_output
    lea edx,[ebx+CARS]
    mov ecx,8*0x148
    call .Lwrite_chunk
    lea edx,[ebx+0x5c364]
    mov ecx,192
    call .Lwrite_chunk
    call .Lclose_output
    call .Ldump
    popad
    popfd
    ret
.Ldump:
    mov [ebx+image_base],ebx
    lea edx, [ebx+race_name]
    call .Lopen_output
    lea edx, [ebx+image_base]
    imul edi,[ebx+count],ROW
    add edi,12
    call .Lwrite_all
    jmp .Lclose_output

lap_name: .asciz "C:\\LAP0.VGA"
end_name: .asciz "C:\\END.VGA"
vga_name: .asciz "C:\\ROAD.OUT"
cars_name: .asciz "C:\\CARS.OUT"
race_name: .asciz "C:\\RACE.OUT"
.balign 4
previous: .long -1
end_ticks: .long 0
pressed: .long 0
road_length: .long 0
updated: .long 0
raw_distance: .space 32
rank_writes: .space 32
image_base: .long 0
end_frame: .long -1
count: .long 0
records: .space ROW*LIMIT
