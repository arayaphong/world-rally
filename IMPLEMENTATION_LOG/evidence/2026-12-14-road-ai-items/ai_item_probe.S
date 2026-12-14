/* Assembled after live_bonus_probe.S, with AI_EVENTS defined. */
.text
.global observe_ai_scheduler, observe_ai_dispatch
.extern original_opponents, original_powerup

.equ AI_DELAY, 0x5ca6c
.equ AI_PENDING, 0x5c56c
.equ AI_INDEX, 0x5c570
.equ AI_TIMER, 0x5c45d
.equ AI_CAR, 0x5c461
.equ AI_SELECTOR, 0x5c465
.equ RANK, 0x5c364
.equ QUEUE_ROW, 52
.equ DISPATCH_ROW, 128
.equ DISPATCH_CAP, 256

.Lai_drive:
    /* mode 0 leaves the player idle. mode 1 uses throttle and steers by lateral error. */
    cmp dword ptr [ebx + mode], 0
    je .Lkeys
    mov eax, [ebx + FRAME]
    sub eax, [ebx + go_frame]
    cmp eax, [ebx + delay_from_green]
    jb .Lkeys
    mov dword ptr [ebx + pressed], 1
    mov eax, [esi + 0x44]
    mov ecx, eax
    xchg ecx, [ebx + ai_last_lateral]
    sub ecx, eax
    neg ecx
    lea eax, [eax + ecx * 4]
    sub eax, [ebx + approach]
    cmp eax, 22
    jg .Lleft
    cmp eax, -22
    jl .Lright
    jmp .Lkeys

observe_ai_scheduler:
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx + ai_arm_frame], -1
    jne .Lqueue_before
    cmp dword ptr [ebx + delay_use], -1
    je .Lqueue_before
    cmp dword ptr [ebx + go_frame], -1
    je .Lqueue_before
    mov eax, [ebx + FRAME]
    mov edx, eax
    sub edx, [ebx + go_frame]
    cmp edx, [ebx + delay_use]
    jb .Lqueue_before
    mov [ebx + ai_arm_frame], eax
    mov dword ptr [ebx + AI_DELAY], 0
    mov eax, [ebx + launch_lane]
    cmp eax, -1
    je .Lqueue_before
    mov [ebx + AI_INDEX], eax
.Lqueue_before:
    mov eax, [ebx + AI_TIMER]
    mov [ebx + ai_prev_timer], eax
    mov eax, [ebx + AI_DELAY]
    mov [ebx + ai_prev_delay], eax
    popad
    popfd
    call original_opponents
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx + ai_queue_rows], CAPACITY
    jae .Lqueue_done
    imul edi, [ebx + ai_queue_rows], QUEUE_ROW
    lea edi, [ebx + ai_queue + edi]
    emit FRAME
    emit ai_prev_delay
    emit AI_DELAY
    emit AI_PENDING
    emit AI_INDEX
    emit ai_prev_timer
    emit AI_TIMER
    mov eax, [ebx + AI_CAR]
    sub eax, ebx
    stosd
    emit AI_SELECTOR
    lea esi, [ebx + RANK]
    xor ecx, ecx
    mov eax, [ebx + player]
    imul eax, eax, CAR_SIZE
    lea eax, [ebx + CARS + eax]
.Lrank:
    cmp eax, [esi]
    je .Lrank_found
    inc ecx
    add esi, 8
    cmp ecx, 8
    jb .Lrank
.Lrank_found:
    mov eax, ecx
    stosd
    xor eax, eax
    mov edx, -1
    test ecx, ecx
    jz .Lrank_done
    cmp ecx, 8
    jae .Lrank_done
    mov eax, [esi - 4]
    sub eax, [esi + 4]
    mov edx, [esi - 8]
    sub edx, ebx
.Lrank_done:
    stosd
    mov eax, edx
    stosd
    emit ai_arm_frame
    inc dword ptr [ebx + ai_queue_rows]
.Lqueue_done:
    popad
    popfd
    ret

observe_ai_dispatch:
    pushfd
    pushad
    base
    cld
    mov dword ptr [ebx + ai_dispatch_car], 0
    test dword ptr [esi + 0xcc], 1
    jnz .Ldispatch_call
    test dword ptr [esi + 0xcc], 0x10000
    jz .Ldispatch_call
    cmp dword ptr [ebx + ai_dispatch_rows], DISPATCH_CAP
    jae .Ldispatch_call
    cmp dword ptr [ebx + ai_dispatch_rows], 0
    jne .Ldispatch_snapshot
    mov eax, [ebx + frames_after_use]
    test eax, eax
    jz .Ltest_player_protection
    mov [esi + 0x10c], eax
.Ltest_player_protection:
    mov eax, [ebx + arrange_rivals]
    test eax, eax
    jz .Ldispatch_snapshot
    imul edx, [ebx + player], CAR_SIZE
    mov [ebx + CARS + edx + 0x11c], ax
.Ldispatch_snapshot:
    mov [ebx + ai_dispatch_car], esi
    imul edi, [ebx + ai_dispatch_rows], DISPATCH_ROW
    lea edi, [ebx + ai_dispatch + edi]
    emit FRAME
    mov eax, esi
    sub eax, ebx
    stosd
    car_emit 0x114
    car_emit 0xcc
    car_emit 0x10c
    car_emit 0x24
    car_emit 0x44
    car_emit 0x124
    movsx eax, word ptr [esi + 0x118]
    stosd
    movsx eax, word ptr [esi + 0x11c]
    stosd
    lea esi, [ebx + OBJECTS]
    mov ecx, 8
    rep movsd
    mov [ebx + ai_dispatch_after], edi
.Ldispatch_call:
    popad
    popfd
    call original_powerup
    pushfd
    pushad
    base
    cld
    mov esi, [ebx + ai_dispatch_car]
    test esi, esi
    jz .Ldispatch_done
    mov edi, [ebx + ai_dispatch_after]
    car_emit 0x114
    car_emit 0xcc
    car_emit 0x124
    movsx eax, word ptr [esi + 0x118]
    stosd
    movsx eax, word ptr [esi + 0x11c]
    stosd
    movzx eax, word ptr [ebx + 0x5294c]
    stosd
    lea esi, [ebx + OBJECTS]
    mov ecx, 8
    rep movsd
    inc dword ptr [ebx + ai_dispatch_rows]
    cmp dword ptr [ebx + ai_first_use], -1
    jne .Ldispatch_done
    mov eax, [ebx + FRAME]
    mov [ebx + ai_first_use], eax
    movzx eax, word ptr [ebx + OBJECTS]
    mov [ebx + ai_object_id], eax
.Ldispatch_done:
    popad
    popfd
    ret

.Lai_flush:
    lea edx, [ebx + ai_queue_name]
    call .Lopen_output
    lea edx, [ebx + ai_queue]
    imul edi, [ebx + ai_queue_rows], QUEUE_ROW
    call .Lwrite_all
    call .Lclose_output
    lea edx, [ebx + ai_dispatch_name]
    call .Lopen_output
    lea edx, [ebx + ai_dispatch]
    imul edi, [ebx + ai_dispatch_rows], DISPATCH_ROW
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
ai_arm_frame: .long -1
ai_prev_timer: .long 0
ai_prev_delay: .long 0
ai_queue_rows: .long 0
ai_dispatch_rows: .long 0
ai_dispatch_car: .long 0
ai_dispatch_after: .long 0
ai_last_lateral: .long 0
ai_first_use: .long -1
ai_object_id: .long -1
ai_queue_name: .asciz "C:\\AIQUEUE.OUT"
ai_dispatch_name: .asciz "C:\\AICALLS.OUT"
ai_picture: .asciz "C:\\AIUSE.VGA"
.balign 4
ai_queue: .space CAPACITY * QUEUE_ROW
ai_dispatch: .space DISPATCH_CAP * DISPATCH_ROW
