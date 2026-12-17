/* Observe the live OBJ list and player car around the call. No writes to game state. */
.text
.equ BOX_SIZE, 8 + 2*(64+CAR_SIZE)
.equ BOX_CAP, 256
.Lbox_before:
    cmp dword ptr [ebx + grid_line], -1
    je .Lbox_ret
    mov eax, [ebx + CARS + 0x24]
    sub eax, [ebx + approach]
    cmp eax, -96
    jl .Lbox_ret
    cmp eax, 96
    jg .Lbox_ret
    mov ecx, [ebx + box_count]
    cmp ecx, BOX_CAP
    jae .Lbox_ret
    imul edi, ecx, BOX_SIZE
    lea edi, [ebx + box_buffer + edi]
    emit FRAME
    cmp dword ptr [ebx + approach], 10500
    jb .Lbox_30
    movzx eax, word ptr [ebx + 0x684fe + 169*14]
    mov esi, [ebx + 0x67aa4 + 4*eax]
    jmp .Lbox_record
.Lbox_30:
    movzx eax, word ptr [ebx + 0x684fe + 160*14]
    mov esi, [ebx + 0x67aa4 + 4*eax]
    add esi, 64
.Lbox_record:
    mov eax, esi
    stosd
    mov [ebx + box_active], edi
    jmp .Lbox_copy
.Lbox_after:
    mov edi, [ebx + box_active]
    test edi, edi
    je .Lbox_ret
    mov esi, [edi-4]
    add edi, 64 + CAR_SIZE
    inc dword ptr [ebx + box_count]
    mov dword ptr [ebx + box_active], 0
.Lbox_copy:
    mov ecx, 16
    rep movsd
    lea esi, [ebx + CARS]
    mov ecx, CAR_SIZE/4
    rep movsd
.Lbox_ret:
    ret
.Lbox_flush:
    lea edx, [ebx + box_name]
    call .Lopen_output
    lea edx, [ebx + box_buffer]
    imul edi, [ebx + box_count], BOX_SIZE
    call .Lwrite_all
    jmp .Lclose_output
.balign 4
box_active: .long 0
box_count: .long 0
box_name: .asciz "C:\\BOX.OUT"
.balign 4
box_buffer: .space BOX_CAP*BOX_SIZE
