.intel_syntax noprefix
.text
.code32
.global start_menu_probe
start_menu_probe:
    pushad
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    lea eax, [ebp + path_input]
    push eax
    lea eax, [ebp + path_output]
    push eax
    push ebp
    call exercise_menu
    add esp, 12
    popad
    ret
.global call_game_frame
call_game_frame:
    pushad
    call game_frame
    popad
    ret
path_input: .asciz "C:\\NAV.IN"
path_output: .asciz "C:\\NAV.OUT"
.section .note.GNU-stack,"",@progbits
