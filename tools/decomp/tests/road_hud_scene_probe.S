.intel_syntax noprefix
.code32
.text
.global observe_map, observe_notices
.extern map_entry, notice_entry

.equ FRAME, 0x6473c
.equ MODE, 0x481ce
.equ DATA_BASE, 0x155
.equ DEST, 0x665
.equ QUEUE_CURSOR, 0x4a189
.equ QUEUE, 0x4a18d
.equ CAR_TABLE, 0x4f698
.equ CAR_BYTES, 0x148
.equ INPUT_BYTES, 52
.equ HEADER_BYTES, 128

.macro enter
    pushfd
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro leave
    popad
    popfd
.endm

.macro emit address
    mov eax, [ebx + \address]
    stosd
.endm

.macro snapshot stage
    mov esi, esp
    mov ecx, \stage
    call .Lcapture
.endm

observe_map:
    enter
    cmp dword ptr [ebx + FRAME], 65
    jne .Lpass_map
    call .Lsetup
    call .Lseed
    snapshot 1
    leave
    call map_entry
    enter
    snapshot 2
    leave
    ret
.Lpass_map:
    leave
    jmp map_entry

observe_notices:
    enter
    cmp word ptr [ebx + handle], 0xffff
    je .Lpass_notices
    call .Lseed
    snapshot 3
    leave
    call notice_entry
    enter
    snapshot 4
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
.Lpass_notices:
    leave
    jmp notice_entry

.Lsetup:
    lea edx, [ebx + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    lea edx, [ebx + values]
    push ebx
    movzx ebx, ax
    mov ecx, INPUT_BYTES
    mov ax, 0x3f00
    int 0x21
    jc .Lerror
    cmp ax, INPUT_BYTES
    jne .Lerror
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror

    lea esi, [ebx + values]
    lea edi, [ebx + CAR_TABLE]
    mov ecx, 8
    cld
.Lcars:
    lodsd
    mov [edi + 0x24], eax
    mov dword ptr [edi + 0xcc], 0x20000000
    add edi, CAR_BYTES
    loop .Lcars
    or dword ptr [ebx + CAR_TABLE + 0xcc], 1

    lodsd
    mov ecx, eax
    lea edi, [ebx + QUEUE]
    jecxz .Lend_queue
.Lqueue:
    lodsd
    add eax, ebx
    stosd
    loop .Lqueue
.Lend_queue:
    mov [ebx + QUEUE_CURSOR], edi

    lea edx, [ebx + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + handle], ax
    ret

.Lseed:
    call .Lframe_start
    mov edi, ebp
    cld
    mov ecx, 16000
    mov eax, 0x5aa53cc3
    rep stosd
    ret

.Lframe_start:
    mov ebp, [ebx + DEST]
    cmp byte ptr [ebx + MODE], 0
    jne 1f
    sub ebp, 640
1:
    ret

.Lcapture:
    cld
    lea edi, [ebx + header]
    mov eax, ecx
    stosd
    mov ecx, 8
    rep movsd
    emit FRAME
    movzx eax, byte ptr [ebx + MODE]
    stosd
    emit DATA_BASE
    mov eax, [ebx + DEST]
    add eax, [ebx + DATA_BASE]
    stosd
    mov eax, [ebx + 0x14389]
    sub eax, ebx
    stosd
    emit 0x1438d
    emit 0x14391
    lea esi, [ebx + QUEUE]
    mov ecx, [ebx + QUEUE_CURSOR]
    sub ecx, esi
    shr ecx, 2
    mov eax, ecx
    stosd
    emit 0x4a0b8
    mov eax, [ebx + 0x684d8]
    movzx eax, word ptr [eax]
    stosd
    lea esi, [ebx + CAR_TABLE]
    mov ecx, 8
    xor edx, edx
.Lmask:
    bt dword ptr [esi + 0xcc], 0
    rcr edx, 1
    add esi, CAR_BYTES
    loop .Lmask
    mov eax, edx
    shr eax, 24
    stosd
    lea esi, [ebx + CAR_TABLE]
    mov ecx, 8
.Ldistances:
    mov eax, [esi + 0x24]
    stosd
    add esi, CAR_BYTES
    loop .Ldistances

    mov ecx, [ebx + header + 64]
    cmp ecx, 4
    ja .Lerror
    lea esi, [ebx + QUEUE]
    mov edx, 4
    sub edx, ecx
    jecxz .Lqueue_padding
.Lqueue_entries:
    lodsd
    sub eax, ebx
    stosd
    loop .Lqueue_entries
.Lqueue_padding:
    mov ecx, edx
    xor eax, eax
    rep stosd

    lea edx, [ebx + header]
    mov ecx, HEADER_BYTES
    call .Lwrite
    call .Lframe_start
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
header: .space HEADER_BYTES
palette: .space 768
values: .space INPUT_BYTES
handle: .word 0xffff
input_name: .asciz "C:\\SCENEHUD.IN"
output_name: .asciz "C:\\SCENEHUD.OUT"

.section .note.GNU-stack,"",@progbits
