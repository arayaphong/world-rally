
build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

0004e69c <.data+0x4e69c>:
   4e69c:	e8 48 5c fd ff                                  	call   0x242e9
   4e6a1:	c6 05 22 00 01 00 00                            	mov    BYTE PTR ds:0x10022,0x0
   4e6a8:	b8 00 00 00 00                                  	mov    eax,0x0
   4e6ad:	b9 80 3e 00 00                                  	mov    ecx,0x3e80
   4e6b2:	bf 00 00 0a 00                                  	mov    edi,0xa0000
   4e6b7:	2b 3d 9d 04 01 00                               	sub    edi,DWORD PTR ds:0x1049d
   4e6bd:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
   4e6bf:	b8 00 00 00 00                                  	mov    eax,0x0
   4e6c4:	b9 00 01 00 00                                  	mov    ecx,0x100
   4e6c9:	be 48 00 01 00                                  	mov    esi,0x10048
   4e6ce:	e8 e6 1f fb ff                                  	call   0x6b9
   4e6d3:	c7 05 03 21 03 00 10 00 00 00                   	mov    DWORD PTR ds:0x32103,0x10
   4e6dd:	b8 08 16 01 00                                  	mov    eax,0x11608
   4e6e2:	a3 84 09 01 00                                  	mov    ds:0x10984,eax
   4e6e7:	a1 91 04 01 00                                  	mov    eax,ds:0x10491
   4e6ec:	a3 44 00 01 00                                  	mov    ds:0x10044,eax
   4e6f1:	e8 d4 74 ff ff                                  	call   0x45bca
   4e6f6:	e8 4f 73 ff ff                                  	call   0x45a4a
   4e6fb:	e8 86 73 ff ff                                  	call   0x45a86
   4e700:	c3                                              	ret
   4e701:	e8 b7 54 fd ff                                  	call   0x23bbd
   4e706:	e8 b1 fe ff ff                                  	call   0x4e5bc
   4e70b:	e8 cb fe ff ff                                  	call   0x4e5db
   4e710:	e8 1d 75 ff ff                                  	call   0x45c32
   4e715:	e8 f5 73 ff ff                                  	call   0x45b0f
   4e71a:	72 03                                           	jb     0x4e71f
   4e71c:	eb 00                                           	jmp    0x4e71e
   4e71e:	c3                                              	ret
   4e71f:	e8 eb 5b fd ff                                  	call   0x2430f
   4e724:	c6 05 f1 2c 03 00 01                            	mov    BYTE PTR ds:0x32cf1,0x1
   4e72b:	c6 05 ef 2c 03 00 00                            	mov    BYTE PTR ds:0x32cef,0x0
   4e732:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

000242e9 <.data+0x242e9>:
   242e9:	60                                              	pusha
   242ea:	be 00 00 0a 00                                  	mov    esi,0xa0000
   242ef:	2b 35 9d 04 01 00                               	sub    esi,DWORD PTR ds:0x1049d
   242f5:	81 c6 00 fa 00 00                               	add    esi,0xfa00
   242fb:	bf 0e 42 03 00                                  	mov    edi,0x3420e
   24300:	b9 18 00 00 00                                  	mov    ecx,0x18
   24305:	c1 e1 03                                        	shl    ecx,0x3
   24308:	83 c1 1b                                        	add    ecx,0x1b
   2430b:	f3 a4                                           	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   2430d:	61                                              	popa
   2430e:	c3                                              	ret
   2430f:	60                                              	pusha
   24310:	be 0e 42 03 00                                  	mov    esi,0x3420e
   24315:	bf 00 00 0a 00                                  	mov    edi,0xa0000
   2431a:	2b 3d 9d 04 01 00                               	sub    edi,DWORD PTR ds:0x1049d
   24320:	81 c7 00 fa 00 00                               	add    edi,0xfa00
   24326:	b9 18 00 00 00                                  	mov    ecx,0x18
   2432b:	c1 e1 03                                        	shl    ecx,0x3
   2432e:	83 c1 1b                                        	add    ecx,0x1b
   24331:	f3 a4                                           	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   24333:	61                                              	popa
   24334:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

0004e5db <.data+0x4e5db>:
   4e5db:	50                                              	push   eax
   4e5dc:	51                                              	push   ecx
   4e5dd:	57                                              	push   edi
   4e5de:	8b 3d 84 09 01 00                               	mov    edi,DWORD PTR ds:0x10984
   4e5e4:	b9 80 3e 00 00                                  	mov    ecx,0x3e80
   4e5e9:	2b c0                                           	sub    eax,eax
   4e5eb:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
   4e5ed:	5f                                              	pop    edi
   4e5ee:	59                                              	pop    ecx
   4e5ef:	58                                              	pop    eax
   4e5f0:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022bc2 <.data+0x22bc2>:
   22bc2:	e8 51 1c ff ff                                  	call   0x14818
   22bc7:	e8 cf ba 02 00                                  	call   0x4e69b
   22bcc:	e8 88 da fd ff                                  	call   0x659
   22bd1:	c7 05 75 2b 03 00 07 00 00 00                   	mov    DWORD PTR ds:0x32b75,0x7
   22bdb:	0f 82 64 01 00 00                               	jb     0x22d45
   22be1:	fb                                              	sti
   22be2:	e4 21                                           	in     al,0x21
   22be4:	66 50                                           	push   ax
   22be6:	c7 05 03 21 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x32103,0x0
   22bf0:	e8 a7 ba 02 00                                  	call   0x4e69c
   22bf5:	e8 0d da fd ff                                  	call   0x607
   22bfa:	66 58                                           	pop    ax
   22bfc:	e6 21                                           	out    0x21,al
   22bfe:	c6 05 7b 13 03 00 ff                            	mov    BYTE PTR ds:0x3137b,0xff
   22c05:	e4 21                                           	in     al,0x21
   22c07:	0c 02                                           	or     al,0x2
   22c09:	e6 21                                           	out    0x21,al
   22c0b:	e4 a1                                           	in     al,0xa1
   22c0d:	0c 10                                           	or     al,0x10
   22c0f:	e6 a1                                           	out    0xa1,al
   22c11:	e8 e8 07 00 00                                  	call   0x233fe
