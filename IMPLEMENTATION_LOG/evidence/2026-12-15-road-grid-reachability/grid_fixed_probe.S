/* Inside ROAD's fixed-object loop, after all three overlap tests and before the effect.
   EBP is the player car, ESI is the object, EBX points to the matching box. */
.global observe_grid_fixed
.equ GRID_FIXED_RECORD, 48

observe_grid_fixed:
    pushfd
    pushad
    mov ecx, ebx
    base
    cld
    lea eax, [ebx + CARS]
    cmp ebp, eax
    jne .Lgrid_fixed_done
    cmp dword ptr [ebx + grid_started], -1
    je .Lgrid_fixed_done
    cmp dword ptr [ebx + grid_fixed_count], CAPACITY
    jae .Lgrid_fixed_done
    imul edi, [ebx + grid_fixed_count], GRID_FIXED_RECORD
    lea edi, [ebx + grid_fixed_records + edi]
    emit FRAME
    movzx eax, word ptr [ebx + 0x4ce74]
    stosd
    mov eax, [ebp + 0x24]
    stosd
    mov eax, [ebp + 0x44]
    stosd
    mov eax, [ebp + 0x2c]
    stosd
    mov eax, [ebp + 0xcc]
    stosd
    mov eax, [ebp + 0x24]
    and eax, -64
    add eax, [ebx + 0x4cd98]
    movzx edx, word ptr [esi + 6]
    add eax, edx
    stosd
    movsx eax, word ptr [esi + 2]
    sub eax, 400
    stosd
    movsx eax, word ptr [esi + 4]
    stosd
    movzx eax, word ptr [esi]
    stosd
    movsx eax, word ptr [ecx]
    stosd
    movsx eax, word ptr [ecx + 4]
    stosd
    inc dword ptr [ebx + grid_fixed_count]
.Lgrid_fixed_done:
    popad
    popfd
    bt dword ptr [ebp + 0xcc], 1
    ret

.Lgrid_fixed_flush:
    lea edx, [ebx + grid_fixed_name]
    call .Lopen_output
    lea edx, [ebx + grid_fixed_records]
    imul edi, [ebx + grid_fixed_count], GRID_FIXED_RECORD
    call .Lwrite_all
.ifdef GRID_SPECIAL_DESCRIPTORS
    call .Lclose_output
    lea edx, [ebx + grid_special_name]
    call .Lopen_output
    lea edx, [ebx + 0x295be]
    mov edi, GRID_SPECIAL_DESCRIPTORS * 36
    call .Lwrite_all
.endif
    jmp .Lclose_output

.balign 4
grid_fixed_count: .long 0
grid_fixed_name: .asciz "C:\\FIXED.OUT"
.ifdef GRID_SPECIAL_DESCRIPTORS
grid_special_name: .asciz "C:\\SPECIAL.OUT"
.endif
.balign 4
grid_fixed_records: .space CAPACITY * GRID_FIXED_RECORD
