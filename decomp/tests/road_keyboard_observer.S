.intel_syntax noprefix
.code32
.text
.global road_observe_motion, road_trace_mask

/* Trace only the player, after all four stock car updates for the tick. */
road_observe_motion:
    pushfd
    pushad
    test byte ptr [esi + 0xcc], 2
    jz .Ldone
    call .Lbase
.Lbase:
    pop edi
    sub edi, offset .Lbase
    mov eax, dword ptr [edi + road_trace_mask]
    and eax, 0xf8010000
    cmp eax, dword ptr [edi + last_mask]
    jne .Lsample
    test byte ptr [edi + 0x6473c], 7
    jnz .Ldone
.Lsample:
    mov dword ptr [edi + last_mask], eax
    mov dword ptr [edi + sample_mask], eax
    mov eax, dword ptr [edi + 0x6473c]
    mov dword ptr [edi + sample_tick], eax
    mov eax, dword ptr [esi + 0x2c]
    mov dword ptr [edi + sample_speed], eax
    mov eax, dword ptr [esi + 0x44]
    mov dword ptr [edi + sample_lateral], eax
    mov eax, dword ptr [esi + 0x48]
    mov dword ptr [edi + sample_lateral_frac], eax
    mov eax, dword ptr [esi + 0x24]
    mov dword ptr [edi + sample_distance], eax
    mov ax, word ptr [esi + 0xa2]
    mov word ptr [edi + sample_lap], ax
    mov ax, word ptr [esi + 0x11a]
    mov word ptr [edi + sample_steering], ax

    mov ebx, dword ptr [edi + trace_handle]
    test ebx, ebx
    jns .Lwrite
    lea edx, [edi + trace_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Ldone
    movzx ebx, ax
    mov dword ptr [edi + trace_handle], ebx
.Lwrite:
    lea edx, [edi + sample_tick]
    mov ecx, sample_end - sample_tick
    mov ax, 0x4000
    int 0x21
.Ldone:
    popad
    popfd
    add esi, 0x148
    ret

.balign 4
road_trace_mask: .long 0
last_mask: .long -1
trace_handle: .long -1
trace_name: .asciz "C:\\ROADKEY.BIN"
.balign 4
sample_tick: .long 0
sample_mask: .long 0
sample_speed: .long 0
sample_lateral: .long 0
sample_lateral_frac: .long 0
sample_distance: .long 0
sample_lap: .word 0
sample_steering: .word 0
sample_end:

.section .note.GNU-stack,"",@progbits
