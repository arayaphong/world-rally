.intel_syntax noprefix
.code32
.text
.global powerup_probe
.extern powerup_entry, powerup_shutdown

.equ CARS, 0x4f698
.equ CAR_BYTES, 0x148
.equ CARS_BYTES, 8 * CAR_BYTES
.equ OBJECTS, 0x570b4
.equ OBJECT_BYTES, 256 * 32
.equ INPUT_HEADER, 28
.equ OUTPUT_HEADER, 28
.equ INPUT_BYTES, INPUT_HEADER + CARS_BYTES + OBJECT_BYTES

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

.macro copy_seed target, source, size
    push edi
    lea esi, [edi + input + \source]
    add edi, \target
    mov ecx, \size / 4
    rep movsd
    pop edi
.endm

powerup_probe:
    image_base
    lea edx, [edi + initial_name]
    call .Lcreate
    lea edx, [edi + OBJECTS - 32]
    mov ecx, OBJECT_BYTES + 32
    call .Lwrite
    mov ebx, [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail

    lea edx, [edi + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lfail
    movzx eax, ax
    mov [edi + input_handle], eax
    lea edx, [edi + output_name]
    call .Lcreate

.Lnext:
    lea edx, [edi + input]
    mov ecx, INPUT_BYTES
    mov ebx, [edi + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    test ax, ax
    jz .Ldone
    cmp ax, INPUT_BYTES
    jne .Lfail

    mov eax, [edi + input + 8]
    imul eax, eax, 14
    lea eax, [edi + eax + 0x684fe]
    mov [edi + 0x684f6], eax
    mov eax, [edi + input + 12]
    mov [edi + 0x5a2f4], eax
    mov ax, [edi + input + 16]
    mov [edi + 0x5294c], ax
    mov ax, [edi + input + 20]
    mov [edi + 0x5294e], ax
    mov ax, [edi + input + 24]
    mov [edi + 0x52f0d], ax

    mov dword ptr [edi + 0x52f0f], 0
    mov dword ptr [edi + 0x52ccc], 0xbeef
    mov dword ptr [edi + 0x52cd0], -1
    mov word ptr [edi + 0x35916], 0x20
    mov word ptr [edi + 0x35916 + 4 * 0x520], 0x30
    mov word ptr [edi + 0x35916 + 9 * 0x520], 0x40
    mov word ptr [edi + 0x3edb6 + 0x20 + 2], 60
    mov word ptr [edi + 0x3edb6 + 0x30 + 2], 40
    mov word ptr [edi + 0x3edb6 + 0x40 + 2], 24

    mov dword ptr [edi + OBJECTS + OBJECT_BYTES], 0xd00dfeed
    push es
    push ds
    pop es
    cld
    copy_seed CARS, INPUT_HEADER, CARS_BYTES
    copy_seed OBJECTS, (INPUT_HEADER + CARS_BYTES), OBJECT_BYTES
    pop es

    imul eax, [edi + input + 4], CAR_BYTES
    lea esi, [edi + eax + CARS]
    mov ebp, [edi + input]
    call powerup_entry

    image_base
    movzx eax, word ptr [edi + 0x5294c]
    mov [edi + output], eax
    movzx eax, word ptr [edi + 0x5294e]
    mov [edi + output + 4], eax
    movzx eax, word ptr [edi + 0x52f0d]
    mov [edi + output + 8], eax
    mov eax, [edi + 0x52f0f]
    test eax, eax
    jz .Lcursor
    sub eax, edi
.Lcursor:
    mov [edi + output + 12], eax
    mov eax, [edi + 0x52ccc]
    mov [edi + output + 16], eax
    mov eax, [edi + 0x52cd0]
    cmp eax, -1
    je .Ltarget
    sub eax, edi
.Ltarget:
    mov [edi + output + 20], eax
    mov eax, [edi + OBJECTS + OBJECT_BYTES]
    mov [edi + output + 24], eax

    lea esi, [edi + OBJECTS]
    lea ebx, [edi + CARS]
    lea edx, [ebx + CARS_BYTES]
    mov ecx, 256
.Lnormalize_targets:
    mov eax, [esi + 0x14]
    cmp eax, ebx
    jb .Ladvance
    cmp eax, edx
    jae .Ladvance
    sub [esi + 0x14], edi
.Ladvance:
    add esi, 32
    loop .Lnormalize_targets

    lea edx, [edi + output]
    mov ecx, OUTPUT_HEADER
    call .Lwrite
    lea edx, [edi + CARS]
    mov ecx, CARS_BYTES
    call .Lwrite
    lea edx, [edi + OBJECTS]
    mov ecx, OBJECT_BYTES
    call .Lwrite
    jmp .Lnext

.Lcreate:
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    movzx eax, ax
    mov [edi + output_handle], eax
    ret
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
    jmp powerup_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
input: .space INPUT_BYTES
output: .space OUTPUT_HEADER
input_name: .asciz "C:\\POWERUP.IN"
output_name: .asciz "C:\\POWERUP.OUT"
initial_name: .asciz "C:\\INITIAL.OBJ"

.section .note.GNU-stack,"",@progbits
