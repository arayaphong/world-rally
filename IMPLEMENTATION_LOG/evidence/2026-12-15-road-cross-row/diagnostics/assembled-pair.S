.intel_syntax noprefix
.code32
.text
.global object_contact_probe
.extern object_contact_entry, object_contact_shutdown

.equ CAR_TABLE, 0x4f698
.equ CARS_BYTES, 8 * 0x148
.equ MOVING_TABLE, 0x570b4
.equ MOVING_BYTES, 6 * 0x20
.equ TRACK, 0x684fe
.equ ROW_BYTES, 4 * 14
.equ DESCRIPTORS, 0x4bcee
.equ SPECIAL_DESCRIPTOR, 0x295be
.equ DESCRIPTOR_BYTES, 0x24
.equ LIST_TABLE, 0x67aa4
.equ LIST_BYTES, 5 * 8
.equ RANGE, 0x4cd98
.equ SCRATCH, 0x4ce74
.equ SCRATCH_BYTES, 50
.equ IMPACT, 0x64814
.equ HEADER_BYTES, 24
.equ TEST_CAR, CAR_TABLE + 7 * 0x148
.equ GATES, 0x5bb03

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

.macro copy_to target, source, size
    push edi
    lea esi, [edi + \source]
    add edi, \target
    mov ecx, \size
    rep movsb
    pop edi
.endm

object_contact_probe:
    image_base
    cld
    lea edx, [edi + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lfail
    movzx eax, ax
    mov [edi + input_handle], eax
    lea edx, [edi + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    movzx eax, ax
    mov [edi + output_handle], eax

.Lnext:
    lea edx, [edi + buffer]
    mov ecx, buffer_end - buffer
    mov ebx, [edi + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    test ax, ax
    jz .Ldone
    cmp ax, buffer_end - buffer
    jne .Lfail

    copy_to TRACK, rows, (ROW_BYTES + 14)
    copy_to DESCRIPTORS, normal, (4 * DESCRIPTOR_BYTES)
    copy_to SPECIAL_DESCRIPTOR, special, DESCRIPTOR_BYTES
    copy_to MOVING_TABLE, moving, MOVING_BYTES
    copy_to CAR_TABLE, cars, CARS_BYTES
    lea eax, [edi + TRACK + ROW_BYTES]
    mov [edi + 0x684f6], eax
    lea eax, [edi + lists]
    mov [edi + LIST_TABLE], eax
    add eax, LIST_BYTES
    mov [edi + LIST_TABLE + 4], eax
    add eax, LIST_BYTES
    mov [edi + LIST_TABLE + 8], eax
    add eax, LIST_BYTES
    mov [edi + LIST_TABLE + 12], eax
    mov [edi + GATES + 4], eax
    add eax, 8
    mov [edi + GATES + 12], eax
    mov dword ptr [edi + 0x5bafb], 1
    lea eax, [edi + GATES]
    mov [edi + 0x5baff], eax
    mov ax, [edi + buffer + 12]
    mov [edi + 0x5bb8b], ax

    lea eax, [edi + lists]
    mov [edi + 0x529cc], eax
    mov word ptr [edi + 0x529ca], 1
    mov eax, [edi + buffer + 16]
    cmp eax, -1
    je .Lbonus_address
    lea eax, [edi + eax + lists]
.Lbonus_address:
    mov [edi + TEST_CAR + 0x110], eax
    mov dword ptr [edi + 0x684d8], 0
    mov dword ptr [edi + 0x30ff4], 100
    mov dword ptr [edi + 0x30ff8], 200
    mov dword ptr [edi + IMPACT], -1
    mov dword ptr [edi + IMPACT + 4], 0x55
    mov dword ptr [edi + IMPACT + 8], 0x66
    mov dword ptr [edi + 0x23aeb], 0x11112222

    xor eax, eax
    push edi
    add edi, RANGE
    mov ecx, 12
    rep stosb
    pop edi
    push edi
    add edi, SCRATCH
    mov ecx, SCRATCH_BYTES
    rep stosb
    mov al, 4
    mov ecx, 256
    rep stosb
    pop edi
    mov dword ptr [edi + 0x4cea6], 0x06050201
    mov eax, [edi + buffer]
    mov [edi + 0x4cea2], eax
    mov eax, [edi + buffer + 4]
    mov [edi + 0x6805c], eax
    mov ax, [edi + buffer + 8]
    mov [edi + 0x6806c], ax
    mov eax, [edi + buffer + 20]
    mov [edi + 0x529cc], eax
    test eax, eax
    jz .Lpalette
    lea eax, [edi + eax + lists - 1]
    mov [edi + 0x529cc], eax
.Lpalette:
    mov dx, 0x3c8
    xor eax, eax
    out dx, al
    inc dx
    out dx, al
    out dx, al
    out dx, al

    copy_to (SPECIAL_DESCRIPTOR + 36), (normal + 108), 36
    mov dword ptr [edi + pair_first], 0xffff
    call object_contact_entry

    image_base
    lea esi, [edi + CAR_TABLE]
    mov ecx, 8
.Lnormalize_bonus:
    mov eax, [esi + 0x110]
    cmp eax, -1
    je .Lnext_car
    sub eax, edi
    sub eax, offset lists
    mov [esi + 0x110], eax
.Lnext_car:
    add esi, 0x148
    loop .Lnormalize_bonus

    mov eax, [edi + 0x684d8]
    test eax, eax
    jz .Levent
    sub eax, edi
.Levent:
    mov [edi + services], eax
    mov eax, [edi + 0x5baff]
    sub eax, edi
    sub eax, GATES
    mov [edi + services + 4], eax
    mov eax, [edi + 0x23aeb]
    mov [edi + services + 8], eax
    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    mov dx, 0x3c9
    in al, dx
    mov [edi + services + 12], al
    in al, dx
    mov [edi + services + 13], al
    in al, dx
    mov [edi + services + 14], al

    lea edx, [edi + services]
    mov ecx, 15
    call .Lwrite
    lea edx, [edi + RANGE]
    mov ecx, 12
    call .Lwrite
    lea edx, [edi + SCRATCH]
    mov ecx, SCRATCH_BYTES
    call .Lwrite
    lea edx, [edi + IMPACT]
    mov ecx, 12
    call .Lwrite
    lea edx, [edi + MOVING_TABLE]
    mov ecx, MOVING_BYTES
    call .Lwrite
    lea edx, [edi + lists]
    mov ecx, 4 * LIST_BYTES
    call .Lwrite
    lea edx, [edi + CAR_TABLE]
    mov ecx, CARS_BYTES
    call .Lwrite
    lea edx, [edi + pair_first]
    mov ecx, 4
    call .Lwrite
    jmp .Lnext

.Lwrite:
    mov ebx, [edi + output_handle]
    mov ax, 0x4000
    int 0x21
    jc .Lfail
    cmp ax, cx
    jne .Lfail
    ret
.Ldone:
    mov ebx, [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    mov ebx, [edi + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    jmp object_contact_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
services: .space 15
input_name: .asciz "C:\\OBJTEST.IN"
output_name: .asciz "C:\\OBJTEST.OUT"
.balign 4
buffer:
.space HEADER_BYTES
rows: .space ROW_BYTES + 14
normal: .space 4 * DESCRIPTOR_BYTES
special: .space DESCRIPTOR_BYTES
moving: .space MOVING_BYTES
lists: .space 4 * LIST_BYTES
cars: .space CARS_BYTES
buffer_end:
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


.section .note.GNU-stack,"",@progbits
