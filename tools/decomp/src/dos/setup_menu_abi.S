.intel_syntax noprefix
.code32
.text

/* PMODE/W gives the child one flat DS/ES. The code's position within that
 * segment is loader-dependent, so get the LE object's address from EIP. */
.macro base
    call 1f
1:
    pop eax
    sub eax, offset 1b
.endm

.macro entry name, implementation, extra, return_instruction=ret
.global \name
\name:
    pushad
    cld
    .ifnb \extra
    push \extra
    .endif
    base
    push eax
    call \implementation
    .ifnb \extra
    add esp, 8
    .else
    add esp, 4
    .endif
    popad
    \return_instruction
.endm

entry setup_irq_abi, setup_read_keyboard,, iretd
entry setup_draw_abi, setup_draw_menu, esi
entry setup_keys_abi, setup_menu_keys, esi
entry setup_cursor_abi, setup_draw_cursor
entry setup_bg_abi, setup_draw_background
entry setup_present_abi, setup_present_frame
entry setup_choose_option_abi, setup_choose_option, esi
entry setup_refresh_graphics_abi, setup_refresh_graphics
entry setup_save_menu_abi, setup_save_menu

/* The cursor's first absolute operands cannot move. Enter after its
 * original PUSHAD and undo that frame before calling the C wrapper. */
.global setup_cursor_resume_abi
setup_cursor_resume_abi:
    popad
    jmp setup_cursor_abi

/* Both text entry points take a string in EAX and destination in EDI.
 * The cursor text uses its texture pitch rather than the screen pitch. */
.macro text_entry name, cursor=0
.global \name
\name:
    pushad
    cld
    mov edx, eax
    base
    .if \cursor
    push dword ptr [eax + 0x4312]
    .else
    push 320
    .endif
    push edi
    push edx
    push eax
    call setup_text_line
    add esp, 16
    popad
    ret
.endm

text_entry setup_screen_text_abi
text_entry setup_cursor_text_abi, 1

/* The COD raster snippets use string copies and skips. */
.global setup_draw_glyph
setup_draw_glyph:
    pushad
    mov ebx, [esp + 36]
    mov esi, [esp + 40]
    mov edi, [esp + 44]
    mov edx, [esp + 48]
    call ebx
    popad
    ret

/* The existing option actions accept ESI as the active menu/row. Preserve
 * the register convention and the original EAX used at each call site. */
.global setup_menu_action
setup_menu_action:
    pushad
    mov ecx, [esp + 36]
    mov esi, [esp + 40]
    mov eax, [esp + 44]
    call [ecx + 12]
    popad
    ret

.global setup_open_submenu
setup_open_submenu:
    push esi
    mov esi, [esp + 8]
    call setup_legacy_submenu
    pop esi
    ret

.section .note.GNU-stack,"",@progbits
