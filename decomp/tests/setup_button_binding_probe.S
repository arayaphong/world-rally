/* Runs each of the six joystick binding sample handlers without the UI loop. */
.intel_syntax noprefix
.code32
.text

.global probe_main, record_wait, record_grip, record_analog
probe_main:
    push ds
    pop es
    cld
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    mov ax,0x3c00
    xor ecx,ecx
    lea edx,[ebp + filename]
    int 0x21
    jc failed
    mov [ebp + handle],ax
    lea edi,[ebp + sample_start]
next_binding:
    lea esi,[ebp + cases]
next_case:
    mov eax,[esi]
    mov [ebp + 0x324d0],eax
    mov eax,[esi + 4]
    mov [ebp + 0x324d8],eax
    mov ax,[esi + 8]
    mov [ebp + 0x13],ax
    mov ax,[esi + 10]
    mov [ebp + 0x30fcd],ax
    mov dword ptr [ebp + 0x2b],0x123422aa
    mov dword ptr [ebp + 0x2f],0x12341234
    mov dword ptr [ebp + 0x33],0x12341234
    mov dword ptr [ebp + 0x37],0xaabb1234
    mov dword ptr [ebp + record],0
    mov dword ptr [ebp + record + 4],0
    mov dword ptr [ebp + record + 8],0
    call inject
    push esi
    push edi
    lea esi,[ebp + 0x2b]
    lea edi,[ebp + record + 12]
    mov ecx,4
    rep movsd
    pop edi
    pop esi
    mov ax,0x4000
    movzx ebx,word ptr [ebp + handle]
    mov ecx,28
    lea edx,[ebp + record]
    int 0x21
    jc failed
    cmp ax,cx
    jne failed
    add esi,12
    lea edx,[ebp + end_cases]
    cmp esi,edx
    jne next_case
    add edi,callback_stride
    lea edx,[ebp + sample_start + callback_stride * callback_count]
    cmp edi,edx
    jne next_binding
    mov ax,0x3e00
    int 0x21
    mov ax,0x4c00
    int 0x21
failed:
    mov ax,0x4c16
    int 0x21

inject:
    pushad                          /* This is the callback's saved register frame. */
    mov eax,0xaced1234
    jmp edi

record_wait:
    mov dword ptr [ebp + record],1
    mov [ebp + record + 4],eax
    popad
    ret

record_grip:
    mov dword ptr [ebp + record],2
    jmp record_lookup

record_analog:
    mov dword ptr [ebp + record],3
record_lookup:
    mov [ebp + record + 4],eax
    sub esi,ebp
    mov [ebp + record + 8],esi
    popad
    ret

.macro binding_case grip_status, grip_value, grip_on, analog_on, analog_value
    .long \grip_status, \grip_value
    .byte \grip_on, \analog_on
    .word \analog_value
.endm

cases:
    binding_case 1, 0x001, 2, 0, 0x0010
    binding_case 0, 0x001, 1, 1, 0x0000
    binding_case 0, 0x000, 0, 1, 0x0010
    binding_case 2, 0x001, 1, 1, 0x8100
    binding_case 1, 0x1000, 1, 1, 0x0010
    binding_case 1, 0x12340201, 1, 1, 0x0010
    binding_case 1, 0xfffff001, 1, 0, 0x0000
    binding_case 1, 0x001, 0, 1, 0x0002
    binding_case 1, 0x001, 2, 2, 0x0080
end_cases:
record: .space 28
handle: .word 0
filename: .asciz "BUTTONS.OUT"

.section .note.GNU-stack,"",@progbits
