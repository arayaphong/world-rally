/* The real Accept callback reads scripted key samples at its frame boundary.
 * The host disables VGA output for this direct probe. */
.intel_syntax noprefix
.code32
.text

.global probe_main, observe_warning_frame
probe_main:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp + filename]
    int 0x21
    jc failed
    mov [ebp + handle],ax
    lea esi,[ebp + cases]
test_case:
    mov al,[esi]
    mov [ebp + 1],al
    mov ax,[esi + 2]
    mov [ebp + 2],ax
    mov byte ptr [ebp + warning_frames],0
    mov byte ptr [ebp + 0x2416c],0x1c
    mov dword ptr [ebp + 0x42f6],0x11223344
    mov dword ptr [ebp + 0x42fa],0x55667788
    pushad
    mov esi,ebp
    lea edi,[ebp + saved_cfg]
    mov ecx,68
    rep movsb
    popad
    push esi
    mov eax,0xaced1234
    call setup_accept_original_entry
    pop esi
    pushfd
    pop ecx
    cmp eax,0xaced1234
    jne failed
    cmp byte ptr [ebp + warning_frames],0
    jne verify_warning
    and ecx,0x41
    cmp ecx,0x40
    jne failed
    jmp record_result
verify_warning:
    test ecx,1
    jz failed
record_result:
    pushad
    mov esi,ebp
    lea edi,[ebp + saved_cfg]
    mov ecx,68
    repe cmpsb
    popad
    jne failed
    mov al,[ebp + 0x4d583]
    mov [ebp + record],al
    mov ax,[ebp + 0x4d585]
    mov [ebp + record + 2],ax
    mov eax,[ebp + 0x42f6]
    mov [ebp + record + 4],eax
    mov eax,[ebp + 0x42fa]
    mov [ebp + record + 8],eax
    mov al,[ebp + 0x2416c]
    mov [ebp + record + 12],al
    mov ax,0x4000
    movzx ebx,word ptr [ebp + handle]
    mov ecx,16
    lea edx,[ebp + record]
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    add esi,4
    lea edi,[ebp + end_cases]
    cmp esi,edi
    jne test_case
    mov ax,0x3e00
    int 0x21
    mov ax,0x4c00
    int 0x21
failed:
    mov ax,0x4c16
    int 0x21

observe_warning_frame:
    push eax
    push ecx
    push edx
    call 1f
1:  pop ecx
    sub ecx,offset 1b
    movzx edx,byte ptr [ecx + warning_frames]
    cmp edx,warning_key_end-warning_keys
    jae failed
    mov al,[ecx + warning_keys + edx]
    mov [ecx + 0x2416c],al
    inc byte ptr [ecx + warning_frames]
    pop edx
    pop ecx
    pop eax
    ret

cases:
    .word 0,0x220
    .word 0x10,0x240
    .word 0x10,0x260
    .word 0x20,0x220
    .word 0x20,0x260
    .word 0x21,0x220
    .word 0x21,0x260
    .word 0x22,0x220
    .word 0x22,0x260
    .word 0x11,0x240
    .word 0x23,0x220
end_cases:
record:
    .byte 0
warning_frames:
    .byte 0
    .space 14
warning_keys:
    .byte 0x1c,0x30,0x9c,0x80,0x01,0x50,0xd0
warning_key_end:
saved_cfg: .space 68
handle: .word 0
filename: .asciz "SOUND.OUT"

.section .note.GNU-stack,"",@progbits
