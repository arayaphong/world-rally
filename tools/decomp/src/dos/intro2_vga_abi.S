.intel_syntax noprefix
.code32
.text

.macro image_base
    call 1f
1:  pop eax
    sub eax, offset 1b
.endm

.macro image_call name, callee
.global \name
\name:
    pushad
    image_base
    push eax
    call \callee
    add esp,4
    popad
    ret
.endm
image_call intro2_quantize_abi, intro2_quantize_palette
image_call intro2_fade_reset_abi, intro2_reset_fade
image_call intro2_fade_step_abi, intro2_step_fade

.global intro2_frame_copy_abi
intro2_frame_copy_abi:
    pushfd
    pushad
    push esi
    push edi
    call intro2_copy_frame
    add esp,8
    popad
    popfd
    mov ecx,0
    ret

.global intro2_frame_clear_abi
intro2_frame_clear_abi:
    pushad
    push edi
    call intro2_clear_frame
    add esp,4
    popad
    sub eax,eax
    mov ecx,0
    ret

.macro palette name, shift
.global \name
\name:
    pushad
    push \shift
    push esi
    push ecx
    movzx eax,al
    push eax
    call intro2_upload_dac
    add esp,16
    mov byte ptr [esp+28],al
    popad
    test ecx,ecx
    jz 1f
    lea esi,[esi+ecx*2-3]
    lea esi,[esi+ecx]
    add esi,3
    mov ecx,0
1:  ret
.endm
palette intro2_rgb8_dac_abi, 2
palette intro2_rgb6_dac_abi, 0

.global intro2_background_abi
intro2_background_abi:
    pushad
    image_base
    push eax
    call intro2_copy_background
    add esp,4
    /* The game's animation step consumes its original PUSHAD frame. */
    jmp intro2_advance_background

.section .note.GNU-stack,"",@progbits
