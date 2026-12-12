.intel_syntax noprefix
.code32
.text

.macro image_base reg
    call 1f
1:  pop \reg
    sub \reg, offset 1b
.endm

.macro config name, target
.global \name
\name:
    pushad
    image_base eax
    push eax
    call \target
    add esp,4
    popad
    ret
.endm
config setup_load_config_abi, setup_load_config
config setup_write_settings, setup_store_config

.macro resource name, target
.global \name
\name:
    pushad
    mov edx,eax
    image_base eax
    push edx
    push eax
    call \target
    add esp,8
    cmp eax,1
    popad
    ret
.endm
resource setup_language_abi, setup_load_language
resource setup_key_names_abi, setup_load_key_names

.macro dos_shim name, target, count=0
.global \name
\name:
    pushad
    mov edx,[esp+36]
    .if \count
    mov ecx,[esp+40]
    .endif
    call \target
    popad
    ret
.endm
dos_shim setup_select_directory, setup_dos_directory
dos_shim setup_resource_open, setup_dos_open
dos_shim setup_resource_create, setup_dos_create
dos_shim setup_resource_read, setup_dos_read, 1
dos_shim setup_resource_write, setup_dos_write, 1

.global setup_resource_readable_config
setup_resource_readable_config:
    pushad
    mov edx,[esp+36]
    call setup_dos_cfg_exists
    setnc al
    movzx eax,al
    mov [esp+28],eax
    popad
    ret

.global setup_resource_size, setup_resource_close
setup_resource_size:
    jmp setup_dos_size
setup_resource_close:
    jmp setup_dos_close

.section .note.GNU-stack,"",@progbits
