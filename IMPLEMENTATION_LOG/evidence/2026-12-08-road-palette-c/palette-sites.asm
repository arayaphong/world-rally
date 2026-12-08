# GNU objdump on the WAV ROAD.EXE. Displayed instruction locations and direct
# branch targets are LE object 1 offsets, converted from file offsets minus 0xde00.

# Wait for retrace and generic DAC helper
    378:	66 50                	push   ax
    37a:	66 52                	push   dx
    37c:	66 ba da 03          	mov    dx,0x3da
    380:	ec                   	in     al,dx
    381:	eb 00                	jmp    0x383
    383:	a8 08                	test   al,0x8
    385:	74 07                	je     0x38e
    387:	ec                   	in     al,dx
    388:	eb 00                	jmp    0x38a
    38a:	a8 08                	test   al,0x8
    38c:	74 f9                	je     0x387
    38e:	ec                   	in     al,dx
    38f:	eb 00                	jmp    0x391
    391:	a8 08                	test   al,0x8
    393:	74 f9                	je     0x38e
    395:	66 5a                	pop    dx
    397:	66 58                	pop    ax
    399:	c3                   	ret
    39a:	66 52                	push   dx
    39c:	66 ba c8 03          	mov    dx,0x3c8
    3a0:	ee                   	out    dx,al
    3a1:	66 ba c9 03          	mov    dx,0x3c9
    3a5:	8a 06                	mov    al,BYTE PTR [esi]
    3a7:	c0 e8 02             	shr    al,0x2
    3aa:	ee                   	out    dx,al
    3ab:	8a 46 01             	mov    al,BYTE PTR [esi+0x1]
    3ae:	c0 e8 02             	shr    al,0x2
    3b1:	ee                   	out    dx,al
    3b2:	8a 46 02             	mov    al,BYTE PTR [esi+0x2]
    3b5:	c0 e8 02             	shr    al,0x2
    3b8:	ee                   	out    dx,al
    3b9:	83 c6 03             	add    esi,0x3
    3bc:	e2 e7                	loop   0x3a5
    3be:	66 5a                	pop    dx
    3c0:	c3                   	ret

# Startup palette and exit fade
   594c4:	bf cc 95 05 00       	mov    edi,0x595cc
   594c9:	b9 00 01 00 00       	mov    ecx,0x100
   594ce:	b4 00                	mov    ah,0x0
   594d0:	66 ba c7 03          	mov    dx,0x3c7
   594d4:	8a c4                	mov    al,ah
   594d6:	fe c4                	inc    ah
   594d8:	ee                   	out    dx,al
   594d9:	66 ba c9 03          	mov    dx,0x3c9
   594dd:	ec                   	in     al,dx
   594de:	aa                   	stos   BYTE PTR es:[edi],al
   594df:	eb 00                	jmp    0x594e1
   594e1:	ec                   	in     al,dx
   594e2:	aa                   	stos   BYTE PTR es:[edi],al
   594e3:	eb 00                	jmp    0x594e5
   594e5:	ec                   	in     al,dx
   594e6:	aa                   	stos   BYTE PTR es:[edi],al
   594e7:	eb 00                	jmp    0x594e9
   594e9:	e2 e5                	loop   0x594d0
   594eb:	b9 40 00 00 00       	mov    ecx,0x40
   594f0:	e8 83 6e fa ff       	call   0x378
   594f5:	51                   	push   ecx
   594f6:	bb 01 00 00 00       	mov    ebx,0x1
   594fb:	e8 8e 00 00 00       	call   0x5958e
   59500:	59                   	pop    ecx
   59501:	e2 ed                	loop   0x594f0
   59503:	c3                   	ret
   59504:	e8 6f 6e fa ff       	call   0x378
   59509:	bf 00 00 0a 00       	mov    edi,0xa0000
   5950e:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   59514:	b9 80 3e 00 00       	mov    ecx,0x3e80
   59519:	2b c0                	sub    eax,eax
   5951b:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   5951d:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   59523:	b9 80 3e 00 00       	mov    ecx,0x3e80
   59528:	2b c0                	sub    eax,eax
   5952a:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   5952c:	e8 47 6e fa ff       	call   0x378
   59531:	b9 00 03 00 00       	mov    ecx,0x300
   59536:	ba c8 03 00 00       	mov    edx,0x3c8
   5953b:	b0 00                	mov    al,0x0
   5953d:	ee                   	out    dx,al
   5953e:	66 ba c9 03          	mov    dx,0x3c9
   59542:	be cc 98 05 00       	mov    esi,0x598cc
   59547:	ac                   	lods   al,BYTE PTR ds:[esi]
   59548:	ee                   	out    dx,al
   59549:	eb 00                	jmp    0x5954b
   5954b:	e2 fa                	loop   0x59547
   5954d:	c3                   	ret
   5954e:	00 00                	add    BYTE PTR [eax],al
   59550:	00 00                	add    BYTE PTR [eax],al
   59552:	00 00                	add    BYTE PTR [eax],al
   59554:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x0
   5955b:	00
   5955c:	75 01                	jne    0x5955f
   5955e:	c3                   	ret
   5955f:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   59565:	01 1d e2 93 05 00    	add    DWORD PTR ds:0x593e2,ebx
   5956b:	81 3d e2 93 05 00 c8 	cmp    DWORD PTR ds:0x593e2,0xc8
   59572:	00 00 00
   59575:	7c e7                	jl     0x5955e
   59577:	81 3d e2 93 05 00 18 	cmp    DWORD PTR ds:0x593e2,0x118
   5957e:	01 00 00
   59581:	7c 0b                	jl     0x5958e
   59583:	e8 95 b1 fc ff       	call   0x2471d
   59588:	e8 3b 07 00 00       	call   0x59cc8
   5958d:	c3                   	ret
   5958e:	2b ed                	sub    ebp,ebp
   59590:	b9 00 01 00 00       	mov    ecx,0x100
   59595:	ba c8 03 00 00       	mov    edx,0x3c8
   5959a:	b0 00                	mov    al,0x0
   5959c:	ee                   	out    dx,al
   5959d:	66 ba c9 03          	mov    dx,0x3c9
   595a1:	be cc 95 05 00       	mov    esi,0x595cc
   595a6:	8b fe                	mov    edi,esi
   595a8:	ac                   	lods   al,BYTE PTR ds:[esi]
   595a9:	ee                   	out    dx,al
   595aa:	2a c3                	sub    al,bl
   595ac:	0a c0                	or     al,al
   595ae:	79 02                	jns    0x595b2
   595b0:	2a c0                	sub    al,al
   595b2:	aa                   	stos   BYTE PTR es:[edi],al
   595b3:	ac                   	lods   al,BYTE PTR ds:[esi]
   595b4:	ee                   	out    dx,al
   595b5:	2a c3                	sub    al,bl
   595b7:	0a c0                	or     al,al
   595b9:	79 02                	jns    0x595bd
   595bb:	2a c0                	sub    al,al
   595bd:	aa                   	stos   BYTE PTR es:[edi],al
   595be:	ac                   	lods   al,BYTE PTR ds:[esi]
   595bf:	ee                   	out    dx,al
   595c0:	2a c3                	sub    al,bl
   595c2:	0a c0                	or     al,al
   595c4:	79 02                	jns    0x595c8
   595c6:	2a c0                	sub    al,al
   595c8:	aa                   	stos   BYTE PTR es:[edi],al
   595c9:	e2 dd                	loop   0x595a8
   595cb:	c3                   	ret

# Track palette and camera continuation
   530bc:	66 83 3d 4c 29 05 00 	cmp    WORD PTR ds:0x5294c,0xffff
   530c3:	ff
   530c4:	74 1f                	je     0x530e5
   530c6:	a1 00 42 01 00       	mov    eax,ds:0x14200
   530cb:	66 29 05 4e 29 05 00 	sub    WORD PTR ds:0x5294e,ax
   530d2:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x0
   530d9:	00
   530da:	7f 09                	jg     0x530e5
   530dc:	66 c7 05 4c 29 05 00 	mov    WORD PTR ds:0x5294c,0xffff
   530e3:	ff ff
   530e5:	c7 05 50 29 05 00 00 	mov    DWORD PTR ds:0x52950,0x0
   530ec:	00 00 00
   530ef:	66 83 3d 4c 29 05 00 	cmp    WORD PTR ds:0x5294c,0xffff
   530f6:	ff
   530f7:	0f 84 90 00 00 00    	je     0x5318d
   530fd:	66 ba c8 03          	mov    dx,0x3c8
   53101:	b0 c0                	mov    al,0xc0
   53103:	ee                   	out    dx,al
   53104:	66 ba c9 03          	mov    dx,0x3c9
   53108:	8b 35 46 45 06 00    	mov    esi,DWORD PTR ds:0x64546
   5310e:	81 c6 40 ff ff ff    	add    esi,0xffffff40
   53114:	b9 20 00 00 00       	mov    ecx,0x20
   53119:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x10
   53120:	10
   53121:	7c 18                	jl     0x5313b
   53123:	66 83 3d 11 bc 05 00 	cmp    WORD PTR ds:0x5bc11,0x0
   5312a:	00
   5312b:	7c 0e                	jl     0x5313b
   5312d:	ac                   	lods   al,BYTE PTR ds:[esi]
   5312e:	ee                   	out    dx,al
   5312f:	b0 00                	mov    al,0x0
   53131:	46                   	inc    esi
   53132:	ee                   	out    dx,al
   53133:	b0 00                	mov    al,0x0
   53135:	46                   	inc    esi
   53136:	ee                   	out    dx,al
   53137:	e2 f4                	loop   0x5312d
   53139:	eb 08                	jmp    0x53143
   5313b:	ac                   	lods   al,BYTE PTR ds:[esi]
   5313c:	ee                   	out    dx,al
   5313d:	ac                   	lods   al,BYTE PTR ds:[esi]
   5313e:	ee                   	out    dx,al
   5313f:	ac                   	lods   al,BYTE PTR ds:[esi]
   53140:	ee                   	out    dx,al
   53141:	e2 f8                	loop   0x5313b
   53143:	81 3d d8 84 06 00 f0 	cmp    DWORD PTR ds:0x684d8,0x684f0
   5314a:	84 06 00
   5314d:	7c 0a                	jl     0x53159
   5314f:	c7 05 d8 84 06 00 de 	mov    DWORD PTR ds:0x684d8,0x684de
   53156:	84 06 00
   53159:	a1 90 31 05 00       	mov    eax,ds:0x53190
   5315e:	0f be 00             	movsx  eax,BYTE PTR [eax]
   53161:	a3 50 29 05 00       	mov    ds:0x52950,eax
   53166:	29 05 f8 0f 03 00    	sub    DWORD PTR ds:0x30ff8,eax
   5316c:	a1 00 42 01 00       	mov    eax,ds:0x14200
   53171:	01 05 90 31 05 00    	add    DWORD PTR ds:0x53190,eax
   53177:	81 3d 90 31 05 00 a9 	cmp    DWORD PTR ds:0x53190,0x531a9
   5317e:	31 05 00
   53181:	7c 0a                	jl     0x5318d
   53183:	c7 05 90 31 05 00 94 	mov    DWORD PTR ds:0x53190,0x53194
   5318a:	31 05 00
   5318d:	c3                   	ret

# Seed exit palette
   59bcc:	be cc 98 05 00       	mov    esi,0x598cc
   59bd1:	bf cc 95 05 00       	mov    edi,0x595cc
   59bd6:	b9 c0 00 00 00       	mov    ecx,0xc0
   59bdb:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   59bdd:	c3                   	ret

# QUIT selection enters the shared fade
   59e2d:	83 3d 7c 9f 05 00 00 	cmp    DWORD PTR ds:0x59f7c,0x0
   59e34:	75 09                	jne    0x59e3f
   59e36:	c6 05 78 9e 05 00 01 	mov    BYTE PTR ds:0x59e78,0x1
   59e3d:	eb 37                	jmp    0x59e76
   59e3f:	83 3d 7c 9f 05 00 01 	cmp    DWORD PTR ds:0x59f7c,0x1
   59e46:	75 12                	jne    0x59e5a
   59e48:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x2
   59e4f:	02 00
   59e51:	c6 05 78 9e 05 00 01 	mov    BYTE PTR ds:0x59e78,0x1
   59e58:	eb 1c                	jmp    0x59e76
   59e5a:	66 c7 05 52 95 05 00 	mov    WORD PTR ds:0x59552,0x2
   59e61:	02 00
   59e63:	c6 05 77 9e 05 00 01 	mov    BYTE PTR ds:0x59e77,0x1
   59e6a:	c7 05 e2 93 05 00 c8 	mov    DWORD PTR ds:0x593e2,0xc8
   59e71:	00 00 00
   59e74:	eb 03                	jmp    0x59e79

# Scene initializer and live calls
   645f6:	e8 28 34 00 00       	call   0x67a23
   645fb:	e8 95 4c ff ff       	call   0x59295
   64600:	e8 32 74 ff ff       	call   0x5ba37
   64605:	e8 9a 87 fe ff       	call   0x4cda4
   6460a:	e8 0b e3 fe ff       	call   0x5291a
   6460f:	e8 b0 eb fd ff       	call   0x431c4
   64614:	e8 9b 27 fe ff       	call   0x46db4
   64619:	e8 ef f5 ff ff       	call   0x63c0d
   6461e:	e8 38 f4 fb ff       	call   0x23a5b
   64623:	e8 e0 f9 fb ff       	call   0x24008
   64628:	e8 97 4e ff ff       	call   0x594c4
   6462d:	e8 d2 4e ff ff       	call   0x59504
   64632:	e8 41 bd f9 ff       	call   0x378
   64637:	e8 90 55 ff ff       	call   0x59bcc
   6463c:	c7 05 3c 47 06 00 00 	mov    DWORD PTR ds:0x6473c,0x0
   64643:	00 00 00
   64646:	e8 8d 5c ff ff       	call   0x5a2d8
   6464b:	c3                   	ret
   6464c:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   64653:	75 0f                	jne    0x64664
   64655:	e8 ca f0 fb ff       	call   0x23724
   6465a:	c7 05 5c 80 06 00 00 	mov    DWORD PTR ds:0x6805c,0x0
   64661:	00 00 00
   64664:	e8 eb 4e ff ff       	call   0x59554
   64669:	81 3d c0 0f 03 00 00 	cmp    DWORD PTR ds:0x30fc0,0x140000
   64670:	00 14 00
   64673:	7f 05                	jg     0x6467a
   64675:	e8 71 56 ff ff       	call   0x59ceb
   6467a:	83 3d 3c 47 06 00 02 	cmp    DWORD PTR ds:0x6473c,0x2
   64681:	7c 05                	jl     0x64688
   64683:	e8 a1 50 fe ff       	call   0x49729
   64688:	83 3d 80 9f 05 00 01 	cmp    DWORD PTR ds:0x59f80,0x1
   6468f:	74 64                	je     0x646f5
   64691:	e8 ef 7b ff ff       	call   0x5c285
   64696:	e8 3d ba fe ff       	call   0x500d8
   6469b:	e8 1c ea fe ff       	call   0x530bc

# Result writer dispatcher
   2471d:	80 3d 77 9e 05 00 00 	cmp    BYTE PTR ds:0x59e77,0x0
   24724:	75 8b                	jne    0x246b1
   24726:	b8 08 00 00 00       	mov    eax,0x8
   2472b:	83 f8 08             	cmp    eax,0x8
   2472e:	0f 85 f2 01 00 00    	jne    0x24926
   24734:	b9 08 00 00 00       	mov    ecx,0x8
   24739:	be 98 f6 04 00       	mov    esi,0x4f698
   2473e:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x0
   24745:	00
   24746:	72 08                	jb     0x24750
   24748:	81 c6 48 01 00 00    	add    esi,0x148
   2474e:	e2 ee                	loop   0x2473e
   24750:	8b 86 e4 00 00 00    	mov    eax,DWORD PTR [esi+0xe4]
   24756:	8b 9e d4 00 00 00    	mov    ebx,DWORD PTR [esi+0xd4]
   2475c:	8b fe                	mov    edi,esi
   2475e:	83 f8 ff             	cmp    eax,0xffffffff
   24761:	74 3d                	je     0x247a0
