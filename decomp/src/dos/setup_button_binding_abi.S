.intel_syntax noprefix
.code32
.text

.macro button_binding index, field
.global setup_button_binding_\index\()_abi
setup_button_binding_\index\()_abi:
    pushad
    cld
    lea edx,[esp + 28]             /* Saved EAX returns the sample for the label lookup. */
    call 1f
1:  pop eax
    sub eax,offset 1b
    push edx
    push \field
    push eax
    call setup_button_binding
    add esp,12
    test eax,eax
    jz 2f
    cmp eax,1
    je 3f
    cmp eax,2
    je 4f
    popad
    jmp setup_binding_\index\()_analog
2:  popad
    jmp setup_binding_\index\()_disabled
3:  popad
    jmp setup_binding_\index\()_wait
4:  popad
    jmp setup_binding_\index\()_grip
.endm

button_binding 0, 0x2d
button_binding 1, 0x2f
button_binding 2, 0x31
button_binding 3, 0x33
button_binding 4, 0x35
button_binding 5, 0x37

.section .note.GNU-stack,"",@progbits
