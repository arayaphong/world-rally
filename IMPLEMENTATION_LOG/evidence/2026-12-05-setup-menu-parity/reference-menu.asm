
reference.elf:     file format elf32-i386


Disassembly of section .text:

00020401 <_binary_image_bin_start+0x10401>:
   20401:	60                   	pusha
   20402:	e4 60                	in     al,0x60
   20404:	80 3d 75 04 02 00 00 	cmp    BYTE PTR ds:0x20475,0x0
   2040b:	74 1d                	je     2042a <wrf_entry+0x4ba>

reference.elf:     file format elf32-i386


Disassembly of section .text:

0002049b <_binary_image_bin_start+0x1049b>:
   2049b:	b3 01                	mov    bl,0x1
   2049d:	33 c9                	xor    ecx,ecx
   2049f:	66 8c c9             	mov    cx,cs
   204a2:	ba 01 04 02 00       	mov    edx,0x20401
   204a7:	e8 8f fd ff ff       	call   2023b <wrf_entry+0x2cb>
   204ac:	e4 21                	in     al,0x21
   204ae:	66 0f ba f0 01       	btr    ax,0x1
   204b3:	e6 21                	out    0x21,al
   204b5:	66 58                	pop    ax

reference.elf:     file format elf32-i386


Disassembly of section .text:

000431ec <_binary_image_bin_start+0x331ec>:
   431ec:	56                   	push   esi
   431ed:	57                   	push   edi
   431ee:	8b 35 d5 05 02 00    	mov    esi,DWORD PTR ds:0x205d5
   431f4:	bf 00 00 0a 00       	mov    edi,0xa0000
   431f9:	2b 3d c5 00 02 00    	sub    edi,DWORD PTR ds:0x200c5
   431ff:	b9 80 3e 00 00       	mov    ecx,0x3e80
   43204:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   43206:	5f                   	pop    edi
   43207:	5e                   	pop    esi
   43208:	59                   	pop    ecx

reference.elf:     file format elf32-i386


Disassembly of section .text:

00046577 <_binary_image_bin_start+0x36577>:
   46577:	50                   	push   eax
   46578:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   4657b:	a2 3b 00 01 00       	mov    ds:0x1003b,al
   46580:	58                   	pop    eax
   46581:	e8 10 fe ff ff       	call   46396 <wrf_entry+0x26426>
   46586:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   4658d:	00 00 00
