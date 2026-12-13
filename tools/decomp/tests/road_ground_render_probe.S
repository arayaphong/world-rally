.intel_syntax noprefix
.code32
.text
.global observe_camera, observe_rows, observe_sky, observe_road
.extern camera_entry, rows_entry, sky_entry, road_entry

.equ FRAME, 0x6473c
.equ DEST, 0x665
.equ TRACK_START, 0x684fe
.equ TRACK_POSITION, 0x684f2
.equ EDGE_TABLE, 0x54338
.equ EDGE_CURSOR, 0x54318
.equ ROW_TABLE, 0x54f38
.ifndef FRAME_TO_CAPTURE
.equ FRAME_TO_CAPTURE, 1
.endif
.equ VALUES_BYTES, 28
.equ HEADER_BYTES, 64

.macro enter
    pushfd
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro leave
    popad
    popfd
.endm

.macro emit address
    mov eax, [ebx + \address]
    stosd
.endm

.macro install address, index
    mov eax, [ebx + fixture + 4 * \index]
    mov [ebx + \address], eax
.endm

observe_camera:
    enter
    cmp dword ptr [ebx + FRAME], FRAME_TO_CAPTURE
    jne .Lcamera
    call .Lsetup
.Lcamera:
    leave
    jmp camera_entry

observe_rows:
    call rows_entry
    enter
    cmp word ptr [ebx + handle], 0xffff
    je .Lrows_done
    mov ecx, 1
    call .Lheader
    lea edx, [ebx + ROW_TABLE]
    mov ecx, 199 * 14
    call .Lwrite
    lea edx, [ebx + EDGE_TABLE]
    mov ecx, [ebx + EDGE_CURSOR]
    sub ecx, edx
    call .Lwrite
.Lrows_done:
    leave
    ret

.macro pixel_pass routine, before, after
    enter
    cmp word ptr [ebx + handle], 0xffff
    je 1f
    call .Lseed
    mov ecx, \before
    call .Lcapture_pixels
1:
    leave
    call \routine
    enter
    cmp word ptr [ebx + handle], 0xffff
    je 2f
    mov ecx, \after
    call .Lcapture_pixels
2:
.endm

observe_sky:
    pixel_pass sky_entry, 2, 3
    leave
    ret

observe_road:
    pixel_pass road_entry, 4, 5
    cmp word ptr [ebx + handle], 0xffff
    je .Lroad_done
    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    mov dx, 0x3c9
    lea edi, [ebx + palette]
    mov ecx, 768
    rep insb
    lea edx, [ebx + palette]
    mov ecx, 768
    call .Lwrite
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lerror
    mov ax, 0x4c00
    jmp .Lexit
.Lroad_done:
    leave
    ret

.Lsetup:
    lea edx, [ebx + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lerror
    lea edx, [ebx + fixture]
    push ebx
    movzx ebx, ax
    mov ecx, VALUES_BYTES
    mov ax, 0x3f00
    int 0x21
    jc .Lerror
    cmp ax, VALUES_BYTES
    jne .Lerror
    mov ax, 0x3e00
    int 0x21
    pop ebx
    jc .Lerror
    mov eax, [ebx + fixture]
    test eax, eax
    js .Lopen_capture
    imul eax, eax, 14
    lea esi, [ebx + TRACK_START + eax]
    mov [ebx + TRACK_POSITION], esi
    movsx eax, word ptr [esi + 10]
    sar eax, 3
    neg eax
    shl eax, 16
    mov [ebx + 0x30ff0], eax
    install 0x30fce, 1
    install 0x30ff8, 2
    install 0x30ff4, 3
    install 0x53534, 4
    install 0x30654, 5
    install 0x3066c, 6
    mov dword ptr [ebx + 0x30624], 0
    mov dword ptr [ebx + 0x30628], 0
    mov dword ptr [ebx + 0x30634], 0
    mov dword ptr [ebx + 0x30638], 0
.Lopen_capture:
    lea edx, [ebx + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lerror
    mov [ebx + handle], ax
    ret

.Lseed:
    mov edi, [ebx + DEST]
    cld
    mov ecx, 16000
    mov eax, 0x5aa53cc3
    rep stosd
    ret

.Lcapture_pixels:
    call .Lheader
    mov edx, [ebx + DEST]
    mov ecx, 32000
    call .Lwrite
    mov edx, [ebx + DEST]
    add edx, 32000
    mov ecx, 32000
    jmp .Lwrite

.Lheader:
    cld
    lea edi, [ebx + header]
    mov eax, ecx
    stosd
    emit FRAME
    movzx eax, byte ptr [ebx + 0x481ce]
    stosd
    emit 0x531b5
    mov eax, [ebx + TRACK_POSITION]
    sub eax, ebx
    sub eax, TRACK_START
    stosd
    emit 0x30fce
    emit 0x30ff8
    emit 0x30ff4
    emit 0x53534
    emit 0x30654
    emit 0x3065c
    emit 0x3066c
    emit 0x30674
    mov eax, [ebx + EDGE_CURSOR]
    sub eax, ebx
    sub eax, EDGE_TABLE
    stosd
    emit 0x5430c
    emit 0x54310
    lea edx, [ebx + header]
    mov ecx, HEADER_BYTES
    jmp .Lwrite

.Lwrite:
    push ebx
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lerror
    cmp ax, cx
    jne .Lerror
    ret
.Lerror:
    mov ax, 0x4c7e
.Lexit:
    int 0x21
    hlt

.balign 4
header: .space HEADER_BYTES
palette: .space 768
fixture: .space VALUES_BYTES
handle: .word 0xffff
input_name: .asciz "C:\\GROUND.IN"
output_name: .asciz "C:\\GROUND.OUT"

.section .note.GNU-stack,"",@progbits
