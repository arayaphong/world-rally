/* Observe the player's original item command at LE 501d1. */
.text
.global record_use
.extern original_powerup
.equ USE_BLOCK, CAR_SIZE + 256*32
.equ USE_SIZE, 8 + 2*USE_BLOCK

.Lrefill_keys:
    cmp dword ptr [ebx + grid_started], -1
    je .Lrefill_ret
    mov eax, [ebx + FRAME]
    sub eax, [ebx + grid_started]
    movzx ecx, word ptr [ebx + grid_route + 215*4]
    cmp eax, ecx
    jae .Lrefill_drive
    mov dword ptr [ebx + pressed], 0
    ret
.Lrefill_drive:
    cmp dword ptr [ebx + grid_line], -1
    je .Lrefill_ret
    cmp dword ptr [ebx + fired], 0
    jne .Lrefill_ret
    movzx eax, word ptr [ebx + grid_route + 235*4]
    cmp [ebx + CARS + 0x24], eax
    jb .Lrefill_ret
    cmp dword ptr [ebx + CARS + 0x114], -1
    je .Lrefill_ret
    mov dword ptr [ebx + fired], 1
    or dword ptr [ebx + pressed], 32
.Lrefill_ret:
    ret

record_use:
    pushfd
    pushad
    base
    cld
    lea eax, [ebx + CARS]
    cmp esi, eax
    jne .Lrun_dispatch
    test dword ptr [ebx + pressed], 32
    jz .Lrun_dispatch
    mov dword ptr [ebx + use_active], 1
    lea edi, [ebx + use_data]
    emit FRAME
    emit DELTA
    call .Luse_copy
.Lrun_dispatch:
    popad
    popfd
    call original_powerup
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx + use_active], 0
    je .Ldispatch_done
    mov dword ptr [ebx + use_active], 0
    lea edi, [ebx + use_data + 8 + USE_BLOCK]
    call .Luse_copy
.Ldispatch_done:
    popad
    popfd
    ret
.Luse_copy:
    lea esi, [ebx + CARS]
    mov ecx, CAR_SIZE/4
    rep movsd
    lea esi, [ebx + OBJECTS]
    mov ecx, 256*8
    rep movsd
    ret

.Luse_present:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + use_data]
    jne .Lrefill_ret
    lea edx, [ebx + used_name]
    jmp .Lpicture
.Luse_flush:
    lea edx, [ebx + use_file]
    call .Lopen_output
    lea edx, [ebx + use_data]
    mov edi, USE_SIZE
    call .Lwrite_all
    jmp .Lclose_output
.balign 4
fired: .long 0
use_active: .long 0
used_name: .asciz "C:\\USED.VGA"
use_file: .asciz "C:\\DISPATCH.OUT"
.balign 4
use_data: .long -1
.space USE_SIZE-4
