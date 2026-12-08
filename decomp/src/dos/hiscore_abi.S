.intel_syntax noprefix
.code32
.text
.global hiscore_load_abi, hiscore_compose_abi, hiscore_index_abi, hiscore_update_abi, hiscore_background_abi
.global hiscore_text_abi, hiscore_number_abi, hiscore_present_abi
.global hiscore_directory, hiscore_writable, hiscore_open_score, hiscore_file_size
.global hiscore_palette_seed_abi, hiscore_palette_start_abi, hiscore_palette_tick_abi
.global hiscore_write_rgb8_abi, hiscore_write_dac_abi
.global hiscore_keyboard_irq
.global hiscore_music_start_abi, hiscore_music_stop_abi, hiscore_music_volume_abi
.global hiscore_music_fade_abi, hiscore_music_frame_abi

.macro scene_entry symbol, routine, returns_carry=0
\symbol:
    pushad
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call \routine
    add esp, 4
.if \returns_carry
    /* The scene loop consumes the old update routine's carry result. */
    shr eax, 1
.endif
    popad
    ret
.endm

scene_entry hiscore_load_abi, hiscore_load_scores
scene_entry hiscore_compose_abi, hiscore_compose
scene_entry hiscore_index_abi, hiscore_index_rows
scene_entry hiscore_update_abi, hiscore_update, 1
scene_entry hiscore_background_abi, hiscore_background
scene_entry hiscore_present_abi, hiscore_present
scene_entry hiscore_palette_seed_abi, hiscore_palette_seed
scene_entry hiscore_palette_start_abi, hiscore_palette_start
scene_entry hiscore_palette_tick_abi, hiscore_palette_tick

hiscore_directory:
    pushad
    mov edx, [esp + 36]
    call hiscore_le_directory
    popad
    ret

hiscore_writable:
    pushad
    mov edx, [esp + 36]
    call hiscore_le_writable
    setnc al
    movzx eax, al
    mov [esp + 28], eax
    popad
    ret

hiscore_open_score:
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
    mov edx, [esp + 36]
    call hiscore_le_open
    mov eax, [ebx + 0x4e8]
    mov [esp + 28], eax
    popad
    ret

hiscore_file_size:
    jmp hiscore_le_size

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

/* The embedded WAV engine uses flat DS and ES. Preserve the game's registers
   and flags around its cdecl calls, including when chaining the frame loop. */
.macro music_entry symbol, routine, image=0, next=0
\symbol:
    pushfd
    pushad
    push es
    push ds
    pop es
    cld
.if \image
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
.endif
    call \routine
.if \image
    add esp, 4
.endif
    pop es
    popad
    popfd
.if \next
    jmp hiscore_le_frame
.else
    ret
.endif
.endm

music_entry hiscore_music_start_abi, hiscore_music_start, 1
music_entry hiscore_music_stop_abi, wav_stop
music_entry hiscore_music_volume_abi, hiscore_music_volume, 1
music_entry hiscore_music_fade_abi, hiscore_music_fade, 1
music_entry hiscore_music_frame_abi, wav_poll, 0, 1

.section .note.GNU-stack,"",@progbits
