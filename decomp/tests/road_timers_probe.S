.intel_syntax noprefix
.code32
.text
.global timers_probe
.extern timers_speed, timers_flags, timers_icon, timers_command, timers_target, timers_shutdown

.equ CARS, 0x4f698
.equ CAR_BYTES, 0x148
.equ OBJECTS, 0x570b4
.equ OBJECT_BYTES, 3 * 32
.equ LIST, 0x529cc
.equ INPUT_HEADER, 72
.equ OUTPUT_HEADER, 60
.equ INPUT_BYTES, INPUT_HEADER + CAR_BYTES

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

timers_probe:
    image_base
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

    mov eax, [edi + input + 12]
    mov [edi + 0x14200], eax
    mov eax, [edi + input + 16]
    mov [edi + 0x593de], eax
    mov eax, [edi + input + 20]
    mov [edi + 0x511da], eax
    mov eax, [edi + input + 24]
    mov [edi + 0x511de], eax
    mov eax, [edi + input + 28]
    mov [edi + 0x511e2], eax
    mov ax, [edi + input + 32]
    mov [edi + 0x5294c], ax
    mov ax, [edi + input + 36]
    mov [edi + 0x5294e], ax
    mov eax, [edi + input + 40]
    mov [edi + 0x6805c], eax
    mov ax, [edi + input + 44]
    mov [edi + 0x529ca], ax
    mov byte ptr [edi + 0x4a0c0], 0x71

    push es
    push ds
    pop es
    cld
    push edi
    add edi, OBJECTS
    xor eax, eax
    mov ecx, OBJECT_BYTES / 4
    rep stosd
    pop edi
    lea esi, [edi + OBJECTS]
    lea ebx, [edi + LIST]
    lea edx, [edi + input + 48]
    mov ecx, 3
.Lseed_object:
    mov ax, [edx]
    mov [esi + 2], ax
    mov [ebx], esi
    mov eax, [edx + 4]
    mov [ebx + 4], eax
    add esi, 32
    add ebx, 8
    add edx, 8
    loop .Lseed_object

    imul eax, [edi + input + 4], CAR_BYTES
    lea eax, [edi + eax + CARS]
    mov [edi + car_pointer], eax
    push edi
    lea esi, [edi + input + INPUT_HEADER]
    mov edi, eax
    mov ecx, CAR_BYTES / 4
    rep movsd
    pop edi
    pop es

    mov esi, [edi + car_pointer]
    mov ebp, [edi + input + 8]
    mov eax, 0x11223344
    mov ebx, 0x22334455
    mov ecx, 0x33445566
    mov edx, 0x44556677
    cmp dword ptr [edi + input], 0
    je .Lspeed
    cmp dword ptr [edi + input], 1
    je .Lflags
    cmp dword ptr [edi + input], 2
    je .Licon
    cmp dword ptr [edi + input], 3
    je .Lcommand
    call timers_target
    jmp .Lcapture
.Lspeed:
    call timers_speed
    jmp .Lcapture
.Lflags:
    call timers_flags
    jmp .Lcapture
.Licon:
    call timers_icon
    jmp .Lcapture
.Lcommand:
    call timers_command

.Lcapture:
    image_base
    mov [edi + output], eax
    lea esi, [edi + OBJECTS]
    cmp ebx, esi
    jb .Lregs
    add esi, OBJECT_BYTES
    cmp ebx, esi
    jae .Lregs
    sub ebx, edi
.Lregs:
    mov [edi + output + 4], ebx
    mov [edi + output + 8], ecx
    mov [edi + output + 12], edx
    mov [edi + output + 16], ebp
    mov eax, [edi + 0x511da]
    mov [edi + output + 20], eax
    mov eax, [edi + 0x511de]
    mov [edi + output + 24], eax
    mov eax, [edi + 0x511e2]
    mov [edi + output + 28], eax
    movzx eax, word ptr [edi + 0x5294c]
    mov [edi + output + 32], eax
    movzx eax, word ptr [edi + 0x5294e]
    mov [edi + output + 36], eax
    movzx eax, byte ptr [edi + 0x4a0c0]
    mov [edi + output + 40], eax
    mov eax, [edi + LIST + 4]
    mov [edi + output + 44], eax
    mov eax, [edi + LIST + 12]
    mov [edi + output + 48], eax
    mov eax, [edi + LIST + 20]
    mov [edi + output + 52], eax
    movzx eax, word ptr [edi + 0x529ca]
    mov [edi + output + 56], eax

    lea edx, [edi + output]
    mov ecx, OUTPUT_HEADER
    call .Lwrite
    mov edx, [edi + car_pointer]
    mov ecx, CAR_BYTES
    call .Lwrite
    lea edx, [edi + OBJECTS]
    mov ecx, OBJECT_BYTES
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
    jmp timers_shutdown
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
input_handle: .long 0
output_handle: .long 0
car_pointer: .long 0
input: .space INPUT_BYTES
output: .space OUTPUT_HEADER
input_name: .asciz "C:\\TIMERS.IN"
output_name: .asciz "C:\\TIMERS.OUT"

.section .note.GNU-stack,"",@progbits
