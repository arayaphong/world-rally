/* Calling convention adapters between the 32-bit DOS game and freestanding C.
 * Every GAME_* symbol is an offset in the original LE object 1. PMODE/W
 * relocates this object at launch, so compute its runtime base from EIP.
 */
.code32
.text
.macro enter_c
    pushfl
    pushal
    push %es
    push %ds
    pop %es
    cld
.endm
.macro leave_c
    pop %es
    popal
    popfl
.endm
.macro game_base
    call 1f
1:  pop %ebp
    sub $1b,%ebp
.endm

.globl hook_play
hook_play:
    enter_c
    game_base
    movzbl GAME_VOLUME(%ebp),%eax
    push %eax
#if HAVE_MIXER
    movzwl GAME_RATE(%ebp),%eax
    push %eax
    movzbl GAME_CARD(%ebp),%eax
    push %eax
#else
    push $0
    push $0
#endif
    pushl GAME_TRACK(%ebp)
    call wav_start
    add $16,%esp
    leave_c
    ret

.globl hook_volume
hook_volume:
    enter_c
    game_base
    movzbl GAME_VOLUME(%ebp),%eax
    push %eax
    call wav_volume
    add $4,%esp
    leave_c
    ret

.globl hook_scene
hook_scene:
    enter_c
    call wav_poll
    leave_c
    jmp GAME_SCENE

#if HAVE_MIXER
.globl hook_mixer
hook_mixer:
    call GAME_MIXER
    enter_c
    game_base
    movzwl GAME_RATE(%ebp),%eax
    push %eax
    movzbl GAME_CARD(%ebp),%eax
    push %eax
    pushl GAME_FRAMES(%ebp)
    pushl GAME_DMA(%ebp)
    call wav_mix
    add $16,%esp
    leave_c
    ret
#endif

.macro simple name, target
.globl \name
\name:
    enter_c
    call \target
    leave_c
    ret
.endm
simple hook_stop, wav_stop
simple hook_pause, wav_pause
simple hook_resume, wav_resume
.section .note.GNU-stack,"",@progbits
