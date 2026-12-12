/* Test-only entry tests the real Accept callback and records its result.
 * The no-device dialog is replaced by a capture stub for direct testing. */
.intel_syntax noprefix
.code32
.text

.global probe_main, record_not_found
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
    mov byte ptr [ebp + missed],0
    mov dword ptr [ebp + 0x42f6],0x11223344
    mov dword ptr [ebp + 0x42fa],0x55667788
    push esi
    mov eax,0xaced1234
    call setup_accept_original_entry
    pop esi
    pushfd
    pop ecx
    cmp eax,0xaced1234
    jne failed
    cmp byte ptr [ebp + missed],0
    jne record_result
    and ecx,0x41
    cmp ecx,0x40
    jne failed
record_result:
    mov al,[ebp + 0x4d583]
    mov [ebp + record],al
    mov ax,[ebp + 0x4d585]
    mov [ebp + record + 2],ax
    mov eax,[ebp + 0x42f6]
    mov [ebp + record + 4],eax
    mov eax,[ebp + 0x42fa]
    mov [ebp + record + 8],eax
    mov ax,0x4000
    movzx ebx,word ptr [ebp + handle]
    mov ecx,12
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

record_not_found:
    mov byte ptr [ebp + missed],1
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
missed:
    .byte 0
    .space 10
handle: .word 0
filename: .asciz "SOUND.OUT"

.section .note.GNU-stack,"",@progbits
