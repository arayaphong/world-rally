    /* Only on active cup menu updates. Use the same make/release timing
       as the cold-start cup tests. Capture the settled selection. */
    inc dword ptr [ebp+age]
    mov eax,[ebp+age]
    mov byte ptr [ebp+0xc4e],0
    mov byte ptr [ebp+0xc50],0
    cmp eax,100
    ja selected
    mov byte ptr [ebp+0xc1f],0
    jne arrows
    mov byte ptr [ebp+0xc1f],0x80
    jmp selected
arrows:
    cmp eax,20
    je press_arrow
.if CUP_ID == 2
    cmp eax,58
    je press_arrow
.endif
    cmp eax,88
    jb return_from_present
    jmp selected
press_arrow:
.if CUP_ID == 3
    mov byte ptr [ebp+0xc4e],0x80
.else
    mov byte ptr [ebp+0xc50],0x80
.endif
    jmp return_from_present
age: .long 0
selected:
