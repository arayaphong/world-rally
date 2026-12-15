/* Snapshot at the two consecutive scene calls. Keep the CARPAIR fixture byte layout. */
.text
.global record_rivals
.extern original_pair
.equ PAIR_IN,2742
.equ PAIR_OUT,2652
.equ PAIR_SIZE,4+PAIR_IN+PAIR_OUT
.equ PAIR_MAX,96
.equ DETAIL_SIZE,8+32+CAR_SIZE+32+CAR_SIZE
.macro block address, width
    lea esi,[ebx + \address]
    mov ecx,\width
    rep movsb
.endm
record_rivals:
    pushfd
    pushad
    base
    cld
    lea edi,[ebx + scratch_pair]
    emit FRAME
    mov eax,[ebx+0x684f6]
    sub eax,ebx
    sub eax,0x684fe
    xor edx,edx
    mov ecx,14
    div ecx
    stosd
    block 0x30ff4,8
    block 0x64814,12
    block 0x4d266,16
    block (0x31228 - 38),78
    block CARS,(8 * CAR_SIZE)
    popad
    popfd
    call original_pair
    pushfd
    pushad
    base
    cld
    mov eax,[ebx + hits_written]
    mov [ebx + first_detail],eax
    lea edi,[ebx+scratch_pair+4+PAIR_IN]
    block 0x4d266,16
    block 0x64814,12
    block CARS,(8 * CAR_SIZE)
    popad
    popfd
    ret

/* ESI and EBP hold the moving entry and car at the original sound call. */
.Ldetail:
    pushad
    mov eax,[ebx+hits_written]
    imul eax,eax,DETAIL_SIZE
    lea edi,[ebx+detail_buf+eax]
    mov eax,esi
    stosd
    mov eax,ebp
    stosd
    mov ecx,32
    rep movsb
    mov esi,ebp
    mov ecx,CAR_SIZE
    rep movsb
    lea eax,[ebx+CARS]
    cmp ebp,eax
    jne .Ldetail_end
    cmp dword ptr [ebx+moving_frame],-1
    jne .Ldetail_end
    mov eax,[ebx+FRAME]
    mov [ebx+moving_frame],eax
.Ldetail_end:
    popad
    ret

.Lpost_details:
    mov edx,[ebx+first_detail]
    xor ebp,ebp
.Ldetail_loop:
    cmp edx,[ebx+hits_written]
    jae .Lpair_player
    imul eax,edx,DETAIL_SIZE
    lea eax,[ebx+detail_buf+eax]
    lea edi,[eax+8+32+CAR_SIZE]
    mov esi,[eax]
    mov ecx,32
    rep movsb
    mov esi,[eax+4]
    mov ecx,CAR_SIZE
    rep movsb
    inc edx
    inc ebp
    jmp .Ldetail_loop
.Lpair_player:
    test dword ptr [ebx+scratch_pair+4+PAIR_IN+28+0xcc],0x4000
    jz .Lcheck_ai
    cmp dword ptr [ebx+rival_frame],-1
    jne .Lsave_pair
    mov eax,[ebx+FRAME]
    mov [ebx+rival_frame],eax
    jmp .Lsave_pair
.Lcheck_ai:
    test ebp,ebp
    jnz .Lsave_pair
    cmp dword ptr [ebx+ai_kept],6
    jae .Ldetails_end
    lea esi,[ebx+scratch_pair+4+PAIR_IN+28+CAR_SIZE+0xcc]
    mov ecx,7
.Lai_loop:
    test dword ptr [esi],0x4000
    jnz .Lkeep_ai
    add esi,CAR_SIZE
    loop .Lai_loop
    ret
.Lkeep_ai:
    inc dword ptr [ebx+ai_kept]
.Lsave_pair:
    mov eax,[ebx+pair_used]
    cmp eax,PAIR_MAX
    jae .Ldetails_end
    imul eax,eax,PAIR_SIZE
    lea edi,[ebx+pair_buf+eax]
    block scratch_pair,PAIR_SIZE
    inc dword ptr [ebx+pair_used]
.Ldetails_end:
    ret

.Lboth_present:
    mov eax,[ebx+FRAME]
    cmp eax,[ebx+rival_frame]
    jne .Ltest_moving
    lea edx,[ebx+rival_name]
    call .Lpicture
.Ltest_moving:
    mov eax,[ebx+FRAME]
    cmp eax,[ebx+moving_frame]
    jne .Lboth_done
    lea edx,[ebx+moving_name]
    call .Lpicture
.Lboth_done:
    ret

.Lboth_flush:
    lea edx,[ebx+pair_name]
    call .Lopen_output
    lea edx,[ebx+pair_buf]
    imul edi,[ebx+pair_used],PAIR_SIZE
    call .Lwrite_all
    call .Lclose_output
    lea edx,[ebx+detail_name]
    call .Lopen_output
    lea edx,[ebx+detail_buf]
    imul edi,[ebx+hits_written],DETAIL_SIZE
    call .Lwrite_all
    jmp .Lclose_output
.balign 4
first_detail: .long 0
ai_kept: .long 0
pair_used: .long 0
rival_frame: .long -1
moving_frame: .long -1
rival_name: .asciz "C:\\RIVAL.VGA"
moving_name: .asciz "C:\\MOVING.VGA"
pair_name: .asciz "C:\\RIVALS.OUT"
detail_name: .asciz "C:\\DETAIL.OUT"
.balign 4
scratch_pair: .space PAIR_SIZE
pair_buf: .space PAIR_SIZE*PAIR_MAX
detail_buf: .space DETAIL_SIZE*HIT_CAPACITY
