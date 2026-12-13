.intel_syntax noprefix
.code32
.text
.global bigi_asset_probe
bigi_asset_probe:
 .if ORIGINAL
    call replay_entry
 .else
    call bigi_prepare_original
 .endif
    cld
    call 1f
1:  pop esi
    lea edx, [esi + path - 1b]
    sub esi, offset 1b + 0x10000
    xor ecx, ecx
    mov eax, 0x3c00
    int 0x21
    jc failure
    push eax
    push esi
    call write_assets
    add esp, 8
    mov ebx, eax
    mov eax, 0x3e00
    int 0x21
    mov eax, 0x4c09
    int 0x21
replay_entry:
    xor eax, eax
    jmp bigi_prepare_tail
failure:
    mov eax, 0x4c0a
    int 0x21
path: .asciz "C:\\ASSETS.BIN"
