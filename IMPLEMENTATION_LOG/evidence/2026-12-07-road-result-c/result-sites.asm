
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
   32526:	b8 08 00 00 00       	mov    eax,0x8
   3252b:	83 f8 08             	cmp    eax,0x8
   3252e:	0f 85 f2 01 00 00    	jne    0x32726
   32534:	b9 08 00 00 00       	mov    ecx,0x8
   32539:	be 98 f6 04 00       	mov    esi,0x4f698
   3253e:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x0
   32545:	00
   32546:	72 08                	jb     0x32550
   32548:	81 c6 48 01 00 00    	add    esi,0x148
   3254e:	e2 ee                	loop   0x3253e
   32550:	8b 86 e4 00 00 00    	mov    eax,DWORD PTR [esi+0xe4]
   32556:	8b 9e d4 00 00 00    	mov    ebx,DWORD PTR [esi+0xd4]
   3255c:	8b fe                	mov    edi,esi
   3255e:	83 f8 ff             	cmp    eax,0xffffffff
   32561:	74 3d                	je     0x325a0
   32563:	b9 08 00 00 00       	mov    ecx,0x8
   32568:	be 98 f6 04 00       	mov    esi,0x4f698
   3256d:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x0
   32574:	00
   32575:	72 21                	jb     0x32598
   32577:	3b 9e d4 00 00 00    	cmp    ebx,DWORD PTR [esi+0xd4]
   3257d:	75 19                	jne    0x32598
   3257f:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   32586:	74 10                	je     0x32598
   32588:	3b 86 e4 00 00 00    	cmp    eax,DWORD PTR [esi+0xe4]
   3258e:	7c 10                	jl     0x325a0
   32590:	ff 8e d4 00 00 00    	dec    DWORD PTR [esi+0xd4]
   32596:	eb 08                	jmp    0x325a0
   32598:	81 c6 48 01 00 00    	add    esi,0x148
   3259e:	e2 cd                	loop   0x3256d
   325a0:	bb 98 f6 04 00       	mov    ebx,0x4f698
   325a5:	b9 08 00 00 00       	mov    ecx,0x8
   325aa:	bd 64 00 00 00       	mov    ebp,0x64
   325af:	83 bb e4 00 00 00 ff 	cmp    DWORD PTR [ebx+0xe4],0xffffffff
   325b6:	74 1f                	je     0x325d7
   325b8:	8b 83 e4 00 00 00    	mov    eax,DWORD PTR [ebx+0xe4]
   325be:	6b c0 0a             	imul   eax,eax,0xa
   325c1:	c7 43 24 64 00 00 00 	mov    DWORD PTR [ebx+0x24],0x64
   325c8:	29 43 24             	sub    DWORD PTR [ebx+0x24],eax
   325cb:	66 c7 83 a2 00 00 00 	mov    WORD PTR [ebx+0xa2],0x0
   325d2:	00 00
   325d4:	83 ed 0a             	sub    ebp,0xa
   325d7:	81 c3 48 01 00 00    	add    ebx,0x148
   325dd:	e2 d0                	loop   0x325af
   325df:	be 64 c3 05 00       	mov    esi,0x5c364
   325e4:	b9 08 00 00 00       	mov    ecx,0x8
   325e9:	8b 1e                	mov    ebx,DWORD PTR [esi]
   325eb:	83 bb e4 00 00 00 ff 	cmp    DWORD PTR [ebx+0xe4],0xffffffff
   325f2:	75 19                	jne    0x3260d
   325f4:	c7 83 d4 00 00 00 00 	mov    DWORD PTR [ebx+0xd4],0x0
   325fb:	00 00 00
   325fe:	89 6b 24             	mov    DWORD PTR [ebx+0x24],ebp
   32601:	66 c7 83 a2 00 00 00 	mov    WORD PTR [ebx+0xa2],0x0
   32608:	00 00
   3260a:	83 ed 0a             	sub    ebp,0xa
   3260d:	83 c6 08             	add    esi,0x8
   32610:	e2 d7                	loop   0x325e9
   32612:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x0
   32619:	00 00
   3261b:	e8 65 7a 03 00       	call   0x6a085
   32620:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x1
   32627:	01 00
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

00067ac8 <.data+0x67ac8>:
   67ac8:	c6 05 1a 2b 02 00 01 	mov    BYTE PTR ds:0x22b1a,0x1
   67acf:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067c5a <.data+0x67c5a>:
   67c5a:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x2
   67c61:	02 00
   67c63:	c6 05 77 9e 05 00 01 	mov    BYTE PTR ds:0x59e77,0x1
   67c6a:	c7 05 e2 93 05 00 c8 	mov    DWORD PTR ds:0x593e2,0xc8
   67c71:	00 00 00
   67c74:	eb 03                	jmp    0x67c79
