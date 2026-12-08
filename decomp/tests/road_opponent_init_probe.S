.intel_syntax noprefix
.code32
.text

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

.ifdef LIVE_START
.global observe_opponent_start
.extern opponent_start_continue

/* Sample the real loop once during the countdown and again after the AIs cross. */
observe_opponent_start:
    pushfd
    pushad
    image_base
    cld
    cmp dword ptr [ebx + 0x6473c], 2
    jne .Lwatch_finish
    lea edi, [ebx + live_start]
    call .Lcollect_live
.Lwatch_finish:
    cmp dword ptr [ebx + 0x593de], 0
    jg .Lresume
    lea esi, [ebx + 0x4f698]
    mov ecx, 8
.Lhas_started:
    test byte ptr [esi + 0xcc], 1
    jnz .Lnext_car
    cmp word ptr [esi + 0xa2], 1
    jb .Lresume
.Lnext_car:
    add esi, 0x148
    loop .Lhas_started

    lea edi, [ebx + live_after]
    call .Lcollect_live
    call .Lopen
    lea edx, [ebx + live_start]
    mov ecx, 2*144
    call .Lwrite
    jmp .Ldone
.Lresume:
    popad
    popfd
    jmp opponent_start_continue

.Lcollect_live:
    emit 0x6473c
    emit 0x6805c
    emit 0x593de
    emit 0x684fa
    lea esi, [ebx + 0x4f698]
    mov ecx, 8
.Lcar_sample:
    mov eax, [esi + 0x24]
    stosd
    mov eax, [esi + 0x2c]
    stosd
    mov eax, [esi + 0xcc]
    stosd
    movzx eax, word ptr [esi + 0xa2]
    stosd
    add esi, 0x148
    loop .Lcar_sample
    ret

live_start: .space 144
live_after: .space 144

.else
.global observe_opponent_init

/* Take a snapshot at the next scene CALL, before later initialization runs. */
observe_opponent_init:
    image_base
    cld
    call .Lopen
    lea edi, [ebx + scratch]
    emit 0x593da
    emit 0x684fa
    movzx eax, word ptr [ebx + 0x5954e]
    stosd
    movzx eax, byte ptr [ebx + 0x5cac0]
    stosd
    movzx eax, byte ptr [ebx + 0x5c9e7]
    stosd
    emit 0x5c570
    emit 0x5c45d
    emit 0x5c56c
    emit 0x5ca6c
    emit 0x5c83c
    emit 0x5c9fc
    emit 0x5cac1
    movzx eax, word ptr [ebx + 0x6806c]
    stosd
    lea edx, [ebx + scratch]
    mov ecx, 52
    call .Lwrite

    lea edx, [ebx + 0x4f698]
    mov ecx, 8*0x148
    call .Lwrite

    lea esi, [ebx + 0x5c364]
    lea edi, [ebx + scratch]
    mov ecx, 8
.Lranks:
    lodsd
    sub eax, ebx
    stosd
    movsd
    loop .Lranks
    lea edx, [ebx + scratch]
    mov ecx, 64
    call .Lwrite

    lea esi, [ebx + 0x5c3a4]
    lea edi, [ebx + scratch]
    mov ecx, 8
.Lopponents:
    lodsd
    sub eax, ebx
    stosd
    movsd
    movsd
    movsd
    loop .Lopponents
    lea edx, [ebx + scratch]
    mov ecx, 128
    call .Lwrite
    jmp .Ldone

scratch: .space 128
.endif

.Lopen:
    lea edx, [ebx + filename]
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
.Ldone:
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lerror
    mov ax, 0x4c00
    jmp .Lexit
.Lerror:
    mov ax, 0x4c7f
.Lexit:
    int 0x21
    hlt

filename: .asciz "C:\\OPPONENT.OUT"
handle: .word 0

.section .note.GNU-stack,"",@progbits
