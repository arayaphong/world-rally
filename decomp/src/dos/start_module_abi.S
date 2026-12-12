.intel_syntax noprefix
.code32
.text
/* The caller has saved EBX,ECX,EDX,EBP,ESI,EDI at the original entry.
   Continue at the same card-specific sample registration/return blocks. */
.macro decode name, first, upload, invalid
.global \name
\name:
    call 1f
1:  pop eax
    sub eax, offset 1b
    push \first
    push edi
    push eax
    call start_decode_module
    add esp, 12
    test eax,eax
    js \invalid
    jmp \upload
.endm
decode start_decode_song_abi, 1, start_upload_song, start_bad_song
decode start_decode_bank_abi, 33, start_upload_bank, start_bad_bank
.section .note.GNU-stack,"",@progbits

.text
/* pushad supplies the register layout consumed by the C sample loops. The
   ROM-style unrolled routines return at their ends with BX restored. */
.macro mix name, func, argument, resume
.global \name
\name:
    pushad
    mov edx,esp
    call 1f
1:  pop eax
    sub eax, offset 1b
    push \argument
    push edx
    push eax
    call \func
    add esp,12
    popad
    jmp \resume
.endm
mix start_mix_full_abi, start_mix_samples, 0x440c0, start_after_full
mix start_mix_end_abi, start_mix_samples, 0x47344, start_after_end
mix start_mix_loop_abi, start_mix_samples, 0x4a620, start_after_loop
mix start_mix_pad_abi, start_mix_padding, 0, start_after_pad
mix start_mix_byte_abi, start_mix_pcm, 8, start_after_byte
mix start_mix_word_abi, start_mix_pcm, 16, start_after_word
