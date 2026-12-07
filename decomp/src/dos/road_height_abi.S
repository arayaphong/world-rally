.intel_syntax noprefix
.code32
.text
.global road_height_contact_abi, road_height_recover_abi, road_height_prepare_abi
.global road_height_air_abi, road_height_surface_ticks_abi, road_height_integrate_abi
.global road_height_recovery_effect, road_height_landing_effect, road_height_takeoff_effect
.extern road_height_contact, road_height_recover, road_height_prepare
.extern road_height_air, road_height_surface_ticks, road_height_integrate
.extern road_height_contact_resume, road_height_recover_resume, road_height_prepare_resume
.extern road_height_speed_resume, road_height_steering_resume, road_height_after_steering_resume
.extern road_height_surface_ticks_resume, road_height_integrate_resume
.extern road_le_recovery_effect, road_le_landing_effect, road_le_takeoff_effect

.macro image_base
    call 1f
1:
    pop eax
    sub eax, offset 1b
.endm

/* The ground sampler already saved the caller's registers with PUSHAD. */
road_height_contact_abi:
    image_base
    push eax
    push edi
    push esi
    call road_height_contact
    add esp, 12
    jmp road_height_contact_resume

road_height_recover_abi:
    pushad
    image_base
    push eax
    push edi
    push ebp
    push esi
    call road_height_recover
    add esp, 16
    mov [esp + 8], eax
    popad
    jmp road_height_recover_resume

road_height_prepare_abi:
    pushad
    push ebp
    push esi
    call road_height_prepare
    add esp, 8
    popad
    jmp road_height_prepare_resume

road_height_air_abi:
    pushad
    lea ecx, [esp + 8]
    image_base
    push eax
    push edi
    push ecx
    push esi
    call road_height_air
    add esp, 16
    cmp eax, 1
    je .Lsteering
    cmp eax, 2
    je .Lafter_steering
    popad
    jmp road_height_speed_resume
.Lsteering:
    popad
    jmp road_height_steering_resume
.Lafter_steering:
    popad
    jmp road_height_after_steering_resume

road_height_surface_ticks_abi:
    pushad
    push esi
    call road_height_surface_ticks
    add esp, 4
    mov [esp + 28], ax
    popad
    jmp road_height_surface_ticks_resume

road_height_integrate_abi:
    pushad
    image_base
    push dword ptr [eax + 0x14200]
    push esi
    call road_height_integrate
    add esp, 8
    popad
    jmp road_height_integrate_resume

.macro effect_bridge name, target
\name:
    push esi
    mov esi, [esp + 8]
    call \target
    pop esi
    ret
.endm

effect_bridge road_height_recovery_effect, road_le_recovery_effect
effect_bridge road_height_landing_effect, road_le_landing_effect
effect_bridge road_height_takeoff_effect, road_le_takeoff_effect

.section .note.GNU-stack,"",@progbits
