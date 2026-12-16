; GO/INTRO2.EXE sha256 e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c, LE file offset 0x8e00, relocated base 0x10000
; 0x2cdf6 77 69 6e 6e 65 72 00 01 00 00 00 02 00 00 00 03 00 00 00 03 00 00 00
; 0x2e21d 35 e2 03 00 42 e2 03 00 4d e2 03 00 59 e2 03 00 65 e2 03 00 ff ff ff ff
; 0x2e265 13 21 14 18 1f 2e 1e 31 1e 00
   23a37:	60                   	pusha
   23a38:	e8 aa ff ff ff       	call   0x239e7
   23a3d:	ba b9 35 03 00       	mov    edx,0x335b9
   23a42:	e8 a4 d1 fd ff       	call   0xbeb
   23a47:	72 1b                	jb     0x23a64
   23a49:	e8 b5 cd fd ff       	call   0x803
   23a4e:	72 14                	jb     0x23a64
   23a50:	ba 75 35 03 00       	mov    edx,0x33575
   23a55:	b9 44 00 00 00       	mov    ecx,0x44
   23a5a:	e8 56 ce fd ff       	call   0x8b5
   23a5f:	e8 fe cd fd ff       	call   0x862
   2d722:	52                   	push   edx
   2d723:	83 3d 16 d7 03 00 00 	cmp    DWORD PTR ds:0x3d716,0x0
   2d72a:	0f 85 e4 00 00 00    	jne    0x2d814
   2d730:	83 3d 1a d7 03 00 00 	cmp    DWORD PTR ds:0x3d71a,0x0
   2d737:	0f 85 d7 00 00 00    	jne    0x2d814
   2d73d:	83 3d 14 dd 03 00 03 	cmp    DWORD PTR ds:0x3dd14,0x3
   2d744:	75 19                	jne    0x2d75f
   2d746:	0f b7 05 ae 35 03 00 	movzx  eax,WORD PTR ds:0x335ae
   2d74d:	0f ba e0 03          	bt     eax,0x3
   2d751:	72 0c                	jb     0x2d75f
   2d753:	83 e0 07             	and    eax,0x7
   2d756:	83 f8 07             	cmp    eax,0x7
   2d759:	0f 85 b5 00 00 00    	jne    0x2d814
   2d75f:	80 3d 1f 0c 01 00 00 	cmp    BYTE PTR ds:0x10c1f,0x0
   2d766:	75 2b                	jne    0x2d793
   2d768:	80 3d 3c 0c 01 00 00 	cmp    BYTE PTR ds:0x10c3c,0x0
   2d76f:	75 22                	jne    0x2d793
   2d771:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   2d778:	75 0c                	jne    0x2d786
   2d77a:	f7 05 18 20 03 00 ff 	test   DWORD PTR ds:0x32018,0xff
   2d781:	00 00 00
   2d784:	75 0d                	jne    0x2d793
   2d786:	66 f7 05 81 16 03 00 	test   WORD PTR ds:0x31681,0xf0
   2d78d:	f0 00
   2d78f:	75 02                	jne    0x2d793
   2d791:	eb 52                	jmp    0x2d7e5
   2d793:	83 3d 1b d8 03 00 01 	cmp    DWORD PTR ds:0x3d81b,0x1
   2d79a:	74 49                	je     0x2d7e5
   2d79c:	c7 05 1b d8 03 00 01 	mov    DWORD PTR ds:0x3d81b,0x1
   2d7a3:	00 00 00
   2d7a6:	b8 32 00 00 00       	mov    eax,0x32
   2d7ab:	2b d2                	sub    edx,edx
   2d7ad:	f7 35 20 48 02 00    	div    DWORD PTR ds:0x24820
   2d7b3:	a3 23 d8 03 00       	mov    ds:0x3d823,eax
   2d7b8:	c7 05 1f d8 03 00 01 	mov    DWORD PTR ds:0x3d81f,0x1
   2d7bf:	00 00 00
   2d7c2:	66 50                	push   ax
   2d7c4:	66 53                	push   bx
   2d7c6:	66 51                	push   cx
   2d7c8:	52                   	push   edx
   2d7c9:	b0 26                	mov    al,0x26
   2d7cb:	66 bb 54 01          	mov    bx,0x154
   2d7cf:	66 b9 00 00          	mov    cx,0x0
   2d7d3:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   2d7d9:	e8 a3 cc 01 00       	call   0x4a481
   2d7de:	5a                   	pop    edx
   2d7df:	66 59                	pop    cx
   2d7e1:	66 5b                	pop    bx
   2d7e3:	66 58                	pop    ax
   2d7e5:	83 3d 1f d8 03 00 01 	cmp    DWORD PTR ds:0x3d81f,0x1
   2d7ec:	75 26                	jne    0x2d814
   2d7ee:	ff 0d 23 d8 03 00    	dec    DWORD PTR ds:0x3d823
   2d7f4:	75 1e                	jne    0x2d814
   2d7f6:	c7 05 1f d8 03 00 02 	mov    DWORD PTR ds:0x3d81f,0x2
   2d7fd:	00 00 00
   2d800:	c7 05 c8 d8 03 00 02 	mov    DWORD PTR ds:0x3d8c8,0x2
   2d807:	00 00 00
   2d80a:	c7 05 1e d7 03 00 01 	mov    DWORD PTR ds:0x3d71e,0x1
   2d811:	00 00 00
   2d814:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   2d819:	5a                   	pop    edx
   2d81a:	c3                   	ret
   2db86:	60                   	pusha
   2db87:	83 3d 1f d8 03 00 01 	cmp    DWORD PTR ds:0x3d81f,0x1
   2db8e:	74 0c                	je     0x2db9c
   2db90:	c7 05 2c dd 03 00 00 	mov    DWORD PTR ds:0x3dd2c,0x0
   2db97:	00 00 00
   2db9a:	eb 21                	jmp    0x2dbbd
   2db9c:	a1 34 dd 03 00       	mov    eax,ds:0x3dd34
   2dba1:	2b 05 20 48 02 00    	sub    eax,DWORD PTR ds:0x24820
   2dba7:	83 f8 00             	cmp    eax,0x0
   2dbaa:	7f 0c                	jg     0x2dbb8
   2dbac:	a1 30 dd 03 00       	mov    eax,ds:0x3dd30
   2dbb1:	83 35 2c dd 03 00 01 	xor    DWORD PTR ds:0x3dd2c,0x1
   2dbb8:	a3 34 dd 03 00       	mov    ds:0x3dd34,eax
   2dbbd:	8b 1d 14 dd 03 00    	mov    ebx,DWORD PTR ds:0x3dd14
   2dbc3:	6b db 0c             	imul   ebx,ebx,0xc
   2dbc6:	83 3d 2c dd 03 00 01 	cmp    DWORD PTR ds:0x3dd2c,0x1
   2dbcd:	74 08                	je     0x2dbd7
   2dbcf:	81 c3 78 cd 03 00    	add    ebx,0x3cd78
   2dbd5:	eb 06                	jmp    0x2dbdd
   2dbd7:	81 c3 a8 cd 03 00    	add    ebx,0x3cda8
   2dbdd:	a1 1c dd 03 00       	mov    eax,ds:0x3dd1c
   2dbe2:	c1 f8 10             	sar    eax,0x10
   2dbe5:	66 a3 d2 56 03 00    	mov    ds:0x356d2,ax
   2dbeb:	a1 20 dd 03 00       	mov    eax,ds:0x3dd20
   2dbf0:	c1 f8 10             	sar    eax,0x10
   2dbf3:	66 a3 d4 56 03 00    	mov    ds:0x356d4,ax
   2dbf9:	e8 51 7e ff ff       	call   0x25a4f
   2dbfe:	83 3d 1e d7 03 00 00 	cmp    DWORD PTR ds:0x3d71e,0x0
   2dc05:	0f 85 ab 00 00 00    	jne    0x2dcb6
   2dc0b:	83 3d 14 dd 03 00 03 	cmp    DWORD PTR ds:0x3dd14,0x3
   2dc12:	0f 85 9e 00 00 00    	jne    0x2dcb6
   2dc18:	0f b7 05 ae 35 03 00 	movzx  eax,WORD PTR ds:0x335ae
   2dc1f:	0f ba e0 03          	bt     eax,0x3
   2dc23:	0f 82 8d 00 00 00    	jb     0x2dcb6
   2dc29:	83 e0 07             	and    eax,0x7
   2dc2c:	83 f8 07             	cmp    eax,0x7
   2dc2f:	0f 84 81 00 00 00    	je     0x2dcb6
   2dc35:	c7 05 a9 49 02 00 48 	mov    DWORD PTR ds:0x249a9,0x24c48
   2dc3c:	4c 02 00
   2dc3f:	c7 05 ad 49 02 00 08 	mov    DWORD PTR ds:0x249ad,0x8
   2dc46:	00 00 00
   2dc49:	c7 05 b1 49 02 00 63 	mov    DWORD PTR ds:0x249b1,0x63
   2dc50:	00 00 00
   2dc53:	b8 e4 cd 03 00       	mov    eax,0x3cde4
   2dc58:	bf 1a 00 00 00       	mov    edi,0x1a
   2dc5d:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   2dc63:	81 c7 ff 00 00 00    	add    edi,0xff
   2dc69:	03 3d 85 0c 01 00    	add    edi,DWORD PTR ds:0x10c85
   2dc6f:	e8 d9 6c fe ff       	call   0x1494d
   2dc74:	b8 e8 cd 03 00       	mov    eax,0x3cde8
   2dc79:	bf 24 00 00 00       	mov    edi,0x24
   2dc7e:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   2dc84:	81 c7 ff 00 00 00    	add    edi,0xff
   2dc8a:	03 3d 85 0c 01 00    	add    edi,DWORD PTR ds:0x10c85
   2dc90:	e8 b8 6c fe ff       	call   0x1494d
   2dc95:	b8 ec cd 03 00       	mov    eax,0x3cdec
   2dc9a:	bf 2e 00 00 00       	mov    edi,0x2e
   2dc9f:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   2dca5:	81 c7 e7 00 00 00    	add    edi,0xe7
   2dcab:	03 3d 85 0c 01 00    	add    edi,DWORD PTR ds:0x10c85
   2dcb1:	e8 97 6c fe ff       	call   0x1494d
   2dcb6:	83 3d 1e d7 03 00 00 	cmp    DWORD PTR ds:0x3d71e,0x0
   2dcbd:	75 51                	jne    0x2dd10
   2dcbf:	8b 0d 14 dd 03 00    	mov    ecx,DWORD PTR ds:0x3dd14
   2dcc5:	0f b7 05 ae 35 03 00 	movzx  eax,WORD PTR ds:0x335ae
   2dccc:	0f a3 c8             	bt     eax,ecx
   2dccf:	73 3f                	jae    0x2dd10
   2dcd1:	c7 05 a9 49 02 00 48 	mov    DWORD PTR ds:0x249a9,0x24c48
   2dcd8:	4c 02 00
   2dcdb:	c7 05 ad 49 02 00 08 	mov    DWORD PTR ds:0x249ad,0x8
   2dce2:	00 00 00
   2dce5:	c7 05 b1 49 02 00 63 	mov    DWORD PTR ds:0x249b1,0x63
   2dcec:	00 00 00
   2dcef:	b8 f6 cd 03 00       	mov    eax,0x3cdf6
   2dcf4:	bf 3a 00 00 00       	mov    edi,0x3a
   2dcf9:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   2dcff:	81 c7 ff 00 00 00    	add    edi,0xff
   2dd05:	03 3d 85 0c 01 00    	add    edi,DWORD PTR ds:0x10c85
   2dd0b:	e8 3d 6c fe ff       	call   0x1494d
   2dd10:	61                   	popa
   2dd11:	c3                   	ret
   2de8a:	e8 18 f7 ff ff       	call   0x2d5a7
   2de8f:	e8 8e f8 ff ff       	call   0x2d722
   2de94:	e8 8e f9 ff ff       	call   0x2d827
   2de99:	e8 36 fa ff ff       	call   0x2d8d4
   2de9e:	e8 18 fb ff ff       	call   0x2d9bb
   2dea3:	e8 ad fc ff ff       	call   0x2db55
   2dea8:	e8 d9 fc ff ff       	call   0x2db86
   2dead:	e8 86 fe ff ff       	call   0x2dd38
   2df08:	83 3d 1f d8 03 00 02 	cmp    DWORD PTR ds:0x3d81f,0x2
   2df0f:	75 13                	jne    0x2df24
   2df11:	83 3d 76 4d 03 00 00 	cmp    DWORD PTR ds:0x34d76,0x0
   2df18:	75 0a                	jne    0x2df24
   2df1a:	c7 05 76 4d 03 00 01 	mov    DWORD PTR ds:0x34d76,0x1
   2df21:	00 00 00
   2df24:	e8 3d 00 00 00       	call   0x2df66
   2df29:	83 3d c8 d8 03 00 03 	cmp    DWORD PTR ds:0x3d8c8,0x3
   2df30:	74 03                	je     0x2df35
   2df32:	61                   	popa
   2df33:	f8                   	clc
   2df34:	c3                   	ret
   2df35:	bb 60 ec 03 00       	mov    ebx,0x3ec60
   2df3a:	81 c3 c0 00 00 00    	add    ebx,0xc0
   2df40:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   2df45:	c1 e0 08             	shl    eax,0x8
   2df48:	a0 12 dd 03 00       	mov    al,ds:0x3dd12
   2df4d:	f7 d0                	not    eax
   2df4f:	89 43 07             	mov    DWORD PTR [ebx+0x7],eax
   2df52:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   2df57:	8b 04 85 fd cd 03 00 	mov    eax,DWORD PTR [eax*4+0x3cdfd]
   2df5e:	f7 d0                	not    eax
   2df60:	89 43 03             	mov    DWORD PTR [ebx+0x3],eax
   2df63:	61                   	popa
   2df64:	f9                   	stc
   2df65:	c3                   	ret
   2df66:	60                   	pusha
   2df67:	e4 60                	in     al,0x60
   2df69:	0f ba e0 07          	bt     eax,0x7
   2df6d:	73 0f                	jae    0x2df7e
   2df6f:	c7 05 05 e2 03 00 00 	mov    DWORD PTR ds:0x3e205,0x0
   2df76:	00 00 00
   2df79:	e9 de 00 00 00       	jmp    0x2e05c
   2df7e:	83 3d 05 e2 03 00 01 	cmp    DWORD PTR ds:0x3e205,0x1
   2df85:	0f 84 d1 00 00 00    	je     0x2e05c
   2df8b:	c7 05 05 e2 03 00 01 	mov    DWORD PTR ds:0x3e205,0x1
   2df92:	00 00 00
   2df95:	bb e3 e1 03 00       	mov    ebx,0x3e1e3
   2df9a:	03 1d fb e1 03 00    	add    ebx,DWORD PTR ds:0x3e1fb
   2dfa0:	8b 15 fb e1 03 00    	mov    edx,DWORD PTR ds:0x3e1fb
   2dfa6:	88 82 e3 e1 03 00    	mov    BYTE PTR [edx+0x3e1e3],al
   2dfac:	42                   	inc    edx
   2dfad:	3b 15 f7 e1 03 00    	cmp    edx,DWORD PTR ds:0x3e1f7
   2dfb3:	7c 06                	jl     0x2dfbb
   2dfb5:	2b 15 f7 e1 03 00    	sub    edx,DWORD PTR ds:0x3e1f7
   2dfbb:	89 15 fb e1 03 00    	mov    DWORD PTR ds:0x3e1fb,edx
   2dfc1:	8b 0d f7 e1 03 00    	mov    ecx,DWORD PTR ds:0x3e1f7
   2dfc7:	8b f3                	mov    esi,ebx
   2dfc9:	81 fe e3 e1 03 00    	cmp    esi,0x3e1e3
   2dfcf:	7d 06                	jge    0x2dfd7
   2dfd1:	03 35 f7 e1 03 00    	add    esi,DWORD PTR ds:0x3e1f7
   2dfd7:	80 3e 13             	cmp    BYTE PTR [esi],0x13
   2dfda:	75 16                	jne    0x2dff2
   2dfdc:	8b de                	mov    ebx,esi
   2dfde:	43                   	inc    ebx
   2dfdf:	81 fb f7 e1 03 00    	cmp    ebx,0x3e1f7
   2dfe5:	7c 06                	jl     0x2dfed
   2dfe7:	2b 1d f7 e1 03 00    	sub    ebx,DWORD PTR ds:0x3e1f7
   2dfed:	80 3b 21             	cmp    BYTE PTR [ebx],0x21
   2dff0:	74 06                	je     0x2dff8
   2dff2:	4e                   	dec    esi
   2dff3:	49                   	dec    ecx
   2dff4:	75 d3                	jne    0x2dfc9
   2dff6:	eb 64                	jmp    0x2e05c
   2dff8:	8b de                	mov    ebx,esi
   2dffa:	ba 00 00 00 00       	mov    edx,0x0
   2dfff:	8b f3                	mov    esi,ebx
   2e001:	8b 3c 95 1d e2 03 00 	mov    edi,DWORD PTR [edx*4+0x3e21d]
   2e008:	83 ff ff             	cmp    edi,0xffffffff
   2e00b:	74 4f                	je     0x2e05c
   2e00d:	81 fe f7 e1 03 00    	cmp    esi,0x3e1f7
   2e013:	7c 06                	jl     0x2e01b
   2e015:	2b 35 f7 e1 03 00    	sub    esi,DWORD PTR ds:0x3e1f7
   2e01b:	80 3f 00             	cmp    BYTE PTR [edi],0x0
   2e01e:	74 15                	je     0x2e035
   2e020:	b8 e3 e1 03 00       	mov    eax,0x3e1e3
   2e025:	03 05 fb e1 03 00    	add    eax,DWORD PTR ds:0x3e1fb
   2e02b:	3b f0                	cmp    esi,eax
   2e02d:	74 2d                	je     0x2e05c
   2e02f:	a6                   	cmps   BYTE PTR ds:[esi],BYTE PTR es:[edi]
   2e030:	74 db                	je     0x2e00d
   2e032:	42                   	inc    edx
   2e033:	eb ca                	jmp    0x2dfff
   2e035:	b8 00 00 00 00       	mov    eax,0x0
   2e03a:	8b 0d f7 e1 03 00    	mov    ecx,DWORD PTR ds:0x3e1f7
   2e040:	bf e3 e1 03 00       	mov    edi,0x3e1e3
   2e045:	f3 aa                	rep stos BYTE PTR es:[edi],al
   2e047:	c7 05 fb e1 03 00 00 	mov    DWORD PTR ds:0x3e1fb,0x0
   2e04e:	00 00 00
   2e051:	66 c7 05 ff e1 03 00 	mov    WORD PTR ds:0x3e1ff,0x0
   2e058:	00 00
   2e05a:	eb 07                	jmp    0x2e063
   2e05c:	ba ff ff ff ff       	mov    edx,0xffffffff
   2e061:	eb 00                	jmp    0x2e063
   2e063:	83 fa ff             	cmp    edx,0xffffffff
   2e066:	74 56                	je     0x2e0be
   2e068:	83 fa 04             	cmp    edx,0x4
   2e06b:	74 3b                	je     0x2e0a8
   2e06d:	88 15 12 dd 03 00    	mov    BYTE PTR ds:0x3dd12,dl
   2e073:	c7 05 09 e2 03 00 00 	mov    DWORD PTR ds:0x3e209,0x0
   2e07a:	00 00 00
   2e07d:	c7 05 0d e2 03 00 00 	mov    DWORD PTR ds:0x3e20d,0x0
   2e084:	00 00 00
   2e087:	c7 05 11 e2 03 00 00 	mov    DWORD PTR ds:0x3e211,0x0
   2e08e:	00 00 00
   2e091:	c7 05 15 e2 03 00 00 	mov    DWORD PTR ds:0x3e215,0x0
   2e098:	00 00 00
   2e09b:	c7 04 95 09 e2 03 00 	mov    DWORD PTR [edx*4+0x3e209],0x1
   2e0a2:	01 00 00 00
   2e0a6:	eb 16                	jmp    0x2e0be
   2e0a8:	c7 04 95 09 e2 03 00 	mov    DWORD PTR [edx*4+0x3e209],0x1
   2e0af:	01 00 00 00
   2e0b3:	66 c7 05 ae 35 03 00 	mov    WORD PTR ds:0x335ae,0x7
   2e0ba:	07 00
   2e0bc:	eb 00                	jmp    0x2e0be
   2f033:	80 3d 04 0c 01 00 00 	cmp    BYTE PTR ds:0x10c04,0x0
   2f03a:	74 3f                	je     0x2f07b
   2f03c:	be 60 ec 03 00       	mov    esi,0x3ec60
   2f041:	81 c6 c0 00 00 00    	add    esi,0xc0
   2f047:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   2f04e:	b8 00 00 00 00       	mov    eax,0x0
   2f053:	b9 80 3e 00 00       	mov    ecx,0x3e80
   2f058:	bf 00 00 0a 00       	mov    edi,0xa0000
   2f05d:	2b 3d 9e 07 01 00    	sub    edi,DWORD PTR ds:0x1079e
   2f063:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   2f065:	b8 00 00 00 00       	mov    eax,0x0
   2f06a:	b9 00 01 00 00       	mov    ecx,0x100
   2f06f:	be 49 03 01 00       	mov    esi,0x10349
   2f074:	e8 41 19 fd ff       	call   0x9ba
   2f079:	eb 4f                	jmp    0x2f0ca
   2f07b:	e8 8f f5 ff ff       	call   0x2e60f
   2f080:	e8 02 fd ff ff       	call   0x2ed87
   2f085:	e8 67 5c ff ff       	call   0x24cf1
   2f08a:	e8 cf 53 ff ff       	call   0x2445e
   2f08f:	83 3d 00 00 01 00 00 	cmp    DWORD PTR ds:0x10000,0x0
   2f096:	74 0b                	je     0x2f0a3
   2f098:	83 3d 00 00 01 00 01 	cmp    DWORD PTR ds:0x10000,0x1
   2f09f:	74 1a                	je     0x2f0bb
   2f0a1:	eb 22                	jmp    0x2f0c5
   2f0a3:	e8 ab ed ff ff       	call   0x2de53
   2f0a8:	73 1a                	jae    0x2f0c4
   2f0aa:	c7 05 00 00 01 00 01 	mov    DWORD PTR ds:0x10000,0x1
   2f0b1:	00 00 00
   2f0b4:	e8 cc cc ff ff       	call   0x2bd85
   2f0b9:	eb 09                	jmp    0x2f0c4
   2f0bb:	e8 51 d6 ff ff       	call   0x2c711
   2f0c0:	73 02                	jae    0x2f0c4
   2f0c2:	eb 01                	jmp    0x2f0c5
   2f0c4:	c3                   	ret
