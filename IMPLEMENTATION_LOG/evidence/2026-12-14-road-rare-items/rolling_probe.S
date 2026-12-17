.intel_syntax noprefix
.code32
.text
.global observe_rolling_dispatch, observe_rolling_frame
.extern original_rolling_dispatch, original_rolling_contact

.equ FRAME, 0x646c0
.equ SELECTOR, 0x5934a
.equ CARS, 0x4f5e4
.equ CAR_SIZE, 0x148
.equ REQUEST, 0x10000
.equ FRAME_CAP, 1800
.equ FRAME_ROW, 72
.equ CALL_CAP, 256
.equ CALL_ROW, 16

.macro base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

observe_rolling_dispatch:
    pushfd
    pushad
    base
    cld
    test dword ptr [esi + 0xcc], REQUEST
    jz .Ldispatch_return
    mov ecx, [ebx + call_count]
    cmp ecx, CALL_CAP
    jae .Ldispatch_return
    imul edi, ecx, CALL_ROW
    lea edi, [ebx + call_rows + edi]
    mov eax, [ebx + FRAME]
    stosd
    mov eax, esi
    sub eax, ebx
    sub eax, CARS
    xor edx, edx
    mov ecx, CAR_SIZE
    div ecx
    stosd
    mov eax, [esi + 0x114]
    stosd
    mov eax, [esi + 0xcc]
    stosd
    inc dword ptr [ebx + call_count]
.Ldispatch_return:
    popad
    popfd
    jmp original_rolling_dispatch

observe_rolling_frame:
    call original_rolling_contact
    pushfd
    pushad
    base
    cld
    mov ecx, [ebx + frame_count]
    cmp ecx, FRAME_CAP
    jae .Lframe_return
    imul edi, ecx, FRAME_ROW
    lea edi, [ebx + frame_rows + edi]
    mov eax, [ebx + FRAME]
    stosd
    mov eax, [ebx + SELECTOR]
    stosd
    lea esi, [ebx + CARS]
    mov ecx, 8
.Lcars:
    mov eax, [esi + 0x114]
    stosd
    mov eax, [esi + 0x24]
    stosd
    add esi, CAR_SIZE
    loop .Lcars
    inc dword ptr [ebx + frame_count]
    cmp dword ptr [ebx + frame_count], FRAME_CAP
    jne .Lframe_return
    lea edx, [ebx + frames_name]
    call .Lopen
    lea edx, [ebx + frame_rows]
    mov edi, FRAME_CAP * FRAME_ROW
    call .Lwrite
    call .Lclose
    lea edx, [ebx + calls_name]
    call .Lopen
    lea edx, [ebx + call_rows]
    imul edi, [ebx + call_count], CALL_ROW
    call .Lwrite
    call .Lclose
    lea edx, [ebx + done_name]
    call .Lopen
    call .Lclose
.ifdef DEMO_STOP
    mov ax, 0x4c00
    int 0x21
    hlt
.endif
.Lframe_return:
    popad
    popfd
    ret

.Lopen:
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    movzx eax, ax
    mov [ebx + handle], eax
    ret
.Lwrite:
    test edi, edi
    jz .Lwrite_return
    mov ecx, edi
    cmp ecx, 32768
    jbe .Lwrite_chunk
    mov ecx, 32768
.Lwrite_chunk:
    push ebx
    push edx
    push ecx
    mov ebx, [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ecx
    pop edx
    pop ebx
    jc .Lerror
    cmp ax, cx
    jne .Lerror
    sub edi, ecx
    add edx, ecx
    jmp .Lwrite
.Lwrite_return:
    ret
.Lclose:
    push ebx
    mov ebx, [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    ret
.Lerror:
    mov ax, 0x4cfd
    int 0x21
    hlt

.balign 4
frame_count: .long 0
call_count: .long 0
handle: .long 0
frames_name: .asciz "C:\\DEMOCARS.OUT"
calls_name: .asciz "C:\\DEMOCALL.OUT"
done_name: .asciz "C:\\DEMODONE.OK"
.balign 4
frame_rows: .space FRAME_CAP * FRAME_ROW
call_rows: .space CALL_CAP * CALL_ROW
.section .note.GNU-stack,"",@progbits
