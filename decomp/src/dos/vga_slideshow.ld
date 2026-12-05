OUTPUT_FORMAT(elf32-i386)
ENTRY(slideshow_entry)
SECTIONS
{
    . = 0;
    .entry : { KEEP(*(.text.entry)) }
    .text : { *(.text .text.*) }
    .rodata : { *(.rodata .rodata.*) }
    .data : { *(.data .data.*) }
    .bss (NOLOAD) : { *(.bss .bss.* COMMON) }
    __stack_top = ALIGN(16) + 1024;
    ASSERT(__stack_top <= 0xfff0, "slideshow exceeds one DOS segment")
    /DISCARD/ : { *(.comment .note* .eh_frame*) }
}
