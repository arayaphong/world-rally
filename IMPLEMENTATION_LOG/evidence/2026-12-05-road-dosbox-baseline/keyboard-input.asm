
build/road/phase-1-3-9/reference-image/road.elf:     file format elf32-i386


Disassembly of section .text:

000104d4 <_binary_image_bin_start+0x4d4>:
   104d4:	3c e0                	cmp    al,0xe0
   104d6:	75 09                	jne    104e1 <_binary_image_bin_start+0x4e1>
   104d8:	c6 05 05 05 01 00 03 	mov    BYTE PTR ds:0x10505,0x3
   104df:	eb 1e                	jmp    104ff <_binary_image_bin_start+0x4ff>
   104e1:	c6 05 05 05 01 00 00 	mov    BYTE PTR ds:0x10505,0x0
   104e8:	a2 fc 41 02 00       	mov    ds:0x241fc,al
   104ed:	0f b6 d8             	movzx  ebx,al
   104f0:	80 e3 7f             	and    bl,0x7f
   104f3:	24 80                	and    al,0x80
   104f5:	b4 80                	mov    ah,0x80
   104f7:	2a e0                	sub    ah,al
   104f9:	88 a3 e3 05 01 00    	mov    BYTE PTR [ebx+0x105e3],ah
   104ff:	b0 20                	mov    al,0x20
   10501:	e6 20                	out    0x20,al
   10503:	61                   	popa
   10504:	cf                   	iret

build/road/phase-1-3-9/reference-image/road.elf:     file format elf32-i386


Disassembly of section .text:

00060105 <_binary_image_bin_start+0x50105>:
   60105:	0f ba e0 00          	bt     eax,0x0
   60109:	0f 83 a2 00 00 00    	jae    601b1 <_binary_image_bin_start+0x501b1>
   6010f:	0f ba e0 01          	bt     eax,0x1
   60113:	0f 83 98 00 00 00    	jae    601b1 <_binary_image_bin_start+0x501b1>
   60119:	0f b6 1d 14 29 06 00 	movzx  ebx,BYTE PTR ds:0x62914
   60120:	80 bb e3 05 01 00 00 	cmp    BYTE PTR [ebx+0x105e3],0x0
   60127:	74 05                	je     6012e <_binary_image_bin_start+0x5012e>
   60129:	0d 00 00 00 20       	or     eax,0x20000000
   6012e:	0f b6 1d 15 29 06 00 	movzx  ebx,BYTE PTR ds:0x62915
   60135:	80 bb e3 05 01 00 00 	cmp    BYTE PTR [ebx+0x105e3],0x0
   6013c:	74 05                	je     60143 <_binary_image_bin_start+0x50143>
   6013e:	0d 00 00 00 10       	or     eax,0x10000000
