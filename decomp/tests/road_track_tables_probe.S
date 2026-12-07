.intel_syntax noprefix
.code32
.text
.global observe_track_tables, track_probe_map_error, track_probe_groups_error, track_probe_moving_error
.extern track_probe_oscillators_setup
.ifdef TRACK_OVERRIDE_TYPE
.global track_probe_override_type
.extern track_probe_group_entry
.endif

.equ MAP, 0x684fe
.equ OBJ, 0x6a5ce
.equ GROUPS, 0x67aa4
.equ MOVING, 0x570b4
.equ TRIGGERS, 0x5bb03
.equ OSCILLATORS, 0x529cc

.macro write_field address, length
    lea edx, [ebx + \address]
    mov ecx, \length
    call .Lwrite
.endm

.ifdef TRACK_OVERRIDE_TYPE
/* Reclassify a common Scotland sprite after descriptors are loaded for a capacity test. */
track_probe_override_type:
    pushfd
    push eax
    call 1f
1:
    pop eax
    sub eax, offset 1b
    and word ptr [eax + 0x4bcee + 9*36], 0x0fff
    or word ptr [eax + 0x4bcee + 9*36], TRACK_OVERRIDE_TYPE*0x1000
    pop eax
    popfd
    jmp track_probe_group_entry
.endif

/* Observe after the scene has initialized the last of the tracked object tables. */
observe_track_tables:
    call track_probe_oscillators_setup
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
    cld
    lea edx, [ebx + name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    mov [ebx + handle], ax

    lea edi, [ebx + header]
    mov eax, [ebx + 0x593da]
    stosd
    mov eax, [ebx + 0x684fa]
    stosd
    mov eax, [ebx + 0x684f6]
    sub eax, ebx
    sub eax, MAP
    stosd
    mov eax, [ebx + 0x67aa0]
    sub eax, ebx
    sub eax, GROUPS
    shr eax, 2
    stosd
    mov eax, [ebx + 0x593d6]
    stosd
    mov eax, [ebx + 0x56c80]
    sub eax, ebx
    sub eax, MOVING
    stosd
    mov eax, [ebx + 0x5bafb]
    stosd
    mov eax, [ebx + 0x5baff]
    sub eax, ebx
    sub eax, TRIGGERS
    stosd
    movzx eax, word ptr [ebx + 0x529ca]
    stosd
    write_field header, 36

    lea esi, [ebx + GROUPS]
    lea edi, [ebx + scratch]
    mov ecx, [ebx + header + 12]
    cmp ecx, 256
    jae .Lfail
    mov edx, ecx
    jecxz .Lgroup_tail
.Lgroup:
    lodsd
    sub eax, ebx
    sub eax, OBJ
    stosd
    loop .Lgroup
.Lgroup_tail:
    mov ecx, 256
    sub ecx, edx
    rep movsd
    write_field scratch, 1024

    lea esi, [ebx + TRIGGERS]
    lea edi, [ebx + scratch]
    mov ecx, [ebx + header + 24]
    cmp ecx, 16
    ja .Lfail
    mov edx, ecx
    jecxz .Ltrigger_tail
.Ltrigger:
    movsd
    lodsd
    sub eax, ebx
    sub eax, OBJ
    stosd
    loop .Ltrigger
.Ltrigger_tail:
    mov ecx, 16
    sub ecx, edx
    shl ecx, 1
    rep movsd
    write_field scratch, 128

    lea esi, [ebx + OSCILLATORS]
    lea edi, [ebx + scratch]
    mov ecx, [ebx + header + 32]
    cmp ecx, 16
    ja .Lfail
    mov edx, ecx
    jecxz .Loscillator_tail
.Loscillator:
    lodsd
    sub eax, ebx
    sub eax, OBJ
    stosd
    movsd
    loop .Loscillator
.Loscillator_tail:
    mov ecx, 16
    sub ecx, edx
    shl ecx, 1
    rep movsd
    write_field scratch, 128
    write_field MOVING, 8192
    write_field MAP, 0x20d0
    write_field OBJ, 0x3800
    write_field 0x4bcee, 39*36

    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    mov ax, 0x4c00
    jmp .Lexit

track_probe_map_error:
    mov ax, 0x4c74
    jmp .Lexit
track_probe_groups_error:
    mov ax, 0x4c75
    jmp .Lexit
track_probe_moving_error:
    mov ax, 0x4c76
    jmp .Lexit

.Lwrite:
    push ebx
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lfail
    cmp ax, cx
    jne .Lfail
    ret
.Lfail:
    mov ax, 0x4cff
.Lexit:
    int 0x21
    hlt

.balign 4
handle: .word 0
header: .space 36
scratch: .space 1024
name: .asciz "C:\\TABLES.OUT"

.section .note.GNU-stack,"",@progbits
