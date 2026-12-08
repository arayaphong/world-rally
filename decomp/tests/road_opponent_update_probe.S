.intel_syntax noprefix
.code32
.text
.global observe_opponent_update
.extern opponent_update_entry

.equ CARS, 0x4f698
.equ CAR_BYTES, 0x148
.equ RANK, 0x5c364
.equ META, 0x5c3a4
.equ EVENT_DELAY, 0x5ca6c
.equ PENDING, 0x5c56c
.equ EVENT_INDEX, 0x5c570
.equ EVENT_TIMER, 0x5c45d
.equ EVENT_TARGET, 0x5c461
.equ EVENT_COMMAND, 0x5c465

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

.ifdef LIVE_EVENT
/* Expire only the distance delay and let the race loop find an eligible gap. */
observe_opponent_update:
    pushfd
    pushad
    image_base
    cmp byte ptr [ebx + phase], 0
    jne .Lrun
    cmp dword ptr [ebx + 0x593de], 0
    jg .Lrun
    mov dword ptr [ebx + EVENT_DELAY], 0
    mov byte ptr [ebx + phase], 1
.Lrun:
    popad
    popfd
    call opponent_update_entry
    pushfd
    pushad
    image_base
    cld
    movzx ecx, byte ptr [ebx + phase]
    test ecx, ecx
    jz .Lresume
    cmp ecx, 1
    jne .Lactive
    cmp dword ptr [ebx + EVENT_TIMER], 35
    jne .Lresume
    jmp .Llive_record
.Lactive:
    cmp dword ptr [ebx + EVENT_TIMER], 0
    jge .Lresume
    mov esi, [ebx + EVENT_TARGET]
    cmp ecx, 2
    jne .Lconsumed
    test dword ptr [esi + 0xcc], 0x10000
    jz .Lresume
    jmp .Llive_record
.Lconsumed:
    cmp dword ptr [esi + 0x114], -1
    jne .Lresume
.Llive_record:
    imul edi, ecx, 40
    lea edi, [ebx + samples + edi - 40]
    emit 0x6473c
    emit 0x593de
    emit EVENT_DELAY
    emit EVENT_INDEX
    emit EVENT_TIMER
    mov esi, [ebx + EVENT_TARGET]
    mov eax, esi
    sub eax, ebx
    stosd
    emit EVENT_COMMAND
    mov eax, [esi + 0x114]
    stosd
    mov eax, [esi + 0xcc]
    stosd
    emit CARS+0x134
    inc byte ptr [ebx + phase]
    cmp byte ptr [ebx + phase], 4
    jne .Lresume
    call .Lopen_output
    lea edx, [ebx + samples]
    mov ecx, 120
    call .Lwrite
    jmp .Ldone
.Lresume:
    popad
    popfd
    ret

phase: .byte 0
samples: .space 120

.else
.equ STATE_BYTES, 56
.equ INPUT_BYTES, STATE_BYTES + 32 + 64 + 128 + 8 * CAR_BYTES

/* Start from the normal scene entry, but load and observe controlled scenarios. */
observe_opponent_update:
    image_base
    lea edx, [ebx + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    mov [ebx + input_handle], ax
    call .Lopen_output
.Lnext:
    lea edx, [ebx + input]
    mov ecx, INPUT_BYTES
    push ebx
    movzx ebx, word ptr [ebx + input_handle]
    mov ax, 0x3f00
    int 0x21
    pop ebx
    jc .Lerror
    test ax, ax
    jz .Lclose_input
    cmp ax, INPUT_BYTES
    jne .Lerror
    cld

    lea esi, [ebx + input]
    lodsd
    mov [ebx + steps], eax
    lea edx, [ebx + fields]
    mov ecx, 12
.Lseed_globals:
    lodsd
    mov edi, [edx]
    mov [ebx + edi], eax
    add edx, 4
    loop .Lseed_globals
    lodsd
    mov [ebx + 0x59550], ax
    imul eax, [ebx + EVENT_TARGET], CAR_BYTES
    lea eax, [ebx + CARS + eax]
    mov [ebx + EVENT_TARGET], eax

    lea edi, [ebx + 0x527b8]
    mov ecx, 8
    rep movsd
    lea edi, [ebx + RANK]
    mov ecx, 8
.Lseed_rank:
    lodsd
    imul eax, CAR_BYTES
    lea eax, [ebx + CARS + eax]
    stosd
    movsd
    loop .Lseed_rank
    lea edi, [ebx + META]
    mov ecx, 8
.Lseed_meta:
    lodsd
    imul eax, CAR_BYTES
    lea eax, [ebx + CARS + eax]
    stosd
    movsd
    movsd
    movsd
    loop .Lseed_meta
    lea edi, [ebx + CARS]
    mov ecx, 8*CAR_BYTES/4
    rep movsd

.Lstep:
    call opponent_update_entry
    image_base
    lea edi, [ebx + scratch]
    emit EVENT_DELAY
    emit PENDING
    emit EVENT_INDEX
    emit EVENT_TIMER
    mov eax, [ebx + EVENT_TARGET]
    sub eax, ebx
    stosd
    emit EVENT_COMMAND
    emit 0x5c840
    lea edx, [ebx + scratch]
    mov ecx, 28
    call .Lwrite
    lea esi, [ebx + META]
    lea edi, [ebx + scratch]
    mov ecx, 8
.Lobserve_meta:
    lodsd
    sub eax, ebx
    stosd
    movsd
    movsd
    movsd
    loop .Lobserve_meta
    lea edx, [ebx + scratch]
    mov ecx, 128
    call .Lwrite
    lea edx, [ebx + CARS]
    mov ecx, 8*CAR_BYTES
    call .Lwrite
    dec dword ptr [ebx + steps]
    jnz .Lstep
    jmp .Lnext

.Lclose_input:
    push ebx
    movzx ebx, word ptr [ebx + input_handle]
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    jmp .Ldone

fields: .long 0x593da, 0x6805c, 0x14200, EVENT_DELAY, PENDING, EVENT_INDEX, EVENT_TIMER
        .long EVENT_TARGET, EVENT_COMMAND, 0x5c696, 0x5cac1, 0x5c840
steps: .long 0
input_handle: .word 0
input: .space INPUT_BYTES
scratch: .space 128
input_name: .asciz "C:\\OPPTEST.IN"
.endif

.Lopen_output:
    lea edx, [ebx + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + output_handle], ax
    ret
.Lwrite:
    push ebx
    movzx ebx, word ptr [ebx + output_handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lerror
    cmp ax, cx
    jne .Lerror
    ret
.Ldone:
    movzx ebx, word ptr [ebx + output_handle]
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

output_handle: .word 0
output_name: .asciz "C:\\OPPTEST.OUT"

.section .note.GNU-stack,"",@progbits
