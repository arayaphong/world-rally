.intel_syntax noprefix
.code32
.text

.macro image_base
    call 1f
1:  pop eax
    sub eax, offset 1b
.endm

.macro locale_action name, keyboard
.global \name
\name:
    pushad
    cld
    image_base
    push \keyboard
    push esi
    push eax
    call setup_accept_locale
    add esp, 12
    cmp eax, 1
    popad
    jb setup_locale_abort
    ret
.endm

locale_action setup_accept_language_abi, 0
locale_action setup_accept_keyboard_abi, 1

.global setup_refresh_locale_abi
setup_refresh_locale_abi:
    pushad
    cld
    image_base
    push eax
    call setup_refresh_locale
    add esp, 4
    popad
    ret

.section .note.GNU-stack,"",@progbits
