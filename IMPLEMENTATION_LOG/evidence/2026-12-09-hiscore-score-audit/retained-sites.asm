
build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

000005fc <.data+0x5fc>:
     5fc:	b4 4c                                           	mov    ah,0x4c
     5fe:	cd 21                                           	int    0x21

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

00000607 <.data+0x607>:
     607:	bf 02 09 01 00                                  	mov    edi,0x10902
     60c:	b9 20 00 00 00                                  	mov    ecx,0x20
     611:	33 c0                                           	xor    eax,eax
     613:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
     615:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

000007b0 <.data+0x7b0>:
     7b0:	60                                              	pusha
     7b1:	e4 60                                           	in     al,0x60
     7b3:	80 3d 24 08 01 00 00                            	cmp    BYTE PTR ds:0x10824,0x0
     7ba:	74 1d                                           	je     0x7d9
     7bc:	80 3d 24 08 01 00 01                            	cmp    BYTE PTR ds:0x10824,0x1
     7c3:	74 21                                           	je     0x7e6
     7c5:	80 3d 24 08 01 00 02                            	cmp    BYTE PTR ds:0x10824,0x2
     7cc:	74 25                                           	je     0x7f3
     7ce:	80 3d 24 08 01 00 03                            	cmp    BYTE PTR ds:0x10824,0x3
     7d5:	74 29                                           	je     0x800
     7d7:	eb 27                                           	jmp    0x800
     7d9:	3c e0                                           	cmp    al,0xe0
     7db:	75 23                                           	jne    0x800
     7dd:	c6 05 24 08 01 00 01                            	mov    BYTE PTR ds:0x10824,0x1
     7e4:	eb 38                                           	jmp    0x81e
     7e6:	3c 2a                                           	cmp    al,0x2a
     7e8:	75 16                                           	jne    0x800
     7ea:	c6 05 24 08 01 00 02                            	mov    BYTE PTR ds:0x10824,0x2
     7f1:	eb 2b                                           	jmp    0x81e
     7f3:	3c e0                                           	cmp    al,0xe0
     7f5:	75 09                                           	jne    0x800
     7f7:	c6 05 24 08 01 00 03                            	mov    BYTE PTR ds:0x10824,0x3
     7fe:	eb 1e                                           	jmp    0x81e
     800:	c6 05 24 08 01 00 00                            	mov    BYTE PTR ds:0x10824,0x0
     807:	a2 18 45 02 00                                  	mov    ds:0x24518,al
     80c:	0f b6 d8                                        	movzx  ebx,al
     80f:	80 e3 7f                                        	and    bl,0x7f
     812:	24 80                                           	and    al,0x80
     814:	b4 80                                           	mov    ah,0x80
     816:	2a e0                                           	sub    ah,al
     818:	88 a3 02 09 01 00                               	mov    BYTE PTR [ebx+0x10902],ah
     81e:	b0 20                                           	mov    al,0x20
     820:	e6 20                                           	out    0x20,al
     822:	61                                              	popa
     823:	cf                                              	iret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0000081e <.data+0x81e>:
     81e:	b0 20                                           	mov    al,0x20
     820:	e6 20                                           	out    0x20,al
     822:	61                                              	popa
     823:	cf                                              	iret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

00000826 <.data+0x826>:
     826:	60                                              	pusha
     827:	66 b8 00 09                                     	mov    ax,0x900
     82b:	cd 31                                           	int    0x31
     82d:	66 50                                           	push   ax
     82f:	c6 05 24 08 01 00 00                            	mov    BYTE PTR ds:0x10824,0x0
     836:	b3 01                                           	mov    bl,0x1
     838:	e8 9b fd ff ff                                  	call   0x5d8
     83d:	66 89 0d 16 45 02 00                            	mov    WORD PTR ds:0x24516,cx
     844:	89 15 12 45 02 00                               	mov    DWORD PTR ds:0x24512,edx
     84a:	b3 01                                           	mov    bl,0x1
     84c:	33 c9                                           	xor    ecx,ecx
     84e:	66 8c c9                                        	mov    cx,cs
     851:	ba b0 07 01 00                                  	mov    edx,0x107b0
     856:	e8 8f fd ff ff                                  	call   0x5ea
     85b:	e4 21                                           	in     al,0x21
     85d:	66 0f ba f0 01                                  	btr    ax,0x1
     862:	e6 21                                           	out    0x21,al
     864:	66 58                                           	pop    ax
     866:	cd 31                                           	int    0x31
     868:	61                                              	popa
     869:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0000086a <.data+0x86a>:
     86a:	60                                              	pusha
     86b:	66 b8 00 09                                     	mov    ax,0x900
     86f:	cd 31                                           	int    0x31
     871:	66 50                                           	push   ax
     873:	b3 01                                           	mov    bl,0x1
     875:	66 8b 0d 16 45 02 00                            	mov    cx,WORD PTR ds:0x24516
     87c:	8b 15 12 45 02 00                               	mov    edx,DWORD PTR ds:0x24512
     882:	e8 63 fd ff ff                                  	call   0x5ea
     887:	66 58                                           	pop    ax
     889:	cd 31                                           	int    0x31
     88b:	61                                              	popa
     88c:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0000088d <.data+0x88d>:
     88d:	50                                              	push   eax
     88e:	0f b7 05 1a 45 02 00                            	movzx  eax,WORD PTR ds:0x2451a
     895:	66 3b 05 1a 45 02 00                            	cmp    ax,WORD PTR ds:0x2451a
     89c:	74 f7                                           	je     0x895
     89e:	0f b7 05 1a 45 02 00                            	movzx  eax,WORD PTR ds:0x2451a
     8a5:	3b 05 20 45 02 00                               	cmp    eax,DWORD PTR ds:0x24520
     8ab:	7d 0e                                           	jge    0x8bb
     8ad:	a1 20 45 02 00                                  	mov    eax,ds:0x24520
     8b2:	66 39 05 1a 45 02 00                            	cmp    WORD PTR ds:0x2451a,ax
     8b9:	7c f7                                           	jl     0x8b2
     8bb:	a3 1c 45 02 00                                  	mov    ds:0x2451c,eax
     8c0:	66 c7 05 1a 45 02 00 00 00                      	mov    WORD PTR ds:0x2451a,0x0
     8c9:	58                                              	pop    eax
     8ca:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0001461c <.data+0x1461c>:
   1461c:	c7 05 14 48 02 00 6d 65 6c 00                   	mov    DWORD PTR ds:0x24814,0x6c656d
   14626:	60                                              	pusha
   14627:	be b1 47 02 00                                  	mov    esi,0x247b1
   1462c:	b9 63 00 00 00                                  	mov    ecx,0x63
   14631:	33 c0                                           	xor    eax,eax
   14633:	ac                                              	lods   al,BYTE PTR ds:[esi]
   14634:	bf b1 46 02 00                                  	mov    edi,0x246b1
   14639:	03 f8                                           	add    edi,eax
   1463b:	b8 63 00 00 00                                  	mov    eax,0x63
   14640:	2b c1                                           	sub    eax,ecx
   14642:	88 07                                           	mov    BYTE PTR [edi],al
   14644:	49                                              	dec    ecx
   14645:	75 ec                                           	jne    0x14633
   14647:	61                                              	popa
   14648:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

00014818 <.data+0x14818>:
   14818:	e8 ff fd ff ff                                  	call   0x1461c
   1481d:	be cf 48 02 00                                  	mov    esi,0x248cf
   14822:	8d 56 04                                        	lea    edx,[esi+0x4]
   14825:	e8 d8 bc fe ff                                  	call   0x502
   1482a:	72 1c                                           	jb     0x14848
   1482c:	e8 42 bd fe ff                                  	call   0x573
   14831:	8b c8                                           	mov    ecx,eax
   14833:	8b 16                                           	mov    edx,DWORD PTR [esi]
   14835:	e8 7a bd fe ff                                  	call   0x5b4
   1483a:	e8 22 bd fe ff                                  	call   0x561
   1483f:	83 c6 16                                        	add    esi,0x16
   14842:	83 3e ff                                        	cmp    DWORD PTR [esi],0xffffffff
   14845:	75 db                                           	jne    0x14822
   14847:	c3                                              	ret
   14848:	66 50                                           	push   ax
   1484a:	66 52                                           	push   dx
   1484c:	66 ba c8 03                                     	mov    dx,0x3c8
   14850:	b0 00                                           	mov    al,0x0
   14852:	ee                                              	out    dx,al
   14853:	66 ba c9 03                                     	mov    dx,0x3c9
   14857:	b0 3f                                           	mov    al,0x3f
   14859:	ee                                              	out    dx,al
   1485a:	b0 00                                           	mov    al,0x0
   1485c:	ee                                              	out    dx,al
   1485d:	b0 00                                           	mov    al,0x0
   1485f:	ee                                              	out    dx,al
   14860:	66 5a                                           	pop    dx
   14862:	66 58                                           	pop    ax
   14864:	33 f6                                           	xor    esi,esi
   14866:	b9 64 00 00 00                                  	mov    ecx,0x64
   1486b:	f3 ad                                           	rep lods eax,DWORD PTR ds:[esi]
   1486d:	66 50                                           	push   ax
   1486f:	66 52                                           	push   dx
   14871:	66 ba c8 03                                     	mov    dx,0x3c8
   14875:	b0 00                                           	mov    al,0x0
   14877:	ee                                              	out    dx,al
   14878:	66 ba c9 03                                     	mov    dx,0x3c9
   1487c:	b0 00                                           	mov    al,0x0
   1487e:	ee                                              	out    dx,al
   1487f:	b0 3f                                           	mov    al,0x3f
   14881:	ee                                              	out    dx,al
   14882:	b0 00                                           	mov    al,0x0
   14884:	ee                                              	out    dx,al
   14885:	66 5a                                           	pop    dx
   14887:	66 58                                           	pop    ax
   14889:	33 f6                                           	xor    esi,esi
   1488b:	b9 64 00 00 00                                  	mov    ecx,0x64
   14890:	f3 ad                                           	rep lods eax,DWORD PTR ds:[esi]
   14892:	66 50                                           	push   ax
   14894:	66 52                                           	push   dx
   14896:	66 ba c8 03                                     	mov    dx,0x3c8
   1489a:	b0 00                                           	mov    al,0x0
   1489c:	ee                                              	out    dx,al
   1489d:	66 ba c9 03                                     	mov    dx,0x3c9
   148a1:	b0 00                                           	mov    al,0x0
   148a3:	ee                                              	out    dx,al
   148a4:	b0 00                                           	mov    al,0x0
   148a6:	ee                                              	out    dx,al
   148a7:	b0 3f                                           	mov    al,0x3f
   148a9:	ee                                              	out    dx,al
   148aa:	66 5a                                           	pop    dx
   148ac:	66 58                                           	pop    ax
   148ae:	33 f6                                           	xor    esi,esi
   148b0:	b9 64 00 00 00                                  	mov    ecx,0x64
   148b5:	f3 ad                                           	rep lods eax,DWORD PTR ds:[esi]
   148b7:	eb 8f                                           	jmp    0x14848

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

00022c65 <.data+0x22c65>:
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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

00022db1 <.data+0x22db1>:
   22db1:	50                                              	push   eax
   22db2:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   22db9:	74 1d                                           	je     0x22dd8
   22dbb:	80 3d 7b 13 03 00 ff                            	cmp    BYTE PTR ds:0x3137b,0xff
   22dc2:	74 14                                           	je     0x22dd8
   22dc4:	0f b6 05 7b 13 03 00                            	movzx  eax,BYTE PTR ds:0x3137b
   22dcb:	ff 24 85 ad 13 03 00                            	jmp    DWORD PTR [eax*4+0x313ad]
   22dd2:	87 db                                           	xchg   ebx,ebx
   22dd4:	00 00                                           	add    BYTE PTR [eax],al
   22dd6:	00 00                                           	add    BYTE PTR [eax],al
   22dd8:	60                                              	pusha
   22dd9:	9c                                              	pushf
   22dda:	80 3d 22 00 01 00 00                            	cmp    BYTE PTR ds:0x10022,0x0
   22de1:	74 0e                                           	je     0x22df1
   22de3:	66 83 3d 43 2f 03 00 01                         	cmp    WORD PTR ds:0x32f43,0x1
   22deb:	0f 84 23 01 00 00                               	je     0x22f14
   22df1:	83 3d d4 2d 03 00 00                            	cmp    DWORD PTR ds:0x32dd4,0x0
   22df8:	75 17                                           	jne    0x22e11
   22dfa:	66 ba da 03                                     	mov    dx,0x3da
   22dfe:	ec                                              	in     al,dx
   22dff:	83 e0 08                                        	and    eax,0x8
   22e02:	48                                              	dec    eax
   22e03:	f7 d8                                           	neg    eax
   22e05:	66 01 05 10 45 02 00                            	add    WORD PTR ds:0x24510,ax
   22e0c:	ec                                              	in     al,dx
   22e0d:	a8 08                                           	test   al,0x8
   22e0f:	74 fb                                           	je     0x22e0c
   22e11:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   22e18:	74 09                                           	je     0x22e23
   22e1a:	80 3d 7b 13 03 00 ff                            	cmp    BYTE PTR ds:0x3137b,0xff
   22e21:	75 1c                                           	jne    0x22e3f
   22e23:	66 a1 10 45 02 00                               	mov    ax,ds:0x24510
   22e29:	80 3d 22 00 01 00 00                            	cmp    BYTE PTR ds:0x10022,0x0
   22e30:	74 07                                           	je     0x22e39
   22e32:	66 2b 05 45 2f 03 00                            	sub    ax,WORD PTR ds:0x32f45
   22e39:	e6 40                                           	out    0x40,al
   22e3b:	8a c4                                           	mov    al,ah
   22e3d:	e6 40                                           	out    0x40,al
   22e3f:	e4 60                                           	in     al,0x60
   22e41:	80 3d 24 08 01 00 00                            	cmp    BYTE PTR ds:0x10824,0x0
   22e48:	74 1d                                           	je     0x22e67
   22e4a:	80 3d 24 08 01 00 01                            	cmp    BYTE PTR ds:0x10824,0x1
   22e51:	74 21                                           	je     0x22e74
   22e53:	80 3d 24 08 01 00 02                            	cmp    BYTE PTR ds:0x10824,0x2
   22e5a:	74 25                                           	je     0x22e81
   22e5c:	80 3d 24 08 01 00 03                            	cmp    BYTE PTR ds:0x10824,0x3
   22e63:	74 29                                           	je     0x22e8e
   22e65:	eb 27                                           	jmp    0x22e8e
   22e67:	3c e0                                           	cmp    al,0xe0
   22e69:	75 23                                           	jne    0x22e8e
   22e6b:	c6 05 24 08 01 00 01                            	mov    BYTE PTR ds:0x10824,0x1
   22e72:	eb 38                                           	jmp    0x22eac
   22e74:	3c 2a                                           	cmp    al,0x2a
   22e76:	75 16                                           	jne    0x22e8e
   22e78:	c6 05 24 08 01 00 02                            	mov    BYTE PTR ds:0x10824,0x2
   22e7f:	eb 2b                                           	jmp    0x22eac
   22e81:	3c e0                                           	cmp    al,0xe0
   22e83:	75 09                                           	jne    0x22e8e
   22e85:	c6 05 24 08 01 00 03                            	mov    BYTE PTR ds:0x10824,0x3
   22e8c:	eb 1e                                           	jmp    0x22eac
   22e8e:	c6 05 24 08 01 00 00                            	mov    BYTE PTR ds:0x10824,0x0
   22e95:	a2 18 45 02 00                                  	mov    ds:0x24518,al
   22e9a:	0f b6 d8                                        	movzx  ebx,al
   22e9d:	80 e3 7f                                        	and    bl,0x7f
   22ea0:	24 80                                           	and    al,0x80
   22ea2:	b4 80                                           	mov    ah,0x80
   22ea4:	2a e0                                           	sub    ah,al
   22ea6:	88 a3 02 09 01 00                               	mov    BYTE PTR [ebx+0x10902],ah
   22eac:	e8 a7 ef ff ff                                  	call   0x21e58
   22eb1:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   22eb8:	74 05                                           	je     0x22ebf
   22eba:	e8 16 e5 ff ff                                  	call   0x213d5
   22ebf:	80 3d 22 00 01 00 00                            	cmp    BYTE PTR ds:0x10022,0x0
   22ec6:	74 09                                           	je     0x22ed1
   22ec8:	c6 05 43 2f 03 00 01                            	mov    BYTE PTR ds:0x32f43,0x1
   22ecf:	eb 10                                           	jmp    0x22ee1
   22ed1:	83 3d d4 2d 03 00 01                            	cmp    DWORD PTR ds:0x32dd4,0x1
   22ed8:	74 07                                           	je     0x22ee1
   22eda:	66 ff 05 1a 45 02 00                            	inc    WORD PTR ds:0x2451a
   22ee1:	e8 5d d1 fd ff                                  	call   0x43
   22ee6:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   22eed:	74 05                                           	je     0x22ef4
   22eef:	e8 97 e8 ff ff                                  	call   0x2178b
   22ef4:	66 a1 10 45 02 00                               	mov    ax,ds:0x24510
   22efa:	66 01 05 08 45 02 00                            	add    WORD PTR ds:0x24508,ax
   22f01:	73 09                                           	jae    0x22f0c
   22f03:	9d                                              	popf
   22f04:	61                                              	popa
   22f05:	58                                              	pop    eax
   22f06:	ff 2d 0a 45 02 00                               	jmp    FWORD PTR ds:0x2450a
   22f0c:	b0 20                                           	mov    al,0x20
   22f0e:	e6 20                                           	out    0x20,al
   22f10:	9d                                              	popf
   22f11:	61                                              	popa
   22f12:	58                                              	pop    eax
   22f13:	cf                                              	iret
   22f14:	83 3d d4 2d 03 00 01                            	cmp    DWORD PTR ds:0x32dd4,0x1
   22f1b:	74 07                                           	je     0x22f24
   22f1d:	66 ff 05 1a 45 02 00                            	inc    WORD PTR ds:0x2451a
   22f24:	c6 05 43 2f 03 00 00                            	mov    BYTE PTR ds:0x32f43,0x0
   22f2b:	66 a1 45 2f 03 00                               	mov    ax,ds:0x32f45
   22f31:	66 2d 32 00                                     	sub    ax,0x32
   22f35:	e6 40                                           	out    0x40,al
   22f37:	8a c4                                           	mov    al,ah
   22f39:	e6 40                                           	out    0x40,al
   22f3b:	b0 20                                           	mov    al,0x20
   22f3d:	e6 20                                           	out    0x20,al
   22f3f:	9d                                              	popf
   22f40:	61                                              	popa
   22f41:	58                                              	pop    eax
   22f42:	cf                                              	iret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0002359b <.data+0x2359b>:
   2359b:	60                                              	pusha
   2359c:	e8 aa ff ff ff                                  	call   0x2354b
   235a1:	ba 1d 31 03 00                                  	mov    edx,0x3311d
   235a6:	e8 3f d3 fd ff                                  	call   0x8ea
   235ab:	72 1b                                           	jb     0x235c8
   235ad:	e8 50 cf fd ff                                  	call   0x502
   235b2:	72 14                                           	jb     0x235c8
   235b4:	ba d9 30 03 00                                  	mov    edx,0x330d9
   235b9:	b9 44 00 00 00                                  	mov    ecx,0x44
   235be:	e8 f1 cf fd ff                                  	call   0x5b4
   235c3:	e8 99 cf fd ff                                  	call   0x561
   235c8:	c7 05 cc 1c 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x31ccc,0x0
   235d2:	80 3d ec 30 03 00 01                            	cmp    BYTE PTR ds:0x330ec,0x1
   235d9:	75 0d                                           	jne    0x235e8
   235db:	e4 21                                           	in     al,0x21
   235dd:	66 50                                           	push   ax
   235df:	e8 24 e7 ff ff                                  	call   0x21d08
   235e4:	66 58                                           	pop    ax
   235e6:	e6 21                                           	out    0x21,al
   235e8:	8b 15 3b 33 03 00                               	mov    edx,DWORD PTR ds:0x3333b
   235ee:	e8 09 ff ff ff                                  	call   0x234fc
   235f3:	0f 82 ca 01 00 00                               	jb     0x237c3
   235f9:	a0 e3 30 03 00                                  	mov    al,ds:0x330e3
   235fe:	a2 b6 23 03 00                                  	mov    ds:0x323b6,al
   23603:	a0 e6 30 03 00                                  	mov    al,ds:0x330e6
   23608:	a2 3d 00 01 00                                  	mov    ds:0x1003d,al
   2360d:	a0 e7 30 03 00                                  	mov    al,ds:0x330e7
   23612:	a2 3e 00 01 00                                  	mov    ds:0x1003e,al
   23617:	a0 e8 30 03 00                                  	mov    al,ds:0x330e8
   2361c:	a2 3f 00 01 00                                  	mov    ds:0x1003f,al
   23621:	a0 e9 30 03 00                                  	mov    al,ds:0x330e9
   23626:	a2 40 00 01 00                                  	mov    ds:0x10040,al
   2362b:	a0 ea 30 03 00                                  	mov    al,ds:0x330ea
   23630:	a2 41 00 01 00                                  	mov    ds:0x10041,al
   23635:	a0 eb 30 03 00                                  	mov    al,ds:0x330eb
   2363a:	a2 42 00 01 00                                  	mov    ds:0x10042,al
   2363f:	83 3d cc 1c 03 00 01                            	cmp    DWORD PTR ds:0x31ccc,0x1
   23646:	0f 85 84 00 00 00                               	jne    0x236d0
   2364c:	c6 05 61 13 03 00 00                            	mov    BYTE PTR ds:0x31361,0x0
   23653:	a0 ee 30 03 00                                  	mov    al,ds:0x330ee
   23658:	a2 fc 1c 03 00                                  	mov    ds:0x31cfc,al
   2365d:	a0 ef 30 03 00                                  	mov    al,ds:0x330ef
   23662:	a2 fd 1c 03 00                                  	mov    ds:0x31cfd,al
   23667:	a0 f0 30 03 00                                  	mov    al,ds:0x330f0
   2366c:	a2 fe 1c 03 00                                  	mov    ds:0x31cfe,al
   23671:	a0 f1 30 03 00                                  	mov    al,ds:0x330f1
   23676:	a2 ff 1c 03 00                                  	mov    ds:0x31cff,al
   2367b:	a0 f2 30 03 00                                  	mov    al,ds:0x330f2
   23680:	a2 00 1d 03 00                                  	mov    ds:0x31d00,al
   23685:	a0 f3 30 03 00                                  	mov    al,ds:0x330f3
   2368a:	a2 01 1d 03 00                                  	mov    ds:0x31d01,al
   2368f:	a0 f4 30 03 00                                  	mov    al,ds:0x330f4
   23694:	a2 02 1d 03 00                                  	mov    ds:0x31d02,al
   23699:	a0 f5 30 03 00                                  	mov    al,ds:0x330f5
   2369e:	a2 03 1d 03 00                                  	mov    ds:0x31d03,al
   236a3:	a0 f6 30 03 00                                  	mov    al,ds:0x330f6
   236a8:	a2 04 1d 03 00                                  	mov    ds:0x31d04,al
   236ad:	a0 f7 30 03 00                                  	mov    al,ds:0x330f7
   236b2:	a2 05 1d 03 00                                  	mov    ds:0x31d05,al
   236b7:	a0 f8 30 03 00                                  	mov    al,ds:0x330f8
   236bc:	a2 06 1d 03 00                                  	mov    ds:0x31d06,al
   236c1:	a0 f9 30 03 00                                  	mov    al,ds:0x330f9
   236c6:	a2 07 1d 03 00                                  	mov    ds:0x31d07,al
   236cb:	e9 a2 00 00 00                                  	jmp    0x23772
   236d0:	a0 ed 30 03 00                                  	mov    al,ds:0x330ed
   236d5:	a2 61 13 03 00                                  	mov    ds:0x31361,al
   236da:	a0 ee 30 03 00                                  	mov    al,ds:0x330ee
   236df:	a2 63 13 03 00                                  	mov    ds:0x31363,al
   236e4:	a0 ef 30 03 00                                  	mov    al,ds:0x330ef
   236e9:	a2 65 13 03 00                                  	mov    ds:0x31365,al
   236ee:	a0 f0 30 03 00                                  	mov    al,ds:0x330f0
   236f3:	a2 67 13 03 00                                  	mov    ds:0x31367,al
   236f8:	a0 f1 30 03 00                                  	mov    al,ds:0x330f1
   236fd:	a2 69 13 03 00                                  	mov    ds:0x31369,al
   23702:	a0 f2 30 03 00                                  	mov    al,ds:0x330f2
   23707:	a2 6b 13 03 00                                  	mov    ds:0x3136b,al
   2370c:	a0 f3 30 03 00                                  	mov    al,ds:0x330f3
   23711:	a2 6d 13 03 00                                  	mov    ds:0x3136d,al
   23716:	a0 f4 30 03 00                                  	mov    al,ds:0x330f4
   2371b:	a2 6f 13 03 00                                  	mov    ds:0x3136f,al
   23720:	a0 f5 30 03 00                                  	mov    al,ds:0x330f5
   23725:	a2 71 13 03 00                                  	mov    ds:0x31371,al
   2372a:	66 a1 fa 30 03 00                               	mov    ax,ds:0x330fa
   23730:	66 a3 97 13 03 00                               	mov    ds:0x31397,ax
   23736:	66 a1 fc 30 03 00                               	mov    ax,ds:0x330fc
   2373c:	66 a3 9d 13 03 00                               	mov    ds:0x3139d,ax
   23742:	66 a1 fe 30 03 00                               	mov    ax,ds:0x330fe
   23748:	66 a3 99 13 03 00                               	mov    ds:0x31399,ax
   2374e:	66 a1 00 31 03 00                               	mov    ax,ds:0x33100
   23754:	66 a3 9f 13 03 00                               	mov    ds:0x3139f,ax
   2375a:	66 a1 02 31 03 00                               	mov    ax,ds:0x33102
   23760:	66 a3 9b 13 03 00                               	mov    ds:0x3139b,ax
   23766:	66 a1 04 31 03 00                               	mov    ax,ds:0x33104
   2376c:	66 a3 a1 13 03 00                               	mov    ds:0x313a1,ax
   23772:	a0 14 31 03 00                                  	mov    al,ds:0x33114
   23777:	a2 22 00 01 00                                  	mov    ds:0x10022,al
   2377c:	a0 15 31 03 00                                  	mov    al,ds:0x33115
   23781:	a2 23 00 01 00                                  	mov    ds:0x10023,al
   23786:	0f b6 05 16 31 03 00                            	movzx  eax,BYTE PTR ds:0x33116
   2378d:	a3 24 00 01 00                                  	mov    ds:0x10024,eax
   23792:	a0 17 31 03 00                                  	mov    al,ds:0x33117
   23797:	a2 28 00 01 00                                  	mov    ds:0x10028,al
   2379c:	0f b6 05 18 31 03 00                            	movzx  eax,BYTE PTR ds:0x33118
   237a3:	a3 29 00 01 00                                  	mov    ds:0x10029,eax
   237a8:	0f b6 05 19 31 03 00                            	movzx  eax,BYTE PTR ds:0x33119
   237af:	a3 2d 00 01 00                                  	mov    ds:0x1002d,eax
   237b4:	0f b6 05 1a 31 03 00                            	movzx  eax,BYTE PTR ds:0x3311a
   237bb:	a3 20 45 02 00                                  	mov    ds:0x24520,eax
   237c0:	61                                              	popa
   237c1:	f8                                              	clc
   237c2:	c3                                              	ret
   237c3:	61                                              	popa
   237c4:	f9                                              	stc
   237c5:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

000237c6 <.data+0x237c6>:
   237c6:	60                                              	pusha
   237c7:	80 3d 22 00 01 00 00                            	cmp    BYTE PTR ds:0x10022,0x0
   237ce:	74 4b                                           	je     0x2381b
   237d0:	66 a1 10 45 02 00                               	mov    ax,ds:0x24510
   237d6:	66 d1 e8                                        	shr    ax,1
   237d9:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   237e0:	74 16                                           	je     0x237f8
   237e2:	66 3b 05 a9 13 03 00                            	cmp    ax,WORD PTR ds:0x313a9
   237e9:	73 0d                                           	jae    0x237f8
   237eb:	66 a1 10 45 02 00                               	mov    ax,ds:0x24510
   237f1:	66 2b 05 a9 13 03 00                            	sub    ax,WORD PTR ds:0x313a9
   237f8:	0f b7 c0                                        	movzx  eax,ax
   237fb:	8b c8                                           	mov    ecx,eax
   237fd:	8b 1d fa 33 03 00                               	mov    ebx,DWORD PTR ds:0x333fa
   23803:	81 eb 00 00 01 00                               	sub    ebx,0x10000
   23809:	f7 eb                                           	imul   ebx
   2380b:	bb 00 38 0d 00                                  	mov    ebx,0xd3800
   23810:	f7 f3                                           	div    ebx
   23812:	2b c8                                           	sub    ecx,eax
   23814:	66 89 0d 45 2f 03 00                            	mov    WORD PTR ds:0x32f45,cx
   2381b:	61                                              	popa
   2381c:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0002430f <.data+0x2430f>:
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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0004492d <.data+0x4492d>:
   4492d:	60                                              	pusha
   4492e:	ba ea 48 05 00                                  	mov    edx,0x548ea
   44933:	e8 ca bb fb ff                                  	call   0x502
   44938:	e8 36 bc fb ff                                  	call   0x573
   4493d:	8b c8                                           	mov    ecx,eax
   4493f:	8b 15 44 00 01 00                               	mov    edx,DWORD PTR ds:0x10044
   44945:	89 15 56 45 03 00                               	mov    DWORD PTR ds:0x34556,edx
   4494b:	e8 64 bc fb ff                                  	call   0x5b4
   44950:	01 05 44 00 01 00                               	add    DWORD PTR ds:0x10044,eax
   44956:	e8 06 bc fb ff                                  	call   0x561
   4495b:	a1 56 45 03 00                                  	mov    eax,ds:0x34556
   44960:	05 20 03 00 00                                  	add    eax,0x320
   44965:	b9 00 00 00 00                                  	mov    ecx,0x0
   4496a:	89 04 8d fd 48 05 00                            	mov    DWORD PTR [ecx*4+0x548fd],eax
   44971:	05 00 01 00 00                                  	add    eax,0x100
   44976:	41                                              	inc    ecx
   44977:	83 f9 08                                        	cmp    ecx,0x8
   4497a:	7c ee                                           	jl     0x4496a
   4497c:	a3 1d 49 05 00                                  	mov    ds:0x5491d,eax
   44981:	a3 21 49 05 00                                  	mov    ds:0x54921,eax
   44986:	a3 25 49 05 00                                  	mov    ds:0x54925,eax
   4498b:	05 00 01 00 00                                  	add    eax,0x100
   44990:	a3 29 49 05 00                                  	mov    ds:0x54929,eax
   44995:	05 00 01 00 00                                  	add    eax,0x100
   4499a:	a3 d4 4b 05 00                                  	mov    ds:0x54bd4,eax
   4499f:	05 00 02 00 00                                  	add    eax,0x200
   449a4:	a3 d8 4b 05 00                                  	mov    ds:0x54bd8,eax
   449a9:	61                                              	popa
   449aa:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

00045bca <.data+0x45bca>:
   45bca:	c7 05 98 85 05 00 bc 85 05 00                   	mov    DWORD PTR ds:0x58598,0x585bc
   45bd4:	c7 05 7c 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d7c,0x55d8c
   45bde:	c7 05 80 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d80,0x55d8c
   45be8:	c7 05 84 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d84,0x55d8c
   45bf2:	c7 05 88 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d88,0x55d8c
   45bfc:	ba 1d 5c 05 00                                  	mov    edx,0x55c1d
   45c01:	e8 fc a8 fb ff                                  	call   0x502
   45c06:	e8 68 a9 fb ff                                  	call   0x573
   45c0b:	8b c8                                           	mov    ecx,eax
   45c0d:	ba 78 62 05 00                                  	mov    edx,0x56278
   45c12:	e8 9d a9 fb ff                                  	call   0x5b4
   45c17:	e8 45 a9 fb ff                                  	call   0x561
   45c1c:	c3                                              	ret

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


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

build/hiscore/score-coverage-delivery/reference-image.bin:     file format binary


Disassembly of section .data:

0004e701 <.data+0x4e701>:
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
