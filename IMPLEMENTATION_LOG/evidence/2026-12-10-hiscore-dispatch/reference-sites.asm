
build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022b79 <.data+0x22b79>:
   22b79:	fb                                              	sti
   22b7a:	fc                                              	cld
   22b7b:	1e                                              	push   ds
   22b7c:	07                                              	pop    es
   22b7d:	e8 e3 d7 fd ff                                  	call   0x365
   22b82:	c7 05 d4 2d 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x32dd4,0x0
   22b8c:	89 25 5d 13 03 00                               	mov    DWORD PTR ds:0x3135d,esp
   22b92:	c6 05 d9 30 03 00 00                            	mov    BYTE PTR ds:0x330d9,0x0
   22b99:	e8 fd 09 00 00                                  	call   0x2359b
   22b9e:	0f 82 a1 01 00 00                               	jb     0x22d45
   22ba4:	c7 05 75 2b 03 00 01 00 00 00                   	mov    DWORD PTR ds:0x32b75,0x1
   22bae:	80 3d d9 30 03 00 0b                            	cmp    BYTE PTR ds:0x330d9,0xb
   22bb5:	0f 85 8a 01 00 00                               	jne    0x22d45
   22bbb:	c6 05 f1 2c 03 00 00                            	mov    BYTE PTR ds:0x32cf1,0x0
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
   22c16:	83 3d 03 21 03 00 00                            	cmp    DWORD PTR ds:0x32103,0x0
   22c1d:	74 31                                           	je     0x22c50
   22c1f:	e8 74 f4 ff ff                                  	call   0x22098
   22c24:	83 3d 75 2b 03 00 14                            	cmp    DWORD PTR ds:0x32b75,0x14
   22c2b:	7d 10                                           	jge    0x22c3d
   22c2d:	e8 43 f4 ff ff                                  	call   0x22075
   22c32:	83 3d 75 2b 03 00 14                            	cmp    DWORD PTR ds:0x32b75,0x14
   22c39:	7d 02                                           	jge    0x22c3d
   22c3b:	eb 13                                           	jmp    0x22c50
   22c3d:	c6 05 f1 2c 03 00 01                            	mov    BYTE PTR ds:0x32cf1,0x1
   22c44:	c6 05 ef 2c 03 00 00                            	mov    BYTE PTR ds:0x32cef,0x0
   22c4b:	e9 a7 00 00 00                                  	jmp    0x22cf7
   22c50:	80 3d 4d 24 03 00 13                            	cmp    BYTE PTR ds:0x3244d,0x13
   22c57:	eb 0c                                           	jmp    0x22c65
   22c59:	c7 05 75 2b 03 00 19 00 00 00                   	mov    DWORD PTR ds:0x32b75,0x19
   22c63:	eb d8                                           	jmp    0x22c3d
   22c65:	c7 05 db 2f 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x32fdb,0x0
   22c6f:	e8 6c da fd ff                                  	call   0x6e0
   22c74:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   22c7b:	74 0a                                           	je     0x22c87
   22c7d:	e8 0b dc fd ff                                  	call   0x88d
   22c82:	e8 8e e9 ff ff                                  	call   0x21615
   22c87:	e8 3a 0b 00 00                                  	call   0x237c6
   22c8c:	0f b7 05 1a 45 02 00                            	movzx  eax,WORD PTR ds:0x2451a
   22c93:	66 3b 05 1a 45 02 00                            	cmp    ax,WORD PTR ds:0x2451a
   22c9a:	74 f7                                           	je     0x22c93
   22c9c:	66 c7 05 1a 45 02 00 00 00                      	mov    WORD PTR ds:0x2451a,0x0
   22ca5:	0f b7 05 1a 45 02 00                            	movzx  eax,WORD PTR ds:0x2451a
   22cac:	66 3b 05 1a 45 02 00                            	cmp    ax,WORD PTR ds:0x2451a
   22cb3:	74 f7                                           	je     0x22cac
   22cb5:	66 c7 05 1a 45 02 00 00 00                      	mov    WORD PTR ds:0x2451a,0x0
   22cbe:	c7 05 35 00 01 00 00 00 00 00                   	mov    DWORD PTR ds:0x10035,0x0
   22cc8:	83 3d 39 00 01 00 00                            	cmp    DWORD PTR ds:0x10039,0x0
   22ccf:	75 0a                                           	jne    0x22cdb
   22cd1:	e8 b7 db fd ff                                  	call   0x88d
   22cd6:	e8 bb ba 02 00                                  	call   0x4e796
   22cdb:	80 3d f1 2c 03 00 01                            	cmp    BYTE PTR ds:0x32cf1,0x1
   22ce2:	74 0e                                           	je     0x22cf2
   22ce4:	80 3d ef 2c 03 00 01                            	cmp    BYTE PTR ds:0x32cef,0x1
   22ceb:	74 05                                           	je     0x22cf2
   22ced:	eb d9                                           	jmp    0x22cc8

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022cf2 <.data+0x22cf2>:
   22cf2:	e8 35 da fd ff                                  	call   0x72c
   22cf7:	83 3d 75 2b 03 00 14                            	cmp    DWORD PTR ds:0x32b75,0x14
   22cfe:	74 1d                                           	je     0x22d1d
   22d00:	83 3d 03 21 03 00 00                            	cmp    DWORD PTR ds:0x32103,0x0
   22d07:	74 14                                           	je     0x22d1d
   22d09:	e8 79 00 00 00                                  	call   0x22d87
   22d0e:	e8 7f f3 ff ff                                  	call   0x22092
   22d13:	e8 e1 f5 ff ff                                  	call   0x222f9
   22d18:	e8 db f3 ff ff                                  	call   0x220f8
   22d1d:	80 3d ef 2c 03 00 01                            	cmp    BYTE PTR ds:0x32cef,0x1
   22d24:	75 0c                                           	jne    0x22d32
   22d26:	c6 05 ef 2c 03 00 00                            	mov    BYTE PTR ds:0x32cef,0x0
   22d2d:	e9 af fe ff ff                                  	jmp    0x22be1
   22d32:	83 3d 75 2b 03 00 14                            	cmp    DWORD PTR ds:0x32b75,0x14
   22d39:	7d 0a                                           	jge    0x22d45
   22d3b:	c7 05 75 2b 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x32b75,0x0
   22d45:	fb                                              	sti
   22d46:	b0 00                                           	mov    al,0x0
   22d48:	e6 21                                           	out    0x21,al
   22d4a:	e8 b1 d8 fd ff                                  	call   0x600
   22d4f:	e8 19 d9 fd ff                                  	call   0x66d
   22d54:	e8 e4 f0 ff ff                                  	call   0x21e3d
   22d59:	e8 75 d7 fd ff                                  	call   0x4d3
   22d5e:	a1 75 2b 03 00                                  	mov    eax,ds:0x32b75
   22d63:	8b 14 85 bc 27 03 00                            	mov    edx,DWORD PTR [eax*4+0x327bc]
   22d6a:	83 f8 00                                        	cmp    eax,0x0
   22d6d:	0f 84 89 d8 fd ff                               	je     0x5fc
   22d73:	66 50                                           	push   ax
   22d75:	66 b8 03 00                                     	mov    ax,0x3
   22d79:	cd 10                                           	int    0x10
   22d7b:	e8 4b db fd ff                                  	call   0x8cb
   22d80:	66 58                                           	pop    ax
   22d82:	e9 75 d8 fd ff                                  	jmp    0x5fc

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00045a4a <.data+0x45a4a>:
   45a4a:	60                                              	pusha
   45a4b:	e8 73 ef ff ff                                  	call   0x449c3
   45a50:	e8 d8 ee ff ff                                  	call   0x4492d
   45a55:	8b 35 56 45 03 00                               	mov    esi,DWORD PTR ds:0x34556
   45a5b:	83 c6 20                                        	add    esi,0x20
   45a5e:	bf 66 45 03 00                                  	mov    edi,0x34566
   45a63:	b9 00 03 00 00                                  	mov    ecx,0x300
   45a68:	f3 a4                                           	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   45a6a:	e8 6d f1 ff ff                                  	call   0x44bdc
   45a6f:	e8 76 fe ff ff                                  	call   0x458ea
   45a74:	be 66 45 03 00                                  	mov    esi,0x34566
   45a79:	89 35 3c 38 03 00                               	mov    DWORD PTR ds:0x3383c,esi
   45a7f:	e8 e2 e0 fd ff                                  	call   0x23b66
   45a84:	61                                              	popa
   45a85:	c3                                              	ret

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
