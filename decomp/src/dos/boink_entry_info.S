.section .text.entry, "ax"
# Optional addresses used by wrf-runner to observe the compiled C program.
# The startup JMP skips this record on a real DOS system.
.ascii "WBO1"
.long boink_video_presented
.long boink_audio_iret
.section .note.GNU-stack,"",@progbits
