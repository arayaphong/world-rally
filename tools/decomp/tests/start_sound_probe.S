.intel_syntax noprefix
.code32
.text
.global observe_sound, run_decoder, run_mixer, emit
observe_sound:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    mov ax,0x3c00
    xor cx,cx
    lea edx,[ebp+filename]
    int 0x21
    jc failed
    mov [ebp+handle],ax
    push ebp
    call sound_cases
    pop ebp
    movzx ebx,word ptr [ebp+handle]
    mov ax,0x3e00
    int 0x21
    mov ax,0x4c00
    int 0x21
failed:
    mov ax,0x4c57
    int 0x21
run_decoder:
    push edi
    mov edi,[esp+8]
    cmp dword ptr [esp+12],1
    je 2f
    call bank_entry
    jmp 3f
2:  call song_entry
3:  jnc 4f
    mov eax,-1
4:  pop edi
    ret
run_mixer:
    jmp mixer_entry
emit:
    pushad
    mov ebp,[esp+36]
    movzx ebx,word ptr [ebp+handle]
    mov edx,[esp+40]
    mov ecx,[esp+44]
    mov ax,0x4000
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    popad
    ret
filename: .asciz "RESULT.BIN"
handle: .word 0
.section .note.GNU-stack,"",@progbits
