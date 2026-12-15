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
    mov edx,[ebx+elapsed_values+eax*4]
    mov [ebx+0x6805c],edx
    movzx edx,byte ptr [ebx+tick_values+eax]
    mov [ebx+DELTA],edx
.Lleave_time:
    popad
    popfd
    jmp original_start
tick_values:

.Lsync_elapsed:
    pushfd
    pushad
    base
    mov eax,[ebx+FRAME]
    cmp eax,RECORDED_FRAMES
    jae .Lafter_sync
    mov edx,[ebx+elapsed_values+eax*4]
    mov [ebx+0x6805c],edx
.Lafter_sync:
    popad
    popfd
    ret
