/* Test instrument at the WAV poller's tail jump. The timer/keyboard handlers
 * still run, but the scene receives a known elapsed value and neutral inputs.
 * Record the DAC, displayed VGA and newly composed back buffer after each tick. */
.intel_syntax noprefix
.code32
.text
.global observe_frame
observe_frame:
    pushfd
    pushad
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    mov eax, [ebp + header]
    inc eax
    cmp eax, 1500
    ja failed
    mov [ebp + header], eax
    dec eax
    and eax, 3
    movzx edx, byte ptr [ebp + timing + eax]
    mov [ebp + header + 4], edx
    mov [ebp + 0x14518], edx
    mov eax, [ebp]
    mov [ebp + header + 8], eax
    mov byte ptr [ebp + 0x14514], 0x80
    mov dword ptr [ebp + 0x21cd0], 0
    mov word ptr [ebp + 0x21379], 0
    push ebp
    call run_scene
    pop ebp
    mov eax, [ebp]
    mov [ebp + header + 12], eax
    mov al, [ebp + 0x22ceb]
    mov [ebp + header + 16], al
    mov al, [ebp + 0x22ced]
    mov [ebp + header + 17], al
    xor eax, eax
    mov dx, 0x3c7
    out dx, al
    mov dx, 0x3c9
    lea edi, [ebp + dac]
    mov ecx, 768
    rep insb
    cmp dword ptr [ebp + header], 1
    jne write_record
    mov eax, 0x3c00
    xor ecx, ecx
    lea edx, [ebp + filename]
    int 0x21
    jc failed
    movzx ebx, ax
    mov [ebp + handle], ebx
write_record:
    mov ebx, [ebp + handle]
    lea edx, [ebp + header]
    mov ecx, 20 + 768
    call write
    mov edx, 0xa0000
    sub edx, [ebp + 0x498]
    mov ecx, 64000
    call write
    mov edx, [ebp + 0x97f]
    mov ecx, 64000
    call write
    cmp byte ptr [ebp + 0x22ced], 0
    je finished
    mov eax, 0x3e00
    int 0x21
    jc failed
    /* After natural completion, compare boundary inputs through the same
     * dispatch. A stage outside 0..6 takes the documented default exit if
     * the input is neutral. Finish with a neutral case for the START fixture. */
    mov dword ptr [ebp], 7
    xor edi, edi
key_case:
    mov esi, edi
    shl esi, 3
    lea esi, [ebp + key_inputs + esi]
    mov al, [esi]
    mov [ebp + 0x14514], al
    movzx eax, byte ptr [esi + 1]
    mov [ebp + 0x21cc8], eax
    movzx eax, word ptr [esi + 2]
    mov [ebp + 0x21cd0], eax
    mov ax, [esi + 4]
    mov [ebp + 0x21379], ax
    mov byte ptr [ebp + 0x22ced], 0
    mov byte ptr [ebp + 0x22ceb], 1
    push ebp
    push edi
    call run_scene
    pop edi
    pop ebp
    mov eax, edi
    imul eax, eax, 221
    lea ebx, [ebp + key_results + eax]
    mov al, [ebp + 0x22ceb]
    mov [ebx], al
    mov al, [ebp + 0x22ced]
    mov [ebx + 1], al
    mov esi, 0xafa00
    sub esi, [ebp + 0x498]
    push edi
    lea edi, [ebx + 2]
    mov ecx, 219
    rep movsb
    pop edi
    inc edi
    cmp edi, offset key_count
    jb key_case
    mov ax, 0x3c00
    xor ecx, ecx
    lea edx, [ebp + keys_filename]
    int 0x21
    jc failed
    movzx ebx, ax
    lea edx, [ebp + key_results]
    mov ecx, key_count * 221
    call write
    mov ax, 0x3e00
    int 0x21
    jc failed
finished:
    popad
    popfd
    ret
write:
    mov eax, 0x4000
    push ecx
    int 0x21
    pop ecx
    jc failed
    cmp ax, cx
    jne failed
    ret
failed:
    mov ax, 0x4c5b
    int 0x21
timing: .byte 4, 9, 6, 5
filename: .asciz "C:\\SCENE.BIN"
keys_filename: .asciz "C:\\SCENE.KEY"
.macro key_case_data key, grip, grip_mask, joystick
    .byte \key, \grip
    .word \grip_mask, \joystick, 0
.endm
key_inputs:
    key_case_data 0,    0, 0,      0
    key_case_data 0x7f, 0, 0,      0
    key_case_data 0x80, 0, 0xfff,  0
    key_case_data 0x80, 1, 0x800,  0
    key_case_data 0xff, 1, 0x1000, 0
    key_case_data 0x80, 2, 0xfff,  0
    key_case_data 0xff, 0, 0,      0x80
    key_case_data 0x80, 0, 0,      0x100
key_count = (. - key_inputs) / 8
key_results: .space key_count * 221
handle: .long 0
header: .space 20
dac: .space 768
.section .note.GNU-stack,"",@progbits
