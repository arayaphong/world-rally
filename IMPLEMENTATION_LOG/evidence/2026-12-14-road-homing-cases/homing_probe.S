/* Assembled with live_bonus_probe.S in the disposable Scotland experiment. */
.text
.global observe_homing_dispatch
.extern original_powerup

.equ TRACK_DATA, 0x684fe
.equ HOMING_LAUNCH, 144
.equ HOMING_ROW, 84
.equ HOMING_OBJECT, 23
.equ EFFECT_TYPE, 6
.equ INTERCEPT, 1
.equ NO_TARGET, 2
.equ NO_TARGET_CROSS, 3
.equ SHIELDED_TARGET, 4
.equ TARGET_SWERVES, 5
.equ SHIELD_ZERO, 6
.equ SHIELD_ONE, 7
.equ SEAM, 8
.equ TARGET_RECOVERY, 9
.equ GAP_EXACT, 11
.equ GAP_OVER, 12

observe_homing_dispatch:
    pushfd
    pushad
    base
    cld
    mov dword ptr [ebx + homing_launch_car], 0
    cmp dword ptr [ebx + homing_launch_frame], -1
    jne .Lhoming_dispatch
    cmp dword ptr [esi + 0x114], 1
    jne .Lhoming_dispatch
    cmp dword ptr [esi + 0x10c], 0
    jg .Lhoming_dispatch
    mov eax, [esi + 0xcc]
    and eax, 0x10003
    cmp eax, 0x10003
    jne .Lhoming_dispatch
    mov [ebx + homing_launch_car], esi
    mov eax, [ebx + homing_scenario]
    cmp eax, SEAM
    je .Lhoming_start_at_seam
    cmp eax, TARGET_SWERVES
    jb .Lhoming_consider_no_target
    cmp dword ptr [ebx + mode], 1
    je .Lhoming_seed_approach_target
.Lhoming_consider_no_target:
    cmp eax, NO_TARGET
    je .Lhoming_space_cars
    cmp eax, NO_TARGET_CROSS
    jne .Lhoming_launch_snapshot
.Lhoming_space_cars:
    /* Place each rival beyond the dispatcher's 800-unit forward search. */
    lea edi, [ebx + CARS + CAR_SIZE]
    mov eax, [esi + 0x24]
    add eax, 1100
    mov edx, -288
    mov ecx, 7
.Lhoming_space_one:
    mov [edi + 0x24], eax
    mov [edi + 0x44], edx
    and dword ptr [edi + 0x28], 0
    and dword ptr [edi + 0x48], 0
    and dword ptr [edi + 0x4c], 0
    add eax, 128
    add edx, 96
    add edi, CAR_SIZE
    loop .Lhoming_space_one
    mov dword ptr [ebx + homing_launch + 44], 1
    jmp .Lhoming_launch_snapshot
.Lhoming_seed_approach_target:
    /* The approach starts beside the box while the grid cars are on the
       previous side of the seam. Give the lookup a near rival on the road. */
    mov dword ptr [esi + 0x44], 0
    mov dword ptr [esi + 0x48], 0
    mov dword ptr [esi + 0x4c], 0
    lea edi, [ebx + CARS + 7 * CAR_SIZE]
    mov eax, [esi + 0x24]
    add eax, 144
    mov [edi + 0x24], eax
    mov dword ptr [edi + 0x28], 0
    mov dword ptr [edi + 0x44], 0
    mov dword ptr [edi + 0x48], 0
    mov dword ptr [edi + 0x4c], 0
    jmp .Lhoming_launch_snapshot
.Lhoming_start_at_seam:
    mov eax, [ebx + 0x684f6]
    lea edx, [ebx + TRACK_DATA]
    sub eax, edx
    xor edx, edx
    mov ecx, 14
    div ecx
    shl eax, 6
    sub eax, [ebx + homing_stage_offset]
    mov [esi + 0x24], eax
    mov dword ptr [esi + 0x28], 0
    lea edi, [ebx + CARS + 7 * CAR_SIZE]
    mov dword ptr [edi + 0x24], 50
    mov dword ptr [edi + 0x28], 0
    mov eax, [esi + 0x44]
    mov [edi + 0x44], eax
    lea edi, [ebx + CARS + CAR_SIZE]
    mov eax, 1000
    mov ecx, 6
.Lhoming_seam_next:
    mov [edi + 0x24], eax
    mov dword ptr [edi + 0x28], 0
    add eax, 96
    add edi, CAR_SIZE
    loop .Lhoming_seam_next
.Lhoming_launch_snapshot:
    lea edi, [ebx + homing_launch]
    emit FRAME
    emit player
    car_emit 0x24
    car_emit 0x44
    car_emit 0x114
    lea edi, [ebx + homing_launch + 48]
    lea esi, [ebx + CARS]
    mov ecx, 8
.Lhoming_start_pose:
    mov eax, [esi + 0x24]
    stosd
    mov eax, [esi + 0x44]
    stosd
    add esi, CAR_SIZE
    loop .Lhoming_start_pose
.Lhoming_dispatch:
    popad
    popfd
    call original_powerup
    pushfd
    pushad
    base
    cld
    mov esi, [ebx + homing_launch_car]
    test esi, esi
    je .Lhoming_dispatch_done
    mov eax, [ebx + FRAME]
    mov [ebx + homing_launch_frame], eax
    lea edi, [ebx + homing_launch + 20]
    car_emit 0x114
    emit 0x52ccc
    emit 0x52cd0
    emit homing_shield_ticks
    mov esi, [ebx + 0x52cd0]
    mov eax, -1
    cmp esi, -1
    je .Lhoming_shield_state
    movsx eax, word ptr [esi + 0x11c]
.Lhoming_shield_state:
    stosd
    cmp esi, -1
    je .Lhoming_shield_after
    cmp dword ptr [ebx + homing_scenario], SHIELDED_TARGET
    jne .Lhoming_shield_after
    mov eax, [ebx + homing_shield_ticks]
    mov [esi + 0x11c], ax
.Lhoming_shield_after:
    stosd
    lea edi, [ebx + homing_launch + 112]
    call .Lscan_homing_pool
.Lhoming_dispatch_done:
    popad
    popfd
    ret

.Lhoming_before_contacts:
    cmp dword ptr [ebx + homing_scenario], TARGET_SWERVES
    jb .Lhoming_before_trace
    cmp dword ptr [ebx + pickup_frame], -1
    jne .Lhoming_before_trace
    /* For the boundary comparisons, use the known index whose next entry is 1. */
    mov dword ptr [ebx + 0x4cea2], 17
.Lhoming_before_trace:
    cmp dword ptr [ebx + homing_launch_frame], -1
    je .Lhoming_before_done
    cmp dword ptr [ebx + homing_count], CAPACITY
    jae .Lhoming_before_done
    imul edi, [ebx + homing_count], HOMING_ROW
    lea edi, [ebx + homing_frames + edi]
    mov [ebx + homing_row_addr], edi
    emit FRAME
    emit homing_cross_frame
    emit homing_cross_slot
    add edi, 8
    mov dword ptr [ebx + homing_live_record], 0
    call .Lscan_homing_pool
    mov edi, [ebx + homing_row_addr]
    mov [edi + 12], eax
    cmp eax, 0
    je .Lhoming_consider_cross
    cmp dword ptr [ebx + homing_effect_frame], -1
    jne .Lhoming_consider_cross
    mov eax, [ebx + FRAME]
    mov [ebx + homing_effect_frame], eax
.Lhoming_consider_cross:
    mov eax, [ebx + homing_scenario]
    cmp eax, TARGET_SWERVES
    je .Lhoming_apply_to_target
    cmp eax, SHIELD_ZERO
    je .Lhoming_apply_to_target
    cmp eax, SHIELD_ONE
    je .Lhoming_apply_to_target
    cmp eax, TARGET_RECOVERY
    je .Lhoming_apply_to_target
    cmp dword ptr [ebx + homing_cross_frame], -1
    jne .Lhoming_before_done
    mov eax, [ebx + homing_scenario]
    cmp eax, INTERCEPT
    je .Lhoming_cross
    cmp eax, GAP_EXACT
    je .Lhoming_cross
    cmp eax, GAP_OVER
    je .Lhoming_cross
    cmp eax, NO_TARGET_CROSS
    jne .Lhoming_before_done
.Lhoming_cross:
    lea esi, [edi + 20]
    cmp word ptr [esi], HOMING_OBJECT
    jne .Lhoming_before_done
    mov eax, [esi + 0x18]
    cmp eax, [ebx + homing_stage_gap]
    jg .Lhoming_before_done
    mov eax, [ebx + homing_scenario]
    cmp eax, GAP_EXACT
    je .Lhoming_set_test_gap
    cmp eax, GAP_OVER
    jne .Lhoming_pick_rival
.Lhoming_set_test_gap:
    mov edx, [ebx + homing_live_record]
    mov ecx, [edx + 0x18]
    mov [ebx + homing_real_gap], ecx
    mov [ebx + homing_test_record], edx
    sub eax, GAP_EXACT
    mov ecx, [edx + 0x0c]
    sar ecx, 1
    add eax, ecx
    mov [edx + 0x18], eax
    mov [esi + 0x18], eax
.Lhoming_pick_rival:
    /* Introduce a real AI car just before object contact, independently of the lock. */
    mov ecx, 1
    lea edi, [ebx + CARS + CAR_SIZE]
    cmp edi, [esi + 0x14]
    jne .Lhoming_place_crossing
    inc ecx
    add edi, CAR_SIZE
.Lhoming_place_crossing:
    mov [ebx + homing_cross_slot], ecx
    mov eax, [esi + 0x06]
    sub eax, [ebx + homing_stage_offset]
    mov [edi + 0x24], eax
    mov ecx, eax
    and ecx, 63
    sar eax, 6
    imul eax, eax, 14
    lea edx, [ebx + TRACK_DATA + eax]
    movsx eax, word ptr [edx + 2]
    movsx edx, word ptr [edx + 16]
    sub edx, eax
    imul edx, ecx
    shl edx, 10
    shl eax, 16
    add eax, edx
    mov [edi + 0x60], eax
    mov [edi + 0x70], eax
    movsx eax, word ptr [esi + 0x02]
    sub eax, 400
    mov [edi + 0x44], eax
    xor eax, eax
    mov [edi + 0x28], eax
    mov [edi + 0x48], eax
    mov [edi + 0x4c], eax
    mov [edi + 0x64], eax
    mov [edi + 0x78], eax
    mov [edi + 0x7c], eax
    mov edi, [ebx + homing_row_addr]
    mov eax, [ebx + FRAME]
    mov [ebx + homing_cross_frame], eax
    mov [edi + 4], eax
    mov eax, [ebx + homing_cross_slot]
    mov [edi + 8], eax
.Lhoming_before_done:
    ret

.Lhoming_apply_to_target:
    lea esi, [edi + 20]
    cmp word ptr [esi], HOMING_OBJECT
    jne .Lhoming_before_done
    mov edi, [esi + 0x14]
    cmp edi, -1
    je .Lhoming_before_done
    cmp eax, TARGET_SWERVES
    je .Lhoming_swerve
    cmp eax, TARGET_RECOVERY
    je .Lhoming_target_recovery
    mov edx, [esi + 0x0c]
    sar edx, 1
    cmp [esi + 0x18], edx
    jg .Lhoming_before_done
    sub eax, SHIELD_ZERO
    mov [edi + 0x11c], ax
    jmp .Lhoming_label_target
.Lhoming_swerve:
    cmp dword ptr [esi + 0x18], 40
    jg .Lhoming_before_done
    movsx eax, word ptr [esi + 0x02]
    sub eax, 180
    mov [edi + 0x44], eax
    mov dword ptr [edi + 0x48], 0
    mov dword ptr [edi + 0x4c], 0
    jmp .Lhoming_label_target
.Lhoming_target_recovery:
    cmp dword ptr [esi + 0x18], 40
    jg .Lhoming_before_done
    cmp dword ptr [ebx + homing_cross_frame], -1
    jne .Lhoming_before_done
    or dword ptr [edi + 0xcc], 0x800000
.Lhoming_label_target:
    cmp dword ptr [ebx + homing_cross_frame], -1
    jne .Lhoming_before_done
    mov eax, edi
    sub eax, ebx
    sub eax, CARS
    xor edx, edx
    mov ecx, CAR_SIZE
    div ecx
    mov [ebx + homing_cross_slot], eax
    mov edi, [ebx + homing_row_addr]
    mov [edi + 8], eax
    mov eax, [ebx + FRAME]
    mov [ebx + homing_cross_frame], eax
    mov [edi + 4], eax
    ret

.Lhoming_after_contacts:
    mov edi, [ebx + homing_row_addr]
    test edi, edi
    jz .Lhoming_after_done
    add edi, 52
    call .Lscan_homing_pool
    mov edi, [ebx + homing_row_addr]
    mov [edi + 16], eax
    mov edx, [ebx + homing_test_record]
    test edx, edx
    jz .Lhoming_after_test
    mov eax, [ebx + homing_real_gap]
    mov [edx + 0x18], eax
    mov dword ptr [ebx + homing_test_record], 0
.Lhoming_after_test:
    mov dword ptr [ebx + homing_row_addr], 0
    inc dword ptr [ebx + homing_count]
.Lhoming_after_done:
    ret

/* Write the first running ID 23 record, or FFFF, and return the active effect count. */
.Lscan_homing_pool:
    mov dword ptr [edi], 0xffff
    lea esi, [ebx + OBJECTS]
    xor eax, eax
    mov ecx, 256
.Lhoming_scan_one:
    cmp word ptr [esi], 0xffff
    je .Lhoming_scan_done
    cmp byte ptr [esi + 0x0a], EFFECT_TYPE
    jne .Lhoming_scan_type
    inc eax
.Lhoming_scan_type:
    cmp word ptr [esi], HOMING_OBJECT
    jne .Lhoming_scan_next
    cmp byte ptr [esi + 0x0a], 4
    jne .Lhoming_scan_next
    cmp word ptr [edi], 0xffff
    jne .Lhoming_scan_next
    mov [ebx + homing_live_record], esi
    push eax
    push ecx
    push edi
    mov ecx, 8
    rep movsd
    pop edi
    pop ecx
    pop eax
    jmp .Lhoming_scan_loop
.Lhoming_scan_next:
    add esi, 32
.Lhoming_scan_loop:
    loop .Lhoming_scan_one
.Lhoming_scan_done:
    ret

.Lhoming_flush:
    lea edx, [ebx + homing_launch_name]
    call .Lopen_output
    cmp dword ptr [ebx + homing_launch_frame], -1
    je .Lhoming_empty_launch
    lea edx, [ebx + homing_launch]
    mov ecx, HOMING_LAUNCH
    call .Lwrite_chunk
.Lhoming_empty_launch:
    call .Lclose_output
    lea edx, [ebx + homing_trace_name]
    call .Lopen_output
    lea edx, [ebx + homing_frames]
    imul edi, [ebx + homing_count], HOMING_ROW
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
homing_launch_car: .long 0
homing_launch_frame: .long -1
homing_cross_frame: .long -1
homing_cross_slot: .long -1
homing_effect_frame: .long -1
homing_row_addr: .long 0
homing_live_record: .long 0
homing_test_record: .long 0
homing_real_gap: .long 0
homing_count: .long 0
homing_launch_name: .asciz "C:\\LOCK.OUT"
homing_trace_name: .asciz "C:\\HOMING.OUT"
homing_effect_image: .asciz "C:\\EFFECT.VGA"
.balign 4
homing_launch: .space HOMING_LAUNCH
homing_frames: .space CAPACITY * HOMING_ROW
