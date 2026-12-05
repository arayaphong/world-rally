ENTRY(setup_entry)
SECTIONS
{
    . = 0;
    .image : {
        *(.text.entry) *(.text.startup) *(.text .text.*)
        *(.rodata .rodata.*) *(.data .data.*)
        *(.got .got.*)
        *(.bss .bss.*) *(COMMON)
        BYTE(0)
    }
    /DISCARD/ : { *(.note*) *(.comment) *(.eh_frame*) }
}
