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
    check_frame .Lpresent_call, 1
    mov ecx, 8
    mov edx, [ebx + BACK_BUFFER]
    call .Lcapture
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
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lerror
    mov ax, 0x4c00
    jmp .Lexit

.Lram_layer:
    check_frame .Lrestore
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

.macro count_drawing name, routine, slot
    .global \name
    .extern \routine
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
3:
    popad
    popfd
    jmp \routine
.endm

count_drawing count_object, draw_object, 0
count_drawing count_wall, draw_wall, 1
count_drawing count_car, draw_car, 2
count_drawing count_hero, draw_hero_or_effect, 3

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
    cmp dword ptr [ebx + header], 15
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
handle: .word 0xffff
name: .asciz "C:\\RENDER.OUT"

.section .note.GNU-stack,"",@progbits
