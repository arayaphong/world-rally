.code32
.text
.globl bigi_audio_fade_abi

/* Original caller receives the saved volume in ECX. The final comparison
   of a negative level with zero leaves SF set, ZF/CF/OF clear. */
bigi_audio_fade_abi:
    pushl %eax
    pushl %edx
    call 1f
1:  popl %ecx
    subl $1b, %ecx
    leal 0x223b2(%ecx), %eax
    pushl %eax
    call bigi_audio_fade
    popl %ecx
    movzbl (%ecx), %ecx
    cmpl $0, %eax
    popl %edx
    popl %eax
    ret

.section .note.GNU-stack,"",@progbits
