.intel_syntax noprefix
.code32
.text
.global height_seed, height_capture_recover, height_capture_prepare, height_capture_speed
.global height_capture_steering, height_capture_after_steering, height_capture_counter, height_capture_integrate
.extern height_contact, height_recover, height_prepare, height_air, height_counter, height_integrate, height_shutdown

.equ INPUT_HEADER, 36
.equ TRACK_BYTES, 8 * 14
.equ CAR_BYTES, 0x148
.equ INPUT_BYTES, INPUT_HEADER + TRACK_BYTES + CAR_BYTES
.equ OUTPUT_BYTES, 12 + CAR_BYTES

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

height_seed:
    image_base
    mov [edi + car_pointer], esi
    sub esp, INPUT_BYTES
    mov [edi + scratch], esp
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
    mov ebx, [edi + input_handle]
    mov edx, [edi + scratch]
    mov ecx, INPUT_BYTES
    mov ax, 0x3f00
    int 0x21
    jc .Lfail
    test ax, ax
    jz .Ldone
    cmp ax, INPUT_BYTES
    jne .Lfail

    mov ebx, edi
    mov esi, [edi + scratch]
    mov ebp, [esi + 4]
    mov eax, [esi + 8]
    mov [ebx + 0x14200], eax
    mov ax, [esi + 16]
    mov [ebx + 0x4d2a8], ax
    mov eax, [esi + 20]
    mov [ebx + 0x593de], eax
    mov al, [esi + 24]
    mov [ebx + 0x5cac0], al
    mov ax, [esi + 28]
    mov [ebx + 0x5294e], ax
    mov eax, [ebx + car_pointer]
    sub eax, ebx
    sub eax, 0x4f698
    cdq
    mov ecx, 0x148
    idiv ecx
    add eax, [esi + 32]
    mov [ebx + 0x5294c], ax
    lea eax, [ebx + 0x684fe + TRACK_BYTES]
    mov [ebx + 0x684f6], eax
    mov word ptr [ebx + 0x4d2a6], 0
    mov word ptr [ebx + 0x4d2c6], 1
    mov dword ptr [ebx + 0x684d8], 0
    mov edx, esi
    add esi, INPUT_HEADER
    lea edi, [ebx + 0x684fe]
    mov ecx, TRACK_BYTES / 4
    push es
    push ds
    pop es
    cld
    rep movsd
    mov edi, [ebx + car_pointer]
    mov ecx, CAR_BYTES / 4
    rep movsd
    pop es
    mov esi, [ebx + car_pointer]
    lea edi, [ebx + 0x4d296]
    mov eax, [edx]
    cmp eax, 0
    je .Lcontact
    cmp eax, 1
    je .Lrecover
    cmp eax, 2
    je .Lprepare
    cmp eax, 3
    je .Lair
    cmp eax, 4
    je .Lcounter
    cmp eax, 5
    jne .Lfail
    jmp height_integrate
.Lcontact:
    mov edi, [edx + 12]
    call .Lcontact_call
    mov eax, 0x50579
    jmp .Lcapture
.Lcontact_call:
    pushad
    jmp height_contact
.Lrecover:
    jmp height_recover
.Lprepare:
    jmp height_prepare
.Lair:
    jmp height_air
.Lcounter:
    jmp height_counter

.macro capture_at name, resume
\name:
    mov eax, \resume
    jmp .Lcapture
.endm

capture_at height_capture_recover, 0x50c32
capture_at height_capture_prepare, 0x50d73
capture_at height_capture_speed, 0x510d6
capture_at height_capture_steering, 0x5124f
capture_at height_capture_after_steering, 0x514e5
capture_at height_capture_counter, 0x5156e
capture_at height_capture_integrate, 0x51dd8

.Lcapture:
    mov ecx, eax
    image_base
    mov ebx, edi
    mov edx, [ebx + scratch]
    mov [edx], ecx
    mov [edx + 4], ebp
    mov eax, [ebx + 0x684d8]
    test eax, eax
    jz .Lsave_cue
    sub eax, ebx
.Lsave_cue:
    mov [edx + 8], eax
    lea edi, [edx + 12]
    mov ecx, CAR_BYTES / 4
    push es
    push ds
    pop es
    cld
    rep movsd
    pop es
    mov edi, ebx
    mov ebx, [edi + output_handle]
    mov ecx, OUTPUT_BYTES
    mov ax, 0x4000
    int 0x21
    jc .Lfail
    cmp ax, OUTPUT_BYTES
    jne .Lfail
    jmp .Lnext

.Ldone:
    add esp, INPUT_BYTES
    mov ebx, [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    mov ebx, [edi + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    jmp height_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
car_pointer: .long 0
scratch: .long 0
input_handle: .long 0
output_handle: .long 0
input_name: .asciz "C:\\HEIGHT.IN"
output_name: .asciz "C:\\HEIGHT.OUT"

.section .note.GNU-stack,"",@progbits
