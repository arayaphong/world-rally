
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00072491 <.data+0x72491>:
   72491:	e8 ef 7b ff ff       	call   0x6a085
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

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a224 <.data+0x6a224>:
   6a224:	83 3d 5d c4 05 00 00 	cmp    DWORD PTR ds:0x5c45d,0x0
   6a22b:	7c 2f                	jl     0x6a25c
   6a22d:	a1 00 42 01 00       	mov    eax,ds:0x14200
   6a232:	29 05 5d c4 05 00    	sub    DWORD PTR ds:0x5c45d,eax
   6a238:	83 3d 5d c4 05 00 00 	cmp    DWORD PTR ds:0x5c45d,0x0
   6a23f:	7d 1b                	jge    0x6a25c
   6a241:	a1 65 c4 05 00       	mov    eax,ds:0x5c465
   6a246:	8b 1d 61 c4 05 00    	mov    ebx,DWORD PTR ds:0x5c461
   6a24c:	89 83 14 01 00 00    	mov    DWORD PTR [ebx+0x114],eax
   6a252:	81 8b cc 00 00 00 00 	or     DWORD PTR [ebx+0xcc],0x10000
   6a259:	00 01 00
   6a25c:	c3                   	ret
	...
   6a269:	a1 da 93 05 00       	mov    eax,ds:0x593da
   6a26e:	f7 d0                	not    eax
   6a270:	0f b6 dc             	movzx  ebx,ah
   6a273:	6b db 05             	imul   ebx,ebx,0x5
   6a276:	02 d8                	add    bl,al
   6a278:	8b 1c 9d 70 ca 05 00 	mov    ebx,DWORD PTR [ebx*4+0x5ca70]
   6a27f:	89 1d 6c ca 05 00    	mov    DWORD PTR ds:0x5ca6c,ebx
   6a285:	c3                   	ret
   6a286:	83 3d 6c ca 05 00 00 	cmp    DWORD PTR ds:0x5ca6c,0x0
   6a28d:	7f 0a                	jg     0x6a299
   6a28f:	c7 05 6c c5 05 00 01 	mov    DWORD PTR ds:0x5c56c,0x1
   6a296:	00 00 00
   6a299:	83 3d 6c c5 05 00 01 	cmp    DWORD PTR ds:0x5c56c,0x1
   6a2a0:	0f 85 c3 00 00 00    	jne    0x6a369
   6a2a6:	bb 64 c3 05 00       	mov    ebx,0x5c364
   6a2ab:	b9 08 00 00 00       	mov    ecx,0x8
   6a2b0:	8b 03                	mov    eax,DWORD PTR [ebx]
   6a2b2:	0f ba a0 cc 00 00 00 	bt     DWORD PTR [eax+0xcc],0x0
   6a2b9:	00
   6a2ba:	0f 82 a9 00 00 00    	jb     0x6a369
   6a2c0:	8b 03                	mov    eax,DWORD PTR [ebx]
   6a2c2:	0f ba a0 cc 00 00 00 	bt     DWORD PTR [eax+0xcc],0x0
   6a2c9:	00
   6a2ca:	72 05                	jb     0x6a2d1
   6a2cc:	83 c3 08             	add    ebx,0x8
   6a2cf:	e2 ef                	loop   0x6a2c0
   6a2d1:	8b 43 04             	mov    eax,DWORD PTR [ebx+0x4]
   6a2d4:	8b 2b                	mov    ebp,DWORD PTR [ebx]
   6a2d6:	83 eb 08             	sub    ebx,0x8
   6a2d9:	8b 53 04             	mov    edx,DWORD PTR [ebx+0x4]
   6a2dc:	2b d0                	sub    edx,eax
   6a2de:	8b 1b                	mov    ebx,DWORD PTR [ebx]
   6a2e0:	81 fa 80 02 00 00    	cmp    edx,0x280
   6a2e6:	0f 8f 7d 00 00 00    	jg     0x6a369
   6a2ec:	81 fa 80 00 00 00    	cmp    edx,0x80
   6a2f2:	7c 75                	jl     0x6a369
   6a2f4:	90                   	nop
   6a2f5:	90                   	nop
   6a2f6:	90                   	nop
   6a2f7:	90                   	nop
   6a2f8:	8b 0d 70 c5 05 00    	mov    ecx,DWORD PTR ds:0x5c570
   6a2fe:	83 f9 ff             	cmp    ecx,0xffffffff
   6a301:	75 09                	jne    0x6a30c
   6a303:	8b 0d 5c 80 06 00    	mov    ecx,DWORD PTR ds:0x6805c
   6a309:	83 e1 0f             	and    ecx,0xf
   6a30c:	41                   	inc    ecx
   6a30d:	83 f9 13             	cmp    ecx,0x13
   6a310:	7c 05                	jl     0x6a317
   6a312:	b9 00 00 00 00       	mov    ecx,0x0
   6a317:	89 0d 70 c5 05 00    	mov    DWORD PTR ds:0x5c570,ecx
   6a31d:	81 fa 00 01 00 00    	cmp    edx,0x100
   6a323:	7c 08                	jl     0x6a32d
   6a325:	81 c1 74 c5 05 00    	add    ecx,0x5c574
   6a32b:	eb 06                	jmp    0x6a333
   6a32d:	81 c1 87 c5 05 00    	add    ecx,0x5c587
   6a333:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x0
   6a33a:	00
   6a33b:	75 2c                	jne    0x6a369
   6a33d:	0f b6 01             	movzx  eax,BYTE PTR [ecx]
   6a340:	a3 65 c4 05 00       	mov    ds:0x5c465,eax
   6a345:	89 1d 61 c4 05 00    	mov    DWORD PTR ds:0x5c461,ebx
   6a34b:	c7 05 5d c4 05 00 23 	mov    DWORD PTR ds:0x5c45d,0x23
   6a352:	00 00 00
   6a355:	e8 53 77 fc ff       	call   0x31aad
   6a35a:	c7 05 6c c5 05 00 00 	mov    DWORD PTR ds:0x5c56c,0x0
   6a361:	00 00 00
   6a364:	e8 00 ff ff ff       	call   0x6a269
   6a369:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary

Contents of section .data:
 6a374 00030303 00000300 03000303 00000003  ................
 6a384 00000305 03050303 05030503 05030505  ................
 6a394 03030503 0300                        ......

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a39a <.data+0x6a39a>:
   6a39a:	e8 85 fe ff ff       	call   0x6a224
   6a39f:	e8 e2 fe ff ff       	call   0x6a286
   6a3a4:	e8 50 03 00 00       	call   0x6a6f9
   6a3a9:	c7 05 40 c8 05 00 00 	mov    DWORD PTR ds:0x5c840,0x0
   6a3b0:	00 00 00
   6a3b3:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   6a3b8:	2d fe 84 06 00       	sub    eax,0x684fe
   6a3bd:	99                   	cdq
   6a3be:	bb 0e 00 00 00       	mov    ebx,0xe
   6a3c3:	f7 fb                	idiv   ebx
   6a3c5:	c1 e0 06             	shl    eax,0x6
   6a3c8:	2d e8 03 00 00       	sub    eax,0x3e8
   6a3cd:	8b e8                	mov    ebp,eax
   6a3cf:	be a4 c3 05 00       	mov    esi,0x5c3a4
   6a3d4:	b9 08 00 00 00       	mov    ecx,0x8
   6a3d9:	51                   	push   ecx
   6a3da:	8b 1e                	mov    ebx,DWORD PTR [esi]
   6a3dc:	0f ba a3 cc 00 00 00 	bt     DWORD PTR [ebx+0xcc],0x0
   6a3e3:	00
   6a3e4:	0f 82 9e 00 00 00    	jb     0x6a488
   6a3ea:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
   6a3ed:	f7 2d 5c 80 06 00    	imul   DWORD PTR ds:0x6805c
   6a3f3:	66 8b c2             	mov    ax,dx
   6a3f6:	c1 c0 10             	rol    eax,0x10
   6a3f9:	03 c5                	add    eax,ebp
   6a3fb:	50                   	push   eax
   6a3fc:	53                   	push   ebx
   6a3fd:	8b c3                	mov    eax,ebx
   6a3ff:	99                   	cdq
   6a400:	2d 98 f6 04 00       	sub    eax,0x4f698
   6a405:	bb 48 01 00 00       	mov    ebx,0x148
   6a40a:	f7 fb                	idiv   ebx
   6a40c:	8b 04 85 b8 27 05 00 	mov    eax,DWORD PTR [eax*4+0x527b8]
   6a413:	8b d0                	mov    edx,eax
   6a415:	5b                   	pop    ebx
   6a416:	58                   	pop    eax
   6a417:	03 c2                	add    eax,edx
   6a419:	8b 15 c1 ca 05 00    	mov    edx,DWORD PTR ds:0x5cac1
   6a41f:	0f af 56 0c          	imul   edx,DWORD PTR [esi+0xc]
   6a423:	c1 ea 10             	shr    edx,0x10
   6a426:	03 c2                	add    eax,edx
   6a428:	bf 64 c3 05 00       	mov    edi,0x5c364
   6a42d:	b9 07 00 00 00       	mov    ecx,0x7
   6a432:	3b 1f                	cmp    ebx,DWORD PTR [edi]
   6a434:	74 05                	je     0x6a43b
   6a436:	83 c7 08             	add    edi,0x8
   6a439:	e2 f7                	loop   0x6a432
   6a43b:	8b 4f 04             	mov    ecx,DWORD PTR [edi+0x4]
   6a43e:	2b c8                	sub    ecx,eax
   6a440:	c1 e1 0a             	shl    ecx,0xa
   6a443:	f7 d9                	neg    ecx
   6a445:	81 f9 00 00 02 00    	cmp    ecx,0x20000
   6a44b:	7c 05                	jl     0x6a452
   6a44d:	b9 00 00 02 00       	mov    ecx,0x20000
   6a452:	81 f9 00 00 fe ff    	cmp    ecx,0xfffe0000
   6a458:	7f 05                	jg     0x6a45f
   6a45a:	b9 00 00 fe ff       	mov    ecx,0xfffe0000
   6a45f:	03 0d 96 c6 05 00    	add    ecx,DWORD PTR ds:0x5c696
   6a465:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
   6a468:	03 c1                	add    eax,ecx
   6a46a:	3d 00 00 03 00       	cmp    eax,0x30000
   6a46f:	7d 05                	jge    0x6a476
   6a471:	b8 00 00 03 00       	mov    eax,0x30000
   6a476:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x1
   6a47d:	01
   6a47e:	75 05                	jne    0x6a485
   6a480:	05 00 00 05 00       	add    eax,0x50000
   6a485:	89 43 34             	mov    DWORD PTR [ebx+0x34],eax
   6a488:	83 c6 10             	add    esi,0x10
   6a48b:	59                   	pop    ecx
   6a48c:	e2 02                	loop   0x6a490
   6a48e:	eb 05                	jmp    0x6a495
   6a490:	e9 44 ff ff ff       	jmp    0x6a3d9
   6a495:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a49a <.data+0x6a49a>:
   6a49a:	be 64 c3 05 00       	mov    esi,0x5c364
   6a49f:	b9 08 00 00 00       	mov    ecx,0x8
   6a4a4:	8b 06                	mov    eax,DWORD PTR [esi]
   6a4a6:	0f ba a0 cc 00 00 00 	bt     DWORD PTR [eax+0xcc],0x0
   6a4ad:	00
   6a4ae:	72 05                	jb     0x6a4b5
   6a4b0:	83 c6 08             	add    esi,0x8
   6a4b3:	e2 ef                	loop   0x6a4a4
   6a4b5:	f7 d9                	neg    ecx
   6a4b7:	83 c1 08             	add    ecx,0x8
   6a4ba:	83 f9 00             	cmp    ecx,0x0
   6a4bd:	75 23                	jne    0x6a4e2
   6a4bf:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   6a4c2:	83 c6 08             	add    esi,0x8
   6a4c5:	2b 46 04             	sub    eax,DWORD PTR [esi+0x4]
   6a4c8:	3d 00 01 00 00       	cmp    eax,0x100
   6a4cd:	7c 77                	jl     0x6a546
   6a4cf:	90                   	nop
   6a4d0:	90                   	nop
   6a4d1:	90                   	nop
   6a4d2:	90                   	nop
   6a4d3:	c7 05 96 c6 05 00 00 	mov    DWORD PTR ds:0x5c696,0x30000
   6a4da:	00 03 00
   6a4dd:	eb 67                	jmp    0x6a546
   6a4df:	90                   	nop
   6a4e0:	90                   	nop
   6a4e1:	90                   	nop
   6a4e2:	83 f9 01             	cmp    ecx,0x1
   6a4e5:	7c 22                	jl     0x6a509
   6a4e7:	83 f9 06             	cmp    ecx,0x6
   6a4ea:	7f 1d                	jg     0x6a509
   6a4ec:	83 3d 96 c6 05 00 00 	cmp    DWORD PTR ds:0x5c696,0x0
   6a4f3:	7e 51                	jle    0x6a546
   6a4f5:	51                   	push   ecx
   6a4f6:	41                   	inc    ecx
   6a4f7:	d1 e9                	shr    ecx,1
   6a4f9:	b8 00 00 03 00       	mov    eax,0x30000
   6a4fe:	99                   	cdq
   6a4ff:	f7 f9                	idiv   ecx
   6a501:	59                   	pop    ecx
   6a502:	a3 96 c6 05 00       	mov    ds:0x5c696,eax
   6a507:	eb 3d                	jmp    0x6a546
   6a509:	83 f9 07             	cmp    ecx,0x7
   6a50c:	75 38                	jne    0x6a546
   6a50e:	83 ee 08             	sub    esi,0x8
   6a511:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   6a514:	83 c6 08             	add    esi,0x8
   6a517:	2b 46 04             	sub    eax,DWORD PTR [esi+0x4]
   6a51a:	c7 05 96 c6 05 00 00 	mov    DWORD PTR ds:0x5c696,0x0
   6a521:	00 00 00
   6a524:	3d 00 03 00 00       	cmp    eax,0x300
   6a529:	7c 1b                	jl     0x6a546
   6a52b:	c7 05 96 c6 05 00 00 	mov    DWORD PTR ds:0x5c696,0xfffde000
   6a532:	e0 fd ff
   6a535:	3d 00 05 00 00       	cmp    eax,0x500
   6a53a:	7c 0a                	jl     0x6a546
   6a53c:	c7 05 96 c6 05 00 00 	mov    DWORD PTR ds:0x5c696,0xfffd8000
   6a543:	80 fd ff
   6a546:	60                   	pusha
   6a547:	a1 96 c6 05 00       	mov    eax,ds:0x5c696
   6a54c:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   6a553:	46 01 00
   6a556:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   6a55d:	00 00 00
   6a560:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   6a567:	00 00 00
   6a56a:	bb 08 00 00 00       	mov    ebx,0x8
   6a56f:	bf 32 00 00 00       	mov    edi,0x32
   6a574:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   6a57a:	81 c7 a0 00 00 00    	add    edi,0xa0
   6a580:	b9 00 00 0a 00       	mov    ecx,0xa0000
   6a585:	2b 0d 55 01 00 00    	sub    ecx,DWORD PTR ds:0x155
   6a58b:	03 f9                	add    edi,ecx
   6a58d:	e8 13 7b fb ff       	call   0x220a5
   6a592:	61                   	popa
   6a593:	c3                   	ret
   6a594:	83 3d 40 c8 05 00 01 	cmp    DWORD PTR ds:0x5c840,0x1
   6a59b:	0f 84 9a 00 00 00    	je     0x6a63b
   6a5a1:	c7 05 40 c8 05 00 01 	mov    DWORD PTR ds:0x5c840,0x1
   6a5a8:	00 00 00
   6a5ab:	60                   	pusha
   6a5ac:	bb 64 c3 05 00       	mov    ebx,0x5c364
   6a5b1:	b9 08 00 00 00       	mov    ecx,0x8
   6a5b6:	8b 13                	mov    edx,DWORD PTR [ebx]
   6a5b8:	0f ba a2 cc 00 00 00 	bt     DWORD PTR [edx+0xcc],0x0
   6a5bf:	00
   6a5c0:	72 06                	jb     0x6a5c8
   6a5c2:	83 c3 08             	add    ebx,0x8
   6a5c5:	e2 ef                	loop   0x6a5b6
   6a5c7:	c3                   	ret
   6a5c8:	f7 d9                	neg    ecx
   6a5ca:	83 c1 08             	add    ecx,0x8
   6a5cd:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   6a5d0:	2b c3                	sub    eax,ebx
   6a5d2:	83 f8 00             	cmp    eax,0x0
   6a5d5:	7f 00                	jg     0x6a5d7
   6a5d7:	83 f9 07             	cmp    ecx,0x7
   6a5da:	74 0d                	je     0x6a5e9
   6a5dc:	f7 d9                	neg    ecx
   6a5de:	83 c1 08             	add    ecx,0x8
   6a5e1:	99                   	cdq
   6a5e2:	f7 f9                	idiv   ecx
   6a5e4:	b8 00 00 00 00       	mov    eax,0x0
   6a5e9:	60                   	pusha
   6a5ea:	8b c0                	mov    eax,eax
   6a5ec:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   6a5f3:	46 01 00
   6a5f6:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   6a5fd:	00 00 00
   6a600:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   6a607:	00 00 00
   6a60a:	bb 08 00 00 00       	mov    ebx,0x8
   6a60f:	bf 64 00 00 00       	mov    edi,0x64
   6a614:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   6a61a:	81 c7 a0 00 00 00    	add    edi,0xa0
   6a620:	b9 00 00 0a 00       	mov    ecx,0xa0000
   6a625:	2b 0d 55 01 00 00    	sub    ecx,DWORD PTR ds:0x155
   6a62b:	03 f9                	add    edi,ecx
   6a62d:	e8 73 7a fb ff       	call   0x220a5
   6a632:	61                   	popa
   6a633:	f7 d8                	neg    eax
   6a635:	a3 3c c8 05 00       	mov    ds:0x5c83c,eax
   6a63a:	61                   	popa
   6a63b:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a6f9 <.data+0x6a6f9>:
   6a6f9:	bf a4 c3 05 00       	mov    edi,0x5c3a4
   6a6fe:	b9 08 00 00 00       	mov    ecx,0x8
   6a703:	51                   	push   ecx
   6a704:	8b 07                	mov    eax,DWORD PTR [edi]
   6a706:	b9 07 00 00 00       	mov    ecx,0x7
   6a70b:	be 64 c3 05 00       	mov    esi,0x5c364
   6a710:	39 06                	cmp    DWORD PTR [esi],eax
   6a712:	74 05                	je     0x6a719
   6a714:	83 c6 08             	add    esi,0x8
   6a717:	e2 f7                	loop   0x6a710
   6a719:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   6a71c:	89 47 08             	mov    DWORD PTR [edi+0x8],eax
   6a71f:	83 c7 10             	add    edi,0x10
   6a722:	59                   	pop    ecx
   6a723:	e2 de                	loop   0x6a703
   6a725:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00031aad <.data+0x31aad>:
   31aad:	53                   	push   ebx
   31aae:	66 bb ac 01          	mov    bx,0x1ac
   31ab2:	66 89 9d 36 01 00 00 	mov    WORD PTR [ebp+0x136],bx
   31ab9:	bb 00 00 00 00       	mov    ebx,0x0
   31abe:	66 89 9d 38 01 00 00 	mov    WORD PTR [ebp+0x138],bx
   31ac5:	66 c7 85 34 01 00 00 	mov    WORD PTR [ebp+0x134],0x2b
   31acc:	2b 00
   31ace:	66 c7 85 3a 01 00 00 	mov    WORD PTR [ebp+0x13a],0x20
   31ad5:	20 00
   31ad7:	5b                   	pop    ebx
   31ad8:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003ec4d <.data+0x3ec4d>:
   3ec4d:	83 3d ce 0f 03 00 40 	cmp    DWORD PTR ds:0x30fce,0x40
   3ec54:	7c 2d                	jl     0x3ec83
   3ec56:	ff 0d 6c ca 05 00    	dec    DWORD PTR ds:0x5ca6c
   3ec5c:	83 2d ce 0f 03 00 40 	sub    DWORD PTR ds:0x30fce,0x40
   3ec63:	83 05 f2 84 06 00 0e 	add    DWORD PTR ds:0x684f2,0xe
   3ec6a:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   3ec6f:	39 05 f2 84 06 00    	cmp    DWORD PTR ds:0x684f2,eax
   3ec75:	7c 0a                	jl     0x3ec81
   3ec77:	c7 05 f2 84 06 00 fe 	mov    DWORD PTR ds:0x684f2,0x684fe
   3ec7e:	84 06 00
   3ec81:	eb ca                	jmp    0x3ec4d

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
   67de8:
