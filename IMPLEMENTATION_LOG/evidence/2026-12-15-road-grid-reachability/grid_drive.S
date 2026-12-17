/* Route input and snapshots live in the probe. The driver only writes the key table. */
.equ GRID_ROUTE_ROWS, 1024
.equ GRID_ROUTE_BYTES, GRID_ROUTE_ROWS * 4
.ifdef GRID_TARGET_ROUTE
.equ GRID_ROUTE_FILE_BYTES, GRID_ROUTE_BYTES * 2
.else
.equ GRID_ROUTE_FILE_BYTES, GRID_ROUTE_BYTES
.endif
.ifdef GRID_PACE_WINDOWS
.equ GRID_HAS_PACE, 1
.endif
.ifdef GRID_COAST_FIRST
.equ GRID_HAS_PACE, 1
.endif

.Lgrid_read_route:
    lea edx, [ebx + grid_route_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    push ebx
    movzx ebx, ax
    mov ecx, GRID_ROUTE_FILE_BYTES
    mov edx, [esp]
    add edx, offset grid_route
    mov ax, 0x3f00
    int 0x21
    jc .Lerror
    cmp ax, GRID_ROUTE_FILE_BYTES
    jne .Lerror
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    ret

.Lgrid_drive:
    mov dword ptr [ebx + pressed], 0
    cmp dword ptr [ebx + LIGHTS], 0
    jg .Lkeys
    cmp dword ptr [ebx + grid_started], -1
    jne .Lgrid_control
    mov eax, [ebx + FRAME]
    mov [ebx + grid_started], eax
    mov eax, [esi + 0x24]
    mov [ebx + grid_origin], eax
.Lgrid_control:
.ifdef GRID_START_DELAY
    mov eax, [ebx + FRAME]
    sub eax, [ebx + grid_started]
    cmp eax, GRID_START_DELAY
    jb .Lkeys
.endif
    mov dword ptr [ebx + pressed], 1
.ifdef GRID_BOOST_FIRST
    cmp dword ptr [ebx + grid_line], -1
    je .Lgrid_route
.ifdef GRID_TARGET_LAP
    cmp word ptr [esi + 0xa2], GRID_TARGET_LAP
    jne .Lgrid_route
.endif
    cmp dword ptr [esi + 0x24], GRID_BOOST_FIRST
    jb .Lgrid_route
    cmp dword ptr [esi + 0x24], GRID_BOOST_LAST
    ja .Lgrid_route
    cmp dword ptr [esi + 0x114], 2
    jne .Lgrid_route
    or dword ptr [ebx + pressed], 32
.Lgrid_route:
.endif
.ifdef ROUTE_LIMIT
    mov eax, [ebx + seed_speed]
    mov [ebx + grid_row_speed], eax
.endif
    mov edi, [esi + 0x24]
    shr edi, 6
    cmp edi, GRID_ROUTE_ROWS
    jae .Lkeys
    xor ecx, ecx
    cmp dword ptr [ebx + grid_line], -1
    je .Lgrid_steer
.ifdef GRID_TARGET_ROUTE
    lea eax, [ebx + grid_route + edi * 4]
    cmp word ptr [esi + 0xa2], GRID_TARGET_LAP
    jne .Lgrid_route_selected
    add eax, GRID_ROUTE_BYTES
.Lgrid_route_selected:
    movsx ecx, word ptr [eax]
    movzx edx, word ptr [eax + 2]
.else
    movsx ecx, word ptr [ebx + grid_route + edi * 4]
    movzx edx, word ptr [ebx + grid_route + edi * 4 + 2]
.endif
.ifdef ROUTE_LIMIT
    bt edx, 15
    jnc .Lgrid_row_speed_ready
    mov eax, [ebx + frames_after_use]
    mov [ebx + grid_row_speed], eax
    and edx, 0x7fff
.Lgrid_row_speed_ready:
.endif
    test edx, edx
    jz .Lgrid_steer
    cmp edx, [ebx + grid_jumped]
    je .Lgrid_steer
.ifdef RETRY_JUMP
    cmp dword ptr [esi + 0x2c], 0x8000
    jl .Lgrid_steer
    mov eax, [ebx + FRAME]
    sub eax, [ebx + grid_jump_command]
    cmp eax, 12
    jb .Lgrid_steer
.endif
    test dword ptr [esi + 0xcc], 0x06888000
    jnz .Lgrid_steer
.ifdef FLAT_LEAP
    bt edx, 14
.ifdef GRID_LEAP_FIRST
    jnc .Lgrid_ramp_charge
.ifdef GRID_TARGET_LAP
    cmp word ptr [esi + 0xa2], GRID_TARGET_LAP
    jne .Lgrid_steer
.endif
    cmp dword ptr [esi + 0x24], GRID_LEAP_FIRST
    jb .Lgrid_steer
    cmp dword ptr [esi + 0x24], GRID_LEAP_LAST
    ja .Lgrid_steer
    jmp .Lgrid_use_jump
.Lgrid_ramp_charge:
.else
    jc .Lgrid_use_jump
.endif
.endif
    cmp dword ptr [esi + 0xb8], 0xe0000
    jne .Lgrid_steer
    mov eax, [esi + 0x44]
.ifdef STRICT_LANE
    cmp ecx, -400
    jl .Lgrid_jump_left
    cmp ecx, 400
    jg .Lgrid_jump_right
    cmp eax, -400
    jl .Lgrid_steer
    cmp eax, 400
    jg .Lgrid_steer
    jmp .Lgrid_jump_ready
.Lgrid_jump_left:
    cmp eax, -400
    jge .Lgrid_steer
    jmp .Lgrid_jump_ready
.Lgrid_jump_right:
    cmp eax, 400
    jle .Lgrid_steer
.Lgrid_jump_ready:
.else
    sub eax, ecx
    add eax, 95
    cmp eax, 190
    ja .Lgrid_steer
.endif
.ifdef FLAT_LEAP
.Lgrid_use_jump:
.endif
.ifdef RETRY_JUMP
    mov [ebx + grid_jump_request], edx
.else
    mov [ebx + grid_jumped], edx
.endif
    mov eax, [ebx + FRAME]
    mov [ebx + grid_jump_command], eax
.ifdef SPLIT_JUMP
    test edx, 0x2000
    jz .Lgrid_jump_key
    mov [ebx + grid_split_command], eax
.Lgrid_jump_key:
.endif
    or dword ptr [ebx + pressed], 16

.Lgrid_steer:
    /* Predict the lateral drift from the same next-row heading used by ROAD. */
    imul edi, edi, 14
    lea edi, [ebx + TRACK_START + edi]
    movsx edx, word ptr [edi + 0xa]
    sar edx, 2
    add edi, 14
    cmp edi, [ebx + 0x684f6]
    jb .Lgrid_next_heading
    lea edi, [ebx + TRACK_START]
.Lgrid_next_heading:
    movsx eax, word ptr [edi + 0xa]
    sar eax, 2
    sub edx, eax
    cmp edx, 1440
    jl .Lgrid_min_heading
    sub edx, 2880
.Lgrid_min_heading:
    cmp edx, -1440
    jg .Lgrid_speed
    add edx, 2880
.Lgrid_speed:
.ifdef GRID_PICKUP_HOLD
    cmp word ptr [esi + 0xa2], 1
    jne .Lgrid_pickup_ready
    cmp dword ptr [ebx + grid_pickup_release], -1
    jne .Lgrid_pickup_ready
    cmp dword ptr [esi + 0x24], GRID_PICKUP_HOLD
    jb .Lgrid_pickup_ready
    cmp dword ptr [esi + 0x114], -1
    jne .Lgrid_pickup_ready
    cmp dword ptr [ebx + 0x4cea2], -1
    jne .Lgrid_pickup_ready
    cmp dword ptr [esi + 0x2c], 0
    jne .Lgrid_brake
    cmp byte ptr [ebx + 0x6805c], GRID_PICKUP_PHASE
    jne .Lgrid_brake
    mov eax, [ebx + FRAME]
    mov [ebx + grid_pickup_release], eax
.Lgrid_pickup_ready:
.endif
.ifdef GRID_HAS_PACE
    cmp dword ptr [ebx + grid_line], -1
    je .Lgrid_speed_cap
.ifdef GRID_TARGET_LAP
    cmp word ptr [esi + 0xa2], GRID_TARGET_LAP
    jne .Lgrid_speed_cap
.endif
.ifdef GRID_PACE_WINDOWS
    mov eax, [esi + 0x24]
    lea edi, [ebx + grid_pace_windows]
.Lgrid_compare_pace_windows:
    cmp eax, [edi]
    jb .Lgrid_speed_cap
    cmp eax, [edi + 4]
    jbe .Lgrid_pace_key
    add edi, 12
    lea eax, [ebx + grid_pace_windows + GRID_PACE_WINDOWS * 12]
    cmp edi, eax
    jae .Lgrid_speed_cap
    mov eax, [esi + 0x24]
    jmp .Lgrid_compare_pace_windows
.Lgrid_pace_key:
    and dword ptr [ebx + pressed], ~3
    mov eax, [edi + 8]
    or [ebx + pressed], eax
    jmp .Lgrid_setpoint
.else
    cmp dword ptr [esi + 0x24], GRID_COAST_FIRST
    jb .Lgrid_speed_cap
    cmp dword ptr [esi + 0x24], GRID_COAST_LAST
    ja .Lgrid_speed_cap
    and dword ptr [ebx + pressed], ~3
    jmp .Lgrid_setpoint
.endif
.Lgrid_speed_cap:
.endif
    mov eax, edx
    test eax, eax
    jns .Lgrid_curve_size
    neg eax
.Lgrid_curve_size:
.ifdef GRID_WINDOW_SPEED
.ifdef GRID_TARGET_LAP
    cmp word ptr [esi + 0xa2], GRID_TARGET_LAP
    jne .Lgrid_normal_cap
.endif
    cmp dword ptr [esi + 0x24], GRID_WINDOW_FIRST
    jb .Lgrid_normal_cap
    cmp dword ptr [esi + 0x24], GRID_WINDOW_LAST
    ja .Lgrid_normal_cap
    cmp dword ptr [esi + 0x2c], GRID_WINDOW_SPEED
    jg .Lgrid_brake
    jmp .Lgrid_setpoint
.Lgrid_normal_cap:
.endif
    push eax
    mov eax, [esi + 0x2c]
.ifdef ROUTE_LIMIT
    cmp eax, [ebx + grid_row_speed]
.else
    cmp eax, [ebx + seed_speed]
.endif
    pop eax
    jg .Lgrid_brake
    cmp eax, [ebx + delay_use]
    jb .Lgrid_setpoint
    mov eax, [esi + 0x2c]
    cmp eax, [ebx + delay_from_green]
    jle .Lgrid_setpoint
.Lgrid_brake:
    and dword ptr [ebx + pressed], ~1
    or dword ptr [ebx + pressed], 2
.Lgrid_setpoint:
    mov eax, edx
    mov edx, [esi + 0x2c]
    sar edx, 16
    imul eax, edx
    shl eax, 10
    sub ecx, [esi + 0x44]
    shl ecx, 12
    add ecx, eax
    sub ecx, [esi + 0x4c]
    /* ROAD eases the previous turn when a key changes direction. */
    mov eax, [esi + 0x8c]
    sar eax, 1
    sub ecx, eax
    cmp ecx, 0x9000
    jg .Lright
    cmp ecx, -0x9000
    jl .Lleft
    jmp .Lkeys

.Lgrid_should_stop:
    cmp dword ptr [ebx + grid_started], -1
    je .Lgrid_continue
    mov eax, [ebx + CARS + 0x24]
    mov edx, [ebx + FRAME]
    cmp dword ptr [ebx + grid_line], -1
    jne .Lgrid_after_line
    mov ecx, eax
    add ecx, 1024
    cmp ecx, [ebx + grid_origin]
    jae .Lgrid_continue
    mov [ebx + grid_line], edx
.Lgrid_after_line:
.ifdef GRID_TARGET_LAP
    cmp word ptr [ebx + CARS + 0xa2], GRID_TARGET_LAP
    jb .Lgrid_continue
.endif
    cmp dword ptr [ebx + grid_mark], -1
    jne .Lgrid_goal
    cmp eax, [ebx + approach]
    jb .Lgrid_goal
    mov [ebx + grid_mark], edx
.Lgrid_goal:
    cmp dword ptr [ebx + grid_reached], -1
    jne .Lgrid_after_goal
    cmp eax, [ebx + bonus_distance]
    jb .Lgrid_continue
    mov [ebx + grid_reached], edx
.Lgrid_after_goal:
    sub edx, [ebx + grid_reached]
    cmp edx, 6
    jb .Lgrid_continue
    stc
    ret
.Lgrid_continue:
    clc
    ret

.Lgrid_present:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + grid_started]
    jne .Lgrid_picture_mark
    lea edx, [ebx + grid_photo]
    call .Lpicture
.Lgrid_picture_mark:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + grid_line]
    jne .Lgrid_picture_landmark
    lea edx, [ebx + grid_line_photo]
    call .Lpicture
.Lgrid_picture_landmark:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + grid_mark]
    jne .Lgrid_picture_goal
    lea edx, [ebx + grid_mark_photo]
    call .Lpicture
.Lgrid_picture_goal:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + grid_reached]
    jne .Lgrid_picture_jump
    lea edx, [ebx + grid_goal_photo]
    call .Lpicture
.Lgrid_picture_jump:
    cmp dword ptr [ebx + grid_jump_picture], 0
    jne .Lgrid_present_done
    mov eax, [ebx + FRAME]
.ifdef SPLIT_JUMP
    sub eax, [ebx + grid_split_command]
.else
    sub eax, [ebx + grid_jump_command]
.endif
    cmp eax, 9
    jb .Lgrid_present_done
    cmp eax, 30
    ja .Lgrid_present_done
    test dword ptr [ebx + CARS + 0xcc], 0x06000000
    jz .Lgrid_present_done
    mov dword ptr [ebx + grid_jump_picture], 1
    lea edx, [ebx + grid_jump_photo]
    call .Lpicture
.Lgrid_present_done:
    ret

.balign 4
grid_started: .long -1
grid_origin: .long 0
grid_line: .long -1
grid_reached: .long -1
grid_mark: .long -1
grid_jumped: .long 0
grid_jump_command: .long 0x7fffffff
grid_jump_picture: .long 0
.ifdef SPLIT_JUMP
grid_split_command: .long 0x7fffffff
.endif
.ifdef RETRY_JUMP
grid_jump_request: .long 0
.endif
.ifdef ROUTE_LIMIT
grid_row_speed: .long 0
.endif
.ifdef GRID_PICKUP_HOLD
grid_pickup_release: .long -1
.endif
grid_route_name: .asciz "C:\\ROUTE.IN"
grid_photo: .asciz "C:\\GRID.VGA"
grid_line_photo: .asciz "C:\\LINE.VGA"
grid_mark_photo: .asciz "C:\\MARK.VGA"
grid_goal_photo: .asciz "C:\\GOAL.VGA"
grid_jump_photo: .asciz "C:\\JUMP.VGA"
.balign 4
grid_route: .space GRID_ROUTE_FILE_BYTES
