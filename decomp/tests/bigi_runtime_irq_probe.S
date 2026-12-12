/* DOSBox-only IRQ observer. DOS writes run on the outer thread at shutdown. */
.intel_syntax noprefix
.code32
.text
.global before_start, active_frame, before_exit, reject_vector

.ifdef START_RUNTIME
.set period_word, 0x148d0
.else
.set period_word, 0x1450c
.endif
.ifdef START_RUNTIME
.set tick_value, 0x148dc
.else
.set tick_value, 0x14518
.endif
.ifdef START_RUNTIME
.set grip_mode, 0x220cc
.else
.set grip_mode, 0x21cc8
.endif
.ifdef START_RUNTIME
.set grip_sample, 0x220d0
.else
.set grip_sample, 0x21ccc
.endif
.ifdef START_RUNTIME
.set grip_bits, 0x220d4
.else
.set grip_bits, 0x21cd0
.endif
.ifdef START_RUNTIME
.set vga_adjust, 0x85d
.else
.set vga_adjust, 0x498
.endif
.macro image_base
    call 1f
1:  pop ebp
    sub ebp, offset 1b
.endm
.macro vector dest
    mov eax, 0x204
    mov ebx, 8
    int 0x31
    mov [ebp + \dest], edx
    mov [ebp + \dest + 4], cx
.endm

before_start:
    pushfd
    pushad
    image_base
    vector previous
    popad
    popfd
    jmp original_start

active_frame:
    pushfd
    pushad
    image_base
    inc dword ptr [ebp + frames]
    cmp dword ptr [ebp + frames], 1
    jne .resume
    vector active
    mov eax, [ebp + active]
    sub eax, ebp
    mov [ebp + active_offset], eax
    mov ax, [ebp + period_word]
    mov [ebp + period], ax
    mov eax, [ebp + tick_value]
    mov [ebp + elapsed], eax
    mov eax, [ebp + grip_mode]
    mov [ebp + grip_active], eax
    mov eax, [ebp + grip_sample]
    mov [ebp + grip_buttons], eax
    mov eax, [ebp + grip_bits]
    mov [ebp + grip_state], eax
.resume:
.ifdef START_RUNTIME
    mov eax, [ebp + frames]
    cmp eax, 4
    sete byte ptr [ebp + 0xcc2 + 0x50]
    cmp eax, 8
    sete byte ptr [ebp + 0xcc2 + 0x1c]
.endif
    popad
    popfd
    jmp original_frame

before_exit:
    pushfd
    pushad
    image_base
    vector restored
    /* Mode 3 diagnostics clear VGA. Snapshot the transfer block before BIOS. */
    mov esi, 0xafa00
    sub esi, [ebp + vga_adjust]
    lea edi, [ebp + transfer_block]
    mov ecx, 219
    push es
    push ds
    pop es
    cld
    rep movsb
    pop es
    xor ecx, ecx
    lea edx, [ebp + path]
    mov eax, 0x3c00
    int 0x21
    jc .error
    movzx ebx, ax
    lea edx, [ebp + previous]
    mov ecx, end_data - previous
    mov eax, 0x4000
    int 0x21
    jc .error
    cmp ax, end_data - previous
    jne .error
    mov eax, 0x3e00
    int 0x21
    jc .error
    popad
    popfd
    jmp original_exit
.error:
    mov eax, 0x4c63
    int 0x21

/* The replaced instruction pair is INT 31h / SETNC AL. */
reject_vector:
    push ebp
    image_base
    cmp ax, REJECT_SERVICE
    jne .forward
    inc dword ptr [ebp + attempts]
    cmp dword ptr [ebp + rejected], REJECT_COUNT
    jae .forward
    inc dword ptr [ebp + rejected]
    xor al, al
    pop ebp
    ret
.forward:
    pop ebp
    int 0x31
    setnc al
    ret

.ifdef START_RUNTIME
.include "start_effect_probe.inc"
.endif

path: .asciz "C:\\IRQ.OUT"
previous: .long 0
          .word 0
active: .long 0
        .word 0
restored: .long 0
          .word 0
active_offset: .long 0
period: .word 0
elapsed: .long 0
frames: .long 0
grip_active: .long 0
grip_buttons: .long 0
grip_state: .long 0
attempts: .long 0
rejected: .long 0
transfer_block: .space 219
.ifdef START_RUNTIME
effect_count: .long 0
effects: .space 2 * 36
.endif
end_data:
.section .note.GNU-stack,"",@progbits
