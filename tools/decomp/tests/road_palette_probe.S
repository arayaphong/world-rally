/* Palette captures run inside ROAD after the VGA update they describe. */
.intel_syntax noprefix
.code32
.text

.equ FRAME, 0x6473c
.equ TICK, 0x14200
.equ FADE_TIME, 0x593e2
.equ EXIT_STATE, 0x59552
.equ TRACK_FLAG, 0x5294c
.equ TRACK_TICKS, 0x5294e
.equ TRACK_SHIFT, 0x52950
.equ PALETTE, 0x595cc
.equ RACE_PALETTE, 0x598cc
.equ TRACK_ASSET, 0x64546
.equ DATA_BASE, 0x155
.equ BACK_BUFFER, 0x665
.equ DAC_BYTES, 768

.macro save
    pushfd
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
    cld
.endm

.macro restore
    popad
    popfd
.endm

.macro snapshot stage
    mov eax, \stage
    call .Lsnapshot
.endm

.macro emit address
    mov eax, [ebx + \address]
    stosd
.endm

.macro emit_word address
    movzx eax, word ptr [ebx + \address]
    stosd
.endm

.ifdef TEST_STARTUP
.global observe_enter, observe_setup, observe_seed, observe_entry_step
.extern enter_palette, setup_palette, seed_palette, entry_step
observe_enter:
    save
    mov dx, 0x3c8
    xor eax, eax
    out dx, al
    inc dx
    mov ecx, DAC_BYTES
1:
    out dx, al
    inc al
    and al, 63
    loop 1b
    mov edi, 0xa0000
    sub edi, [ebx + DATA_BASE]
    mov ecx, 16000
    mov eax, 0xff801040
    rep stosd
    mov edi, [ebx + BACK_BUFFER]
    mov ecx, 16000
    mov eax, 0x5a5a5a5a
    rep stosd
    snapshot 1
    restore
    call enter_palette
    save
    snapshot 2
    restore
    ret

observe_entry_step:
.ifdef C_STEP_ABI
    push dword ptr [esp + 8]
    push dword ptr [esp + 8]
    call entry_step
    add esp, 8
.else
    call entry_step
.endif
    save
    mov eax, [ebx + step_count]
    cmp eax, 64
    jae .Lerror
    inc dword ptr [ebx + step_count]
    imul eax, eax, DAC_BYTES
    lea edi, [ebx + steps + eax]
    call .Lread_dac
    restore
    ret

observe_setup:
    call setup_palette
    save
    snapshot 3
    restore
    ret

observe_seed:
    call seed_palette
    save
    snapshot 4
    cmp dword ptr [ebx + step_count], 64
    jne .Lerror
    lea edx, [ebx + step_name]
    call .Lopen
    lea edx, [ebx + steps]
    mov ecx, 32 * DAC_BYTES
    call .Lwrite
    lea edx, [ebx + steps + 32 * DAC_BYTES]
    mov ecx, 32 * DAC_BYTES
    call .Lwrite
    call .Lclose
    jmp .Lsuccess
.endif

.ifdef TEST_EXIT
.global observe_exit, count_result
.extern exit_palette
observe_exit:
    save
    cmp dword ptr [ebx + FRAME], 64
    jne .Lexit_pass
    mov dword ptr [ebx + TICK], FIX_TICK
    mov dword ptr [ebx + FADE_TIME], FIX_ELAPSED
    mov word ptr [ebx + EXIT_STATE], FIX_STATE
    lea esi, [ebx + RACE_PALETTE]
    lea edi, [ebx + PALETTE]
    mov ecx, DAC_BYTES / 4
    rep movsd
    snapshot 5
    restore
    call exit_palette
    save
    snapshot 6
    jmp .Lsuccess
.Lexit_pass:
    restore
    jmp exit_palette

count_result:
    save
    inc dword ptr [ebx + result_calls]
    restore
    ret
.endif

.ifdef TEST_TRACK
.global observe_track
.extern track_palette
observe_track:
    save
    cmp dword ptr [ebx + FRAME], 64
    jne .Ltrack_pass
    mov dword ptr [ebx + TICK], FIX_TICK
    mov word ptr [ebx + TRACK_FLAG], FIX_FLAG
    mov word ptr [ebx + TRACK_TICKS], FIX_DURATION
    mov word ptr [ebx + 0x5bc11], FIX_COLOR
    lea eax, [ebx + 0x53194]
    mov [ebx + 0x53190], eax
    snapshot 7
    restore
    call track_palette
    save
    snapshot 8
    jmp .Lsuccess
.Ltrack_pass:
    restore
    jmp track_palette
.endif

.ifdef LIVE_RACE
.global observe_present, observe_live_tick, observe_result
.extern present_frame, exit_palette, result_writer
observe_present:
    call present_frame
    save
    cmp dword ptr [ebx + FRAME], 65
    jne 1f
    snapshot 9
1:
    cmp dword ptr [ebx + 0x68068], 40
    jb 2f
    cmp dword ptr [ebx + 0x593de], -70
    jg 2f
    bts dword ptr [ebx + events], 0
    jc 2f
    snapshot 10
2:
    cmp word ptr [ebx + EXIT_STATE], 0
    je 3f
    cmp dword ptr [ebx + FADE_TIME], 80
    jl 3f
    cmp dword ptr [ebx + FADE_TIME], 200
    jge 3f
    bts dword ptr [ebx + events], 1
    jc 3f
    snapshot 11
3:
    cmp dword ptr [ebx + 0x59f80], 1
    jne .Lreset_quit
    cmp dword ptr [ebx + 0x59f7c], 2
    jne .Lreset_quit
    /* Presentation consumes the preceding scene. Let the new selection
       reach VGA before capturing the pause menu. */
    inc dword ptr [ebx + quit_frames]
    cmp dword ptr [ebx + quit_frames], 2
    jne 4f
    bts dword ptr [ebx + events], 2
    jc 4f
    snapshot 12
    jmp 4f
.Lreset_quit:
    mov dword ptr [ebx + quit_frames], 0
4:
    restore
    ret

observe_live_tick:
    call exit_palette
    save
    cmp word ptr [ebx + EXIT_STATE], 0
    je 2f
    cmp dword ptr [ebx + FADE_TIME], 200
    jl 2f
    cmp dword ptr [ebx + FADE_TIME], 280
    jge 2f
    bts dword ptr [ebx + events], 3
    jc 1f
    snapshot 13
1:
    cmp dword ptr [ebx + FADE_TIME], 240
    jl 2f
    bts dword ptr [ebx + events], 4
    jc 2f
    snapshot 14
2:
    restore
    ret

observe_result:
    save
    inc dword ptr [ebx + result_calls]
    snapshot 15
    restore
    jmp result_writer
.endif

.Lsnapshot:
    lea edi, [ebx + header]
    stosd
    emit FRAME
    emit TICK
    emit FADE_TIME
    emit_word EXIT_STATE
    emit_word TRACK_FLAG
    emit_word TRACK_TICKS
    emit TRACK_SHIFT
    emit 0x68068
    emit_word 0x68060
    emit 0x593de
    emit result_calls
    /* A wordwise OR records whether any of the RAM pixels survived setup. */
    xor eax, eax
.ifdef TEST_STARTUP
    mov esi, [ebx + BACK_BUFFER]
    mov ecx, 16000
1:
    or eax, [esi]
    add esi, 4
    loop 1b
.endif
    stosd
    lea edi, [ebx + dac]
    call .Lread_dac

    cmp word ptr [ebx + frame_handle], 0xffff
    jne 2f
    lea edx, [ebx + frame_name]
    call .Lopen
    mov ax, [ebx + handle]
    mov [ebx + frame_handle], ax
2:
    mov ax, [ebx + frame_handle]
    mov [ebx + handle], ax
    lea edx, [ebx + header]
    mov ecx, 52 + DAC_BYTES
    call .Lwrite
    lea edx, [ebx + PALETTE]
    mov ecx, DAC_BYTES * 2
    call .Lwrite
    mov edx, [ebx + TRACK_ASSET]
    sub edx, 192
    mov ecx, 96
    call .Lwrite
    mov edx, 0xa0000
    sub edx, [ebx + DATA_BASE]
    mov ecx, 32000
    call .Lwrite
    mov edx, 0xa0000 + 32000
    sub edx, [ebx + DATA_BASE]
    mov ecx, 32000
    call .Lwrite
    ret

.Lread_dac:
    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    mov dx, 0x3c9
    mov ecx, DAC_BYTES
    rep insb
    ret

.Lopen:
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + handle], ax
    ret

.Lwrite:
    push ebx
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lerror
    cmp ax, cx
    jne .Lerror
    ret

.Lclose:
    push ebx
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    ret

.Lsuccess:
    mov ax, [ebx + frame_handle]
    mov [ebx + handle], ax
    call .Lclose
    mov ax, 0x4c00
    jmp .Lterminate
.Lerror:
    mov ax, 0x4c7e
.Lterminate:
    int 0x21
    hlt

.balign 4
header: .space 52
dac: .space DAC_BYTES
result_calls: .long 0
handle: .word 0xffff
frame_handle: .word 0xffff
frame_name: .asciz "C:\\PALFRM.OUT"
.ifdef LIVE_RACE
events: .long 0
quit_frames: .long 0
.endif
.ifdef TEST_STARTUP
step_name: .asciz "C:\\PALSTEP.OUT"
step_count: .long 0
steps: .space 64 * DAC_BYTES
.endif

.section .note.GNU-stack,"",@progbits
