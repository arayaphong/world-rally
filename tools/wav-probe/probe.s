# Isolated PMODE/W entry. Offsets are relative to ROAD's first LE object.
.intel_syntax noprefix
.code32
.global _start
.equ slot, 0x97200 - 0xd400
.equ game_finalize, 0xa1e59 - 0xd400
.equ frames, 256
_start:
    push ds
    pop es
    cld
    call get_pc
get_pc:
    pop ebp
    sub ebp, offset get_pc
    # EBP is the load delta of object 1. DS/ES are the extender flat selectors.
    lea edx, [ebp+wav_name]
    call open_file
    mov [ebp+wav_handle], ax
    movzx ebx, ax
    lea edx, [ebp+header]
    mov ecx, 44
    call read_exact
    # Fixture contract: canonical 44-byte header, PCM16 stereo at 44100 Hz.
    cmp dword ptr [ebp+header], 0x46464952
    jne fail
    cmp dword ptr [ebp+header+8], 0x45564157
    jne fail
    cmp dword ptr [ebp+header+12], 0x20746d66
    jne fail
    cmp dword ptr [ebp+header+16], 16
    jne fail
    cmp dword ptr [ebp+header+20], 0x00020001
    jne fail
    cmp dword ptr [ebp+header+24], 44100
    jne fail
    cmp dword ptr [ebp+header+32], 0x00100004
    jne fail
    cmp dword ptr [ebp+header+36], 0x61746164
    jne fail
    mov eax, [ebp+header+40]
    test eax, eax
    jz fail
    test eax, 4095
    jnz fail
    shr eax, 12
    mov [ebp+blocks], eax
    lea edx, [ebp+fx_name]
    call open_file
    mov [ebp+fx_handle], ax
    lea edx, [ebp+out_name]
    xor ecx, ecx
    mov ah, 0x3c
    int 0x21
    jc fail
    mov [ebp+out_handle], ax

    mov byte ptr [ebp+0x82683], 0x21
    mov dword ptr [ebp+0x8269d], 2
    mov dword ptr [ebp+0x826a1], 0
    mov dword ptr [ebp+0x81d3c], frames
    lea eax, [ebp+output]
    mov [ebp+0x81d38], eax
next_block:
    movzx ebx, word ptr [ebp+wav_handle]
    lea edx, [ebp+input]
    mov ecx, frames*16
    call read_exact
    movzx ebx, word ptr [ebp+fx_handle]
    lea edx, [ebp+fx]
    mov ecx, frames
    call read_exact
    lea esi, [ebp+input]
    lea edx, [ebp+fx]
    lea edi, [ebp+0x81d40]
    mov ecx, frames
mix_frame:
    # Average four stereo PCM16 frames. Rebase both voices to unsigned 8-bit.
    xor ebx, ebx
    .rept 8
    movsx eax, word ptr [esi]
    add ebx, eax
    add esi, 2
    .endr
    sar ebx, 11
    movsx eax, byte ptr [edx]
    lea eax, [eax+ebx+256]
    stosw
    inc edx
    loop mix_frame
    call finalize
    movzx ebx, word ptr [ebp+out_handle]
    lea edx, [ebp+output]
    mov ecx, frames
    mov ah, 0x40
    int 0x21
    jc fail
    cmp eax, frames
    jne fail
    dec dword ptr [ebp+blocks]
    jnz next_block
    mov ah, 0x3e
    int 0x21
    jc fail
    mov ax, 0x4c00
    int 0x21
finalize:
    pushad
    jmp game_finalize
open_file:
    mov ax, 0x3d00
    int 0x21
    jc fail
    ret
read_exact:
    mov ah, 0x3f
    int 0x21
    jc fail
    cmp eax, ecx
    jne fail
    ret
fail:
    mov ax, 0x4c01
    int 0x21
wav_name: .asciz "MUSIC.WAV"
fx_name: .asciz "ENGINE.S8"
out_name: .asciz "MIX.U8"
wav_handle: .word 0
fx_handle: .word 0
out_handle: .word 0
blocks: .long 0
header: .space 44
# Use scratch inside the unrolled loop displaced by the test, away from
# the original finalizer and its relocation sites.
.equ input, slot+0x500
.equ fx, input+4096
.equ output, fx+256
