
build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

000006e0 <.data+0x6e0>:
     6e0:	66 b8 00 09                                     	mov    ax,0x900
     6e4:	cd 31                                           	int    0x31
     6e6:	66 50                                           	push   ax
     6e8:	32 db                                           	xor    bl,bl
     6ea:	e8 e9 fe ff ff                                  	call   0x5d8
     6ef:	66 89 0d 0e 45 02 00                            	mov    WORD PTR ds:0x2450e,cx
     6f6:	89 15 0a 45 02 00                               	mov    DWORD PTR ds:0x2450a,edx
     6fc:	32 db                                           	xor    bl,bl
     6fe:	33 c9                                           	xor    ecx,ecx
     700:	66 8c c9                                        	mov    cx,cs
     703:	ba b1 2d 03 00                                  	mov    edx,0x32db1
     708:	e8 dd fe ff ff                                  	call   0x5ea
     70d:	b0 30                                           	mov    al,0x30
     70f:	e6 43                                           	out    0x43,al
     711:	b0 00                                           	mov    al,0x0
     713:	e6 40                                           	out    0x40,al
     715:	b0 41                                           	mov    al,0x41
     717:	e6 40                                           	out    0x40,al
     719:	e8 39 00 00 00                                  	call   0x757
     71e:	e4 21                                           	in     al,0x21
     720:	66 0f ba f0 00                                  	btr    ax,0x0
     725:	e6 21                                           	out    0x21,al
     727:	66 58                                           	pop    ax
     729:	cd 31                                           	int    0x31
     72b:	c3                                              	ret
     72c:	66 b8 00 09                                     	mov    ax,0x900
     730:	cd 31                                           	int    0x31
     732:	66 50                                           	push   ax
     734:	32 db                                           	xor    bl,bl
     736:	66 8b 0d 0e 45 02 00                            	mov    cx,WORD PTR ds:0x2450e
     73d:	8b 15 0a 45 02 00                               	mov    edx,DWORD PTR ds:0x2450a
     743:	e8 a2 fe ff ff                                  	call   0x5ea
     748:	b0 36                                           	mov    al,0x36
     74a:	e6 43                                           	out    0x43,al
     74c:	32 c0                                           	xor    al,al
     74e:	e6 40                                           	out    0x40,al
     750:	e6 40                                           	out    0x40,al
     752:	66 58                                           	pop    ax
     754:	cd 31                                           	int    0x31
     756:	c3                                              	ret
     757:	66 b8 00 09                                     	mov    ax,0x900
     75b:	cd 31                                           	int    0x31
     75d:	66 50                                           	push   ax
     75f:	b0 30                                           	mov    al,0x30
     761:	e6 43                                           	out    0x43,al
     763:	66 ba da 03                                     	mov    dx,0x3da
     767:	ec                                              	in     al,dx
     768:	a8 08                                           	test   al,0x8
     76a:	75 fb                                           	jne    0x767
     76c:	ec                                              	in     al,dx
     76d:	a8 08                                           	test   al,0x8
     76f:	74 fb                                           	je     0x76c
     771:	32 c0                                           	xor    al,al
     773:	e6 40                                           	out    0x40,al
     775:	e6 40                                           	out    0x40,al
     777:	ec                                              	in     al,dx
     778:	a8 08                                           	test   al,0x8
     77a:	75 fb                                           	jne    0x777
     77c:	ec                                              	in     al,dx
     77d:	a8 08                                           	test   al,0x8
     77f:	74 fb                                           	je     0x77c
     781:	e4 40                                           	in     al,0x40
     783:	8a e0                                           	mov    ah,al
     785:	e4 40                                           	in     al,0x40
     787:	86 c4                                           	xchg   ah,al
     789:	66 f7 d8                                        	neg    ax
     78c:	66 2d c0 00                                     	sub    ax,0xc0
     790:	66 a3 10 45 02 00                               	mov    ds:0x24510,ax
     796:	66 8b d8                                        	mov    bx,ax
     799:	ec                                              	in     al,dx
     79a:	a8 08                                           	test   al,0x8
     79c:	74 fb                                           	je     0x799
     79e:	ec                                              	in     al,dx
     79f:	a8 08                                           	test   al,0x8
     7a1:	75 fb                                           	jne    0x79e
     7a3:	8a c3                                           	mov    al,bl
     7a5:	e6 40                                           	out    0x40,al
     7a7:	8a c7                                           	mov    al,bh
     7a9:	e6 40                                           	out    0x40,al
     7ab:	66 58                                           	pop    ax
     7ad:	cd 31                                           	int    0x31
     7af:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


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

build/hiscore/analysis/image.bin:     file format binary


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

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022c6f <.data+0x22c6f>:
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
