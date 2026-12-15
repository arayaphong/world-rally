/* Called while the original contact observer owns the saved registers. */
.text
.Lsame_frame:
    pushad
    cmp dword ptr [ebx+same_frame],-1
    jne .Lsame_done
    mov edx,[ebx+first_detail]
.Lsame_outer:
    lea ecx,[edx+1]
    cmp ecx,[ebx+hits_written]
    jae .Lsame_done
    imul esi,edx,DETAIL_SIZE
    lea esi,[ebx+detail_buf+esi]
.Lsame_inner:
    imul edi,ecx,DETAIL_SIZE
    lea edi,[ebx+detail_buf+edi]
    mov eax,[esi]
    cmp eax,[edi]
    jne .Lsame_next
    mov eax,[esi+4]
    cmp eax,[edi+4]
    je .Lsame_next
    mov eax,[ebx+FRAME]
    mov [ebx+same_frame],eax
    jmp .Lsame_done
.Lsame_next:
    inc ecx
    cmp ecx,[ebx+hits_written]
    jb .Lsame_inner
    inc edx
    jmp .Lsame_outer
.Lsame_done:
    popad
    ret

.Lsame_present:
    mov eax,[ebx+FRAME]
    cmp eax,[ebx+same_frame]
    jne .Lsame_skip
    lea edx,[ebx+same_name]
    jmp .Lpicture
.Lsame_skip:
    ret
.balign 4
same_frame: .long -1
same_name: .asciz "C:\\DOUBLE.VGA"
