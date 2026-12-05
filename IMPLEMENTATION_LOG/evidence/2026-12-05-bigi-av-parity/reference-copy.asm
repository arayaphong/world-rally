
reference.elf:     file format elf32-i386


Disassembly of section .text:

0007b847 <_binary_image_bin_start+0x6b847>:
   7b847:	60                   	pusha
   7b848:	be 00 00 0a 00       	mov    esi,0xa0000
   7b84d:	2b 35 98 04 01 00    	sub    esi,DWORD PTR ds:0x10498
   7b853:	81 c6 00 fa 00 00    	add    esi,0xfa00
   7b859:	bf 6c b7 07 00       	mov    edi,0x7b76c
   7b85e:	b9 18 00 00 00       	mov    ecx,0x18
   7b863:	c1 e1 03             	shl    ecx,0x3
   7b866:	83 c1 1b             	add    ecx,0x1b
   7b869:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   7b86b:	61                   	popa
   7b86c:	c3                   	ret
   7b86d:	60                   	pusha
   7b86e:	be 6c b7 07 00       	mov    esi,0x7b76c
   7b873:	bf 00 00 0a 00       	mov    edi,0xa0000
   7b878:	2b 3d 98 04 01 00    	sub    edi,DWORD PTR ds:0x10498
   7b87e:	81 c7 00 fa 00 00    	add    edi,0xfa00
   7b884:	b9 18 00 00 00       	mov    ecx,0x18
   7b889:	c1 e1 03             	shl    ecx,0x3
   7b88c:	83 c1 1b             	add    ecx,0x1b
   7b88f:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   7b891:	61                   	popa
   7b892:	c3                   	ret
