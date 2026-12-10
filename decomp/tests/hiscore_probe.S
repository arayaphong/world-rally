/* Capture the composed sheet and named VGA frames inside DOSBox. */
.intel_syntax noprefix
.code32
.text
.global observe_pages, observe_update, observe_vga
.global observe_initial_palette, observe_palette_start, observe_palette_tick
.extern original_compose, original_update, original_vga
.extern original_initial_palette, original_palette_start, original_palette_tick
.extern text_entry, number_entry
.extern rgb8_writer, dac_writer

.equ vga_base, 0xa0000
.equ vga_frame_size, 320 * 200
.equ shared_size, 219
.equ fade_mode, 0x2381d
.equ fade_latch, 0x2382d
.equ fade_shade, 0x23832
.equ scene_ticks, 0x1451c
.equ palette_record_size, 8 + 768
.equ palette_records, 36

.macro image_base
    call 1f
1:
    pop ebp
    sub ebp, offset 1b
.endm

/* New builds call the scene steps with cdecl. The reference steps use their
   original register ABI and take no stack arguments. */
.macro scene_call routine, arguments=1
.ifdef C_DISPATCH
    .if \arguments == 2
        push dword ptr [esp + 8]
    .endif
    push dword ptr [esp + 4 * \arguments]
.endif
    call \routine
.ifdef C_DISPATCH
    lea esp, [esp + 4 * \arguments]
.endif
.endm

.ifdef SCORE_AUDIT
.global observe_score_load, observe_shared_in, observe_shared_out
.extern original_score_load, original_shared_in, original_shared_out
observe_score_load:
    scene_call original_score_load
    pushfd
    pushad
    image_base
    mov esi, [ebp + 0x449bf]
    mov eax, [ebp + 0x44]
    sub eax, esi
    mov [ebp + score_span], eax
    lea edx, [ebp + score_load_path]
    mov ecx, 512
    call write_file
    lea edx, [ebp + score_span_path]
    lea esi, [ebp + score_span]
    mov ecx, 4
    call write_file
    popad
    popfd
    ret

observe_shared_in:
    scene_call original_shared_in
    pushfd
    pushad
    image_base
    lea edx, [ebp + shared_in_path]
    lea esi, [ebp + 0x2420e]
    mov ecx, shared_size
    call write_file
    popad
    popfd
    ret

observe_shared_out:
    scene_call original_shared_out
    pushfd
    pushad
    image_base
    lea edx, [ebp + shared_out_path]
    mov esi, vga_base + vga_frame_size
    sub esi, [ebp + 0x49d]
    mov ecx, shared_size
    call write_file
    popad
    popfd
    ret

score_load_path: .asciz "C:\\LOAD.IN"
score_span_path: .asciz "C:\\LOAD.OUT"
score_span: .long 0
shared_in_path: .asciz "C:\\SHARED.IN"
shared_out_path: .asciz "C:\\SHARED.OUT"
.endif

.ifdef ASSET_AUDIT
.global observe_assets
.extern original_portrait_load
observe_assets:
    scene_call original_portrait_load
    pushfd
    pushad
    cld
    image_base
    lea edx, [ebp + cod_path]
    lea esi, [ebp + 0x14944]
    mov ecx, 0x20f92 - 0x14944
    call write_file
    lea edx, [ebp + flags_path]
    lea esi, [ebp + 0x46278]
    mov ecx, 8992
    call write_file
    lea edx, [ebp + portraits_path]
    mov esi, [ebp + 0x24556]
    mov ecx, 4384
    call write_file
    lea edx, [ebp + glyph_map_path]
    lea esi, [ebp + 0x146b1]
    mov ecx, 256
    call write_file

    /* Normalize pointers against their bases before comparing loaded layouts. */
    lea edi, [ebp + asset_layout]
    mov ebx, [ebp + 0x24556]
    lea esi, [ebp + 0x448fd]
    mov ecx, 12
.tiles:
    lodsd
    sub eax, ebx
    stosd
    loop .tiles
    mov eax, [ebp + 0x44bd4]
    sub eax, ebx
    stosd
    mov eax, [ebp + 0x44bd8]
    sub eax, ebx
    stosd
    mov eax, [ebp + 0x44]
    sub eax, ebx
    stosd
    mov eax, [ebp + 0x48598]
    sub eax, ebp
    stosd
    lea esi, [ebp + 0x45d7c]
    mov ecx, 4
.waves:
    lodsd
    sub eax, ebp
    stosd
    loop .waves
    lea edx, [ebp + asset_layout_path]
    lea esi, [ebp + asset_layout]
    mov ecx, 20 * 4
    call write_file
    popad
    popfd
    ret

cod_path: .asciz "C:\\CODS.OUT"
flags_path: .asciz "C:\\FLAGS.OUT"
portraits_path: .asciz "C:\\PORT.OUT"
glyph_map_path: .asciz "C:\\GLYPHMAP.OUT"
asset_layout_path: .asciz "C:\\LAYOUT.OUT"
asset_layout: .space 20 * 4
.endif

.ifdef LIFECYCLE_AUDIT
.global observe_scene_begin, observe_scene_clear, observe_scene_end
.extern original_scene_begin, original_scene_clear, original_scene_end

/* Preserve the actual RALLY settings while using a nonzero test pattern to
   exercise all 219 bytes and the boundary immediately after the block. */
observe_scene_begin:
    pushfd
    pushad
    cld
    image_base
    mov esi, vga_base + vga_frame_size
    sub esi, [ebp + 0x49d]
    lea edi, [ebp + real_shared]
    mov ecx, shared_size + 2
    rep movsb

    mov edi, vga_base
    sub edi, [ebp + 0x49d]
    mov eax, 0x4a4a4a4a
    mov ecx, vga_frame_size / 4
    rep stosd
    mov ecx, shared_size
.seed_shared:
    mov al, cl
    stosb
    loop .seed_shared
    mov word ptr [edi], 0x3d7a
    popad
    popfd
    scene_call original_scene_begin

    pushfd
    pushad
    image_base
    lea edx, [ebp + initial_vga_path]
    mov esi, vga_base
    sub esi, [ebp + 0x49d]
    mov ecx, vga_frame_size + shared_size + 2
    call write_file
    lea edx, [ebp + saved_shared_path]
    lea esi, [ebp + 0x2420e]
    mov ecx, shared_size
    call write_file
    popad
    popfd
    ret

observe_scene_clear:
    pushfd
    pushad
    cld
    image_base
    cmp byte ptr [ebp + scene_clear_seen], 0
    jne .unobserved_clear
    mov byte ptr [ebp + scene_clear_seen], 1
    mov edi, [ebp + 0x984]
    mov al, [edi - 1]
    mov ah, [edi + vga_frame_size]
    mov [ebp + frame_guards], ax
    mov byte ptr [edi - 1], 0x69
    mov byte ptr [edi + vga_frame_size], 0x96
    mov eax, 0x5e5e5e5e
    mov ecx, vga_frame_size / 4
    rep stosd
    popad
    popfd
    scene_call original_scene_clear

    pushfd
    pushad
    image_base
    lea edx, [ebp + clear_frame_path]
    mov esi, [ebp + 0x984]
    dec esi
    mov ecx, vga_frame_size + 2
    call write_file
    mov edi, [ebp + 0x984]
    mov ax, [ebp + frame_guards]
    mov [edi - 1], al
    mov [edi + vga_frame_size], ah
    popad
    popfd
    ret
.unobserved_clear:
    popad
    popfd
    jmp original_scene_clear

observe_scene_end:
    pushfd
    pushad
    cld
    image_base
    mov edi, vga_base + vga_frame_size
    sub edi, [ebp + 0x49d]
    mov al, 0xa5
    mov ecx, shared_size
    rep stosb
    mov word ptr [edi], 0x4ba2
    popad
    popfd
    scene_call original_scene_end

    pushfd
    pushad
    cld
    image_base
    lea edx, [ebp + restored_shared_path]
    mov esi, vga_base + vga_frame_size
    sub esi, [ebp + 0x49d]
    mov ecx, shared_size + 2
    call write_file
    mov edi, vga_base + vga_frame_size
    sub edi, [ebp + 0x49d]
    lea esi, [ebp + real_shared]
    mov ecx, shared_size + 2
    rep movsb
    popad
    popfd
    ret

initial_vga_path: .asciz "C:\\INITVGA.OUT"
saved_shared_path: .asciz "C:\\SAVED.OUT"
clear_frame_path: .asciz "C:\\CLEAR.OUT"
restored_shared_path: .asciz "C:\\RESTORE.OUT"
scene_clear_seen: .byte 0
frame_guards: .word 0
real_shared: .space shared_size + 2
.endif

.ifdef TIMER_AUDIT
.global observe_timer_start, observe_timer_stop
.extern original_timer_start, original_timer_stop
.equ timer_sample_bytes, 25

observe_timer_start:
    pushfd
    pushad
    image_base
    lea edi, [ebp + timer_trace]
    call sample_timer
    popad
    popfd
    scene_call original_timer_start, 2
    pushfd
    pushad
    image_base
    lea edi, [ebp + timer_trace + timer_sample_bytes]
    call sample_timer
.ifdef IRQ0_FAULT_COUNT
    cmp dword ptr [esp + 28], 0
    jne .timer_started
    call write_timer_trace
.timer_started:
.endif
    popad
    popfd
    ret

observe_timer_stop:
    scene_call original_timer_stop
    pushfd
    pushad
    image_base
    lea edi, [ebp + timer_trace + 2 * timer_sample_bytes]
    call sample_timer
    call write_timer_trace
    popad
    popfd
    ret

write_timer_trace:
    lea edx, [ebp + timer_trace_path]
    lea esi, [ebp + timer_trace]
    mov ecx, timer_trace_end - timer_trace
    call write_file
    ret

/* Snapshot the IRQ0 vector and latch PIT status with interrupts disabled.
   This read-back command leaves the running counter untouched. */
sample_timer:
    mov ax, 0x900
    int 0x31
    mov [edi + 24], al
    push ax
    mov ax, 0x204
    mov bx, 8
    int 0x31
    jc .timer_done
    mov [edi], edx
    mov [edi + 4], cx
    mov al, 0xe2
    out 0x43, al
    in al, 0x40
    and al, 0x3f
    mov [edi + 6], al
    in al, 0x21
    and al, 1
    mov [edi + 7], al
    mov eax, 0x46c
    sub eax, [ebp + 0x49d]
    mov eax, [eax]
    mov [edi + 8], eax
    mov ax, [ebp + 0x14510]
    mov [edi + 12], ax
    mov ax, [ebp + 0x1451a]
    mov [edi + 14], ax
    mov eax, [ebp + 0x1451c]
    mov [edi + 16], eax
    mov [edi + 20], ebp
.timer_done:
    pop ax
    int 0x31
    ret

timer_trace_path: .asciz "C:\\TIMER.OUT"
timer_trace: .space 3 * timer_sample_bytes
.ifdef IRQ0_FAULT_COUNT
irq0_fault_calls: .long 0
irq0_fault_rejections: .long 0
.endif
timer_trace_end:

.ifdef IRQ0_FAULT_COUNT
.global simulate_irq0_result
/* Replaces INT 31h and SETNC AL at the C DPMI vector service boundary. */
simulate_irq0_result:
    push ebp
    image_base
    cmp ax, IRQ0_FAULT_FUNCTION
    jne .irq0_real_call
    inc dword ptr [ebp + irq0_fault_calls]
    cmp dword ptr [ebp + irq0_fault_rejections], IRQ0_FAULT_COUNT
    jae .irq0_real_call
    inc dword ptr [ebp + irq0_fault_rejections]
    stc
    jmp .irq0_status
.irq0_real_call:
    int 0x31
.irq0_status:
    setnc al
    pop ebp
    ret
.endif
.endif

.ifdef RETRACE_AUDIT
.global observe_display_measurement, observe_split_configuration, observe_split_stop
.extern original_measure_display, original_configure_split, original_timer_stop
.equ vga_window_dwords, 65536 / 4

observe_display_measurement:
    pushad
    image_base
    mov byte ptr [ebp + 0x22], 1
    in al, 0x21
    mov [ebp + retrace_pic_before], al
    mov ax, 0x902
    int 0x31
    mov [ebp + retrace_irq_before], al
    mov eax, 0x7d7d7d7d
    mov edi, [ebp + 0x984]
    mov ecx, vga_window_dwords
    rep stosd
    mov edi, vga_base
    sub edi, [ebp + 0x49d]
    mov ecx, vga_window_dwords
    rep stosd
    popad
    scene_call original_measure_display

    pushad
    image_base
    mov byte ptr [ebp + 0x22], 0
    in al, 0x21
    mov [ebp + retrace_pic_after], al
    mov ax, 0x902
    int 0x31
    mov [ebp + retrace_irq_after], al
    mov eax, [ebp + 0x233f2]
    mov [ebp + retrace_frame_ticks], eax
    mov eax, [ebp + 0x233f6]
    mov [ebp + retrace_copy_ticks], eax
    mov eax, [ebp + 0x233fa]
    mov [ebp + retrace_ratio], eax
    xor eax, eax
    mov edi, [ebp + 0x984]
    mov ecx, vga_window_dwords
    repe scasd
    sete byte ptr [ebp + retrace_ram_zero]
    mov edi, vga_base
    sub edi, [ebp + 0x49d]
    mov ecx, vga_window_dwords
    repe scasd
    sete byte ptr [ebp + retrace_vga_zero]
    popad
    ret

/* Enable the split calculation for this call while the keyboard IRQ path is idle. */
observe_split_configuration:
    pushad
    image_base
    mov ax, 0x900
    int 0x31
    mov [ebp + retrace_saved_irq], ax
    mov byte ptr [ebp + 0x22], 1
    mov ax, [ebp + 0x14510]
    mov [ebp + retrace_period], ax
    popad
    scene_call original_configure_split
    pushad
    image_base
    mov ax, [ebp + 0x22f45]
    mov [ebp + retrace_split_delay], ax
    mov byte ptr [ebp + 0x22], 0
    mov ax, [ebp + retrace_saved_irq]
    int 0x31
    popad
    ret

observe_split_stop:
    scene_call original_timer_stop
    pushad
    image_base
    lea edx, [ebp + retrace_trace_path]
    lea esi, [ebp + retrace_frame_ticks]
    mov ecx, retrace_saved_irq - retrace_frame_ticks
    call write_file
    popad
    ret

retrace_trace_path: .asciz "C:\\RETRACE.OUT"
retrace_frame_ticks: .long 0
retrace_copy_ticks: .long 0
retrace_ratio: .long 0
retrace_period: .word 0
retrace_split_delay: .word 0
retrace_ram_zero: .byte 0
retrace_vga_zero: .byte 0
retrace_pic_before: .byte 0
retrace_pic_after: .byte 0
retrace_irq_before: .byte 0
retrace_irq_after: .byte 0
retrace_saved_irq: .word 0
.endif

observe_pages:
    scene_call original_compose
    pushfd
    pushad
    image_base
    lea edx, [ebp + score_path]
    mov esi, [ebp + 0x449bf]
    mov ecx, 512
    call write_file
    lea edx, [ebp + pages_path]
    mov esi, [ebp + 0x2455a]
    mov ecx, 64000
    mov edi, 4
    call write_blocks
    call observe_glyphs
    popad
    popfd
    ret

/* Use the original register entry points on a nonzero, private background. */
observe_glyphs:
    cld
    push dword ptr [ebp + 0x146a5]
    push dword ptr [ebp + 0x146a9]
    push dword ptr [ebp + 0x146ad]
    lea edi, [ebp + glyph_canvas]
    mov eax, 0x7d7d7d7d
    mov ecx, 16000
    rep stosd

    lea eax, [ebp + 0x14944]
    mov [ebp + 0x146a5], eax
    mov dword ptr [ebp + 0x146a9], 8
    mov dword ptr [ebp + 0x146ad], 99
    lea edi, [ebp + glyph_canvas + 4 * 320 + 4]
    mov ecx, 99
    mov edx, 10
    call glyph_grid

    lea esi, [ebp + number_cases]
    lea edi, [ebp + glyph_canvas + 4 * 320 + 172]
    mov ecx, (numbers_end - number_cases) / 8
.number:
    mov eax, [esi]
    mov ebx, [esi + 4]
    pushad
    call number_entry
    popad
    add edi, 10 * 320
    add esi, 8
    loop .number

    lea eax, [ebp + 0x177d8]
    mov [ebp + 0x146a5], eax
    mov dword ptr [ebp + 0x146a9], 16
    mov dword ptr [ebp + 0x146ad], 43
    lea edi, [ebp + glyph_canvas + 102 * 320 + 4]
    mov ecx, 43
    mov edx, 18
    call glyph_grid

    lea eax, [ebp + 0x16f34]
    mov [ebp + 0x146a5], eax
    mov dword ptr [ebp + 0x146a9], 8
    mov dword ptr [ebp + 0x146ad], 11
    lea edi, [ebp + glyph_canvas + 158 * 320 + 4]
    mov ecx, 11
    mov edx, 18
    call glyph_grid

    lea edx, [ebp + glyph_path]
    lea esi, [ebp + glyph_canvas]
    mov ecx, 64000
    call write_file
    pop dword ptr [ebp + 0x146ad]
    pop dword ptr [ebp + 0x146a9]
    pop dword ptr [ebp + 0x146a5]
    ret

/* Sixteen columns. Plot each table entry by the byte that selects it. */
glyph_grid:
    lea esi, [ebp + 0x147b1]
    mov ebx, 16
.glyph:
    mov al, [esi]
    mov [ebp + glyph_string], al
    lea eax, [ebp + glyph_string]
    call text_entry
    inc esi
    mov eax, [ebp + 0x146a9]
    add eax, 2
    add edi, eax
    dec ebx
    jne .next_glyph
    shl eax, 4
    sub edi, eax
    imul eax, edx, 320
    add edi, eax
    mov ebx, 16
.next_glyph:
    loop .glyph
    ret

observe_update:
    pushfd
    pushad
    image_base
    mov eax, [ebp + frame]
.ifdef FORCE_PAGES
    /* Sample all four pages and the first four rows of a page transition. */
    sub eax, 39
    cmp eax, 4
    ja .hold_first
    mov ecx, eax
    mov edx, [ebp + sample_rows + ecx * 4]
    jmp .pin_page
.hold_first:
    xor edx, edx
.pin_page:
    mov [ebp + 0x448e6], edx
    mov dword ptr [ebp + 0x459d3], 0x100000
.endif
    cmp byte ptr [ebp + 0x903], 0
    je .no_escape
    cmp dword ptr [ebp + escape_seen], 0
    jne .no_escape
    mov eax, [ebp + frame]
    mov [ebp + escape_seen], eax
    lea edx, [ebp + escape_path]
    lea esi, [ebp + escape_seen]
    mov ecx, 4
    call write_file
    mov al, '6'
    call capture_vga
.no_escape:
.ifdef KEY_TRACE
    call record_key_before
.endif
    popad
    popfd
.ifdef FORCE_PAGES
    jmp original_update
.else
    scene_call original_update
    pushfd
    pushad
    image_base
.ifdef KEY_TRACE
    call record_key_after
.endif
    mov eax, [ebp + 0x448e6]
    cmp eax, 200
    jne .scroll_done
    cmp dword ptr [ebp + first_scroll], 0
    jne .scroll_done
    mov eax, [ebp + frame]
    mov [ebp + first_scroll], eax
    lea edx, [ebp + scroll_path]
    lea esi, [ebp + first_scroll]
    mov ecx, 4
    call write_file
.scroll_done:
.ifdef GRIP_IRQ_AUDIT
    cmp dword ptr [ebp + 0x2455e], 0
    je .grip_fade_recorded
    cmp dword ptr [ebp + grip_fade_seen], 0
    jne .grip_fade_recorded
    mov eax, [ebp + frame]
    mov [ebp + grip_fade_seen], eax
    lea edx, [ebp + grip_fade_path]
    lea esi, [ebp + grip_fade_seen]
    mov ecx, 4
    call write_file
    mov al, '6'
    call capture_vga
.grip_fade_recorded:
.endif
    popad
    popfd
    ret
.endif

.ifdef KEY_TRACE
/* Sample the real IRQ1 state before and after the scene consumes a key. */
record_key_before:
    mov dword ptr [ebp + key_pending], 0
    movzx eax, byte ptr [ebp + 0x14518]
    xor edx, edx
    cmp eax, 0x4d
    je .key_slot
    inc edx
    cmp eax, 0xcd
    je .key_slot
    inc edx
    cmp eax, 0x01
    jne .key_before_done
.key_slot:
    imul edi, edx, 24
    lea edi, [ebp + edi + key_records]
    cmp dword ptr [edi], 0
    jne .key_before_done
    mov [edi + 4], eax
    and eax, 0x7f
    movzx edx, byte ptr [ebp + eax + 0x902]
    mov [edi + 8], edx
    mov eax, [ebp + frame]
    mov [edi], eax
    mov eax, [ebp + 0x448e6]
    mov [edi + 12], eax
    mov eax, [ebp + 0x459d3]
    mov [edi + 16], eax
    mov [ebp + key_pending], edi
.key_before_done:
    ret

record_key_after:
    mov edi, [ebp + key_pending]
    test edi, edi
    jz .key_after_done
    mov eax, [ebp + 0x459d3]
    mov [edi + 20], eax
    cmp dword ptr [edi + 4], 1
    jne .key_after_done
    lea edx, [ebp + key_trace_path]
    lea esi, [ebp + key_records]
    mov ecx, 3 * 24
    call write_file
.key_after_done:
    ret
.endif

observe_initial_palette:
    scene_call original_initial_palette
    pushfd
    pushad
    image_base
    mov eax, 255
    xor edx, edx
    call record_palette
    popad
    popfd
    ret

observe_palette_start:
    scene_call original_palette_start
    pushfd
    pushad
    image_base
    xor eax, eax
    xor edx, edx
    call record_palette
    call test_palette_range
    popad
    popfd
    ret

test_palette_range:
    mov eax, 11
    mov ecx, 2
    lea esi, [ebp + palette_test_rgb8]
    call rgb8_writer
    mov eax, 250
    mov ecx, 2
    lea esi, [ebp + palette_test_dac]
    call dac_writer
    lea edi, [ebp + palette]
    call read_dac
    lea edx, [ebp + palette_test_path]
    lea esi, [ebp + palette]
    mov ecx, 768
    call write_file
    xor eax, eax
    mov ecx, 256
    mov esi, [ebp + 0x2383c]
    jmp dac_writer

observe_palette_tick:
    pushfd
    pushad
    image_base
    mov eax, [ebp + fade_mode]
    test eax, eax
    jz .palette_idle
    /* Try a zero-tick first update, then advance by one tick at a time.
       Restore scene time before the rest of the game frame. */
    xor edx, edx
    cmp dword ptr [ebp + fade_latch], 0
    setne dl
    push dword ptr [ebp + scene_ticks]
    mov [ebp + scene_ticks], edx
.ifdef C_DISPATCH
    push eax
    push edx
    push ebp
    call original_palette_tick
    lea esp, [esp + 4]
    pop edx
    pop eax
.else
    call original_palette_tick
.endif
    pop dword ptr [ebp + scene_ticks]
    call record_palette
    cmp eax, 2
    jne .palette_done
    cmp byte ptr [ebp + fade_shade], 32
    jne .check_fade_end
    mov al, '7'
    call capture_vga
.check_fade_end:
    cmp dword ptr [ebp + fade_mode], 0
    jne .palette_done
    lea edx, [ebp + palette_trace_path]
    lea esi, [ebp + palette_trace]
    imul ecx, [ebp + palette_trace_count], palette_record_size
    call write_file
.palette_done:
    popad
    popfd
    ret
.palette_idle:
    popad
    popfd
    jmp original_palette_tick

/* Header: input mode, output mode, shade, latch (bytes), ticks (dword). */
record_palette:
    pushad
    mov ecx, [ebp + palette_trace_count]
    cmp ecx, palette_records
    jae .palette_full
    imul edi, ecx, palette_record_size
    lea edi, [ebp + edi + palette_trace]
    mov [edi], al
    mov al, [ebp + fade_mode]
    mov [edi + 1], al
    mov al, [ebp + fade_shade]
    mov [edi + 2], al
    mov al, [ebp + fade_latch]
    mov [edi + 3], al
    mov [edi + 4], edx
    add edi, 8
    call read_dac
    inc dword ptr [ebp + palette_trace_count]
.palette_full:
    popad
    ret

observe_vga:
    pushfd
    pushad
    image_base
    inc dword ptr [ebp + frame]
.ifdef GRIP_IRQ_AUDIT
    cmp dword ptr [ebp + frame], 40
    jne .grip_irq_recorded
    lea edx, [ebp + grip_irq_path]
    lea esi, [ebp + 0x21ccc]
    mov ecx, 20
    call write_file
.grip_irq_recorded:
.endif
    mov eax, [ebp + frame]
    cmp eax, 350
    je .late_frame
    sub eax, 40
.ifdef FORCE_PAGES
    cmp eax, 4
.else
    cmp eax, 0
.endif
    ja .unobserved
    add al, '0'
    jmp .sample
.late_frame:
    mov al, '5'
.sample:
    push eax
    cld
    mov esi, vga_base + vga_frame_size
    sub esi, [ebp + 0x49d]
    lea edi, [ebp + shared_before]
    mov ecx, shared_size
    rep movsb
.ifdef C_DISPATCH
    push ebp
    call original_vga
    lea esp, [esp + 4]
.else
    call original_vga
.endif
    pop eax
    push eax
    call compare_presentation
    pop eax
    call capture_vga
    popad
    popfd
    ret
.unobserved:
    popad
    popfd
    jmp original_vga

compare_presentation:
    lea edx, [ebp + copy_name]
    mov [edx + 7], al
    mov eax, [ebp + frame]
    mov [ebp + copy_frame], eax
    mov edi, vga_base
    sub edi, [ebp + 0x49d]
    mov [ebp + copy_address], edi
    mov esi, [ebp + 0x984]
    mov ecx, vga_frame_size / 4
    repe cmpsd
    sete byte ptr [ebp + copy_equal]
    mov edi, vga_base + vga_frame_size
    sub edi, [ebp + 0x49d]
    lea esi, [ebp + shared_before]
    mov ecx, shared_size
    repe cmpsb
    sete byte ptr [ebp + shared_equal]
    lea esi, [ebp + copy_frame]
    mov ecx, copy_record_end - copy_frame
    jmp write_file

capture_vga:
    lea edi, [ebp + capture_name]
    mov [edi + 7], al
    lea edi, [ebp + palette]
    call read_dac
    lea edx, [ebp + capture_name]
    lea esi, [ebp + palette]
    mov ecx, 768
    call open_file
    jc .capture_done
    call write_block
    mov esi, 0xa0000
    sub esi, [ebp + 0x49d]
    mov ecx, 64000
    call write_block
    call close_file
.capture_done:
    ret

read_dac:
    cld
    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    add dx, 2
    mov ecx, 768
    rep insb
    ret

write_file:
    mov edi, 1
write_blocks:
    call open_file
    jc .file_done
.next:
    call write_block
    add esi, ecx
    dec edi
    jne .next
    call close_file
.file_done:
    ret

open_file:
    push ecx
    xor ecx, ecx
    mov eax, 0x3c00
    int 0x21
    mov ebx, eax
    pop ecx
    ret

write_block:
    mov edx, esi
    mov eax, 0x4000
    int 0x21
    ret

close_file:
    mov eax, 0x3e00
    int 0x21
    ret

score_path: .asciz "C:\\SCORE.IN"
pages_path: .asciz "C:\\PAGES.OUT"
escape_path: .asciz "C:\\ESCAPE.OUT"
scroll_path: .asciz "C:\\SCROLL.OUT"
capture_name: .asciz "C:\\PAGE0.VGA"
copy_name: .asciz "C:\\COPY0.OUT"
copy_frame: .long 0
copy_address: .long 0
copy_equal: .byte 0
shared_equal: .byte 0
copy_record_end:
shared_before: .space shared_size
sample_rows: .long 0, 200, 400, 600, 4
.ifdef GRIP_IRQ_AUDIT
grip_irq_path: .asciz "C:\\GRIPIRQ.OUT"
grip_fade_path: .asciz "C:\\GRIPFADE.OUT"
grip_fade_seen: .long 0
.endif
frame: .long 0
escape_seen: .long 0
first_scroll: .long 0
palette: .space 768
glyph_path: .asciz "C:\\GLYPHS.OUT"
glyph_string: .byte 0, 0
number_cases:
    .long 0, 2, 9, 2, 10, 2, 99, 2, 100, 2
    .long -1, 2, -99, 2, 2147483647, 10, -2147483648, 10
numbers_end:
glyph_canvas: .space 64000
palette_trace_path: .asciz "C:\\PALTRACE.OUT"
palette_test_path: .asciz "C:\\PALTEST.OUT"
palette_test_rgb8: .byte 0, 7, 255, 128, 33, 1
palette_test_dac: .byte 63, 17, 3, 4, 2, 1
palette_trace_count: .long 0
palette_trace: .space palette_records * palette_record_size
.ifdef KEY_TRACE
key_pending: .long 0
key_trace_path: .asciz "C:\\KEYS.OUT"
key_records: .space 3 * 24
.endif

.section .note.GNU-stack,"",@progbits
