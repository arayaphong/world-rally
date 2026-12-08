.intel_syntax noprefix
.code32
.text
.global hiscore_load_abi, hiscore_compose_abi, hiscore_index_abi, hiscore_update_abi, hiscore_background_abi
.global hiscore_text_abi, hiscore_number_abi, hiscore_present_abi
.global hiscore_directory, hiscore_writable, hiscore_open_score, hiscore_file_size

.macro scene_entry symbol, routine, returns_carry=0
\symbol:
    pushad
    cld
    call 1f
1:
    pop eax
    sub eax, offset 1b
    push eax
    call \routine
    add esp, 4
.if \returns_carry
    /* The scene loop consumes the old update routine's carry result. */
    shr eax, 1
.endif
    popad
    ret
.endm

scene_entry hiscore_load_abi, hiscore_load_scores
scene_entry hiscore_compose_abi, hiscore_compose
scene_entry hiscore_index_abi, hiscore_index_rows
scene_entry hiscore_update_abi, hiscore_update, 1
scene_entry hiscore_background_abi, hiscore_background
scene_entry hiscore_present_abi, hiscore_present

hiscore_directory:
    pushad
    mov edx, [esp + 36]
    call hiscore_le_directory
    popad
    ret

hiscore_writable:
    pushad
    mov edx, [esp + 36]
    call hiscore_le_writable
    setnc al
    movzx eax, al
    mov [esp + 28], eax
    popad
    ret

hiscore_open_score:
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
    mov edx, [esp + 36]
    call hiscore_le_open
    mov eax, [ebx + 0x4e8]
    mov [esp + 28], eax
    popad
    ret

hiscore_file_size:
    jmp hiscore_le_size

.macro drawing_entry symbol, routine, number=0
\symbol:
    pushfd
    pushad
    cld
    push edi
.if \number
    push ebx
.endif
    push eax
    call 1f
1:
    pop ecx
    sub ecx, offset 1b
    push ecx
    call \routine
    add esp, 12 + 4 * \number
    popad
    popfd
    ret
.endm

drawing_entry hiscore_text_abi, hiscore_draw_text
drawing_entry hiscore_number_abi, hiscore_draw_number, 1

.section .note.GNU-stack,"",@progbits
