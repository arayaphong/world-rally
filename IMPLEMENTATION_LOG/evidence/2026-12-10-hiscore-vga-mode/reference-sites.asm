
build/hiscore/vga-mode-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00000659 <.data+0x659>:
     659:	66 50                                           	push   ax
     65b:	b4 0f                                           	mov    ah,0xf
     65d:	cd 10                                           	int    0x10
     65f:	f8                                              	clc
     660:	3c 13                                           	cmp    al,0x13
     662:	75 03                                           	jne    0x667
     664:	f8                                              	clc
     665:	eb 03                                           	jmp    0x66a
     667:	f9                                              	stc
     668:	eb 00                                           	jmp    0x66a
     66a:	66 58                                           	pop    ax
     66c:	c3                                              	ret

build/hiscore/vga-mode-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00022bc2 <.data+0x22bc2>:
   22bc2:	e8 51 1c ff ff                                  	call   0x14818
   22bc7:	e8 cf ba 02 00                                  	call   0x4e69b
   22bcc:	e8 88 da fd ff                                  	call   0x659
   22bd1:	c7 05 75 2b 03 00 07 00 00 00                   	mov    DWORD PTR ds:0x32b75,0x7
   22bdb:	0f 82 64 01 00 00                               	jb     0x22d45
   22be1:	fb                                              	sti
