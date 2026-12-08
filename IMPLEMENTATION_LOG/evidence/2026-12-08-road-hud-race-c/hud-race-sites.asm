
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00056716 <.data+0x56716>:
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

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057614 <.data+0x57614>:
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
   5774e:	50                   	push   eax
   5774f:	57                   	push   edi
   57750:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57757:	46 01 00
   5775a:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57761:	00 00 00
   57764:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   5776b:	00 00 00
   5776e:	bf 06 00 00 00       	mov    edi,0x6
   57773:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57779:	83 c7 04             	add    edi,0x4
   5777c:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57782:	b8 8e 99 04 00       	mov    eax,0x4998e
   57787:	e8 a1 a9 fc ff       	call   0x2212d
   5778c:	eb 07                	jmp    0x57795
   5778e:	20 20                	and    BYTE PTR [eax],ah
   57790:	74 69                	je     0x577fb
   57792:	6d                   	ins    DWORD PTR es:[edi],dx
   57793:	65 ff 5f 58          	call   FWORD PTR gs:[edi+0x58]
   57797:	50                   	push   eax
   57798:	57                   	push   edi
   57799:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   577a0:	46 01 00
   577a3:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   577aa:	00 00 00
   577ad:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   577b4:	00 00 00
   577b7:	bf 10 00 00 00       	mov    edi,0x10
   577bc:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   577c2:	83 c7 04             	add    edi,0x4
   577c5:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   577cb:	b8 d7 99 04 00       	mov    eax,0x499d7
   577d0:	e8 58 a9 fc ff       	call   0x2212d
   577d5:	eb 07                	jmp    0x577de
   577d7:	20 20                	and    BYTE PTR [eax],ah
   577d9:	5b                   	pop    ebx
   577da:	20 20                	and    BYTE PTR [eax],ah
   577dc:	5d                   	pop    ebp
   577dd:	ff 5f 58             	call   FWORD PTR [edi+0x58]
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
   579fb:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57a02:	00 00 00
   57a05:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57a0c:	00 00 00
   57a0f:	8b c0                	mov    eax,eax
   57a11:	bb 02 00 00 00       	mov    ebx,0x2
   57a16:	bf 22 00 00 00       	mov    edi,0x22
   57a1b:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57a21:	83 c7 04             	add    edi,0x4
   57a24:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57a2a:	e8 76 a6 fc ff       	call   0x220a5
   57a2f:	61                   	popa
   57a30:	50                   	push   eax
   57a31:	57                   	push   edi
   57a32:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57a39:	46 01 00
   57a3c:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57a43:	00 00 00
   57a46:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57a4d:	00 00 00
   57a50:	bf 2b 00 00 00       	mov    edi,0x2b
   57a55:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57a5b:	83 c7 04             	add    edi,0x4
   57a5e:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57a64:	b8 70 9c 04 00       	mov    eax,0x49c70
   57a69:	e8 bf a6 fc ff       	call   0x2212d
   57a6e:	eb 09                	jmp    0x57a79
   57a70:	62 65 73             	bound  esp,QWORD PTR [ebp+0x73]
   57a73:	74 20                	je     0x57a95
   57a75:	6c                   	ins    BYTE PTR es:[edi],dx
   57a76:	61                   	popa
   57a77:	70 ff                	jo     0x57a78
   57a79:	5f                   	pop    edi
   57a7a:	58                   	pop    eax
   57a7b:	83 3d c5 9d 04 00 00 	cmp    DWORD PTR ds:0x49dc5,0x0
   57a82:	7e 19                	jle    0x57a9d
   57a84:	a1 00 42 01 00       	mov    eax,ds:0x14200
   57a89:	29 05 c5 9d 04 00    	sub    DWORD PTR ds:0x49dc5,eax
   57a8f:	66 83 3d 13 bc 05 00 	cmp    WORD PTR ds:0x5bc13,0xfffc
   57a96:	fc
   57a97:	0f 8e 27 01 00 00    	jle    0x57bc4
   57a9d:	50                   	push   eax
   57a9e:	57                   	push   edi
   57a9f:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57aa6:	46 01 00
   57aa9:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57ab0:	00 00 00
   57ab3:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57aba:	00 00 00
   57abd:	bf 34 00 00 00       	mov    edi,0x34
   57ac2:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57ac8:	83 c7 04             	add    edi,0x4
   57acb:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57ad1:	b8 dd 9c 04 00       	mov    eax,0x49cdd
   57ad6:	e8 52 a6 fc ff       	call   0x2212d
   57adb:	eb 07                	jmp    0x57ae4
   57add:	20 20                	and    BYTE PTR [eax],ah
   57adf:	5b                   	pop    ebx
   57ae0:	20 20                	and    BYTE PTR [eax],ah
   57ae2:	5d                   	pop    ebp
   57ae3:	ff 5f 58             	call   FWORD PTR [edi+0x58]
   57ae6:	a1 76 80 06 00       	mov    eax,ds:0x68076
   57aeb:	99                   	cdq
   57aec:	bb 46 00 00 00       	mov    ebx,0x46
   57af1:	f7 fb                	idiv   ebx
   57af3:	69 d2 b6 6d 01 00    	imul   edx,edx,0x16db6
   57af9:	c1 ea 10             	shr    edx,0x10
   57afc:	60                   	pusha
   57afd:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57b04:	46 01 00
   57b07:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57b0e:	00 00 00
   57b11:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57b18:	00 00 00
   57b1b:	8b c2                	mov    eax,edx
   57b1d:	bb 02 00 00 00       	mov    ebx,0x2
   57b22:	bf 34 00 00 00       	mov    edi,0x34
   57b27:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57b2d:	83 c7 34             	add    edi,0x34
   57b30:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57b36:	e8 6a a5 fc ff       	call   0x220a5
   57b3b:	61                   	popa
   57b3c:	bb 3c 00 00 00       	mov    ebx,0x3c
   57b41:	99                   	cdq
   57b42:	f7 fb                	idiv   ebx
   57b44:	60                   	pusha
   57b45:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57b4c:	46 01 00
   57b4f:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57b56:	00 00 00
   57b59:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57b60:	00 00 00
   57b63:	8b c2                	mov    eax,edx
   57b65:	bb 02 00 00 00       	mov    ebx,0x2
   57b6a:	bf 34 00 00 00       	mov    edi,0x34
   57b6f:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57b75:	83 c7 1c             	add    edi,0x1c
   57b78:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57b7e:	e8 22 a5 fc ff       	call   0x220a5
   57b83:	61                   	popa
   57b84:	60                   	pusha
   57b85:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57b8c:	46 01 00
   57b8f:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57b96:	00 00 00
   57b99:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57ba0:	00 00 00
   57ba3:	8b c0                	mov    eax,eax
   57ba5:	bb 02 00 00 00       	mov    ebx,0x2
   57baa:	bf 34 00 00 00       	mov    edi,0x34
   57baf:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57bb5:	83 c7 04             	add    edi,0x4
   57bb8:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57bbe:	e8 e2 a4 fc ff       	call   0x220a5
   57bc3:	61                   	popa
   57bc4:	c3                   	ret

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
   57de5:	0f b7 35 6c 80 06 00 	movzx  esi,WORD PTR ds:0x6806c
   57dec:	6b f6 08             	imul   esi,esi,0x8
   57def:	81 c6 64 c3 05 00    	add    esi,0x5c364
   57df5:	8b 6e 04             	mov    ebp,DWORD PTR [esi+0x4]
   57df8:	83 c6 08             	add    esi,0x8
   57dfb:	81 fe a4 c3 05 00    	cmp    esi,0x5c3a4
   57e01:	0f 84 ae 00 00 00    	je     0x57eb5
   57e07:	8b 5e 04             	mov    ebx,DWORD PTR [esi+0x4]
   57e0a:	81 c3 80 00 00 00    	add    ebx,0x80
   57e10:	3b dd                	cmp    ebx,ebp
   57e12:	0f 8c 9d 00 00 00    	jl     0x57eb5
   57e18:	8b 5e 04             	mov    ebx,DWORD PTR [esi+0x4]
   57e1b:	83 c3 0a             	add    ebx,0xa
   57e1e:	3b dd                	cmp    ebx,ebp
   57e20:	0f 8f 87 00 00 00    	jg     0x57ead
   57e26:	66 83 3d 11 bc 05 00 	cmp    WORD PTR ds:0x5bc11,0x0
   57e2d:	00
   57e2e:	7c 7d                	jl     0x57ead
   57e30:	90                   	nop
   57e31:	90                   	nop
   57e32:	90                   	nop
   57e33:	90                   	nop
   57e34:	8b 1e                	mov    ebx,DWORD PTR [esi]
   57e36:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
   57e39:	03 05 f4 0f 03 00    	add    eax,DWORD PTR ds:0x30ff4
   57e3f:	05 a0 00 00 00       	add    eax,0xa0
   57e44:	83 e8 14             	sub    eax,0x14
   57e47:	83 f8 00             	cmp    eax,0x0
   57e4a:	7f 05                	jg     0x57e51
   57e4c:	b8 00 00 00 00       	mov    eax,0x0
   57e51:	3d 18 01 00 00       	cmp    eax,0x118
   57e56:	7c 05                	jl     0x57e5d
   57e58:	b8 18 01 00 00       	mov    eax,0x118
   57e5d:	8b f8                	mov    edi,eax
   57e5f:	81 c7 80 e3 00 00    	add    edi,0xe380
   57e65:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57e6b:	0f b7 83 b6 00 00 00 	movzx  eax,WORD PTR [ebx+0xb6]
   57e72:	6b c0 06             	imul   eax,eax,0x6
   57e75:	05 f1 70 04 00       	add    eax,0x470f1
   57e7a:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57e81:	46 01 00
   57e84:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57e8b:	00 00 00
   57e8e:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57e95:	00 00 00
   57e98:	e8 90 a2 fc ff       	call   0x2212d
   57e9d:	81 c7 0c 0a 00 00    	add    edi,0xa0c
   57ea3:	b8 ee 70 04 00       	mov    eax,0x470ee
   57ea8:	e8 80 a2 fc ff       	call   0x2212d
   57ead:	83 c6 08             	add    esi,0x8
   57eb0:	e9 46 ff ff ff       	jmp    0x57dfb
   57eb5:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000220a5 <.data+0x220a5>:
   220a5:	b9 30 30 30 30       	mov    ecx,0x30303030
   220aa:	be eb 42 01 00       	mov    esi,0x142eb
   220af:	89 0e                	mov    DWORD PTR [esi],ecx
   220b1:	89 4e 04             	mov    DWORD PTR [esi+0x4],ecx
   220b4:	89 4e 08             	mov    DWORD PTR [esi+0x8],ecx
   220b7:	89 4e 0c             	mov    DWORD PTR [esi+0xc],ecx
   220ba:	89 4e 10             	mov    DWORD PTR [esi+0x10],ecx
   220bd:	83 f8 00             	cmp    eax,0x0
   220c0:	7d 06                	jge    0x220c8
   220c2:	f7 d8                	neg    eax
   220c4:	c6 06 2d             	mov    BYTE PTR [esi],0x2d
   220c7:	46                   	inc    esi
   220c8:	03 f3                	add    esi,ebx
   220ca:	c6 06 ff             	mov    BYTE PTR [esi],0xff
   220cd:	4e                   	dec    esi
   220ce:	8b cb                	mov    ecx,ebx
   220d0:	bd 0a 00 00 00       	mov    ebp,0xa
   220d5:	99                   	cdq
   220d6:	f7 fd                	idiv   ebp
   220d8:	80 c2 30             	add    dl,0x30
   220db:	88 16                	mov    BYTE PTR [esi],dl
   220dd:	4e                   	dec    esi
   220de:	e2 f5                	loop   0x220d5
   220e0:	b8 eb 42 01 00       	mov    eax,0x142eb
   220e5:	e8 43 00 00 00       	call   0x2212d
   220ea:	c3                   	ret
	...
   220ff:	ff c7                	inc    edi
   22101:	05 f8 44 01 00       	add    eax,0x144f8
   22106:	6d                   	ins    DWORD PTR es:[edi],dx
   22107:	65 6c                	gs ins BYTE PTR es:[edi],dx
   22109:	00 60 be             	add    BYTE PTR [eax-0x42],ah
   2210c:	95                   	xchg   ebp,eax
   2210d:	44                   	inc    esp
   2210e:	01 00                	add    DWORD PTR [eax],eax
   22110:	b9 63 00 00 00       	mov    ecx,0x63
   22115:	33 c0                	xor    eax,eax
   22117:	ac                   	lods   al,BYTE PTR ds:[esi]
   22118:	bf 95 43 01 00       	mov    edi,0x14395
   2211d:	03 f8                	add    edi,eax
   2211f:	b8 63 00 00 00       	mov    eax,0x63
   22124:	2b c1                	sub    eax,ecx
   22126:	88 07                	mov    BYTE PTR [edi],al
   22128:	49                   	dec    ecx
   22129:	75 ec                	jne    0x22117
   2212b:	61                   	popa
   2212c:	c3                   	ret
   2212d:	81 3d f8 44 01 00 6d 	cmp    DWORD PTR ds:0x144f8,0x6c656d
   22134:	65 6c 00
   22137:	60                   	pusha
   22138:	57                   	push   edi
   22139:	50                   	push   eax
   2213a:	0f b6 00             	movzx  eax,BYTE PTR [eax]
   2213d:	05 95 43 01 00       	add    eax,0x14395
   22142:	0f b6 18             	movzx  ebx,BYTE PTR [eax]
   22145:	c1 e3 03             	shl    ebx,0x3
   22148:	03 1d 89 43 01 00    	add    ebx,DWORD PTR ds:0x14389
   2214e:	8b 15 91 43 01 00    	mov    edx,DWORD PTR ds:0x14391
   22154:	c1 e2 03             	shl    edx,0x3
   22157:	8b 33                	mov    esi,DWORD PTR [ebx]
   22159:	03 f2                	add    esi,edx
   2215b:	03 35 89 43 01 00    	add    esi,DWORD PTR ds:0x14389
   22161:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   22164:	03 da                	add    ebx,edx
   22166:	03 1d 89 43 01 00    	add    ebx,DWORD PTR ds:0x14389
   2216c:	ba 40 01 00 00       	mov    edx,0x140
   22171:	2b 15 8d 43 01 00    	sub    edx,DWORD PTR ds:0x1438d
   22177:	ff d3                	call   ebx
   22179:	58                   	pop    eax
   2217a:	40                   	inc    eax
   2217b:	5f                   	pop    edi
   2217c:	03 3d 8d 43 01 00    	add    edi,DWORD PTR ds:0x1438d
   22182:	80 38 00             	cmp    BYTE PTR [eax],0x0
   22185:	7f b1                	jg     0x22138
   22187:	61                   	popa
   22188:	c3                   	ret
