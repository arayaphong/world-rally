.intel_syntax noprefix
.code32
.text
.global observe_rank, observe_speed
.extern rank_entry, speed_entry

.equ FRAME, 0x6473c
.equ MODE, 0x481ce
.equ DATA_BASE, 0x155
.equ DEST, 0x665
.equ RANK, 0x6806c
.equ ICON, 0x4a0c0
.equ TICKS, 0x6806e
.equ FLASH, 0x49dc5
.equ BEST_STATE, 0x5bc13
.equ SPEED, 0x68068
.equ CREDIT, 0x2499c
.equ NEARBY_STATE, 0x5bc11
.equ CLOCK, 0x14200
.equ CAR_TABLE, 0x4f698
.equ CAR_BYTES, 0x148
.equ RANKING, 0x5c364
.equ VALUES_BYTES, 60
.equ HEADER_BYTES, 120

.macro enter
    pushfd
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro leave
    popad
    popfd
.endm

.macro step address, index, size=dword
    mov eax, [ebx + values + 4 * \index]
    .ifc \size,word
        mov [ebx + \address], ax
    .else
        .ifc \size,byte
            mov [ebx + \address], al
        .else
            mov [ebx + \address], eax
        .endif
    .endif
.endm

.macro emit address
    mov eax, [ebx + \address]
    stosd
.endm

.macro snapshot stage
    mov esi, esp
    mov ecx, \stage
    call .Lcapture
.endm

observe_rank:
    enter
    cmp dword ptr [ebx + FRAME], 65
    jne .Lpass_rank
    call .Lsetup
    call .Lseed
    /* Both draw routines overwrite incoming EAX. Start it at a known value. */
    mov dword ptr [esp + 28], 0
    snapshot 1
    leave
    call rank_entry
    enter
    snapshot 2
    leave
    ret
.Lpass_rank:
    leave
    jmp rank_entry

observe_speed:
    enter
    cmp word ptr [ebx + handle], 0xffff
    je .Lpass_speed
    call .Lseed
    mov dword ptr [esp + 28], 0
    snapshot 3
    leave
    call speed_entry
    enter
    snapshot 4
    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    mov dx, 0x3c9
    lea edi, [ebx + palette]
    mov ecx, 768
    rep insb
    lea edx, [ebx + palette]
    mov ecx, 768
    call .Lwrite
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lerror
    mov ax, 0x4c00
    jmp .Lexit
.Lpass_speed:
    leave
    jmp speed_entry

.Lsetup:
    lea edx, [ebx + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    lea edx, [ebx + values]
    push ebx
    movzx ebx, ax
    mov ecx, VALUES_BYTES
    mov ax, 0x3f00
    int 0x21
    jc .Lerror
    cmp ax, VALUES_BYTES
    jne .Lerror
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror

    step RANK, 0, word
    step ICON, 1, byte
    step TICKS, 2
    step TICKS + 4, 3
    step TICKS + 8, 4
    step FLASH, 5
    step BEST_STATE, 6, word
    step SPEED, 7
    step CREDIT, 8
    step NEARBY_STATE, 9, word
    step CLOCK, 11
    lea esi, [ebx + CAR_TABLE]
    lea edi, [ebx + RANKING]
    mov ecx, 8
.Lreset_ranks:
    mov [edi], esi
    mov dword ptr [edi + 4], 800
    and dword ptr [esi + 0xcc], -3
    mov dword ptr [esi + 0xe4], -1
    add esi, CAR_BYTES
    add edi, 8
    loop .Lreset_ranks
    or dword ptr [ebx + CAR_TABLE + 0xcc], 2
    step CAR_TABLE + 0xe4, 10
    mov dword ptr [ebx + RANKING + 4], 1000
    step RANKING + 12, 12
    step RANKING + 20, 13
    step RANKING + 28, 14
    mov dword ptr [ebx + 0x30ff4], 0
    mov dword ptr [ebx + CAR_TABLE + CAR_BYTES + 0x44], -300
    mov dword ptr [ebx + CAR_TABLE + 2 * CAR_BYTES + 0x44], 300
    mov word ptr [ebx + CAR_TABLE + CAR_BYTES + 0xb6], 0
    mov word ptr [ebx + CAR_TABLE + 2 * CAR_BYTES + 0xb6], 1
    lea edx, [ebx + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + handle], ax
    ret

.Lseed:
    call .Lframe_start
    mov edi, ebp
    cld
    mov ecx, 16000
    mov eax, 0x5aa53cc3
    rep stosd
    ret

.Lframe_start:
    mov ebp, [ebx + DEST]
    cmp byte ptr [ebx + MODE], 0
    jne 1f
    sub ebp, 640
1:
    ret

.Lcapture:
    cld
    lea edi, [ebx + header]
    mov eax, ecx
    stosd
    mov ecx, 8
    rep movsd
    emit FRAME
    movzx eax, byte ptr [ebx + MODE]
    stosd
    emit DATA_BASE
    mov eax, [ebx + DEST]
    add eax, [ebx + DATA_BASE]
    stosd
    mov eax, [ebx + 0x14389]
    sub eax, ebx
    stosd
    emit 0x1438d
    emit 0x14391
    emit FLASH
    emit 0x4a0b8
    emit TICKS
    emit TICKS + 4
    emit TICKS + 8
    movzx eax, word ptr [ebx + RANK]
    stosd
    emit SPEED
    emit CREDIT
    movzx eax, byte ptr [ebx + ICON]
    stosd
    movsx eax, word ptr [ebx + BEST_STATE]
    stosd
    movsx eax, word ptr [ebx + NEARBY_STATE]
    stosd
    emit CLOCK
    emit CAR_TABLE + 0xe4
    mov esi, [ebx + 0x684d8]
    movzx eax, word ptr [esi]
    stosd
    lea edx, [ebx + header]
    mov ecx, HEADER_BYTES
    call .Lwrite
    call .Lframe_start
    mov edx, ebp
    mov ecx, 32000
    call .Lwrite
    lea edx, [ebp + 32000]
    mov ecx, 32000
    jmp .Lwrite

.Lwrite:
    push ebx
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lerror
    cmp ax, cx
    jne .Lerror
    ret
.Lerror:
    mov ax, 0x4c7e
.Lexit:
    int 0x21
    hlt

.balign 4
header: .space HEADER_BYTES
palette: .space 768
values: .space VALUES_BYTES
handle: .word 0xffff
input_name: .asciz "C:\\RACEHUD.IN"
output_name: .asciz "C:\\RACEHUD.OUT"

.section .note.GNU-stack,"",@progbits
