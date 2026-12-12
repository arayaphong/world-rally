.intel_syntax noprefix
.code32
.text

.macro selection_entry name, handler, result=0
.global \name
\name:
    pushad
    call 1f
1:  pop eax
    sub eax, offset 1b
    push eax
    call \handler
    add esp, 4
    .if \result
    mov [esp+28], eax
    .endif
    popad
    ret
.endm

selection_entry intro2_cup_move_abi, intro2_move_cup
selection_entry intro2_cup_accept_abi, intro2_confirm_cup, 1
selection_entry intro2_driver_move_abi, intro2_move_driver
selection_entry intro2_driver_accept_abi, intro2_confirm_driver, 1

.global intro2_cup_commit_abi
intro2_cup_commit_abi:
    call 1f
1:  pop eax
    sub eax, offset 1b
    push eax
    call intro2_commit_cup
    add esp, 4
    /* The outer cup frame saved the original registers. */
    popad
    stc
    ret

.global intro2_driver_commit_abi
intro2_driver_commit_abi:
    pushad
    call 1f
1:  pop eax
    sub eax, offset 1b
    lea edx, [eax+0x2ed20]
    mov [esp], edx
    mov dword ptr [esp+24], 8
    push eax
    call intro2_commit_driver
    add esp, 4
    mov [esp+28], eax
    popad
    stc
    ret

.global intro2_selection_effect
intro2_selection_effect:
    pushad
    mov al, byte ptr [esp+40]
    mov bx, 0x154
    xor cx, cx
    mov edx, [esp+36]
    mov edx, [edx+0x4399d]
    call intro2_selection_sound
    popad
    ret

.global intro2_track_shortcut_abi
intro2_track_shortcut_abi:
    pushad
    in al, 0x60
    movzx eax, al
    push eax
    call 1f
1:  pop eax
    sub eax, offset 1b
    push eax
    call intro2_track_shortcut
    add esp, 8
    /* Share the shipped shortcut notice and its register restore. */
    jmp intro2_shortcut_notice

.section .note.GNU-stack,"",@progbits
