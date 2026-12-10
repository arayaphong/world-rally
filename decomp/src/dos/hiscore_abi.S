.intel_syntax noprefix
.code32
.text
.global hiscore_run_scene_abi, hiscore_check_video_mode, hiscore_timer_irq_abi
.global hiscore_start_legacy_timer
.global hiscore_text_abi, hiscore_number_abi
.global hiscore_write_rgb8_abi, hiscore_write_dac_abi
.global hiscore_keyboard_irq
.global hiscore_start_runtime_abi, hiscore_exit_runtime_abi
.global hiscore_read_setup_abi, hiscore_enable_input_driver

/* The LE loader enters with a flat data selector. The C scene returns its
   DOS result in the existing status slot for the shared exit path. */
hiscore_run_scene_abi:
    cld
    call 1f
1:
    pop eax
    lea ecx, [eax + hiscore_timer_irq_abi - 1b]
    sub eax, offset 1b
    push ecx
    push eax
    call hiscore_run_scene
    add esp, 8
    jmp hiscore_exit_entry

hiscore_start_runtime_abi:
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call hiscore_start_runtime
    add esp, 4
    ret

hiscore_exit_runtime_abi:
    sti
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call hiscore_exit_runtime

/* The startup tests carry before checking the setup version byte. */
hiscore_read_setup_abi:
    pushad
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call hiscore_read_setup
    add esp, 4
    cmp eax, 1
    popad
    ret

hiscore_enable_input_driver:
    pushad
    call hiscore_le_enable_input_driver
    popad
    ret

hiscore_check_video_mode:
    push ebx
    call hiscore_le_check_video_mode
    setnc al
    movzx eax, al
    pop ebx
    ret

/* The original calibration uses BX for the period, which C callers preserve. */
hiscore_start_legacy_timer:
    pushad
    call hiscore_le_timer_start
    popad
    ret

/* Return through IRET, the saved BIOS vector, or the original device path.
   Restore the interrupted registers and flags before every transfer. */
hiscore_timer_irq_abi:
    pushfd
    pushad
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call hiscore_timer_irq
    add esp, 4
    cmp eax, 2
    je .legacy_timer_irq
    test eax, eax
    jnz .chain_timer_irq
    popad
    popfd
    iret
.chain_timer_irq:
    popad
    popfd
    jmp hiscore_le_timer_chain
.legacy_timer_irq:
    popad
    popfd
    jmp hiscore_le_timer_irq

.macro drawing_entry symbol, routine, number=0
\symbol:
    pushfd
    pushad
    cld
    push edi
.if \number
    push ebx
.endif
    push eax
    call 1f
1:
    pop ecx
    sub ecx, offset 1b
    push ecx
    call \routine
    add esp, 12 + 4 * \number
    popad
    popfd
    ret
.endm

drawing_entry hiscore_text_abi, hiscore_draw_text
drawing_entry hiscore_number_abi, hiscore_draw_number, 1

/* Legacy callers pass the first DAC index in AL, count in ECX, and RGB in ESI. */
.macro palette_writer symbol, shift
\symbol:
    pushfd
    pushad
    cld
    push \shift
    push ecx
    movzx eax, al
    push eax
    push esi
    call hiscore_palette_write
    add esp, 16
    popad
    popfd
    ret
.endm

palette_writer hiscore_write_rgb8_abi, 2
palette_writer hiscore_write_dac_abi, 0

/* The game installs this entry as IRQ1. The original epilogue owns the PIC
   acknowledgement, POPAD, and IRET, including the interrupted flag state. */
hiscore_keyboard_irq:
    pushad
    in al, 0x60
    movzx eax, al
    push eax
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    cld
    call hiscore_key_event
    add esp, 8
    jmp hiscore_le_keyboard_ack

.section .note.GNU-stack,"",@progbits
