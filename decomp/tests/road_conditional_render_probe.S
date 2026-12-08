.intel_syntax noprefix
.code32
.text
.global observe_conditional
.extern draw_conditional

.macro image_base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro sample16 address
    movzx eax, word ptr [ebx + \address]
    stosd
.endm

.macro sample32 address
    mov eax, [ebx + \address]
    stosd
.endm

observe_conditional:
    pushfd
    pushad
    image_base
    cmp dword ptr [ebx + 0x6473c], CAPTURE_FRAME
    jne .Lpass_through

.if LAYER == 1
    mov dword ptr [ebx + 0x30ff8], 0
    mov word ptr [ebx + 0x45bb3], 7
    mov word ptr [ebx + 0x45bb5], 0
    mov word ptr [ebx + 0x45bb7], 0
    mov word ptr [ebx + 0x45bb9], FIX_Y
    mov word ptr [ebx + 0x45bbd], FIX_PERIOD
    mov word ptr [ebx + 0x45bbf], 0
.elseif LAYER == 2
    mov dword ptr [ebx + 0x64814], FIX_FRAME
    mov dword ptr [ebx + 0x64818], FIX_X
    mov dword ptr [ebx + 0x6481c], FIX_Y
    mov dword ptr [ebx + 0x64810], 0
    mov dword ptr [ebx + 0x14200], FIX_STEP
.else
    mov dword ptr [ebx + 0x241fd], FIX_X
    mov dword ptr [ebx + 0x24201], FIX_Y
    mov dword ptr [ebx + 0x24334], FIX_KIND
    mov word ptr [ebx + 0x2433c], 0
    mov word ptr [ebx + 0x2433e], FIX_FRAME
    mov word ptr [ebx + 0x24340], FIX_SIDE
.endif

    lea edx, [ebx + filename]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + handle], ax
    call .Lcapture
    popad
    popfd
    call draw_conditional

    image_base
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

.Lpass_through:
    popad
    popfd
    jmp draw_conditional

.Lcapture:
    cld
    lea edi, [ebx + header]
    sample32 0x6473c
    movzx eax, byte ptr [ebx + 0x481ce]
    stosd
.if LAYER == 1
    sample16 0x45bbd
    sample16 0x45bbf
    sample16 0x45bb3
.elseif LAYER == 2
    sample32 0x64814
    sample32 0x64810
    sample32 0x14200
.else
    sample32 0x24334
    sample16 0x2433e
    sample16 0x24340
.endif
    lea edx, [ebx + header]
    mov ecx, 20
    call .Lwrite
    mov edx, [ebx + 0x665]
    mov ecx, 32000
    call .Lwrite
    mov edx, [ebx + 0x665]
    add edx, 32000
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
header: .space 20
palette: .space 768
handle: .word 0xffff
filename: .asciz "C:\\COND.OUT"

.section .note.GNU-stack,"",@progbits
