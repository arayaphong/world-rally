.intel_syntax noprefix
.code32
.text
.global surface_seed, surface_capture
.extern road_surface_entry, road_surface_after_capture, road_surface_shutdown

.macro image_base
    call 1f
1:
    pop edi
    sub edi, offset 1b
.endm

.macro car_input name, address
    mov eax, dword ptr [edi + input_\name]
    mov dword ptr [esi + \address], eax
.endm

.macro car_output name, address
    mov eax, dword ptr [esi + \address]
    mov dword ptr [edi + output_\name], eax
.endm

/* Replace the live car loop's CALL. Other cars still go through the routine. */
surface_seed:
    test byte ptr [esi + 0xcc], 2
    jz .Loriginal
    image_base
    mov dword ptr [edi + saved_car], esi

    /* Two Scotland row fixtures and four descriptors, including the airborne one. */
    mov dword ptr [edi + 0x68502], 0x00000002
    mov word ptr [edi + 0x68506], 4
    mov dword ptr [edi + 0x68510], 0x00030004
    mov word ptr [edi + 0x68514], 0
    mov dword ptr [edi + 0x4d276], 0x4000
    mov word ptr [edi + 0x4d27e], 0x444
    mov dword ptr [edi + 0x4d296], 0x10000
    mov word ptr [edi + 0x4d29e], 0x111
    mov word ptr [edi + 0x4d2a6], 0
    mov word ptr [edi + 0x4d2b2], 0
    mov dword ptr [edi + 0x4d2b6], 0xc000
    mov word ptr [edi + 0x4d2be], 0x222
    mov word ptr [edi + 0x4d2c6], 2
    mov word ptr [edi + 0x4d2d2], 0
    mov dword ptr [edi + 0x4d2d6], 0x8000
    mov word ptr [edi + 0x4d2de], 0x333
    mov word ptr [edi + 0x4d2e6], 0
    mov word ptr [edi + 0x4d2f2], 7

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
    car_input distance, 0x24
    car_input lateral, 0x44
    car_input speed, 0x2c
    car_input base_limit, 0x34
    car_input base_rate, 0x38
    car_input slope, 0x6c
    car_input height, 0x60
    car_input ground, 0x70
    car_input height_offset, 0x78
    car_input height_correction, 0x7c
    car_input flags, 0xcc
    car_input timer, 0x13c
    car_input phase, 0x140
    car_input pulse, 0x144
    mov ax, word ptr [edi + input_boost]
    mov word ptr [esi + 0x118], ax
    mov al, byte ptr [edi + input_mode]
    mov byte ptr [edi + 0x5cac0], al
    mov eax, dword ptr [edi + input_delta]
    mov dword ptr [edi + 0x14200], eax
    mov dword ptr [esi + 0x30], 0x12345678
    mov dword ptr [esi + 0x3c], 0x12345678
    mov dword ptr [esi + 0xc4], 0x12345678
    mov word ptr [esi + 0xac], 0x4444
    mov byte ptr [edi + 0x50685], 0x7f
.Loriginal:
    jmp road_surface_entry

surface_capture:
    test byte ptr [esi + 0xcc], 2
    jz .Lcontinue
    mov edx, edi
    image_base
    sub edx, edi
    mov dword ptr [edi + output_descriptor], edx
    mov dword ptr [edi + output_flags], ebp
    car_output car_flags, 0xcc
    car_output speed, 0x2c
    car_output rate, 0x30
    car_output limit, 0x3c
    car_output effect, 0xc4
    movzx eax, word ptr [esi + 0xac]
    mov dword ptr [edi + output_surface_id], eax
    movzx eax, byte ptr [edi + 0x50685]
    mov dword ptr [edi + output_grounded], eax
    car_output timer, 0x13c
    car_output phase, 0x140
    car_output pulse, 0x144
    mov ebx, dword ptr [edi + output_handle]
    lea edx, [edi + output_descriptor]
    mov ecx, output_end - output_descriptor
    mov ax, 0x4000
    int 0x21
    jc .Lfailure
    cmp ax, output_end - output_descriptor
    jne .Lfailure
    jmp .Lnext

.Lcontinue:
    mov eax, dword ptr [esi + 0x2c]
    ror eax, 16
    jmp road_surface_after_capture

.Ldone:
    mov ebx, dword ptr [edi + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfailure
    mov ebx, dword ptr [edi + input_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfailure
    /* ROAD releases its sound and timer IRQs before returning to DOS. */
    jmp road_surface_shutdown
.Lfailure:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
saved_car: .long 0
input_handle: .long 0
output_handle: .long 0
input_row:
input_distance: .long 0
input_lateral: .long 0
input_speed: .long 0
input_base_limit: .long 0
input_base_rate: .long 0
input_slope: .long 0
input_height: .long 0
input_ground: .long 0
input_height_offset: .long 0
input_height_correction: .long 0
input_flags: .long 0
input_timer: .long 0
input_phase: .long 0
input_pulse: .long 0
input_boost: .long 0
input_mode: .long 0
input_delta: .long 0
input_end:
output_descriptor: .long 0
output_flags: .long 0
output_car_flags: .long 0
output_speed: .long 0
output_rate: .long 0
output_limit: .long 0
output_effect: .long 0
output_surface_id: .long 0
output_grounded: .long 0
output_timer: .long 0
output_phase: .long 0
output_pulse: .long 0
output_end:
input_name: .asciz "C:\\SURFACE.IN"
output_name: .asciz "C:\\SURFACE.OUT"

.section .note.GNU-stack,"",@progbits
