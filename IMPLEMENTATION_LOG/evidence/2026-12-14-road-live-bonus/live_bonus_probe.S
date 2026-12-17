.intel_syntax noprefix
.code32
.text
.global drive_before_cars, observe_after_contacts, observe_moving_hit, observe_presented
.extern original_cars, original_contact, original_sound, original_end_scene

.equ CARS, 0x4f698
.equ CAR_SIZE, 0x148
.equ FRAME, 0x6473c
.equ DELTA, 0x14200
.equ LIGHTS, 0x593de
.equ KEYMAP, 0x52914
.equ KEYS, 0x5e3
.equ BONUS_COUNT, 0x529ca
.equ BONUS_TABLE, 0x529cc
.equ OBJECTS, 0x570b4
.equ TRACK_ROWS, 0x684fa
.ifndef CAPACITY
.equ CAPACITY, 1000
.endif
.equ RECORD, 784
.ifdef HOMING_EVENTS
.equ OPTION_BYTES, 72
.else
.ifdef RARE_EVENTS
.equ OPTION_BYTES, 68
.else
.ifdef ITEM_FOLLOWUP
.equ OPTION_BYTES, 68
.else
.equ OPTION_BYTES, 56
.endif
.endif
.endif
.equ HIT_RECORD, 48
.equ HIT_CAPACITY, 512

.macro base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro emit field
    mov eax, [ebx + \field]
    stosd
.endm

.macro car_emit field
    mov eax, [esi + \field]
    stosd
.endm

drive_before_cars:
    pushfd
    pushad
    base
    cmp byte ptr [ebx + ready], 0
    jne .Ldriver
    call .Lread_options
.ifdef GRID_DRIVE
    call .Lgrid_read_route
.endif
    mov byte ptr [ebx + ready], 1
.Ldriver:
    lea esi, [ebx + CARS]
    xor ecx, ecx
.Lfind_driver:
    mov eax, [esi + 0xcc]
    and eax, 3
    cmp eax, 3
    je .Lhave_driver
    add esi, CAR_SIZE
    inc ecx
    cmp ecx, 8
    jb .Lfind_driver
    jmp .Lerror
.Lhave_driver:
    mov [ebx + player], ecx
.ifdef ROAD_TRANSITIONS
    /* The scene record still reads this pointer even on courses with no bonus. */
    lea eax, [ebx + 0x684fe]
    mov [ebx + bonus_pointer], eax
    jmp .Ltransition_drive
.endif
    movzx eax, word ptr [ebx + BONUS_COUNT]
    cmp eax, [ebx + bonus_slot]
    jbe .Lerror
    mov edx, [ebx + bonus_slot]
    mov edx, [ebx + BONUS_TABLE + edx * 8]
    mov [ebx + bonus_pointer], edx
    mov dword ptr [ebx + pressed], 0
.ifdef CONTROL_INPUT
    jmp .Lcontrol_drive
.endif
    cmp dword ptr [ebx + LIGHTS], 0
    jg .Lkeys
    cmp dword ptr [ebx + go_frame], -1
    jne .Lafter_green
    mov eax, [ebx + FRAME]
    mov [ebx + go_frame], eax
.Lafter_green:
.ifdef AI_EVENTS
    jmp .Lai_drive
.endif
.ifdef RARE_EVENTS
    jmp .Lrare_drive
.endif
    mov eax, [ebx + FRAME]
    sub eax, [ebx + go_frame]
    cmp dword ptr [ebx + mode], 0
    jne .Lthrottle
    cmp eax, [ebx + delay_from_green]
    jb .Lkeys
.Lthrottle:
    mov dword ptr [ebx + pressed], 1
    cmp eax, [ebx + delay_from_green]
    jb .Lsteer
    cmp dword ptr [ebx + mode], 0
    je .Lsteer
    cmp dword ptr [ebx + seeded_frame], -1
    jne .Lsteer
    cmp dword ptr [ebx + mode], 2
    jne .Lseed
    cmp word ptr [esi + 0xa2], 0
    je .Lsteer
.Lseed:
    /* Experimental starting pose only. Leave the bonus and inventory as loaded. */
    mov eax, [ebx + bonus_distance]
    sub eax, [ebx + approach]
    mov [esi + 0x24], eax
    movsx eax, word ptr [edx + 2]
    sub eax, 400
    add eax, [ebx + lane_offset]
    mov [esi + 0x44], eax
    mov eax, [ebx + seed_speed]
    mov [esi + 0x2c], eax
    mov dword ptr [esi + 0x28], 0
    mov dword ptr [esi + 0x48], 0
    mov dword ptr [esi + 0x4c], 0
    mov eax, [ebx + FRAME]
    mov [ebx + seeded_frame], eax
.Lsteer:
    cmp dword ptr [ebx + pickup_frame], -1
    jne .Lconsider_use
    movsx eax, word ptr [edx + 2]
    sub eax, 400
    add eax, [ebx + lane_offset]
    sub eax, [esi + 0x44]
    cmp eax, 24
    jg .Lright
    cmp eax, -24
    jl .Lleft
    jmp .Lkeys
.Lright:
    or dword ptr [ebx + pressed], 8
    jmp .Lkeys
.Lleft:
    or dword ptr [ebx + pressed], 4
    jmp .Lkeys
.Lconsider_use:
    cmp dword ptr [esi + 0x114], -1
    je .Lkeys
    mov eax, [ebx + launch_lane]
    cmp eax, 0x80000000
    je .Luse_delay
    sub eax, [esi + 0x44]
    cmp eax, 14
    jg .Lright
    cmp eax, -14
    jl .Lleft
.Luse_delay:
    mov eax, [ebx + FRAME]
    sub eax, [ebx + pickup_frame]
    cmp eax, [ebx + delay_use]
    jb .Lkeys
    cmp dword ptr [ebx + arranged_frame], -1
    jne .Lrequest
    cmp dword ptr [ebx + arrange_rivals], 0
    je .Lrequest
    /* Keep the real target selection: place a near and far rival, not a target pointer. */
    mov eax, [esi + 0x114]
    cmp eax, 1
    je .Lfront
    cmp eax, 5
    je .Lshield_bump
    cmp eax, 0
    je .Lback
    cmp eax, 3
    je .Lback
    cmp eax, 6
    jne .Lrequest
.Lback:
    mov eax, [esi + 0x24]
    sub eax, 74
    mov edx, 0x54000
    jmp .Lplace
.Lfront:
    mov eax, [esi + 0x24]
    add eax, 150
    mov edx, 0x18000
    jmp .Lplace
.Lshield_bump:
    /* Start a trailing AI outside the 20-unit car contact limit. */
    mov eax, [esi + 0x24]
    sub eax, 34
    mov edx, 0x54000
.Lplace:
    cmp dword ptr [ebx + player], 1
    je .Lerror
    lea edi, [ebx + CARS + CAR_SIZE]
    mov [edi + 0x24], eax
    mov dword ptr [edi + 0x28], 0
    mov [edi + 0x2c], edx
    mov eax, [esi + 0x44]
    mov [edi + 0x44], eax
    mov dword ptr [edi + 0x48], 0
    mov dword ptr [edi + 0x4c], 0
    cmp dword ptr [esi + 0x114], 1
    jne .Lplaced
    cmp dword ptr [ebx + player], 2
    je .Lerror
    lea edi, [ebx + CARS + 2 * CAR_SIZE]
    mov eax, [esi + 0x24]
    add eax, 285
    mov [edi + 0x24], eax
    mov dword ptr [edi + 0x28], 0
    mov dword ptr [edi + 0x2c], 0x18000
    mov eax, [esi + 0x44]
    add eax, 104
    mov [edi + 0x44], eax
    mov dword ptr [edi + 0x48], 0
.Lplaced:
    mov eax, [ebx + FRAME]
    mov [ebx + arranged_frame], eax
.Lrequest:
    cmp dword ptr [ebx + use_item], 0
    je .Lkeys
    cmp dword ptr [esi + 0x114], -1
    je .Lkeys
    or dword ptr [ebx + pressed], 32
.Lkeys:
.ifdef ITEM_FOLLOWUP
    call .Lfollow_keys
.endif
    mov eax, [ebx + pressed]
    xor ecx, ecx
.Lwrite_keys:
    movzx edx, byte ptr [ebx + KEYMAP + ecx]
    bt eax, ecx
    setc byte ptr [ebx + KEYS + edx]
    inc ecx
    cmp ecx, 6
    jb .Lwrite_keys
    popad
    popfd
    jmp original_cars

observe_after_contacts:
.ifdef ITEM_FOLLOWUP
    pushfd
    pushad
    base
    cld
    call .Lfollow_before_contact
    popad
    popfd
.endif
.ifdef AI_TRAP_FOLLOWUP
    pushfd
    pushad
    base
    cld
    call .Lai_trap_before_contact
    popad
    popfd
.endif
.ifdef HOMING_EVENTS
    pushfd
    pushad
    base
    cld
    call .Lhoming_before_contacts
    popad
    popfd
.endif
    call original_contact
    pushfd
    pushad
    base
    cld
.ifdef ITEM_FOLLOWUP
    call .Lfollow_record
.endif
.ifdef HOMING_EVENTS
    call .Lhoming_after_contacts
.endif
.ifdef RARE_EVENTS
    call .Lrare_video_frame
.endif
    cmp dword ptr [ebx + capture], 0
    je .Lfind_pickup
    /* A contact near the shooter may have no effect. Save the first frame
       where a recorded moving-object contact gives its recipient recovery. */
    mov ecx, [ebx + hits_written]
.Lcapture_hit:
    test ecx, ecx
    jz .Lfind_pickup
    dec ecx
    imul edi, ecx, HIT_RECORD
    lea edi, [ebx + hits + edi]
    mov eax, [ebx + FRAME]
    cmp [edi], eax
    jne .Lfind_pickup
    imul edx, [edi + 4], CAR_SIZE
.ifdef HOMING_EVENTS
    cmp dword ptr [edi + 8], 23
    jne .Lcapture_hit
    cmp byte ptr [edi + 24], 4
    jne .Lcapture_hit
    mov esi, [edi + 28]
    sar esi, 1
    cmp [edi + 36], esi
    jle .Lfound_hit
    jmp .Lcapture_hit
.endif
.ifdef AI_EVENTS
    cmp dword ptr [ebx + ai_first_use], -1
    je .Lcapture_hit
    mov esi, [ebx + ai_object_id]
    cmp [edi + 8], esi
    jne .Lcapture_hit
    cmp word ptr [ebx + CARS + edx + 0x11a], 0
    jg .Lfound_hit
    cmp word ptr [ebx + CARS + edx + 0x136], 0xaa
    je .Lfound_hit
.endif
    test dword ptr [ebx + CARS + edx + 0xcc], 0x800000
    jz .Lcapture_hit
    test dword ptr [edi + 44], 0x800000
    jnz .Lcapture_hit
.Lfound_hit:
    mov [ebx + last_hit], eax
.Lfind_pickup:
.ifdef ROAD_TRANSITIONS
    call .Ltransition_after
    jmp .Lrecord
.endif
.ifdef CONTROL_INPUT
    jmp .Lrecord
.endif
.ifdef AI_EVENTS
    jmp .Lrecord
.endif
.ifdef RARE_EVENTS
    jmp .Lrecord
.endif
    mov eax, [ebx + player]
    imul esi, eax, CAR_SIZE
    lea esi, [ebx + CARS + esi]
    cmp dword ptr [ebx + pickup_frame], -1
    jne .Lalready_picked
    cmp dword ptr [esi + 0x114], -1
    je .Lrecord
    mov eax, [ebx + FRAME]
    mov [ebx + pickup_frame], eax
.Lalready_picked:
    cmp dword ptr [ebx + consumed_frame], -1
    jne .Lrecord
    cmp dword ptr [esi + 0x114], -1
    jne .Lrecord
    mov eax, [ebx + FRAME]
    mov [ebx + consumed_frame], eax
    lea edx, [ebx + pool_name]
    call .Lopen_output
    lea edx, [ebx + OBJECTS]
    mov ecx, 256 * 32
    call .Lwrite_chunk
    call .Lclose_output
.Lrecord:
    mov ecx, [ebx + written]
    cmp ecx, CAPACITY
    jae .Lflush
    imul edi, ecx, RECORD
    lea edi, [ebx + records + edi]
    emit FRAME
    emit LIGHTS
    emit DELTA
    mov eax, ebx
    stosd
    emit player
    emit seeded_frame
    emit pressed
    emit bonus_pointer
    mov edx, [ebx + bonus_pointer]
    movsx eax, word ptr [edx + 2]
    stosd
    movsx eax, word ptr [edx + 4]
    stosd
    mov eax, [ebx + bonus_slot]
    mov eax, [ebx + BONUS_TABLE + eax * 8 + 4]
    stosd
    emit 0x4cea2
    emit 0x6805c
    movzx eax, word ptr [ebx + 0x5294c]
    stosd
    movsx eax, word ptr [ebx + 0x5294e]
    stosd
    emit 0x684d8
    emit 0x5c461
    emit 0x5c45d
    emit 0x5c465
    emit arranged_frame
    lea esi, [ebx + CARS]
    mov ecx, 8
.Lcar:
    car_emit 0x24
    car_emit 0x44
    car_emit 0x2c
    car_emit 0xcc
    car_emit 0xd0
    car_emit 0x114
    car_emit 0x10c
    car_emit 0x110
    movsx eax, word ptr [esi + 0x118]
    stosd
    movsx eax, word ptr [esi + 0x11a]
    stosd
    movsx eax, word ptr [esi + 0x11c]
    stosd
    car_emit 0x124
    car_emit 0x134
    car_emit 0x60
    car_emit 0x70
    car_emit 0x78
    car_emit 0x7c
    movzx eax, word ptr [esi + 0xa2]
    stosd
    add esi, CAR_SIZE
    loop .Lcar
    lea esi, [ebx + OBJECTS]
    mov ecx, 4 * 32 / 4
    rep movsd
    inc dword ptr [ebx + written]
.ifdef GRID_DRIVE
    call .Lgrid_should_stop
    jc .Lflush
.endif
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + max_frame]
    jae .Lflush
.ifdef AI_EVENTS
    cmp word ptr [ebx + 0x59550], 0
    jne .Lflush
.endif
.ifdef AI_SECOND_USE
    mov edx, [ebx + ai_second_use]
    cmp edx, -1
    je .Lresume
    add edx, 10
    cmp eax, edx
    jae .Lflush
.endif
    cmp dword ptr [ebx + consumed_frame], -1
    je .Lresume
    sub eax, [ebx + consumed_frame]
    cmp eax, [ebx + frames_after_use]
    jae .Lflush
.Lresume:
    popad
    popfd
    ret

/* EBP and ESI here are the actual car and moving-object pointers selected by ROAD. */
observe_moving_hit:
    pushfd
    pushad
    base
    cld
    mov ecx, [ebx + hits_written]
    cmp ecx, HIT_CAPACITY
    jae .Lskip_hit
    imul edi, ecx, HIT_RECORD
    lea edi, [ebx + hits + edi]
    emit FRAME
    mov eax, ebp
    sub eax, ebx
    sub eax, CARS
    xor edx, edx
    mov ecx, CAR_SIZE
    div ecx
    stosd
    movzx eax, word ptr [esi]
    stosd
    movsx eax, word ptr [esi + 2]
    stosd
    movsx eax, word ptr [esi + 4]
    stosd
    mov eax, [esi + 6]
    stosd
    movzx eax, word ptr [esi + 0x0a]
    stosd
    car_emit 0x0c
    car_emit 0x14
    car_emit 0x18
    mov eax, [ebp + 0xd0]
    stosd
    mov eax, [ebp + 0xcc]
    stosd
    inc dword ptr [ebx + hits_written]
.Lskip_hit:
    popad
    popfd
    jmp original_sound

/* Called after ROAD's original per-frame presentation path. */
observe_presented:
    call original_end_scene
    pushfd
    pushad
    base
    cmp dword ptr [ebx + capture], 0
    je .Lpresent_resume
.ifdef ROAD_TRANSITIONS
    call .Ltransition_present
    jmp .Lpresent_resume
.endif
.ifdef CONTROL_INPUT
    call .Lcontrol_presented
    jmp .Lpresent_resume
.endif
.ifdef RARE_EVENTS
    call .Lrare_presented
    jmp .Lpresent_resume
.endif
.ifdef ITEM_FOLLOWUP
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + recovery_frame]
    jne .Lfollow_normal_images
    lea edx, [ebx + recovery_picture]
    call .Lpicture
.Lfollow_normal_images:
.endif
.ifdef HOMING_EVENTS
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + homing_effect_frame]
    jne .Lhoming_normal_images
    lea edx, [ebx + homing_effect_image]
    call .Lpicture
.Lhoming_normal_images:
.endif
.ifdef AI_EVENTS
.ifdef AI_SECOND_USE
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + ai_second_use]
    jne .Lai_first_image
    lea edx, [ebx + ai_picture_second]
    call .Lpicture
.Lai_first_image:
.endif
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + ai_first_use]
    jne .Lai_hit_image
    lea edx, [ebx + ai_picture]
    call .Lpicture
.Lai_hit_image:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + last_hit]
    jne .Lpresent_resume
    cmp byte ptr [ebx + saved_hit], 0
    jne .Lpresent_resume
    mov byte ptr [ebx + saved_hit], 1
    lea edx, [ebx + hit_image_name]
    call .Lpicture
    jmp .Lpresent_resume
.endif
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + pickup_frame]
    jne .Luse_image
    lea edx, [ebx + pickup_name]
    call .Lpicture
.Luse_image:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + consumed_frame]
    jne .Lhit_image
    lea edx, [ebx + use_name]
    call .Lpicture
.Lhit_image:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + last_hit]
    jne .Lpresent_resume
    cmp dword ptr [ebx + consumed_frame], -1
    je .Lpresent_resume
    cmp byte ptr [ebx + saved_hit], 0
    jne .Lpresent_resume
    mov byte ptr [ebx + saved_hit], 1
    lea edx, [ebx + hit_image_name]
    call .Lpicture
.Lpresent_resume:
    popad
    popfd
    ret

.Lpicture:
    call .Lopen_output
    mov edx, 0xa0000
    sub edx, [ebx + 0x155]
    mov ecx, 32000
    call .Lwrite_chunk
    add edx, 32000
    call .Lwrite_chunk
    cld
    lea edi, [ebx + palette_bytes]
    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    mov dx, 0x3c9
    mov ecx, 768
    rep insb
    lea edx, [ebx + palette_bytes]
    mov ecx, 768
    call .Lwrite_chunk
    jmp .Lclose_output

.Lread_options:
    lea edx, [ebx + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    push ebx
    movzx ebx, ax
    mov ecx, OPTION_BYTES
    mov edx, [esp]
    add edx, offset mode
    mov ax, 0x3f00
    int 0x21
    jc .Lerror
    cmp ax, OPTION_BYTES
    jne .Lerror
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    ret

.Lflush:
    lea edx, [ebx + output_name]
    call .Lopen_output
    lea edx, [ebx + records]
    imul edi, [ebx + written], RECORD
    call .Lwrite_all
    call .Lclose_output
    lea edx, [ebx + hits_name]
    call .Lopen_output
    lea edx, [ebx + hits]
    imul edi, [ebx + hits_written], HIT_RECORD
    call .Lwrite_all
    call .Lclose_output
.ifdef AI_EVENTS
    call .Lai_flush
.endif
.ifdef AI_TRAP_FOLLOWUP
    call .Lai_trap_flush
.endif
.ifdef CONTROL_INPUT
    call .Lcontrol_flush
.endif
.ifdef ROAD_TRANSITIONS
    call .Ltransition_flush
.endif
.ifdef GRID_FIXED_CONTACTS
    call .Lgrid_fixed_flush
.endif
.ifdef GRID_PACE_TRACE_FIRST
    call .Lgrid_pace_flush
.endif
.ifdef HOMING_EVENTS
    call .Lhoming_flush
.endif
.ifdef RARE_EVENTS
    call .Lrare_flush
.endif
.ifdef ITEM_FOLLOWUP
    call .Lfollow_flush
.endif
    mov ax, 0x4c00
    jmp .Lexit
.Lopen_output:
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    movzx eax, ax
    mov [ebx + handle], eax
    ret
.Lwrite_all:
    test edi, edi
    jz .Lwrite_done
    mov ecx, edi
    cmp ecx, 32768
    jbe .Lchunk
    mov ecx, 32768
.Lchunk:
    call .Lwrite_chunk
    add edx, ecx
    sub edi, ecx
    jmp .Lwrite_all
.Lwrite_done:
    ret
.Lwrite_chunk:
    push ebx
    push edx
    push ecx
    mov ebx, [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ecx
    pop edx
    pop ebx
    jc .Lerror
    cmp ax, cx
    jne .Lerror
    ret
.Lclose_output:
    push ebx
    mov ebx, [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    ret
.Lerror:
    mov ax, 0x4cfd
.Lexit:
    int 0x21
    hlt

.balign 4
mode: .long 0
bonus_slot: .long 0
bonus_distance: .long 0
approach: .long 0
lane_offset: .long 0
seed_speed: .long 0
delay_from_green: .long 0
delay_use: .long 0
max_frame: .long 0
arrange_rivals: .long 0
use_item: .long 1
frames_after_use: .long 180
capture: .long 0
launch_lane: .long 0x80000000
.ifdef ITEM_FOLLOWUP
follow_case: .long 0
draw_predecessor: .long 15
burst_spacing: .long 120
.endif
.ifdef RARE_EVENTS
rare_case: .long 0
rare_activate_after: .long 0
rare_other_slot: .long 3
.endif
.ifdef HOMING_EVENTS
homing_scenario: .long 0
homing_shield_ticks: .long 0
homing_stage_gap: .long 8
homing_stage_offset: .long 6
.endif
go_frame: .long -1
pickup_frame: .long -1
consumed_frame: .long -1
seeded_frame: .long -1
arranged_frame: .long -1
player: .long 0
bonus_pointer: .long 0
pressed: .long 0
written: .long 0
hits_written: .long 0
last_hit: .long -1
handle: .long 0
ready: .byte 0
saved_hit: .byte 0
input_name: .asciz "C:\\DRIVE.IN"
output_name: .asciz "C:\\BONUS.OUT"
hits_name: .asciz "C:\\HITS.OUT"
pool_name: .asciz "C:\\USEPOOL.OUT"
pickup_name: .asciz "C:\\PICKUP.VGA"
use_name: .asciz "C:\\USE.VGA"
hit_image_name: .asciz "C:\\HIT.VGA"
.balign 4
palette_bytes: .space 768
hits: .space HIT_CAPACITY * HIT_RECORD
records: .space CAPACITY * RECORD
.section .note.GNU-stack,"",@progbits
