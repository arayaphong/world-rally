
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067a06 <.data+0x67a06>:
   67a06:	83 3d de 93 05 00 00 	cmp    DWORD PTR ds:0x593de,0x0
   67a0d:	7f 28                	jg     0x67a37
   67a0f:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67a14:	c7 00 a6 a0 05 00    	mov    DWORD PTR [eax],0x5a0a6
   67a1a:	83 c0 04             	add    eax,0x4
   67a1d:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67a22:	80 3d 6d 3d 02 00 00 	cmp    BYTE PTR ds:0x23d6d,0x0
   67a29:	74 07                	je     0x67a32
   67a2b:	c6 05 6d 3d 02 00 01 	mov    BYTE PTR ds:0x23d6d,0x1
   67a32:	e9 90 00 00 00       	jmp    0x67ac7

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005f8c6 <.data+0x5f8c6>:
   5f8c6:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   5f8cb:	2d fe 84 06 00       	sub    eax,0x684fe
   5f8d0:	99                   	cdq
   5f8d1:	bb 0e 00 00 00       	mov    ebx,0xe
   5f8d6:	f7 fb                	idiv   ebx
   5f8d8:	6b c0 40             	imul   eax,eax,0x40
   5f8db:	39 46 24             	cmp    DWORD PTR [esi+0x24],eax
   5f8de:	0f 8c 80 00 00 00    	jl     0x5f964
   5f8e4:	0f ba e5 01          	bt     ebp,0x1
   5f8e8:	73 05                	jae    0x5f8ef
   5f8ea:	e8 c5 20 fd ff       	call   0x319b4
   5f8ef:	c7 86 10 01 00 00 ff 	mov    DWORD PTR [esi+0x110],0xffffffff
   5f8f6:	ff ff ff
   5f8f9:	66 ff 86 a2 00 00 00 	inc    WORD PTR [esi+0xa2]
   5f900:	29 46 24             	sub    DWORD PTR [esi+0x24],eax

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005f964 <.data+0x5f964>:
   5f964:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x2
   5f96b:	02
   5f96c:	74 10                	je     0x5f97e
   5f96e:	0f b7 1d 4e 95 05 00 	movzx  ebx,WORD PTR ds:0x5954e
   5f975:	66 39 9e a2 00 00 00 	cmp    WORD PTR [esi+0xa2],bx
   5f97c:	7f 22                	jg     0x5f9a0
   5f97e:	66 83 be a2 00 00 00 	cmp    WORD PTR [esi+0xa2],0x0
   5f985:	00
   5f986:	74 41                	je     0x5f9c9
   5f988:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5f98d:	01 86 d4 00 00 00    	add    DWORD PTR [esi+0xd4],eax
   5f993:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5f998:	01 86 d8 00 00 00    	add    DWORD PTR [esi+0xd8],eax
   5f99e:	eb 29                	jmp    0x5f9c9
   5f9a0:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   5f9a7:	75 20                	jne    0x5f9c9
   5f9a9:	bb 64 c3 05 00       	mov    ebx,0x5c364
   5f9ae:	b9 08 00 00 00       	mov    ecx,0x8
   5f9b3:	3b 33                	cmp    esi,DWORD PTR [ebx]
   5f9b5:	74 05                	je     0x5f9bc
   5f9b7:	83 c3 08             	add    ebx,0x8
   5f9ba:	e2 f7                	loop   0x5f9b3
   5f9bc:	b8 08 00 00 00       	mov    eax,0x8
   5f9c1:	2b c1                	sub    eax,ecx
   5f9c3:	89 86 e4 00 00 00    	mov    DWORD PTR [esi+0xe4],eax

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067d84 <.data+0x67d84>:
   67d84:	be 98 f6 04 00       	mov    esi,0x4f698
   67d89:	b9 08 00 00 00       	mov    ecx,0x8
   67d8e:	66 8b 2d 4e 95 05 00 	mov    bp,WORD PTR ds:0x5954e
   67d95:	33 db                	xor    ebx,ebx
   67d97:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   67d9e:	74 14                	je     0x67db4
   67da0:	43                   	inc    ebx
   67da1:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   67da8:	01
   67da9:	73 09                	jae    0x67db4
   67dab:	66 c7 05 50 95 05 00 	mov    WORD PTR ds:0x59550,0x1
   67db2:	01 00
   67db4:	81 c6 48 01 00 00    	add    esi,0x148
   67dba:	49                   	dec    ecx
   67dbb:	75 da                	jne    0x67d97
   67dbd:	83 fb 03             	cmp    ebx,0x3
   67dc0:	7c 28                	jl     0x67dea
   67dc2:	81 3d 5c 80 06 00 10 	cmp    DWORD PTR ds:0x6805c,0xa410
   67dc9:	a4 00 00
   67dcc:	7c 09                	jl     0x67dd7
   67dce:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x2
   67dd5:	02 00
   67dd7:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x1
   67dde:	01
   67ddf:	75 09                	jne    0x67dea
   67de1:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x1
   67de8:	01

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067354 <.data+0x67354>:
   67354:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x0
   6735b:	00
   6735c:	75 01                	jne    0x6735f
   6735e:	c3                   	ret
   6735f:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   67365:	01 1d e2 93 05 00    	add    DWORD PTR ds:0x593e2,ebx
   6736b:	81 3d e2 93 05 00 c8 	cmp    DWORD PTR ds:0x593e2,0xc8
   67372:	00 00 00
   67375:	7c e7                	jl     0x6735e
   67377:	81 3d e2 93 05 00 18 	cmp    DWORD PTR ds:0x593e2,0x118
   6737e:	01 00 00
   67381:	7c 0b                	jl     0x6738e
   67383:	e8 95 b1 fc ff       	call   0x3251d
   67388:	e8 3b 07 00 00       	call   0x67ac8
   6738d:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00032629 <.data+0x32629>:
   32629:	bf 00 00 0a 00       	mov    edi,0xa0000
   3262e:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   32634:	81 c7 00 fa 00 00    	add    edi,0xfa00
   3263a:	be 64 c3 05 00       	mov    esi,0x5c364
   3263f:	b9 08 00 00 00       	mov    ecx,0x8
   32644:	51                   	push   ecx
   32645:	8b 1e                	mov    ebx,DWORD PTR [esi]
   32647:	0f b7 83 b6 00 00 00 	movzx  eax,WORD PTR [ebx+0xb6]
   3264e:	89 07                	mov    DWORD PTR [edi],eax
   32650:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
   32656:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
   32659:	b9 08 00 00 00       	mov    ecx,0x8
   3265e:	b8 a4 c3 05 00       	mov    eax,0x5c3a4
   32663:	3b 18                	cmp    ebx,DWORD PTR [eax]
   32665:	74 05                	je     0x3266c
   32667:	83 c0 10             	add    eax,0x10
   3266a:	e2 f7                	loop   0x32663
   3266c:	8b 40 04             	mov    eax,DWORD PTR [eax+0x4]
   3266f:	89 47 08             	mov    DWORD PTR [edi+0x8],eax
   32672:	8b 83 d4 00 00 00    	mov    eax,DWORD PTR [ebx+0xd4]
   32678:	89 47 10             	mov    DWORD PTR [edi+0x10],eax
   3267b:	8b 83 e0 00 00 00    	mov    eax,DWORD PTR [ebx+0xe0]
   32681:	89 47 14             	mov    DWORD PTR [edi+0x14],eax
   32684:	83 c6 08             	add    esi,0x8
   32687:	83 c7 18             	add    edi,0x18
   3268a:	59                   	pop    ecx
   3268b:	e2 b7                	loop   0x32644
   3268d:	a1 9c 49 02 00       	mov    eax,ds:0x2499c
   32692:	89 47 03             	mov    DWORD PTR [edi+0x3],eax
   32695:	0f b6 05 c0 ca 05 00 	movzx  eax,BYTE PTR ds:0x5cac0
   3269c:	f7 d0                	not    eax
   3269e:	89 47 0f             	mov    DWORD PTR [edi+0xf],eax
   326a1:	a1 da 93 05 00       	mov    eax,ds:0x593da
   326a6:	89 47 07             	mov    DWORD PTR [edi+0x7],eax
   326a9:	c7 47 0b 06 00 00 00 	mov    DWORD PTR [edi+0xb],0x6
   326b0:	a0 ae 46 02 00       	mov    al,ds:0x246ae
   326b5:	88 07                	mov    BYTE PTR [edi],al
   326b7:	a0 af 46 02 00       	mov    al,ds:0x246af
   326bc:	88 47 01             	mov    BYTE PTR [edi+0x1],al
   326bf:	a0 b0 46 02 00       	mov    al,ds:0x246b0
   326c4:	88 47 02             	mov    BYTE PTR [edi+0x2],al
   326c7:	c7 47 13 78 56 34 12 	mov    DWORD PTR [edi+0x13],0x12345678
   326ce:	c3                   	ret
