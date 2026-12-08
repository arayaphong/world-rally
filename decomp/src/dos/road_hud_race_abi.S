.intel_syntax noprefix
.code32
.text
.global road_hud_rank_abi, road_hud_speed_abi, road_hud_number, road_hud_glyph
.extern road_hud_draw_rank, road_hud_draw_speed, road_le_hud_number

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

entry road_hud_rank_abi, road_hud_draw_rank
entry road_hud_speed_abi, road_hud_draw_speed

road_hud_number:
    pushad
    mov eax, [esp + 36]
    mov ebx, [esp + 40]
    mov edi, [esp + 44]
    call road_le_hud_number
    popad
    ret

/* The generated icon blitter expects the glyph data, row skip and destination
   in ESI, EDX and EDI. Preserve the registers it leaves for the caller. */
road_hud_glyph:
    pushad
    mov eax, [esp + 36]
    mov ebp, [eax + 8]
    mov ecx, [eax + 24]
    mov eax, [eax + 28]
    mov esi, [esp + 40]
    mov ebx, [esp + 44]
    mov edi, [esp + 48]
    mov edx, [esp + 52]
    call ebx
    mov eax, [esp + 36]
    mov [eax], edi
    mov [eax + 4], esi
    mov [eax + 8], ebp
    mov [eax + 24], ecx
    popad
    ret

.section .note.GNU-stack,"",@progbits
