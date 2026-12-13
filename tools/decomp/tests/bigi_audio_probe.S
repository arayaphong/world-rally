/* DOSBox-only probe. PMODE/W enters with flat DS. Fetch the object base from
   EIP, as in the production WAV adapters. Replace VGA waits with event bytes
   so all 256 input levels can be tested independently of the host refresh. */
.intel_syntax noprefix
.code32
.text
.global probe_entry, observe_wait, observe_volume
.equ music_volume, 0x223b2
.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg, offset 1b
.endm

probe_entry:
    cld
    image_base ebp
    lea edi, [ebp + events]
    mov [ebp + cursor], edi
    xor esi, esi
.test_level:
    mov eax, esi
    mov [ebp + music_volume], al
    mov ecx, 0xdeadcafe
    call fade
    pushfd
    pop eax
    mov edi, [ebp + cursor]
    /* Record the volume returned in ECX, the restored byte and CMP flags. */
    mov [edi], ecx
    mov dl, [ebp + music_volume]
    mov [edi + 4], dl
    and eax, 0x8c5
    mov [edi + 5], ax
    lea edi, [edi + 7]
    mov [ebp + cursor], edi
    inc esi
    cmp esi, 256
    jb .test_level
    /* Run the same music startup, poll and shutdown entry points as BIGI. */
    mov dword ptr [ebp + 0x220ff], 19
    call play
    call poll
    call stop
    mov eax, 0x3c00
    xor ecx, ecx
    lea edx, [ebp + filename]
    int 0x21
    jc .failed
    movzx ebx, ax
    mov eax, 0x4000
    lea edx, [ebp + events]
    mov ecx, [ebp + cursor]
    sub ecx, edx
    push ecx
    int 0x21
    pop ecx
    jc .failed
    cmp ax, cx
    jne .failed
    mov eax, 0x3e00
    int 0x21
    jc .failed
    mov eax, 0x4c00
    int 0x21
.failed:
    mov eax, 0x4c01
    int 0x21

observe_wait:
    pushfd
    pushad
    image_base ebx
    mov edx, [ebx + cursor]
    mov byte ptr [edx], 'W'
    inc dword ptr [ebx + cursor]
    popad
    popfd
    ret

observe_volume:
    pushfd
    pushad
    image_base ebx
    mov edx, [ebx + cursor]
    mov al, [ebx + music_volume]
    mov [edx], al
    inc dword ptr [ebx + cursor]
    popad
    popfd
    jmp volume_adapter

filename: .asciz "AUDIO.OUT"
cursor: .long 0
events: .space 24576
.section .note.GNU-stack,"",@progbits
