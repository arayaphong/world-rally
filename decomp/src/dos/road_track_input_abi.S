.intel_syntax noprefix
.code32
.text
.global road_track_config_read_abi, road_track_config_apply_abi, road_track_course_abi, road_track_files_abi
.extern road_track_read_config, road_track_apply_config, road_track_receive_course, road_track_load_files
.extern road_track_config_read_resume, road_track_config_apply_resume, road_track_config_error
.extern road_track_le_check_access, road_track_le_open, road_track_le_read, road_track_le_close, road_track_le_size
.global road_track_check_access, road_track_open, road_track_read, road_track_close, road_track_file_size

.macro image_base
    call 1f
1:
    pop eax
    sub eax, offset 1b
.endm

road_track_config_read_abi:
    image_base
    push edx
    push eax
    call road_track_read_config
    add esp, 8
    jmp road_track_config_read_resume

road_track_config_apply_abi:
    jc road_track_config_error
    image_base
    push eax
    call road_track_apply_config
    add esp, 4
    jmp road_track_config_apply_resume

road_track_course_abi:
    pushad
    image_base
    push eax
    call road_track_receive_course
    add esp, 4
    mov [esp + 28], eax
    popad
    ret

road_track_files_abi:
    pushad
    image_base
    push eax
    call road_track_load_files
    add esp, 4
    mov [esp + 28], eax
    popad
    jmp eax

.macro path_helper name, target
\name:
    push ebp
    push edi
    push esi
    push ebx
    mov edx, [esp + 20]
    call \target
    setnc al
    movzx eax, al
    pop ebx
    pop esi
    pop edi
    pop ebp
    ret
.endm

path_helper road_track_check_access, road_track_le_check_access
path_helper road_track_open, road_track_le_open

road_track_read:
    mov edx, [esp + 4]
    mov ecx, [esp + 8]
    call road_track_le_read
    setnc al
    movzx eax, al
    ret

road_track_close:
    jmp road_track_le_close

road_track_file_size:
    jmp road_track_le_size

.section .note.GNU-stack,"",@progbits
