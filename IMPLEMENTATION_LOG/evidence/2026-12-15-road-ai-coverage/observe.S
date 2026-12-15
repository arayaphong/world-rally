.text
.equ AUDIT_SIZE, 822
.Lauto_use:
    cmp dword ptr [ebx + LIGHTS], 0
    jg 1f
    cmp dword ptr [ebx + CARS + 0x114], -1
    je 1f
    or dword ptr [ebx + pressed], 32
    cmp dword ptr [ebx + first_use], -1
    jne 1f
    mov eax, [ebx + FRAME]
    mov [ebx + first_use], eax
1:  ret

.Laudit_row:
    pushad
    cld
    imul edi, [ebx + written], AUDIT_SIZE
    lea edi, [ebx + audit_rows + edi]
    emit FRAME
    emit 0x5ca6c
    emit 0x5c56c
    emit 0x5c570
    lea esi, [ebx + 0x4cea6]
    mov ecx, 64
    rep movsd
    lea esi, [ebx + 0x5c574]
    mov ecx, 19
    rep movsw
    lea esi, [ebx + OBJECTS]
    mov ecx, 256
1:  mov ax, [esi]
    stosw
    add esi, 32
    loop 1b
    cmp dword ptr [ebx + 0x5c45d], 35
    jne 2f
    cmp dword ptr [ebx + first_ai], -1
    jne 2f
    mov eax, [ebx + FRAME]
    mov [ebx + first_ai], eax
2:  popad
    ret

.Laudit_present:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + first_use]
    jne 1f
    lea edx, [ebx + use_vga]
    call .Lpicture
1:  mov eax, [ebx + FRAME]
    cmp eax, [ebx + first_ai]
    jne 2f
    lea edx, [ebx + ai_vga]
    call .Lpicture
2:  ret

.Laudit_flush:
    lea edx, [ebx + audit_name]
    call .Lopen_output
    lea edx, [ebx + audit_rows]
    imul edi, [ebx + written], AUDIT_SIZE
    call .Lwrite_all
    jmp .Lclose_output
audit_name: .asciz "C:\\AUDIT.OUT"
use_vga: .asciz "C:\\USE.VGA"
ai_vga: .asciz "C:\\AICUE.VGA"
.balign 4
first_use: .long -1
first_ai: .long -1
audit_rows: .space CAPACITY * AUDIT_SIZE
