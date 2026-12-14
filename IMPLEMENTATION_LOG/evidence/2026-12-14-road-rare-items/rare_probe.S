/* Assembled with the live Scotland harness. The experiment supplies selector 4 or 7. */
.text
.global observe_rare_dispatch
.extern original_powerup

.equ PLAYER_FOUR, 1
.equ PLAYER_SEVEN, 2
.equ AI_FOUR, 3
.equ AI_SEVEN, 4
.equ OCCUPIED, 5
.equ AIRBORNE_FOUR, 6
.equ OWNER, 0x5294c
.equ TIME, 0x5294e
.equ REQUEST, 0x10000
.equ IN_AIR, 0x6000000
.equ RARE_ROW, 76
.equ RARE_CAP, 32
.equ VIDEO_ROW, 16

.Lrare_drive:
    mov dword ptr [ebx + pressed], 1
    mov eax, [ebx + FRAME]
    sub eax, [ebx + go_frame]
    mov edi, esi
    mov edx, [ebx + rare_case]
    cmp dword ptr [ebx + rare_requested], -1
    jne .Lrare_check_retry
    cmp edx, AIRBORNE_FOUR
    jne .Lrare_at_age
    mov ecx, [ebx + rare_activate_after]
    sub ecx, 3
    cmp eax, ecx
    jb .Lkeys
    test dword ptr [esi + 0xcc], IN_AIR
    jnz .Lrare_at_age
    or dword ptr [ebx + pressed], 16
    jmp .Lkeys
.Lrare_at_age:
    cmp eax, [ebx + rare_activate_after]
    jb .Lkeys
    mov eax, [ebx + FRAME]
    mov [ebx + rare_requested], eax
    cmp edx, AI_FOUR
    je .Lrare_ai_start
    cmp edx, AI_SEVEN
    je .Lrare_ai_start
    mov eax, -1
    test edx, edx
    jz .Lrare_player_start
    mov eax, 4
    cmp edx, PLAYER_SEVEN
    jne .Lrare_player_start
    mov eax, 7
.Lrare_player_start:
    mov [esi + 0x114], eax
    or dword ptr [ebx + pressed], 32
    cmp edx, OCCUPIED
    jne .Lkeys
    /* Both requests enter the same car loop, with the player's slot first. */
.Lrare_ai_start:
    imul edi, [ebx + rare_other_slot], CAR_SIZE
    lea edi, [ebx + CARS + edi]
    mov eax, 4
    cmp edx, AI_SEVEN
    jne .Lrare_ai_seed
    mov eax, 7
.Lrare_ai_seed:
    mov [edi + 0x114], eax
    or dword ptr [edi + 0xcc], REQUEST
    jmp .Lkeys

.Lrare_check_retry:
    cmp dword ptr [ebx + rare_retry], -1
    jne .Lkeys
    cmp word ptr [ebx + OWNER], 0xffff
    jne .Lkeys
    mov eax, [ebx + FRAME]
    sub eax, [ebx + rare_requested]
    cmp eax, 6
    jb .Lkeys
    cmp edx, AIRBORNE_FOUR
    je .Lrare_retry_actor
    cmp edx, OCCUPIED
    jne .Lkeys
    imul edi, [ebx + rare_other_slot], CAR_SIZE
    lea edi, [ebx + CARS + edi]
.Lrare_retry_actor:
    cmp dword ptr [edi + 0x114], 4
    jne .Lkeys
    test dword ptr [edi + 0xcc], IN_AIR
    jnz .Lkeys
    mov eax, [ebx + FRAME]
    mov [ebx + rare_retry], eax
    cmp edx, AIRBORNE_FOUR
    jne .Lrare_ai_retry
    or dword ptr [ebx + pressed], 32
    jmp .Lkeys
.Lrare_ai_retry:
    or dword ptr [edi + 0xcc], REQUEST
    jmp .Lkeys

/* A request is observed before and after the stock call, including its car timers. */
observe_rare_dispatch:
    pushfd
    pushad
    base
    cld
    mov dword ptr [ebx + rare_current], 0
    test dword ptr [esi + 0xcc], REQUEST
    jz .Lrare_dispatch
    cmp dword ptr [ebx + rare_count], RARE_CAP
    jae .Lrare_dispatch
    mov [ebx + rare_current], esi
    imul edi, [ebx + rare_count], RARE_ROW
    lea edi, [ebx + rare_rows + edi]
    emit FRAME
    mov eax, esi
    sub eax, ebx
    sub eax, CARS
    xor edx, edx
    mov ecx, CAR_SIZE
    div ecx
    stosd
    mov eax, ebp
    stosd
    call .Lrare_emit_state
    mov [ebx + rare_after], edi
.Lrare_dispatch:
    popad
    popfd
    call original_powerup
    pushfd
    pushad
    base
    cld
    mov esi, [ebx + rare_current]
    test esi, esi
    jz .Lrare_dispatch_done
    mov edi, [ebx + rare_after]
    call .Lrare_emit_state
    inc dword ptr [ebx + rare_count]
    cmp dword ptr [ebx + rare_first_dispatch], -1
    jne .Lrare_dispatch_done
    mov eax, [ebx + FRAME]
    mov [ebx + rare_first_dispatch], eax
.Lrare_dispatch_done:
    popad
    popfd
    ret

.Lrare_emit_state:
    car_emit 0x114
    car_emit 0xcc
    car_emit 0x10c
    car_emit 0x124
    emit OWNER
    movzx eax, word ptr [ebx + OBJECTS]
    stosd
    car_emit 0x118
    movsx eax, word ptr [esi + 0x11c]
    stosd
    ret

.Lrare_presented:
    mov eax, [ebx + FRAME]
    sub eax, [ebx + go_frame]
    inc eax
    cmp eax, [ebx + rare_activate_after]
    jne .Lrare_use_image
    mov eax, [ebx + FRAME]
    mov [ebx + rare_images], eax
    lea edx, [ebx + rare_before_name]
    call .Lpicture
.Lrare_use_image:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + rare_first_dispatch]
    jne .Lrare_time_image
    mov [ebx + rare_images + 4], eax
    lea edx, [ebx + use_name]
    call .Lpicture
.Lrare_time_image:
    mov eax, [ebx + FRAME]
    cmp word ptr [ebx + OWNER], 0xffff
    je .Lrare_after_image
    cmp word ptr [ebx + TIME], 16
    jl .Lrare_tail_image
    cmp dword ptr [ebx + rare_images + 8], -1
    jne .Lrare_present_done
    mov [ebx + rare_images + 8], eax
    lea edx, [ebx + rare_active_name]
    jmp .Lpicture
.Lrare_tail_image:
    cmp dword ptr [ebx + rare_images + 12], -1
    jne .Lrare_present_done
    mov [ebx + rare_images + 12], eax
    lea edx, [ebx + rare_tail_name]
    jmp .Lpicture
.Lrare_after_image:
    cmp dword ptr [ebx + rare_images + 8], -1
    je .Lrare_present_done
    cmp dword ptr [ebx + rare_images + 16], -1
    jne .Lrare_present_done
    mov [ebx + rare_images + 16], eax
    lea edx, [ebx + rare_after_name]
    jmp .Lpicture
.Lrare_present_done:
    ret

.Lrare_video_frame:
    mov ecx, [ebx + rare_video_count]
    cmp ecx, CAPACITY
    jae .Lrare_video_done
    imul edi, ecx, VIDEO_ROW
    lea edi, [ebx + rare_video + edi]
    emit FRAME
    emit OWNER
    movsx eax, word ptr [ebx + 0x5bc11]
    stosd
    emit 0x52950
    inc dword ptr [ebx + rare_video_count]
.Lrare_video_done:
    ret

.Lrare_flush:
    lea edx, [ebx + rare_calls_name]
    call .Lopen_output
    lea edx, [ebx + rare_rows]
    imul edi, [ebx + rare_count], RARE_ROW
    call .Lwrite_all
    call .Lclose_output
    lea edx, [ebx + rare_image_frames_name]
    call .Lopen_output
    lea edx, [ebx + rare_images]
    mov ecx, 20
    call .Lwrite_chunk
    call .Lclose_output
    lea edx, [ebx + rare_video_name]
    call .Lopen_output
    lea edx, [ebx + rare_video]
    imul edi, [ebx + rare_video_count], VIDEO_ROW
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
rare_requested: .long -1
rare_retry: .long -1
rare_current: .long 0
rare_after: .long 0
rare_count: .long 0
rare_video_count: .long 0
rare_first_dispatch: .long -1
rare_images: .long -1, -1, -1, -1, -1
rare_calls_name: .asciz "C:\\RARECALL.OUT"
rare_image_frames_name: .asciz "C:\\RAREIMG.OUT"
rare_video_name: .asciz "C:\\RAREVID.OUT"
rare_before_name: .asciz "C:\\BEFORE.VGA"
rare_active_name: .asciz "C:\\ACTIVE.VGA"
rare_tail_name: .asciz "C:\\TAIL.VGA"
rare_after_name: .asciz "C:\\AFTER.VGA"
.balign 4
rare_rows: .space RARE_CAP * RARE_ROW
rare_video: .space CAPACITY * VIDEO_ROW
