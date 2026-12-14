.intel_syntax noprefix
.code32
.text
.global key_truth_scene, key_truth_return
.extern original_key_entry

.equ KEYS, 0x5e3
.equ KEYMAP, 0x52914
.equ PLAYER_CAR, 0x4f698
.equ INPUT_BYTES, 24
.equ OUTPUT_BYTES, 16

.macro key_base reg
    call 1f
1:
    pop \reg
    sub \reg, offset 1b
.endm

/* Preserve the keyboard exit store during boot. Return directly to the
   fixture when the isolated reader is running. */
key_truth_return:
    mov [esi + 0xcc], eax
    pushfd
    push ebx
    key_base ebx
    cmp byte ptr [ebx + feeding], 0
    jne .Lreturn_to_fixture
    pop ebx
    popfd
    ret
.Lreturn_to_fixture:
    pop ebx
    popfd
    lea esp, [esp + 4]
    ret

key_truth_scene:
    key_base ebp
    lea edx, [ebp + input_name]
    mov ax, 0x3d00
    int 0x21
    jc .Lbad
    movzx eax, ax
    mov [ebp + input_handle], eax
    lea edx, [ebp + output_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lbad
    movzx eax, ax
    mov [ebp + output_handle], eax
    mov byte ptr [ebp + feeding], 1

.Lnext:
    lea edx, [ebp + input_row]
    mov ecx, INPUT_BYTES
    mov ebx, [ebp + input_handle]
    mov ax, 0x3f00
    int 0x21
    jc .Lbad
    test ax, ax
    jz .Ldone
    cmp ax, INPUT_BYTES
    jne .Lbad

    lea esi, [ebp + PLAYER_CAR]
    mov eax, [ebp + input_row + 4]
    mov [esi + 0x11a], ax
    mov eax, [ebp + input_row + 8]
    mov [ebp + 0x59550], ax
    mov eax, [ebp + input_row + 12]
    mov [esi + 0xcc], eax
    xor ecx, ecx
    mov eax, [ebp + input_row]
.Lsix_keys:
    movzx edx, byte ptr [ebp + input_row + 16 + ecx]
    mov [ebp + KEYMAP + ecx], dl
    bt eax, ecx
    setc byte ptr [ebp + KEYS + edx]
    inc ecx
    cmp ecx, 6
    jb .Lsix_keys

    call original_key_entry
    mov [ebp + output_row], eax
    mov [ebp + output_row + 4], ecx
    mov [ebp + output_row + 8], edx
    mov [ebp + output_row + 12], ebx
    lea edx, [ebp + output_row]
    mov ecx, OUTPUT_BYTES
    mov ebx, [ebp + output_handle]
    mov ax, 0x4000
    int 0x21
    jc .Lbad
    cmp ax, OUTPUT_BYTES
    jne .Lbad
    jmp .Lnext

.Ldone:
    mov ebx, [ebp + output_handle]
    mov ax, 0x3e00
    int 0x21
    jc .Lbad
    mov ax, 0x4c00
    int 0x21
.Lbad:
    mov ax, 0x4cfd
    int 0x21

.balign 4
feeding: .byte 0
input_name: .asciz "C:\\KEYS.IN"
output_name: .asciz "C:\\KEYS.OUT"
.balign 4
input_handle: .long 0
output_handle: .long 0
input_row: .space INPUT_BYTES
output_row: .space OUTPUT_BYTES
.section .note.GNU-stack,"",@progbits
