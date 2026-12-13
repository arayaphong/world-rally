.intel_syntax noprefix
.code32
.text
.global observe_lap_before, observe_lap_after
.extern lap_entry, lap_minimap, lap_resume

.equ SCENE_FRAME, 0x6473c
.equ GRAPHICS, 0x481ce
.equ DATA_BASE, 0x155
.equ FRAMEBUFFER, 0x665
.equ LAP, 0x68060
.equ LAP_LIMIT, 0x5954e
.equ TEST_FRAME, 65

.macro image_base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro emit address
    mov eax, [ebx + \address]
    stosd
.endm

/* Enter from the real RAM or VGA HUD call. Only the selected frame uses the fixture. */
observe_lap_before:
    pushfd
    pushad
    image_base
    cmp dword ptr [ebx + SCENE_FRAME], TEST_FRAME
    jne .Ldraw
    lea edx, [ebx + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    lea edx, [ebx + values]
    push ebx
    movzx ebx, ax
    mov ecx, 4
    mov ax, 0x3f00
    int 0x21
    jc .Lerror
    cmp ax, 4
    jne .Lerror
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror

    mov ax, [ebx + values]
    mov [ebx + LAP], ax
    mov ax, [ebx + values + 2]
    mov [ebx + LAP_LIMIT], ax
    lea edx, [ebx + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + handle], ax

    /* Seed the real destination with the same pixels in every test run. */
    mov edi, [ebx + FRAMEBUFFER]
    cmp byte ptr [ebx + GRAPHICS], 0
    jne .Lseed_pixels
    sub edi, 640
.Lseed_pixels:
    cld
    mov ecx, 16000
    mov eax, 0x5aa53cc3
    rep stosd

    mov esi, esp
    call .Lcapture
.Ldraw:
    popad
    popfd
    jmp lap_entry

/* Observe just before the minimap call, after its EDX argument has been loaded. */
observe_lap_after:
    pushfd
    pushad
    image_base
    cmp word ptr [ebx + handle], 0xffff
    je .Lcontinue
    mov esi, esp
    call .Lcapture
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
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lerror
    mov ax, 0x4c00
    jmp .Lexit
.Lcontinue:
    popad
    popfd
    call lap_minimap
    jmp lap_resume

.Lcapture:
    cld
    lea edi, [ebx + header]
    mov ecx, 8
    rep movsd
    emit SCENE_FRAME
    movzx eax, byte ptr [ebx + GRAPHICS]
    stosd
    emit DATA_BASE
    mov ebp, [ebx + FRAMEBUFFER]
    mov eax, ebp
    add eax, [ebx + DATA_BASE]
    stosd
    mov eax, [ebx + 0x14389]
    sub eax, ebx
    stosd
    emit 0x1438d
    emit 0x14391
    movzx eax, word ptr [ebx + LAP]
    stosd
    movzx eax, word ptr [ebx + LAP_LIMIT]
    stosd
    emit 0x4a0b8
    cmp byte ptr [ebx + GRAPHICS], 0
    jne .Lwrite_frame
    sub ebp, 640
.Lwrite_frame:
    lea edx, [ebx + header]
    mov ecx, 72
    call .Lwrite
    mov edx, ebp
    mov ecx, 32000
    call .Lwrite
    lea edx, [ebp + 32000]
    mov ecx, 32000
    jmp .Lwrite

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
header: .space 72
palette: .space 768
values: .long 0
handle: .word 0xffff
input_name: .asciz "C:\\LAPDRAW.IN"
output_name: .asciz "C:\\LAPDRAW.OUT"

.section .note.GNU-stack,"",@progbits
