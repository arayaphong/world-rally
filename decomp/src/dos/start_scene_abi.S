.intel_syntax noprefix
.code32
.text
.macro entry name, function
.global \name
\name:
    pushad
    cld
    call 1f
1:  pop eax
    sub eax, offset 1b
    push eax
    call \function
    add esp, 4
    popad
    ret
.endm
entry start_open_abi, start_scene_open
entry start_tick_abi, start_scene_tick

/* Prepared DOS file services use EDX for path/data and ECX for read count.
 * File size is returned in EAX and survives the read and close. */
.global start_read_background
start_read_background:
    pushad
    mov edx, [esp+36]
    call start_dos_open
    call start_dos_size
    mov ecx, eax
    mov edx, [esp+40]
    call start_dos_read
    call start_dos_close
    mov [esp+28], eax
    popad
    ret

/* build_start installs the register-ABI C stores from start.c here. */
.global start_store_choice
start_store_choice:
    push ebx
    mov ebx, [esp+8]
    mov eax, [esp+12]
    call start_handoff_stores
    pop ebx
    ret
.section .note.GNU-stack,"",@progbits
