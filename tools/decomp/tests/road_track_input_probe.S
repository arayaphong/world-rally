.intel_syntax noprefix
.code32
.text
.global observe_track_config, observe_track_files, observe_track_error, force_track_joystick
.extern track_config_next, track_files_entry, track_apply_entry, track_apply_error

.macro image_base
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
.endm

.macro write_field address, length
    lea edx, [ebx + \address]
    mov ecx, \length
    call .Lwrite
.endm

observe_track_config:
    pushfd
    pushad
    image_base
    lea edx, [ebx + config_name]
    call .Lopen
    write_field 0x22ef9, 68
    write_field 0x219f0, 4
    write_field 0x220da, 1
    write_field 0x82683, 9
    write_field 0x82699, 12
    write_field 0x82e2e, 1
    write_field 0x82e78, 1
    write_field 0x82ec2, 1
    write_field 0x82f0c, 1
    write_field 0x52914, 6
    write_field 0x21045, 17
    write_field 0x2107b, 12
    write_field 0x21a20, 12
    write_field 0x481ce, 6
    write_field 0x28bf8, 1
    write_field 0x531b5, 4
    write_field 0x24004, 4
    write_field 0x14204, 4
    call .Lclose
.ifdef TRACK_CONFIG_ONLY
    jmp .Lsuccess
.endif
    popad
    popfd
    jmp track_config_next

force_track_joystick:
    jc track_apply_error
    pushfd
    push ebx
    image_base
    mov dword ptr [ebx + 0x219f0], 1
    pop ebx
    popfd
    jmp track_apply_entry

observe_track_files:
    call track_files_entry
    image_base
    lea edx, [ebx + files_name]
    call .Lopen
    write_field 0x593da, 4
    write_field 0x68452, 16
    write_field 0x68472, 16
    write_field 0x68462, 16
    write_field 0x68482, 16
    write_field 0x684fe, 0x20d0
    write_field 0x4a31e, 0x1200
    write_field 0x4b51e, 0x07d0
    write_field 0x6a5ce, 0x3800
    call .Lclose
.Lsuccess:
    mov ax, 0x4c00
    int 0x21
    hlt

observe_track_error:
    image_base
    sub eax, ebx
    sub eax, 0x68200
    mov ah, 0x4c
    int 0x21
    hlt

.Lopen:
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfail
    mov [ebx + handle], ax
    ret
.Lwrite:
    push ebx
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x4000
    int 0x21
    pop ebx
    jc .Lfail
    cmp ax, cx
    jne .Lfail
    ret
.Lclose:
    movzx ebx, word ptr [ebx + handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lfail
    ret
.Lfail:
    mov ax, 0x4cff
    int 0x21
    hlt

.balign 4
handle: .word 0
config_name: .asciz "C:\\CONFIG.OUT"
files_name: .asciz "C:\\TRACK.OUT"

.section .note.GNU-stack,"",@progbits
