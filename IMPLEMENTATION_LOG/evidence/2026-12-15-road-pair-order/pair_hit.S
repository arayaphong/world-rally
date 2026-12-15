/* LE 0x4ca34, replacing bt [ebp+0xcc],1 and restoring its result. */
.global pair_hit
pair_hit:
    pushfd
    pushad
    image_base
    lea eax, [edi + TEST_CAR]
    cmp ebp, eax
    jne .Lpair_return
    inc word ptr [edi + pair_count]
    cmp word ptr [edi + pair_count], 1
    jne .Lpair_return
    mov ax, [esi]
    mov [edi + pair_first], ax
.Lpair_return:
    popad
    popfd
    bt dword ptr [ebp+0xcc], 1
    ret

.balign 4
pair_first: .word 0xffff
pair_count: .word 0
