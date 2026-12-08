.intel_syntax noprefix
.code32
.text

.equ BACK_BUFFER, 0x665
.equ DATA_BASE, 0x155
.equ SCENE_FRAME, 0x6473c
.equ GRAPHICS, 0x481ce

.macro image_base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro check_frame skip, advance=0
    cmp dword ptr [ebx + SCENE_FRAME], CAPTURE_FRAME+\advance
    jne \skip
.endm

.macro emit address
    mov eax, [ebx + \address]
    stosd
.endm

.macro layer name, routine, observer, stage
    .global \name
    .extern \routine
\name:
    call \routine
    pushfd
    pushad
    image_base
    mov ecx, \stage
    jmp \observer
.endm

layer render_sky, scene_sky, .Lram_layer, 1
layer render_far_sprites, scene_sprites, .Lram_layer, 2
layer render_road, scene_road, .Lram_layer, 3
layer render_silhouette, scene_silhouette, .Lram_layer, 4
layer render_near_sprites, scene_sprites, .Lram_layer, 5
layer render_impact, scene_impact, .Lram_layer, 6
layer render_driver, scene_driver, .Lram_layer, 7

.macro hud_layer name, routine, stage
    .global \name
    .extern \routine
\name:
    pushfd
    pushad
    image_base
    check_frame 5f, 1
    mov ecx, \stage
    call .Lhud_capture
5:
    popad
    popfd
    call \routine
    pushfd
    pushad
    image_base
    mov ecx, \stage+1
    jmp .Lhud_layer
.endm

hud_layer render_rank, scene_rank, 9
hud_layer render_lap, scene_lap, 11
hud_layer render_speed, scene_speed, 13

.global render_present
.extern scene_present
render_present:
    pushfd
    pushad
    image_base
.ifdef TRACE_PRESENT
    check_frame .Lwarmup_present, 1
.else
    check_frame .Lpresent_call, 1
.endif
    mov ecx, 8
    mov edx, [ebx + BACK_BUFFER]
    call .Lcapture
.ifdef TRACE_PRESENT
    lea esi, [ebx + 0x48a10]
    lea edi, [ebx + sampler_before]
    mov ecx, 32
    rep movsd
    mov dword ptr [ebx + 0x14200], 1
    mov dword ptr [ebx + 0x684d4], 3
    mov dword ptr [ebx + 0x5266a], 2
.endif
.ifdef PRESENT_ANGLE
    mov dword ptr [ebx + 0x491d8], PRESENT_ANGLE
.endif
.ifdef PRESENT_BLANK
    lea eax, [ebx + 0x684f0]
    mov [ebx + 0x684d8], eax
    mov word ptr [eax - 2], PRESENT_BLANK
    mov edi, 0xa0000
    sub edi, [ebx + DATA_BASE]
    mov eax, 0x5a5a5a5a
    mov ecx, 80
    rep stosd
    add edi, 198*320
    mov ecx, 80
    rep stosd
.endif
.Lpresent_call:
    popad
    popfd
    call scene_present
    pushfd
    pushad
    image_base
    check_frame .Lrestore, 1
    mov ecx, 15
    mov edx, 0xa0000
    sub edx, [ebx + DATA_BASE]
    call .Lcapture
.Lclose_capture:
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lerror
    mov ax, 0x4c00
    jmp .Lexit
.ifdef TRACE_PRESENT
.extern warmup_presenter
.Lwarmup_present:
    popad
    popfd
    jmp warmup_presenter
.endif

.Lram_layer:
    check_frame .Lrestore
.ifdef SPRITE_FIXTURE
    /* At stages 1 and 4 we are immediately before each sprite pass. */
    cmp ecx, 1
    jne 1f
    push ecx
    call .Lsprite_fixture
    pop ecx
1:
    cmp ecx, 1
    je 2f
    cmp ecx, 4
    jne 3f
2:
    push ecx
    cld
    mov edi, [ebx + BACK_BUFFER]
    mov ecx, 16000
    mov eax, 0x5aa53cc3
    rep stosd
    pop ecx
3:
.endif
    cmp ecx, 1
    jne .Lram_pixels
    push ecx
    cld
    lea edi, [ebx + sprite_counts]
    xor eax, eax
    mov ecx, 8
    rep stosd
    pop ecx
.Lram_pixels:
    mov edx, [ebx + BACK_BUFFER]
    call .Lcapture
.ifdef TRACE_SPRITES
    cmp dword ptr [ebx + header], 5
    jne .Lrestore
    call .Lfinish_sprites
    jmp .Lclose_capture
.endif
    jmp .Lrestore
.Lhud_layer:
    check_frame .Lrestore, 1
    call .Lhud_capture
.Lrestore:
    popad
    popfd
    ret
.Lhud_capture:
    mov edx, [ebx + BACK_BUFFER]
    cmp byte ptr [ebx + GRAPHICS], 0
    jne .Lhud_pixels
    sub edx, 640
.Lhud_pixels:
    jmp .Lcapture

.macro count_drawing name, slot
    .global \name
\name:
    pushfd
    pushad
    image_base
    check_frame 3f
    lea eax, [ebx + sprite_counts + 4*\slot]
    cmp byte ptr [ebx + 0x64c5f], 0x7f
    jne 4f
    add eax, 16
4:
    inc dword ptr [eax]
.ifdef TRACE_SPRITES
    mov ecx, \slot
    call .Llog_sprite
.endif
3:
    popad
    popfd
.endm

/* Count calls from either dispatcher at leaf instructions with no LE fixups. */
.extern resume_object, resume_wall, resume_car, resume_hero
count_drawing count_object, 0
    lodsw
    cwde
    imul eax, eax, 0x520
    jmp resume_object
count_drawing count_wall, 1
    lodsw
    cwde
    sub eax, 0x1000
    jmp resume_wall
count_drawing count_car, 2
    movzx eax, word ptr [esi]
    sub eax, 0x20
    cmp eax, 0x35
    jmp resume_car
count_drawing count_hero, 3
    movzx eax, word ptr [esi]
    cmp eax, 0x2a6
    jmp resume_hero

.ifdef TRACE_SPRITES
.equ LIST_START, 0x64ca4
.equ LIST_CURSOR, 0x64c98
.equ MAX_DRAW_TRACE, 3072

.macro sprite_preparer name, routine, stage
    .global \name
    .extern \routine
\name:
.ifdef MOVING_FIXTURE
    .if \stage == 3
        pushfd
        pushad
        image_base
        check_frame 2f
        call .Lprepare_moving
2:
        popad
        popfd
    .endif
.endif
    call \routine
    pushfd
    pushad
    image_base
    check_frame 1f
    mov ecx, \stage
    call .Lwrite_sprite_list
.ifdef MOVING_FIXTURE
    .if \stage == 3
        call .Lrestore_moving
    .endif
.endif
1:
    popad
    popfd
    ret
.endm

sprite_preparer observe_stationary, scene_stationary, 1
sprite_preparer observe_cars, scene_cars, 2
sprite_preparer observe_moving, scene_moving, 3

.ifdef MOVING_FIXTURE
.equ MOVING_CURSOR, 0x56c80
.equ MOVING_POOL, 0x570b4
.Lprepare_moving:
    cld
    emit_saved = 96 / 4
    lea esi, [ebx + MOVING_POOL]
    lea edi, [ebx + saved_moving]
    mov ecx, emit_saved
    rep movsd
    mov eax, [ebx + MOVING_CURSOR]
    mov [ebx + saved_moving_cursor], eax
    lea edi, [ebx + MOVING_POOL]
    mov [ebx + MOVING_CURSOR], edi
    lea esi, [ebx + LIST_START]
1:
    cmp esi, [ebx + LIST_CURSOR]
    jae .Lerror
    movzx eax, word ptr [esi]
    sub eax, 0x20
    cmp eax, 0xa0
    jb 2f
    add esi, 8
    jmp 1b
2:
    mov eax, [ebx + 0x684f2]
    sub eax, ebx
    sub eax, 0x684fe
    cdq
    mov ecx, 14
    idiv ecx
    imul eax, eax, 64
    add eax, [ebx + 0x30fce]
    sub eax, 10
    movsx edx, word ptr [esi + 6]
    add eax, edx
    sub eax, 54
    mov word ptr [edi], 1
    mov word ptr [edi + 2], 400
    mov edx, [ebx + 0x30ff8]
    neg edx
    mov [edi + 4], dx
    lea ecx, [eax - 1]
    mov [edi + 6], ecx
    mov word ptr [edi + 32], 1
    mov word ptr [edi + 34], 408
    mov [edi + 36], dx
    mov [edi + 38], eax
    mov word ptr [edi + 64], 0xffff
    mov dword ptr [edi + 70], -1
    ret
.Lrestore_moving:
    cld
    lea esi, [ebx + saved_moving]
    lea edi, [ebx + MOVING_POOL]
    mov ecx, emit_saved
    rep movsd
    mov eax, [ebx + saved_moving_cursor]
    mov [ebx + MOVING_CURSOR], eax
    ret
.balign 4
saved_moving: .space 96
saved_moving_cursor: .long 0
.endif

.Lwrite_sprite_list:
    mov [ebx + sprite_header], ecx
    mov eax, [ebx + 0x30ff8]
    mov [ebx + sprite_header + 8], eax
    cmp word ptr [ebx + sprite_handle], 0xffff
    jne .Lsprite_list_open
    lea edx, [ebx + sprite_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + sprite_handle], ax
.Lsprite_list_open:
    lea edx, [ebx + LIST_START]
    mov ecx, [ebx + LIST_CURSOR]
    sub ecx, edx
    test ecx, 7
    jnz .Lerror
    cmp ecx, 12288
    ja .Lerror
    mov eax, ecx
    shr eax, 3
    mov [ebx + sprite_header + 4], eax
    push ecx
    lea edx, [ebx + sprite_header]
    mov ecx, 12
    call .Lsprite_write
    pop ecx
    test ecx, ecx
    jz .Lsprite_list_done
    lea edx, [ebx + LIST_START]
    call .Lsprite_write
.Lsprite_list_done:
    ret

.Llog_sprite:
    mov eax, [ebx + sprite_count]
    cmp eax, MAX_DRAW_TRACE
    jae .Lerror
    imul eax, eax, 12
    lea edi, [ebx + sprite_calls + eax]
    movzx eax, byte ptr [ebx + 0x64c5f]
    shl eax, 16
    or eax, ecx
    mov [edi], eax
    mov eax, [esi]
    mov [edi + 4], eax
    mov eax, [esi + 4]
    mov [edi + 8], eax
    inc dword ptr [ebx + sprite_count]
    ret

.Lfinish_sprites:
    cmp word ptr [ebx + sprite_handle], 0xffff
    je .Lerror
    mov dword ptr [ebx + sprite_header], 4
    mov eax, [ebx + sprite_count]
    mov [ebx + sprite_header + 4], eax
    lea edx, [ebx + sprite_header]
    mov ecx, 12
    call .Lsprite_write
    mov ecx, [ebx + sprite_count]
    imul ecx, ecx, 12
    lea edx, [ebx + sprite_calls]
    call .Lsprite_write
    push ebx
    movzx ebx, word ptr [ebx + sprite_handle]
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    ret

.Lsprite_write:
    push ebx
    movzx ebx, word ptr [ebx + sprite_handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lerror
    cmp ax, cx
    jne .Lerror
    ret

.ifdef SPRITE_FIXTURE
.Lsprite_fixture:
    lea edx, [ebx + sprite_input]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    lea edx, [ebx + fixture_kind]
    push ebx
    movzx ebx, ax
    mov ecx, 1
    mov ax, 0x3f00
    int 0x21
    jc .Lerror
    cmp ax, 1
    jne .Lerror
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    lea esi, [ebx + LIST_START]
    mov edi, esi
    mov ecx, [ebx + LIST_CURSOR]
    movzx edx, byte ptr [ebx + fixture_kind]
    cld
1:
    cmp esi, ecx
    jae 5f
    cmp edx, 1
    jb 4f
    movzx eax, word ptr [esi]
    sub eax, 0x20
    cmp eax, 0xfe0
    jae 3f
    cmp edx, 1
    je 4f
    jmp 6f
3:
    cmp edx, 2
    je 4f
    jmp 6f
4:
    movsd
    movsd
    jmp 1b
5:
    mov [ebx + LIST_CURSOR], edi
    ret
6:
    add esi, 8
    jmp 1b
sprite_input: .asciz "C:\\SPRLIST.IN"
fixture_kind: .byte 0
.endif

.balign 4
sprite_header: .space 12
sprite_count: .long 0
sprite_handle: .word 0xffff
sprite_name: .asciz "C:\\SPRITES.OUT"
sprite_calls: .space MAX_DRAW_TRACE * 12
.endif

/* ECX is the stage and EDX points to the full 320x200 image for that stage. */
.Lcapture:
    cld
    mov ebp, edx
    lea edi, [ebx + header]
    mov eax, ecx
    stosd
    emit SCENE_FRAME
    movzx eax, byte ptr [ebx + GRAPHICS]
    stosd
    mov eax, ebp
    add eax, [ebx + DATA_BASE]
    stosd
    emit 0x593de
    movzx eax, word ptr [ebx + 0x68060]
    stosd
    emit 0x68068
    movzx eax, word ptr [ebx + 0x6806c]
    stosd
    emit 0x4987d
    mov eax, [ebx + 0x64c98]
    sub eax, ebx
    sub eax, 0x64ca4
    shr eax, 3
    stosd
    mov eax, [ebx + 0x4a189]
    sub eax, ebx
    sub eax, 0x4a18d
    shr eax, 2
    stosd
    emit 0x64814
    movzx eax, word ptr [ebx + 0x2433e]
    stosd
    lea esi, [ebx + sprite_counts]
    mov ecx, 8
    rep movsd

    cmp word ptr [ebx + handle], 0xffff
    jne .Lwrite_header
    lea edx, [ebx + name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + handle], ax
.Lwrite_header:
    lea edx, [ebx + header]
    mov ecx, 84
    call .Lwrite
    mov edx, ebp
    mov ecx, 32000
    call .Lwrite
    lea edx, [ebp + 32000]
    mov ecx, 32000
    call .Lwrite
.ifdef TRACE_SPRITES
    cmp dword ptr [ebx + header], 5
.else
    cmp dword ptr [ebx + header], 15
.endif
    jne .Lcapture_done

    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    mov dx, 0x3c9
    lea edi, [ebx + palette]
    mov ecx, 768
    rep insb
    lea edx, [ebx + palette]
    mov ecx, 768
    call .Lwrite
    lea edx, [ebx + 0x48a10]
    mov ecx, 128
    call .Lwrite
.ifdef TRACE_PRESENT
    lea edi, [ebx + presentation]
    emit 0x491d8
    emit 0x684d4
    emit 0x5266a
    mov eax, [ebx + BACK_BUFFER]
    add eax, [ebx + DATA_BASE]
    stosd
    emit 0x4825f
    mov eax, [ebx + 0x684d8]
    sub eax, ebx
    stosd
    lea edx, [ebx + presentation]
    mov ecx, 24
    call .Lwrite
    lea edx, [ebx + sampler_before]
    mov ecx, 128
    call .Lwrite
.endif
.Lcapture_done:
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
.Lerror:
    mov ax, 0x4c7e
.Lexit:
    int 0x21
    hlt

.balign 4
sprite_counts: .space 32
header: .space 84
palette: .space 768
.ifdef TRACE_PRESENT
presentation: .space 24
sampler_before: .space 128
.endif
handle: .word 0xffff
name: .asciz "C:\\RENDER.OUT"

.section .note.GNU-stack,"",@progbits
