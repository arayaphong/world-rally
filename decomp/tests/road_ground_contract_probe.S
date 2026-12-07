.intel_syntax noprefix
.code32
.text
.global ground_seed
.extern road_ground_entry, road_ground_shutdown

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

/* Enter as a call from the live car loop, and measure after the normal return. */
ground_seed:
    test byte ptr [esi + 0xcc], 2
    jnz .Lprobe
    jmp road_ground_entry
.Lprobe:
    image_base
    mov dword ptr [edi + saved_car], esi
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

    /* A three-row ring at the start of the loaded Scotland track table. */
    lea eax, [edi + 0x68528]
    mov dword ptr [edi + 0x684f6], eax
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
    mov eax, dword ptr [edi + input_row]
    mov dword ptr [esi + 0x24], eax
    mov ax, word ptr [edi + height_row0]
    mov word ptr [edi + 0x68500], ax
    mov ax, word ptr [edi + height_row1]
    mov word ptr [edi + 0x6850e], ax
    mov ax, word ptr [edi + height_row2]
    mov word ptr [edi + 0x6851c], ax
    mov dword ptr [esi + 0x6c], 0x12345678
    mov dword ptr [esi + 0x70], 0x12345678
    mov dword ptr [esi + 0x60], 0x12345678
    /* This LE continuation copies the height passed in EDI to car+0x60. */
    or dword ptr [esi + 0xd0], 0x100000
    call road_ground_entry
    mov eax, dword ptr [esi + 0x6c]
    mov dword ptr [edi + output_slope], eax
    mov eax, dword ptr [esi + 0x70]
    mov dword ptr [edi + output_ground], eax
    mov eax, dword ptr [esi + 0x60]
    mov dword ptr [edi + output_contact], eax
    mov ebx, dword ptr [edi + output_handle]
    lea edx, [edi + output_slope]
    mov ecx, output_end - output_slope
    mov ax, 0x4000
    int 0x21
    jc .Lfailure
    cmp ax, output_end - output_slope
    jne .Lfailure
    jmp .Lnext

.Ldone:
    mov ebx, dword ptr [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfailure
    mov ebx, dword ptr [edi + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfailure
    jmp road_ground_shutdown
.Lfailure:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
saved_car: .long 0
input_handle: .long 0
output_handle: .long 0
input_row: .long 0
height_row0: .word 0
height_row1: .word 0
height_row2: .word 0
input_end:
output_slope: .long 0
output_ground: .long 0
output_contact: .long 0
output_end:
input_name: .asciz "C:\\GROUND.IN"
output_name: .asciz "C:\\GROUND.OUT"

.section .note.GNU-stack,"",@progbits
