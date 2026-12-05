OUTPUT_FORMAT(elf32-i386)
ENTRY(rally_entry)

SECTIONS
{
    . = 0;
    .entry : { KEEP(*(.text.rally.entry)) }
    . = 0x04f1;
    .stage : { KEEP(*(.rally.stage)) }
    . = 0x060e;
    .mode : { KEEP(*(.rally.mode)) }
    . = 0x0610;
    .shared : { KEEP(*(.rally.shared)) }
    . = 0x08f5;
    .roots : { KEEP(*(.rally.roots)) }

    . = ALIGN(16);
    .text : { *(.text .text.*) }
    .rodata : { *(.rodata .rodata.*) }
    .data : { *(.data .data.*) }

    .bss (NOLOAD) : {
        __bss_start = .;
        *(.bss .bss.* COMMON)
        __bss_end = .;
    }
    __bss_size = __bss_end - __bss_start;
    __parent_paragraphs = 0x0282;
    __stack_top = (__parent_paragraphs - 0x0010) * 16;
    ASSERT(__bss_end + 1024 <= __stack_top, "RALLY image leaves less than 1024 bytes of stack")

    /DISCARD/ : { *(.comment .note* .eh_frame*) }
}
