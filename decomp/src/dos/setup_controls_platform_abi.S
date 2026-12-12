.intel_syntax noprefix
.code32
.text

.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg, offset 1b
.endm

.global setup_sample_gameport
setup_sample_gameport:
    push ebx
    mov eax,[esp+8]
    call setup_legacy_sample_gameport
    mov ebx,[esp+12]
    mov [ebx],cx
    mov [ebx+2],dx
    pop ebx
    ret

.global setup_gameport_thresholds_abi
setup_gameport_thresholds_abi:
    pushad
    image_base eax
    push eax
    call setup_gameport_thresholds
    add esp,4
    jmp setup_legacy_calibration_finish

.global setup_redraw_controls
setup_redraw_controls:
    pushad
    jmp setup_legacy_controls_redraw

.global setup_encode_controls_abi
setup_encode_controls_abi:
    pushad
    image_base eax
    push eax
    call setup_encode_control_map
    add esp,4
    popad
    jmp setup_legacy_encode_return

.section .note.GNU-stack,"",@progbits
