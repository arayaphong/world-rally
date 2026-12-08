.intel_syntax noprefix
.code32
.text
.global road_hud_lap_abi, road_lap_draw_text, road_lap_draw_digit
.extern road_hud_draw_lap, road_hud_lap_continue, road_le_lap_text, road_le_lap_number

road_hud_lap_abi:
    pushad
    cld
    mov ecx, esp
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push ecx
    push eax
    call road_hud_draw_lap
    add esp, 8
    popad
    jmp road_hud_lap_continue

/* Text keeps its input registers, but EDI belongs to the C caller. */
road_lap_draw_text:
    push edi
    mov eax, [esp + 8]
    mov edi, [esp + 12]
    call road_le_lap_text
    pop edi
    ret

/* The number helper takes a digit count in EBX and uses callee-saved registers. */
road_lap_draw_digit:
    push ebp
    push edi
    push esi
    push ebx
    mov eax, [esp + 20]
    mov edi, [esp + 24]
    mov ebx, 1
    call road_le_lap_number
    pop ebx
    pop esi
    pop edi
    pop ebp
    ret

.section .note.GNU-stack,"",@progbits
