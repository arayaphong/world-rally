/* Read the current lane codes at the surface-selection checkpoint. */
.equ SHOULDER_RECORD, 20
.equ SHOULDER_WRITE_RECORD, 24
.equ SHOULDER_WRITE_CAP, 4096
.Lshoulder_surface:
    imul edi, [ebx + transition_count], SHOULDER_RECORD
    lea edi, [ebx + shoulder_rows + edi]
    emit FRAME
    car_emit 0x24
    mov edx, eax
    shr edx, 6
    imul edx, edx, 14
    lea edx, [ebx + TRACK_START + edx]
    movzx eax, word ptr [edx + 4]
    stosd
    movzx eax, word ptr [edx + 6]
    stosd
    movzx eax, word ptr [edx + 8]
    stosd
    ret

.Lshoulder_flush:
    lea edx, [ebx + shoulder_trace_name]
    call .Lopen_output
    lea edx, [ebx + shoulder_rows]
    imul edi, [ebx + transition_count], SHOULDER_RECORD
    call .Lwrite_all
.ifdef SURFACE_WRITES
    call .Lclose_output
    lea edx, [ebx + shoulder_write_name]
    call .Lopen_output
    lea edx, [ebx + shoulder_write_rows]
    imul edi, [ebx + shoulder_write_count], SHOULDER_WRITE_RECORD
    call .Lwrite_all
.endif
    jmp .Lclose_output

shoulder_trace_name: .asciz "C:\\ROWSURF.OUT"
.balign 4
shoulder_rows: .space CAPACITY * SHOULDER_RECORD

.ifdef SURFACE_WRITES
.global observe_shoulder_write

/* ROAD switches both paired rows. Observe the original stores without changing AX. */
observe_shoulder_write:
    pushfd
    pushad
    movzx edx, ax
    base
    cld
    cmp dword ptr [ebx + seeded_frame], -1
    je .Lshoulder_write_done
    cmp dword ptr [ebx + shoulder_write_count], SHOULDER_WRITE_CAP
    jae .Lshoulder_write_done
    imul edi, [ebx + shoulder_write_count], SHOULDER_WRITE_RECORD
    lea edi, [ebx + shoulder_write_rows + edi]
    emit FRAME
    lea eax, [esi + 4 - TRACK_START]
    sub eax, ebx
    stosd
    movzx eax, word ptr [esi + 4]
    stosd
    mov eax, edx
    stosd
    movzx eax, word ptr [esi + 0x12]
    stosd
    lea eax, [edx + 1]
    stosd
    inc dword ptr [ebx + shoulder_write_count]
.Lshoulder_write_done:
    popad
    popfd
    mov [esi + 4], ax
    inc ax
    ret

shoulder_write_name: .asciz "C:\\SURFWR.OUT"
.balign 4
shoulder_write_count: .long 0
shoulder_write_rows: .space SHOULDER_WRITE_CAP * SHOULDER_WRITE_RECORD
.endif
