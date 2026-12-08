.intel_syntax noprefix
.code32
.text
.global road_stationary_sprites_abi, road_car_sprites_abi, road_moving_sprites_abi
.global road_sprite_pass_abi, road_sprite_call_leaf
.extern road_prepare_stationary_sprites, road_prepare_car_sprites, road_prepare_moving_sprites, road_draw_sprite_pass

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

entry road_stationary_sprites_abi, road_prepare_stationary_sprites
entry road_car_sprites_abi, road_prepare_car_sprites
entry road_moving_sprites_abi, road_prepare_moving_sprites
entry road_sprite_pass_abi, road_draw_sprite_pass

/* Load the game's register ABI for its four sprite projection and blit leaves. */
road_sprite_call_leaf:
    pushad
    mov eax, [esp + 36]
    mov edi, [eax]
    mov esi, [eax + 4]
    mov ebp, [eax + 8]
    mov ebx, [eax + 16]
    mov edx, [eax + 20]
    mov ecx, [eax + 24]
    mov eax, [eax + 28]
    call dword ptr [esp + 40]
    pushad
    cld
    mov esi, esp
    mov edi, [esp + 68]
    mov ecx, 8
    rep movsd
    add esp, 32
    popad
    ret

.section .note.GNU-stack,"",@progbits
