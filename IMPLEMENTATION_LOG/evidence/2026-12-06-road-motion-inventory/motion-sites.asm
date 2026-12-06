
# Scene call order · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00072496 <.data+0x72496>:
   72496:	e8 3d ba fe ff       	call   0x5ded8
   7249b:	e8 1c ea fe ff       	call   0x60ebc
   724a0:	e8 6f c5 fc ff       	call   0x3ea14
   724a5:	e8 ff ea fe ff       	call   0x60fa9
   724aa:	e8 01 c3 fc ff       	call   0x3e7b0
   724af:	e8 e6 7e ff ff       	call   0x6a39a
   724b4:	e8 db 1e ff ff       	call   0x64394
   724b9:	e8 e8 d7 fe ff       	call   0x5fca6
   724be:	e8 e3 88 fe ff       	call   0x5ada6
   724c3:	e8 a6 7b fe ff       	call   0x5a06e

# Countdown and VGA palette in the neighboring scene call · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00060ebc <.data+0x60ebc>:
   60ebc:	66 83 3d 4c 29 05 00 	cmp    WORD PTR ds:0x5294c,0xffff
   60ec3:	ff
   60ec4:	74 1f                	je     0x60ee5
   60ec6:	a1 00 42 01 00       	mov    eax,ds:0x14200
   60ecb:	66 29 05 4e 29 05 00 	sub    WORD PTR ds:0x5294e,ax
   60ed2:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x0
   60ed9:	00
   60eda:	7f 09                	jg     0x60ee5
   60edc:	66 c7 05 4c 29 05 00 	mov    WORD PTR ds:0x5294c,0xffff
   60ee3:	ff ff
   60ee5:	c7 05 50 29 05 00 00 	mov    DWORD PTR ds:0x52950,0x0
   60eec:	00 00 00
   60eef:	66 83 3d 4c 29 05 00 	cmp    WORD PTR ds:0x5294c,0xffff
   60ef6:	ff
   60ef7:	0f 84 90 00 00 00    	je     0x60f8d
   60efd:	66 ba c8 03          	mov    dx,0x3c8
   60f01:	b0 c0                	mov    al,0xc0
   60f03:	ee                   	out    dx,al
   60f04:	66 ba c9 03          	mov    dx,0x3c9
   60f08:	8b 35 46 45 06 00    	mov    esi,DWORD PTR ds:0x64546
   60f0e:	81 c6 40 ff ff ff    	add    esi,0xffffff40
   60f14:	b9 20 00 00 00       	mov    ecx,0x20
   60f19:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x10
   60f20:	10
   60f21:	7c 18                	jl     0x60f3b
   60f23:	66 83 3d 11 bc 05 00 	cmp    WORD PTR ds:0x5bc11,0x0
   60f2a:	00
   60f2b:	7c 0e                	jl     0x60f3b
   60f2d:	ac                   	lods   al,BYTE PTR ds:[esi]
   60f2e:	ee                   	out    dx,al
   60f2f:	b0 00                	mov    al,0x0
   60f31:	46                   	inc    esi
   60f32:	ee                   	out    dx,al
   60f33:	b0 00                	mov    al,0x0
   60f35:	46                   	inc    esi
   60f36:	ee                   	out    dx,al
   60f37:	e2 f4                	loop   0x60f2d
   60f39:	eb 08                	jmp    0x60f43
   60f3b:	ac                   	lods   al,BYTE PTR ds:[esi]
   60f3c:	ee                   	out    dx,al
   60f3d:	ac                   	lods   al,BYTE PTR ds:[esi]
   60f3e:	ee                   	out    dx,al
   60f3f:	ac                   	lods   al,BYTE PTR ds:[esi]
   60f40:	ee                   	out    dx,al
   60f41:	e2 f8                	loop   0x60f3b
   60f43:	81 3d d8 84 06 00 f0 	cmp    DWORD PTR ds:0x684d8,0x684f0
   60f4a:	84 06 00
   60f4d:	7c 0a                	jl     0x60f59
   60f4f:	c7 05 d8 84 06 00 de 	mov    DWORD PTR ds:0x684d8,0x684de
   60f56:	84 06 00
   60f59:	a1 90 31 05 00       	mov    eax,ds:0x53190
   60f5e:	0f be 00             	movsx  eax,BYTE PTR [eax]
   60f61:	a3 50 29 05 00       	mov    ds:0x52950,eax
   60f66:	29 05 f8 0f 03 00    	sub    DWORD PTR ds:0x30ff8,eax
   60f6c:	a1 00 42 01 00       	mov    eax,ds:0x14200
   60f71:	01 05 90 31 05 00    	add    DWORD PTR ds:0x53190,eax
   60f77:	81 3d 90 31 05 00 a9 	cmp    DWORD PTR ds:0x53190,0x531a9
   60f7e:	31 05 00
   60f81:	7c 0a                	jl     0x60f8d
   60f83:	c7 05 90 31 05 00 94 	mov    DWORD PTR ds:0x53190,0x53194
   60f8a:	31 05 00
   60f8d:	c3                   	ret

# Control-word store and shared physics calls · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005dfb1 <.data+0x5dfb1>:
   5dfb1:	89 86 cc 00 00 00    	mov    DWORD PTR [esi+0xcc],eax
   5dfb7:	0f ba e0 00          	bt     eax,0x0
   5dfbb:	72 05                	jb     0x5dfc2
   5dfbd:	e8 5d bd 00 00       	call   0x69d1f
   5dfc2:	e8 ba 38 fd ff       	call   0x31881
   5dfc7:	e8 af 03 00 00       	call   0x5e37b
   5dfcc:	e8 16 00 00 00       	call   0x5dfe7
   5dfd1:	e8 76 28 00 00       	call   0x6084c
   5dfd6:	81 c6 48 01 00 00    	add    esi,0x148
   5dfdc:	59                   	pop    ecx
   5dfdd:	e2 02                	loop   0x5dfe1
   5dfdf:	eb 05                	jmp    0x5dfe6
   5dfe1:	e9 fc fe ff ff       	jmp    0x5dee2
   5dfe6:	c3                   	ret

# Read flags and select track surface · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005e37b <.data+0x5e37b>:
   5e37b:	8b ae cc 00 00 00    	mov    ebp,DWORD PTR [esi+0xcc]
   5e381:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
   5e384:	c1 e8 06             	shr    eax,0x6
   5e387:	6b c0 0e             	imul   eax,eax,0xe
   5e38a:	05 fe 84 06 00       	add    eax,0x684fe
   5e38f:	8b 5e 44             	mov    ebx,DWORD PTR [esi+0x44]
   5e392:	81 fb 70 fe ff ff    	cmp    ebx,0xfffffe70
   5e398:	7c 0e                	jl     0x5e3a8
   5e39a:	81 fb 90 01 00 00    	cmp    ebx,0x190
   5e3a0:	7f 0c                	jg     0x5e3ae
   5e3a2:	0f b7 58 06          	movzx  ebx,WORD PTR [eax+0x6]
   5e3a6:	eb 0c                	jmp    0x5e3b4
   5e3a8:	0f b7 58 04          	movzx  ebx,WORD PTR [eax+0x4]
   5e3ac:	eb 06                	jmp    0x5e3b4
   5e3ae:	0f b7 58 08          	movzx  ebx,WORD PTR [eax+0x8]
   5e3b2:	eb 00                	jmp    0x5e3b4
   5e3b4:	bf 96 d2 04 00       	mov    edi,0x4d296
   5e3b9:	d1 eb                	shr    ebx,1
   5e3bb:	6b db 20             	imul   ebx,ebx,0x20
   5e3be:	03 fb                	add    edi,ebx
   5e3c0:	66 83 7f 1c 00       	cmp    WORD PTR [edi+0x1c],0x0
   5e3c5:	74 10                	je     0x5e3d7
   5e3c7:	0f ba e5 11          	bt     ebp,0x11
   5e3cb:	73 0a                	jae    0x5e3d7
   5e3cd:	0f b7 47 1c          	movzx  eax,WORD PTR [edi+0x1c]
   5e3d1:	89 86 3c 01 00 00    	mov    DWORD PTR [esi+0x13c],eax
   5e3d7:	83 be 3c 01 00 00 00 	cmp    DWORD PTR [esi+0x13c],0x0
   5e3de:	7f 0c                	jg     0x5e3ec
   5e3e0:	c7 86 44 01 00 00 00 	mov    DWORD PTR [esi+0x144],0x0
   5e3e7:	00 00 00
   5e3ea:	eb 46                	jmp    0x5e432
   5e3ec:	81 7e 44 84 fe ff ff 	cmp    DWORD PTR [esi+0x44],0xfffffe84
   5e3f3:	7c 13                	jl     0x5e408
   5e3f5:	81 7e 44 7c 01 00 00 	cmp    DWORD PTR [esi+0x44],0x17c
   5e3fc:	7f 0a                	jg     0x5e408
   5e3fe:	c7 86 3c 01 00 00 00 	mov    DWORD PTR [esi+0x13c],0x0
   5e405:	00 00 00
   5e408:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5e40d:	29 86 3c 01 00 00    	sub    DWORD PTR [esi+0x13c],eax
   5e413:	8b 86 40 01 00 00    	mov    eax,DWORD PTR [esi+0x140]
   5e419:	03 05 00 42 01 00    	add    eax,DWORD PTR ds:0x14200
   5e41f:	83 f8 03             	cmp    eax,0x3
   5e422:	7c 08                	jl     0x5e42c
   5e424:	2b c0                	sub    eax,eax
   5e426:	f7 96 44 01 00 00    	not    DWORD PTR [esi+0x144]
   5e42c:	89 86 40 01 00 00    	mov    DWORD PTR [esi+0x140],eax
   5e432:	8b 46 60             	mov    eax,DWORD PTR [esi+0x60]
   5e435:	03 46 78             	add    eax,DWORD PTR [esi+0x78]
   5e438:	2b 46 7c             	sub    eax,DWORD PTR [esi+0x7c]
   5e43b:	3d 00 00 c2 ff       	cmp    eax,0xffc20000
   5e440:	7c 11                	jl     0x5e453
   5e442:	c7 86 c4 00 00 00 00 	mov    DWORD PTR [esi+0xc4],0x0
   5e449:	00 00 00
   5e44c:	66 83 7f 10 02       	cmp    WORD PTR [edi+0x10],0x2
   5e451:	75 0a                	jne    0x5e45d
   5e453:	c7 86 c4 00 00 00 00 	mov    DWORD PTR [esi+0xc4],0xff240000
   5e45a:	00 24 ff
   5e45d:	8b 46 60             	mov    eax,DWORD PTR [esi+0x60]
   5e460:	03 46 78             	add    eax,DWORD PTR [esi+0x78]
   5e463:	2b 46 7c             	sub    eax,DWORD PTR [esi+0x7c]
   5e466:	2b 46 70             	sub    eax,DWORD PTR [esi+0x70]
   5e469:	c6 05 85 06 05 00 01 	mov    BYTE PTR ds:0x50685,0x1
   5e470:	3d 00 00 02 00       	cmp    eax,0x20000
   5e475:	7c 0c                	jl     0x5e483
   5e477:	bf 76 d2 04 00       	mov    edi,0x4d276
   5e47c:	c6 05 85 06 05 00 00 	mov    BYTE PTR ds:0x50685,0x0
   5e483:	eb 01                	jmp    0x5e486

# Set speed limit and rate, and reduce excess speed · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005e486 <.data+0x5e486>:
   5e486:	8b 47 08             	mov    eax,DWORD PTR [edi+0x8]
   5e489:	66 89 86 ac 00 00 00 	mov    WORD PTR [esi+0xac],ax
   5e490:	8b 07                	mov    eax,DWORD PTR [edi]
   5e492:	8b 5e 34             	mov    ebx,DWORD PTR [esi+0x34]
   5e495:	f7 eb                	imul   ebx
   5e497:	66 8b c2             	mov    ax,dx
   5e49a:	c1 c0 10             	rol    eax,0x10
   5e49d:	66 83 be 18 01 00 00 	cmp    WORD PTR [esi+0x118],0x0
   5e4a4:	00
   5e4a5:	7e 07                	jle    0x5e4ae
   5e4a7:	8b d8                	mov    ebx,eax
   5e4a9:	c1 eb 02             	shr    ebx,0x2
   5e4ac:	03 c3                	add    eax,ebx
   5e4ae:	80 3d 85 06 05 00 01 	cmp    BYTE PTR ds:0x50685,0x1
   5e4b5:	75 07                	jne    0x5e4be
   5e4b7:	8b 5e 6c             	mov    ebx,DWORD PTR [esi+0x6c]
   5e4ba:	d1 fb                	sar    ebx,1
   5e4bc:	2b c3                	sub    eax,ebx
   5e4be:	89 46 3c             	mov    DWORD PTR [esi+0x3c],eax
   5e4c1:	8b 07                	mov    eax,DWORD PTR [edi]
   5e4c3:	8b 5e 38             	mov    ebx,DWORD PTR [esi+0x38]
   5e4c6:	f7 eb                	imul   ebx
   5e4c8:	66 8b c2             	mov    ax,dx
   5e4cb:	c1 c0 10             	rol    eax,0x10
   5e4ce:	66 83 be 18 01 00 00 	cmp    WORD PTR [esi+0x118],0x0
   5e4d5:	00
   5e4d6:	7e 04                	jle    0x5e4dc
   5e4d8:	8b d8                	mov    ebx,eax
   5e4da:	03 c3                	add    eax,ebx
   5e4dc:	80 3d 85 06 05 00 01 	cmp    BYTE PTR ds:0x50685,0x1
   5e4e3:	75 10                	jne    0x5e4f5
   5e4e5:	8b 5e 6c             	mov    ebx,DWORD PTR [esi+0x6c]
   5e4e8:	c1 fb 08             	sar    ebx,0x8
   5e4eb:	0f ba e5 1d          	bt     ebp,0x1d
   5e4ef:	72 02                	jb     0x5e4f3
   5e4f1:	f7 db                	neg    ebx
   5e4f3:	2b c3                	sub    eax,ebx
   5e4f5:	89 46 30             	mov    DWORD PTR [esi+0x30],eax
   5e4f8:	80 3d c0 ca 05 00 00 	cmp    BYTE PTR ds:0x5cac0,0x0
   5e4ff:	75 1a                	jne    0x5e51b
   5e501:	0f ba e5 00          	bt     ebp,0x0
   5e505:	73 14                	jae    0x5e51b
   5e507:	8b 46 3c             	mov    eax,DWORD PTR [esi+0x3c]
   5e50a:	bb 5a 00 00 00       	mov    ebx,0x5a
   5e50f:	f7 eb                	imul   ebx
   5e511:	bb 64 00 00 00       	mov    ebx,0x64
   5e516:	f7 fb                	idiv   ebx
   5e518:	89 46 3c             	mov    DWORD PTR [esi+0x3c],eax
   5e51b:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5e51e:	3b 46 3c             	cmp    eax,DWORD PTR [esi+0x3c]
   5e521:	7e 16                	jle    0x5e539
   5e523:	8b 46 30             	mov    eax,DWORD PTR [esi+0x30]
   5e526:	29 46 2c             	sub    DWORD PTR [esi+0x2c],eax
   5e529:	81 e5 ff ff ff df    	and    ebp,0xdfffffff
   5e52f:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xdfffffff
   5e536:	ff ff df
   5e539:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5e53c:	c1 c8 10             	ror    eax,0x10
   5e53f:	0f bf d0             	movsx  edx,ax
   5e542:	66 2b c0             	sub    ax,ax
   5e545:	8b 5e 34             	mov    ebx,DWORD PTR [esi+0x34]
   5e548:	f7 fb                	idiv   ebx

# Countdown timers, finish guard and throttle · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005eed6 <.data+0x5eed6>:
   5eed6:	83 3d de 93 05 00 00 	cmp    DWORD PTR ds:0x593de,0x0
   5eedd:	7f 79                	jg     0x5ef58
   5eedf:	90                   	nop
   5eee0:	90                   	nop
   5eee1:	90                   	nop
   5eee2:	90                   	nop
   5eee3:	0f ba e5 00          	bt     ebp,0x0
   5eee7:	73 6f                	jae    0x5ef58
   5eee9:	90                   	nop
   5eeea:	90                   	nop
   5eeeb:	90                   	nop
   5eeec:	90                   	nop
   5eeed:	0f ba e5 01          	bt     ebp,0x1
   5eef1:	73 65                	jae    0x5ef58
   5eef3:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5eef8:	83 3d de 11 05 00 00 	cmp    DWORD PTR ds:0x511de,0x0
   5eeff:	7e 06                	jle    0x5ef07
   5ef01:	29 05 de 11 05 00    	sub    DWORD PTR ds:0x511de,eax
   5ef07:	83 3d e2 11 05 00 00 	cmp    DWORD PTR ds:0x511e2,0x0
   5ef0e:	7e 06                	jle    0x5ef16
   5ef10:	29 05 e2 11 05 00    	sub    DWORD PTR ds:0x511e2,eax
   5ef16:	81 3d da 11 05 00 00 	cmp    DWORD PTR ds:0x511da,0xf000
   5ef1d:	f0 00 00
   5ef20:	7c 36                	jl     0x5ef58
   5ef22:	81 3d da 11 05 00 00 	cmp    DWORD PTR ds:0x511da,0x12000
   5ef29:	20 01 00
   5ef2c:	7f 16                	jg     0x5ef44
   5ef2e:	c7 05 de 11 05 00 c8 	mov    DWORD PTR ds:0x511de,0xc8
   5ef35:	00 00 00
   5ef38:	c7 05 da 11 05 00 00 	mov    DWORD PTR ds:0x511da,0x0
   5ef3f:	00 00 00
   5ef42:	eb 14                	jmp    0x5ef58
   5ef44:	c7 05 e2 11 05 00 c8 	mov    DWORD PTR ds:0x511e2,0xc8
   5ef4b:	00 00 00
   5ef4e:	c7 05 da 11 05 00 00 	mov    DWORD PTR ds:0x511da,0x0
   5ef55:	00 00 00
   5ef58:	0f ba e5 00          	bt     ebp,0x0
   5ef5c:	73 19                	jae    0x5ef77
   5ef5e:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   5ef65:	74 10                	je     0x5ef77
   5ef67:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xdfffffff
   5ef6e:	ff ff df
   5ef71:	81 e5 ff ff ff df    	and    ebp,0xdfffffff
   5ef77:	0f ba e5 1d          	bt     ebp,0x1d
   5ef7b:	73 69                	jae    0x5efe6
   5ef7d:	90                   	nop
   5ef7e:	90                   	nop
   5ef7f:	90                   	nop
   5ef80:	90                   	nop
   5ef81:	8d 5e 2c             	lea    ebx,[esi+0x2c]
   5ef84:	83 3d de 93 05 00 00 	cmp    DWORD PTR ds:0x593de,0x0
   5ef8b:	7e 11                	jle    0x5ef9e
   5ef8d:	0f ba e5 00          	bt     ebp,0x0
   5ef91:	73 53                	jae    0x5efe6
   5ef93:	0f ba e5 01          	bt     ebp,0x1
   5ef97:	73 4d                	jae    0x5efe6
   5ef99:	bb da 11 05 00       	mov    ebx,0x511da
   5ef9e:	8b 46 30             	mov    eax,DWORD PTR [esi+0x30]
   5efa1:	0f af 05 00 42 01 00 	imul   eax,DWORD PTR ds:0x14200
   5efa8:	0f ba e5 00          	bt     ebp,0x0
   5efac:	73 1e                	jae    0x5efcc
   5efae:	0f ba e5 01          	bt     ebp,0x1
   5efb2:	73 18                	jae    0x5efcc
   5efb4:	83 3d de 11 05 00 00 	cmp    DWORD PTR ds:0x511de,0x0
   5efbb:	7e 03                	jle    0x5efc0
   5efbd:	c1 e0 02             	shl    eax,0x2
   5efc0:	83 3d e2 11 05 00 00 	cmp    DWORD PTR ds:0x511e2,0x0
   5efc7:	7e 03                	jle    0x5efcc
   5efc9:	c1 e8 02             	shr    eax,0x2
   5efcc:	03 03                	add    eax,DWORD PTR [ebx]
   5efce:	3b 46 3c             	cmp    eax,DWORD PTR [esi+0x3c]
   5efd1:	7e 03                	jle    0x5efd6
   5efd3:	8b 46 3c             	mov    eax,DWORD PTR [esi+0x3c]
   5efd6:	89 03                	mov    DWORD PTR [ebx],eax
   5efd8:	eb 63                	jmp    0x5f03d

# Coasting, brake and return to steering · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005efe6 <.data+0x5efe6>:
   5efe6:	8d 4e 2c             	lea    ecx,[esi+0x2c]
   5efe9:	83 3d de 93 05 00 00 	cmp    DWORD PTR ds:0x593de,0x0
   5eff0:	7e 11                	jle    0x5f003
   5eff2:	0f ba e5 00          	bt     ebp,0x0
   5eff6:	73 45                	jae    0x5f03d
   5eff8:	0f ba e5 01          	bt     ebp,0x1
   5effc:	73 3f                	jae    0x5f03d
   5effe:	b9 da 11 05 00       	mov    ecx,0x511da
   5f003:	8b 01                	mov    eax,DWORD PTR [ecx]
   5f005:	8b 5e 30             	mov    ebx,DWORD PTR [esi+0x30]
   5f008:	0f af 1d 00 42 01 00 	imul   ebx,DWORD PTR ds:0x14200
   5f00f:	2b c3                	sub    eax,ebx
   5f011:	0f ba e5 1c          	bt     ebp,0x1c
   5f015:	73 1a                	jae    0x5f031
   5f017:	6b db 03             	imul   ebx,ebx,0x3
   5f01a:	2b c3                	sub    eax,ebx
   5f01c:	c7 86 f0 00 00 00 00 	mov    DWORD PTR [esi+0xf0],0x0
   5f023:	00 00 00
   5f026:	83 7e 2c 00          	cmp    DWORD PTR [esi+0x2c],0x0
   5f02a:	7e 05                	jle    0x5f031
   5f02c:	e8 cd 29 fd ff       	call   0x319fe
   5f031:	83 f8 00             	cmp    eax,0x0
   5f034:	7d 05                	jge    0x5f03b
   5f036:	b8 00 00 00 00       	mov    eax,0x0
   5f03b:	89 01                	mov    DWORD PTR [ecx],eax
   5f03d:	83 7e 2c 00          	cmp    DWORD PTR [esi+0x2c],0x0
   5f041:	75 0c                	jne    0x5f04f
   5f043:	c7 46 4c 00 00 00 00 	mov    DWORD PTR [esi+0x4c],0x0
   5f04a:	e9 96 02 00 00       	jmp    0x5f2e5

# Steering command and lateral rate · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005f04f <.data+0x5f04f>:
   5f04f:	8b c5                	mov    eax,ebp
   5f051:	25 00 00 00 c0       	and    eax,0xc0000000
   5f056:	3d 00 00 00 c0       	cmp    eax,0xc0000000
   5f05b:	75 10                	jne    0x5f06d
   5f05d:	81 e5 ff ff ff 3f    	and    ebp,0x3fffffff
   5f063:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0x3fffffff
   5f06a:	ff ff 3f
   5f06d:	0f ba e5 1f          	bt     ebp,0x1f
   5f071:	72 65                	jb     0x5f0d8
   5f073:	0f ba e5 1e          	bt     ebp,0x1e
   5f077:	72 5f                	jb     0x5f0d8
   5f079:	66 c7 86 98 00 00 00 	mov    WORD PTR [esi+0x98],0x0
   5f080:	00 00
   5f082:	c7 46 74 00 00 00 00 	mov    DWORD PTR [esi+0x74],0x0
   5f089:	8b 46 40             	mov    eax,DWORD PTR [esi+0x40]
   5f08c:	29 46 2c             	sub    DWORD PTR [esi+0x2c],eax
   5f08f:	c7 46 40 00 00 00 00 	mov    DWORD PTR [esi+0x40],0x0
   5f096:	8b 46 4c             	mov    eax,DWORD PTR [esi+0x4c]
   5f099:	83 f8 00             	cmp    eax,0x0
   5f09c:	7f 1d                	jg     0x5f0bb
   5f09e:	8b 5e 50             	mov    ebx,DWORD PTR [esi+0x50]
   5f0a1:	c1 eb 02             	shr    ebx,0x2
   5f0a4:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   5f0aa:	03 c3                	add    eax,ebx
   5f0ac:	49                   	dec    ecx
   5f0ad:	75 fb                	jne    0x5f0aa
   5f0af:	83 f8 00             	cmp    eax,0x0
   5f0b2:	7e 24                	jle    0x5f0d8
   5f0b4:	b8 00 00 00 00       	mov    eax,0x0
   5f0b9:	eb 1d                	jmp    0x5f0d8
   5f0bb:	8b 5e 50             	mov    ebx,DWORD PTR [esi+0x50]
   5f0be:	c1 eb 02             	shr    ebx,0x2
   5f0c1:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   5f0c7:	2b c3                	sub    eax,ebx
   5f0c9:	49                   	dec    ecx
   5f0ca:	75 fb                	jne    0x5f0c7
   5f0cc:	83 f8 00             	cmp    eax,0x0
   5f0cf:	7d 07                	jge    0x5f0d8
   5f0d1:	b8 00 00 00 00       	mov    eax,0x0
   5f0d6:	eb 00                	jmp    0x5f0d8
   5f0d8:	0f ba e5 1f          	bt     ebp,0x1f
   5f0dc:	0f 83 00 01 00 00    	jae    0x5f1e2
   5f0e2:	8b 4e 4c             	mov    ecx,DWORD PTR [esi+0x4c]
   5f0e5:	8b 5e 50             	mov    ebx,DWORD PTR [esi+0x50]
   5f0e8:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5f0ed:	2b cb                	sub    ecx,ebx
   5f0ef:	48                   	dec    eax
   5f0f0:	75 fb                	jne    0x5f0ed
   5f0f2:	8b 5e 5c             	mov    ebx,DWORD PTR [esi+0x5c]
   5f0f5:	f7 db                	neg    ebx
   5f0f7:	3b cb                	cmp    ecx,ebx
   5f0f9:	7d 1d                	jge    0x5f118
   5f0fb:	8b cb                	mov    ecx,ebx
   5f0fd:	8b 56 2c             	mov    edx,DWORD PTR [esi+0x2c]
   5f100:	8b 46 3c             	mov    eax,DWORD PTR [esi+0x3c]
   5f103:	2d 00 80 02 00       	sub    eax,0x28000
   5f108:	3b d0                	cmp    edx,eax
   5f10a:	7c 0c                	jl     0x5f118
   5f10c:	8b 96 d0 00 00 00    	mov    edx,DWORD PTR [esi+0xd0]
   5f112:	0f ba e2 1f          	bt     edx,0x1f
   5f116:	72 1f                	jb     0x5f137
   5f118:	8b 46 40             	mov    eax,DWORD PTR [esi+0x40]
   5f11b:	29 46 2c             	sub    DWORD PTR [esi+0x2c],eax
   5f11e:	c7 46 40 00 00 00 00 	mov    DWORD PTR [esi+0x40],0x0
   5f125:	66 c7 86 98 00 00 00 	mov    WORD PTR [esi+0x98],0x0
   5f12c:	00 00
   5f12e:	c7 46 74 00 00 00 00 	mov    DWORD PTR [esi+0x74],0x0
   5f135:	eb 5e                	jmp    0x5f195
   5f137:	8b 15 00 42 01 00    	mov    edx,DWORD PTR ds:0x14200
   5f13d:	66 01 96 98 00 00 00 	add    WORD PTR [esi+0x98],dx
   5f144:	0f bf 86 9a 00 00 00 	movsx  eax,WORD PTR [esi+0x9a]
   5f14b:	f7 6f 04             	imul   DWORD PTR [edi+0x4]
   5f14e:	c1 f8 10             	sar    eax,0x10
   5f151:	66 39 86 98 00 00 00 	cmp    WORD PTR [esi+0x98],ax
   5f158:	7c 3b                	jl     0x5f195
   5f15a:	51                   	push   ecx
   5f15b:	f7 d9                	neg    ecx
   5f15d:	89 4e 74             	mov    DWORD PTR [esi+0x74],ecx
   5f160:	59                   	pop    ecx
   5f161:	8b 5e 30             	mov    ebx,DWORD PTR [esi+0x30]
   5f164:	0f b7 c3             	movzx  eax,bx
   5f167:	c1 c0 10             	rol    eax,0x10
   5f16a:	c1 cb 10             	ror    ebx,0x10
   5f16d:	0f b7 d3             	movzx  edx,bx
   5f170:	8b 5f 0c             	mov    ebx,DWORD PTR [edi+0xc]
   5f173:	f7 fb                	idiv   ebx
   5f175:	8b d8                	mov    ebx,eax
   5f177:	03 5e 40             	add    ebx,DWORD PTR [esi+0x40]
   5f17a:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5f17d:	c1 e8 02             	shr    eax,0x2
   5f180:	3b d8                	cmp    ebx,eax
   5f182:	7c 04                	jl     0x5f188
   5f184:	8b d8                	mov    ebx,eax
   5f186:	eb 0a                	jmp    0x5f192
   5f188:	c7 86 f0 00 00 00 00 	mov    DWORD PTR [esi+0xf0],0x0
   5f18f:	00 00 00
   5f192:	89 5e 40             	mov    DWORD PTR [esi+0x40],ebx
   5f195:	0f ba a6 d0 00 00 00 	bt     DWORD PTR [esi+0xd0],0x1f
   5f19c:	1f
   5f19d:	72 3b                	jb     0x5f1da
   5f19f:	8b 46 4c             	mov    eax,DWORD PTR [esi+0x4c]
   5f1a2:	03 86 8c 00 00 00    	add    eax,DWORD PTR [esi+0x8c]
   5f1a8:	89 86 90 00 00 00    	mov    DWORD PTR [esi+0x90],eax
   5f1ae:	c7 86 8c 00 00 00 00 	mov    DWORD PTR [esi+0x8c],0x0
   5f1b5:	00 00 00
   5f1b8:	b8 00 00 1e 00       	mov    eax,0x1e0000
   5f1bd:	8b 5f 0c             	mov    ebx,DWORD PTR [edi+0xc]
   5f1c0:	83 be 08 01 00 00 00 	cmp    DWORD PTR [esi+0x108],0x0
   5f1c7:	7e 03                	jle    0x5f1cc
   5f1c9:	c1 e3 03             	shl    ebx,0x3
   5f1cc:	f7 eb                	imul   ebx
   5f1ce:	66 8b c2             	mov    ax,dx
   5f1d1:	c1 c0 10             	rol    eax,0x10
   5f1d4:	89 86 94 00 00 00    	mov    DWORD PTR [esi+0x94],eax
   5f1da:	89 4e 4c             	mov    DWORD PTR [esi+0x4c],ecx
   5f1dd:	e9 03 01 00 00       	jmp    0x5f2e5
   5f1e2:	0f ba e5 1e          	bt     ebp,0x1e
   5f1e6:	0f 83 f9 00 00 00    	jae    0x5f2e5
   5f1ec:	8b 4e 4c             	mov    ecx,DWORD PTR [esi+0x4c]
   5f1ef:	8b 5e 50             	mov    ebx,DWORD PTR [esi+0x50]
   5f1f2:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5f1f7:	03 cb                	add    ecx,ebx
   5f1f9:	48                   	dec    eax
   5f1fa:	75 fb                	jne    0x5f1f7
   5f1fc:	8b 5e 5c             	mov    ebx,DWORD PTR [esi+0x5c]
   5f1ff:	3b cb                	cmp    ecx,ebx
   5f201:	7e 1d                	jle    0x5f220
   5f203:	8b cb                	mov    ecx,ebx
   5f205:	8b 56 2c             	mov    edx,DWORD PTR [esi+0x2c]
   5f208:	8b 46 3c             	mov    eax,DWORD PTR [esi+0x3c]
   5f20b:	2d 00 80 02 00       	sub    eax,0x28000
   5f210:	3b d0                	cmp    edx,eax
   5f212:	7c 0c                	jl     0x5f220
   5f214:	8b 96 d0 00 00 00    	mov    edx,DWORD PTR [esi+0xd0]
   5f21a:	0f ba e2 1e          	bt     edx,0x1e
   5f21e:	72 1f                	jb     0x5f23f
   5f220:	8b 46 40             	mov    eax,DWORD PTR [esi+0x40]
   5f223:	29 46 2c             	sub    DWORD PTR [esi+0x2c],eax
   5f226:	c7 46 40 00 00 00 00 	mov    DWORD PTR [esi+0x40],0x0
   5f22d:	66 c7 86 98 00 00 00 	mov    WORD PTR [esi+0x98],0x0
   5f234:	00 00
   5f236:	c7 46 74 00 00 00 00 	mov    DWORD PTR [esi+0x74],0x0
   5f23d:	eb 5e                	jmp    0x5f29d
   5f23f:	8b 15 00 42 01 00    	mov    edx,DWORD PTR ds:0x14200
   5f245:	66 01 96 98 00 00 00 	add    WORD PTR [esi+0x98],dx
   5f24c:	0f bf 86 9a 00 00 00 	movsx  eax,WORD PTR [esi+0x9a]
   5f253:	f7 6f 04             	imul   DWORD PTR [edi+0x4]
   5f256:	c1 f8 10             	sar    eax,0x10
   5f259:	66 39 86 98 00 00 00 	cmp    WORD PTR [esi+0x98],ax
   5f260:	7c 3b                	jl     0x5f29d
   5f262:	51                   	push   ecx
   5f263:	f7 d9                	neg    ecx
   5f265:	89 4e 74             	mov    DWORD PTR [esi+0x74],ecx
   5f268:	59                   	pop    ecx
   5f269:	8b 5e 30             	mov    ebx,DWORD PTR [esi+0x30]
   5f26c:	0f b7 c3             	movzx  eax,bx
   5f26f:	c1 c0 10             	rol    eax,0x10
   5f272:	c1 cb 10             	ror    ebx,0x10
   5f275:	0f b7 d3             	movzx  edx,bx
   5f278:	8b 5f 0c             	mov    ebx,DWORD PTR [edi+0xc]
   5f27b:	f7 fb                	idiv   ebx
   5f27d:	8b d8                	mov    ebx,eax
   5f27f:	03 5e 40             	add    ebx,DWORD PTR [esi+0x40]
   5f282:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5f285:	c1 e8 02             	shr    eax,0x2
   5f288:	3b d8                	cmp    ebx,eax
   5f28a:	7c 04                	jl     0x5f290
   5f28c:	8b d8                	mov    ebx,eax
   5f28e:	eb 0a                	jmp    0x5f29a
   5f290:	c7 86 f0 00 00 00 00 	mov    DWORD PTR [esi+0xf0],0x0
   5f297:	00 00 00
   5f29a:	89 5e 40             	mov    DWORD PTR [esi+0x40],ebx
   5f29d:	0f ba a6 d0 00 00 00 	bt     DWORD PTR [esi+0xd0],0x1e
   5f2a4:	1e
   5f2a5:	72 3b                	jb     0x5f2e2
   5f2a7:	8b 46 4c             	mov    eax,DWORD PTR [esi+0x4c]
   5f2aa:	03 86 8c 00 00 00    	add    eax,DWORD PTR [esi+0x8c]
   5f2b0:	89 86 90 00 00 00    	mov    DWORD PTR [esi+0x90],eax
   5f2b6:	c7 86 8c 00 00 00 00 	mov    DWORD PTR [esi+0x8c],0x0
   5f2bd:	00 00 00
   5f2c0:	b8 00 00 1e 00       	mov    eax,0x1e0000
   5f2c5:	8b 5f 0c             	mov    ebx,DWORD PTR [edi+0xc]
   5f2c8:	83 be 08 01 00 00 00 	cmp    DWORD PTR [esi+0x108],0x0
   5f2cf:	7e 03                	jle    0x5f2d4
   5f2d1:	c1 e3 03             	shl    ebx,0x3
   5f2d4:	f7 eb                	imul   ebx
   5f2d6:	66 8b c2             	mov    ax,dx
   5f2d9:	c1 c0 10             	rol    eax,0x10
   5f2dc:	89 86 94 00 00 00    	mov    DWORD PTR [esi+0x94],eax
   5f2e2:	89 4e 4c             	mov    DWORD PTR [esi+0x4c],ecx

# First lateral collision response · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005f36e <.data+0x5f36e>:
   5f36e:	0f ba e5 16          	bt     ebp,0x16
   5f372:	0f 83 a7 00 00 00    	jae    0x5f41f
   5f378:	0f ba e5 11          	bt     ebp,0x11
   5f37c:	73 0d                	jae    0x5f38b
   5f37e:	83 7e 4c 00          	cmp    DWORD PTR [esi+0x4c],0x0
   5f382:	7d 07                	jge    0x5f38b
   5f384:	c7 46 4c 00 00 01 00 	mov    DWORD PTR [esi+0x4c],0x10000
   5f38b:	33 c0                	xor    eax,eax
   5f38d:	0f ba e5 11          	bt     ebp,0x11
   5f391:	72 18                	jb     0x5f3ab
   5f393:	8b 46 4c             	mov    eax,DWORD PTR [esi+0x4c]
   5f396:	83 f8 00             	cmp    eax,0x0
   5f399:	7d 02                	jge    0x5f39d
   5f39b:	f7 d8                	neg    eax
   5f39d:	c1 c0 10             	rol    eax,0x10
   5f3a0:	0f b7 d0             	movzx  edx,ax
   5f3a3:	66 33 c0             	xor    ax,ax
   5f3a6:	8b 5e 54             	mov    ebx,DWORD PTR [esi+0x54]
   5f3a9:	f7 fb                	idiv   ebx
   5f3ab:	83 be 00 01 00 00 ff 	cmp    DWORD PTR [esi+0x100],0xffffffff
   5f3b2:	74 05                	je     0x5f3b9
   5f3b4:	05 33 83 00 00       	add    eax,0x8333
   5f3b9:	05 00 40 00 00       	add    eax,0x4000
   5f3be:	3d 00 80 01 00       	cmp    eax,0x18000
   5f3c3:	7e 05                	jle    0x5f3ca
   5f3c5:	b8 00 80 01 00       	mov    eax,0x18000
   5f3ca:	bb f0 00 00 00       	mov    ebx,0xf0
   5f3cf:	f7 eb                	imul   ebx
   5f3d1:	89 86 bc 00 00 00    	mov    DWORD PTR [esi+0xbc],eax
   5f3d7:	c7 86 c0 00 00 00 00 	mov    DWORD PTR [esi+0xc0],0x0
   5f3de:	00 00 00
   5f3e1:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xffbfffff
   5f3e8:	ff bf ff
   5f3eb:	66 83 be 1c 01 00 00 	cmp    WORD PTR [esi+0x11c],0x0
   5f3f2:	00
   5f3f3:	7e 06                	jle    0x5f3fb
   5f3f5:	0f ba e5 0e          	bt     ebp,0xe
   5f3f9:	72 10                	jb     0x5f40b
   5f3fb:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5f3fe:	d1 f8                	sar    eax,1
   5f400:	29 46 2c             	sub    DWORD PTR [esi+0x2c],eax
   5f403:	8b 46 40             	mov    eax,DWORD PTR [esi+0x40]
   5f406:	d1 f8                	sar    eax,1
   5f408:	29 46 40             	sub    DWORD PTR [esi+0x40],eax
   5f40b:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   5f412:	01
   5f413:	73 0a                	jae    0x5f41f
   5f415:	c7 05 d8 84 06 00 ea 	mov    DWORD PTR ds:0x684d8,0x684ea
   5f41c:	84 06 00
   5f41f:	83 be bc 00 00 00 00 	cmp    DWORD PTR [esi+0xbc],0x0
   5f426:	74 7a                	je     0x5f4a2
   5f428:	90                   	nop
   5f429:	90                   	nop
   5f42a:	90                   	nop
   5f42b:	90                   	nop
   5f42c:	7c 74                	jl     0x5f4a2
   5f42e:	c7 86 08 01 00 00 00 	mov    DWORD PTR [esi+0x108],0x0
   5f435:	00 00 00
   5f438:	66 c7 86 98 00 00 00 	mov    WORD PTR [esi+0x98],0x0
   5f43f:	00 00
   5f441:	c7 46 74 00 00 00 00 	mov    DWORD PTR [esi+0x74],0x0
   5f448:	c7 86 8c 00 00 00 00 	mov    DWORD PTR [esi+0x8c],0x0
   5f44f:	00 00 00
   5f452:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   5f458:	8b 86 bc 00 00 00    	mov    eax,DWORD PTR [esi+0xbc]
   5f45e:	2b 86 c0 00 00 00    	sub    eax,DWORD PTR [esi+0xc0]
   5f464:	99                   	cdq
   5f465:	bb 0a 00 00 00       	mov    ebx,0xa
   5f46a:	f7 fb                	idiv   ebx
   5f46c:	01 86 c0 00 00 00    	add    DWORD PTR [esi+0xc0],eax
   5f472:	c1 c8 10             	ror    eax,0x10
   5f475:	0f bf d0             	movsx  edx,ax
   5f478:	66 33 c0             	xor    ax,ax
   5f47b:	01 46 48             	add    DWORD PTR [esi+0x48],eax
   5f47e:	11 56 44             	adc    DWORD PTR [esi+0x44],edx
   5f481:	8b 86 bc 00 00 00    	mov    eax,DWORD PTR [esi+0xbc]
   5f487:	2d 00 00 02 00       	sub    eax,0x20000
   5f48c:	39 86 c0 00 00 00    	cmp    DWORD PTR [esi+0xc0],eax
   5f492:	7c 0c                	jl     0x5f4a0
   5f494:	c7 86 bc 00 00 00 00 	mov    DWORD PTR [esi+0xbc],0x0
   5f49b:	00 00 00
   5f49e:	eb 02                	jmp    0x5f4a2
   5f4a0:	e2 b6                	loop   0x5f458

# Mirrored lateral collision response · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005f4a2 <.data+0x5f4a2>:
   5f4a2:	0f ba e5 15          	bt     ebp,0x15
   5f4a6:	0f 83 a7 00 00 00    	jae    0x5f553
   5f4ac:	0f ba e5 11          	bt     ebp,0x11
   5f4b0:	73 0d                	jae    0x5f4bf
   5f4b2:	83 7e 4c 00          	cmp    DWORD PTR [esi+0x4c],0x0
   5f4b6:	7e 07                	jle    0x5f4bf
   5f4b8:	c7 46 4c 00 00 ff ff 	mov    DWORD PTR [esi+0x4c],0xffff0000
   5f4bf:	33 c0                	xor    eax,eax
   5f4c1:	0f ba e5 11          	bt     ebp,0x11
   5f4c5:	72 18                	jb     0x5f4df
   5f4c7:	8b 46 4c             	mov    eax,DWORD PTR [esi+0x4c]
   5f4ca:	83 f8 00             	cmp    eax,0x0
   5f4cd:	7d 02                	jge    0x5f4d1
   5f4cf:	f7 d8                	neg    eax
   5f4d1:	c1 c0 10             	rol    eax,0x10
   5f4d4:	0f b7 d0             	movzx  edx,ax
   5f4d7:	66 33 c0             	xor    ax,ax
   5f4da:	8b 5e 54             	mov    ebx,DWORD PTR [esi+0x54]
   5f4dd:	f7 fb                	idiv   ebx
   5f4df:	83 be 00 01 00 00 ff 	cmp    DWORD PTR [esi+0x100],0xffffffff
   5f4e6:	74 05                	je     0x5f4ed
   5f4e8:	05 33 83 00 00       	add    eax,0x8333
   5f4ed:	05 00 40 00 00       	add    eax,0x4000
   5f4f2:	3d 00 80 01 00       	cmp    eax,0x18000
   5f4f7:	7e 05                	jle    0x5f4fe
   5f4f9:	b8 00 80 01 00       	mov    eax,0x18000
   5f4fe:	bb 10 ff ff ff       	mov    ebx,0xffffff10
   5f503:	f7 eb                	imul   ebx
   5f505:	89 86 bc 00 00 00    	mov    DWORD PTR [esi+0xbc],eax
   5f50b:	c7 86 c0 00 00 00 00 	mov    DWORD PTR [esi+0xc0],0x0
   5f512:	00 00 00
   5f515:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xffdfffff
   5f51c:	ff df ff
   5f51f:	66 83 be 1c 01 00 00 	cmp    WORD PTR [esi+0x11c],0x0
   5f526:	00
   5f527:	7e 06                	jle    0x5f52f
   5f529:	0f ba e5 0e          	bt     ebp,0xe
   5f52d:	72 10                	jb     0x5f53f
   5f52f:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5f532:	d1 f8                	sar    eax,1
   5f534:	29 46 2c             	sub    DWORD PTR [esi+0x2c],eax
   5f537:	8b 46 40             	mov    eax,DWORD PTR [esi+0x40]
   5f53a:	d1 f8                	sar    eax,1
   5f53c:	29 46 40             	sub    DWORD PTR [esi+0x40],eax
   5f53f:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   5f546:	01
   5f547:	73 0a                	jae    0x5f553
   5f549:	c7 05 d8 84 06 00 ea 	mov    DWORD PTR ds:0x684d8,0x684ea
   5f550:	84 06 00
   5f553:	83 be bc 00 00 00 00 	cmp    DWORD PTR [esi+0xbc],0x0
   5f55a:	74 7a                	je     0x5f5d6
   5f55c:	90                   	nop
   5f55d:	90                   	nop
   5f55e:	90                   	nop
   5f55f:	90                   	nop
   5f560:	7f 74                	jg     0x5f5d6
   5f562:	c7 86 08 01 00 00 00 	mov    DWORD PTR [esi+0x108],0x0
   5f569:	00 00 00
   5f56c:	66 c7 86 98 00 00 00 	mov    WORD PTR [esi+0x98],0x0
   5f573:	00 00
   5f575:	c7 46 74 00 00 00 00 	mov    DWORD PTR [esi+0x74],0x0
   5f57c:	c7 86 8c 00 00 00 00 	mov    DWORD PTR [esi+0x8c],0x0
   5f583:	00 00 00
   5f586:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   5f58c:	8b 86 bc 00 00 00    	mov    eax,DWORD PTR [esi+0xbc]
   5f592:	2b 86 c0 00 00 00    	sub    eax,DWORD PTR [esi+0xc0]
   5f598:	99                   	cdq
   5f599:	bb 0a 00 00 00       	mov    ebx,0xa
   5f59e:	f7 fb                	idiv   ebx
   5f5a0:	01 86 c0 00 00 00    	add    DWORD PTR [esi+0xc0],eax
   5f5a6:	c1 c8 10             	ror    eax,0x10
   5f5a9:	0f bf d0             	movsx  edx,ax
   5f5ac:	66 33 c0             	xor    ax,ax
   5f5af:	01 46 48             	add    DWORD PTR [esi+0x48],eax
   5f5b2:	11 56 44             	adc    DWORD PTR [esi+0x44],edx
   5f5b5:	8b 86 bc 00 00 00    	mov    eax,DWORD PTR [esi+0xbc]
   5f5bb:	05 00 00 02 00       	add    eax,0x20000
   5f5c0:	39 86 c0 00 00 00    	cmp    DWORD PTR [esi+0xc0],eax
   5f5c6:	7f 0c                	jg     0x5f5d4
   5f5c8:	c7 86 bc 00 00 00 00 	mov    DWORD PTR [esi+0xbc],0x0
   5f5cf:	00 00 00
   5f5d2:	eb 02                	jmp    0x5f5d6
   5f5d4:	e2 b6                	loop   0x5f58c

# Pending replacement of forward speed · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005f5d6 <.data+0x5f5d6>:
   5f5d6:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xff9fffff
   5f5dd:	ff 9f ff
   5f5e0:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xfffdbfff
   5f5e7:	bf fd ff
   5f5ea:	8b 86 00 01 00 00    	mov    eax,DWORD PTR [esi+0x100]
   5f5f0:	83 f8 ff             	cmp    eax,0xffffffff
   5f5f3:	74 0a                	je     0x5f5ff
   5f5f5:	c7 86 00 01 00 00 ff 	mov    DWORD PTR [esi+0x100],0xffffffff
   5f5fc:	ff ff ff
   5f5ff:	8b 86 04 01 00 00    	mov    eax,DWORD PTR [esi+0x104]
   5f605:	83 f8 ff             	cmp    eax,0xffffffff
   5f608:	7e 20                	jle    0x5f62a
   5f60a:	3d 00 00 0a 00       	cmp    eax,0xa0000
   5f60f:	7c 05                	jl     0x5f616
   5f611:	b8 00 00 0a 00       	mov    eax,0xa0000
   5f616:	89 46 2c             	mov    DWORD PTR [esi+0x2c],eax
   5f619:	c7 46 40 00 00 00 00 	mov    DWORD PTR [esi+0x40],0x0
   5f620:	c7 86 04 01 00 00 ff 	mov    DWORD PTR [esi+0x104],0xffffffff
   5f627:	ff ff ff

# Brake effects helper · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000319fe <.data+0x319fe>:
   319fe:	53                   	push   ebx
   319ff:	66 bb 18 01          	mov    bx,0x118
   31a03:	66 89 9e 2e 01 00 00 	mov    WORD PTR [esi+0x12e],bx
   31a0a:	bb 00 00 00 00       	mov    ebx,0x0
   31a0f:	66 89 9e 30 01 00 00 	mov    WORD PTR [esi+0x130],bx
   31a16:	66 c7 86 2c 01 00 00 	mov    WORD PTR [esi+0x12c],0x29
   31a1d:	29 00
   31a1f:	66 c7 86 32 01 00 00 	mov    WORD PTR [esi+0x132],0x30
   31a26:	30 00
   31a28:	5b                   	pop    ebx
   31a29:	c3                   	ret

# Track object overlap · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005a06e <.data+0x5a06e>:
   5a06e:	bd 98 f6 04 00       	mov    ebp,0x4f698
   5a073:	b9 08 00 00 00       	mov    ecx,0x8
   5a078:	51                   	push   ecx
   5a079:	0f ba a5 d0 00 00 00 	bt     DWORD PTR [ebp+0xd0],0x17
   5a080:	17
   5a081:	0f 82 ab 03 00 00    	jb     0x5a432
   5a087:	be b4 70 05 00       	mov    esi,0x570b4
   5a08c:	c7 05 98 cd 04 00 00 	mov    DWORD PTR ds:0x4cd98,0x0
   5a093:	00 00 00
   5a096:	8b 45 24             	mov    eax,DWORD PTR [ebp+0x24]
   5a099:	66 83 3e ff          	cmp    WORD PTR [esi],0xffff
   5a09d:	75 29                	jne    0x5a0c8
   5a09f:	83 3d 98 cd 04 00 00 	cmp    DWORD PTR ds:0x4cd98,0x0
   5a0a6:	0f 85 86 03 00 00    	jne    0x5a432
   5a0ac:	50                   	push   eax
   5a0ad:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   5a0b2:	2d fe 84 06 00       	sub    eax,0x684fe
   5a0b7:	99                   	cdq
   5a0b8:	bb 0e 00 00 00       	mov    ebx,0xe
   5a0bd:	f7 fb                	idiv   ebx
   5a0bf:	6b c0 40             	imul   eax,eax,0x40
   5a0c2:	a3 98 cd 04 00       	mov    ds:0x4cd98,eax
   5a0c7:	58                   	pop    eax
   5a0c8:	0f b7 1e             	movzx  ebx,WORD PTR [esi]
   5a0cb:	81 fb 00 10 00 00    	cmp    ebx,0x1000
   5a0d1:	0f 8d 53 03 00 00    	jge    0x5a42a
   5a0d7:	6b db 24             	imul   ebx,ebx,0x24
   5a0da:	81 c3 ee bc 04 00    	add    ebx,0x4bcee
   5a0e0:	0f b7 53 02          	movzx  edx,WORD PTR [ebx+0x2]
   5a0e4:	33 d2                	xor    edx,edx
   5a0e6:	03 56 06             	add    edx,DWORD PTR [esi+0x6]
   5a0e9:	03 15 98 cd 04 00    	add    edx,DWORD PTR ds:0x4cd98
   5a0ef:	3b d0                	cmp    edx,eax
   5a0f1:	0f 8c 33 03 00 00    	jl     0x5a42a
   5a0f7:	83 c0 14             	add    eax,0x14
   5a0fa:	0f b7 53 02          	movzx  edx,WORD PTR [ebx+0x2]
   5a0fe:	f7 da                	neg    edx
   5a100:	03 56 06             	add    edx,DWORD PTR [esi+0x6]
   5a103:	03 15 98 cd 04 00    	add    edx,DWORD PTR ds:0x4cd98
   5a109:	a3 a0 cd 04 00       	mov    ds:0x4cda0,eax
   5a10e:	89 15 9c cd 04 00    	mov    DWORD PTR ds:0x4cd9c,edx
   5a114:	3b d0                	cmp    edx,eax
   5a116:	0f 8f 0e 03 00 00    	jg     0x5a42a
   5a11c:	0f b7 3b             	movzx  edi,WORD PTR [ebx]
   5a11f:	66 89 3d 74 ce 04 00 	mov    WORD PTR ds:0x4ce74,di
   5a126:	c1 cf 0c             	ror    edi,0xc
   5a129:	83 c3 04             	add    ebx,0x4
   5a12c:	b9 04 00 00 00       	mov    ecx,0x4
   5a131:	83 3b ff             	cmp    DWORD PTR [ebx],0xffffffff
   5a134:	0f 84 f0 02 00 00    	je     0x5a42a
   5a13a:	0f bf 46 02          	movsx  eax,WORD PTR [esi+0x2]
   5a13e:	2d 90 01 00 00       	sub    eax,0x190
   5a143:	66 03 03             	add    ax,WORD PTR [ebx]
   5a146:	8b 55 44             	mov    edx,DWORD PTR [ebp+0x44]
   5a149:	66 83 c2 29          	add    dx,0x29
   5a14d:	66 3b c2             	cmp    ax,dx
   5a150:	0f 8f c8 02 00 00    	jg     0x5a41e
   5a156:	66 83 ea 52          	sub    dx,0x52
   5a15a:	66 2b 03             	sub    ax,WORD PTR [ebx]
   5a15d:	66 03 43 04          	add    ax,WORD PTR [ebx+0x4]
   5a161:	66 3b c2             	cmp    ax,dx
   5a164:	0f 8c b4 02 00 00    	jl     0x5a41e

# Track object side-contact flags · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005a991 <.data+0x5a991>:
   5a991:	66 8b 43 04          	mov    ax,WORD PTR [ebx+0x4]
   5a995:	66 2b 03             	sub    ax,WORD PTR [ebx]
   5a998:	66 d1 f8             	sar    ax,1
   5a99b:	66 03 03             	add    ax,WORD PTR [ebx]
   5a99e:	66 03 46 02          	add    ax,WORD PTR [esi+0x2]
   5a9a2:	66 2d 90 01          	sub    ax,0x190
   5a9a6:	98                   	cwde
   5a9a7:	8b 55 44             	mov    edx,DWORD PTR [ebp+0x44]
   5a9aa:	3b d0                	cmp    edx,eax
   5a9ac:	7f 0f                	jg     0x5a9bd
   5a9ae:	81 8d cc 00 00 00 00 	or     DWORD PTR [ebp+0xcc],0x200000
   5a9b5:	00 20 00
   5a9b8:	e9 97 01 00 00       	jmp    0x5ab54
   5a9bd:	81 8d cc 00 00 00 00 	or     DWORD PTR [ebp+0xcc],0x400000
   5a9c4:	00 40 00
   5a9c7:	e9 88 01 00 00       	jmp    0x5ab54

# Car pair detection and contact response data · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005ada6 <.data+0x5ada6>:
   5ada6:	be 98 f6 04 00       	mov    esi,0x4f698
   5adab:	b9 08 00 00 00       	mov    ecx,0x8
   5adb0:	51                   	push   ecx
   5adb1:	8b f9                	mov    edi,ecx
   5adb3:	0f ba a6 d0 00 00 00 	bt     DWORD PTR [esi+0xd0],0x17
   5adba:	17
   5adbb:	0f 82 94 02 00 00    	jb     0x5b055
   5adc1:	bd 98 f6 04 00       	mov    ebp,0x4f698
   5adc6:	b9 08 00 00 00       	mov    ecx,0x8
   5adcb:	0f ba a5 d0 00 00 00 	bt     DWORD PTR [ebp+0xd0],0x17
   5add2:	17
   5add3:	0f 82 6d 02 00 00    	jb     0x5b046
   5add9:	3b f9                	cmp    edi,ecx
   5addb:	0f 84 65 02 00 00    	je     0x5b046
   5ade1:	51                   	push   ecx
   5ade2:	57                   	push   edi
   5ade3:	8b 4e 24             	mov    ecx,DWORD PTR [esi+0x24]
   5ade6:	8b 5d 24             	mov    ebx,DWORD PTR [ebp+0x24]
   5ade9:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   5adee:	2d fe 84 06 00       	sub    eax,0x684fe
   5adf3:	99                   	cdq
   5adf4:	bf 0e 00 00 00       	mov    edi,0xe
   5adf9:	f7 ff                	idiv   edi
   5adfb:	6b c0 40             	imul   eax,eax,0x40
   5adfe:	2d 00 0a 00 00       	sub    eax,0xa00
   5ae03:	3b c8                	cmp    ecx,eax
   5ae05:	7e 12                	jle    0x5ae19
   5ae07:	81 fb 00 0a 00 00    	cmp    ebx,0xa00
   5ae0d:	7d 1e                	jge    0x5ae2d
   5ae0f:	03 d8                	add    ebx,eax
   5ae11:	81 c3 00 0a 00 00    	add    ebx,0xa00
   5ae17:	eb 14                	jmp    0x5ae2d
   5ae19:	3b d8                	cmp    ebx,eax
   5ae1b:	7e 10                	jle    0x5ae2d
   5ae1d:	81 f9 00 0a 00 00    	cmp    ecx,0xa00
   5ae23:	7d 08                	jge    0x5ae2d
   5ae25:	03 c8                	add    ecx,eax
   5ae27:	81 c1 00 0a 00 00    	add    ecx,0xa00
   5ae2d:	89 1d 6a d2 04 00    	mov    DWORD PTR ds:0x4d26a,ebx
   5ae33:	89 0d 66 d2 04 00    	mov    DWORD PTR ds:0x4d266,ecx
   5ae39:	8b c1                	mov    eax,ecx
   5ae3b:	83 c0 14             	add    eax,0x14
   5ae3e:	3b d8                	cmp    ebx,eax
   5ae40:	0f 8d b6 01 00 00    	jge    0x5affc
   5ae46:	83 e8 14             	sub    eax,0x14
   5ae49:	83 c3 14             	add    ebx,0x14
   5ae4c:	3b d8                	cmp    ebx,eax
   5ae4e:	0f 8e a8 01 00 00    	jle    0x5affc
   5ae54:	8b 46 44             	mov    eax,DWORD PTR [esi+0x44]
   5ae57:	8b 5d 44             	mov    ebx,DWORD PTR [ebp+0x44]
   5ae5a:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   5ae61:	01
   5ae62:	73 16                	jae    0x5ae7a
   5ae64:	8b 15 6a d2 04 00    	mov    edx,DWORD PTR ds:0x4d26a
   5ae6a:	2b 15 66 d2 04 00    	sub    edx,DWORD PTR ds:0x4d266
   5ae70:	0f bf 14 55 28 12 03 	movsx  edx,WORD PTR [edx*2+0x31228]
   5ae77:	00
   5ae78:	03 da                	add    ebx,edx
   5ae7a:	a3 6e d2 04 00       	mov    ds:0x4d26e,eax
   5ae7f:	89 1d 72 d2 04 00    	mov    DWORD PTR ds:0x4d272,ebx
   5ae85:	83 e8 29             	sub    eax,0x29
   5ae88:	83 c3 29             	add    ebx,0x29
   5ae8b:	3b d8                	cmp    ebx,eax
   5ae8d:	0f 8c 69 01 00 00    	jl     0x5affc
   5ae93:	83 c0 52             	add    eax,0x52
   5ae96:	83 eb 52             	sub    ebx,0x52
   5ae99:	3b c3                	cmp    eax,ebx
   5ae9b:	0f 8c 5b 01 00 00    	jl     0x5affc
   5aea1:	8b 46 60             	mov    eax,DWORD PTR [esi+0x60]
   5aea4:	f7 d8                	neg    eax
   5aea6:	2b 46 78             	sub    eax,DWORD PTR [esi+0x78]
   5aea9:	03 46 7c             	add    eax,DWORD PTR [esi+0x7c]
   5aeac:	c1 f8 10             	sar    eax,0x10
   5aeaf:	8b 5d 60             	mov    ebx,DWORD PTR [ebp+0x60]
   5aeb2:	f7 db                	neg    ebx
   5aeb4:	2b 5d 78             	sub    ebx,DWORD PTR [ebp+0x78]
   5aeb7:	03 5d 7c             	add    ebx,DWORD PTR [ebp+0x7c]
   5aeba:	c1 fb 10             	sar    ebx,0x10
   5aebd:	83 eb 2e             	sub    ebx,0x2e
   5aec0:	3b d8                	cmp    ebx,eax
   5aec2:	0f 8f 34 01 00 00    	jg     0x5affc
   5aec8:	83 e8 2e             	sub    eax,0x2e
   5aecb:	83 c3 2e             	add    ebx,0x2e
   5aece:	3b c3                	cmp    eax,ebx
   5aed0:	0f 8f 26 01 00 00    	jg     0x5affc
   5aed6:	81 8e cc 00 00 00 00 	or     DWORD PTR [esi+0xcc],0x4000
   5aedd:	40 00 00
   5aee0:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   5aee7:	01
   5aee8:	73 48                	jae    0x5af32
   5aeea:	83 7e 2c 00          	cmp    DWORD PTR [esi+0x2c],0x0
   5aeee:	74 42                	je     0x5af32
   5aef0:	83 c0 17             	add    eax,0x17
   5aef3:	83 eb 17             	sub    ebx,0x17
   5aef6:	03 c3                	add    eax,ebx
   5aef8:	d1 f8                	sar    eax,1
   5aefa:	03 05 f8 0f 03 00    	add    eax,DWORD PTR ds:0x30ff8
   5af00:	a3 1c 48 06 00       	mov    ds:0x6481c,eax
   5af05:	a1 6e d2 04 00       	mov    eax,ds:0x4d26e
   5af0a:	8b 1d 72 d2 04 00    	mov    ebx,DWORD PTR ds:0x4d272
   5af10:	03 c3                	add    eax,ebx
   5af12:	d1 f8                	sar    eax,1
   5af14:	03 05 f4 0f 03 00    	add    eax,DWORD PTR ds:0x30ff4
   5af1a:	a3 18 48 06 00       	mov    ds:0x64818,eax
   5af1f:	83 3d 14 48 06 00 ff 	cmp    DWORD PTR ds:0x64814,0xffffffff
   5af26:	75 0a                	jne    0x5af32
   5af28:	c7 05 14 48 06 00 00 	mov    DWORD PTR ds:0x64814,0x0
   5af2f:	00 00 00
   5af32:	e8 4a 6b fd ff       	call   0x31a81
   5af37:	a1 72 d2 04 00       	mov    eax,ds:0x4d272
   5af3c:	39 05 6e d2 04 00    	cmp    DWORD PTR ds:0x4d26e,eax
   5af42:	7e 11                	jle    0x5af55
   5af44:	81 8e cc 00 00 00 00 	or     DWORD PTR [esi+0xcc],0x400000
   5af4b:	00 40 00
   5af4e:	b8 00 00 08 00       	mov    eax,0x80000
   5af53:	eb 0f                	jmp    0x5af64
   5af55:	81 8e cc 00 00 00 00 	or     DWORD PTR [esi+0xcc],0x200000
   5af5c:	00 20 00
   5af5f:	b8 00 00 08 00       	mov    eax,0x80000
   5af64:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   5af6b:	00
   5af6c:	7e 06                	jle    0x5af74
   5af6e:	89 86 00 01 00 00    	mov    DWORD PTR [esi+0x100],eax
   5af74:	8b 0d 66 d2 04 00    	mov    ecx,DWORD PTR ds:0x4d266
   5af7a:	8b 1d 6a d2 04 00    	mov    ebx,DWORD PTR ds:0x4d26a
   5af80:	3b cb                	cmp    ecx,ebx
   5af82:	7c 33                	jl     0x5afb7
   5af84:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5af87:	2b 46 40             	sub    eax,DWORD PTR [esi+0x40]
   5af8a:	d1 e8                	shr    eax,1
   5af8c:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   5af93:	00
   5af94:	7f 0f                	jg     0x5afa5
   5af96:	8b 45 2c             	mov    eax,DWORD PTR [ebp+0x2c]
   5af99:	2b 45 40             	sub    eax,DWORD PTR [ebp+0x40]
   5af9c:	c1 e8 02             	shr    eax,0x2
   5af9f:	03 46 2c             	add    eax,DWORD PTR [esi+0x2c]
   5afa2:	2b 46 40             	sub    eax,DWORD PTR [esi+0x40]
   5afa5:	66 83 be 1c 01 00 00 	cmp    WORD PTR [esi+0x11c],0x0
   5afac:	00
   5afad:	7f 06                	jg     0x5afb5
   5afaf:	89 86 04 01 00 00    	mov    DWORD PTR [esi+0x104],eax
   5afb5:	eb 45                	jmp    0x5affc
   5afb7:	66 83 be 1c 01 00 00 	cmp    WORD PTR [esi+0x11c],0x0
   5afbe:	00
   5afbf:	7f 2d                	jg     0x5afee
   5afc1:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   5afc8:	00
   5afc9:	7f 25                	jg     0x5aff0
   5afcb:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5afce:	2b 46 40             	sub    eax,DWORD PTR [esi+0x40]
   5afd1:	8b 5d 2c             	mov    ebx,DWORD PTR [ebp+0x2c]
   5afd4:	2b 5d 40             	sub    ebx,DWORD PTR [ebp+0x40]
   5afd7:	3b d8                	cmp    ebx,eax
   5afd9:	7c 02                	jl     0x5afdd
   5afdb:	8b d8                	mov    ebx,eax
   5afdd:	89 9e 04 01 00 00    	mov    DWORD PTR [esi+0x104],ebx
   5afe3:	c1 fb 02             	sar    ebx,0x2
   5afe6:	29 9e 04 01 00 00    	sub    DWORD PTR [esi+0x104],ebx
   5afec:	eb 0e                	jmp    0x5affc
   5afee:	eb 0c                	jmp    0x5affc
   5aff0:	c7 86 04 01 00 00 00 	mov    DWORD PTR [esi+0x104],0x0
   5aff7:	00 00 00
   5affa:	eb 00                	jmp    0x5affc
   5affc:	83 be 00 01 00 00 00 	cmp    DWORD PTR [esi+0x100],0x0
   5b003:	75 3f                	jne    0x5b044
   5b005:	c7 86 8c 00 00 00 00 	mov    DWORD PTR [esi+0x8c],0x0
   5b00c:	00 00 00
   5b00f:	c7 86 90 00 00 00 00 	mov    DWORD PTR [esi+0x90],0x0
   5b016:	00 00 00
   5b019:	c7 86 94 00 00 00 00 	mov    DWORD PTR [esi+0x94],0x0
   5b020:	00 00 00
   5b023:	c7 46 40 00 00 00 00 	mov    DWORD PTR [esi+0x40],0x0
   5b02a:	c7 86 08 01 00 00 00 	mov    DWORD PTR [esi+0x108],0x0
   5b031:	00 00 00
   5b034:	66 c7 86 98 00 00 00 	mov    WORD PTR [esi+0x98],0x0
   5b03b:	00 00
   5b03d:	c7 46 74 00 00 00 00 	mov    DWORD PTR [esi+0x74],0x0
   5b044:	5f                   	pop    edi
   5b045:	59                   	pop    ecx
   5b046:	81 c5 48 01 00 00    	add    ebp,0x148
   5b04c:	e2 02                	loop   0x5b050
   5b04e:	eb 05                	jmp    0x5b055
   5b050:	e9 76 fd ff ff       	jmp    0x5adcb
   5b055:	81 c6 48 01 00 00    	add    esi,0x148
   5b05b:	59                   	pop    ecx
   5b05c:	e2 02                	loop   0x5b060
   5b05e:	eb 05                	jmp    0x5b065
   5b060:	e9 4b fd ff ff       	jmp    0x5adb0
   5b065:	c3                   	ret

# Forward displacement, wrap and lap accounting · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005f851 <.data+0x5f851>:
   5f851:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5f854:	2b 46 40             	sub    eax,DWORD PTR [esi+0x40]
   5f857:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   5f85d:	f7 e9                	imul   ecx
   5f85f:	2b c3                	sub    eax,ebx
   5f861:	83 f8 00             	cmp    eax,0x0
   5f864:	7d 05                	jge    0x5f86b
   5f866:	b8 00 00 00 00       	mov    eax,0x0
   5f86b:	0f ba e5 00          	bt     ebp,0x0
   5f86f:	73 39                	jae    0x5f8aa
   5f871:	bb 9c c3 05 00       	mov    ebx,0x5c39c
   5f876:	3b 33                	cmp    esi,DWORD PTR [ebx]
   5f878:	75 30                	jne    0x5f8aa
   5f87a:	8b 4b fc             	mov    ecx,DWORD PTR [ebx-0x4]
   5f87d:	2b 4b 04             	sub    ecx,DWORD PTR [ebx+0x4]
   5f880:	83 f9 00             	cmp    ecx,0x0
   5f883:	7d 05                	jge    0x5f88a
   5f885:	b9 00 00 00 00       	mov    ecx,0x0
   5f88a:	81 f9 80 06 00 00    	cmp    ecx,0x680
   5f890:	7c 05                	jl     0x5f897
   5f892:	b9 80 06 00 00       	mov    ecx,0x680
   5f897:	c1 e1 05             	shl    ecx,0x5
   5f89a:	50                   	push   eax
   5f89b:	8b c1                	mov    eax,ecx
   5f89d:	f7 6e 2c             	imul   DWORD PTR [esi+0x2c]
   5f8a0:	8b 4e 3c             	mov    ecx,DWORD PTR [esi+0x3c]
   5f8a3:	f7 f9                	idiv   ecx
   5f8a5:	8b c8                	mov    ecx,eax
   5f8a7:	58                   	pop    eax
   5f8a8:	03 c1                	add    eax,ecx
   5f8aa:	8b d8                	mov    ebx,eax
   5f8ac:	c1 fb 10             	sar    ebx,0x10
   5f8af:	c1 e0 10             	shl    eax,0x10
   5f8b2:	01 46 28             	add    DWORD PTR [esi+0x28],eax
   5f8b5:	11 5e 24             	adc    DWORD PTR [esi+0x24],ebx
   5f8b8:	8b 86 c8 00 00 00    	mov    eax,DWORD PTR [esi+0xc8]
   5f8be:	03 c3                	add    eax,ebx
   5f8c0:	89 86 c8 00 00 00    	mov    DWORD PTR [esi+0xc8],eax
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
   5f903:	8b 86 d8 00 00 00    	mov    eax,DWORD PTR [esi+0xd8]
   5f909:	83 be e0 00 00 00 00 	cmp    DWORD PTR [esi+0xe0],0x0
   5f910:	74 08                	je     0x5f91a
   5f912:	39 86 e0 00 00 00    	cmp    DWORD PTR [esi+0xe0],eax
   5f918:	7e 20                	jle    0x5f93a
   5f91a:	66 83 be a2 00 00 00 	cmp    WORD PTR [esi+0xa2],0x1
   5f921:	01
   5f922:	74 16                	je     0x5f93a
   5f924:	0f ba e5 01          	bt     ebp,0x1
   5f928:	73 0a                	jae    0x5f934
   5f92a:	c7 05 c5 9d 04 00 5e 	mov    DWORD PTR ds:0x49dc5,0x15e
   5f931:	01 00 00
   5f934:	89 86 e0 00 00 00    	mov    DWORD PTR [esi+0xe0],eax
   5f93a:	c7 86 d8 00 00 00 00 	mov    DWORD PTR [esi+0xd8],0x0
   5f941:	00 00 00
   5f944:	0f ba e5 01          	bt     ebp,0x1
   5f948:	73 1a                	jae    0x5f964
   5f94a:	0f b7 1d 4e 95 05 00 	movzx  ebx,WORD PTR ds:0x5954e
   5f951:	66 39 9e a2 00 00 00 	cmp    WORD PTR [esi+0xa2],bx
   5f958:	75 0a                	jne    0x5f964
   5f95a:	c7 05 6a 26 05 00 8c 	mov    DWORD PTR ds:0x5266a,0x8c
   5f961:	00 00 00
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

# Apply lateral displacement and turn correction · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005fa4a <.data+0x5fa4a>:
   5fa4a:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   5fa50:	f7 eb                	imul   ebx
   5fa52:	8b d8                	mov    ebx,eax
   5fa54:	c1 fb 10             	sar    ebx,0x10
   5fa57:	c1 e0 10             	shl    eax,0x10
   5fa5a:	0f ba e5 00          	bt     ebp,0x0
   5fa5e:	73 06                	jae    0x5fa66
   5fa60:	01 46 48             	add    DWORD PTR [esi+0x48],eax
   5fa63:	11 5e 44             	adc    DWORD PTR [esi+0x44],ebx
   5fa66:	55                   	push   ebp
   5fa67:	8b 6e 24             	mov    ebp,DWORD PTR [esi+0x24]
   5fa6a:	3b 2e                	cmp    ebp,DWORD PTR [esi]
   5fa6c:	7d 17                	jge    0x5fa85
   5fa6e:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   5fa73:	2d fe 84 06 00       	sub    eax,0x684fe
   5fa78:	99                   	cdq
   5fa79:	bb 0e 00 00 00       	mov    ebx,0xe
   5fa7e:	f7 fb                	idiv   ebx
   5fa80:	c1 e0 06             	shl    eax,0x6
   5fa83:	03 e8                	add    ebp,eax
   5fa85:	2b 2e                	sub    ebp,DWORD PTR [esi]
   5fa87:	8b 3e                	mov    edi,DWORD PTR [esi]
   5fa89:	8b cf                	mov    ecx,edi
   5fa8b:	f6 d1                	not    cl
   5fa8d:	83 e1 63             	and    ecx,0x63
   5fa90:	fe c1                	inc    cl
   5fa92:	c1 ef 06             	shr    edi,0x6
   5fa95:	6b ff 0e             	imul   edi,edi,0xe
   5fa98:	81 c7 fe 84 06 00    	add    edi,0x684fe
   5fa9e:	2b d2                	sub    edx,edx
   5faa0:	3b cd                	cmp    ecx,ebp
   5faa2:	7d 58                	jge    0x5fafc
   5faa4:	2b e9                	sub    ebp,ecx
   5faa6:	0f bf 5f 0a          	movsx  ebx,WORD PTR [edi+0xa]
   5faaa:	c1 fb 02             	sar    ebx,0x2
   5faad:	83 c7 0e             	add    edi,0xe
   5fab0:	3b 3d f6 84 06 00    	cmp    edi,DWORD PTR ds:0x684f6
   5fab6:	75 05                	jne    0x5fabd
   5fab8:	bf fe 84 06 00       	mov    edi,0x684fe
   5fabd:	0f bf 47 0a          	movsx  eax,WORD PTR [edi+0xa]
   5fac1:	c1 f8 02             	sar    eax,0x2
   5fac4:	f7 d8                	neg    eax
   5fac6:	f7 db                	neg    ebx
   5fac8:	51                   	push   ecx
   5fac9:	8b c8                	mov    ecx,eax
   5facb:	2b cb                	sub    ecx,ebx
   5facd:	81 f9 a0 05 00 00    	cmp    ecx,0x5a0
   5fad3:	7c 05                	jl     0x5fada
   5fad5:	2d 40 0b 00 00       	sub    eax,0xb40
   5fada:	81 f9 60 fa ff ff    	cmp    ecx,0xfffffa60
   5fae0:	7f 05                	jg     0x5fae7
   5fae2:	05 40 0b 00 00       	add    eax,0xb40
   5fae7:	59                   	pop    ecx
   5fae8:	2b c3                	sub    eax,ebx
   5faea:	c1 e0 10             	shl    eax,0x10
   5faed:	c1 f8 06             	sar    eax,0x6
   5faf0:	0f af c1             	imul   eax,ecx
   5faf3:	03 d0                	add    edx,eax
   5faf5:	b9 40 00 00 00       	mov    ecx,0x40
   5fafa:	eb a4                	jmp    0x5faa0
   5fafc:	8b cd                	mov    ecx,ebp
   5fafe:	0f bf 5f 0a          	movsx  ebx,WORD PTR [edi+0xa]
   5fb02:	c1 fb 02             	sar    ebx,0x2
   5fb05:	83 c7 0e             	add    edi,0xe
   5fb08:	3b 3d f6 84 06 00    	cmp    edi,DWORD PTR ds:0x684f6
   5fb0e:	75 05                	jne    0x5fb15
   5fb10:	bf fe 84 06 00       	mov    edi,0x684fe
   5fb15:	0f bf 47 0a          	movsx  eax,WORD PTR [edi+0xa]
   5fb19:	c1 f8 02             	sar    eax,0x2
   5fb1c:	f7 d8                	neg    eax
   5fb1e:	f7 db                	neg    ebx
   5fb20:	51                   	push   ecx
   5fb21:	8b c8                	mov    ecx,eax
   5fb23:	2b cb                	sub    ecx,ebx
   5fb25:	81 f9 a0 05 00 00    	cmp    ecx,0x5a0
   5fb2b:	7c 05                	jl     0x5fb32
   5fb2d:	2d 40 0b 00 00       	sub    eax,0xb40
   5fb32:	81 f9 60 fa ff ff    	cmp    ecx,0xfffffa60
   5fb38:	7f 05                	jg     0x5fb3f
   5fb3a:	05 40 0b 00 00       	add    eax,0xb40
   5fb3f:	59                   	pop    ecx
   5fb40:	2b c3                	sub    eax,ebx
   5fb42:	c1 e0 10             	shl    eax,0x10
   5fb45:	c1 f8 06             	sar    eax,0x6
   5fb48:	0f af c1             	imul   eax,ecx
   5fb4b:	03 d0                	add    edx,eax
   5fb4d:	89 56 10             	mov    DWORD PTR [esi+0x10],edx
   5fb50:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x0
   5fb57:	00
   5fb58:	73 0e                	jae    0x5fb68
   5fb5a:	8b c2                	mov    eax,edx
   5fb5c:	c1 fa 10             	sar    edx,0x10
   5fb5f:	c1 e0 10             	shl    eax,0x10
   5fb62:	29 46 48             	sub    DWORD PTR [esi+0x48],eax
   5fb65:	19 56 44             	sbb    DWORD PTR [esi+0x44],edx
   5fb68:	5d                   	pop    ebp
   5fb69:	ba e0 fc ff ff       	mov    edx,0xfffffce0
   5fb6e:	39 56 44             	cmp    DWORD PTR [esi+0x44],edx
   5fb71:	7f 0a                	jg     0x5fb7d
   5fb73:	89 56 44             	mov    DWORD PTR [esi+0x44],edx
   5fb76:	c7 46 48 00 00 00 00 	mov    DWORD PTR [esi+0x48],0x0
   5fb7d:	ba 20 03 00 00       	mov    edx,0x320
   5fb82:	39 56 44             	cmp    DWORD PTR [esi+0x44],edx
   5fb85:	7c 0a                	jl     0x5fb91
   5fb87:	89 56 44             	mov    DWORD PTR [esi+0x44],edx
   5fb8a:	c7 46 48 00 00 00 00 	mov    DWORD PTR [esi+0x48],0x0

# Publish player lap and speed for the HUD · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005fbfc <.data+0x5fbfc>:
   5fbfc:	8b 86 d4 00 00 00    	mov    eax,DWORD PTR [esi+0xd4]
   5fc02:	a3 6e 80 06 00       	mov    ds:0x6806e,eax
   5fc07:	8b 86 d8 00 00 00    	mov    eax,DWORD PTR [esi+0xd8]
   5fc0d:	a3 72 80 06 00       	mov    ds:0x68072,eax
   5fc12:	8b 86 e0 00 00 00    	mov    eax,DWORD PTR [esi+0xe0]
   5fc18:	a3 76 80 06 00       	mov    ds:0x68076,eax
   5fc1d:	8b 86 e0 00 00 00    	mov    eax,DWORD PTR [esi+0xe0]
   5fc23:	a3 76 80 06 00       	mov    ds:0x68076,eax
   5fc28:	8b 86 c8 00 00 00    	mov    eax,DWORD PTR [esi+0xc8]
   5fc2e:	a3 64 80 06 00       	mov    ds:0x68064,eax
   5fc33:	66 8b 86 a2 00 00 00 	mov    ax,WORD PTR [esi+0xa2]
   5fc3a:	66 a3 60 80 06 00    	mov    ds:0x68060,ax
   5fc40:	66 8b 86 a4 00 00 00 	mov    ax,WORD PTR [esi+0xa4]
   5fc47:	66 c1 e8 08          	shr    ax,0x8
   5fc4b:	66 a3 62 80 06 00    	mov    ds:0x68062,ax
   5fc51:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5fc54:	2b 46 40             	sub    eax,DWORD PTR [esi+0x40]
   5fc57:	99                   	cdq
   5fc58:	bb bd 0d 00 00       	mov    ebx,0xdbd
   5fc5d:	f7 fb                	idiv   ebx
   5fc5f:	a3 68 80 06 00       	mov    ds:0x68068,eax
