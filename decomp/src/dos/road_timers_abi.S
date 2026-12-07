.intel_syntax noprefix
.code32
.text
.global road_timers_speed_abi, road_timers_flags_abi, road_timers_icon_abi
.global road_timers_command_abi, road_timers_target_abi
.extern road_timers_before_speed, road_timers_store_flags, road_timers_icon
.extern road_timers_after_command, road_timers_expire_target
.extern road_timers_speed_resume, road_timers_flags_resume, road_timers_target_resume

.macro frame_and_base
    pushad
    mov ecx, esp
    call 1f
1:
    pop eax
    sub eax, offset 1b
.endm

road_timers_speed_abi:
    frame_and_base
    push ecx
    push eax
    push esi
    call road_timers_before_speed
    add esp, 12
    popad
    jmp road_timers_speed_resume

road_timers_flags_abi:
    pushad
    push ebp
    push esi
    call road_timers_store_flags
    add esp, 8
    popad
    jmp road_timers_flags_resume

road_timers_icon_abi:
    frame_and_base
    push ecx
    push eax
    push esi
    call road_timers_icon
    add esp, 12
    popad
    ret

road_timers_command_abi:
    frame_and_base
    push ecx
    push eax
    push esi
    call road_timers_after_command
    add esp, 12
    popad
    ret

road_timers_target_abi:
    frame_and_base
    push ecx
    push eax
    call road_timers_expire_target
    add esp, 8
    popad
    jmp road_timers_target_resume

.section .note.GNU-stack,"",@progbits
