/* Optional offline-clock repeat. Only the recorded tick count is supplied. */
.text
.global replay_ticks
.extern original_start
replay_ticks:
    pushfd
    pushad
    base
    mov eax,[ebx+FRAME]
    cmp eax,RECORDED_FRAMES
    jae .Lleave_time
    movzx edx,byte ptr [ebx+tick_values+eax]
    mov [ebx+DELTA],edx
.Lleave_time:
    popad
    popfd
    jmp original_start
tick_values:
