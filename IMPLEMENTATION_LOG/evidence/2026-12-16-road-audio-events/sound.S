/* Interpose on both requests to the DOS sample player. Restore all registers
   and tail-call the original entry before the game resumes. */
.global start_sample, adjust_sample
.extern original_start, original_adjust
.equ MAX_AUDIO, 20000
.macro sound_event kind target
    pushfd
    pushad
    base
    cld
    cmp dword ptr [ebx+audio_count],MAX_AUDIO
    jae .Lerror
    imul edi,[ebx+audio_count],32
    lea edi,[ebx+audio_rows+edi]
    d FRAME
    mov eax,\kind
    stosd
    mov eax,esi
    sub eax,ebx
    sub eax,CARS
    stosd
    mov eax,ebp
    stosd
    movzx eax,word ptr [esp+28]
    stosd
    movzx eax,word ptr [esp+16]
    stosd
    mov eax,edx
    stosd
    d 0x21e27
    inc dword ptr [ebx+audio_count]
    popad
    popfd
    jmp \target
.endm
start_sample:
    sound_event 1, original_start
adjust_sample:
    sound_event 2, original_adjust

.Lsave_audio:
    lea edx,[ebx+audio_name]
    call .Lopen_output
    lea edx,[ebx+audio_rows]
    imul edi,[ebx+audio_count],32
    call .Lwrite_all
    jmp .Lclose_output
audio_name: .asciz "C:\\SOUND.OUT"
.balign 4
audio_count: .long 0
audio_rows: .space MAX_AUDIO*32
