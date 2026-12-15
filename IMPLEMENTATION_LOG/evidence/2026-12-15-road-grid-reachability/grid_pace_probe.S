/* Sample the inputs to ROAD's longitudinal advance. ESI is the car and EBP is its flags. */
.global observe_grid_pace
.equ GRID_PACE_RECORD, 52

observe_grid_pace:
    pushfd
    pushad
    base
    cld
    lea eax, [ebx + CARS]
    cmp esi, eax
    jne .Lpace_observed
    cmp dword ptr [ebx + grid_started], -1
    je .Lpace_observed
    cmp dword ptr [esi + 0x24], GRID_PACE_TRACE_FIRST
    jb .Lpace_observed
    cmp dword ptr [esi + 0x24], GRID_PACE_TRACE_LAST
    ja .Lpace_observed
    cmp dword ptr [ebx + grid_pace_count], CAPACITY
    jae .Lpace_observed
    imul edi, [ebx + grid_pace_count], GRID_PACE_RECORD
    lea edi, [ebx + grid_pace_records + edi]
    emit FRAME
    emit DELTA
    car_emit 0x24
    car_emit 0x28
    car_emit 0x2c
    car_emit 0x40
    car_emit 0x10
    car_emit 0x4c
    car_emit 0x74
    car_emit 0x8c
    car_emit 0x6c
    mov eax, ebp
    stosd
    xor eax, eax
    test ebp, 1
    jz .Lpace_tail
    cmp esi, [ebx + 0x5c39c]
    sete al
.Lpace_tail:
    stosd
    inc dword ptr [ebx + grid_pace_count]
.Lpace_observed:
    popad
    popfd
    mov eax, [esi + 0x74]
    add eax, [esi + 0x8c]
    ret

.Lgrid_pace_flush:
    lea edx, [ebx + grid_pace_name]
    call .Lopen_output
    lea edx, [ebx + grid_pace_records]
    imul edi, [ebx + grid_pace_count], GRID_PACE_RECORD
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
grid_pace_count: .long 0
grid_pace_name: .asciz "C:\\PACE.OUT"
.balign 4
grid_pace_records: .space CAPACITY * GRID_PACE_RECORD
