/* Linked after the Scotland scene probe. This extension supplies key state and reads it back through the original car loop. */
.text
.global observe_control_input
.extern original_clear_car_sound

.equ CONTROL_ROW, 52
.equ CONTROL_PREVIEW, 0x511da
.equ CONTROL_FAST, 0x511de
.equ CONTROL_SLOW, 0x511e2

/* Each post-green phase is end frame relative to green, followed by the six-key mask. */
.Lcontrol_drive:
    mov eax, [ebx + LIGHTS]
    test eax, eax
    jle .Lcontrol_green
    mov dword ptr [ebx + control_phase], -1
    cmp eax, 60
    jg .Lkeys
    mov eax, [ebx + mode]
    mov [ebx + pressed], eax
    jmp .Lkeys

.Lcontrol_green:
    cmp dword ptr [ebx + go_frame], -1
    jne .Lcontrol_select_keys
    mov eax, [ebx + FRAME]
    mov [ebx + go_frame], eax
.Lcontrol_select_keys:
    mov eax, [ebx + FRAME]
    sub eax, [ebx + go_frame]
    lea edi, [ebx + control_phases]
    xor ecx, ecx
.Lcontrol_next_phase:
    cmp eax, [edi]
    jb .Lcontrol_set_mask
    add edi, 8
    inc ecx
    jmp .Lcontrol_next_phase
.Lcontrol_set_mask:
    mov [ebx + control_phase], ecx
    mov eax, [edi + 4]
    mov [ebx + pressed], eax
    jmp .Lkeys

observe_control_input:
    pushfd
    pushad
    base
    cld
    mov eax, [esi + 0xcc]
    and eax, 3
    cmp eax, 3
    jne .Lcontrol_observed
    cmp dword ptr [ebx + control_written], CAPACITY
    jae .Lcontrol_observed
    imul edi, [ebx + control_written], CONTROL_ROW
    lea edi, [ebx + control_rows + edi]
    emit FRAME
    emit control_phase
    emit DELTA
    emit LIGHTS
    emit pressed
    car_emit 0xcc
    car_emit 0x2c
    car_emit 0x44
    car_emit 0x24
    emit CONTROL_PREVIEW
    emit CONTROL_FAST
    emit CONTROL_SLOW
    movzx eax, word ptr [ebx + 0x59550]
    stosd
    inc dword ptr [ebx + control_written]
.Lcontrol_observed:
    popad
    popfd
    jmp original_clear_car_sound

.Lcontrol_presented:
    mov eax, [ebx + FRAME]
    sub eax, [ebx + go_frame]
    cmp eax, 108
    je .Lcapture_pedals
    cmp eax, 167
    je .Lcapture_steering
    cmp eax, 248
    je .Lcapture_right
    ret
.Lcapture_pedals:
    lea edx, [ebx + pedals_name]
    jmp .Lpicture
.Lcapture_steering:
    lea edx, [ebx + steering_name]
    jmp .Lpicture
.Lcapture_right:
    lea edx, [ebx + right_name]
    jmp .Lpicture

.Lcontrol_flush:
    lea edx, [ebx + control_name]
    call .Lopen_output
    lea edx, [ebx + control_rows]
    imul edi, [ebx + control_written], CONTROL_ROW
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
control_phases:
    .long 100, 1  /* throttle */
    .long 120, 3  /* throttle and brake */
    .long 140, 0  /* no keys */
    .long 155, 2  /* brake */
    .long 176, 13 /* throttle and both steering keys */
    .long 193, 5  /* throttle and left */
    .long 205, 1  /* throttle, release left */
    .long 224, 9  /* throttle and right while turning inertia remains */
    .long 251, 9  /* keep both keys held */
    .long 281, 2  /* brake */
    .long 284, 16 /* fifth action key */
    .long 287, 32 /* sixth action key */
    .long -1, 0  /* no keys until capture ends */
control_phase: .long -1
control_written: .long 0
control_name: .asciz "C:\\CTRL.OUT"
pedals_name: .asciz "C:\\PEDALS.VGA"
steering_name: .asciz "C:\\STEER.VGA"
right_name: .asciz "C:\\RIGHT.VGA"
.balign 4
control_rows: .space CAPACITY * CONTROL_ROW
