.intel_syntax noprefix
.code32
.text
.global speed_seed, speed_capture
.extern road_speed_entry

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

.balign 4
saved_edi: .long 0
saved_car: .long 0
input_handle: .long 0
output_handle: .long 0
input_row:
input_flags: .long 0
input_speed: .long 0
input_rate: .long 0
input_limit: .long 0
input_delta: .long 0
input_countdown: .long 0
input_preview: .long 0
input_boost: .long 0
input_slow: .long 0
input_end:
output_speed: .long 0
output_preview: .long 0
output_effect: .long 0
output_words: .space 8
output_end:
input_name: .asciz "C:\\SPEED.IN"
output_name: .asciz "C:\\SPEED.OUT"

/* Enter from ROAD's live player update, then replay only the speed block. */
speed_seed:
    mov edx, edi
    image_base
    mov dword ptr [edi + saved_edi], edx
    mov dword ptr [edi + saved_car], esi
    mov eax, ebp
    and eax, 3
    cmp eax, 3
    jne .Lfailure

    lea edx, [edi + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lfailure
    movzx eax, ax
    mov dword ptr [edi + input_handle], eax
    lea edx, [edi + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfailure
    movzx eax, ax
    mov dword ptr [edi + output_handle], eax

.Lnext:
    mov ebx, dword ptr [edi + input_handle]
    lea edx, [edi + input_row]
    mov ecx, input_end - input_row
    mov ax, 0x3f00
    int 0x21
    jc .Lfailure
    test ax, ax
    jz .Ldone
    cmp ax, input_end - input_row
    jne .Lfailure

    mov esi, dword ptr [edi + saved_car]
    lea edx, [edi + input_row]
    mov ebp, dword ptr [edx + input_flags - input_row]
    mov eax, dword ptr [edx + input_speed - input_row]
    mov dword ptr [esi + 0x2c], eax
    mov eax, dword ptr [edx + input_rate - input_row]
    mov dword ptr [esi + 0x30], eax
    mov eax, dword ptr [edx + input_limit - input_row]
    mov dword ptr [esi + 0x3c], eax
    mov eax, dword ptr [edx + input_delta - input_row]
    mov dword ptr [edi + 0x14200], eax
    mov eax, dword ptr [edx + input_countdown - input_row]
    mov dword ptr [edi + 0x593de], eax
    mov eax, dword ptr [edx + input_preview - input_row]
    mov dword ptr [edi + 0x511da], eax
    mov eax, dword ptr [edx + input_boost - input_row]
    mov dword ptr [edi + 0x511de], eax
    mov eax, dword ptr [edx + input_slow - input_row]
    mov dword ptr [edi + 0x511e2], eax
    mov dword ptr [esi + 0xf0], 0x12345678
    mov dword ptr [esi + 0x12c], 0xbeefbeef
    mov dword ptr [esi + 0x130], 0xbeefbeef
    mov edi, dword ptr [edi + saved_edi]
    jmp road_speed_entry

speed_capture:
    image_base
    mov eax, dword ptr [esi + 0x2c]
    mov dword ptr [edi + output_speed], eax
    mov eax, dword ptr [edi + 0x511da]
    mov dword ptr [edi + output_preview], eax
    mov eax, dword ptr [esi + 0xf0]
    mov dword ptr [edi + output_effect], eax
    mov eax, dword ptr [esi + 0x12c]
    mov dword ptr [edi + output_words], eax
    mov eax, dword ptr [esi + 0x130]
    mov dword ptr [edi + output_words + 4], eax
    mov ebx, dword ptr [edi + output_handle]
    lea edx, [edi + output_speed]
    mov ecx, output_end - output_speed
    mov ax, 0x4000
    int 0x21
    jc .Lfailure
    cmp ax, output_end - output_speed
    jne .Lfailure
    jmp .Lnext

.Ldone:
    mov ax, 0x4c00
    int 0x21
.Lfailure:
    mov ax, 0x4cff
    int 0x21
    hlt

.section .note.GNU-stack,"",@progbits
