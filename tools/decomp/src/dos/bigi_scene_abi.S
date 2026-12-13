.intel_syntax noprefix
.code32
.text
.macro scene_entry name, func
.global \name
\name:
    pushad
    cld
    call 1f
1:  pop eax
    sub eax, offset 1b + 0x10000
    push eax
    call \func
    add esp, 4
    popad
    ret
.endm
scene_entry bigi_scene_tick_abi, bigi_scene_tick

.section .note.GNU-stack,"",@progbits
