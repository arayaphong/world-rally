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
.ifdef AI_TRAP_FOLLOWUP
    cmp dword ptr [ebx + seed_speed], 3
    jne .Lai_steering
    cmp dword ptr [ebx + trap_left_until], -1
    jne .Ltrap_check_left
    movsx eax, word ptr [esi + 0x11a]
    cmp eax, 1
    jl .Lai_steering
    cmp eax, 6
    jg .Lai_steering
    mov eax, [ebx + FRAME]
    add eax, 10
    mov [ebx + trap_left_until], eax
.Ltrap_check_left:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + trap_left_until]
    jae .Lai_steering
    mov dword ptr [ebx + pressed], 5
    jmp .Lkeys
.Lai_steering:
.endif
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
.ifdef AI_QUEUE_FOLLOWUP
    cmp dword ptr [ebx + seed_speed], 3
    jne .Lqueue_done
    lea esi, [edi - QUEUE_ROW]
    cmp dword ptr [esi + 24], 35
    jne .Lqueue_issue_checkpoint
    cmp dword ptr [esi + 20], 35
    jne .Lqueue_checkpoint
.Lqueue_issue_checkpoint:
    cmp dword ptr [esi + 24], 0
    jge .Lqueue_progress
    cmp dword ptr [esi + 20], 0
    jl .Lqueue_progress
.ifdef AI_SECOND_USE
    inc dword ptr [ebx + ai_issued_count]
.endif
    jmp .Lqueue_checkpoint
.Lqueue_progress:
.ifdef AI_SECOND_USE
    mov eax, [esi + 8]
    cmp eax, 0
    jle .Lqueue_done
    cmp eax, [ebx + ai_next_delay_mark]
    jg .Lqueue_done
    sub dword ptr [ebx + ai_next_delay_mark], 100
.else
    jmp .Lqueue_done
.endif
.Lqueue_checkpoint:
    cmp dword ptr [ebx + ai_checkpoint_rows], 32
    jae .Lqueue_done
    imul edi, [ebx + ai_checkpoint_rows], QUEUE_ROW
    lea edi, [ebx + ai_checkpoints + edi]
    mov ecx, QUEUE_ROW / 4
    rep movsd
    inc dword ptr [ebx + ai_checkpoint_rows]
    lea edx, [ebx + ai_checkpoint_name]
    call .Lopen_output
    lea edx, [ebx + ai_checkpoints]
    imul edi, [ebx + ai_checkpoint_rows], QUEUE_ROW
    call .Lwrite_all
    call .Lclose_output
.endif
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
.ifdef AI_SECOND_USE
    call .Lai_dispatch_checkpoint
.endif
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

.ifdef AI_SECOND_USE
.Lai_dispatch_checkpoint:
    /* Persist the original dispatch record even when ROAD exits first. */
    mov [ebx + ai_dispatch_base], ebx
    lea edx, [ebx + ai_dispatch_checkpoint_name]
    call .Lopen_output
    lea edx, [ebx + ai_dispatch_base]
    mov ecx, 4
    call .Lwrite_chunk
    lea edx, [ebx + ai_dispatch]
    imul edi, [ebx + ai_dispatch_rows], DISPATCH_ROW
    call .Lwrite_all
    call .Lclose_output
    cmp dword ptr [ebx + ai_issued_count], 2
    jne .Ldispatch_checkpoint_done
    cmp dword ptr [ebx + ai_second_use], -1
    jne .Ldispatch_checkpoint_done
    mov edi, [ebx + ai_dispatch_after]
    cmp dword ptr [edi], -1
    jne .Ldispatch_checkpoint_done
    mov eax, [ebx + AI_SELECTOR]
    cmp eax, [edi - 64]
    jne .Ldispatch_checkpoint_done
    mov eax, [ebx + AI_CAR]
    cmp eax, [ebx + ai_dispatch_car]
    jne .Ldispatch_checkpoint_done
    mov eax, [ebx + FRAME]
    mov [ebx + ai_second_use], eax
.Ldispatch_checkpoint_done:
    ret
.endif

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
.ifdef AI_SECOND_USE
ai_picture_second: .asciz "C:\\AIUSE2.VGA"
ai_dispatch_checkpoint_name: .asciz "C:\\AIDISP.OUT"
.balign 4
ai_dispatch_base: .long 0
ai_second_use: .long -1
ai_issued_count: .long 0
ai_next_delay_mark: .long 700
.endif
.balign 4
ai_queue: .space CAPACITY * QUEUE_ROW
ai_dispatch: .space DISPATCH_CAP * DISPATCH_ROW

.ifdef AI_TRAP_FOLLOWUP
.equ TRAP_ID, 28
.equ TRAP_ROW, 24

.Lai_trap_before_contact:
    mov eax, [ebx + ai_first_use]
    cmp eax, -1
    je .Ltrap_contact_done
    cmp dword ptr [ebx + ai_object_id], TRAP_ID
    jne .Ltrap_contact_done
    cmp dword ptr [ebx + seed_speed], 3
    je .Ltrap_write_row
    mov edx, [ebx + FRAME]
    sub edx, eax
    cmp edx, 2
    je .Ltrap_place_first
    cmp edx, 3
    jne .Ltrap_write_row
    cmp dword ptr [ebx + seed_speed], 2
    jne .Ltrap_write_row
    cmp dword ptr [ebx + trap_first_placed], -1
    je .Ltrap_write_row
    jmp .Ltrap_place_second
.Ltrap_place_first:
    lea esi, [ebx + OBJECTS]
    cmp word ptr [esi], TRAP_ID
    jne .Ltrap_write_row
    mov eax, [esi + 6]
    mov [ebx + trap_distance], eax
    movsx eax, word ptr [esi + 2]
    sub eax, 400
    mov [ebx + trap_lateral], eax
    mov eax, [ebx + FRAME]
    mov [ebx + trap_first_placed], eax
    lea edi, [ebx + CARS + CAR_SIZE]
    call .Ltrap_car_pose
    cmp dword ptr [ebx + seed_speed], 1
    jne .Ltrap_write_row
.Ltrap_place_second:
    lea edi, [ebx + CARS + 2 * CAR_SIZE]
    call .Ltrap_car_pose
    mov eax, [ebx + FRAME]
    mov [ebx + trap_second_placed], eax
.Ltrap_write_row:
    cmp dword ptr [ebx + trap_rows], CAPACITY
    jae .Ltrap_contact_done
    imul edi, [ebx + trap_rows], TRAP_ROW
    lea edi, [ebx + trap_trace + edi]
    emit FRAME
    emit trap_first_placed
    emit trap_second_placed
    emit trap_left_until
    movzx eax, word ptr [ebx + OBJECTS]
    stosd
    movzx eax, word ptr [ebx + OBJECTS + 0x0a]
    stosd
    inc dword ptr [ebx + trap_rows]
.Ltrap_contact_done:
    ret

.Ltrap_car_pose:
    mov eax, [ebx + trap_distance]
    sub eax, 6
    mov [edi + 0x24], eax
    mov ecx, eax
    and ecx, 63
    sar eax, 6
    imul eax, eax, 14
    lea edx, [ebx + 0x684fe + eax]
    movsx eax, word ptr [edx + 2]
    movsx edx, word ptr [edx + 16]
    sub edx, eax
    imul edx, ecx
    shl edx, 10
    shl eax, 16
    add eax, edx
    mov [edi + 0x60], eax
    mov [edi + 0x70], eax
    mov eax, [ebx + trap_lateral]
    mov [edi + 0x44], eax
    xor eax, eax
    mov [edi + 0x28], eax
    mov [edi + 0x48], eax
    mov [edi + 0x4c], eax
    mov [edi + 0x64], eax
    mov [edi + 0x78], eax
    mov [edi + 0x7c], eax
    ret

.Lai_trap_flush:
    lea edx, [ebx + trap_trace_name]
    call .Lopen_output
    lea edx, [ebx + trap_trace]
    imul edi, [ebx + trap_rows], TRAP_ROW
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
trap_rows: .long 0
trap_distance: .long 0
trap_lateral: .long 0
trap_first_placed: .long -1
trap_second_placed: .long -1
trap_left_until: .long -1
trap_trace_name: .asciz "C:\\TRAP.OUT"
.balign 4
trap_trace: .space CAPACITY * TRAP_ROW
.endif

.ifdef AI_QUEUE_FOLLOWUP
.global observe_ai_queue_rank
.extern original_rank

observe_ai_queue_rank:
    pushfd
    pushad
    base
    cld
    mov eax, [ebx + AI_TIMER]
    cmp dword ptr [ebx + seed_speed], 3
    je .Lrepeat_eligible
    cmp eax, 0
    jl .Lstock_rank
    cmp eax, 15
    jg .Lstock_rank
    cmp dword ptr [ebx + seed_speed], 1
    jne .Lqueue_recovery
    mov dword ptr [ebx + ai_rank_first], 6
    jmp .Lstage_queue_rank
.Lqueue_recovery:
    cmp byte ptr [ebx + ai_recovery_staged], 0
    jne .Lstock_rank
    mov byte ptr [ebx + ai_recovery_staged], 1
    mov esi, [ebx + AI_CAR]
    or dword ptr [esi + 0xcc], 0x800000
    jmp .Lstock_rank
.Lrepeat_eligible:
    cmp dword ptr [ebx + LIGHTS], 0
    jg .Lstock_rank
    cmp dword ptr [ebx + AI_DELAY], 0
    jle .Lrepeat_place
    cmp dword ptr [ebx + ai_arm_frame], -1
    jne .Lstock_rank
.Lrepeat_place:
    mov dword ptr [ebx + ai_rank_first], 7
.Lstage_queue_rank:
    /* Temporarily control standings through position and lap only. Restore
       all seven poses before the original movement and contact routines. */
    lea esi, [ebx + CARS + CAR_SIZE]
    lea edi, [ebx + ai_rank_saved]
    mov edx, [ebx + CARS + 0x24]
    movzx ebp, word ptr [ebx + CARS + 0xa2]
    mov ecx, 1
.Lstage_queue_car:
    mov eax, [esi + 0x24]
    stosd
    movzx eax, word ptr [esi + 0xa2]
    stosd
    mov [esi + 0xa2], bp
    lea eax, [edx - 300]
    cmp ecx, [ebx + ai_rank_first]
    jne .Lqueue_pose
    lea eax, [edx + 300]
.Lqueue_pose:
    mov [esi + 0x24], eax
    add esi, CAR_SIZE
    inc ecx
    cmp ecx, 8
    jb .Lstage_queue_car
    mov byte ptr [ebx + ai_rank_restore], 1
.Lstock_rank:
    popad
    popfd
    call original_rank
    pushfd
    pushad
    base
    cmp byte ptr [ebx + ai_rank_restore], 0
    je .Lqueue_rank_done
    mov byte ptr [ebx + ai_rank_restore], 0
    lea esi, [ebx + CARS + CAR_SIZE]
    lea edi, [ebx + ai_rank_saved]
    mov ecx, 7
.Lrestore_queue_car:
    mov eax, [edi]
    mov [esi + 0x24], eax
    mov eax, [edi + 4]
    mov [esi + 0xa2], ax
    add esi, CAR_SIZE
    add edi, 8
    loop .Lrestore_queue_car
.Lqueue_rank_done:
    popad
    popfd
    ret

.balign 4
ai_rank_saved: .space 56
ai_rank_first: .long 7
ai_rank_restore: .byte 0
ai_recovery_staged: .byte 0
ai_checkpoint_name: .asciz "C:\\QUEUECHK.OUT"
.balign 4
ai_checkpoint_rows: .long 0
ai_checkpoints: .space 32 * QUEUE_ROW
.endif
