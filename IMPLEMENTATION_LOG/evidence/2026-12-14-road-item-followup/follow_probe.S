/* Linked after live_bonus_probe.S in a disposable Scotland ROAD. */
.text
.global follow_rank, follow_dispatch, follow_pair
.extern original_rank, original_powerup, original_pair

.equ DRAW_INDEX, 0x4cea2
.equ RANK_WORD, 0x6806c
.equ BURST_COUNT, 0x52f0d
.equ BOOST_STACK, 2
.equ BOOST_RECOVERY, 3
.equ COOLDOWN, 4
.equ BURST, 5
.equ BOOST_WALL, 6
.equ SHIELD_SOLO, 7
.equ SHIELD_BOTH, 8
.equ BOOST_DOUBLE, 9
.equ REAR_SEAM, 10
.equ DUAL_USE, 11
.equ REAR_SEAM_SAME, 12
.equ COOLDOWN_TAP, 13
.equ COOLDOWN_CROSS, 14
.equ SECOND_RANK, 1
.equ CALL_BYTES, 88
.equ ROW_BYTES, 40
.equ MAX_CALLS, 32
.equ PAIR_BYTES, 152

/* Play one staged approach. Let the original lap routine compute either rank
   from temporary standings, then restore the poses before driving and contact. */
follow_rank:
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx + seeded_frame], -1
    je .Lfollow_run_rank
    cmp dword ptr [ebx + pickup_frame], -1
    jne .Lfollow_after_pickup
    mov eax, [ebx + draw_predecessor]
    mov [ebx + DRAW_INDEX], eax
    lea esi, [ebx + CARS]
    mov eax, [esi + 0x24]
    movzx edx, word ptr [esi + 0xa2]
    add esi, CAR_SIZE
    lea edi, [ebx + saved_poses]
    mov ecx, 7
.Lfollow_stage_standing:
    push eax
    mov eax, [esi + 0x24]
    stosd
    movzx eax, word ptr [esi + 0xa2]
    stosd
    pop eax
    mov [esi + 0xa2], dx
    mov [esi + 0x24], eax
    sub dword ptr [esi + 0x24], 256
    cmp ecx, 1
    jne .Lfollow_stage_next
    cmp dword ptr [ebx + follow_case], SECOND_RANK
    jne .Lfollow_stage_next
    add dword ptr [esi + 0x24], 768
.Lfollow_stage_next:
    add esi, CAR_SIZE
    loop .Lfollow_stage_standing
    mov byte ptr [ebx + restore_poses], 1
    jmp .Lfollow_run_rank
.Lfollow_after_pickup:
    lea esi, [ebx + CARS]
    cmp dword ptr [ebx + follow_case], COOLDOWN_CROSS
    jne .Lfollow_first_tick
    cmp dword ptr [ebx + cooldown_cross_frame], -1
    jne .Lfollow_run_rank
    cmp dword ptr [ebx + DELTA], 2
    jb .Lfollow_run_rank
    mov dword ptr [esi + 0x10c], 1
    mov eax, [ebx + FRAME]
    mov [ebx + cooldown_cross_frame], eax
    jmp .Lfollow_run_rank
.Lfollow_first_tick:
    mov eax, [ebx + FRAME]
    sub eax, [ebx + pickup_frame]
    cmp eax, 1
    jne .Lfollow_later
    cmp dword ptr [ebx + follow_case], COOLDOWN
    je .Lfollow_seed_cooldown
    cmp dword ptr [ebx + follow_case], COOLDOWN_TAP
    jne .Lfollow_later
.Lfollow_seed_cooldown:
    mov dword ptr [esi + 0x10c], 16
.Lfollow_later:
    cmp dword ptr [ebx + follow_case], BURST
    jne .Lfollow_check_recovery
    mov eax, [ebx + next_burst]
    cmp eax, [ebx + FRAME]
    jne .Lfollow_run_rank
    cmp dword ptr [ebx + attempts], 5
    jae .Lfollow_run_rank
    cmp dword ptr [esi + 0x114], -1
    jne .Lfollow_run_rank
    mov dword ptr [esi + 0x114], 6
    jmp .Lfollow_run_rank
.Lfollow_check_recovery:
    cmp dword ptr [ebx + follow_case], BOOST_RECOVERY
    jne .Lfollow_run_rank
    cmp dword ptr [ebx + consumed_frame], -1
    je .Lfollow_run_rank
    mov eax, [ebx + FRAME]
    sub eax, [ebx + consumed_frame]
    cmp eax, 8
    jne .Lfollow_run_rank
    or dword ptr [esi + 0xcc], 0x800000
    mov eax, [ebx + FRAME]
    mov [ebx + recovery_frame], eax
.Lfollow_run_rank:
    popad
    popfd
    call original_rank
    pushfd
    pushad
    base
    cmp byte ptr [ebx + restore_poses], 0
    je .Lfollow_rank_done
    mov byte ptr [ebx + restore_poses], 0
    lea esi, [ebx + CARS + CAR_SIZE]
    lea edi, [ebx + saved_poses]
    mov ecx, 7
.Lfollow_restore_one:
    mov eax, [edi]
    mov [esi + 0x24], eax
    mov eax, [edi + 4]
    mov [esi + 0xa2], ax
    add edi, 8
    add esi, CAR_SIZE
    loop .Lfollow_restore_one
.Lfollow_rank_done:
    popad
    popfd
    ret

.Lfollow_keys:
    cmp dword ptr [ebx + pickup_frame], -1
    je .Lfollow_keys_done
    cmp dword ptr [ebx + follow_case], COOLDOWN_CROSS
    jne .Lfollow_tap_keys
    cmp dword ptr [ebx + cooldown_cross_frame], -1
    jne .Lfollow_keys_done
    jmp .Lfollow_release
.Lfollow_tap_keys:
    cmp dword ptr [ebx + follow_case], COOLDOWN_TAP
    jne .Lfollow_keys_done
    mov eax, [ebx + FRAME]
    sub eax, [ebx + pickup_frame]
    cmp eax, 1
    je .Lfollow_keys_done
    cmp eax, 24
    je .Lfollow_keys_done
.Lfollow_release:
    and dword ptr [ebx + pressed], -33
.Lfollow_keys_done:
    ret

follow_dispatch:
    pushfd
    pushad
    base
    cld
    mov byte ptr [ebx + follow_in_call], 0
    lea eax, [ebx + CARS]
    cmp esi, eax
    jne .Lfollow_other_call
    cmp dword ptr [ebx + pickup_frame], -1
    je .Lfollow_run_dispatch
    cmp dword ptr [esi + 0x114], -1
    je .Lfollow_run_dispatch
    cmp dword ptr [ebx + follow_calls], MAX_CALLS
    jae .Lfollow_run_dispatch
    cmp dword ptr [ebx + follow_case], REAR_SEAM
    je .Lfollow_seam_launch
    cmp dword ptr [ebx + follow_case], REAR_SEAM_SAME
    jne .Lfollow_consider_stack
.Lfollow_seam_launch:
    cmp dword ptr [esi + 0x114], 0
    jne .Lfollow_consider_stack
    test dword ptr [esi + 0xcc], 0x10000
    jz .Lfollow_consider_stack
    xor eax, eax
    cmp dword ptr [ebx + follow_case], REAR_SEAM
    sete al
    mov [esi + 0x24], eax
    mov dword ptr [esi + 0x44], 0
    call .Lfollow_set_ground
.Lfollow_consider_stack:
    cmp dword ptr [ebx + attempts], 0
    jne .Lfollow_call_before
    cmp dword ptr [ebx + follow_case], BOOST_STACK
    jne .Lfollow_call_before
    cmp dword ptr [esi + 0x114], 2
    jne .Lfollow_call_before
    test dword ptr [esi + 0xcc], 0x10000
    jz .Lfollow_call_before
    mov word ptr [esi + 0x118], 120
.Lfollow_call_before:
    mov byte ptr [ebx + follow_in_call], 1
    imul edi, [ebx + follow_calls], CALL_BYTES
    lea edi, [ebx + follow_call_rows + edi]
    mov [ebx + follow_current_call], edi
    emit FRAME
    emit DELTA
    call .Lfollow_call_values
    jmp .Lfollow_run_dispatch
.Lfollow_other_call:
    cmp dword ptr [ebx + follow_case], DUAL_USE
    je .Lfollow_simultaneous
    cmp dword ptr [ebx + follow_case], SHIELD_BOTH
    jne .Lfollow_run_dispatch
    lea eax, [ebx + CARS + CAR_SIZE]
    cmp esi, eax
    jne .Lfollow_run_dispatch
    cmp dword ptr [ebx + consumed_frame], -1
    je .Lfollow_run_dispatch
    mov eax, [ebx + FRAME]
    sub eax, [ebx + consumed_frame]
    cmp eax, 6
    jne .Lfollow_run_dispatch
    mov dword ptr [esi + 0x114], 5
    or dword ptr [esi + 0xcc], 0x10000
    jmp .Lfollow_run_dispatch
.Lfollow_simultaneous:
    lea eax, [ebx + CARS + CAR_SIZE]
    cmp esi, eax
    jne .Lfollow_run_dispatch
    cmp dword ptr [ebx + attempts], 1
    jne .Lfollow_run_dispatch
    mov eax, [ebx + FRAME]
    add eax, [ebx + burst_spacing]
    cmp eax, [ebx + next_burst]
    jne .Lfollow_run_dispatch
    mov eax, [ebx + CARS + 0x24]
    mov [esi + 0x24], eax
    mov eax, [ebx + CARS + 0x44]
    mov [esi + 0x44], eax
    mov dword ptr [esi + 0x2c], 0x52000
    call .Lfollow_set_ground
    mov dword ptr [esi + 0x114], 0
    or dword ptr [esi + 0xcc], 0x10000
.Lfollow_run_dispatch:
    popad
    popfd
    call original_powerup
    pushfd
    pushad
    base
    cld
    cmp byte ptr [ebx + follow_in_call], 0
    je .Lfollow_dispatch_done
    mov edi, [ebx + follow_current_call]
    add edi, 48
    lea esi, [ebx + CARS]
    call .Lfollow_call_values
    inc dword ptr [ebx + follow_calls]
    cmp dword ptr [esi + 0x114], -1
    jne .Lfollow_dispatch_done
    inc dword ptr [ebx + attempts]
    mov eax, [ebx + FRAME]
    add eax, [ebx + burst_spacing]
    mov [ebx + next_burst], eax
.Lfollow_dispatch_done:
    popad
    popfd
    ret

.Lfollow_call_values:
    car_emit 0x114
    car_emit 0x10c
    car_emit 0xcc
    car_emit 0x2c
    movsx eax, word ptr [esi + 0x118]
    stosd
    movsx eax, word ptr [esi + 0x11a]
    stosd
    movsx eax, word ptr [esi + 0x11c]
    stosd
    movzx eax, word ptr [ebx + BURST_COUNT]
    stosd
    call .Lfollow_count_pool
    mov eax, edx
    stosd
    mov eax, ecx
    stosd
    ret

.Lfollow_before_contact:
    cmp dword ptr [ebx + consumed_frame], -1
    je .Lfollow_before_done
    mov eax, [ebx + FRAME]
    sub eax, [ebx + consumed_frame]
    cmp dword ptr [ebx + follow_case], REAR_SEAM
    je .Lfollow_rear_at_seam
    cmp dword ptr [ebx + follow_case], REAR_SEAM_SAME
    je .Lfollow_rear_at_seam
    cmp eax, 8
    jne .Lfollow_before_done
    lea esi, [ebx + CARS]
    cmp dword ptr [ebx + follow_case], BOOST_DOUBLE
    je .Lfollow_second_box
    cmp dword ptr [ebx + follow_case], BOOST_WALL
    jne .Lfollow_before_done
    /* COURSE LEVEL00, row 11. Keep the already boosted speed. */
    mov dword ptr [esi + 0x24], 712
    mov dword ptr [esi + 0x44], 500
    mov eax, [ebx + FRAME]
    inc eax
    mov [ebx + recovery_frame], eax
    jmp .Lfollow_set_ground
.Lfollow_second_box:
    cmp word ptr [ebx + BONUS_COUNT], 2
    jb .Lfollow_before_done
    mov edx, [ebx + BONUS_TABLE + 8]
    movsx eax, word ptr [edx + 2]
    sub eax, 400
    mov [esi + 0x44], eax
    mov dword ptr [esi + 0x24], 8985
    mov dword ptr [ebx + DRAW_INDEX], 15
    jmp .Lfollow_set_ground
.Lfollow_rear_at_seam:
    cmp eax, 2
    jne .Lfollow_before_done
    cmp word ptr [ebx + OBJECTS], 19
    jne .Lfollow_before_done
    lea esi, [ebx + CARS + CAR_SIZE]
    mov eax, [ebx + 0x684f6]
    lea edx, [ebx + 0x684fe]
    sub eax, edx
    xor edx, edx
    mov ecx, 14
    div ecx
    shl eax, 6
    sub eax, 6
    mov [esi + 0x24], eax
    movsx eax, word ptr [ebx + OBJECTS + 2]
    sub eax, 400
    mov [esi + 0x44], eax
    call .Lfollow_set_ground
    lea esi, [ebx + CARS + 2 * CAR_SIZE]
    xor eax, eax
    cmp dword ptr [ebx + follow_case], REAR_SEAM
    je .Lfollow_rear_second
    mov eax, [esi + 0x24 - CAR_SIZE]
    sub eax, 4
.Lfollow_rear_second:
    mov [esi + 0x24], eax
    mov eax, [esi + 0x44 - CAR_SIZE]
    mov [esi + 0x44], eax
.Lfollow_set_ground:
    mov eax, [esi + 0x24]
    mov ecx, eax
    and ecx, 63
    sar eax, 6
    imul eax, eax, 14
    lea edx, [ebx + 0x684fe + eax]
    movsx eax, word ptr [edx + 2]
    add edx, 14
    cmp edx, [ebx + 0x684f6]
    jne .Lfollow_next_row
    lea edx, [ebx + 0x684fe]
.Lfollow_next_row:
    movsx edx, word ptr [edx + 2]
    sub edx, eax
    imul edx, ecx
    shl edx, 10
    shl eax, 16
    add eax, edx
    mov [esi + 0x60], eax
    mov [esi + 0x70], eax
    xor eax, eax
    mov [esi + 0x28], eax
    mov [esi + 0x48], eax
    mov [esi + 0x4c], eax
    mov [esi + 0x64], eax
    mov [esi + 0x78], eax
    mov [esi + 0x7c], eax
.Lfollow_before_done:
    ret

follow_pair:
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx + follow_case], SHIELD_SOLO
    je .Lfollow_consider_pair
    cmp dword ptr [ebx + follow_case], SHIELD_BOTH
    jne .Lfollow_run_pair
.Lfollow_consider_pair:
    cmp dword ptr [ebx + consumed_frame], -1
    je .Lfollow_run_pair
    mov eax, [ebx + FRAME]
    sub eax, [ebx + consumed_frame]
    cmp eax, 8
    jne .Lfollow_run_pair
    lea esi, [ebx + CARS]
    lea edi, [esi + CAR_SIZE]
    mov eax, [esi + 0x24]
    sub eax, 12
    mov [edi + 0x24], eax
    mov eax, [esi + 0x44]
    mov [edi + 0x44], eax
    mov eax, [esi + 0x60]
    mov [edi + 0x60], eax
    mov eax, [esi + 0x70]
    mov [edi + 0x70], eax
    xor eax, eax
    mov [edi + 0x28], eax
    mov [edi + 0x48], eax
    mov [edi + 0x4c], eax
    mov [edi + 0x78], eax
    mov [edi + 0x7c], eax
    mov dword ptr [edi + 0x2c], 0x52000
    lea edi, [ebx + pair_row]
    emit FRAME
    emit DELTA
    call .Lfollow_pair_car
    call .Lfollow_pair_car
    mov byte ptr [ebx + pair_pending], 1
.Lfollow_run_pair:
    popad
    popfd
    call original_pair
    pushfd
    pushad
    base
    cld
    cmp byte ptr [ebx + pair_pending], 0
    je .Lfollow_pair_done
    mov byte ptr [ebx + pair_pending], 0
    mov byte ptr [ebx + pair_saved], 1
    lea esi, [ebx + CARS]
    lea edi, [ebx + pair_row + 80]
    call .Lfollow_pair_car
    call .Lfollow_pair_car
.Lfollow_pair_done:
    popad
    popfd
    ret

.Lfollow_pair_car:
    car_emit 0xcc
    movsx eax, word ptr [esi + 0x11c]
    stosd
    car_emit 0x2c
    car_emit 0x104
    car_emit 0x100
    car_emit 0x24
    car_emit 0x44
    car_emit 0x40
    car_emit 0x134
    add esi, CAR_SIZE
    ret

/* Record both valid pool periods, stopping at their two sentinels. */
.Lfollow_count_pool:
    push esi
    push ebp
    mov ebp, 256
    lea esi, [ebx + OBJECTS]
    xor edx, edx
    xor ecx, ecx
    xor eax, eax
.Lfollow_pool_one:
    cmp word ptr [esi], 0xffff
    jne .Lfollow_pool_count_id
    inc eax
    cmp eax, 2
    je .Lfollow_pool_done
    jmp .Lfollow_pool_next
.Lfollow_pool_count_id:
    inc ecx
    cmp word ptr [esi], 19
    jne .Lfollow_pool_next
    inc edx
.Lfollow_pool_next:
    add esi, 32
    dec ebp
    jnz .Lfollow_pool_one
    mov ecx, -1
.Lfollow_pool_done:
    pop ebp
    pop esi
    ret

.Lfollow_record:
    cmp dword ptr [ebx + follow_frames], CAPACITY
    jae .Lfollow_record_done
    imul edi, [ebx + follow_frames], ROW_BYTES
    lea edi, [ebx + follow_rows + edi]
    emit FRAME
    movzx eax, word ptr [ebx + RANK_WORD]
    stosd
    emit DRAW_INDEX
    emit recovery_frame
    emit attempts
    movzx eax, word ptr [ebx + BURST_COUNT]
    stosd
    call .Lfollow_count_pool
    mov eax, edx
    stosd
    mov eax, ecx
    stosd
    lea esi, [ebx + CARS]
    car_emit 0x24
    car_emit 0x44
    inc dword ptr [ebx + follow_frames]
.Lfollow_record_done:
    ret

.Lfollow_flush:
    lea edx, [ebx + follow_frame_name]
    call .Lopen_output
    lea edx, [ebx + follow_rows]
    imul edi, [ebx + follow_frames], ROW_BYTES
    call .Lwrite_all
    call .Lclose_output
    lea edx, [ebx + follow_call_name]
    call .Lopen_output
    lea edx, [ebx + follow_call_rows]
    imul edi, [ebx + follow_calls], CALL_BYTES
    call .Lwrite_all
    call .Lclose_output
    lea edx, [ebx + follow_pair_name]
    call .Lopen_output
    cmp byte ptr [ebx + pair_saved], 0
    je .Lfollow_close_pair
    lea edx, [ebx + pair_row]
    mov ecx, PAIR_BYTES
    call .Lwrite_chunk
.Lfollow_close_pair:
    jmp .Lclose_output

.balign 4
recovery_frame: .long -1
cooldown_cross_frame: .long -1
next_burst: .long -1
attempts: .long 0
follow_frames: .long 0
follow_calls: .long 0
follow_current_call: .long 0
restore_poses: .byte 0
follow_in_call: .byte 0
pair_pending: .byte 0
pair_saved: .byte 0
follow_frame_name: .asciz "C:\\ITEMFRM.OUT"
follow_call_name: .asciz "C:\\ITEMCMD.OUT"
follow_pair_name: .asciz "C:\\ITEMPAIR.OUT"
recovery_picture: .asciz "C:\\RECOVER.VGA"
.balign 4
saved_poses: .space 7 * 8
pair_row: .space PAIR_BYTES
follow_call_rows: .space MAX_CALLS * CALL_BYTES
follow_rows: .space CAPACITY * ROW_BYTES
