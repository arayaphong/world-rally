/* Enter the six relocated Define Joystick callbacks through their menu rows.
 * The host hooks frame waiting and supplies one device state per frame. */
.intel_syntax noprefix
.code32
.text
.global probe_main, probe_wait

.set first_row, 0xd98
.set cancel_row, 0xe78
.set cfg_first, 0x2d
.set cfg_saved, 0x71
.set grip_attached, 0x324d0
.set grip_buttons, 0x324d8
.set analog_buttons, 0x30fcd
.set last_scan, 0x2416c
.set ticks, 0x24170
.set blink_count, 0x3596b
.set blink_period, 0x3596f
.set selection, 0x42f6
.set menu_exit, 0x42fa
.set max_waits, 10

.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg,offset 1b
.endm

probe_main:
    push ds
    pop es
    cld
    image_base ebp
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp + filename]
    int 0x21
    jc failed
    mov [ebp + handle],ax

next_button:
    movzx eax,byte ptr [ebp + record_slot]
    mov ecx,eax
    shl ecx,5
    lea edx,[ebp + first_row + ecx]
    mov [ebp + current_row],edx
    lea edx,[ebp + cfg_first + eax * 2]
    mov [ebp + current_cfg],edx
    lea ebx,[ebp + cases]
    mov byte ptr [ebp + record_case],0
next_case:
    lea edi,[ebp + record_waits]
    xor eax,eax
    mov ecx,record_end-record_waits
    rep stosb
    mov edx,[ebp + current_row]
    lea eax,[ebp + 0x3619]
    mov [edx + 4],eax
    mov eax,[ebx]
    mov [ebp + grip_attached],eax
    mov ax,[ebx + 4]
    mov [ebp + 0x13],ax
    movzx eax,word ptr [ebx + 6]
    mov [ebp + frame_limit],eax
    mov eax,[ebx + 8]
    add eax,ebp
    mov [ebp + next_frame],eax
    mov dword ptr [ebp + grip_buttons],0
    mov word ptr [ebp + analog_buttons],0
    mov byte ptr [ebp + last_scan],0
    mov dword ptr [ebp + ticks],0
    mov dword ptr [ebp + blink_count],0
    mov dword ptr [ebp + blink_period],0
    mov dword ptr [ebp + menu_exit],0
    movzx eax,byte ptr [ebp + record_slot]
    add eax,7
    mov [ebp + selection],eax
    lea edi,[ebp + cfg_first]
    mov eax,0x12341234
    mov ecx,3
    rep stosd
    lea edi,[ebp + cfg_saved]
    mov eax,0x42424242
    mov ecx,3
    rep stosd

    mov esi,[ebp + current_row]
    call [esi + 12]
    movzx eax,byte ptr [ebp + record_waits]
    cmp eax,[ebp + frame_limit]
    jne failed
    mov al,[ebp + last_scan]
    mov [ebp + record_scan],al
    mov eax,[esi + 4]
    sub eax,ebp
    mov [ebp + record_label],eax
    mov eax,[ebp + blink_count]
    mov [ebp + record_blink],eax
    mov eax,[ebp + blink_period]
    mov [ebp + record_period],eax
    lea esi,[ebp + cfg_first]
    lea edi,[ebp + record_config]
    mov ecx,3
    rep movsd

    lea esi,[ebp + cancel_row]
.if PROBE_CANDIDATE
    push 0
    push esi
    push esi
    push ebp
    call probe_dispatcher
    add esp,16
.else
    call [esi+12]
.endif
    mov eax,[ebp + selection]
    mov [ebp + record_selection],eax
    mov eax,[ebp + menu_exit]
    mov [ebp + record_exit],eax
    lea esi,[ebp + cfg_first]
    lea edi,[ebp + record_cancel]
    mov ecx,3
    rep movsd

    push ebx
    mov ax,0x4000
    movzx ebx,word ptr [ebp + handle]
    mov ecx,record_end-record_slot
    lea edx,[ebp + record_slot]
    int 0x21
    pop ebx
    jc failed
    cmp ax,cx
    jne failed
    add ebx,12
    inc byte ptr [ebp + record_case]
    lea edx,[ebp + end_cases]
    cmp ebx,edx
    jne next_case
    inc byte ptr [ebp + record_slot]
    cmp byte ptr [ebp + record_slot],6
    jb next_button

    movzx ebx,word ptr [ebp + handle]
    mov ax,0x3e00
    int 0x21
    jc failed
    mov ax,0x4c00
    int 0x21

probe_wait:
    pushad
    image_base ebp
    movzx eax,byte ptr [ebp + record_waits]
    cmp eax,[ebp + frame_limit]
    jae failed
    imul edi,eax,12
    lea edi,[ebp + record_trace + edi]
    mov edx,[ebp + current_row]
    mov edx,[edx + 4]
    sub edx,ebp
    mov [edi],edx
    mov edx,[ebp + current_cfg]
    movzx edx,word ptr [edx]
    mov [edi + 4],edx
    mov edx,[ebp + blink_count]
    mov [edi + 8],edx

    mov edi,[ebp + next_frame]
    mov edx,[edi]
    mov [ebp + grip_buttons],edx
    mov dx,[edi + 4]
    mov [ebp + analog_buttons],dx
    mov dl,[edi + 6]
    mov [ebp + last_scan],dl
    movzx edx,byte ptr [edi + 7]
    mov [ebp + ticks],edx
    add dword ptr [ebp + next_frame],8
    inc byte ptr [ebp + record_waits]
    popad
    ret

failed:
    mov ax,0x4c16
    int 0x21

.macro frame grip=0, analog=0, scan=0x9c, tick=4
    .long \grip
    .word \analog
    .byte \scan, \tick
.endm

disabled:
    frame
    frame
    frame analog=0x10
disabled_end:
analog_wait:
    frame analog=0x20
    frame
    frame scan=0x1c
    frame
    frame scan=0x01
    frame tick=9
    frame analog=0x10
    frame analog=0x10
    frame
analog_wait_end:
analog_known:
    frame
    frame
    frame analog=0x10
    frame
analog_known_end:
analog_high:
    frame analog=0x8100
    frame
    frame analog=0x8100
    frame analog=0x8100
analog_high_end:
grip_idle:
    frame grip=0x1000
    frame
    frame grip=0x1000
    frame grip=2
    frame
grip_idle_end:
grip_large:
    frame
    frame
    frame grip=0x12340201
    frame grip=0x200
    frame grip=0x1000
    frame
grip_large_end:
grip_only:
    frame
    frame
    frame grip=0xfffff001
    frame grip=0x01
    frame
grip_only_end:
fallback_off:
    frame
    frame
    frame analog=2
    frame analog=2
fallback_off_end:
fallback_non_one:
    frame
    frame
    frame analog=0x80
    frame
fallback_non_one_end:

.macro binding_case attached, grip_enabled, analog_enabled, frames
    .long \attached
    .byte \grip_enabled, \analog_enabled
    .word (\frames\()_end-\frames)/8
    .long \frames
.endm
cases:
    binding_case 1, 2, 0, disabled
    binding_case 0, 1, 1, analog_wait
    binding_case 0, 0, 1, analog_known
    binding_case 2, 1, 1, analog_high
    binding_case 1, 1, 1, grip_idle
    binding_case 1, 1, 1, grip_large
    binding_case 1, 1, 0, grip_only
    binding_case 1, 0, 1, fallback_off
    binding_case 1, 2, 2, fallback_non_one
end_cases:

filename: .asciz "BUTTONS.OUT"
handle: .word 0
current_row: .long 0
current_cfg: .long 0
next_frame: .long 0
frame_limit: .long 0
record_slot: .byte 0
record_case: .byte 0
record_waits: .byte 0
record_scan: .byte 0
record_label: .long 0
record_blink: .long 0
record_period: .long 0
record_selection: .long 0
record_exit: .long 0
record_config: .space 12
record_cancel: .space 12
record_trace: .space 12 * max_waits
record_end:

.section .note.GNU-stack,"",@progbits
