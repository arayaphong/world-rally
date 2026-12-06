
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067b88 <.data+0x67b88>:
   67b88:	80 3d 77 9e 05 00 01 	cmp    BYTE PTR ds:0x59e77,0x1
   67b8f:	75 07                	jne    0x67b98
   67b91:	c6 05 ff 05 00 00 00 	mov    BYTE PTR ds:0x5ff,0x0
   67b98:	83 3d 80 9f 05 00 01 	cmp    DWORD PTR ds:0x59f80,0x1
   67b9f:	74 4b                	je     0x67bec
   67ba1:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x0
   67ba8:	00
   67ba9:	75 40                	jne    0x67beb
   67bab:	83 3d 7d a0 05 00 00 	cmp    DWORD PTR ds:0x5a07d,0x0
   67bb2:	75 37                	jne    0x67beb
   67bb4:	83 3d de 93 05 00 ba 	cmp    DWORD PTR ds:0x593de,0xffffffba
   67bbb:	7f 2e                	jg     0x67beb
   67bbd:	80 3d e4 05 00 00 00 	cmp    BYTE PTR ds:0x5e4,0x0
   67bc4:	74 25                	je     0x67beb
   67bc6:	c7 05 80 9f 05 00 01 	mov    DWORD PTR ds:0x59f80,0x1
   67bcd:	00 00 00
   67bd0:	c7 05 7c 9f 05 00 00 	mov    DWORD PTR ds:0x59f7c,0x0
   67bd7:	00 00 00
   67bda:	c7 05 78 9f 05 00 00 	mov    DWORD PTR ds:0x59f78,0x0
   67be1:	00 00 00
   67be4:	c6 05 ff 05 00 00 00 	mov    BYTE PTR ds:0x5ff,0x0
   67beb:	c3                   	ret
   67bec:	83 3d f0 19 02 00 01 	cmp    DWORD PTR ds:0x219f0,0x1
   67bf3:	75 09                	jne    0x67bfe
   67bf5:	a1 f8 19 02 00       	mov    eax,ds:0x219f8
   67bfa:	0a c0                	or     al,al
   67bfc:	75 21                	jne    0x67c1f
   67bfe:	66 0f ba 25 61 10 02 	bt     WORD PTR ds:0x21061,0x4
   67c05:	00 04
   67c07:	72 16                	jb     0x67c1f
   67c09:	66 0f ba 25 61 10 02 	bt     WORD PTR ds:0x21061,0x5
   67c10:	00 05
   67c12:	72 0b                	jb     0x67c1f
   67c14:	80 3d ff 05 00 00 00 	cmp    BYTE PTR ds:0x5ff,0x0
   67c1b:	75 02                	jne    0x67c1f
   67c1d:	eb 5a                	jmp    0x67c79
   67c1f:	c6 05 2b 06 00 00 00 	mov    BYTE PTR ds:0x62b,0x0
   67c26:	c6 05 33 06 00 00 00 	mov    BYTE PTR ds:0x633,0x0
   67c2d:	83 3d 7c 9f 05 00 00 	cmp    DWORD PTR ds:0x59f7c,0x0
   67c34:	75 09                	jne    0x67c3f
   67c36:	c6 05 78 9e 05 00 01 	mov    BYTE PTR ds:0x59e78,0x1
   67c3d:	eb 37                	jmp    0x67c76
   67c3f:	83 3d 7c 9f 05 00 01 	cmp    DWORD PTR ds:0x59f7c,0x1
   67c46:	75 12                	jne    0x67c5a
   67c48:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x2
   67c4f:	02 00
   67c51:	c6 05 78 9e 05 00 01 	mov    BYTE PTR ds:0x59e78,0x1
   67c58:	eb 1c                	jmp    0x67c76
   67c5a:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x2
   67c61:	02 00
   67c63:	c6 05 77 9e 05 00 01 	mov    BYTE PTR ds:0x59e77,0x1
   67c6a:	c7 05 e2 93 05 00 c8 	mov    DWORD PTR ds:0x593e2,0xc8
   67c71:	00 00 00
   67c74:	eb 03                	jmp    0x67c79
   67c76:	c3                   	ret
   67c77:	00 00                	add    BYTE PTR [eax],al
   67c79:	8b 3d 7c 9f 05 00    	mov    edi,DWORD PTR ds:0x59f7c
   67c7f:	6b ff 10             	imul   edi,edi,0x10
   67c82:	83 c7 5c             	add    edi,0x5c
   67c85:	66 89 3d b5 a0 05 00 	mov    WORD PTR ds:0x5a0b5,di
   67c8c:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67c91:	c7 00 b1 a0 05 00    	mov    DWORD PTR [eax],0x5a0b1
   67c97:	83 c0 04             	add    eax,0x4
   67c9a:	c7 00 b9 a0 05 00    	mov    DWORD PTR [eax],0x5a0b9
   67ca0:	83 c0 04             	add    eax,0x4
   67ca3:	c7 00 c8 a0 05 00    	mov    DWORD PTR [eax],0x5a0c8
   67ca9:	83 c0 04             	add    eax,0x4
   67cac:	c7 00 d5 a0 05 00    	mov    DWORD PTR [eax],0x5a0d5
   67cb2:	83 c0 04             	add    eax,0x4
   67cb5:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67cba:	83 3d f0 19 02 00 00 	cmp    DWORD PTR ds:0x219f0,0x0
   67cc1:	74 14                	je     0x67cd7
   67cc3:	0f ba 25 f8 19 02 00 	bt     DWORD PTR ds:0x219f8,0xa
   67cca:	0a
   67ccb:	72 29                	jb     0x67cf6
   67ccd:	0f ba 25 f8 19 02 00 	bt     DWORD PTR ds:0x219f8,0xb
   67cd4:	0b
   67cd5:	72 39                	jb     0x67d10
   67cd7:	66 0f ba 25 61 10 02 	bt     WORD PTR ds:0x21061,0x2
   67cde:	00 02
   67ce0:	72 14                	jb     0x67cf6
   67ce2:	66 0f ba 25 61 10 02 	bt     WORD PTR ds:0x21061,0x3
   67ce9:	00 03
   67ceb:	72 23                	jb     0x67d10
   67ced:	80 3d 2b 06 00 00 00 	cmp    BYTE PTR ds:0x62b,0x0
   67cf4:	74 11                	je     0x67d07
   67cf6:	83 3d 78 9f 05 00 01 	cmp    DWORD PTR ds:0x59f78,0x1
   67cfd:	74 77                	je     0x67d76
   67cff:	90                   	nop
   67d00:	90                   	nop
   67d01:	90                   	nop
   67d02:	90                   	nop
   67d03:	b0 01                	mov    al,0x1
   67d05:	eb 22                	jmp    0x67d29
   67d07:	80 3d 33 06 00 00 00 	cmp    BYTE PTR ds:0x633,0x0
   67d0e:	74 0d                	je     0x67d1d
   67d10:	83 3d 78 9f 05 00 01 	cmp    DWORD PTR ds:0x59f78,0x1
   67d17:	74 5d                	je     0x67d76
   67d19:	b0 02                	mov    al,0x2
   67d1b:	eb 0c                	jmp    0x67d29
   67d1d:	c7 05 78 9f 05 00 00 	mov    DWORD PTR ds:0x59f78,0x0
   67d24:	00 00 00
   67d27:	eb 4d                	jmp    0x67d76
   67d29:	83 3d 78 9f 05 00 00 	cmp    DWORD PTR ds:0x59f78,0x0
   67d30:	75 44                	jne    0x67d76
   67d32:	c7 05 78 9f 05 00 01 	mov    DWORD PTR ds:0x59f78,0x1
   67d39:	00 00 00
   67d3c:	3c 01                	cmp    al,0x1
   67d3e:	75 19                	jne    0x67d59
   67d40:	ff 0d 7c 9f 05 00    	dec    DWORD PTR ds:0x59f7c
   67d46:	83 3d 7c 9f 05 00 00 	cmp    DWORD PTR ds:0x59f7c,0x0
   67d4d:	7d 0a                	jge    0x67d59
   67d4f:	c7 05 7c 9f 05 00 02 	mov    DWORD PTR ds:0x59f7c,0x2
   67d56:	00 00 00
   67d59:	3c 02                	cmp    al,0x2
   67d5b:	75 19                	jne    0x67d76
   67d5d:	ff 05 7c 9f 05 00    	inc    DWORD PTR ds:0x59f7c
   67d63:	83 3d 7c 9f 05 00 03 	cmp    DWORD PTR ds:0x59f7c,0x3
   67d6a:	7c 0a                	jl     0x67d76
   67d6c:	c7 05 7c 9f 05 00 00 	mov    DWORD PTR ds:0x59f7c,0x0
   67d73:	00 00 00
   67d76:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000324b1 <.data+0x324b1>:
   324b1:	bf 00 00 0a 00       	mov    edi,0xa0000
   324b6:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   324bc:	81 c7 00 fa 00 00    	add    edi,0xfa00
   324c2:	b9 08 00 00 00       	mov    ecx,0x8
   324c7:	83 c7 18             	add    edi,0x18
   324ca:	e2 fb                	loop   0x324c7
   324cc:	c7 47 13 78 56 34 12 	mov    DWORD PTR [edi+0x13],0x12345678
   324d3:	c7 47 0b 01 00 00 00 	mov    DWORD PTR [edi+0xb],0x1
   324da:	0f b6 05 c0 ca 05 00 	movzx  eax,BYTE PTR ds:0x5cac0
   324e1:	f7 d0                	not    eax
   324e3:	89 47 0f             	mov    DWORD PTR [edi+0xf],eax
   324e6:	c3                   	ret
   324e7:	bf 00 00 0a 00       	mov    edi,0xa0000
   324ec:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   324f2:	81 c7 00 fa 00 00    	add    edi,0xfa00
   324f8:	b9 08 00 00 00       	mov    ecx,0x8
   324fd:	83 c7 18             	add    edi,0x18
   32500:	e2 fb                	loop   0x324fd
   32502:	c7 47 13 78 56 34 12 	mov    DWORD PTR [edi+0x13],0x12345678
   32509:	c7 47 0b ff ff ff ff 	mov    DWORD PTR [edi+0xb],0xffffffff
   32510:	0f b6 05 c0 ca 05 00 	movzx  eax,BYTE PTR ds:0x5cac0
   32517:	f7 d0                	not    eax
   32519:	89 47 0f             	mov    DWORD PTR [edi+0xf],eax
   3251c:	c3                   	ret
   3251d:	80 3d 77 9e 05 00 00 	cmp    BYTE PTR ds:0x59e77,0x0
   32524:	75 8b                	jne    0x324b1

build/boink/rebuild/verified-c/game/WorldRal/RALLY.EXE:     file format binary


Disassembly of section .data:

00000e87 <.data+0xe87>:
     e87:	66 60                	pushad
     e89:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     e8d:	e8 e4 fc             	call   0xb74
     e90:	e8 8c fc             	call   0xb1f
     e93:	ba 5c 05             	mov    dx,0x55c
     e96:	e8 52 fd             	call   0xbeb
     e99:	e8 61 fc             	call   0xafd
     e9c:	bb 18 00             	mov    bx,0x18
     e9f:	b1 03                	mov    cl,0x3
     ea1:	d3 e3                	shl    bx,cl
     ea3:	81 c3 10 06          	add    bx,0x610
     ea7:	66 8b 47 0b          	mov    eax,DWORD PTR [bx+0xb]
     eab:	3c 06                	cmp    al,0x6
     ead:	75 04                	jne    0xeb3
     eaf:	90                   	nop
     eb0:	90                   	nop
     eb1:	b0 0b                	mov    al,0xb
     eb3:	a2 f1 04             	mov    ds:0x4f1,al
     eb6:	c6 06 fb 08 00       	mov    BYTE PTR ds:0x8fb,0x0
     ebb:	66 61                	popad
     ebd:	c3                   	ret

ROAD.EXE bytes at 0x67EB7–0x67EEA (pause menu strings)
00067eb7: 9c00 0100 8000 5c00 636f 6e74 696e 7565  ......\.continue
00067ec7: 0001 0080 006c 0020 206c 6f73 6500 0100  .....l.  lose...
00067ed7: 8000 7c00 2020 7175 6974 0000 0060 0060  ..|.  quit...`.`
00067ee7: 0079 6f75                                .you
