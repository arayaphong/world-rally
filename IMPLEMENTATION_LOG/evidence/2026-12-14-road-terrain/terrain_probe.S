/* Linked after transition_probe.S. Each hook replays its displaced instruction(s). */
.text
.global observe_deck, observe_crest_gate, observe_crest_fall, observe_other_fall
.global observe_map_touch, observe_object_touch, observe_crest_scan

.equ TERRAIN_RECORD, 44
.equ DECK, 1
.equ CREST_GATE, 2
.equ CREST_FALL, 3
.equ OTHER_FALL, 4
.equ MAP_TOUCH, 5
.equ OBJECT_TOUCH, 6
.equ CREST_SCAN, 7

.macro terrain_event kind
    pushfd
    pushad
    mov ecx, \kind
    mov edx, ebx  /* effective height before the selected branch */
    call .Lterrain_event
    popad
    popfd
.endm

observe_deck:
    terrain_event DECK
    mov eax, [esi + 0xec]
    mov [esi + 0x60], eax
    ret

observe_crest_gate:
    terrain_event CREST_GATE
    cmp dword ptr [esi + 0x2c], 0x70000
    ret

observe_crest_scan:
    terrain_event CREST_SCAN
    mov ebp, [esi + 0x24]
    shr ebp, 6
    ret

observe_crest_fall:
    terrain_event CREST_FALL
    mov word ptr [esi + 0x9c], 2
    ret

observe_other_fall:
    terrain_event OTHER_FALL
    mov word ptr [esi + 0x9c], 4
    ret

observe_map_touch:
    terrain_event MAP_TOUCH
    mov [esi + 0x60], edi
    mov dword ptr [esi + 0x78], 0
    ret

observe_object_touch:
    terrain_event OBJECT_TOUCH
    mov eax, [esi + 0xec]
    mov [esi + 0x60], eax
    ret

.Lterrain_event:
    base
    cld
    lea eax, [ebx + CARS]
    cmp esi, eax
    jne .Lterrain_event_done
.ifdef GRID_DRIVE
    cmp dword ptr [ebx + grid_started], -1
.else
    cmp dword ptr [ebx + seeded_frame], -1
.endif
    je .Lterrain_event_done
    cmp dword ptr [ebx + terrain_count], CAPACITY
    jae .Lterrain_event_done
    mov ebp, edi  /* interpolated MAP floor at the current distance */
    imul edi, [ebx + terrain_count], TERRAIN_RECORD
    lea edi, [ebx + terrain_records + edi]
    emit FRAME
    mov eax, ecx
    stosd
    car_emit 0x24
    car_emit 0x44
    car_emit 0x2c
    mov eax, ebp
    stosd
    car_emit 0xec
    mov eax, edx
    stosd
    car_emit 0x68
    car_emit 0xc4
    car_emit 0xcc
    inc dword ptr [ebx + terrain_count]

    cmp ecx, MAP_TOUCH
    je .Lmark_touch
    cmp ecx, OBJECT_TOUCH
    je .Lmark_touch
    mov eax, [esi + 0x24]
    cmp eax, [ebx + approach]
    jb .Lterrain_event_done
    cmp eax, [ebx + launch_lane]
    jae .Lterrain_event_done
    cmp ecx, DECK
    je .Lmark_deck
    cmp ecx, CREST_GATE
    je .Lmark_gate
    cmp ecx, CREST_SCAN
    je .Lmark_scan
    cmp dword ptr [ebx + fall_frame], -1
    jne .Lterrain_event_done
    mov eax, [ebx + FRAME]
    mov [ebx + fall_frame], eax
    ret
.Lmark_gate:
    cmp dword ptr [ebx + gate_frame], -1
    jne .Lterrain_event_done
    mov eax, [ebx + FRAME]
    mov [ebx + gate_frame], eax
    ret
.Lmark_scan:
    cmp dword ptr [ebx + arrange_rivals], 2  /* strictly descending geometry control */
    jne .Lterrain_event_done
    cmp dword ptr [ebx + scan_frame], -1
    jne .Lterrain_event_done
    mov eax, [ebx + FRAME]
    mov [ebx + scan_frame], eax
    ret
.Lmark_deck:
    cmp dword ptr [ebx + deck_frame], -1
    jne .Lterrain_event_done
    mov eax, [esi + 0xec]
    sub eax, ebp
    cmp eax, 0x180000
    jl .Lterrain_event_done
    mov eax, [ebx + FRAME]
    mov [ebx + deck_frame], eax
    ret
.Lmark_touch:
    cmp dword ptr [ebx + fall_frame], -1
    je .Lterrain_event_done
    cmp dword ptr [ebx + touch_frame], -1
    jne .Lterrain_event_done
    mov eax, [ebx + FRAME]
    mov [ebx + touch_frame], eax
.Lterrain_event_done:
    ret

.Lterrain_after:
    cmp dword ptr [ebx + arrange_rivals], 1  /* bridge traversal */
    jne .Lterrain_after_done
    cmp dword ptr [ebx + clear_frame], -1
    jne .Lterrain_after_done
    mov eax, [esi + 0x24]
    cmp eax, [ebx + launch_lane]
    jb .Lterrain_after_done
    mov eax, [ebx + FRAME]
    mov [ebx + clear_frame], eax
.Lterrain_after_done:
    ret

.Lterrain_present:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + deck_frame]
    jne .Lterrain_picture_gate
    lea edx, [ebx + terrain_deck_name]
    call .Lpicture
.Lterrain_picture_gate:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + scan_frame]
    jne .Lterrain_gate_frame
    lea edx, [ebx + terrain_scan_name]
    call .Lpicture
.Lterrain_gate_frame:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + fall_frame]
    je .Lterrain_picture_fall
    cmp eax, [ebx + gate_frame]
    jne .Lterrain_picture_fall
    lea edx, [ebx + terrain_gate_name]
    call .Lpicture
.Lterrain_picture_fall:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + fall_frame]
    jne .Lterrain_picture_touch
    lea edx, [ebx + terrain_fall_name]
    call .Lpicture
.Lterrain_picture_touch:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + touch_frame]
    jne .Lterrain_picture_clear
    lea edx, [ebx + terrain_touch_name]
    call .Lpicture
.Lterrain_picture_clear:
    mov eax, [ebx + FRAME]
    cmp eax, [ebx + clear_frame]
    jne .Lterrain_picture_done
    lea edx, [ebx + terrain_clear_name]
    call .Lpicture
.Lterrain_picture_done:
    ret

.Lterrain_flush:
    lea edx, [ebx + terrain_trace_name]
    call .Lopen_output
    lea edx, [ebx + terrain_records]
    imul edi, [ebx + terrain_count], TERRAIN_RECORD
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
terrain_count: .long 0
deck_frame: .long -1
scan_frame: .long -1
gate_frame: .long -1
fall_frame: .long -1
touch_frame: .long -1
clear_frame: .long -1
terrain_trace_name: .asciz "C:\\TERRAIN.OUT"
terrain_deck_name: .asciz "C:\\DECK.VGA"
terrain_scan_name: .asciz "C:\\SCAN.VGA"
terrain_gate_name: .asciz "C:\\GATE.VGA"
terrain_fall_name: .asciz "C:\\FALL.VGA"
terrain_touch_name: .asciz "C:\\TOUCH.VGA"
terrain_clear_name: .asciz "C:\\CLEAR.VGA"
.balign 4
terrain_records: .space CAPACITY * TERRAIN_RECORD
