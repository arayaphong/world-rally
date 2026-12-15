.intel_syntax noprefix
.code32
.text
.global received, returned
.extern reader, send
received:
    call reader
    pushfd
    pushad
    base
    lea edx,[ebx+input_file]
    call .Lopen_output
    lea edx,[ebx+BUFFER]
    mov ecx,219
    call .Lwrite_chunk
    call .Lclose_output
.ifdef GOV
.ifndef SHOW_GOV
    mov ax,0x4c00
    int 0x21
.endif
.endif
    popad
    popfd
    ret
returned:
    call send
    pushfd
    pushad
    base
    lea edx,[ebx+output_file]
    call .Lopen_output
    mov edx,0xafa00
    sub edx,[ebx+0x456]
    mov ecx,219
    call .Lwrite_chunk
    call .Lclose_output
    popad
    popfd
    ret
.ifdef GOV
input_file: .asciz "C:\\GOV.IN"
.else
input_file: .asciz "C:\\HISORT.IN"
.endif
output_file: .asciz "C:\\HISORT.OUT"

.ifdef SHOW_GOV
.global shown
.extern show
shown:
    call show
    pushfd
    pushad
    base
    cld
    inc dword ptr [ebx+shows]
    cmp dword ptr [ebx+shows], 80
    jne 2f
    lea edx,[ebx+photo]
    call .Lpicture
    mov ax,0x4c00
    int 0x21
2:  popad
    popfd
    ret
shows: .long 0
photo: .asciz "C:\\GOV.VGA"
.endif
