.intel_syntax noprefix
.code32
.text
.global probe_selection, observe_selection_effect

.macro dump at, size
    lea edx, [ebp+\at]
    mov ecx, \size
    call emit
.endm

probe_selection:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    mov ax, 0x3c00
    xor ecx, ecx
    lea edx, [ebp+filename]
    int 0x21
    jc fail
    mov [ebp+handle], ax
    lea esi, [ebp+stimuli]
next_case:
    lodsd
    cmp eax, -1
    je done
    push eax
    lea edi, [ebp+observation]
    xor eax, eax
    mov ecx, 6
    rep stosd
seed:
    lodsd
    cmp eax, -1
    je observe
    mov edx, eax
    and edx, 0x7fffffff
    mov ecx, eax
    lodsd
    test ecx, ecx
    js seed_byte
    mov [ebp+edx], eax
    jmp seed
seed_byte:
    mov [ebp+edx], al
    jmp seed
observe:
    pop eax
    mov edi, [ebp+operations+eax*4]
    add edi, ebp
    call edi
    mov [ebp+observation], eax
    dump observation, 24
    dump 0x2d716, 12
    dump 0x2d81b, 12
    dump 0x2d8c8, 4
    dump 0x2db45, 16
    dump 0x2dd12, 10
    dump 0x2c3f9, 8
    dump 0x2c4e6, 12
    dump 0x25eba, 4
    dump 0x2b414, 4
    dump 0x2b420, 4
    dump 0x2ec60, 219
    dump 0x2e1e3, 58
    dump 0x235ae, 4
    jmp next_case

move_cup:
    call cup_move
    xor eax, eax
    ret
confirm_cup:
    jmp cup_accept
move_driver:
    call driver_move
    xor eax, eax
    ret
confirm_driver:
    jmp driver_accept
commit_cup:
    call 1f
    setc al
    movzx eax, al
    ret
1:  pushad
    jmp cup_write
commit_driver:
    call driver_write
    setc dl
    movzx edx, dl
    shl edx, 31
    or eax, edx
    ret
track_shortcut:
    mov al, [ebp+0x1481c]
    call shortcut_input
    xor eax, eax
    ret

observe_selection_effect:
    pushad
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    inc dword ptr [ebp+observation+4]
    movzx eax, byte ptr [esp+28]
    mov [ebp+observation+8], eax
    movzx eax, word ptr [esp+16]
    mov [ebp+observation+12], eax
    movzx eax, word ptr [esp+24]
    mov [ebp+observation+16], eax
    mov eax, [esp+20]
    mov [ebp+observation+20], eax
    popad
    ret

emit:
    pushad
    movzx ebx, word ptr [ebp+handle]
    mov ax, 0x4000
    int 0x21
    jc fail
    cmp ax, cx
    jne fail
    popad
    ret
done:
    mov ax, 0x3e00
    movzx ebx, word ptr [ebp+handle]
    int 0x21
    jc fail
    mov ax, 0x4c00
    int 0x21
fail:
    mov ax, 0x4c5b
    int 0x21

operations: .long move_cup, confirm_cup, move_driver, confirm_driver, commit_cup, commit_driver
            .long track_shortcut
observation: .space 24
filename: .asciz "SELECT.OUT"
handle: .word 0
stimuli: .incbin "selection-input.bin"
.section .note.GNU-stack,"",@progbits
