/* One entry before the first qualifying hit, then all 256 slots until the window ends. */
.text
.equ LIFE_WIDTH, 8 + 256*32
.equ LIFE_LIMIT, 480
.Llife_hit:
    pushad
    cmp dword ptr [ebx+life_first],-1
    jne .Llife_return
    cmp byte ptr [esi+10],255
    jne .Llife_return
    lea eax,[ebx+CARS]
    cmp ebp,eax
    setne al
    xor al,byte ptr [ebx+approach]
    test al,1
    jne .Llife_return
    mov eax,[ebx+FRAME]
    mov [ebx+life_first],eax
    mov eax,esi
    sub eax,ebx
    sub eax,OBJECTS
    shr eax,5
    mov [ebx+life_slot],eax
    mov eax,[ebx+hits_written]
    mov [ebx+life_index],eax
    lea edi,[ebx+life_car]
    mov esi,ebp
    mov ecx,CAR_SIZE/4
    rep movsd
.Llife_return:
    popad
    ret
.Llife_record:
    pushad
    cld
    mov eax,[ebx+life_count]
    cmp eax,LIFE_LIMIT
    jae .Llife_done
    cmp dword ptr [ebx+life_first],-1
    jne .Llife_ongoing
    xor eax,eax
    jmp .Llife_copy
.Llife_ongoing:
    inc dword ptr [ebx+life_count]
.Llife_copy:
    imul edi,eax,LIFE_WIDTH
    lea edi,[ebx+life_rows+edi]
    emit FRAME
    emit DELTA
    lea esi,[ebx+OBJECTS]
    mov ecx,2048
    rep movsd
.Llife_done:
    popad
    ret
.Llife_present:
    cmp dword ptr [ebx+life_first],-1
    je .Llife_no_image
    mov eax,[ebx+FRAME]
    sub eax,[ebx+life_first]
    lea edx,[ebx+life_contact]
    test eax,eax
    jz .Llife_pic
    lea edx,[ebx+life_air]
    cmp eax,3
    je .Llife_pic
    lea edx,[ebx+life_later]
    cmp eax,9
    jne .Llife_no_image
.Llife_pic:
    jmp .Lpicture
.Llife_no_image:
    ret
.Llife_flush:
    lea edx,[ebx+life_name]
    call .Lopen_output
    lea edx,[ebx+life_first]
    imul edi,[ebx+life_count],LIFE_WIDTH
    add edi,16+CAR_SIZE
    call .Lwrite_all
    jmp .Lclose_output
life_contact: .asciz "C:\\CONTACT.VGA"
life_air: .asciz "C:\\AIR.VGA"
life_later: .asciz "C:\\LATER.VGA"
life_name: .asciz "C:\\LIFE.OUT"
.balign 4
life_first: .long -1
life_slot: .long -1
life_index: .long -1
life_count: .long 1
life_car: .space CAR_SIZE
life_rows: .space LIFE_WIDTH*LIFE_LIMIT
