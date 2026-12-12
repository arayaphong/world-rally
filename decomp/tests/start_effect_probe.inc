/* Snapshot the fields written by a menu note, before the next DMA interrupt. */
.global observe_effect
observe_effect:
.ifdef C_EFFECT
    push dword ptr [esp + 8]
    push dword ptr [esp + 8]
    call original_effect
    add esp, 8
.else
    call original_effect
.endif
    pushfd
    cli
    pushad
    image_base
    mov ecx, [ebp + effect_count]
    cmp ecx, 2
    jae .done_effect
    inc dword ptr [ebp + effect_count]
    imul ecx, 36
    lea edi, [ebp + effects + ecx]
    movzx eax, byte ptr [ebp + 0x3989d]
    imul ebx, eax, 6
    lea ebx, [ebp + ebx + 0x39fcc]
    imul esi, eax, 0x4a
    lea esi, [ebp + esi + 0x3a014]
    mov eax, [ebx]
    stosd
    movzx eax, word ptr [ebx + 4]
    stosd
    movzx eax, byte ptr [esi]
    stosd
    mov eax, [esi + 4]
    stosd
    mov eax, [esi + 8]
    stosd
    mov eax, [esi + 0x10]
    stosd
    movzx eax, word ptr [esi + 0x2c]
    stosd
    mov al, [esi + 0x14]
    mov ah, [esi + 0x16]
    movzx eax, ax
    stosd
    mov al, [esi + 0x18]
    mov ah, [esi + 0x0e]
    movzx eax, ax
    stosd
.done_effect:
    popad
    popfd
    ret
