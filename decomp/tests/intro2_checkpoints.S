/* Capture the existing DOS menu before its transitions.
   This code is linked only into private test copies. */
.intel_syntax noprefix
.code32
.text

.ifndef INTRO2_CAPTURE_LIMIT
.set INTRO2_CAPTURE_LIMIT,16
.endif

.global observe_present
observe_present:
    call present
    pushfd
    pushad
    push es
    call 1f
1:  pop ebp
    sub ebp, offset 1b
    cmp dword ptr [ebp],0
    je check_cup
    cmp dword ptr [ebp],1
    jne return_from_present
    cmp dword ptr [ebp + 0x25eba],0
    jne return_from_present
    cmp dword ptr [ebp + 0x2cc53],1
    je check_letter
    cmp dword ptr [ebp + 0x2c4ea],0
    jne return_from_present
    lea edx,[ebp + driver]
    lea esi,[ebp + driver_samples]
    jmp record_series
check_cup:
    cmp dword ptr [ebp + 0x2d8c8],1
    jne return_from_present
    lea edx,[ebp + cup]
    lea esi,[ebp + cup_samples]
    jmp record_series
check_letter:
    cmp dword ptr [ebp + 0x2cc67],0
    je first_letter
    cmp dword ptr [ebp + 0x2cc67],2
    jne return_from_present
    lea edx,[ebp + final]
    lea esi,[ebp + final_samples]
    jmp record_series
first_letter:
    lea edx,[ebp + initials]
    lea esi,[ebp + initials_samples]
record_series:
    cmp dword ptr [esi],INTRO2_CAPTURE_LIMIT
    jae return_from_present
    push ds
    pop es
    cld
    cmp dword ptr [esi],0
    jne append_frame
    mov ax,0x3c00
    xor ecx,ecx
    int 0x21
    jc return_from_present
    movzx eax,ax
    mov [esi+4],eax
append_frame:
    mov ebx,[esi+4]
    call write_frame
    inc dword ptr [esi]
    cmp dword ptr [esi],INTRO2_CAPTURE_LIMIT
    jne return_from_present
    mov ax,0x3e00
    int 0x21
return_from_present:
    pop es
    popad
    popfd
    ret

write_frame:
    lea edi,[ebp + palette]
    mov dx,0x3c7
    xor al,al
    out dx,al
    mov dx,0x3c9
    mov ecx,768
    rep insb
    lea edx,[ebp + palette]
    mov ecx,768
    mov ax,0x4000
    int 0x21
    mov edx,0xa0000
    sub edx,[ebp + 0x79e]
    mov ecx,64000
    mov ax,0x4000
    int 0x21
    ret

cup:     .asciz "C:\\CUP.VGA"
driver:  .asciz "C:\\DRIVER.VGA"
initials:.asciz "C:\\INITIALS.VGA"
final:   .asciz "C:\\CONFIRM.VGA"
driver_samples: .long 0,0
final_samples:  .long 0,0
cup_samples: .long 0,0
initials_samples: .long 0,0
palette: .space 768
.section .note.GNU-stack,"",@progbits
