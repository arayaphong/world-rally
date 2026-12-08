/* Capture the composed sheet and named VGA frames inside DOSBox. */
.intel_syntax noprefix
.code32
.text
.global observe_pages, observe_update, observe_vga
.extern original_compose, original_update, original_vga

.macro image_base
    call 1f
1:
    pop ebp
    sub ebp, offset 1b
.endm

observe_pages:
    call original_compose
    pushfd
    pushad
    image_base
    lea edx, [ebp + score_path]
    mov esi, [ebp + 0x449bf]
    mov ecx, 512
    call write_file
    lea edx, [ebp + pages_path]
    mov esi, [ebp + 0x2455a]
    mov ecx, 64000
    mov edi, 4
    call write_blocks
    popad
    popfd
    ret

observe_update:
    pushfd
    pushad
    image_base
    mov eax, [ebp + frame]
.ifdef FORCE_PAGES
    /* Sample all four pages and the first four rows of a page transition. */
    sub eax, 39
    cmp eax, 4
    ja .hold_first
    mov ecx, eax
    mov edx, [ebp + sample_rows + ecx * 4]
    jmp .pin_page
.hold_first:
    xor edx, edx
.pin_page:
    mov [ebp + 0x448e6], edx
    mov dword ptr [ebp + 0x459d3], 0x100000
.endif
    cmp byte ptr [ebp + 0x903], 0
    je .no_escape
    cmp dword ptr [ebp + escape_seen], 0
    jne .no_escape
    mov eax, [ebp + frame]
    mov [ebp + escape_seen], eax
    lea edx, [ebp + escape_path]
    lea esi, [ebp + escape_seen]
    mov ecx, 4
    call write_file
    mov al, '6'
    call capture_vga
.no_escape:
    popad
    popfd
.ifdef FORCE_PAGES
    jmp original_update
.else
    call original_update
    pushfd
    pushad
    image_base
    mov eax, [ebp + 0x448e6]
    cmp eax, 200
    jne .scroll_done
    cmp dword ptr [ebp + first_scroll], 0
    jne .scroll_done
    mov eax, [ebp + frame]
    mov [ebp + first_scroll], eax
    lea edx, [ebp + scroll_path]
    lea esi, [ebp + first_scroll]
    mov ecx, 4
    call write_file
.scroll_done:
    popad
    popfd
    ret
.endif

observe_vga:
    call original_vga
    pushfd
    pushad
    image_base
    inc dword ptr [ebp + frame]
    mov eax, [ebp + frame]
    cmp eax, 350
    je .late_frame
    sub eax, 40
.ifdef FORCE_PAGES
    cmp eax, 4
.else
    cmp eax, 0
.endif
    ja .done
    add al, '0'
    call capture_vga
    jmp .done
.late_frame:
    mov al, '5'
    call capture_vga
.done:
    popad
    popfd
    ret

capture_vga:
    lea edi, [ebp + capture_name]
    mov [edi + 7], al
    lea edi, [ebp + palette]
    mov dx, 0x3c7
    xor eax, eax
    out dx, al
    add dx, 2
    mov ecx, 768
    rep insb
    lea edx, [ebp + capture_name]
    lea esi, [ebp + palette]
    mov ecx, 768
    call open_file
    jc .capture_done
    call write_block
    mov esi, 0xa0000
    sub esi, [ebp + 0x49d]
    mov ecx, 64000
    call write_block
    call close_file
.capture_done:
    ret

write_file:
    mov edi, 1
write_blocks:
    call open_file
    jc .file_done
.next:
    call write_block
    add esi, ecx
    dec edi
    jne .next
    call close_file
.file_done:
    ret

open_file:
    push ecx
    xor ecx, ecx
    mov eax, 0x3c00
    int 0x21
    mov ebx, eax
    pop ecx
    ret

write_block:
    mov edx, esi
    mov eax, 0x4000
    int 0x21
    ret

close_file:
    mov eax, 0x3e00
    int 0x21
    ret

score_path: .asciz "C:\\SCORE.IN"
pages_path: .asciz "C:\\PAGES.OUT"
escape_path: .asciz "C:\\ESCAPE.OUT"
scroll_path: .asciz "C:\\SCROLL.OUT"
capture_name: .asciz "C:\\PAGE0.VGA"
sample_rows: .long 0, 200, 400, 600, 4
frame: .long 0
escape_seen: .long 0
first_scroll: .long 0
palette: .space 768

.section .note.GNU-stack,"",@progbits
