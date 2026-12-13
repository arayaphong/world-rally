/* Test-only LE hooks. The game still counts every finish and writes the results. */
.intel_syntax noprefix
.code32
.text
.global seed_final_lap, observe_car_finish, observe_result_write
.extern original_result_writer
.ifdef ROAD_FINISH_AFTER_CAR_UPDATE
.extern original_car_update
.endif

.equ cars, 0x4f698
.equ car_size, 0x148
.equ lap_limit, 0x5954e

.macro get_image_base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

/* Runs at the green-light path, after positions and car fields exist. */
seed_final_lap:
    pushfd
    pushad
    get_image_base
    cmp dword ptr [ebx + seeded_laps], 0
    jne .seed_done
    movzx eax, word ptr [ebx + lap_limit]
    test eax, eax
    jz .seed_done
    lea edi, [ebx + cars]
    mov ecx, 8
.check_grid:
    cmp word ptr [edi + 0xa2], 0
    jne .seed_done
    cmp dword ptr [edi + 0xe4], -1
    jne .seed_done
    add edi, car_size
    loop .check_grid
    lea edi, [ebx + cars]
    mov ecx, 8
.seed_grid:
    mov word ptr [edi + 0xa2], ax
    add edi, car_size
    loop .seed_grid
    mov dword ptr [ebx + seeded_laps], eax
.seed_done:
    popad
    popfd
    ret

/* Observe the first update with a recorded rank on the final line crossing. */
observe_car_finish:
.ifdef ROAD_FINISH_AFTER_CAR_UPDATE
    call original_car_update
.endif
.ifndef ROAD_FINISH_AT_RESUME
    mov dword ptr [esi + 0xe4], eax
.endif
    pushfd
    pushad
    get_image_base
.ifdef ROAD_FINISH_AT_RESUME
    cmp dword ptr [esi + 0xe4], -1
    je .finish_done
    mov ax, word ptr [ebx + lap_limit]
    inc ax
    cmp word ptr [esi + 0xa2], ax
    jne .finish_done
    mov eax, esi
    sub eax, ebx
    sub eax, cars
    xor edx, edx
    mov ecx, car_size
    div ecx
    bts dword ptr [ebx + observed_slots], eax
    jc .finish_done
.endif
    mov ecx, dword ptr [ebx + finish_count]
    cmp ecx, 8
    jae .finish_done
    inc dword ptr [ebx + finish_count]
    imul ecx, ecx, 24
    lea edi, [ebx + finish_records + ecx]
    mov eax, esi
    sub eax, ebx
    sub eax, cars
    xor edx, edx
    mov ecx, car_size
    div ecx
    mov dword ptr [edi], eax
    movzx eax, word ptr [esi + 0xa2]
    mov dword ptr [edi + 4], eax
    mov eax, dword ptr [esi + 0xe4]
    mov dword ptr [edi + 8], eax
    mov eax, dword ptr [esi + 0xcc]
    mov dword ptr [edi + 12], eax
    mov eax, dword ptr [esi + 0xd4]
    mov dword ptr [edi + 16], eax
    mov eax, dword ptr [esi + 0xe0]
    mov dword ptr [edi + 20], eax
.finish_done:
    popad
    popfd
.ifdef ROAD_FINISH_AT_RESUME
.ifndef ROAD_FINISH_AFTER_CAR_UPDATE
.ifdef ROAD_FINISH_AFTER_MOTION
    and dword ptr [esi + 0xcc], 0xfff77fff
.else
    mov eax, dword ptr [esi + 0x74]
    add eax, dword ptr [esi + 0x8c]
.endif
.endif
.endif
    ret

observe_result_write:
    call original_result_writer
    pushfd
    pushad
    get_image_base
    lea edx, [ebx + trace_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .result_done
    get_image_base
    lea edx, [ebx + trace_data]
    movzx ebx, ax
    mov ecx, trace_end - trace_data
    mov ax, 0x4000
    int 0x21
    mov ax, 0x3e00
    int 0x21
.result_done:
    popad
    popfd
    ret

trace_name: .asciz "C:\\FINISH.BIN"
.align 4
.ifdef ROAD_FINISH_AT_RESUME
observed_slots: .long 0
.endif
trace_data: .ascii "RDF1"
seeded_laps: .long 0
finish_count: .long 0
finish_records: .space 8 * 24
trace_end:

.section .note.GNU-stack,"",@progbits
