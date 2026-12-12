.intel_syntax noprefix
.code32
.text
.global intro2_lifecycle_test, intro2_test_frame, intro2_test_prepare, intro2_write_lifecycle_trace
.global intro2_stub_cup, intro2_stub_driver, intro2_stub_prepare_driver
.global intro2_stub_background, intro2_stub_drivers, intro2_stub_cups, intro2_stub_prepare_cup

.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg, offset 1b
.endm

intro2_lifecycle_test:
    push ds
    pop es
    cld
    image_base ebp
    lea eax,[ebp+screen]
    push eax
    lea eax,[ebp+signals]
    push eax
    push ebp
    call intro2_check_lifecycle
    mov ah,0x4c
    int 0x21

intro2_test_frame:
    pushad
    mov eax,[esp+36]
    call intro2_test_frame_entry
    popad
    ret

intro2_test_prepare:
    pushad
    call intro2_test_prepare_entry
    popad
    ret

intro2_stub_cup:
    push edx
    image_base edx
    inc byte ptr [edx+signals]
    cmp byte ptr [edx+signals+3],1
    cmc
    pop edx
    ret

intro2_stub_driver:
    push edx
    image_base edx
    inc byte ptr [edx+signals+1]
    mov eax,6
    cmp byte ptr [edx+signals+3],1
    cmc
    pop edx
    ret

intro2_stub_prepare_driver:
    push edx
    image_base edx
    inc byte ptr [edx+signals+2]
    pop edx

.macro record_call entry, id
\entry:
    pushad
    image_base edx
    movzx eax,byte ptr [edx+signals+4]
    cmp eax,5
    jae 2f
    mov byte ptr [edx+signals+eax+5],\id
    inc byte ptr [edx+signals+4]
2:  popad
    ret
.endm
record_call record_driver_prepare,3
record_call intro2_stub_background,1
record_call intro2_stub_drivers,2
record_call intro2_stub_cups,4
record_call intro2_stub_prepare_cup,5

intro2_write_lifecycle_trace:
    push ebx
    image_base edx
    lea edx,[edx+filename]
    xor ecx,ecx
    mov ax,0x3c00
    int 0x21
    jc write_failed
    movzx ebx,ax
    mov edx,[esp+8]
    mov ecx,[esp+12]
    mov ax,0x4000
    int 0x21
    jc write_failed
    cmp ax,cx
    jne write_failed
    mov ax,0x3e00
    int 0x21
    jc write_failed
    pop ebx
    xor eax,eax
    ret
write_failed:
    pop ebx
    mov eax,60
    ret

filename: .asciz "STAGE.OUT"
signals: .space 10
screen: .space 64221
.section .note.GNU-stack,"",@progbits
