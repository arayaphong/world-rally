.intel_syntax noprefix
.code32
.text
.global road_prepare_rows_abi, road_draw_sky_abi, road_draw_surface_abi
.global road_raster_textured_span
.extern road_prepare_rows, road_draw_sky, road_draw_surface

.macro entry name, routine
\name:
    pushad
    cld
    mov ecx, esp
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push ecx
    push eax
    call \routine
    add esp, 8
    popad
    ret
.endm

entry road_prepare_rows_abi, road_prepare_rows
entry road_draw_sky_abi, road_draw_sky
entry road_draw_surface_abi, road_draw_surface

/* The unrolled span enters through EAX, which doubles as the texture
   accumulator. Its epilogue restores EDI/EBX from the raster stack. */
road_raster_textured_span:
    push esi
    push edi
    push ebx
    mov eax, [esp + 16]
    mov edi, [esp + 20]
    mov esi, [esp + 24]
    mov ebx, [esp + 28]
    mov ecx, [esp + 32]
    call .Lraster
    pop ebx
    pop edi
    pop esi
    ret
.Lraster:
    push ebx
    push edi
    jmp eax

.section .note.GNU-stack,"",@progbits
