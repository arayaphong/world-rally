
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00072464 <.data+0x72464>:
   72464:	e8 eb 4e ff ff       	call   0x67354
   72469:	81 3d c0 0f 03 00 00 	cmp    DWORD PTR ds:0x30fc0,0x140000
   72470:	00 14 00
   72473:	7f 05                	jg     0x7247a
   72475:	e8 71 56 ff ff       	call   0x67aeb
   7247a:	83 3d 3c 47 06 00 02 	cmp    DWORD PTR ds:0x6473c,0x2
   72481:	7c 05                	jl     0x72488
   72483:	e8 a1 50 fe ff       	call   0x57529
   72488:	83 3d 80 9f 05 00 01 	cmp    DWORD PTR ds:0x59f80,0x1
   7248f:	74 64                	je     0x724f5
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
   724c8:	e8 53 01 00 00       	call   0x72620
   724cd:	e8 2d eb fe ff       	call   0x60fff
   724d2:	e8 4d 32 00 00       	call   0x75724
   724d7:	e8 58 eb fd ff       	call   0x51034
   724dc:	e8 f3 49 ff ff       	call   0x66ed4
   724e1:	e8 b7 f6 ff ff       	call   0x71b9d
   724e6:	e8 99 58 ff ff       	call   0x67d84
   724eb:	e8 ee 54 ff ff       	call   0x679de
   724f0:	e8 98 74 ff ff       	call   0x6998d
   724f5:	e8 ca b7 fc ff       	call   0x3dcc4
   724fa:	c6 05 5f 4c 06 00 7c 	mov    BYTE PTR ds:0x64c5f,0x7c
   72501:	e8 10 05 00 00       	call   0x72a16
   72506:	e8 39 ee fe ff       	call   0x61344
   7250b:	e8 80 13 fe ff       	call   0x53890
   72510:	c6 05 5f 4c 06 00 7f 	mov    BYTE PTR ds:0x64c5f,0x7f
   72517:	e8 fa 04 00 00       	call   0x72a16
   7251c:	e8 27 00 00 00       	call   0x72548
   72521:	e8 e1 fa fb ff       	call   0x32007
   72526:	e8 c1 e8 fe ff       	call   0x60dec
   7252b:	e8 0b f0 fb ff       	call   0x3153b
   72530:	be 98 f6 04 00       	mov    esi,0x4f698
   72535:	ff 05 3c 47 06 00    	inc    DWORD PTR ds:0x6473c
   7253b:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057529 <.data+0x57529>:
   57529:	83 3d 6a 26 05 00 00 	cmp    DWORD PTR ds:0x5266a,0x0
   57530:	7e 28                	jle    0x5755a
   57532:	66 83 3d 13 bc 05 00 	cmp    WORD PTR ds:0x5bc13,0x0
   57539:	00
   5753a:	7c 13                	jl     0x5754f
   5753c:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   57541:	c7 00 f8 96 04 00    	mov    DWORD PTR [eax],0x496f8
   57547:	83 c0 04             	add    eax,0x4
   5754a:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   5754f:	a1 00 42 01 00       	mov    eax,ds:0x14200
   57554:	29 05 6a 26 05 00    	sub    DWORD PTR ds:0x5266a,eax
   5755a:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x1
   57561:	01
   57562:	75 55                	jne    0x575b9
   57564:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x2
   5756b:	02
   5756c:	74 4b                	je     0x575b9
   5756e:	be 98 f6 04 00       	mov    esi,0x4f698
   57573:	b9 08 00 00 00       	mov    ecx,0x8
   57578:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   5757f:	01
   57580:	73 12                	jae    0x57594
   57582:	83 be e4 00 00 00 01 	cmp    DWORD PTR [esi+0xe4],0x1
   57589:	7f 2e                	jg     0x575b9
   5758b:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   57592:	74 25                	je     0x575b9
   57594:	81 c6 48 01 00 00    	add    esi,0x148
   5759a:	e2 dc                	loop   0x57578
   5759c:	66 83 3d 13 bc 05 00 	cmp    WORD PTR ds:0x5bc13,0x0
   575a3:	00
   575a4:	7c 13                	jl     0x575b9
   575a6:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   575ab:	c7 00 08 97 04 00    	mov    DWORD PTR [eax],0x49708
   575b1:	83 c0 04             	add    eax,0x4
   575b4:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   575b9:	8b 35 d8 84 06 00    	mov    esi,DWORD PTR ds:0x684d8
   575bf:	0f b7 5e fe          	movzx  ebx,WORD PTR [esi-0x2]
   575c3:	a1 00 42 01 00       	mov    eax,ds:0x14200
   575c8:	01 05 d4 84 06 00    	add    DWORD PTR ds:0x684d4,eax
   575ce:	83 3d d4 84 06 00 04 	cmp    DWORD PTR ds:0x684d4,0x4
   575d5:	7c 0c                	jl     0x575e3
   575d7:	83 2d d4 84 06 00 04 	sub    DWORD PTR ds:0x684d4,0x4
   575de:	83 c6 02             	add    esi,0x2
   575e1:	eb 02                	jmp    0x575e5
   575e3:	eb 13                	jmp    0x575f8
   575e5:	81 fe f0 84 06 00    	cmp    esi,0x684f0
   575eb:	7e 05                	jle    0x575f2
   575ed:	be f0 84 06 00       	mov    esi,0x684f0
   575f2:	89 35 d8 84 06 00    	mov    DWORD PTR ds:0x684d8,esi
   575f8:	89 1d 7d 98 04 00    	mov    DWORD PTR ds:0x4987d,ebx
   575fe:	80 3d ce 81 04 00 00 	cmp    BYTE PTR ds:0x481ce,0x0
   57605:	0f 85 5c ea ff ff    	jne    0x56067
   5760b:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   57612:	74 64                	je     0x57678
   57614:	81 05 65 06 00 00 80 	add    DWORD PTR ds:0x665,0x280
   5761b:	02 00 00
   5761e:	e8 5e 00 00 00       	call   0x57681
   57623:	e8 a1 05 00 00       	call   0x57bc9
   57628:	e8 a5 06 00 00       	call   0x57cd2
   5762d:	eb 05                	jmp    0x57634
   5762f:	e8 d9 09 00 00       	call   0x5800d
   57634:	81 2d 65 06 00 00 80 	sub    DWORD PTR ds:0x665,0x280
   5763b:	02 00 00
   5763e:	8b 1d 7d 98 04 00    	mov    ebx,DWORD PTR ds:0x4987d
   57644:	bf 00 00 0a 00       	mov    edi,0xa0000
   57649:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   5764f:	81 c7 40 01 00 00    	add    edi,0x140
   57655:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   5765b:	81 c6 40 01 00 00    	add    esi,0x140
   57661:	03 f3                	add    esi,ebx
   57663:	03 f3                	add    esi,ebx
   57665:	03 f3                	add    esi,ebx
   57667:	03 f3                	add    esi,ebx
   57669:	b9 e0 3d 00 00       	mov    ecx,0x3de0
   5766e:	2b cb                	sub    ecx,ebx
   57670:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   57672:	33 c0                	xor    eax,eax
   57674:	8b cb                	mov    ecx,ebx
   57676:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   57678:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057681 <.data+0x57681>:
   57681:	8b 3d d8 84 06 00    	mov    edi,DWORD PTR ds:0x684d8
   57687:	0f b7 17             	movzx  edx,WORD PTR [edi]
   5768a:	c1 e2 02             	shl    edx,0x2
   5768d:	89 15 b8 a0 04 00    	mov    DWORD PTR ds:0x4a0b8,edx
   57693:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   57699:	81 c7 0c 08 00 00    	add    edi,0x80c
   5769f:	0f b7 05 6c 80 06 00 	movzx  eax,WORD PTR ds:0x6806c
   576a6:	60                   	pusha
   576a7:	c7 05 89 43 01 00 38 	mov    DWORD PTR ds:0x14389,0x1b938
   576ae:	b9 01 00
   576b1:	c7 05 8d 43 01 00 20 	mov    DWORD PTR ds:0x1438d,0x20
   576b8:	00 00 00
   576bb:	c7 05 91 43 01 00 16 	mov    DWORD PTR ds:0x14391,0x16
   576c2:	00 00 00
   576c5:	8b c0                	mov    eax,eax
   576c7:	bb 01 00 00 00       	mov    ebx,0x1
   576cc:	bf 06 00 00 00       	mov    edi,0x6
   576d1:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   576d7:	81 c7 0d 01 00 00    	add    edi,0x10d
   576dd:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   576e3:	e8 bd a9 fc ff       	call   0x220a5
   576e8:	61                   	popa
   576e9:	c7 05 89 43 01 00 38 	mov    DWORD PTR ds:0x14389,0x1b938
   576f0:	b9 01 00
   576f3:	c7 05 8d 43 01 00 20 	mov    DWORD PTR ds:0x1438d,0x20
   576fa:	00 00 00
   576fd:	0f b6 1d c0 a0 04 00 	movzx  ebx,BYTE PTR ds:0x4a0c0
   57704:	c1 e3 03             	shl    ebx,0x3
   57707:	81 c3 38 b9 01 00    	add    ebx,0x1b938
   5770d:	c7 05 91 43 01 00 16 	mov    DWORD PTR ds:0x14391,0x16
   57714:	00 00 00
   57717:	8b 15 91 43 01 00    	mov    edx,DWORD PTR ds:0x14391
   5771d:	c1 e2 03             	shl    edx,0x3
   57720:	8b 33                	mov    esi,DWORD PTR [ebx]
   57722:	03 f2                	add    esi,edx
   57724:	03 35 89 43 01 00    	add    esi,DWORD PTR ds:0x14389
   5772a:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   5772d:	03 da                	add    ebx,edx
   5772f:	81 c3 38 b9 01 00    	add    ebx,0x1b938
   57735:	ba 40 01 00 00       	mov    edx,0x140
   5773a:	2b 15 8d 43 01 00    	sub    edx,DWORD PTR ds:0x1438d
   57740:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   57746:	81 c7 50 04 00 00    	add    edi,0x450
   5774c:	ff d3                	call   ebx

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000577e0 <.data+0x577e0>:
   577e0:	a1 6e 80 06 00       	mov    eax,ds:0x6806e
   577e5:	99                   	cdq
   577e6:	bb 46 00 00 00       	mov    ebx,0x46
   577eb:	f7 fb                	idiv   ebx
   577ed:	69 d2 b6 6d 01 00    	imul   edx,edx,0x16db6
   577f3:	c1 ea 10             	shr    edx,0x10
   577f6:	60                   	pusha
   577f7:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   577fe:	46 01 00
   57801:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57808:	00 00 00
   5780b:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57812:	00 00 00
   57815:	8b c2                	mov    eax,edx
   57817:	bb 02 00 00 00       	mov    ebx,0x2
   5781c:	bf 10 00 00 00       	mov    edi,0x10
   57821:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57827:	83 c7 34             	add    edi,0x34
   5782a:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57830:	e8 70 a8 fc ff       	call   0x220a5
   57835:	61                   	popa
   57836:	bb 3c 00 00 00       	mov    ebx,0x3c
   5783b:	99                   	cdq
   5783c:	f7 fb                	idiv   ebx
   5783e:	60                   	pusha
   5783f:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57846:	46 01 00
   57849:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57850:	00 00 00
   57853:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   5785a:	00 00 00
   5785d:	8b c2                	mov    eax,edx
   5785f:	bb 02 00 00 00       	mov    ebx,0x2
   57864:	bf 10 00 00 00       	mov    edi,0x10
   57869:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5786f:	83 c7 1c             	add    edi,0x1c
   57872:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57878:	e8 28 a8 fc ff       	call   0x220a5
   5787d:	61                   	popa
   5787e:	60                   	pusha
   5787f:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57886:	46 01 00
   57889:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57890:	00 00 00
   57893:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   5789a:	00 00 00
   5789d:	8b c0                	mov    eax,eax
   5789f:	bb 02 00 00 00       	mov    ebx,0x2
   578a4:	bf 10 00 00 00       	mov    edi,0x10
   578a9:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   578af:	83 c7 04             	add    edi,0x4
   578b2:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   578b8:	e8 e8 a7 fc ff       	call   0x220a5
   578bd:	61                   	popa
   578be:	50                   	push   eax
   578bf:	57                   	push   edi
   578c0:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   578c7:	46 01 00
   578ca:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   578d1:	00 00 00
   578d4:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   578db:	00 00 00
   578de:	bf 19 00 00 00       	mov    edi,0x19
   578e3:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   578e9:	83 c7 04             	add    edi,0x4
   578ec:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   578f2:	b8 fe 9a 04 00       	mov    eax,0x49afe
   578f7:	e8 31 a8 fc ff       	call   0x2212d
   578fc:	eb 09                	jmp    0x57907
   578fe:	6c                   	ins    BYTE PTR es:[edi],dx
   578ff:	61                   	popa
   57900:	70 20                	jo     0x57922
   57902:	74 69                	je     0x5796d
   57904:	6d                   	ins    DWORD PTR es:[edi],dx
   57905:	65 ff 5f 58          	call   FWORD PTR gs:[edi+0x58]
   57909:	50                   	push   eax
   5790a:	57                   	push   edi
   5790b:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57912:	46 01 00
   57915:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   5791c:	00 00 00
   5791f:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57926:	00 00 00
   57929:	bf 22 00 00 00       	mov    edi,0x22
   5792e:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57934:	83 c7 04             	add    edi,0x4
   57937:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   5793d:	b8 49 9b 04 00       	mov    eax,0x49b49
   57942:	e8 e6 a7 fc ff       	call   0x2212d
   57947:	eb 07                	jmp    0x57950
   57949:	20 20                	and    BYTE PTR [eax],ah
   5794b:	5b                   	pop    ebx
   5794c:	20 20                	and    BYTE PTR [eax],ah
   5794e:	5d                   	pop    ebp
   5794f:	ff 5f 58             	call   FWORD PTR [edi+0x58]
   57952:	a1 72 80 06 00       	mov    eax,ds:0x68072
   57957:	99                   	cdq
   57958:	bb 46 00 00 00       	mov    ebx,0x46
   5795d:	f7 fb                	idiv   ebx
   5795f:	69 d2 b6 6d 01 00    	imul   edx,edx,0x16db6
   57965:	c1 ea 10             	shr    edx,0x10
   57968:	60                   	pusha
   57969:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57970:	46 01 00
   57973:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   5797a:	00 00 00
   5797d:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57984:	00 00 00
   57987:	8b c2                	mov    eax,edx
   57989:	bb 02 00 00 00       	mov    ebx,0x2
   5798e:	bf 22 00 00 00       	mov    edi,0x22
   57993:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57999:	83 c7 34             	add    edi,0x34
   5799c:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   579a2:	e8 fe a6 fc ff       	call   0x220a5
   579a7:	61                   	popa
   579a8:	bb 3c 00 00 00       	mov    ebx,0x3c
   579ad:	99                   	cdq
   579ae:	f7 fb                	idiv   ebx
   579b0:	60                   	pusha
   579b1:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   579b8:	46 01 00
   579bb:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   579c2:	00 00 00
   579c5:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   579cc:	00 00 00
   579cf:	8b c2                	mov    eax,edx
   579d1:	bb 02 00 00 00       	mov    ebx,0x2
   579d6:	bf 22 00 00 00       	mov    edi,0x22
   579db:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   579e1:	83 c7 1c             	add    edi,0x1c
   579e4:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   579ea:	e8 b6 a6 fc ff       	call   0x220a5
   579ef:	61                   	popa
   579f0:	60                   	pusha
   579f1:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   579f8:	46 01 00
   579fb:	c7 05 8d     	mov    DWORD PTR ds:0x1438d,0x8
   57a02:

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057bc9 <.data+0x57bc9>:
   57bc9:	50                   	push   eax
   57bca:	57                   	push   edi
   57bcb:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57bd2:	46 01 00
   57bd5:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57bdc:	00 00 00
   57bdf:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57be6:	00 00 00
   57be9:	bf 4a 00 00 00       	mov    edi,0x4a
   57bee:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57bf4:	83 c7 18             	add    edi,0x18
   57bf7:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57bfd:	b8 09 9e 04 00       	mov    eax,0x49e09
   57c02:	e8 26 a5 fc ff       	call   0x2212d
   57c07:	eb 04                	jmp    0x57c0d
   57c09:	6c                   	ins    BYTE PTR es:[edi],dx
   57c0a:	61                   	popa
   57c0b:	70 ff                	jo     0x57c0c
   57c0d:	5f                   	pop    edi
   57c0e:	58                   	pop    eax
   57c0f:	0f b7 05 60 80 06 00 	movzx  eax,WORD PTR ds:0x68060
   57c16:	66 3b 05 4e 95 05 00 	cmp    ax,WORD PTR ds:0x5954e
   57c1d:	7e 06                	jle    0x57c25
   57c1f:	66 a1 4e 95 05 00    	mov    ax,ds:0x5954e
   57c25:	60                   	pusha
   57c26:	c7 05 89 43 01 00 18 	mov    DWORD PTR ds:0x14389,0x16c18
   57c2d:	6c 01 00
   57c30:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57c37:	00 00 00
   57c3a:	c7 05 91 43 01 00 0b 	mov    DWORD PTR ds:0x14391,0xb
   57c41:	00 00 00
   57c44:	8b c0                	mov    eax,eax
   57c46:	bb 01 00 00 00       	mov    ebx,0x1
   57c4b:	bf 53 00 00 00       	mov    edi,0x53
   57c50:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57c56:	83 c7 18             	add    edi,0x18
   57c59:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57c5f:	e8 41 a4 fc ff       	call   0x220a5
   57c64:	61                   	popa
   57c65:	b8 bc a0 04 00       	mov    eax,0x4a0bc
   57c6a:	bf e0 67 00 00       	mov    edi,0x67e0
   57c6f:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57c75:	e8 b3 a4 fc ff       	call   0x2212d
   57c7a:	0f b7 05 4e 95 05 00 	movzx  eax,WORD PTR ds:0x5954e
   57c81:	60                   	pusha
   57c82:	c7 05 89 43 01 00 18 	mov    DWORD PTR ds:0x14389,0x16c18
   57c89:	6c 01 00
   57c8c:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57c93:	00 00 00
   57c96:	c7 05 91 43 01 00 0b 	mov    DWORD PTR ds:0x14391,0xb
   57c9d:	00 00 00
   57ca0:	8b c0                	mov    eax,eax
   57ca2:	bb 01 00 00 00       	mov    ebx,0x1
   57ca7:	bf 53 00 00 00       	mov    edi,0x53
   57cac:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57cb2:	83 c7 28             	add    edi,0x28
   57cb5:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57cbb:	e8 e5 a3 fc ff       	call   0x220a5
   57cc0:	61                   	popa
   57cc1:	8b 15 b8 a0 04 00    	mov    edx,DWORD PTR ds:0x4a0b8
   57cc7:	e8 41 03 00 00       	call   0x5800d
   57ccc:	e8 f1 01 00 00       	call   0x57ec2
   57cd1:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057cd2 <.data+0x57cd2>:
   57cd2:	60                   	pusha
   57cd3:	c7 05 89 43 01 00 74 	mov    DWORD PTR ds:0x14389,0x1aa74
   57cda:	aa 01 00
   57cdd:	c7 05 8d 43 01 00 10 	mov    DWORD PTR ds:0x1438d,0x10
   57ce4:	00 00 00
   57ce7:	c7 05 91 43 01 00 0b 	mov    DWORD PTR ds:0x14391,0xb
   57cee:	00 00 00
   57cf1:	a1 68 80 06 00       	mov    eax,ds:0x68068
   57cf6:	bb 03 00 00 00       	mov    ebx,0x3
   57cfb:	bf b0 00 00 00       	mov    edi,0xb0
   57d00:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57d06:	81 c7 f8 00 00 00    	add    edi,0xf8
   57d0c:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57d12:	e8 8e a3 fc ff       	call   0x220a5
   57d17:	61                   	popa
   57d18:	b8 be a0 04 00       	mov    eax,0x4a0be
   57d1d:	bf 2a dd 00 00       	mov    edi,0xdd2a
   57d22:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57d28:	e8 00 a4 fc ff       	call   0x2212d
   57d2d:	50                   	push   eax
   57d2e:	57                   	push   edi
   57d2f:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57d36:	46 01 00
   57d39:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57d40:	00 00 00
   57d43:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57d4a:	00 00 00
   57d4d:	bf b5 00 00 00       	mov    edi,0xb5
   57d52:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57d58:	83 c7 08             	add    edi,0x8
   57d5b:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57d61:	b8 6d 9f 04 00       	mov    eax,0x49f6d
   57d66:	e8 c2 a3 fc ff       	call   0x2212d
   57d6b:	eb 06                	jmp    0x57d73
   57d6d:	ef                   	out    dx,eax
   57d6e:	60                   	pusha
   57d6f:	7c 24                	jl     0x57d95
   57d71:	3b ff                	cmp    edi,edi
   57d73:	5f                   	pop    edi
   57d74:	58                   	pop    eax
   57d75:	a1 9c 49 02 00       	mov    eax,ds:0x2499c
   57d7a:	f7 d0                	not    eax
   57d7c:	60                   	pusha
   57d7d:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57d84:	46 01 00
   57d87:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57d8e:	00 00 00
   57d91:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57d98:	00 00 00
   57d9b:	8b c0                	mov    eax,eax
   57d9d:	bb 01 00 00 00       	mov    ebx,0x1
   57da2:	bf b4 00 00 00       	mov    edi,0xb4
   57da7:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57dad:	83 c7 2c             	add    edi,0x2c
   57db0:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57db6:	e8 ea a2 fc ff       	call   0x220a5
   57dbb:	61                   	popa
   57dbc:	be 98 f6 04 00       	mov    esi,0x4f698
   57dc1:	b9 08 00 00 00       	mov    ecx,0x8
   57dc6:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   57dcd:	01
   57dce:	73 0d                	jae    0x57ddd
   57dd0:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   57dd7:	0f 85 d8 00 00 00    	jne    0x57eb5
   57ddd:	81 c6 48 01 00 00    	add    esi,0x148
   57de3:	e2 e1                	loop   0x57dc6

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057ec2 <.data+0x57ec2>:
   57ec2:	be 8d a1 04 00       	mov    esi,0x4a18d
   57ec7:	8b 0d 89 a1 04 00    	mov    ecx,DWORD PTR ds:0x4a189
   57ecd:	2b ce                	sub    ecx,esi
   57ecf:	c1 e9 02             	shr    ecx,0x2
   57ed2:	83 f9 00             	cmp    ecx,0x0
   57ed5:	0f 84 a3 00 00 00    	je     0x57f7e
   57edb:	56                   	push   esi
   57edc:	8b 36                	mov    esi,DWORD PTR [esi]
   57ede:	66 ad                	lods   ax,WORD PTR ds:[esi]
   57ee0:	0f b7 c0             	movzx  eax,ax
   57ee3:	83 f8 00             	cmp    eax,0x0
   57ee6:	75 20                	jne    0x57f08
   57ee8:	c7 05 89 43 01 00 bc 	mov    DWORD PTR ds:0x14389,0x174bc
   57eef:	74 01 00
   57ef2:	c7 05 8d 43 01 00 10 	mov    DWORD PTR ds:0x1438d,0x10
   57ef9:	00 00 00
   57efc:	c7 05 91 43 01 00 2b 	mov    DWORD PTR ds:0x14391,0x2b
   57f03:	00 00 00
   57f06:	eb 4a                	jmp    0x57f52
   57f08:	83 f8 01             	cmp    eax,0x1
   57f0b:	75 20                	jne    0x57f2d
   57f0d:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57f14:	46 01 00
   57f17:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57f1e:	00 00 00
   57f21:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57f28:	00 00 00
   57f2b:	eb 25                	jmp    0x57f52
   57f2d:	83 f8 02             	cmp    eax,0x2
   57f30:	75 20                	jne    0x57f52
   57f32:	c7 05 89 43 01 00 38 	mov    DWORD PTR ds:0x14389,0x1b938
   57f39:	b9 01 00
   57f3c:	c7 05 8d 43 01 00 20 	mov    DWORD PTR ds:0x1438d,0x20
   57f43:	00 00 00
   57f46:	c7 05 91 43 01 00 16 	mov    DWORD PTR ds:0x14391,0x16
   57f4d:	00 00 00
   57f50:	eb 00                	jmp    0x57f52
   57f52:	66 ad                	lods   ax,WORD PTR ds:[esi]
   57f54:	0f b7 f8             	movzx  edi,ax
   57f57:	66 ad                	lods   ax,WORD PTR ds:[esi]
   57f59:	0f b7 c0             	movzx  eax,ax
   57f5c:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   57f62:	03 f8                	add    edi,eax
   57f64:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57f6a:	8b c6                	mov    eax,esi
   57f6c:	e8 bc a1 fc ff       	call   0x2212d
   57f71:	5e                   	pop    esi
   57f72:	83 c6 04             	add    esi,0x4
   57f75:	e2 02                	loop   0x57f79
   57f77:	eb 05                	jmp    0x57f7e
   57f79:	e9 5d ff ff ff       	jmp    0x57edb
   57f7e:	c7 05 89 a1 04 00 8d 	mov    DWORD PTR ds:0x4a189,0x4a18d
   57f85:	a1 04 00
   57f88:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005800d <.data+0x5800d>:
   5800d:	8b 3d d8 84 06 00    	mov    edi,DWORD PTR ds:0x684d8
   58013:	0f b7 17             	movzx  edx,WORD PTR [edi]
   58016:	c1 e2 02             	shl    edx,0x2
   58019:	89 15 b8 a0 04 00    	mov    DWORD PTR ds:0x4a0b8,edx
   5801f:	ba e0 00 00 00       	mov    edx,0xe0
   58024:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   5802a:	81 c7 e0 4b 00 00    	add    edi,0x4be0
   58030:	bb 1e a3 04 00       	mov    ebx,0x4a31e
   58035:	8b 33                	mov    esi,DWORD PTR [ebx]
   58037:	81 c6 26 a3 04 00    	add    esi,0x4a326
   5803d:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   58040:	81 c3 26 a3 04 00    	add    ebx,0x4a326
   58046:	ff d3                	call   ebx
   58048:	b9 08 00 00 00       	mov    ecx,0x8
   5804d:	bb 0e a3 04 00       	mov    ebx,0x4a30e
   58052:	be 98 f6 04 00       	mov    esi,0x4f698
   58057:	51                   	push   ecx
   58058:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
   5805b:	99                   	cdq
   5805c:	bf 40 00 00 00       	mov    edi,0x40
   58061:	f7 ff                	idiv   edi
   58063:	8b c8                	mov    ecx,eax
   58065:	03 c9                	add    ecx,ecx
   58067:	81 c1 1e b5 04 00    	add    ecx,0x4b51e
   5806d:	0f b6 41 01          	movzx  eax,BYTE PTR [ecx+0x1]
   58071:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   58077:	0f b6 39             	movzx  edi,BYTE PTR [ecx]
   5807a:	03 f8                	add    edi,eax
   5807c:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   58082:	81 c7 e0 4b 00 00    	add    edi,0x4be0
   58088:	8b 86 cc 00 00 00    	mov    eax,DWORD PTR [esi+0xcc]
   5808e:	0f ba e0 00          	bt     eax,0x0
   58092:	73 04                	jae    0x58098
   58094:	8b ef                	mov    ebp,edi
   58096:	eb 2d                	jmp    0x580c5
   58098:	81 ef 82 02 00 00    	sub    edi,0x282
   5809e:	60                   	pusha
   5809f:	8b c3                	mov    eax,ebx
   580a1:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   580a8:	46 01 00
   580ab:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   580b2:	00 00 00
   580b5:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   580bc:	00 00 00
   580bf:	e8 69 a0 fc ff       	call   0x2212d
   580c4:	61                   	popa
   580c5:	83 c3 02             	add    ebx,0x2
   580c8:	81 c6 48 01 00 00    	add    esi,0x148
   580ce:	59                   	pop    ecx
   580cf:	e2 86                	loop   0x58057
   580d1:	8b fd                	mov    edi,ebp
   580d3:	81 ef 82 02 00 00    	sub    edi,0x282
   580d9:	60                   	pusha
   580da:	b8 0c a3 04 00       	mov    eax,0x4a30c
   580df:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   580e6:	46 01 00
   580e9:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   580f0:	00 00 00
   580f3:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   580fa:	00 00 00
   580fd:	e8 2b a0 fc ff       	call   0x2212d
   58102:	61                   	popa
   58103:	8b 15 b8 a0 04 00    	mov    edx,DWORD PTR ds:0x4a0b8
   58109:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003dcc4 <.data+0x3dcc4>:
   3dcc4:	bb 00 0a 00 00       	mov    ebx,0xa00
   3dcc9:	0f af 1d 34 35 05 00 	imul   ebx,DWORD PTR ds:0x53534
   3dcd0:	c1 fb 0a             	sar    ebx,0xa
   3dcd3:	a1 f8 0f 03 00       	mov    eax,ds:0x30ff8
   3dcd8:	c1 e0 06             	shl    eax,0x6
   3dcdb:	03 c3                	add    eax,ebx
   3dcdd:	99                   	cdq
   3dcde:	bb 40 09 00 00       	mov    ebx,0x940
   3dce3:	f7 fb                	idiv   ebx
   3dce5:	03 05 18 06 03 00    	add    eax,DWORD PTR ds:0x30618
   3dceb:	a3 5c 06 03 00       	mov    ds:0x3065c,eax
   3dcf0:	bb 00 0a 00 00       	mov    ebx,0xa00
   3dcf5:	0f af 1d 34 35 05 00 	imul   ebx,DWORD PTR ds:0x53534
   3dcfc:	c1 fb 0a             	sar    ebx,0xa
   3dcff:	a1 f8 0f 03 00       	mov    eax,ds:0x30ff8
   3dd04:	c1 e0 06             	shl    eax,0x6
   3dd07:	03 c3                	add    eax,ebx
   3dd09:	99                   	cdq
   3dd0a:	bb 00 08 00 00       	mov    ebx,0x800
   3dd0f:	f7 fb                	idiv   ebx
   3dd11:	03 05 18 06 03 00    	add    eax,DWORD PTR ds:0x30618
   3dd17:	a3 74 06 03 00       	mov    ds:0x30674,eax
   3dd1c:	a1 24 06 03 00       	mov    eax,ds:0x30624
   3dd21:	8b 1d 34 06 03 00    	mov    ebx,DWORD PTR ds:0x30634
   3dd27:	29 1d 58 06 03 00    	sub    DWORD PTR ds:0x30658,ebx
   3dd2d:	19 05 54 06 03 00    	sbb    DWORD PTR ds:0x30654,eax
   3dd33:	a1 28 06 03 00       	mov    eax,ds:0x30628
   3dd38:	8b 1d 38 06 03 00    	mov    ebx,DWORD PTR ds:0x30638
   3dd3e:	29 1d 70 06 03 00    	sub    DWORD PTR ds:0x30670,ebx
   3dd44:	19 05 6c 06 03 00    	sbb    DWORD PTR ds:0x3066c,eax
   3dd4a:	c7 05 24 06 03 00 00 	mov    DWORD PTR ds:0x30624,0x0
   3dd51:	00 00 00
   3dd54:	c7 05 34 06 03 00 00 	mov    DWORD PTR ds:0x30634,0x0
   3dd5b:	00 00 00
   3dd5e:	c7 05 28 06 03 00 00 	mov    DWORD PTR ds:0x30628,0x0
   3dd65:	00 00 00
   3dd68:	c7 05 38 06 03 00 00 	mov    DWORD PTR ds:0x30638,0x0
   3dd6f:	00 00 00
   3dd72:	8b 35 1c 06 03 00    	mov    esi,DWORD PTR ds:0x3061c
   3dd78:	89 35 48 06 03 00    	mov    DWORD PTR ds:0x30648,esi
   3dd7e:	8b 35 20 06 03 00    	mov    esi,DWORD PTR ds:0x30620
   3dd84:	89 35 60 06 03 00    	mov    DWORD PTR ds:0x30660,esi
   3dd8a:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   3dd90:	89 3d 44 06 03 00    	mov    DWORD PTR ds:0x30644,edi
   3dd96:	b9 c8 00 00 00       	mov    ecx,0xc8
   3dd9b:	89 0d 50 06 03 00    	mov    DWORD PTR ds:0x30650,ecx
   3dda1:	ba 40 01 00 00       	mov    edx,0x140
   3dda6:	89 15 4c 06 03 00    	mov    DWORD PTR ds:0x3064c,edx
   3ddac:	e8 cb 00 00 00       	call   0x3de7c
   3ddb1:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003de7c <.data+0x3de7c>:
   3de7c:	8b 35 48 06 03 00    	mov    esi,DWORD PTR ds:0x30648
   3de82:	8b 1d 60 06 03 00    	mov    ebx,DWORD PTR ds:0x30660
   3de88:	8b 3d 44 06 03 00    	mov    edi,DWORD PTR ds:0x30644
   3de8e:	8b 0d 50 06 03 00    	mov    ecx,DWORD PTR ds:0x30650
   3de94:	a1 74 06 03 00       	mov    eax,ds:0x30674
   3de99:	8b 15 68 06 03 00    	mov    edx,DWORD PTR ds:0x30668
   3de9f:	83 f8 00             	cmp    eax,0x0
   3dea2:	7d 1b                	jge    0x3debf
   3dea4:	f7 da                	neg    edx
   3dea6:	3b c2                	cmp    eax,edx
   3dea8:	7f 03                	jg     0x3dead
   3deaa:	42                   	inc    edx
   3deab:	8b c2                	mov    eax,edx
   3dead:	a3 7c 06 03 00       	mov    ds:0x3067c,eax
   3deb2:	f7 d8                	neg    eax

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00060fff <.data+0x60fff>:
   60fff:	c7 05 18 43 05 00 38 	mov    DWORD PTR ds:0x54318,0x54338
   61006:	43 05 00
   61009:	bf 38 4f 05 00       	mov    edi,0x54f38
   6100e:	b9 c7 00 00 00       	mov    ecx,0xc7
   61013:	b8 ff ff ff ff       	mov    eax,0xffffffff
   61018:	66 ab                	stos   WORD PTR es:[edi],ax
   6101a:	83 c7 0c             	add    edi,0xc
   6101d:	e2 f9                	loop   0x61018
   6101f:	c7 05 a4 10 03 00 28 	mov    DWORD PTR ds:0x310a4,0x31228
   61026:	12 03 00
   61029:	66 c7 05 de 0f 03 00 	mov    WORD PTR ds:0x30fde,0x0
   61030:	00 00
   61032:	8b 35 f2 84 06 00    	mov    esi,DWORD PTR ds:0x684f2
   61038:	bf 38 4f 05 00       	mov    edi,0x54f38
   6103d:	bd 40 00 00 00       	mov    ebp,0x40
   61042:	89 2d d2 0f 03 00    	mov    DWORD PTR ds:0x30fd2,ebp
   61048:	b8 40 00 00 00       	mov    eax,0x40
   6104d:	2b 05 ce 0f 03 00    	sub    eax,DWORD PTR ds:0x30fce
   61053:	a3 d6 0f 03 00       	mov    ds:0x30fd6,eax
   61058:	e8 77 00 00 00       	call   0x610d4
   6105d:	83 c6 0e             	add    esi,0xe
   61060:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   61066:	75 05                	jne    0x6106d
   61068:	be fe 84 06 00       	mov    esi,0x684fe
   6106d:	a1 d6 0f 03 00       	mov    eax,ds:0x30fd6
   61072:	03 c0                	add    eax,eax
   61074:	01 05 a4 10 03 00    	add    DWORD PTR ds:0x310a4,eax
   6107a:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   61080:	89 2d d2 0f 03 00    	mov    DWORD PTR ds:0x30fd2,ebp
   61086:	c7 05 d6 0f 03 00 40 	mov    DWORD PTR ds:0x30fd6,0x40
   6108d:	00 00 00
   61090:	e8 3f 00 00 00       	call   0x610d4
   61095:	83 c6 0e             	add    esi,0xe
   61098:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   6109e:	75 05                	jne    0x610a5
   610a0:	be fe 84 06 00       	mov    esi,0x684fe
   610a5:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   610ab:	89 2d d2 0f 03 00    	mov    DWORD PTR ds:0x30fd2,ebp
   610b1:	a1 d6 0f 03 00       	mov    eax,ds:0x30fd6
   610b6:	03 c0                	add    eax,eax
   610b8:	01 05 a4 10 03 00    	add    DWORD PTR ds:0x310a4,eax
   610be:	a1 d4 81         	mov    eax,ds:0x481d4

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00061344 <.data+0x61344>:
   61344:	bb 38 4f 05 00       	mov    ebx,0x54f38
   61349:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   6134f:	b9 c7 00 00 00       	mov    ecx,0xc7
   61354:	51                   	push   ecx
   61355:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
   61359:	0f 84 22 01 00 00    	je     0x61481
   6135f:	0f b7 6b 08          	movzx  ebp,WORD PTR [ebx+0x8]
   61363:	b8 00 00 80 02       	mov    eax,0x2800000
   61368:	99                   	cdq
   61369:	f7 fd                	idiv   ebp
   6136b:	a3 0c 43 05 00       	mov    ds:0x5430c,eax
   61370:	c1 e0 10             	shl    eax,0x10
   61373:	66 8b 43 0c          	mov    ax,WORD PTR [ebx+0xc]
   61377:	a3 10 43 05 00       	mov    ds:0x54310,eax
   6137c:	0f bf 6b 0a          	movsx  ebp,WORD PTR [ebx+0xa]
   61380:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   61384:	83 fd 00             	cmp    ebp,0x0
   61387:	7e 04                	jle    0x6138d
   61389:	2b e8                	sub    ebp,eax
   6138b:	eb f7                	jmp    0x61384
   6138d:	66 3b 6b 0a          	cmp    bp,WORD PTR [ebx+0xa]
   61391:	74 5a                	je     0x613ed
   61393:	0f b7 33             	movzx  esi,WORD PTR [ebx]
   61396:	69 f6 00 50 00 00    	imul   esi,esi,0x5000
   6139c:	03 35 46 45 06 00    	add    esi,DWORD PTR ds:0x64546
   613a2:	8a 0e                	mov    cl,BYTE PTR [esi]
   613a4:	8a e9                	mov    ch,cl
   613a6:	c1 c1 08             	rol    ecx,0x8
   613a9:	8a cd                	mov    cl,ch
   613ab:	c1 c1 08             	rol    ecx,0x8
   613ae:	8a cd                	mov    cl,ch
   613b0:	89 0d 14 43 05 00    	mov    DWORD PTR ds:0x54314,ecx
   613b6:	0f b7 4b 06          	movzx  ecx,WORD PTR [ebx+0x6]
   613ba:	69 c9 80 02 00 00    	imul   ecx,ecx,0x280
   613c0:	03 f1                	add    esi,ecx
   613c2:	66 83 3b 17          	cmp    WORD PTR [ebx],0x17
   613c6:	7e 0e                	jle    0x613d6
   613c8:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   613cc:	03 e8                	add    ebp,eax
   613ce:	66 3b 6b 0a          	cmp    bp,WORD PTR [ebx+0xa]
   613d2:	7c f8                	jl     0x613cc
   613d4:	eb 17                	jmp    0x613ed
   613d6:	51                   	push   ecx
   613d7:	56                   	push   esi
   613d8:	55                   	push   ebp
   613d9:	e8 ba 00 00 00       	call   0x61498
   613de:	5d                   	pop    ebp
   613df:	5e                   	pop    esi
   613e0:	59                   	pop    ecx
   613e1:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   613e5:	03 e8                	add    ebp,eax
   613e7:	66 3b 6b 0a          	cmp    bp,WORD PTR [ebx+0xa]
   613eb:	7c e9                	jl     0x613d6
   613ed:	0f b7 73 02          	movzx  esi,WORD PTR [ebx+0x2]
   613f1:	69 f6 00 50 00 00    	imul   esi,esi,0x5000
   613f7:	03 35 46 45 06 00    	add    esi,DWORD PTR ds:0x64546
   613fd:	8a 0e                	mov    cl,BYTE PTR [esi]
   613ff:	8a e9                	mov    ch,cl
   61401:	c1 c1 08             	rol    ecx,0x8
   61404:	8a cd                	mov    cl,ch
   61406:	c1 c1 08             	rol    ecx,0x8
   61409:	8a cd                	mov    cl,ch
   6140b:	89 0d 14 43 05 00    	mov    DWORD PTR ds:0x54314,ecx
   61411:	0f b7 4b 06          	movzx  ecx,WORD PTR [ebx+0x6]
   61415:	69 c9 80 02 00 00    	imul   ecx,ecx,0x280
   6141b:	03 f1                	add    esi,ecx
   6141d:	66 83 7b 02 17       	cmp    WORD PTR [ebx+0x2],0x17
   61422:	7e 02                	jle    0x61426
   61424:	eb 07                	jmp    0x6142d
   61426:	55                   	push   ebp
   61427:	e8 6c 00 00 00       	call   0x61498
   6142c:	5d                   	pop    ebp
   6142d:	0f b7 73 04          	movzx  esi,WORD PTR [ebx+0x4]
   61431:	69 f6 00 50 00 00    	imul   esi,esi,0x5000
   61437:	03 35 46 45 06 00    	add    esi,DWORD PTR ds:0x64546
   6143d:	8a 0e                	mov    cl,BYTE PTR [esi]
   6143f:	8a e9                	mov    ch,cl
   61441:	c1 c1 08             	rol    ecx,0x8
   61444:	8a cd                	mov    cl,ch
   61446:	c1 c1 08             	rol    ecx,0x8
   61449:	8a cd                	mov    cl,ch
   6144b:	89 0d 14 43 05 00    	mov    DWORD PTR ds:0x54314,ecx
   61451:	0f b7 4b 06          	movzx  ecx,WORD PTR [ebx+0x6]
   61455:	69 c9 80 02 00 00    	imul   ecx,ecx,0x280
   6145b:	03 f1                	add    esi,ecx
   6145d:	66 83 7b 04 17       	cmp    WORD PTR [ebx+0x4],0x17
   61462:	7e 02                	jle    0x61466
   61464:	eb 1b                	jmp    0x61481
   61466:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   6146a:	03 e8                	add    ebp,eax
   6146c:	81 fd 40 01 00 00    	cmp    ebp,0x140
   61472:	7d 0d                	jge    0x61481
   61474:	51                   	push   ecx
   61475:	56                   	push   esi
   61476:	55                   	push   ebp
   61477:	e8 1c 00 00 00       	call   0x61498
   6147c:	5d                   	pop    ebp
   6147d:	5e                   	pop    esi
   6147e:	59                   	pop    ecx
   6147f:	eb e5                	jmp    0x61466
   61481:	83 c3 0e             	add    ebx,0xe
   61484:	81 c7 40 01 00 00    	add    edi,0x140
   6148a:	59                   	pop    ecx
   6148b:	e2 02                	loop   0x6148f
   6148d:	eb 05                	jmp    0x61494
   6148f:	e9 c0 fe ff ff       	jmp    0x61354

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00061498 <.data+0x61498>:
   61498:	53                   	push   ebx
   61499:	57                   	push   edi
   6149a:	8b c5                	mov    eax,ebp
   6149c:	3d 40 01 00 00       	cmp    eax,0x140
   614a1:	0f 8d 5f 0c 00 00    	jge    0x62106
   614a7:	0f b7 53 08          	movzx  edx,WORD PTR [ebx+0x8]
   614ab:	03 c2                	add    eax,edx
   614ad:	83 f8 00             	cmp    eax,0x0
   614b0:	0f 8e 50 0c 00 00    	jle    0x62106
   614b6:	2b d2                	sub    edx,edx
   614b8:	2b c9                	sub    ecx,ecx
   614ba:	3d 40 01 00 00       	cmp    eax,0x140
   614bf:	7c 0a                	jl     0x614cb
   614c1:	66 ba 40 01          	mov    dx,0x140
   614c5:	66 2b d5             	sub    dx,bp
   614c8:	83 c1 02             	add    ecx,0x2
   614cb:	c1 ca 10             	ror    edx,0x10
   614ce:	8b                 	mov    eax,ebp

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00072a16 <.data+0x72a16>:
   72a16:	a1 18 43 05 00       	mov    eax,ds:0x54318
   72a1b:	83 e8 04             	sub    eax,0x4
   72a1e:	80 3d 5f 4c 06 00 7f 	cmp    BYTE PTR ds:0x64c5f,0x7f
   72a25:	74 05                	je     0x72a2c
   72a27:	b8 34 43 05 00       	mov    eax,0x54334
   72a2c:	a3 1c 43 05 00       	mov    ds:0x5431c,eax
   72a31:	a3 20 43 05 00       	mov    ds:0x54320,eax
   72a36:	a3 24 43 05 00       	mov    ds:0x54324,eax
   72a3b:	a3 28 43 05 00       	mov    ds:0x54328,eax
   72a40:	8b 35 98 4c 06 00    	mov    esi,DWORD PTR ds:0x64c98
   72a46:	83 ee 08             	sub    esi,0x8
   72a49:	81 fe a4 4c 06 00    	cmp    esi,0x64ca4
   72a4f:	7c 46                	jl     0x72a97
   72a51:	56                   	push   esi
   72a52:	0f bf 46 04          	movsx  eax,WORD PTR [esi+0x4]
   72a56:	2b 05 f8 0f 03 00    	sub    eax,DWORD PTR ds:0x30ff8
   72a5c:	83 f8 00             	cmp    eax,0x0
   72a5f:	7f 30                	jg     0x72a91
   72a61:	66 83 3e 20          	cmp    WORD PTR [esi],0x20
   72a65:	7d 07                	jge    0x72a6e
   72a67:	e8 70 f8 fc ff       	call   0x422dc
   72a6c:	eb 23                	jmp    0x72a91
   72a6e:	66 81 3e 00 10       	cmp    WORD PTR [esi],0x1000
   72a73:	7c 07                	jl     0x72a7c
   72a75:	e8 7f 3f fc ff       	call   0x369f9
   72a7a:	eb 15                	jmp    0x72a91
   72a7c:	66 81 3e c0 00       	cmp    WORD PTR [esi],0xc0
   72a81:	7d 07                	jge    0x72a8a
   72a83:	e8 58 e9 fd ff       	call   0x513e0
   72a88:	eb 07                	jmp    0x72a91
   72a8a:	e8 91 21 fe ff       	call   0x54c20
   72a8f:	eb 00                	jmp    0x72a91
   72a91:	5e                   	pop    esi
   72a92:	83 ee 08             	sub    esi,0x8
   72a95:	eb b2                	jmp    0x72a49
   72a97:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00075724 <.data+0x75724>:
   75724:	c7 05 98 4c 06 00 a4 	mov    DWORD PTR ds:0x64c98,0x64ca4
   7572b:	4c 06 00
   7572e:	a1 ce 0f 03 00       	mov    eax,ds:0x30fce
   75733:	50                   	push   eax
   75734:	a1 f2 84 06 00       	mov    eax,ds:0x684f2
   75739:	50                   	push   eax
   7573a:	83 2d ce 0f 03 00 0a 	sub    DWORD PTR ds:0x30fce,0xa
   75741:	83 3d ce 0f 03 00 00 	cmp    DWORD PTR ds:0x30fce,0x0
   75748:	7d 2a                	jge    0x75774
   7574a:	83 05 ce 0f 03 00 40 	add    DWORD PTR ds:0x30fce,0x40
   75751:	83 2d f2 84 06 00 0e 	sub    DWORD PTR ds:0x684f2,0xe
   75758:	81 3d f2 84 06 00 fe 	cmp    DWORD PTR ds:0x684f2,0x684fe
   7575f:	84 06 00
   75762:	7d 10                	jge    0x75774
   75764:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   75769:	2d fe 84 06 00       	sub    eax,0x684fe
   7576e:	01 05 f2 84 06 00    	add    DWORD PTR ds:0x684f2,eax
   75774:	8b 1d f2 84 06 00    	mov    ebx,DWORD PTR ds:0x684f2
   7577a:	bf a4 4c 06 00       	mov    edi,0x64ca4
   7577f:	bd 36 00 00 00       	mov    ebp,0x36
   75784:	2b 2d ce 0f 03 00    	sub    ebp,DWORD PTR ds:0x30fce
   7578a:	33 c9                	xor    ecx,ecx
   7578c:	0f b7 03             	movzx  eax,WORD PTR [ebx]
   7578f:	c1 e0 02             	shl    eax,0x2
   75792:	05 a4 7a 06 00       	add    eax,0x67aa4
   75797:	8b 30                	mov    esi,DWORD PTR [eax]
   75799:	66 83 3e ff          	cmp    WORD PTR [esi],0xffff
   7579d:	74 56                	je     0x757f5
   7579f:	81 ff 24 77 06 00    	cmp    edi,0x67724
   757a5:	7d 7a                	jge    0x75821
   757a7:	90                   	nop
   757a8:	90                   	nop
   757a9:	90                   	nop
   757aa:	90                   	nop
   757ab:	66 ad                	lods   ax,WORD PTR ds:[esi]
   757ad:	66 ab                	stos   WORD PTR es:[edi],ax
   757af:	66 ad                	lods   ax,WORD PTR ds:[esi]
   757b1:	98                   	cwde
   757b2:	03 05 f4 0f 03 00    	add    eax,DWORD PTR ds:0x30ff4
   757b8:	2d 90 01 00 00       	sub    eax,0x190
   757bd:	03 c1                	add    eax,ecx
   757bf:	66 ab                	stos   WORD PTR es:[edi],ax
   757c1:	2b c0                	sub    eax,eax
   757c3:	66 03 06             	add    ax,WORD PTR [esi]
   757c6:	46                   	inc    esi
   757c7:	46                   	inc    esi
   757c8:	98                   	cwde
   757c9:	03 05 f8 0f 03 00    	add    eax,DWORD PTR ds:0x30ff8
   757cf:	66 ab                	stos   WORD PTR es:[edi],ax
   757d1:	66 ad                	lods   ax,WORD PTR ds:[esi]
   757d3:	98                   	cwde
   757d4:	8b d0                	mov    edx,eax
   757d6:	03 d2                	add    edx,edx
   757d8:	03 c5                	add    eax,ebp
   757da:	66 ab                	stos   WORD PTR es:[edi],ax
   757dc:	83 f8 36             	cmp    eax,0x36
   757df:	7c 07                	jl     0x757e8
   757e1:	3d 40 0a 00 00       	cmp    eax,0xa40
   757e6:	7c 05                	jl     0x757ed
   757e8:	83 ef 08             	sub    edi,0x8
   757eb:	eb 00                	jmp    0x757ed
   757ed:	89 3d 98 4c 06 00    	mov    DWORD PTR ds:0x64c98,edi
   757f3:	eb a4                	jmp    0x75799
   757f5:	83 c3 0e             	add    ebx,0xe
   757f8:	3b 1d f6 84 06 00    	cmp    ebx,DWORD PTR ds:0x684f6
   757fe:	75 05                	jne    0x75805
   75800:	bb fe 84 06 00       	mov    ebx,0x684fe
   75805:	83 c5 40             	add    ebp,0x40
   75808:	3b 2d d4 81 04 00    	cmp    ebp,DWORD PTR ds:0x481d4
   7580e:	0f 8c 78 ff ff ff    	jl     0x7578c
   75814:	58                   	pop    eax
   75815:	a3 f2 84 06 00       	mov    ds:0x684f2,eax
   7581a:	58                   	pop    eax
   7581b:	a3 ce 0f 03 00       	mov    ds:0x30fce,eax
   75820:	c3                   	ret
   75821:	eb f1                	jmp    0x75814

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00051034 <.data+0x51034>:
   51034:	a1 00 42 01 00       	mov    eax,ds:0x14200
   51039:	83 f8 04             	cmp    eax,0x4
   5103c:	7c 05                	jl     0x51043
   5103e:	b8 04 00 00 00       	mov    eax,0x4
   51043:	66 01 05 24 39 04 00 	add    WORD PTR ds:0x43924,ax
   5104a:	66 83 3d 24 39 04 00 	cmp    WORD PTR ds:0x43924,0x4
   51051:	04
   51052:	7c 0f                	jl     0x51063
   51054:	66 f7 15 22 39 04 00 	not    WORD PTR ds:0x43922
   5105b:	66 83 2d 24 39 04 00 	sub    WORD PTR ds:0x43924,0x4
   51062:	04
   51063:	8b 15 d4 32 04 00    	mov    edx,DWORD PTR ds:0x432d4
   51069:	83 ea 08             	sub    edx,0x8
   5106c:	81 fa e0 32 04 00    	cmp    edx,0x432e0
   51072:	7c 5e                	jl     0x510d2
   51074:	8b 35 98 4c 06 00    	mov    esi,DWORD PTR ds:0x64c98
   5107a:	83 ee 08             	sub    esi,0x8
   5107d:	8b 0d d4 32 04 00    	mov    ecx,DWORD PTR ds:0x432d4
   51083:	81 e9 e0 32 04 00    	sub    ecx,0x432e0
   51089:	8b fe                	mov    edi,esi
   5108b:	03 f9                	add    edi,ecx
   5108d:	c1 e9 03             	shr    ecx,0x3
   51090:	66 8b 5a 06          	mov    bx,WORD PTR [edx+0x6]
   51094:	66 3b 5e 06          	cmp    bx,WORD PTR [esi+0x6]
   51098:	7f 12                	jg     0x510ac
   5109a:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   5109b:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   5109c:	83 ee 10             	sub    esi,0x10
   5109f:	83 ef 10             	sub    edi,0x10
   510a2:	81 fe e0 32 04 00    	cmp    esi,0x432e0
   510a8:	7d e6                	jge    0x51090
   510aa:	eb 26                	jmp    0x510d2
   510ac:	66 8b 02             	mov    ax,WORD PTR [edx]
   510af:	66 ab                	stos   WORD PTR es:[edi],ax
   510b1:	66 8b 42 02          	mov    ax,WORD PTR [edx+0x2]
   510b5:	66 ab                	stos   WORD PTR es:[edi],ax
   510b7:	66 8b 42 04          	mov    ax,WORD PTR [edx+0x4]
   510bb:	66 ab                	stos   WORD PTR es:[edi],ax
   510bd:	66 8b 42 06          	mov    ax,WORD PTR [edx+0x6]
   510c1:	66 ab                	stos   WORD PTR es:[edi],ax
   510c3:	83 05 98 4c 06 00 08 	add    DWORD PTR ds:0x64c98,0x8
   510ca:	83 ef 10             	sub    edi,0x10
   510cd:	83 ea 08             	sub    edx,0x8
   510d0:	e2 be                	loop   0x51090
   510d2:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00066ed4 <.data+0x66ed4>:
   66ed4:	b8 b4 70 05 00       	mov    eax,0x570b4
   66ed9:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   66edd:	0f 84 b1 01 00 00    	je     0x67094
   66ee3:	a1 f2 84 06 00       	mov    eax,ds:0x684f2
   66ee8:	2d fe 84 06 00       	sub    eax,0x684fe
   66eed:	99                   	cdq
   66eee:	b9 0e 00 00 00       	mov    ecx,0xe
   66ef3:	f7 f9                	idiv   ecx
   66ef5:	6b c0 40             	imul   eax,eax,0x40
   66ef8:	03 05 ce 0f 03 00    	add    eax,DWORD PTR ds:0x30fce
   66efe:	83 e8 0a             	sub    eax,0xa
   66f01:	8b e8                	mov    ebp,eax
   66f03:	a1 80 6c 05 00       	mov    eax,ds:0x56c80
   66f08:	8b 50 06             	mov    edx,DWORD PTR [eax+0x6]
   66f0b:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   66f0f:	74 49                	je     0x66f5a
   66f11:	3b d5                	cmp    edx,ebp
   66f13:	7d 45                	jge    0x66f5a
   66f15:	a3 80 6c 05 00       	mov    ds:0x56c80,eax
   66f1a:	39 68 06             	cmp    DWORD PTR [eax+0x6],ebp
   66f1d:	7f 54                	jg     0x66f73
   66f1f:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   66f23:	74 35                	je     0x66f5a
   66f25:	83 c0 20             	add    eax,0x20
   66f28:	3d b4 90 05 00       	cmp    eax,0x590b4
   66f2d:	75 e6                	jne    0x66f15
   66f2f:	e9 60 01 00 00       	jmp    0x67094
   66f34:	50                   	push   eax
   66f35:	55                   	push   ebp
   66f36:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   66f3b:	2d fe 84 06 00       	sub    eax,0x684fe
   66f40:	99                   	cdq
   66f41:	bb 0e 00 00 00       	mov    ebx,0xe
   66f46:	f7 fb                	idiv   ebx
   66f48:	6b c0 40             	imul   eax,eax,0x40
   66f4b:	03 2d d4 81 04 00    	add    ebp,DWORD PTR ds:0x481d4
   66f51:	83 ed 40             	sub    ebp,0x40
   66f54:	3b e8                	cmp    ebp,eax
   66f56:	5d                   	pop    ebp
   66f57:	58                   	pop    eax
   66f58:	eb 19                	jmp    0x66f73
   66f5a:	a3 80 6c 05 00       	mov    ds:0x56c80,eax
   66f5f:	39 68 e6             	cmp    DWORD PTR [eax-0x1a],ebp
   66f62:	7c 0f                	jl     0x66f73
   66f64:	83 e8 20             	sub    eax,0x20
   66f67:	3d 94 70 05 00       	cmp    eax,0x57094
   66f6c:	75 ec                	jne    0x66f5a
   66f6e:	e9 21 01 00 00       	jmp    0x67094
   66f73:	8b 35 80 6c 05 00    	mov    esi,DWORD PTR ds:0x56c80
   66f79:	bf 84 6c 05 00       	mov    edi,0x56c84
   66f7e:	33 c9                	xor    ecx,ecx
   66f80:	33 db                	xor    ebx,ebx
   66f82:	eb 51                	jmp    0x66fd5
   66f84:	8b 56 06             	mov    edx,DWORD PTR [esi+0x6]
   66f87:	03 d3                	add    edx,ebx
   66f89:	2b d5                	sub    edx,ebp
   66f8b:	a1 d4 81 04 00       	mov    eax,ds:0x481d4
   66f90:	83 e8 40             	sub    eax,0x40
   66f93:	3b d0                	cmp    edx,eax
   66f95:	7d 6b                	jge    0x67002
   66f97:	83 fa 00             	cmp    edx,0x0
   66f9a:	7c 66                	jl     0x67002
   66f9c:	81 ff 84 70 05     	cmp    edi,0x57084

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000422dc <.data+0x422dc>:
   422dc:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   422e2:	66 ad                	lods   ax,WORD PTR ds:[esi]
   422e4:	98                   	cwde
   422e5:	69 c0 20 05 00 00    	imul   eax,eax,0x520
   422eb:	8b e8                	mov    ebp,eax
   422ed:	81 c5 16 59 03 00    	add    ebp,0x35916
   422f3:	66 ad                	lods   ax,WORD PTR ds:[esi]
   422f5:	98                   	cwde
   422f6:	0f b7 5e 02          	movzx  ebx,WORD PTR [esi+0x2]
   422fa:	83 c3 00             	add    ebx,0x0
   422fd:	53                   	push   ebx
   422fe:	03 db                	add    ebx,ebx
   42300:	81 c3 a8 11 03 00    	add    ebx,0x311a8
   42306:	0f bf 1b             	movsx  ebx,WORD PTR [ebx]
   42309:	03 c3                	add    eax,ebx
   4230b:	5b                   	pop    ebx
   4230c:	c1 e0 06             	shl    eax,0x6
   4230f:	99                   	cdq
   42310:	f7 fb                	idiv   ebx
   42312:	05 a0 00 00 00       	add    eax,0xa0
   42317:	66 a3 fa 58 03 00    	mov    ds:0x358fa,ax
   4231d:	66 ad                	lods   ax,WORD PTR ds:[esi]
   4231f:	66 03 04 5d a8 28 03 	add    ax,WORD PTR [ebx*2+0x328a8]
   42326:	00
   42327:	98                   	cwde
   42328:	c1 e0 06             	shl    eax,0x6
   4232b:	53                   	push   ebx
   4232c:	83 eb 40             	sub    ebx,0x40
   4232f:	0f af 1d 34 35 05 00 	imul   ebx,DWORD PTR ds:0x53534
   42336:	c1 fb 0a             	sar    ebx,0xa
   42339:	03 c3                	add    eax,ebx
   4233b:	5b                   	pop    ebx
   4233c:	05 40 01 00 00       	add    eax,0x140
   42341:	99                   	cdq
   42342:	83 eb 00             	sub    ebx,0x0
   42345:	f7 fb                	idiv   ebx
   42347:	83 c3 00             	add    ebx,0x0
   4234a:	83 c0 64             	add    eax,0x64
   4234d:	66         	mov    ds:0x358fc,ax

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000369f9 <.data+0x369f9>:
   369f9:	66 ad                	lods   ax,WORD PTR ds:[esi]
   369fb:	98                   	cwde
   369fc:	2d 00 10 00 00       	sub    eax,0x1000
   36a01:	6b c0 22             	imul   eax,eax,0x22
   36a04:	03 05 d4 a3 02 00    	add    eax,DWORD PTR ds:0x2a3d4
   36a0a:	8b e8                	mov    ebp,eax
   36a0c:	bf 0e 8e 02 00       	mov    edi,0x28e0e
   36a11:	80 3d f8 8b 02 00 00 	cmp    BYTE PTR ds:0x28bf8,0x0
   36a18:	74 06                	je     0x36a20
   36a1a:	83 7d 04 ff          	cmp    DWORD PTR [ebp+0x4],0xffffffff
   36a1e:	75 12                	jne    0x36a32
   36a20:	c7 47 12 00 00 00 00 	mov    DWORD PTR [edi+0x12],0x0
   36a27:	8b 45 00             	mov    eax,DWORD PTR [ebp+0x0]
   36a2a:	8a e0                	mov    ah,al
   36a2c:	66 89 47 10          	mov    WORD PTR [edi+0x10],ax
   36a30:	eb 28                	jmp    0x36a5a
   36a32:	8b 45 04             	mov    eax,DWORD PTR [ebp+0x4]
   36a35:	8b 04 85 3e 92 02 00 	mov    eax,DWORD PTR [eax*4+0x2923e]
   36a3c:	66 8b 58 08          	mov    bx,WORD PTR [eax+0x8]
   36a40:	86 df                	xchg   bh,bl
   36a42:	0f b7 db             	movzx  ebx,bx
   36a45:	89 5f 16             	mov    DWORD PTR [edi+0x16],ebx
   36a48:	66 8b 58 0a          	mov    bx,WORD PTR [eax+0xa]
   36a4c:	86 df                	xchg   bh,bl
   36a4e:	0f b7 db             	movzx  ebx,bx
   36a51:	89 5f 1a             	mov    DWORD PTR [edi+0x1a],ebx
   36a54:	83 c0              	add    eax,0x48

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000513e0 <.data+0x513e0>:
   513e0:	66 c7 05 28 39 04 00 	mov    WORD PTR ds:0x43928,0x0
   513e7:	00 00
   513e9:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x0
   513f0:	00 00
   513f2:	0f b7 06             	movzx  eax,WORD PTR [esi]
   513f5:	83 e8 20             	sub    eax,0x20
   513f8:	83 f8 35             	cmp    eax,0x35
   513fb:	7e 12                	jle    0x5140f
   513fd:	83 e8 36             	sub    eax,0x36
   51400:	66 83 2e 36          	sub    WORD PTR [esi],0x36
   51404:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x1
   5140b:	01 00
   5140d:	eb 15                	jmp    0x51424
   5140f:	83 f8 1a             	cmp    eax,0x1a
   51412:	7e 10                	jle    0x51424
   51414:	66 c7 05 28 39 04 00 	mov    WORD PTR ds:0x43928,0x20
   5141b:	20 00
   5141d:	83 e8 1b             	sub    eax,0x1b
   51420:	66 83 2e 1b          	sub    WORD PTR [esi],0x1b
   51424:	c1 e0 02             	shl    eax,0x2
   51427:	05 58 31 04 00       	add    eax,0x43158
   5142c:	8b 08                	mov    ecx,DWORD PTR [eax]
   5142e:	0f bf 5e 06          	movsx  ebx,WORD PTR [esi+0x6]
   51432:	0f bf 46 02          	movsx  eax,WORD PTR [esi+0x2]
   51436:	c1 e0 06             	shl    eax,0x6
   51439:	99                   	cdq
   5143a:	f7 fb                	idiv   ebx
   5143c:	05 a0 00 00 00       	add    eax,0xa0
   51441:	66 a3 28 63 04 00    	mov    ds:0x46328,ax
   51447:	0f bf 46 04          	movsx  eax,WORD PTR [esi+0x4]
   5144b:	c1 e0 06             	shl    eax,0x6

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00054c20 <.data+0x54c20>:
   54c20:	c7 05 1c 6e 04 00 00 	mov    DWORD PTR ds:0x46e1c,0x0
   54c27:	00 00 00
   54c2a:	0f b7 06             	movzx  eax,WORD PTR [esi]
   54c2d:	3d a6 02 00 00       	cmp    eax,0x2a6
   54c32:	7c 1a                	jl     0x54c4e
   54c34:	f7 15 1c 6e 04 00    	not    DWORD PTR ds:0x46e1c
   54c3a:	2d a6 02 00 00       	sub    eax,0x2a6
   54c3f:	83 f8 36             	cmp    eax,0x36
   54c42:	75 01                	jne    0x54c45
   54c44:	c3                   	ret
   54c45:	8b 0c 85 d2 40 02 00 	mov    ecx,DWORD PTR [eax*4+0x240d2]
   54c4c:	eb 32                	jmp    0x54c80
   54c4e:	2d c0 00 00 00       	sub    eax,0xc0
   54c53:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x0
   54c5a:	00 00
   54c5c:	3d f3 00 00 00       	cmp    eax,0xf3
   54c61:	7c 13                	jl     0x54c76
   54c63:	2d f3 00 00 00       	sub    eax,0xf3
   54c68:	66 81 2e f3 00       	sub    WORD PTR [esi],0xf3
   54c6d:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x1
   54c74:	01 00
   54c76:	c1 e0 02             	shl    eax,0x2
   54c79:	05 e8 69 04 00       	add    eax,0x469e8
   54c7e:	8b 08                	mov    ecx,DWORD PTR [eax]
   54c80:	0f bf 5e 06          	movsx  ebx,WORD PTR [esi+0x6]
   54c84:	0f bf 46 02          	movsx  eax,WORD PTR [esi+0x2]
   54c88:	c1 e0 06             	shl    eax,0x6
   54c8b:	99                   	cdq
   54c8c:	f7 fb                	idiv   ebx
   54c8e:	05 a0 00 00        	add    eax,0xa0

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00053890 <.data+0x53890>:
   53890:	66 83 3d bd 5b 04 00 	cmp    WORD PTR ds:0x45bbd,0xffff
   53897:	ff
   53898:	0f 84 0b 01 00 00    	je     0x539a9
   5389e:	66 ff 05 bf 5b 04 00 	inc    WORD PTR ds:0x45bbf
   538a5:	66 a1 bd 5b 04 00    	mov    ax,ds:0x45bbd
   538ab:	66 39 05 bf 5b 04 00 	cmp    WORD PTR ds:0x45bbf,ax
   538b2:	7e 09                	jle    0x538bd
   538b4:	66 c7 05 bf 5b 04 00 	mov    WORD PTR ds:0x45bbf,0x0
   538bb:	00 00
   538bd:	66 83 3d bf 5b 04 00 	cmp    WORD PTR ds:0x45bbf,0x0
   538c4:	00
   538c5:	74 01                	je     0x538c8
   538c7:	c3                   	ret
   538c8:	66 f7 1d b3 5b 04 00 	neg    WORD PTR ds:0x45bb3
   538cf:	0f b7 15 b5 5b 04 00 	movzx  edx,WORD PTR ds:0x45bb5
   538d6:	03 d2                	add    edx,edx
   538d8:	81 c2 c5 5b 04 00    	add    edx,0x45bc5
   538de:	0f be 42 01          	movsx  eax,BYTE PTR [edx+0x1]
   538e2:	0f b7 2d c3 5b 04 00 	movzx  ebp,WORD PTR ds:0x45bc3
   538e9:	8b 3d f8 0f 03 00    	mov    edi,DWORD PTR ds:0x30ff8
   538ef:	83 c7 6c             	add    edi,0x6c
   538f2:	2b fd                	sub    edi,ebp
   538f4:	0f bf 1d b9 5b 04 00 	movsx  ebx,WORD PTR ds:0x45bb9
   538fb:	2b fb                	sub    edi,ebx
   538fd:	03 f8                	add    edi,eax
   538ff:	83 ff 00             	cmp    edi,0x0
   53902:	0f 8c a1 00 00 00    	jl     0x539a9
   53908:	81 ff c6 00 00 00    	cmp    edi,0xc6
   5390e:	0f 8f 95 00 00 00    	jg     0x539a9
   53914:	57                   	push   edi
   53915:	03 fd                	add    edi,ebp
   53917:	81 ff c6 00 00 00    	cmp    edi,0xc6
   5391d:	7e 08                	jle    0x53927
   5391f:	81 ef c7 00 00 00    	sub    edi,0xc7
   53925:	2b ef                	sub    ebp,edi
   53927:	5f                   	pop    edi
   53928:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5392e:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   53934:	0f be 02             	movsx  eax,BYTE PTR [edx]
   53937:	03 f8                	add    edi,eax
   53939:	0f bf 05 b3 5b 04 00 	movsx  eax,WORD PTR ds:0x45bb3
   53940:	03 f8                	add    edi,eax
   53942:	0f bf 05 b7 5b 04 00 	movsx  eax,WORD PTR ds:0x45bb7
   53949:	05 a0 00 00 00       	add    eax,0xa0
   5394e:	03 f8                	add    edi,eax
   53950:	0f b7 05 c1 5b 04 00 	movzx  eax,WORD PTR ds:0x45bc1
   53957:	d1 e8                	shr    eax,1
   53959:	2b f8                	sub    edi,eax
   5395b:	0f b7 35 b5 5b 04 00 	movzx  esi,WORD PTR ds:0x45bb5
   53962:	c1 e6 02             	shl    esi,0x2
   53965:	0f b7 05 c3 5b 04 00 	movzx  eax,WORD PTR ds:0x45bc3
   5396c:	0f af f0             	imul   esi,eax
   5396f:	03 35 52 45 06 00    	add    esi,DWORD PTR ds:0x64552
   53975:	b8 3f 3f 3f 3f       	mov    eax,0x3f3f3f3f
   5397a:	33 c9                	xor    ecx,ecx
   5397c:	33 d2                	xor    edx,edx
   5397e:	83 c7 04             	add    edi,0x4
   53981:	8b df                	mov    ebx,edi
   53983:	66 8b 16             	mov    dx,WORD PTR [esi]
   53986:	03 fa                	add    edi,edx
   53988:	66 8b 56 02          	mov    dx,WORD PTR [esi+0x2]
   5398c:	8b ca                	mov    ecx,edx
   5398e:	c1 e9 02             	shr    ecx,0x2
   53991:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   53993:	66 8b ca             	mov    cx,dx
   53996:	83 e1 03             	and    ecx,0x3
   53999:	f3 aa                	rep stos BYTE PTR es:[edi],al
   5399b:	8b fb                	mov    edi,ebx
   5399d:	81 c7 40 01 00 00    	add    edi,0x140
   539a3:	83 c6 04             	add    esi,0x4
   539a6:	4d                   	dec    ebp
   539a7:	75 d8                	jne    0x53981
   539a9:	66 c7 05 bd 5b 04 00 	mov    WORD PTR ds:0x45bbd,0xffff
   539b0:	ff ff
   539b2:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00072548 <.data+0x72548>:
   72548:	83 3d 14 48 06 00 ff 	cmp    DWORD PTR ds:0x64814,0xffffffff
   7254f:	0f 84 b8 00 00 00    	je     0x7260d
   72555:	81 3d 18 48 06 00 60 	cmp    DWORD PTR ds:0x64818,0xffffff60
   7255c:	ff ff ff
   7255f:	0f 8c a8 00 00 00    	jl     0x7260d
   72565:	81 3d 18 48 06 00 a0 	cmp    DWORD PTR ds:0x64818,0xa0
   7256c:	00 00 00
   7256f:	0f 8f 98 00 00 00    	jg     0x7260d
   72575:	8b 1d 14 48 06 00    	mov    ebx,DWORD PTR ds:0x64814
   7257b:	c1 e3 03             	shl    ebx,0x3
   7257e:	03 1d 72 45 06 00    	add    ebx,DWORD PTR ds:0x64572
   72584:	8b 33                	mov    esi,DWORD PTR [ebx]
   72586:	83 c6 20             	add    esi,0x20
   72589:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   7258c:	83 c3 20             	add    ebx,0x20
   7258f:	03 35 72 45 06 00    	add    esi,DWORD PTR ds:0x64572
   72595:	03 1d 72 45 06 00    	add    ebx,DWORD PTR ds:0x64572
   7259b:	8b 3d 1c 48 06 00    	mov    edi,DWORD PTR ds:0x6481c
   725a1:	83 c7 63             	add    edi,0x63
   725a4:	83 ef 0c             	sub    edi,0xc
   725a7:	83 ff 02             	cmp    edi,0x2
   725aa:	7c 61                	jl     0x7260d
   725ac:	81 ff c7 00 00 00    	cmp    edi,0xc7
   725b2:	7f 59                	jg     0x7260d
   725b4:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   725ba:	03 3d 18 48 06 00    	add    edi,DWORD PTR ds:0x64818
   725c0:	83 ef 0c             	sub    edi,0xc
   725c3:	81 c7 a0 00 00 00    	add    edi,0xa0
   725c9:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   725cf:	ba 28 01 00 00       	mov    edx,0x128
   725d4:	ff d3                	call   ebx
   725d6:	a1 00 42 01 00       	mov    eax,ds:0x14200
   725db:	01 05 10 48 06 00    	add    DWORD PTR ds:0x64810,eax
   725e1:	83 3d 10 48 06 00 04 	cmp    DWORD PTR ds:0x64810,0x4
   725e8:	7c 23                	jl     0x7260d
   725ea:	c7 05 10 48 06 00 00 	mov    DWORD PTR ds:0x64810,0x0
   725f1:	00 00 00
   725f4:	ff 05 14 48 06 00    	inc    DWORD PTR ds:0x64814
   725fa:	83 3d 14 48 06 00 04 	cmp    DWORD PTR ds:0x64814,0x4
   72601:	7c 0a                	jl     0x7260d
   72603:	c7 05 14 48 06 00 ff 	mov    DWORD PTR ds:0x64814,0xffffffff
   7260a:	ff ff ff
   7260d:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00032007 <.data+0x32007>:
   32007:	81 3d fd 41 02 00 60 	cmp    DWORD PTR ds:0x241fd,0xffffff60
   3200e:	ff ff ff
   32011:	0f 8c f6 00 00 00    	jl     0x3210d
   32017:	81 3d fd 41 02 00 a0 	cmp    DWORD PTR ds:0x241fd,0xa0
   3201e:	00 00 00
   32021:	0f 8f e6 00 00 00    	jg     0x3210d
   32027:	83 3d 34 43 02 00 ff 	cmp    DWORD PTR ds:0x24334,0xffffffff
   3202e:	0f 84 d9 00 00 00    	je     0x3210d
   32034:	66 83 3d 3e 43 02 00 	cmp    WORD PTR ds:0x2433e,0xffff
   3203b:	ff
   3203c:	0f 84 cb 00 00 00    	je     0x3210d
   32042:	0f b7 05 3e 43 02 00 	movzx  eax,WORD PTR ds:0x2433e
   32049:	83 f8 09             	cmp    eax,0x9
   3204c:	7c 05                	jl     0x32053
   3204e:	83 e8 09             	sub    eax,0x9
   32051:	eb f6                	jmp    0x32049
   32053:	6b c0 10             	imul   eax,eax,0x10
   32056:	66 83 3d 40 43 02 00 	cmp    WORD PTR ds:0x24340,0x0
   3205d:	00
   3205e:	74 03                	je     0x32063
   32060:	83 c0 08             	add    eax,0x8
   32063:	8b 15 34 43 02 00    	mov    edx,DWORD PTR ds:0x24334
   32069:	c1 e2 02             	shl    edx,0x2
   3206c:	81 c2 56 45 06 00    	add    edx,0x64556
   32072:	8b 12                	mov    edx,DWORD PTR [edx]
   32074:	8b 34 02             	mov    esi,DWORD PTR [edx+eax*1]
   32077:	81 c6 90 00 00 00    	add    esi,0x90
   3207d:	03 f2                	add    esi,edx
   3207f:	8b 5c 02 04          	mov    ebx,DWORD PTR [edx+eax*1+0x4]
   32083:	81 c3 90 00 00 00    	add    ebx,0x90
   32089:	03 da                	add    ebx,edx
   3208b:	0f b7 05 3e 43 02 00 	movzx  eax,WORD PTR ds:0x2433e
   32092:	c1 e0 03             	shl    eax,0x3
   32095:	05 42 43 02 00       	add    eax,0x24342
   3209a:	8b 15 34 43 02 00    	mov    edx,DWORD PTR ds:0x24334
   320a0:	69 d2 d8 00 00 00    	imul   edx,edx,0xd8
   320a6:	03 c2                	add    eax,edx
   320a8:	0f b7 15 40 43 02 00 	movzx  edx,WORD PTR ds:0x24340
   320af:	c1 e2 02             	shl    edx,0x2
   320b2:	03 c2                	add    eax,edx
   320b4:	0f bf 38             	movsx  edi,WORD PTR [eax]
   320b7:	0f bf 50 02          	movsx  edx,WORD PTR [eax+0x2]
   320bb:	03 3d fd 41 02 00    	add    edi,DWORD PTR ds:0x241fd
   320c1:	03 15 01 42 02 00    	add    edx,DWORD PTR ds:0x24201
   320c7:	69 d2 40 01 00 00    	imul   edx,edx,0x140
   320cd:	03 fa                	add    edi,edx
   320cf:	0f bf 05 3c 43 02 00 	movsx  eax,WORD PTR ds:0x2433c
   320d6:	83 c0 5d             	add    eax,0x5d
   320d9:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   320df:	83 c0 48             	add    eax,0x48
   320e2:	03 f8                	add    edi,eax
   320e4:	81 ff 40 e7 00 00    	cmp    edi,0xe740
   320ea:	7d 21                	jge    0x3210d
   320ec:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   320f2:	8b 15 34 43 02 00    	mov    edx,DWORD PTR ds:0x24334
   320f8:	c1 e2 02             	shl    edx,0x2
   320fb:	81 c2 10 43 02 00    	add    edx,0x24310
   32101:	8b 12                	mov    edx,DWORD PTR [edx]
   32103:	f7 da                	neg    edx
   32105:	81 c2 40 01 00 00    	add    edx,0x140
   3210b:	ff d3                	call   ebx
   3210d:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00056030 <.data+0x56030>:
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
	...

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00056067 <.data+0x56067>:
   56067:	ff 05 5f 82 04 00    	inc    DWORD PTR ds:0x4825f
   5606d:	c1 3d d8 91 04 00 0f 	sar    DWORD PTR ds:0x491d8,0xf
   56074:	a1 63 82 04 00       	mov    eax,ds:0x48263
   56079:	39 05 d8 91 04 00    	cmp    DWORD PTR ds:0x491d8,eax
   5607f:	7e 05                	jle    0x56086
   56081:	a3 d8 91 04 00       	mov    ds:0x491d8,eax
   56086:	f7 d8                	neg    eax
   56088:	39 05 d8 91 04 00    	cmp    DWORD PTR ds:0x491d8,eax
   5608e:	7d 05                	jge    0x56095
   56090:	a3 d8 91 04 00       	mov    ds:0x491d8,eax
   56095:	e8 36 00 00 00       	call   0x560d0
   5609a:	e8 e9 03 00 00       	call   0x56488
   5609f:	c7 05 d0 91 04 00 40 	mov    DWORD PTR ds:0x491d0,0x140
   560a6:	01 00 00
   560a9:	c7 05 d4 91 04 00 c5 	mov    DWORD PTR ds:0x491d4,0xc5
   560b0:	00 00 00
   560b3:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   560b9:	81 c6 80 02 00 00    	add    esi,0x280
   560bf:	89 35 c4 91 04 00    	mov    DWORD PTR ds:0x491c4,esi
   560c5:	e8 71 04 00 00       	call   0x5653b
   560ca:	e8 47 05 00 00       	call   0x56616
   560cf:	c3                   	ret
   560d0:	80 3d ce 81 04 00 02 	cmp    BYTE PTR ds:0x481ce,0x2
   560d7:	0f 85 26 01 00 00    	jne    0x56203
   560dd:	8b 15        	mov    edx,DWORD PTR ds:0x665

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00056488 <.data+0x56488>:
   56488:	80 3d ce 81 04 00 03 	cmp    BYTE PTR ds:0x481ce,0x3
   5648f:	7c 41                	jl     0x564d2
   56491:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   56497:	81 c6 40 01 00 00    	add    esi,0x140
   5649d:	8d be c0 f4 ff ff    	lea    edi,[esi-0xb40]
   564a3:	b9 50 00 00 00       	mov    ecx,0x50
   564a8:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   564aa:	8d b7 c0 fe ff ff    	lea    esi,[edi-0x140]
   564b0:	b9 80 02 00 00       	mov    ecx,0x280
   564b5:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   564b7:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   564bd:	81 c6 80 f7 00 00    	add    esi,0xf780
   564c3:	8d be 40 01 00 00    	lea    edi,[esi+0x140]
   564c9:	b9 60 04 00 00       	mov    ecx,0x460
   564ce:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   564d0:	eb 68                	jmp    0x5653a
   564d2:	80 3d ce 81 04 00 02 	cmp    BYTE PTR ds:0x481ce,0x2
   564d9:	7c 41                	jl     0x5651c
   564db:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   564e1:	81 c6 40 01 00 00    	add    esi,0x140
   564e7:	8d be c0 f9 ff ff    	lea    edi,[esi-0x640]
   564ed:	b9 50 00 00 00       	mov    ecx,0x50
   564f2:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   564f4:	8d b7 c0 fe ff ff    	lea    esi,[edi-0x140]
   564fa:	b9 40 01 00 00       	mov    ecx,0x140
   564ff:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   56501:	8b 35 65 06 00 00    	mov    esi,DWORD PTR ds:0x665
   56507:	81 c6 80 f7 00 00    	add    esi,0xf780
   5650d:	8d be 40 01 00 00    	lea    edi,[esi+0x140]
   56513:	b9 30 02 00 00       	mov    ecx,0x230
   56518:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   5651a:	eb 1e                	jmp    0x5653a
   5651c:	80 3d ce 81 04 00 01 	cmp    BYTE PTR ds:0x481ce,0x1
   56523:	7e 15                	jle    0x5653a
   56525:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   5652b:	b9 80 07 00 00       	mov    ecx,0x780
   56530:	2b c0                	sub    eax,eax
   56532:	81 c7 c0 f8 00 00    	add    edi,0xf8c0
   56538:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   5653a:	c3                   	ret
   5653b:	8b 0d d8 91 04 00    	mov    ecx,DWORD PTR ds:0x491d8
   56541:	d1 e1                	shl    ecx,1
   56543:	8b c1                	mov    eax,ecx
   56545:	05 00 01 00 00       	add    eax,0x100
   5654a:	25 ff 03 00 00       	and    eax,0x3ff
   5654f:	0f bf 98 f8 91 04 00 	movsx  ebx,WORD PTR [eax+0x491f8]
   56556:	0f af 1d dc 91 04 00 	imul   ebx,DWORD PTR ds:0x491dc
   5655d:	8b c3                	mov    eax,ebx
   5655f:	bb 00 01 00 00       	mov    ebx,0x100
   56564:	99                   	cdq
   56565:	f7 fb                	idiv   ebx
   56567:	a3 e8 91 04 00       	mov    ds:0x491e8,eax
   5656c:	a3 f4 91 04 00       	mov    ds:0x491f4,eax
   56571:	8b c1                	mov    eax,ecx
   56573:	25 ff 03 00 00       	and    eax,0x3ff
   56578:	0f bf 98 f8 91 04 00 	movsx  ebx,WORD PTR [eax+0x491f8]
   5657f:	0f af 1d dc 91 04 00 	imul   ebx,DWORD PTR ds:0x491dc
   56586:	8b c3                	mov    eax,ebx
   56588:	bb 00 01 00 00       	mov    ebx,0x100
   5658d:	99                   	cdq
   5658e:	f7 fb                	idiv   ebx
   56590:	a3 ec 91 04 00       	mov    ds:0x491ec,eax
   56595:	f7 d8                	neg    eax
   56597:	a3 f0 91 04 00       	mov    ds:0x491f0,eax
   5659c:	bf 10 8a 04 00       	mov    edi,0x48a10
   565a1:	32 db                	xor    bl,bl
   565a3:	32 c0                	xor    al,al
   565a5:	8a 3d e8 91 04 00    	mov    bh,BYTE PTR ds:0x491e8
   565ab:	8a 25 ec 91 04 00    	mov    ah,BYTE PTR ds:0x491ec
   565b1:	ff 05 04 88 04 00    	inc    DWORD PTR ds:0x48804
   565b7:	0f ba 25 04 88 04 00 	bt     DWORD PTR ds:0x48804,0x0
   565be:	00
   565bf:	73 00                	jae    0x565c1
   565c1:	8b 2d d0 91 04 00    	mov    ebp,DWORD PTR ds:0x491d0
   565c7:	2b f6                	sub    esi,esi
   565c9:	02 df                	add    bl,bh
   565cb:	73 03                	jae    0x565d0
   565cd:	83 ce 01             	or     esi,0x1
   565d0:	02 c4                	add    al,ah
   565d2:	73 03                	jae    0x565d7
   565d4:	83 ce 02             	or     esi,0x2
   565d7:	03 f6                	add    esi,esi
   565d9:	81 c6 08 88 04 00    	add    esi,0x48808
   565df:	66 a5                	movs   WORD PTR es:[edi],WORD PTR ds:[esi]
   565e1:	b9 02 00 00 00       	mov    ecx,0x2
   565e6:	be 10 88 04 00       	mov    esi,0x48810
   565eb:	0f ba e5 00          	bt     ebp,0x0
   565ef:	73 0a                	jae    0x565fb
   565f1:	b9 04 00 00 00       	mov    ecx,0x4
   565f6:	be 12 88 04 00       	mov    esi,0x48812
   565fb:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   565fd:	4d                   	dec    ebp
   565fe:	75 c7                	jne    0x565c7
   56600:	c6 07 c3             	mov    BYTE PTR [edi],0xc3
   56603:	c3                   	ret
   56604:	00 00                	add    BYTE PTR [eax],al
   56606:	00 00                	add    BYTE PTR [eax],al
   56608:	03 f5                	add    esi,ebp
   5660a:	03 f3                	add    esi,ebx
   5660c:	03 f1                	add    esi,ecx
   5660e:	03 f2                	add    esi,edx
   56610:	8a 06                	mov    al,BYTE PTR [esi]
   56612:	8a 26                	mov    ah,BYTE PTR [esi]
   56614:	66 ab                	stos   WORD PTR es:[edi],ax

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00056616 <.data+0x56616>:
   56616:	8b 35 c4 91 04 00    	mov    esi,DWORD PTR ds:0x491c4
   5661c:	a1 c8 91 04 00       	mov    eax,ds:0x491c8
   56621:	c1 e0 07             	shl    eax,0x7
   56624:	2a c0                	sub    al,al
   56626:	8b 1d e8 91 04 00    	mov    ebx,DWORD PTR ds:0x491e8
   5662c:	69 db a0 00 00 00    	imul   ebx,ebx,0xa0
   56632:	2b c3                	sub    eax,ebx
   56634:	8b 1d f0 91 04 00    	mov    ebx,DWORD PTR ds:0x491f0
   5663a:	6b db 64             	imul   ebx,ebx,0x64
   5663d:	2b c3                	sub    eax,ebx
   5663f:	a3 e0 91 04 00       	mov    ds:0x491e0,eax
   56644:	a1 cc 91 04 00       	mov    eax,ds:0x491cc
   56649:	c1 e0 07             	shl    eax,0x7
   5664c:	2a c0                	sub    al,al
   5664e:	8b 1d ec 91 04 00    	mov    ebx,DWORD PTR ds:0x491ec
   56654:	69 db a0 00 00 00    	imul   ebx,ebx,0xa0
   5665a:	2b c3                	sub    eax,ebx
   5665c:	8b 1d f4 91 04 00    	mov    ebx,DWORD PTR ds:0x491f4
   56662:	6b db 64             	imul   ebx,ebx,0x64
   56665:	2b c3                	sub    eax,ebx
   56667:	a3 e4 91 04 00       	mov    ds:0x491e4,eax
   5666c:	bf 00 00 0a 00       	mov    edi,0xa0000
   56671:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   56677:	81 c7 40 01 00 00    	add    edi,0x140
   5667d:	0f be 2d e9 91 04 00 	movsx  ebp,BYTE PTR ds:0x491e9
   56684:	8b dd                	mov    ebx,ebp
   56686:	43                   	inc    ebx
   56687:	89 2d fc 89 04 00    	mov    DWORD PTR ds:0x489fc,ebp
   5668d:	89 1d 00 8a 04 00    	mov    DWORD PTR ds:0x48a00,ebx
   56693:	0f be 0d ed 91 04 00 	movsx  ecx,BYTE PTR ds:0x491ed
   5669a:	0f af 0d c8 91 04 00 	imul   ecx,DWORD PTR ds:0x491c8
   566a1:	8b d1                	mov    edx,ecx
   566a3:	03 15 c8 91 04 00    	add    edx,DWORD PTR ds:0x491c8
   566a9:	89 0d 04 8a 04 00    	mov    DWORD PTR ds:0x48a04,ecx
   566af:	89 15 08 8a 04 00    	mov    DWORD PTR ds:0x48a08,edx
   566b5:	01 0d fc 89 04 00    	add    DWORD PTR ds:0x489fc,ecx
   566bb:	01 0d 00 8a 04 00    	add    DWORD PTR ds:0x48a00,ecx
   566c1:	89 15 04 8a 04 00    	mov    DWORD PTR ds:0x48a04,edx
   566c7:	01 2d 04 8a 04 00    	add    DWORD PTR ds:0x48a04,ebp
   566cd:	01 1d 08 8a 04 00    	add    DWORD PTR ds:0x48a08,ebx
   566d3:	a1 e0 91 04 00       	mov    eax,ds:0x491e0
   566d8:	8b 15 e4 91 04 00    	mov    edx,DWORD PTR ds:0x491e4
   566de:	8b 0d d4 91 04 00    	mov    ecx,DWORD PTR ds:0x491d4
   566e4:	83 e9 01             	sub    ecx,0x1
   566e7:	50                   	push   eax
   566e8:	53                   	push   ebx
   566e9:	52                   	push   edx
   566ea:	a1 7d 98 04 00       	mov    eax,ds:0x4987d
   566ef:	c1               	shl    eax,0x2

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00056702 <.data+0x56702>:
   56702:	b9 46 00 00 00       	mov    ecx,0x46
   56707:	e8 a8 00 00 00       	call   0x567b4
   5670c:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   56713:	74 24                	je     0x56739
   56715:	60                   	pusha
   56716:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   5671c:	bf 00 00 0a 00       	mov    edi,0xa0000
   56721:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   56727:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   5672d:	e8 4f 0f 00 00       	call   0x57681
   56732:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   56738:	61                   	popa
   56739:	b9 54 00 00 00       	mov    ecx,0x54
   5673e:	e8 71 00 00 00       	call   0x567b4
   56743:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   5674a:	74 24                	je     0x56770
   5674c:	60                   	pusha
   5674d:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   56753:	bf 00 00 0a 00       	mov    edi,0xa0000
   56758:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   5675e:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   56764:	e8 60 14 00 00       	call   0x57bc9
   56769:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   5676f:	61                   	popa
   56770:	59                   	pop    ecx
   56771:	81 e9 9a 00 00 00    	sub    ecx,0x9a
   56777:	e8 38 00 00 00       	call   0x567b4
   5677c:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   56783:	74 24                	je     0x567a9
   56785:	60                   	pusha
   56786:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   5678c:	bf 00 00 0a 00       	mov    edi,0xa0000
   56791:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   56797:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   5679d:	e8 30 15 00 00       	call   0x57cd2
   567a2:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   567a8:	61                   	popa
   567a9:	33 c0                	xor    eax,eax
   567ab:	8b 0d 7d 98 04 00    	mov    ecx,DWORD PTR ds:0x4987d
   567b1:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   567b3:	c3                   	ret
   567b4:	50                   	push   eax
   567b5:	51                   	push   ecx
   567b6:	52                   	push   edx
   567b7:	56                   	push   esi
   567b8:	c1 f8 08             	sar    eax,0x8
   567bb:	03 f0                	add    esi,eax
   567bd:	c1 fa 08             	sar    edx,0x8
   567c0:	0f af 15 c8 91 04 00 	imul   edx,DWORD PTR ds:0x491c8
   567c7:	03 f2                	add    esi,edx
   567c9:	8b 2d fc 89 04 00    	mov    ebp,DWORD PTR ds:0x489fc
   567cf:	8b 1d 00 8a 04 00    	mov    ebx,DWORD PTR ds:0x48a00
   567d5:	8b 0d 04 8a 04 00    	mov    ecx,DWORD PTR ds:0x48a04
   567db:	8b 15 08 8a 04 00    	mov    edx,DWORD PTR ds:0x48a08
   567e1:	e8 2a 00 00 00       	call   0x56810
   567e6:	5e                   	pop    esi

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006732c <.data+0x6732c>:
   6732c:	e8 47 6e fa ff       	call   0xe178
   67331:	b9 00 03 00 00       	mov    ecx,0x300
   67336:	ba c8 03 00 00       	mov    edx,0x3c8
   6733b:	b0 00                	mov    al,0x0
   6733d:	ee                   	out    dx,al
   6733e:	66 ba c9 03          	mov    dx,0x3c9
   67342:	be cc 98 05 00       	mov    esi,0x598cc
   67347:	ac                   	lods   al,BYTE PTR ds:[esi]
   67348:	ee                   	out    dx,al
   67349:	eb 00                	jmp    0x6734b
   6734b:	e2 fa                	loop   0x67347
   6734d:	c3                   	ret
