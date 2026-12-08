
build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00000697 <.data+0x697>:
     697:	66 50                	push   ax
     699:	66 52                	push   dx
     69b:	66 ba da 03          	mov    dx,0x3da
     69f:	ec                   	in     al,dx
     6a0:	eb 00                	jmp    0x6a2
     6a2:	a8 08                	test   al,0x8
     6a4:	74 07                	je     0x6ad
     6a6:	ec                   	in     al,dx
     6a7:	eb 00                	jmp    0x6a9
     6a9:	a8 08                	test   al,0x8
     6ab:	74 f9                	je     0x6a6
     6ad:	ec                   	in     al,dx
     6ae:	eb 00                	jmp    0x6b0
     6b0:	a8 08                	test   al,0x8
     6b2:	74 f9                	je     0x6ad
     6b4:	66 5a                	pop    dx
     6b6:	66 58                	pop    ax
     6b8:	c3                   	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022075 <.data+0x22075>:
   22075:	e9 c6 c6 02 00       	jmp    0x4e740
   2207a:	73 0b                	jae    0x22087
   2207c:	c7 05 75 2b 03 00 19 	mov    DWORD PTR ds:0x32b75,0x19
   22083:	00 00 00
   22086:	c3                   	ret
   22087:	e8 c6 03 00 00       	call   0x22452
   2208c:	e8 d2 00 00 00       	call   0x22163
   22091:	c3                   	ret
   22092:	e9 12 c7 02 00       	jmp    0x4e7a9
   22097:	c3                   	ret
   22098:	c3                   	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022be1 <.data+0x22be1>:
   22be1:	fb                   	sti
   22be2:	e4 21                	in     al,0x21
   22be4:	66 50                	push   ax
   22be6:	c7 05 03 21 03 00 00 	mov    DWORD PTR ds:0x32103,0x0
   22bed:	00 00 00
   22bf0:	e8 a7 ba 02 00       	call   0x4e69c
   22bf5:	e8 0d da fd ff       	call   0x607
   22bfa:	66 58                	pop    ax
   22bfc:	e6 21                	out    0x21,al
   22bfe:	c6 05 7b 13 03 00 ff 	mov    BYTE PTR ds:0x3137b,0xff
   22c05:	e4 21                	in     al,0x21
   22c07:	0c 02                	or     al,0x2
   22c09:	e6 21                	out    0x21,al
   22c0b:	e4 a1                	in     al,0xa1
   22c0d:	0c 10                	or     al,0x10
   22c0f:	e6 a1                	out    0xa1,al
   22c11:	e8 e8 07 00 00       	call   0x233fe
   22c16:	83 3d 03 21 03 00 00 	cmp    DWORD PTR ds:0x32103,0x0
   22c1d:	74 31                	je     0x22c50
   22c1f:	e8 74 f4 ff ff       	call   0x22098
   22c24:	83 3d 75 2b 03 00 14 	cmp    DWORD PTR ds:0x32b75,0x14
   22c2b:	7d 10                	jge    0x22c3d
   22c2d:	e8 43 f4 ff ff       	call   0x22075
   22c32:	83 3d 75 2b 03 00 14 	cmp    DWORD PTR ds:0x32b75,0x14
   22c39:	7d 02                	jge    0x22c3d
   22c3b:	eb 13                	jmp    0x22c50
   22c3d:	c6 05 f1 2c 03 00 01 	mov    BYTE PTR ds:0x32cf1,0x1
   22c44:	c6 05 ef 2c 03 00 00 	mov    BYTE PTR ds:0x32cef,0x0
   22c4b:	e9 a7 00 00 00       	jmp    0x22cf7
   22c50:	80 3d 4d 24 03 00 13 	cmp    BYTE PTR ds:0x3244d,0x13
   22c57:	eb 0c                	jmp    0x22c65
   22c59:	c7 05 75 2b 03 00 19 	mov    DWORD PTR ds:0x32b75,0x19
   22c60:	00 00 00
   22c63:	eb d8                	jmp    0x22c3d
   22c65:	c7 05 db 2f 03 00 00 	mov    DWORD PTR ds:0x32fdb,0x0
   22c6c:	00 00 00
   22c6f:	e8 6c da fd ff       	call   0x6e0
   22c74:	80 3d 61 13 03 00 00 	cmp    BYTE PTR ds:0x31361,0x0
   22c7b:	74 0a                	je     0x22c87
   22c7d:	e8 0b dc fd ff       	call   0x88d
   22c82:	e8 8e e9 ff ff       	call   0x21615
   22c87:	e8 3a 0b 00 00       	call   0x237c6
   22c8c:	0f b7 05 1a 45 02 00 	movzx  eax,WORD PTR ds:0x2451a
   22c93:	66 3b 05 1a 45 02 00 	cmp    ax,WORD PTR ds:0x2451a
   22c9a:	74 f7                	je     0x22c93
   22c9c:	66 c7 05 1a 45 02 00 	mov    WORD PTR ds:0x2451a,0x0
   22ca3:	00 00
   22ca5:	0f b7 05 1a 45 02 00 	movzx  eax,WORD PTR ds:0x2451a
   22cac:	66 3b 05 1a 45 02 00 	cmp    ax,WORD PTR ds:0x2451a
   22cb3:	74 f7                	je     0x22cac
   22cb5:	66 c7 05 1a 45 02 00 	mov    WORD PTR ds:0x2451a,0x0
   22cbc:	00 00
   22cbe:	c7 05 35 00 01 00 00 	mov    DWORD PTR ds:0x10035,0x0
   22cc5:	00 00 00
   22cc8:	83 3d 39 00 01 00 00 	cmp    DWORD PTR ds:0x10039,0x0
   22ccf:	75 0a                	jne    0x22cdb
   22cd1:	e8 b7 db fd ff       	call   0x88d
   22cd6:	e8 bb ba 02 00       	call   0x4e796
   22cdb:	80 3d f1 2c 03 00 01 	cmp    BYTE PTR ds:0x32cf1,0x1
   22ce2:	74 0e                	je     0x22cf2
   22ce4:	80 3d ef 2c 03 00 01 	cmp    BYTE PTR ds:0x32cef,0x1
   22ceb:	74 05                	je     0x22cf2
   22ced:	eb d9                	jmp    0x22cc8

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022cf2 <.data+0x22cf2>:
   22cf2:	e8 35 da fd ff       	call   0x72c
   22cf7:	83 3d 75 2b 03 00 14 	cmp    DWORD PTR ds:0x32b75,0x14
   22cfe:	74 1d                	je     0x22d1d
   22d00:	83 3d 03 21 03 00 00 	cmp    DWORD PTR ds:0x32103,0x0
   22d07:	74 14                	je     0x22d1d
   22d09:	e8 79 00 00 00       	call   0x22d87
   22d0e:	e8 7f f3 ff ff       	call   0x22092
   22d13:	e8 e1 f5 ff ff       	call   0x222f9
   22d18:	e8 db f3 ff ff       	call   0x220f8
   22d1d:	80 3d ef 2c 03 00 01 	cmp    BYTE PTR ds:0x32cef,0x1
   22d24:	75 0c                	jne    0x22d32
   22d26:	c6 05 ef 2c 03 00 00 	mov    BYTE PTR ds:0x32cef,0x0
   22d2d:	e9 af fe ff ff       	jmp    0x22be1
   22d32:	83 3d 75 2b 03 00 14 	cmp    DWORD PTR ds:0x32b75,0x14
   22d39:	7d 0a                	jge    0x22d45
   22d3b:	c7 05 75 2b 03 00 00 	mov    DWORD PTR ds:0x32b75,0x0
   22d42:	00 00 00
   22d45:	fb                   	sti
   22d46:	b0 00                	mov    al,0x0
   22d48:	e6 21                	out    0x21,al
   22d4a:	e8 b1 d8 fd ff       	call   0x600
   22d4f:	e8 19 d9 fd ff       	call   0x66d
   22d54:	e8 e4 f0 ff ff       	call   0x21e3d
   22d59:	e8 75 d7 fd ff       	call   0x4d3
   22d5e:	a1 75 2b 03 00       	mov    eax,ds:0x32b75
   22d63:	8b 14 85 bc 27 03 00 	mov    edx,DWORD PTR [eax*4+0x327bc]
   22d6a:	83 f8 00             	cmp    eax,0x0
   22d6d:	0f 84 89 d8 fd ff    	je     0x5fc
   22d73:	66 50                	push   ax
   22d75:	66 b8 03 00          	mov    ax,0x3
   22d79:	cd 10                	int    0x10
   22d7b:	e8 4b db fd ff       	call   0x8cb
   22d80:	66 58                	pop    ax
   22d82:	e9 75 d8 fd ff       	jmp    0x5fc
   22d87:	0f b6 0d b6 23 03 00 	movzx  ecx,BYTE PTR ds:0x323b6
   22d8e:	51                   	push   ecx
   22d8f:	51                   	push   ecx
   22d90:	e8 02 d9 fd ff       	call   0x697
   22d95:	88 0d b6 23 03 00    	mov    BYTE PTR ds:0x323b6,cl
   22d9b:	e8 59 f5 ff ff       	call   0x222f9
   22da0:	59                   	pop    ecx
   22da1:	83 e9 03             	sub    ecx,0x3
   22da4:	83 f9 00             	cmp    ecx,0x0
   22da7:	7d e6                	jge    0x22d8f
   22da9:	59                   	pop    ecx
   22daa:	88 0d b6 23 03 00    	mov    BYTE PTR ds:0x323b6,cl
   22db0:	c3                   	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

0004e740 <.data+0x4e740>:
   4e740:	9c                   	pushf
   4e741:	60                   	pusha
   4e742:	06                   	push   es
   4e743:	1e                   	push   ds
   4e744:	07                   	pop    es
   4e745:	fc                   	cld
   4e746:	e8 00 00 00 00       	call   0x4e74b
   4e74b:	5d                   	pop    ebp
   4e74c:	81 ed 4b e7 04 00    	sub    ebp,0x4e74b
   4e752:	0f b6 85 b6 23 02 00 	movzx  eax,BYTE PTR [ebp+0x223b6]
   4e759:	50                   	push   eax
   4e75a:	6a 00                	push   0x0
   4e75c:	6a 00                	push   0x0
   4e75e:	ff b5 03 21 02 00    	push   DWORD PTR [ebp+0x22103]
   4e764:	e8 e7 03 00 00       	call   0x4eb50
   4e769:	83 c4 10             	add    esp,0x10
   4e76c:	07                   	pop    es
   4e76d:	61                   	popa
   4e76e:	9d                   	popf
   4e76f:	c3                   	ret
   4e770:	9c                   	pushf
   4e771:	60                   	pusha
   4e772:	06                   	push   es
   4e773:	1e                   	push   ds
   4e774:	07                   	pop    es
   4e775:	fc                   	cld
   4e776:	e8 00 00 00 00       	call   0x4e77b
   4e77b:	5d                   	pop    ebp
   4e77c:	81 ed 7b e7 04 00    	sub    ebp,0x4e77b
   4e782:	0f b6 85 b6 23 02 00 	movzx  eax,BYTE PTR [ebp+0x223b6]
   4e789:	50                   	push   eax
   4e78a:	e8 93 06 00 00       	call   0x4ee22
   4e78f:	83 c4 04             	add    esp,0x4
   4e792:	07                   	pop    es
   4e793:	61                   	popa
   4e794:	9d                   	popf
   4e795:	c3                   	ret
   4e796:	9c                   	pushf
   4e797:	60                   	pusha
   4e798:	06                   	push   es
   4e799:	1e                   	push   ds
   4e79a:	07                   	pop    es
   4e79b:	fc                   	cld
   4e79c:	e8 2b 06 00 00       	call   0x4edcc
   4e7a1:	07                   	pop    es
   4e7a2:	61                   	popa
   4e7a3:	9d                   	popf
   4e7a4:	e9 58 ff ff ff       	jmp    0x4e701
   4e7a9:	9c                   	pushf
   4e7aa:	60                   	pusha
   4e7ab:	06                   	push   es
   4e7ac:	1e                   	push   ds
   4e7ad:	07                   	pop    es
   4e7ae:	fc                   	cld
   4e7af:	e8 47 03 00 00       	call   0x4eafb
   4e7b4:	07                   	pop    es
   4e7b5:	61                   	popa
   4e7b6:	9d                   	popf
   4e7b7:	c3                   	ret
   4e7b8:	9c                   	pushf
   4e7b9:	60                   	pusha
   4e7ba:	06                   	push   es
   4e7bb:	1e                   	push   ds
   4e7bc:	07                   	pop    es
   4e7bd:	fc                   	cld
   4e7be:	e8 37 06 00 00       	call   0x4edfa
   4e7c3:	07                   	pop    es
   4e7c4:	61                   	popa
   4e7c5:	9d                   	popf
   4e7c6:	c3                   	ret
   4e7c7:	9c                   	pushf
   4e7c8:	60                   	pusha
   4e7c9:	06                   	push   es
   4e7ca:	1e                   	push   ds
   4e7cb:	07                   	pop    es
   4e7cc:	fc                   	cld
   4e7cd:	e8 3d 06 00 00       	call   0x4ee0f
   4e7d2:	07                   	pop    es
   4e7d3:	61                   	popa
   4e7d4:	9d                   	popf
   4e7d5:	c3                   	ret
   4e7d6:	55                   	push   ebp
   4e7d7:	89 e5                	mov    ebp,esp
