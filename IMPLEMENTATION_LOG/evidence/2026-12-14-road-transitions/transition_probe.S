/* Linked after live_bonus_probe.S. ROAD handles every frame after the initial pose. */
.text
.global observe_transition_surface, observe_transition_takeoff, observe_transition_landing, observe_arc_entry
.extern original_takeoff, original_landing

.equ TRANS_ROW, 120
.equ TRANS_EVENT, 28
.ifndef TRANS_EVENT_CAP
.equ TRANS_EVENT_CAP, 32
.endif
.equ TRACK_START, 0x684fe
.equ DESCENDING, 0x02000000

.Ltransition_drive:
.ifdef GRID_DRIVE
    jmp .Lgrid_drive
.endif
    mov dword ptr [ebx + pressed], 0
    cmp dword ptr [ebx + LIGHTS], 0
    jg .Lkeys
    cmp dword ptr [ebx + seeded_frame], -1
    jne .Ltransition_control
    mov eax, [ebx + FRAME]
    mov [ebx + seeded_frame], eax
    mov eax, [ebx + bonus_distance]
    mov [esi + 0x24], eax
    mov ecx, eax
    and ecx, 63
    shr eax, 6
    imul eax, eax, 14
    lea edx, [ebx + TRACK_START + eax]
    movsx eax, word ptr [edx + 2]
    movsx edx, word ptr [edx + 16]
    sub edx, eax
    imul edx, ecx
    shl edx, 10
    shl eax, 16
    add eax, edx
    mov [esi + 0x60], eax
    mov [esi + 0x70], eax
    mov eax, [ebx + lane_offset]
    mov [esi + 0x44], eax
    mov eax, [ebx + seed_speed]
    mov [esi + 0x2c], eax
    xor eax, eax
    mov [esi + 0x28], eax
    mov [esi + 0x48], eax
    mov [esi + 0x4c], eax
    mov [esi + 0x64], eax
    mov [esi + 0x78], eax
    mov [esi + 0x7c], eax
.Ltransition_control:
    mov dword ptr [ebx + pressed], 1
    cmp dword ptr [ebx + mode], 2
    je .Lramp_steer
    cmp dword ptr [ebx + return_frame], -1
    jne .Lkeys
    mov eax, [esi + 0x44]
    mov ecx, 8
    cmp dword ptr [ebx + mode], 0
    je .Ledge_out
    neg eax
    mov ecx, 4
.Ledge_out:
    cmp dword ptr [ebx + turn_frame], -1
    jne .Ledge_return
    cmp eax, [ebx + approach]
    jl .Ledge_press
    mov edx, [ebx + FRAME]
    mov [ebx + turn_frame], edx
.Ledge_return:
    cmp eax, [ebx + launch_lane]
    jg .Ledge_turn
    mov edx, [ebx + FRAME]
    mov [ebx + return_frame], edx
    jmp .Lkeys
.Ledge_turn:
    xor ecx, 12
.Ledge_press:
    or [ebx + pressed], ecx
    jmp .Lkeys
.Lramp_steer:
    /* In this probe the shared config word selects jump timing: off, charged, early. */
    cmp dword ptr [ebx + use_item], 0
    je .Llane_target
    cmp dword ptr [ebx + jump_press_frame], -1
    jne .Llane_target
    mov eax, [esi + 0x24]
    cmp eax, [ebx + approach]
    jb .Llane_target
    cmp eax, [ebx + launch_lane]
    jae .Llane_target
    test dword ptr [esi + 0xcc], 0x06888000
    jnz .Llane_target
    cmp dword ptr [ebx + use_item], 2
    je .Lpress_jump
    cmp dword ptr [esi + 0xb8], 0xe0000
    jne .Llane_target
.Lpress_jump:
    mov eax, [ebx + FRAME]
    mov [ebx + jump_press_frame], eax
    or dword ptr [ebx + pressed], 16
.Llane_target:
    mov eax, [esi + 0x44]
    sub eax, [ebx + lane_offset]
    cmp eax, 35
    jg .Lleft
    cmp eax, -35
    jl .Lright
    jmp .Lkeys

/* Published surface state, before the original steering code consumes EDI. */
observe_transition_surface:
    pushfd
    pushad
    base
    cld
.ifdef GRID_DRIVE
    cmp dword ptr [ebx + grid_started], -1
.else
    cmp dword ptr [ebx + seeded_frame], -1
.endif
    je .Ltransition_surface_done
    lea eax, [ebx + CARS]
    cmp esi, eax
    jne .Ltransition_surface_done
    cmp dword ptr [ebx + transition_count], CAPACITY
    jae .Ltransition_surface_done
    mov ecx, edi
    imul edi, [ebx + transition_count], TRANS_ROW
    lea edi, [ebx + transition_rows + edi]
    mov [ebx + transition_row], edi
    emit FRAME
    emit DELTA
    emit pressed
    car_emit 0x24
    car_emit 0x44
    car_emit 0x2c
    mov eax, ecx
    sub eax, ebx
    stosd
    mov eax, [ecx]
    stosd
    movzx eax, word ptr [ecx + 8]
    stosd
    movzx eax, word ptr [ecx + 0x12]
    stosd
    movzx eax, byte ptr [ebx + 0x50685]
    stosd
    car_emit 0x30
    car_emit 0x3c
    car_emit 0x60
    car_emit 0x70
    car_emit 0x78
    car_emit 0x7c
    mov eax, ebp
    stosd
.ifdef SHOULDER_MAP
    call .Lshoulder_surface
.endif
.Ltransition_surface_done:
    popad
    popfd
    mov eax, [esi + 0x2c]
    ror eax, 16
    ret

.Ltransition_after:
    mov edi, [ebx + transition_row]
    mov dword ptr [ebx + transition_row], 0
    test edi, edi
    jz .Ltransition_after_done
    lea esi, [ebx + CARS]
    add edi, 72
    car_emit 0x24
    car_emit 0x44
    car_emit 0x2c
    car_emit 0xcc
    car_emit 0x60
    car_emit 0x70
    car_emit 0x78
    car_emit 0x7c
    car_emit 0xb8
    car_emit 0x80
    movzx eax, word ptr [esi + 0x9c]
    stosd
    movzx eax, word ptr [esi + 0xac]
    stosd
    inc dword ptr [ebx + transition_count]
.ifdef TERRAIN_EVENTS
    jmp .Lterrain_after
.endif
    cmp dword ptr [ebx + mode], 2
    jne .Ltransition_edge_mark
    cmp dword ptr [ebx + apex_frame], -1
    jne .Ltransition_after_done
    cmp dword ptr [ebx + takeoff_frame], -1
    je .Ltransition_after_done
    test dword ptr [esi + 0xcc], DESCENDING
    jz .Ltransition_after_done
    mov eax, [ebx + FRAME]
    mov [ebx + apex_frame], eax
    jmp .Ltransition_after_done
.Ltransition_edge_mark:
    cmp dword ptr [ebx + edge_frame], -1
    jne .Ltransition_after_done
    mov eax, [esi + 0x44]
    cmp eax, -400
    jl .Ltransition_first_edge
    cmp eax, 400
    jle .Ltransition_after_done
.Ltransition_first_edge:
    mov eax, [ebx + FRAME]
    mov [ebx + edge_frame], eax
.Ltransition_after_done:
    ret

observe_transition_takeoff:
    pushfd
    pushad
    mov edx, 1
    call .Ltransition_event
    popad
    popfd
    jmp original_takeoff

observe_transition_landing:
    pushfd
    pushad
    mov edx, 2
    call .Ltransition_event
    popad
    popfd
    jmp original_landing

/* The paths from the jump key and stock object triggers meet here. */
observe_arc_entry:
    pushfd
    pushad
    mov edx, 3
    call .Ltransition_event
    popad
    popfd
    mov word ptr [esi + 0xa4], 0
    ret

.Ltransition_event:
    base
    cld
    lea eax, [ebx + CARS]
    cmp esi, eax
    jne .Ltransition_event_done
.ifdef GRID_DRIVE
    cmp dword ptr [ebx + grid_started], -1
.else
    cmp dword ptr [ebx + seeded_frame], -1
.endif
    je .Ltransition_event_done
    cmp dword ptr [ebx + transition_events], TRANS_EVENT_CAP
    jae .Ltransition_event_done
.ifdef RETRY_JUMP
    cmp edx, 3
    jne .Lgrid_probe_event
    test dword ptr [ebx + pressed], 16
    jz .Lgrid_probe_event
    mov eax, [ebx + grid_jump_request]
    mov [ebx + grid_jumped], eax
.Lgrid_probe_event:
.endif
    imul edi, [ebx + transition_events], TRANS_EVENT
    lea edi, [ebx + event_rows + edi]
    emit FRAME
    mov eax, edx
    stosd
    car_emit 0x24
    car_emit 0x44
    car_emit 0x2c
    movzx eax, word ptr [esi + 0x9c]
    stosd
    mov eax, ebp
    stosd
    inc dword ptr [ebx + transition_events]
    cmp edx, 3
    jne .Ltransition_landed
    cmp dword ptr [ebx + mode], 2
    jne .Ltransition_event_done
    mov eax, [esi + 0x24]
    cmp eax, [ebx + approach]
    jb .Ltransition_event_done
    cmp eax, [ebx + launch_lane]
    jae .Ltransition_event_done
    cmp dword ptr [ebx + takeoff_frame], -1
    jne .Ltransition_event_done
    mov eax, [ebx + FRAME]
    mov [ebx + takeoff_frame], eax
    ret
.Ltransition_landed:
    cmp edx, 2
    jne .Ltransition_event_done
    cmp dword ptr [ebx + takeoff_frame], -1
    je .Ltransition_event_done
    cmp dword ptr [ebx + landing_frame], -1
    jne .Ltransition_event_done
    mov eax, [ebx + FRAME]
    mov [ebx + landing_frame], eax
.Ltransition_event_done:
    ret

.Ltransition_present:
.ifdef GRID_DRIVE
    call .Lgrid_present
.endif
.ifdef TERRAIN_EVENTS
    jmp .Lterrain_present
.endif
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + edge_frame]
    je .Lpicture_edge
    cmp eax, [ebx + return_frame]
    je .Lpicture_return
    cmp eax, [ebx + apex_frame]
    je .Lpicture_apex
    cmp eax, [ebx + landing_frame]
    je .Lpicture_landing
    ret
.Lpicture_edge:
    lea edx, [ebx + edge_name]
    jmp .Lpicture
.Lpicture_return:
    lea edx, [ebx + return_name]
    jmp .Lpicture
.Lpicture_apex:
    lea edx, [ebx + apex_name]
    jmp .Lpicture
.Lpicture_landing:
    lea edx, [ebx + landing_name]
    jmp .Lpicture

.Ltransition_flush:
    lea edx, [ebx + transition_name]
    call .Lopen_output
    lea edx, [ebx + transition_rows]
    imul edi, [ebx + transition_count], TRANS_ROW
    call .Lwrite_all
    call .Lclose_output
    lea edx, [ebx + events_name]
    call .Lopen_output
    lea edx, [ebx + event_rows]
    imul edi, [ebx + transition_events], TRANS_EVENT
    call .Lwrite_all
.ifdef TERRAIN_EVENTS
    call .Lclose_output
    jmp .Lterrain_flush
.endif
.ifdef SHOULDER_MAP
    call .Lclose_output
    jmp .Lshoulder_flush
.endif
    jmp .Lclose_output

.balign 4
transition_row: .long 0
transition_count: .long 0
transition_events: .long 0
turn_frame: .long -1
jump_press_frame: .long -1
edge_frame: .long -1
return_frame: .long -1
takeoff_frame: .long -1
apex_frame: .long -1
landing_frame: .long -1
transition_name: .asciz "C:\\TRANS.OUT"
events_name: .asciz "C:\\LAND.OUT"
edge_name: .asciz "C:\\EDGE.VGA"
return_name: .asciz "C:\\RETURN.VGA"
apex_name: .asciz "C:\\APEX.VGA"
landing_name: .asciz "C:\\LAND.VGA"
.balign 4
transition_rows: .space CAPACITY * TRANS_ROW
event_rows: .space TRANS_EVENT_CAP * TRANS_EVENT
