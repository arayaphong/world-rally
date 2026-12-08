/* Capture the composed sheet and named VGA frames inside DOSBox. */
.intel_syntax noprefix
.code32
.text
.global observe_pages, observe_update, observe_vga
.extern original_compose, original_update, original_vga
.extern text_entry, number_entry

.equ vga_base, 0xa0000
.equ vga_frame_size, 320 * 200
.equ shared_size, 219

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
    call observe_glyphs
    popad
    popfd
    ret

/* Use the original register entry points on a nonzero, private background. */
observe_glyphs:
    cld
    push dword ptr [ebp + 0x146a5]
    push dword ptr [ebp + 0x146a9]
    push dword ptr [ebp + 0x146ad]
    lea edi, [ebp + glyph_canvas]
    mov eax, 0x7d7d7d7d
    mov ecx, 16000
    rep stosd

    lea eax, [ebp + 0x14944]
    mov [ebp + 0x146a5], eax
    mov dword ptr [ebp + 0x146a9], 8
    mov dword ptr [ebp + 0x146ad], 99
    lea edi, [ebp + glyph_canvas + 4 * 320 + 4]
    mov ecx, 99
    mov edx, 10
    call glyph_grid

    lea esi, [ebp + number_cases]
    lea edi, [ebp + glyph_canvas + 4 * 320 + 172]
    mov ecx, (numbers_end - number_cases) / 8
.number:
    mov eax, [esi]
    mov ebx, [esi + 4]
    pushad
    call number_entry
    popad
    add edi, 10 * 320
    add esi, 8
    loop .number

    lea eax, [ebp + 0x177d8]
    mov [ebp + 0x146a5], eax
    mov dword ptr [ebp + 0x146a9], 16
    mov dword ptr [ebp + 0x146ad], 43
    lea edi, [ebp + glyph_canvas + 102 * 320 + 4]
    mov ecx, 43
    mov edx, 18
    call glyph_grid

    lea eax, [ebp + 0x16f34]
    mov [ebp + 0x146a5], eax
    mov dword ptr [ebp + 0x146a9], 8
    mov dword ptr [ebp + 0x146ad], 11
    lea edi, [ebp + glyph_canvas + 158 * 320 + 4]
    mov ecx, 11
    mov edx, 18
    call glyph_grid

    lea edx, [ebp + glyph_path]
    lea esi, [ebp + glyph_canvas]
    mov ecx, 64000
    call write_file
    pop dword ptr [ebp + 0x146ad]
    pop dword ptr [ebp + 0x146a9]
    pop dword ptr [ebp + 0x146a5]
    ret

/* Sixteen columns. Plot each table entry by the byte that selects it. */
glyph_grid:
    lea esi, [ebp + 0x147b1]
    mov ebx, 16
.glyph:
    mov al, [esi]
    mov [ebp + glyph_string], al
    lea eax, [ebp + glyph_string]
    call text_entry
    inc esi
    mov eax, [ebp + 0x146a9]
    add eax, 2
    add edi, eax
    dec ebx
    jne .next_glyph
    shl eax, 4
    sub edi, eax
    imul eax, edx, 320
    add edi, eax
    mov ebx, 16
.next_glyph:
    loop .glyph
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
    ja .unobserved
    add al, '0'
    jmp .sample
.late_frame:
    mov al, '5'
.sample:
    push eax
    cld
    mov esi, vga_base + vga_frame_size
    sub esi, [ebp + 0x49d]
    lea edi, [ebp + shared_before]
    mov ecx, shared_size
    rep movsb
    call original_vga
    pop eax
    push eax
    call compare_presentation
    pop eax
    call capture_vga
    popad
    popfd
    ret
.unobserved:
    popad
    popfd
    jmp original_vga

compare_presentation:
    lea edx, [ebp + copy_name]
    mov [edx + 7], al
    mov eax, [ebp + frame]
    mov [ebp + copy_frame], eax
    mov edi, vga_base
    sub edi, [ebp + 0x49d]
    mov [ebp + copy_address], edi
    mov esi, [ebp + 0x984]
    mov ecx, vga_frame_size / 4
    repe cmpsd
    sete byte ptr [ebp + copy_equal]
    mov edi, vga_base + vga_frame_size
    sub edi, [ebp + 0x49d]
    lea esi, [ebp + shared_before]
    mov ecx, shared_size
    repe cmpsb
    sete byte ptr [ebp + shared_equal]
    lea esi, [ebp + copy_frame]
    mov ecx, copy_record_end - copy_frame
    jmp write_file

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
copy_name: .asciz "C:\\COPY0.OUT"
copy_frame: .long 0
copy_address: .long 0
copy_equal: .byte 0
shared_equal: .byte 0
copy_record_end:
shared_before: .space shared_size
sample_rows: .long 0, 200, 400, 600, 4
frame: .long 0
escape_seen: .long 0
first_scroll: .long 0
palette: .space 768
glyph_path: .asciz "C:\\GLYPHS.OUT"
glyph_string: .byte 0, 0
number_cases:
    .long 0, 2, 9, 2, 10, 2, 99, 2, 100, 2
    .long -1, 2, -99, 2, 2147483647, 10, -2147483648, 10
numbers_end:
glyph_canvas: .space 64000

.section .note.GNU-stack,"",@progbits
