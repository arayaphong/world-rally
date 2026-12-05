
reference.elf:     file format elf32-i386


Disassembly of section .text:

00020217 <_binary_image_bin_start+0x10217>:
   20217:	50                   	push   eax
   20218:	53                   	push   ebx
   20219:	b8 00 40 00 00       	mov    eax,0x4000
   2021e:	8b 1d 10 01 02 00    	mov    ebx,DWORD PTR ds:0x20110
   20224:	cd 21                	int    0x21
   20226:	5b                   	pop    ebx
   20227:	58                   	pop    eax
   20228:	c3                   	ret
