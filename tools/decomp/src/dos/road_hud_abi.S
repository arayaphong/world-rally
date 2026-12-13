.intel_syntax noprefix
.code32
.text
.global road_hud_abi
.extern road_hud_publish, road_hud_icon, road_hud_return
.equ HUD, 0x68060

road_hud_abi:
    bt ebp, 1
    jnc road_hud_return

    pushad
    mov ecx, esp
    call 1f
1:
    pop eax
    add eax, offset HUD - 1b
    push ecx
    push eax
    push esi
    call road_hud_publish
    add esp, 12
    popad
    jmp road_hud_icon

.section .note.GNU-stack,"",@progbits
