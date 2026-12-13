/* The probe invokes the original menu tables and supplies keyboard scan
 * bytes at the frame wait. The renderer is bypassed by the host driver. */
.intel_syntax noprefix
.code32
.text
.global probe_keyboard, probe_keyboard_wait

.set key_config, 0x0d
.set key_saved, 0x51
.set key_open, 0xa10
.set key_first, 0xbb4
.set key_cancel, 0xc94
.set menu_selection, 0x42f6
.set menu_exit, 0x42fa
.set last_scan, 0x2416c
.set tick_count, 0x24170
.set blink_count, 0x3596b
.set blink_period, 0x3596f

.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg,offset 1b
.endm

probe_keyboard:
    push ds
    pop es
    cld
    image_base ebp
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp+filename]
    int 0x21
    jc failed
    mov [ebp+handle],ax
    lea esi,[ebp+configured]
    lea edi,[ebp+key_config]
    mov ecx,6
    rep movsb
    mov dword ptr [ebp+menu_exit],0
    mov dword ptr [ebp+tick_count],4
    lea esi,[ebp+key_open]
    call activate
    call emit

bind:
    movzx eax,byte ptr [ebp+step]
    mov dl,[ebp+scan_codes+eax]
    mov [ebp+scan],dl
    lea edx,[eax+7]
    mov [ebp+menu_selection],edx
    shl eax,5
    lea esi,[ebp+key_first+eax]
    inc byte ptr [ebp+step]
    mov byte ptr [ebp+wait_count],0
    mov byte ptr [ebp+last_scan],0x1c
    call activate
    call emit
    cmp byte ptr [ebp+step],6
    jb bind

    inc byte ptr [ebp+step]
    lea esi,[ebp+key_cancel]
    call activate
    call emit
    inc byte ptr [ebp+step]
    mov dword ptr [ebp+menu_exit],0
    lea esi,[ebp+key_open]
    call activate
    call emit

    movzx ebx,word ptr [ebp+handle]
    mov ax,0x3e00
    int 0x21
    jc failed
    mov ax,0x4c00
    int 0x21

activate:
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
    ret

/* Feed Enter held/released, an unmapped make, then a valid make/break.
 * Capture the intermediate CFG byte and label before accepting the valid key. */
probe_keyboard_wait:
    pushad
    image_base ebx
    movzx eax,byte ptr [ebx+wait_count]
    cmp eax,7
    jae failed
    mov dl,[ebx+scan_sequence+eax]
    cmp eax,4
    jb feed
    mov dl,[ebx+scan]
    jne maybe_released
    movzx ecx,byte ptr [ebx+step]
    dec ecx
    mov al,[ebx+key_config+ecx]
    mov [ebx+rejected],al
    shl ecx,5
    mov eax,[ebx+key_first+ecx+4]
    sub eax,ebx
    mov [ebx+rejected_label],eax
    jmp feed
maybe_released:
    cmp eax,6
    jb feed
    or dl,0x80
feed:
    mov [ebx+last_scan],dl
    inc byte ptr [ebx+wait_count]
    popad
    ret

emit:
    pushad
    mov al,[ebp+last_scan]
    mov [ebp+observed_scan],al
    lea esi,[ebp+key_config]
    lea edi,[ebp+record_config]
    mov ecx,6
    rep movsb
    lea esi,[ebp+key_saved]
    mov ecx,6
    rep movsb
    lea esi,[ebp+key_first]
    mov ecx,6
labels:
    mov eax,[esi+4]
    sub eax,ebp
    stosd
    add esi,32
    loop labels
    mov eax,[ebp+menu_selection]
    stosd
    mov eax,[ebp+menu_exit]
    stosd
    mov eax,[ebp+blink_count]
    stosd
    mov eax,[ebp+blink_period]
    stosd
    mov ax,0x4000
    movzx ebx,word ptr [ebp+handle]
    mov ecx,record_end-step
    lea edx,[ebp+step]
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    popad
    ret

failed:
    mov ax,0x4c25
    int 0x21

configured: .byte 0x10,0x11,0x12,0x13,0x14,0x15
scan_codes: .byte 0x1e,0x30,0x2e,0x20,0x12,0x21
scan_sequence: .byte 0x1c,0x9c,0x9c,0x7f,0,0,0
scan: .byte 0
handle: .word 0
filename: .asciz "KEYBOARD.OUT"
step: .byte 0
wait_count: .byte 0
rejected: .byte 0
observed_scan: .byte 0
record_config: .space 6
record_snapshot: .space 6
record_labels: .space 6 * 4
record_menu: .space 4 * 4
rejected_label: .long 0
record_end:

.section .note.GNU-stack,"",@progbits
