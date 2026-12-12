.intel_syntax noprefix
.code32
.text

.macro image_base
    call 1f
1:  pop eax
    sub eax, offset 1b
.endm

.global intro2_setup_scene_abi
intro2_setup_scene_abi:
    pushad
    image_base
    push eax
    call intro2_setup_scene
    add esp,4
    popad
    ret

.global intro2_cancel_scene_abi
intro2_cancel_scene_abi:
    pushad
    image_base
    push eax
    call intro2_cancel_scene
    add esp,4
    test eax,eax
    popad
    jz intro2_scene_frame_preamble
    ret

.global intro2_run_stage_abi
intro2_run_stage_abi:
    pushad
    image_base
    push dword ptr [esp+28]
    push eax
    call intro2_run_stage
    add esp,8
    popad
    ret

.global intro2_scene_cup_step
intro2_scene_cup_step:
    pushad
    call intro2_legacy_cup_step
    mov eax,0
    setc al
    mov [esp+28],eax
    popad
    ret

.global intro2_scene_driver_step
intro2_scene_driver_step:
    pushad
    call intro2_legacy_driver_step
    jc 1f
    mov eax,-1
1:  mov [esp+28],eax
    popad
    ret

.global intro2_scene_set_lineup
intro2_scene_set_lineup:
    mov eax,[esp+4]
    jmp intro2_legacy_set_lineup

.section .note.GNU-stack,"",@progbits
