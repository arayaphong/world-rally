.intel_syntax noprefix
.code32
.text
.global probe_controls, probe_activate, probe_emit, probe_set_sample
.global probe_gameport, probe_thresholds, probe_encode
.global probe_menu_keys, probe_hit_calibrate

probe_controls:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp+filename]
    int 0x21
    jc failed
    mov [ebp+handle],ax
    push ebp
    call observe_controls
    add esp,4
    movzx ebx,word ptr [ebp+handle]
    mov ax,0x3e00
    int 0x21
    jc failed
    mov ax,0x4c00
    int 0x21
failed:
    mov ax,0x4c16
    int 0x21

probe_activate:
.if PROBE_CANDIDATE
    mov eax,[esp+4]
    mov edx,[esp+8]
    push 0
    push edx
    push edx
    push eax
    call probe_dispatcher
    add esp,16
.else
    push esi
    mov esi,[esp+12]
    call [esi+12]
    pop esi
.endif
    ret

probe_thresholds:
    jmp probe_real_thresholds

probe_encode:
    jmp probe_real_encode

probe_menu_keys:
    push esi
    mov esi,[esp+8]
    call probe_real_menu_keys
    pop esi
    ret

/* A hidden selection must never enter the calibration callback. */
probe_hit_calibrate:
    push eax
    call 1f
1:  pop eax
    sub eax,offset 1b
    mov dword ptr [eax+0x42fa],0x43414c
    pop eax
    ret

probe_emit:
    pushad
    mov ebp,[esp+36]
    mov edx,[esp+40]
    mov ecx,[esp+44]
    movzx ebx,word ptr [ebp+handle]
    mov ax,0x4000
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    popad
    ret

/* Keep the routine's original register boundary while replacing PIT timing. */
probe_gameport:
    call 1f
1:  pop eax
    sub eax,offset 1b
    mov ecx,[eax+sample_x]
    mov edx,[eax+sample_y]
    mov eax,[eax+sample_count]
    ret

probe_set_sample:
    mov ecx,[esp+4]
    mov eax,[esp+8]
    mov [ecx+sample_count],eax
    mov eax,[esp+12]
    mov [ecx+sample_x],eax
    mov eax,[esp+16]
    mov [ecx+sample_y],eax
    ret

sample_x: .long 0
sample_y: .long 0
sample_count: .long 0
filename: .asciz "CONTROL.OUT"
handle: .word 0
.section .note.GNU-stack,"",@progbits
