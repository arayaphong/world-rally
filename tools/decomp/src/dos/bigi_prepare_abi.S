.intel_syntax noprefix
.code32
.text
.global bigi_prepare_abi, bigi_load_file
bigi_prepare_abi:
    pushad
    cld
    call 1f
1:  pop eax
    sub eax, offset 1b + 0x10000
    push eax
    call bigi_prepare
    add esp, 4
    popad
    ret

/* The DOS shim reports missing files on the game console and exits with 2.
   Size uses a 32-bit seek. The read helper preserves that size in EAX. */
bigi_load_file:
    pushad
    mov edx, [esp+36]
    call bigi_dos_open
    call bigi_dos_size
    mov ecx, eax
    mov edx, [esp+40]
    call bigi_dos_read
    call bigi_dos_close
    mov [esp+28], eax
    popad
    ret
