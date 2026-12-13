.code16

.section .text.rally.entry,"ax"
.global rally_entry
rally_entry:
    jmp rally_startup

    # Runner checkpoint directory. Values are segment-relative offsets.
    .ascii "WRF1"
    .word rally_roots_parsed, rally_dispatch_ready, rally_state_readback
    .word rally_program_root_offset, rally_resource_root_offset
    .word rally_stage, rally_shared, rally_previous_mode

.text
rally_startup:
    sti
    cld
    movzwl %sp, %esp
    movw %ds, %dx
    pushw %cs
    popw %ds
    pushw %cs
    popw %es
    xorw %ax, %ax
    movw $__bss_start, %di
    movw $__bss_size, %cx
    rep stosb
    movw %dx, parent_psp
    calll rally_main
    movb $0x4c, %ah
    int $0x21
    hlt

.global rally_roots_parsed, rally_dispatch_ready, rally_state_readback
rally_roots_parsed:
    retl
rally_dispatch_ready:
    retl
rally_state_readback:
    retl

# A single-segment DOS C ABI: four-byte call/return and stack arguments with
# low words used by DOS/BIOS. Preserve GCC callee-saved and segment registers.
.macro enter_service
    pushl %ebp
    movl %esp, %ebp
    pushl %ebx
    pushl %esi
    pushl %edi
    pushw %ds
    pushw %es
.endm

.macro leave_service
    popw %es
    popw %ds
    popl %edi
    popl %esi
    popl %ebx
    popl %ebp
    retl
.endm

.global rally_dos_open, rally_dos_read, rally_dos_close
.global rally_dos_chdir, rally_dos_select_drive, rally_dos_print
.global rally_dos_max_free, rally_dos_exec, rally_dos_child_status

rally_dos_open:
    enter_service
    movw 8(%bp), %dx
    movw $0x3d02, %ax
    jmp dos_word_result

rally_dos_read:
    enter_service
    movw 8(%bp), %bx
    movw 12(%bp), %dx
    movw 16(%bp), %cx
    movw $0x3f00, %ax
    jmp dos_word_result

rally_dos_close:
    enter_service
    movw 8(%bp), %bx
    movw $0x3e00, %ax
    jmp dos_zero_result

rally_dos_chdir:
    enter_service
    movw 8(%bp), %dx
    movw $0x3b00, %ax
    jmp dos_zero_result

rally_dos_select_drive:
    enter_service
    movb 8(%bp), %dl
    movw $0x0e00, %ax
    int $0x21
    movzbl %al, %eax
    leave_service

rally_dos_print:
    enter_service
    movw 8(%bp), %dx
    movw $0x0900, %ax
    int $0x21
    leave_service

rally_dos_max_free:
    enter_service
    movw parent_psp, %es
    movw $0xffff, %bx
    movw $0x4a00, %ax
    int $0x21
    jnc 1f
    cmpw $8, %ax
    je 1f
    xorw %bx, %bx
1:
    movzwl %bx, %eax
    leave_service

rally_dos_exec:
    enter_service
    movw 8(%bp), %dx
    # DOS must have enough conventional memory for its child loader.
    movw parent_psp, %es
    movw $__parent_paragraphs, %bx
    movw $0x4a00, %ax
    pushw %dx
    int $0x21
    popw %dx
    jc dos_error
    pushw %cs
    popw %ds
    pushw %cs
    popw %es
    movw $exec_parameters, %bx
    movw %ss, %cs:parent_ss
    movl %esp, %cs:parent_esp
    movw $0x4b00, %ax
    int $0x21
    # Older DOS EXEC implementations can clobber SS:SP and DS.
    movw %cs:parent_ss, %ss
    movl %cs:parent_esp, %esp
    jmp dos_zero_after_interrupt

rally_dos_child_status:
    enter_service
    movw $0x4d00, %ax
    int $0x21
    movzwl %ax, %eax
    leave_service

dos_word_result:
    int $0x21
    jc dos_error
    movzwl %ax, %eax
    leave_service

dos_zero_result:
    int $0x21
dos_zero_after_interrupt:
    jc dos_error
    xorl %eax, %eax
    leave_service

dos_error:
    movzwl %ax, %eax
    negl %eax
    leave_service

.global rally_get_video_mode, rally_bios_video_mode
rally_get_video_mode:
    enter_service
    movw $0x0f00, %ax
    int $0x10
    movzbl %al, %eax
    leave_service

rally_bios_video_mode:
    enter_service
    movzbw 8(%bp), %ax
    int $0x10
    leave_service

.global rally_far_read, rally_far_write
rally_far_read:
    enter_service
    movw 8(%bp), %dx
    movw 12(%bp), %si
    movw 16(%bp), %di
    movw 20(%bp), %cx
    pushw %ds
    popw %es
    movw %dx, %ds
    rep movsb
    leave_service

rally_far_write:
    enter_service
    movw 8(%bp), %es
    movw 12(%bp), %di
    movw 16(%bp), %si
    movw 20(%bp), %cx
    rep movsb
    leave_service

.section .rally.stage,"aw"
.global rally_stage
rally_stage: .byte 0

.section .rally.mode,"aw"
.global rally_previous_mode
rally_previous_mode: .byte 0

.section .rally.shared,"aw"
.global rally_shared
rally_shared: .zero 219

.section .rally.roots,"aw"
.global rally_program_root_offset, rally_resource_root_offset
rally_program_root_offset: .word 0
rally_resource_root_offset: .word 0

.bss
parent_psp: .skip 2
parent_ss: .skip 2
parent_esp: .skip 4
exec_parameters: .skip 14

.section .note.GNU-stack,"",@progbits
