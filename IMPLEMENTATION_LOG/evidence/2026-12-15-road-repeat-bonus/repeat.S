.text
/* In the player's fixed-hit hook, ESI is the actual object, EBP the car.
   Record all type-8 hits, including those that do not award an item. */
.equ REPEAT_SIZE, 24 + 2*CAR_SIZE
.equ REPEAT_CAP, 256
.Lrepeat_before:
    movzx eax, word ptr [ebx + 0x4ce74]
    shr eax, 12
    cmp eax, 8
    jne .Lrepeat_ret
    mov edi, [ebx + repeat_count]
    cmp edi, REPEAT_CAP
    jae .Lrepeat_ret
    imul edi, REPEAT_SIZE
    lea edi, [ebx + repeat_data + edi]
    emit FRAME
    mov eax, esi
    stosd
    xor edx, edx
    cmp [ebp + 0x110], esi
    setz dl
    cmp dword ptr [ebp + 0x114], -1
    je .Lrepeat_empty
    add edx, 2
.Lrepeat_empty:
    mov [ebx + repeat_photo], edx
    movsd
    movsd
    mov [ebx + repeat_active], edi
    jmp .Lrepeat_copy
.Lrepeat_after:
    mov edi, [ebx + repeat_active]
    test edi, edi
    jz .Lrepeat_ret
    add edi, 4+CAR_SIZE
    mov dword ptr [ebx + repeat_active], 0
    inc dword ptr [ebx + repeat_count]
.Lrepeat_copy:
    emit 0x4cea2
    lea esi, [ebx + CARS]
    mov ecx, CAR_SIZE/4
    rep movsd
.Lrepeat_ret:
    ret

.Lrepeat_present:
    mov ecx, [ebx + repeat_photo]
    cmp ecx, 3
    ja .Lrepeat_ret
    mov dword ptr [ebx + repeat_photo], -1
    bts [ebx + repeat_saved], ecx
    jc .Lrepeat_ret
    imul ecx, 16
    lea edx, [ebx + repeat_names + ecx]
    jmp .Lpicture

.Lrepeat_flush:
    lea edx, [ebx + repeat_file]
    call .Lopen_output
    lea edx, [ebx + repeat_data]
    imul edi, [ebx + repeat_count], REPEAT_SIZE
    call .Lwrite_all
    jmp .Lclose_output
.balign 4
repeat_active: .long 0
repeat_count: .long 0
repeat_saved: .long 0
repeat_photo: .long -1
repeat_file: .asciz "C:\\TOUCHES.OUT"
.balign 16
repeat_names: .asciz "C:\\FRESH.VGA"
.balign 16
.asciz "C:\\EMPTY.VGA"
.balign 16
.asciz "C:\\FULL.VGA"
.balign 16
.asciz "C:\\HELD.VGA"
.balign 4
repeat_data: .space REPEAT_SIZE*REPEAT_CAP
