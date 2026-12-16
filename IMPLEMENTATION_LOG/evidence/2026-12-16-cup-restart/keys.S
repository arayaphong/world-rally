/* Replace only the scan read and return the original BT semantics.
   Supply one make/break pair per two calls to the game's recognizer. */
.global port_read
port_read:
    push ebx
    base
    push ecx
    mov ecx,[ebx+age]
    sub ecx,30
    mov al,0x80
    cmp ecx,18
    jae 1f
    mov al,[ebx+token+ecx]
1:  pop ecx
    pop ebx
    bt eax,7
    ret
token:
