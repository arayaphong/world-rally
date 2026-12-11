.intel_syntax noprefix
.code32
.text
.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg, offset 1b
.endm

.global bigi_runtime_abi, bigi_setup_abi, bigi_exit_abi, bigi_run_abi
.global bigi_keyboard_irq, bigi_timer_irq, bigi_grip_poll_abi
.global hiscore_timer_error_message
.global hiscore_grip_attach, hiscore_grip_detach, hiscore_grip_call

bigi_runtime_abi:
    image_base eax
    push eax
    call hiscore_start_runtime
    pop eax
    ret

bigi_setup_abi:
    pushad
    image_base eax
    push eax
    call hiscore_read_setup
    add esp, 4
    cmp eax, 1
    popad
    ret

bigi_run_abi:
    image_base eax
    lea ecx, [eax + bigi_timer_irq]
    push ecx
    push eax
    call bigi_run_scene
    add esp, 8
    jmp bigi_exit_abi

bigi_exit_abi:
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
preserve_call bigi_prepare_frame_abi, bigi_le_prepare_frame
preserve_call bigi_poll_frame_abi, bigi_le_poll_frame
preserve_call bigi_calibrate_abi, bigi_le_calibrate
preserve_call bigi_restore_state_abi, bigi_le_restore_state

bigi_timer_irq:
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
    jmp bigi_le_timer_irq
.chain:
    popad
    popfd
    jmp bigi_le_timer_chain

bigi_keyboard_irq:
    pushad
    in al, 0x60
    movzx eax, al
    push eax
    image_base eax
    push eax
    cld
    call hiscore_key_event
    add esp, 8
    jmp bigi_le_keyboard_ack

bigi_grip_poll_abi:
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
    call bigi_le_grip_link
    mov [esp + 28], eax
    popad
    ret
preserve_call hiscore_grip_detach, bigi_le_grip_unlink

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
    .ascii "BIGI: unable to install IRQ0 timer.\r\n$"
.section .note.GNU-stack,"",@progbits
