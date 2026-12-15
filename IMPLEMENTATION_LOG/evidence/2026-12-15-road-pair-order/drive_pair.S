/* Observe one call on LEVEL22 at the first distance in [568,580].
   Exchange two 8-byte records for this call only in the BA build. */
.text
.Lpair_exchange:
    mov eax, [esi]
    mov edx, [esi+4]
    mov ecx, [esi+8]
    mov edi, [esi+12]
    mov [esi], ecx
    mov [esi+4], edi
    mov [esi+8], eax
    mov [esi+12], edx
    ret

.Lpair_before:
    cmp dword ptr [ebx + pair_record], -1
    jne .Lpair_end
    cmp dword ptr [ebx + grid_line], -1
    je .Lpair_end
    mov eax, [ebx + CARS + 0x24]
    sub eax, 568
    cmp eax, 12
    ja .Lpair_end
    cmp word ptr [ebx + 0x684fe + 9*14], 1
    jne .Lpair_end
    mov esi, [ebx + 0x67aa4 + 4]
    cmp dword ptr [esi], 0x03e80000
    jne .Lpair_end
    cmp dword ptr [esi+4], 0x0000ffc5
    jne .Lpair_end
    cmp dword ptr [esi+8], 0x03ac0002
    jne .Lpair_end
    cmp dword ptr [esi+12], 0x0010ffe7
    jne .Lpair_end
    mov [ebx + pair_ptr], esi
.ifdef PAIR_REVERSE
    call .Lpair_exchange
.endif
    lea edi, [ebx + pair_record]
    emit FRAME
    mov ecx, 16
    rep movsb
    lea esi, [ebx + CARS]
    mov ecx, CAR_SIZE
    rep movsb
.Lpair_end:
    ret

.Lpair_after:
    mov esi, [ebx + pair_ptr]
    test esi, esi
    je .Lpair_done
.ifdef PAIR_REVERSE
    call .Lpair_exchange
.endif
    mov dword ptr [ebx + pair_ptr], 0
    lea edi, [ebx + pair_record + 20 + CAR_SIZE]
    mov ecx, 16
    rep movsb
    lea esi, [ebx + CARS]
    mov ecx, CAR_SIZE
    rep movsb
.Lpair_done:
    ret

.Lpair_flush:
    lea edx, [ebx + pair_name]
    call .Lopen_output
    lea edx, [ebx + pair_record]
    mov edi, 36 + 2*CAR_SIZE
    call .Lwrite_all
    jmp .Lclose_output

.balign 4
pair_ptr: .long 0
pair_record: .long -1
.space 32 + 2*CAR_SIZE
pair_name: .asciz "C:\\PAIR.OUT"
