.intel_syntax noprefix
.code32
.text
.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg, offset 1b
.endm

.global start_runtime_abi, start_setup_abi, start_exit_abi, start_run_abi
.global start_keyboard_irq, start_timer_irq, start_grip_poll_abi
.global hiscore_timer_error_message
.global hiscore_grip_attach, hiscore_grip_detach, hiscore_grip_call

start_runtime_abi:
    image_base eax
    push eax
    call hiscore_start_runtime
    pop eax
    ret

start_setup_abi:
    pushad
    image_base eax
    push eax
    call hiscore_read_setup
    add esp, 4
    cmp eax, 1
    popad
    ret

start_run_abi:
    image_base eax
    lea ecx, [eax + start_timer_irq]
    push ecx
    push eax
    call start_run_scene
    add esp, 8
    jmp start_exit_abi

start_exit_abi:
    sti
    cld
    image_base eax
    push eax
    call hiscore_exit_runtime

.macro preserve_call name, target
.global \name
\name:
    pushad
    call \target
    popad
    ret
.endm
preserve_call start_prepare_frame, start_le_prepare_frame
preserve_call start_poll_frame, start_le_poll_frame
preserve_call start_calibrate, start_le_calibrate
preserve_call start_restore_state, start_le_restore_state

preserve_call start_mixer_close, start_le_mixer_close
preserve_call start_mixer_stop, start_le_mixer_stop
preserve_call start_mod_start, start_le_mod_start
preserve_call start_mod_stop, start_le_mod_stop

.macro check_call name, target
.global \name
\name:
    pushad
    call \target
    setnc al
    movzx eax, al
    mov [esp + 28], eax
    popad
    ret
.endm
check_call start_mixer_open, start_le_mixer_open
check_call start_mixer_start, start_le_mixer_start

.macro decode name, target
.global \name
\name:
    pushad
    mov edi, [esp + 36]
    call \target
    jnc 1f
    mov eax, -1
1:  mov [esp + 28], eax
    popad
    ret
.endm
decode start_decode_song, start_le_decode_song
decode start_decode_effects, start_le_decode_effects

start_timer_irq:
    pushfd
    pushad
    cld
    image_base eax
    push eax
    call hiscore_timer_irq
    add esp, 4
    cmp eax, 2
    je .legacy
    test eax, eax
    jnz .chain
    popad
    popfd
    iret
.legacy:
    popad
    popfd
    jmp start_le_timer_irq
.chain:
    popad
    popfd
    jmp start_le_timer_chain

start_keyboard_irq:
    pushad
    in al, 0x60
    movzx eax, al
    push eax
    image_base eax
    push eax
    cld
    call hiscore_key_event
    add esp, 8
    jmp start_le_keyboard_ack

start_grip_poll_abi:
    pushad
    cld
    image_base eax
    push eax
    call hiscore_grip_poll
    add esp, 4
    popad
    ret

hiscore_grip_attach:
    pushad
    mov eax, [esp + 36]
    mov edx, [esp + 40]
    call start_le_grip_link
    mov [esp + 28], eax
    popad
    ret
preserve_call hiscore_grip_detach, start_le_grip_unlink

hiscore_grip_call:
    pushad
    mov esi, [esp + 36]
    mov eax, [esp + 40]
    mov ebx, [esp + 44]
    mov ecx, [esp + 48]
    xor edx, edx
    push ds
    push es
    call fword ptr [esi]
    pop es
    pop ds
    cld
    mov [esp + 28], eax
    popad
    ret

hiscore_timer_error_message:
    .ascii "START: unable to install IRQ0 timer.\r\n$"
.section .note.GNU-stack,"",@progbits
