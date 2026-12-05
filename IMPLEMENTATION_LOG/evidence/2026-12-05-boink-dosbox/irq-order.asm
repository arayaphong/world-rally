
reference.elf:     file format elf32-i386


Disassembly of section .text:

00032599 <_binary_image_bin_start+0x22599>:
   32599:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   325a0:	74 0e                	je     325b0 <wrf_entry+0x21f74>
   325a2:	80 3d 83 26 06 00 10 	cmp    BYTE PTR ds:0x62683,0x10
   325a9:	75 05                	jne    325b0 <wrf_entry+0x21f74>
   325ab:	e8 75 68 03 00       	call   68e25 <wrf_entry+0x587e9>
   325b0:	66 a1 04 48 02 00    	mov    ax,ds:0x24804
   325b6:	66                   	data16
   325b7:	01                   	.byte 0x1
   325b8:	05                   	.byte 0x5
   325b9:	fc                   	cld
   325ba:	47                   	inc    edi
   325bb:	02                   	.byte 0x2

reference.elf:     file format elf32-i386


Disassembly of section .text:

00068df6 <_binary_image_bin_start+0x58df6>:
   68df6:	60                   	pusha
   68df7:	66 8b 15 85 26 06 00 	mov    dx,WORD PTR ds:0x62685
   68dfe:	66 83 c2 0e          	add    dx,0xe
   68e02:	80 3d 83 26 06 00 22 	cmp    BYTE PTR ds:0x62683,0x22
   68e09:	75 02                	jne    68e0d <wrf_entry+0x587d1>
   68e0b:	66 42                	inc    dx
   68e0d:	ec                   	in     al,dx
   68e0e:	b0 20                	mov    al,0x20
   68e10:	80 3d 89 26 06 00 08 	cmp    BYTE PTR ds:0x62689,0x8
   68e17:	72 02                	jb     68e1b <wrf_entry+0x587df>
   68e19:	e6 a0                	out    0xa0,al
   68e1b:	e6 20                	out    0x20,al
   68e1d:	fb                   	sti
   68e1e:	e8 02 00 00 00       	call   68e25 <wrf_entry+0x587e9>
   68e23:	61                   	popa
   68e24:	cf                   	iret
   68e25:	60                   	pusha
   68e26:	9c                   	pushf
   68e27:	fc                   	cld
   68e28:	80 3d 81 26 06 00 00 	cmp    BYTE PTR ds:0x62681,0x0
   68e2f:	0f 84 88 00 00 00    	je     68ebd <wrf_entry+0x58881>
   68e35:	0f b7 05 87 26 06 00 	movzx  eax,WORD PTR ds:0x62687
   68e3c:	99                   	cdq
   68e3d:	8b 1d 8d 26 06 00    	mov    ebx,DWORD PTR ds:0x6268d
   68e43:	f7 f3                	div    ebx
   68e45:	29 05 ae 26 06 00    	sub    DWORD PTR ds:0x626ae,eax
   68e4b:	83                   	.byte 0x83
   68e4c:	3d                   	.byte 0x3d
   68e4d:	ae                   	scas   al,BYTE PTR es:[edi]

reference.elf:     file format elf32-i386


Disassembly of section .text:

00033bea <_binary_image_bin_start+0x23bea>:
   33bea:	b0 27                	mov    al,0x27
   33bec:	66 bb ac 01          	mov    bx,0x1ac
   33bf0:	66 b9 00 00          	mov    cx,0x0
   33bf4:	8b 15 9d 26 06 00    	mov    edx,DWORD PTR ds:0x6269d
   33bfa:	e8 82 55 03 00       	call   69181 <wrf_entry+0x58b45>
   33bff:	5a                   	pop    edx
   33c00:	66 59                	pop    cx
   33c02:	66 5b                	pop    bx
   33c04:	66 58                	pop    ax
   33c06:	a3                   	.byte 0xa3
   33c07:	28                   	.byte 0x28
   33c08:	3c                   	.byte 0x3c
