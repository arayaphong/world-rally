.intel_syntax noprefix
.code32
.text
.global music_probe_update
.global music_probe_start, music_probe_fade, music_probe_stop
.extern original_update, original_start, original_fade, original_stop

/* Set the Escape latch at a fixed scene frame so both audio fades begin at
   the same guest time. The regular HISCORE suite exercises the real IRQ1. */
music_probe_update:
    pushfd
    push eax
    call 1f
1:
    pop eax
    sub eax, offset 1b
    inc dword ptr [eax + scene_frame]
    cmp dword ptr [eax + scene_frame], 175
    jne .update
    mov byte ptr [eax + 0x903], 0x80
.update:
    pop eax
    popfd
    jmp original_update

scene_frame: .long 0

/* Timestamp the guest boundaries in native AVI. The marker is confined to
   eight pixels in the lower-right corner and emitted while the scene is black. */
.macro mark_music red, green, blue
    pushfd
    pushad
    call 1f
1:
    pop ebx
    sub ebx, offset 1b
    mov edi, 0xa0000 + 320 * 200 - 8
    sub edi, [ebx + 0x49d]
    mov dword ptr [edi], -1
    mov dword ptr [edi + 4], -1
    mov dx, 0x3c8
    mov al, 255
    out dx, al
    inc dx
    mov al, \red
    out dx, al
    mov al, \green
    out dx, al
    mov al, \blue
    out dx, al
    popad
    popfd
.endm

.macro play_call routine
.ifdef C_DISPATCH
    push dword ptr [esp + 4]
.endif
    call \routine
.ifdef C_DISPATCH
    lea esp, [esp + 4]
.endif
.endm

music_probe_start:
    play_call original_start
    mark_music 63, 0, 63
    ret

music_probe_fade:
    mark_music 0, 63, 63
    jmp original_fade

music_probe_stop:
    play_call original_stop
    mark_music 63, 63, 0
    ret

.section .note.GNU-stack,"",@progbits
