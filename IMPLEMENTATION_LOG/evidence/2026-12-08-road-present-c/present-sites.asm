# WAV ROAD.EXE. GNU objdump instruction addresses and direct near branches converted
# from file offsets to LE object 1 offsets by subtracting 0xde00.

# outer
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
   646a0:	e8 6f c5 fc ff       	call   0x30c14

# present
   49729:	83 3d 6a 26 05 00 00 	cmp    DWORD PTR ds:0x5266a,0x0
   49730:	7e 28                	jle    0x4975a
   49732:	66 83 3d 13 bc 05 00 	cmp    WORD PTR ds:0x5bc13,0x0
   49739:	00
   4973a:	7c 13                	jl     0x4974f
   4973c:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   49741:	c7 00 f8 96 04 00    	mov    DWORD PTR [eax],0x496f8
   49747:	83 c0 04             	add    eax,0x4
   4974a:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   4974f:	a1 00 42 01 00       	mov    eax,ds:0x14200
   49754:	29 05 6a 26 05 00    	sub    DWORD PTR ds:0x5266a,eax
   4975a:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x1
   49761:	01
   49762:	75 55                	jne    0x497b9
   49764:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x2
   4976b:	02
   4976c:	74 4b                	je     0x497b9
   4976e:	be 98 f6 04 00       	mov    esi,0x4f698
   49773:	b9 08 00 00 00       	mov    ecx,0x8
   49778:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   4977f:	01
   49780:	73 12                	jae    0x49794
   49782:	83 be e4 00 00 00 01 	cmp    DWORD PTR [esi+0xe4],0x1
   49789:	7f 2e                	jg     0x497b9
   4978b:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   49792:	74 25                	je     0x497b9
   49794:	81 c6 48 01 00 00    	add    esi,0x148
   4979a:	e2 dc                	loop   0x49778
   4979c:	66 83 3d 13 bc 05 00 	cmp    WORD PTR ds:0x5bc13,0x0
   497a3:	00
   497a4:	7c 13                	jl     0x497b9
   497a6:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   497ab:	c7 00 08 97 04 00    	mov    DWORD PTR [eax],0x49708
   497b1:	83 c0 04             	add    eax,0x4
   497b4:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   497b9:	8b 35 d8 84 06 00    	mov    esi,DWORD PTR ds:0x684d8
   497bf:	0f b7 5e fe          	movzx  ebx,WORD PTR [esi-0x2]
   497c3:	a1 00 42 01 00       	mov    eax,ds:0x14200
   497c8:	01 05 d4 84 06 00    	add    DWORD PTR ds:0x684d4,eax
   497ce:	83 3d d4 84 06 00 04 	cmp    DWORD PTR ds:0x684d4,0x4
   497d5:	7c 0c                	jl     0x497e3
   497d7:	83 2d d4 84 06 00 04 	sub    DWORD PTR ds:0x684d4,0x4
   497de:	83 c6 02             	add    esi,0x2
   497e1:	eb 02                	jmp    0x497e5
   497e3:	eb 13                	jmp    0x497f8
   497e5:	81 fe f0 84 06 00    	cmp    esi,0x684f0
   497eb:	7e 05                	jle    0x497f2
   497ed:	be f0 84 06 00       	mov    esi,0x684f0
   497f2:	89 35 d8 84 06 00    	mov    DWORD PTR ds:0x684d8,esi
   497f8:	89 1d 7d 98 04 00    	mov    DWORD PTR ds:0x4987d,ebx
   497fe:	80 3d ce 81 04 00 00 	cmp    BYTE PTR ds:0x481ce,0x0
   49805:	0f 85 5c ea ff ff    	jne    0x48267
   4980b:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   49812:	74 64                	je     0x49878
   49814:	81 05 65 06 00 00 80 	add    DWORD PTR ds:0x665,0x280
   4981b:	02 00 00
   4981e:	e8 5e 00 00 00       	call   0x49881
   49823:	e8 a1 05 00 00       	call   0x49dc9
   49828:	e8 a5 06 00 00       	call   0x49ed2
   4982d:	eb 05                	jmp    0x49834
   4982f:	e8 d9 09 00 00       	call   0x4a20d
   49834:	81 2d 65 06 00 00 80 	sub    DWORD PTR ds:0x665,0x280
   4983b:	02 00 00
   4983e:	8b 1d 7d 98 04 00    	mov    ebx,DWORD PTR ds:0x4987d
   49844:	bf 00 00 0a 00       	mov    edi,0xa0000
   49849:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   4984f:	81 c7 40 01 00 00    	add    edi,0x140
   49855:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   4985b:	81 c6 40 01 00 00    	add    esi,0x140
   49861:	03 f3                	add    esi,ebx
   49863:	03 f3                	add    esi,ebx
   49865:	03 f3                	add    esi,ebx
   49867:	03 f3                	add    esi,ebx
   49869:	b9 e0 3d 00 00       	mov    ecx,0x3de0
   4986e:	2b cb                	sub    ecx,ebx
   49870:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   49872:	33 c0                	xor    eax,eax
   49874:	8b cb                	mov    ecx,ebx
   49876:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   49878:	c3                   	ret
   49879:	c6 00 00             	mov    BYTE PTR [eax],0x0
   4987c:	00 00                	add    BYTE PTR [eax],al

# setup
   48267:	ff 05 5f 82 04 00    	inc    DWORD PTR ds:0x4825f
   4826d:	c1 3d d8 91 04 00 0f 	sar    DWORD PTR ds:0x491d8,0xf
   48274:	a1 63 82 04 00       	mov    eax,ds:0x48263
   48279:	39 05 d8 91 04 00    	cmp    DWORD PTR ds:0x491d8,eax
   4827f:	7e 05                	jle    0x48286
   48281:	a3 d8 91 04 00       	mov    ds:0x491d8,eax
   48286:	f7 d8                	neg    eax
   48288:	39 05 d8 91 04 00    	cmp    DWORD PTR ds:0x491d8,eax
   4828e:	7d 05                	jge    0x48295
   48290:	a3 d8 91 04 00       	mov    ds:0x491d8,eax
   48295:	e8 36 00 00 00       	call   0x482d0
   4829a:	e8 e9 03 00 00       	call   0x48688
   4829f:	c7 05 d0 91 04 00 40 	mov    DWORD PTR ds:0x491d0,0x140
   482a6:	01 00 00
   482a9:	c7 05 d4 91 04 00 c5 	mov    DWORD PTR ds:0x491d4,0xc5
   482b0:	00 00 00
   482b3:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   482b9:	81 c6 80 02 00 00    	add    esi,0x280
   482bf:	89 35 c4 91 04 00    	mov    DWORD PTR ds:0x491c4,esi
   482c5:	e8 71 04 00 00       	call   0x4873b
   482ca:	e8 47 05 00 00       	call   0x48816
   482cf:	c3                   	ret
   482d0:	80 3d ce 81 04 00 02 	cmp    BYTE PTR ds:0x481ce,0x2
   482d7:	0f 85 26 01 00 00    	jne    0x48403
   482dd:	8b 15 65 06 00 00    	mov    edx,DWORD PTR ds:0x665
   482e3:	83 3d d8 91 04 00 00 	cmp    DWORD PTR ds:0x491d8,0x0
   482ea:	0f 8c 8c 00 00 00    	jl     0x4837c
   482f0:	8b fa                	mov    edi,edx
   482f2:	81 c7 bf c1 00 00    	add    edi,0xc1bf
   482f8:	b9 1e 00 00 00       	mov    ecx,0x1e
   482fd:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   48300:	88 07                	mov    BYTE PTR [edi],al
   48302:	81 c7 40 01 00 00    	add    edi,0x140
   48308:	49                   	dec    ecx
   48309:	75 f2                	jne    0x482fd
   4830b:	8b fa                	mov    edi,edx
   4830d:	81 c7 7e ca 00 00    	add    edi,0xca7e
   48313:	b9 14 00 00 00       	mov    ecx,0x14
   48318:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   4831b:	88 07                	mov    BYTE PTR [edi],al
   4831d:	81 c7 40 01 00 00    	add    edi,0x140
   48323:	49                   	dec    ecx
   48324:	75 f2                	jne    0x48318
   48326:	8b fa                	mov    edi,edx
   48328:	81 c7 00 19 00 00    	add    edi,0x1900
   4832e:	b9 22 00 00 00       	mov    ecx,0x22
   48333:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   48336:	88 07                	mov    BYTE PTR [edi],al
   48338:	81 c7 40 01 00 00    	add    edi,0x140
   4833e:	49                   	dec    ecx
   4833f:	75 f2                	jne    0x48333
   48341:	8b fa                	mov    edi,edx
   48343:	81 c7 01 19 00 00    	add    edi,0x1901
   48349:	b9 14 00 00 00       	mov    ecx,0x14
   4834e:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   48351:	88 07                	mov    BYTE PTR [edi],al
   48353:	81 c7 40 01 00 00    	add    edi,0x140
   48359:	49                   	dec    ecx
   4835a:	75 f2                	jne    0x4834e
   4835c:	8b fa                	mov    edi,edx
   4835e:	81 c7 02 19 00 00    	add    edi,0x1902
   48364:	b9 06 00 00 00       	mov    ecx,0x6
   48369:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   4836c:	88 07                	mov    BYTE PTR [edi],al
   4836e:	81 c7 40 01 00 00    	add    edi,0x140
   48374:	49                   	dec    ecx
   48375:	75 f2                	jne    0x48369
   48377:	e9 87 00 00 00       	jmp    0x48403
   4837c:	8b fa                	mov    edi,edx
   4837e:	81 c7 00 c3 00 00    	add    edi,0xc300
   48384:	b9 1c 00 00 00       	mov    ecx,0x1c
   48389:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   4838c:	88 07                	mov    BYTE PTR [edi],al
   4838e:	81 c7 40 01 00 00    	add    edi,0x140
   48394:	49                   	dec    ecx
   48395:	75 f2                	jne    0x48389
   48397:	8b fa                	mov    edi,edx
   48399:	81 c7 41 d3 00 00    	add    edi,0xd341
   4839f:	b9 10 00 00 00       	mov    ecx,0x10
   483a4:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   483a7:	88 07                	mov    BYTE PTR [edi],al
   483a9:	81 c7 40 01 00 00    	add    edi,0x140
   483af:	49                   	dec    ecx
   483b0:	75 f2                	jne    0x483a4
   483b2:	8b fa                	mov    edi,edx
   483b4:	81 c7 ff 18 00 00    	add    edi,0x18ff
   483ba:	b9 24 00 00 00       	mov    ecx,0x24
   483bf:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   483c2:	88 07                	mov    BYTE PTR [edi],al
   483c4:	81 c7 40 01 00 00    	add    edi,0x140
   483ca:	49                   	dec    ecx
   483cb:	75 f2                	jne    0x483bf
   483cd:	8b fa                	mov    edi,edx
   483cf:	81 c7 fe 18 00 00    	add    edi,0x18fe
   483d5:	b9 16 00 00 00       	mov    ecx,0x16
   483da:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   483dd:	88 07                	mov    BYTE PTR [edi],al
   483df:	81 c7 40 01 00 00    	add    edi,0x140
   483e5:	49                   	dec    ecx
   483e6:	75 f2                	jne    0x483da
   483e8:	8b fa                	mov    edi,edx
   483ea:	81 c7 fd 18 00 00    	add    edi,0x18fd
   483f0:	b9 08 00 00 00       	mov    ecx,0x8
   483f5:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   483f8:	88 07                	mov    BYTE PTR [edi],al
   483fa:	81 c7 40 01 00 00    	add    edi,0x140
   48400:	49                   	dec    ecx
   48401:	75 f2                	jne    0x483f5
   48403:	80 3d ce 81 04 00 03 	cmp    BYTE PTR ds:0x481ce,0x3
   4840a:	0f 85 77 02 00 00    	jne    0x48687
   48410:	8b 15 65 06 00 00    	mov    edx,DWORD PTR ds:0x665
   48416:	83 3d d8 91 04 00 fd 	cmp    DWORD PTR ds:0x491d8,0xfffffffd
   4841d:	0f 8c 3b 01 00 00    	jl     0x4855e
   48423:	83 3d d8 91 04 00 03 	cmp    DWORD PTR ds:0x491d8,0x3
   4842a:	0f 8c 57 02 00 00    	jl     0x48687
   48430:	8b fa                	mov    edi,edx
   48432:	81 c7 bf a8 00 00    	add    edi,0xa8bf
   48438:	b9 2b 00 00 00       	mov    ecx,0x2b
   4843d:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   48440:	88 07                	mov    BYTE PTR [edi],al
   48442:	81 c7 40 01 00 00    	add    edi,0x140
   48448:	49                   	dec    ecx
   48449:	75 f2                	jne    0x4843d
   4844b:	8b fa                	mov    edi,edx
   4844d:	81 c7 fe b3 00 00    	add    edi,0xb3fe
   48453:	b9 22 00 00 00       	mov    ecx,0x22
   48458:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   4845b:	88 07                	mov    BYTE PTR [edi],al
   4845d:	81 c7 40 01 00 00    	add    edi,0x140
   48463:	49                   	dec    ecx
   48464:	75 f2                	jne    0x48458
   48466:	8b fa                	mov    edi,edx
   48468:	81 c7 fd bd 00 00    	add    edi,0xbdfd
   4846e:	b9 1a 00 00 00       	mov    ecx,0x1a
   48473:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   48476:	88 07                	mov    BYTE PTR [edi],al
   48478:	81 c7 40 01 00 00    	add    edi,0x140
   4847e:	49                   	dec    ecx
   4847f:	75 f2                	jne    0x48473
   48481:	8b fa                	mov    edi,edx
   48483:	81 c7 7c ca 00 00    	add    edi,0xca7c
   48489:	b9 10 00 00 00       	mov    ecx,0x10
   4848e:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   48491:	88 07                	mov    BYTE PTR [edi],al
   48493:	81 c7 40 01 00 00    	add    edi,0x140
   48499:	49                   	dec    ecx
   4849a:	75 f2                	jne    0x4848e
   4849c:	8b fa                	mov    edi,edx
   4849e:	81 c7 fb d6 00 00    	add    edi,0xd6fb
   484a4:	b9 06 00 00 00       	mov    ecx,0x6
   484a9:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   484ac:	88 07                	mov    BYTE PTR [edi],al
   484ae:	81 c7 40 01 00 00    	add    edi,0x140
   484b4:	49                   	dec    ecx
   484b5:	75 f2                	jne    0x484a9
   484b7:	8b fa                	mov    edi,edx
   484b9:	81 c7 40 1f 00 00    	add    edi,0x1f40
   484bf:	b9 34 00 00 00       	mov    ecx,0x34
   484c4:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   484c7:	88 07                	mov    BYTE PTR [edi],al
   484c9:	81 c7 40 01 00 00    	add    edi,0x140
   484cf:	49                   	dec    ecx
   484d0:	75 f2                	jne    0x484c4
   484d2:	8b fa                	mov    edi,edx
   484d4:	81 c7 41 1f 00 00    	add    edi,0x1f41
   484da:	b9 2c 00 00 00       	mov    ecx,0x2c
   484df:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   484e2:	88 07                	mov    BYTE PTR [edi],al
   484e4:	81 c7 40 01 00 00    	add    edi,0x140
   484ea:	49                   	dec    ecx
   484eb:	75 f2                	jne    0x484df
   484ed:	8b fa                	mov    edi,edx
   484ef:	81 c7 42 1f 00 00    	add    edi,0x1f42
   484f5:	b9 22 00 00 00       	mov    ecx,0x22
   484fa:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   484fd:	88 07                	mov    BYTE PTR [edi],al
   484ff:	81 c7 40 01 00 00    	add    edi,0x140
   48505:	49                   	dec    ecx
   48506:	75 f2                	jne    0x484fa
   48508:	8b fa                	mov    edi,edx
   4850a:	81 c7 43 1f 00 00    	add    edi,0x1f43
   48510:	b9 1a 00 00 00       	mov    ecx,0x1a
   48515:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   48518:	88 07                	mov    BYTE PTR [edi],al
   4851a:	81 c7 40 01 00 00    	add    edi,0x140
   48520:	49                   	dec    ecx
   48521:	75 f2                	jne    0x48515
   48523:	8b fa                	mov    edi,edx
   48525:	81 c7 44 1f 00 00    	add    edi,0x1f44
   4852b:	b9 0f 00 00 00       	mov    ecx,0xf
   48530:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   48533:	88 07                	mov    BYTE PTR [edi],al
   48535:	81 c7 40 01 00 00    	add    edi,0x140
   4853b:	49                   	dec    ecx
   4853c:	75 f2                	jne    0x48530
   4853e:	8b fa                	mov    edi,edx
   48540:	81 c7 45 1f 00 00    	add    edi,0x1f45
   48546:	b9 07 00 00 00       	mov    ecx,0x7
   4854b:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   4854e:	88 07                	mov    BYTE PTR [edi],al
   48550:	81 c7 40 01 00 00    	add    edi,0x140
   48556:	49                   	dec    ecx
   48557:	75 f2                	jne    0x4854b
   48559:	e9 29 01 00 00       	jmp    0x48687
   4855e:	8b fa                	mov    edi,edx
   48560:	81 c7 c0 a8 00 00    	add    edi,0xa8c0
   48566:	b9 2c 00 00 00       	mov    ecx,0x2c
   4856b:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   4856e:	88 07                	mov    BYTE PTR [edi],al
   48570:	81 c7 40 01 00 00    	add    edi,0x140
   48576:	49                   	dec    ecx
   48577:	75 f2                	jne    0x4856b
   48579:	8b fa                	mov    edi,edx
   4857b:	81 c7 01 b4 00 00    	add    edi,0xb401
   48581:	b9 23 00 00 00       	mov    ecx,0x23
   48586:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   48589:	88 07                	mov    BYTE PTR [edi],al
   4858b:	81 c7 40 01 00 00    	add    edi,0x140
   48591:	49                   	dec    ecx
   48592:	75 f2                	jne    0x48586
   48594:	8b fa                	mov    edi,edx
   48596:	81 c7 02 be 00 00    	add    edi,0xbe02
   4859c:	b9 1b 00 00 00       	mov    ecx,0x1b
   485a1:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   485a4:	88 07                	mov    BYTE PTR [edi],al
   485a6:	81 c7 40 01 00 00    	add    edi,0x140
   485ac:	49                   	dec    ecx
   485ad:	75 f2                	jne    0x485a1
   485af:	8b fa                	mov    edi,edx
   485b1:	81 c7 83 ca 00 00    	add    edi,0xca83
   485b7:	b9 11 00 00 00       	mov    ecx,0x11
   485bc:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   485bf:	88 07                	mov    BYTE PTR [edi],al
   485c1:	81 c7 40 01 00 00    	add    edi,0x140
   485c7:	49                   	dec    ecx
   485c8:	75 f2                	jne    0x485bc
   485ca:	8b fa                	mov    edi,edx
   485cc:	81 c7 04 d7 00 00    	add    edi,0xd704
   485d2:	b9 07 00 00 00       	mov    ecx,0x7
   485d7:	8a 47 ff             	mov    al,BYTE PTR [edi-0x1]
   485da:	88 07                	mov    BYTE PTR [edi],al
   485dc:	81 c7 40 01 00 00    	add    edi,0x140
   485e2:	49                   	dec    ecx
   485e3:	75 f2                	jne    0x485d7
   485e5:	8b fa                	mov    edi,edx
   485e7:	81 c7 3f 1f 00 00    	add    edi,0x1f3f
   485ed:	b9 34 00 00 00       	mov    ecx,0x34
   485f2:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   485f5:	88 07                	mov    BYTE PTR [edi],al
   485f7:	81 c7 40 01 00 00    	add    edi,0x140
   485fd:	49                   	dec    ecx
   485fe:	75 f2                	jne    0x485f2
   48600:	8b fa                	mov    edi,edx
   48602:	81 c7 3e 1f 00 00    	add    edi,0x1f3e
   48608:	b9 2c 00 00 00       	mov    ecx,0x2c
   4860d:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   48610:	88 07                	mov    BYTE PTR [edi],al
   48612:	81 c7 40 01 00 00    	add    edi,0x140
   48618:	49                   	dec    ecx
   48619:	75 f2                	jne    0x4860d
   4861b:	8b fa                	mov    edi,edx
   4861d:	81 c7 3d 1f 00 00    	add    edi,0x1f3d
   48623:	b9 22 00 00 00       	mov    ecx,0x22
   48628:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   4862b:	88 07                	mov    BYTE PTR [edi],al
   4862d:	81 c7 40 01 00 00    	add    edi,0x140
   48633:	49                   	dec    ecx
   48634:	75 f2                	jne    0x48628
   48636:	8b fa                	mov    edi,edx
   48638:	81 c7 3c 1f 00 00    	add    edi,0x1f3c
   4863e:	b9 1a 00 00 00       	mov    ecx,0x1a
   48643:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   48646:	88 07                	mov    BYTE PTR [edi],al
   48648:	81 c7 40 01 00 00    	add    edi,0x140
   4864e:	49                   	dec    ecx
   4864f:	75 f2                	jne    0x48643
   48651:	8b fa                	mov    edi,edx
   48653:	81 c7 3b 1f 00 00    	add    edi,0x1f3b
   48659:	b9 0f 00 00 00       	mov    ecx,0xf
   4865e:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   48661:	88 07                	mov    BYTE PTR [edi],al
   48663:	81 c7 40 01 00 00    	add    edi,0x140
   48669:	49                   	dec    ecx
   4866a:	75 f2                	jne    0x4865e
   4866c:	8b fa                	mov    edi,edx
   4866e:	81 c7 3a 1f 00 00    	add    edi,0x1f3a
   48674:	b9 07 00 00 00       	mov    ecx,0x7
   48679:	8a 47 01             	mov    al,BYTE PTR [edi+0x1]
   4867c:	88 07                	mov    BYTE PTR [edi],al
   4867e:	81 c7 40 01 00 00    	add    edi,0x140
   48684:	49                   	dec    ecx
   48685:	75 f2                	jne    0x48679
   48687:	c3                   	ret
   48688:	80 3d ce 81 04 00 03 	cmp    BYTE PTR ds:0x481ce,0x3
   4868f:	7c 41                	jl     0x486d2
   48691:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   48697:	81 c6 40 01 00 00    	add    esi,0x140
   4869d:	8d be c0 f4 ff ff    	lea    edi,[esi-0xb40]
   486a3:	b9 50 00 00 00       	mov    ecx,0x50
   486a8:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   486aa:	8d b7 c0 fe ff ff    	lea    esi,[edi-0x140]
   486b0:	b9 80 02 00 00       	mov    ecx,0x280
   486b5:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   486b7:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   486bd:	81 c6 80 f7 00 00    	add    esi,0xf780
   486c3:	8d be 40 01 00 00    	lea    edi,[esi+0x140]
   486c9:	b9 60 04 00 00       	mov    ecx,0x460
   486ce:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   486d0:	eb 68                	jmp    0x4873a
   486d2:	80 3d ce 81 04 00 02 	cmp    BYTE PTR ds:0x481ce,0x2
   486d9:	7c 41                	jl     0x4871c
   486db:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   486e1:	81 c6 40 01 00 00    	add    esi,0x140
   486e7:	8d be c0 f9 ff ff    	lea    edi,[esi-0x640]
   486ed:	b9 50 00 00 00       	mov    ecx,0x50
   486f2:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   486f4:	8d b7 c0 fe ff ff    	lea    esi,[edi-0x140]
   486fa:	b9 40 01 00 00       	mov    ecx,0x140
   486ff:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   48701:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   48707:	81 c6 80 f7 00 00    	add    esi,0xf780
   4870d:	8d be 40 01 00 00    	lea    edi,[esi+0x140]
   48713:	b9 30 02 00 00       	mov    ecx,0x230
   48718:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   4871a:	eb 1e                	jmp    0x4873a
   4871c:	80 3d ce 81 04 00 01 	cmp    BYTE PTR ds:0x481ce,0x1
   48723:	7e 15                	jle    0x4873a
   48725:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   4872b:	b9 80 07 00 00       	mov    ecx,0x780
   48730:	2b c0                	sub    eax,eax
   48732:	81 c7 c0 f8 00 00    	add    edi,0xf8c0
   48738:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   4873a:	c3                   	ret
   4873b:	8b 0d d8 91 04 00    	mov    ecx,DWORD PTR ds:0x491d8
   48741:	d1 e1                	shl    ecx,1
   48743:	8b c1                	mov    eax,ecx
   48745:	05 00 01 00 00       	add    eax,0x100
   4874a:	25 ff 03 00 00       	and    eax,0x3ff
   4874f:	0f bf 98 f8 91 04 00 	movsx  ebx,WORD PTR [eax+0x491f8]
   48756:	0f af 1d dc 91 04 00 	imul   ebx,DWORD PTR ds:0x491dc
   4875d:	8b c3                	mov    eax,ebx
   4875f:	bb 00 01 00 00       	mov    ebx,0x100
   48764:	99                   	cdq
   48765:	f7 fb                	idiv   ebx
   48767:	a3 e8 91 04 00       	mov    ds:0x491e8,eax
   4876c:	a3 f4 91 04 00       	mov    ds:0x491f4,eax
   48771:	8b c1                	mov    eax,ecx
   48773:	25 ff 03 00 00       	and    eax,0x3ff
   48778:	0f bf 98 f8 91 04 00 	movsx  ebx,WORD PTR [eax+0x491f8]
   4877f:	0f af 1d dc 91 04 00 	imul   ebx,DWORD PTR ds:0x491dc
   48786:	8b c3                	mov    eax,ebx
   48788:	bb 00 01 00 00       	mov    ebx,0x100
   4878d:	99                   	cdq
   4878e:	f7 fb                	idiv   ebx
   48790:	a3 ec 91 04 00       	mov    ds:0x491ec,eax
   48795:	f7 d8                	neg    eax
   48797:	a3 f0 91 04 00       	mov    ds:0x491f0,eax
   4879c:	bf 10 8a 04 00       	mov    edi,0x48a10
   487a1:	32 db                	xor    bl,bl
   487a3:	32 c0                	xor    al,al
   487a5:	8a 3d e8 91 04 00    	mov    bh,BYTE PTR ds:0x491e8
   487ab:	8a 25 ec 91 04 00    	mov    ah,BYTE PTR ds:0x491ec
   487b1:	ff 05 04 88 04 00    	inc    DWORD PTR ds:0x48804
   487b7:	0f ba 25 04 88 04 00 	bt     DWORD PTR ds:0x48804,0x0
   487be:	00
   487bf:	73 00                	jae    0x487c1
   487c1:	8b 2d d0 91 04 00    	mov    ebp,DWORD PTR ds:0x491d0
   487c7:	2b f6                	sub    esi,esi
   487c9:	02 df                	add    bl,bh
   487cb:	73 03                	jae    0x487d0
   487cd:	83 ce 01             	or     esi,0x1
   487d0:	02 c4                	add    al,ah
   487d2:	73 03                	jae    0x487d7
   487d4:	83 ce 02             	or     esi,0x2
   487d7:	03 f6                	add    esi,esi
   487d9:	81 c6 08 88 04 00    	add    esi,0x48808
   487df:	66 a5                	movs   WORD PTR es:[edi],WORD PTR ds:[esi]
   487e1:	b9 02 00 00 00       	mov    ecx,0x2
   487e6:	be 10 88 04 00       	mov    esi,0x48810
   487eb:	0f ba e5 00          	bt     ebp,0x0
   487ef:	73 0a                	jae    0x487fb
   487f1:	b9 04 00 00 00       	mov    ecx,0x4
   487f6:	be 12 88 04 00       	mov    esi,0x48812
   487fb:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   487fd:	4d                   	dec    ebp
   487fe:	75 c7                	jne    0x487c7
   48800:	c6 07 c3             	mov    BYTE PTR [edi],0xc3
   48803:	c3                   	ret
   48804:	00 00                	add    BYTE PTR [eax],al
   48806:	00 00                	add    BYTE PTR [eax],al
   48808:	03 f5                	add    esi,ebp
   4880a:	03 f3                	add    esi,ebx
   4880c:	03 f1                	add    esi,ecx
   4880e:	03 f2                	add    esi,edx
   48810:	8a 06                	mov    al,BYTE PTR [esi]
   48812:	8a 26                	mov    ah,BYTE PTR [esi]
   48814:	66 ab                	stos   WORD PTR es:[edi],ax

# sample
   48816:	8b 35 c4 91 04 00    	mov    esi,DWORD PTR ds:0x491c4
   4881c:	a1 c8 91 04 00       	mov    eax,ds:0x491c8
   48821:	c1 e0 07             	shl    eax,0x7
   48824:	2a c0                	sub    al,al
   48826:	8b 1d e8 91 04 00    	mov    ebx,DWORD PTR ds:0x491e8
   4882c:	69 db a0 00 00 00    	imul   ebx,ebx,0xa0
   48832:	2b c3                	sub    eax,ebx
   48834:	8b 1d f0 91 04 00    	mov    ebx,DWORD PTR ds:0x491f0
   4883a:	6b db 64             	imul   ebx,ebx,0x64
   4883d:	2b c3                	sub    eax,ebx
   4883f:	a3 e0 91 04 00       	mov    ds:0x491e0,eax
   48844:	a1 cc 91 04 00       	mov    eax,ds:0x491cc
   48849:	c1 e0 07             	shl    eax,0x7
   4884c:	2a c0                	sub    al,al
   4884e:	8b 1d ec 91 04 00    	mov    ebx,DWORD PTR ds:0x491ec
   48854:	69 db a0 00 00 00    	imul   ebx,ebx,0xa0
   4885a:	2b c3                	sub    eax,ebx
   4885c:	8b 1d f4 91 04 00    	mov    ebx,DWORD PTR ds:0x491f4
   48862:	6b db 64             	imul   ebx,ebx,0x64
   48865:	2b c3                	sub    eax,ebx
   48867:	a3 e4 91 04 00       	mov    ds:0x491e4,eax
   4886c:	bf 00 00 0a 00       	mov    edi,0xa0000
   48871:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   48877:	81 c7 40 01 00 00    	add    edi,0x140
   4887d:	0f be 2d e9 91 04 00 	movsx  ebp,BYTE PTR ds:0x491e9
   48884:	8b dd                	mov    ebx,ebp
   48886:	43                   	inc    ebx
   48887:	89 2d fc 89 04 00    	mov    DWORD PTR ds:0x489fc,ebp
   4888d:	89 1d 00 8a 04 00    	mov    DWORD PTR ds:0x48a00,ebx
   48893:	0f be 0d ed 91 04 00 	movsx  ecx,BYTE PTR ds:0x491ed
   4889a:	0f af 0d c8 91 04 00 	imul   ecx,DWORD PTR ds:0x491c8
   488a1:	8b d1                	mov    edx,ecx
   488a3:	03 15 c8 91 04 00    	add    edx,DWORD PTR ds:0x491c8
   488a9:	89 0d 04 8a 04 00    	mov    DWORD PTR ds:0x48a04,ecx
   488af:	89 15 08 8a 04 00    	mov    DWORD PTR ds:0x48a08,edx
   488b5:	01 0d fc 89 04 00    	add    DWORD PTR ds:0x489fc,ecx
   488bb:	01 0d 00 8a 04 00    	add    DWORD PTR ds:0x48a00,ecx
   488c1:	89 15 04 8a 04 00    	mov    DWORD PTR ds:0x48a04,edx
   488c7:	01 2d 04 8a 04 00    	add    DWORD PTR ds:0x48a04,ebp
   488cd:	01 1d 08 8a 04 00    	add    DWORD PTR ds:0x48a08,ebx
   488d3:	a1 e0 91 04 00       	mov    eax,ds:0x491e0
   488d8:	8b 15 e4 91 04 00    	mov    edx,DWORD PTR ds:0x491e4
   488de:	8b 0d d4 91 04 00    	mov    ecx,DWORD PTR ds:0x491d4
   488e4:	83 e9 01             	sub    ecx,0x1
   488e7:	50                   	push   eax
   488e8:	53                   	push   ebx
   488e9:	52                   	push   edx
   488ea:	a1 7d 98 04 00       	mov    eax,ds:0x4987d
   488ef:	c1 e0 02             	shl    eax,0x2
   488f2:	03 f0                	add    esi,eax
   488f4:	99                   	cdq
   488f5:	bb 40 01 00 00       	mov    ebx,0x140
   488fa:	f7 fb                	idiv   ebx
   488fc:	2b c8                	sub    ecx,eax
   488fe:	5a                   	pop    edx
   488ff:	5b                   	pop    ebx
   48900:	58                   	pop    eax
   48901:	51                   	push   ecx
   48902:	b9 46 00 00 00       	mov    ecx,0x46
   48907:	e8 a8 00 00 00       	call   0x489b4
   4890c:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   48913:	74 24                	je     0x48939
   48915:	60                   	pusha
   48916:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   4891c:	bf 00 00 0a 00       	mov    edi,0xa0000
   48921:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   48927:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   4892d:	e8 4f 0f 00 00       	call   0x49881
   48932:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   48938:	61                   	popa
   48939:	b9 54 00 00 00       	mov    ecx,0x54
   4893e:	e8 71 00 00 00       	call   0x489b4
   48943:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   4894a:	74 24                	je     0x48970
   4894c:	60                   	pusha
   4894d:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   48953:	bf 00 00 0a 00       	mov    edi,0xa0000
   48958:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   4895e:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   48964:	e8 60 14 00 00       	call   0x49dc9
   48969:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   4896f:	61                   	popa
   48970:	59                   	pop    ecx
   48971:	81 e9 9a 00 00 00    	sub    ecx,0x9a
   48977:	e8 38 00 00 00       	call   0x489b4
   4897c:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   48983:	74 24                	je     0x489a9
   48985:	60                   	pusha
   48986:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   4898c:	bf 00 00 0a 00       	mov    edi,0xa0000
   48991:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   48997:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   4899d:	e8 30 15 00 00       	call   0x49ed2
   489a2:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   489a8:	61                   	popa
   489a9:	33 c0                	xor    eax,eax
   489ab:	8b 0d 7d 98 04 00    	mov    ecx,DWORD PTR ds:0x4987d
   489b1:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   489b3:	c3                   	ret
   489b4:	50                   	push   eax
   489b5:	51                   	push   ecx
   489b6:	52                   	push   edx
   489b7:	56                   	push   esi
   489b8:	c1 f8 08             	sar    eax,0x8
   489bb:	03 f0                	add    esi,eax
   489bd:	c1 fa 08             	sar    edx,0x8
   489c0:	0f af 15 c8 91 04 00 	imul   edx,DWORD PTR ds:0x491c8
   489c7:	03 f2                	add    esi,edx
   489c9:	8b 2d fc 89 04 00    	mov    ebp,DWORD PTR ds:0x489fc
   489cf:	8b 1d 00 8a 04 00    	mov    ebx,DWORD PTR ds:0x48a00
   489d5:	8b 0d 04 8a 04 00    	mov    ecx,DWORD PTR ds:0x48a04
   489db:	8b 15 08 8a 04 00    	mov    edx,DWORD PTR ds:0x48a08
   489e1:	e8 2a 00 00 00       	call   0x48a10
   489e6:	5e                   	pop    esi
   489e7:	5a                   	pop    edx
   489e8:	59                   	pop    ecx
   489e9:	58                   	pop    eax
   489ea:	03 05 f0 91 04 00    	add    eax,DWORD PTR ds:0x491f0
   489f0:	03 15 f4 91 04 00    	add    edx,DWORD PTR ds:0x491f4
   489f6:	49                   	dec    ecx
   489f7:	75 bb                	jne    0x489b4
   489f9:	c3                   	ret
   489fa:	87 db                	xchg   ebx,ebx

# Initializer for width, height, zoom and angle limit. This section uses file offsets.
   55fe8:	ba d8 81 04 00       	mov    edx,0x481d8
   55fed:	e8 c8 7f fb ff       	call   0xdfba
   55ff2:	e8 5d 80 fb ff       	call   0xe054
   55ff7:	8b c8                	mov    ecx,eax
   55ff9:	ba f8 91 04 00       	mov    edx,0x491f8
   55ffe:	e8 92 80 fb ff       	call   0xe095
   56003:	e8 3a 80 fb ff       	call   0xe042
   56008:	c7 05 c8 91 04 00 40 	mov    DWORD PTR ds:0x491c8,0x140
   5600f:	01 00 00
   56012:	c7 05 cc 91 04 00 c8 	mov    DWORD PTR ds:0x491cc,0xc8
   56019:	00 00 00
   5601c:	c7 05 d8 91 04 00 00 	mov    DWORD PTR ds:0x491d8,0x0
   56023:	00 00 00
   56026:	c7 05 dc 91 04 00 fa 	mov    DWORD PTR ds:0x491dc,0xfa
   5602d:	00 00 00
   56030:	0f b6 05 ce 81 04 00 	movzx  eax,BYTE PTR ds:0x481ce
   56037:	6b c0 03             	imul   eax,eax,0x3
   5603a:	a3 63 82 04 00       	mov    ds:0x48263,eax
   5603f:	a1 d0 81 04 00       	mov    eax,ds:0x481d0
   56044:	69 c0 80 02 00 00    	imul   eax,eax,0x280
   5604a:	83 c0 40             	add    eax,0x40
   5604d:	3d 40 0a 00 00       	cmp    eax,0xa40
   56052:	7e 05                	jle    0x56059
   56054:	b8 40 0a 00 00       	mov    eax,0xa40
   56059:	a3 d4 81 04 00       	mov    ds:0x481d4,eax
   5605e:	c3                   	ret
