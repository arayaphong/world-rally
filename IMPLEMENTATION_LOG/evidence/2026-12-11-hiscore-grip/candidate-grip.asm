
build/hiscore/grip-final/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0015154e <hiscore_grip_start>:
  15154e:	55                                              	push   ebp
  15154f:	89 e5                                           	mov    ebp,esp
  151551:	57                                              	push   edi
  151552:	56                                              	push   esi
  151553:	53                                              	push   ebx
  151554:	83 ec 14                                        	sub    esp,0x14
  151557:	8b 7d 08                                        	mov    edi,DWORD PTR [ebp+0x8]
  15155a:	8d 97 b9 1c 02 00                               	lea    edx,[edi+0x21cb9]
  151560:	b8 02 3d 00 00                                  	mov    eax,0x3d02
  151565:	31 db                                           	xor    ebx,ebx
  151567:	89 d9                                           	mov    ecx,ebx
  151569:	cd 21                                           	int    0x21
  15156b:	0f b7 c0                                        	movzx  eax,ax
  15156e:	89 45 ec                                        	mov    DWORD PTR [ebp-0x14],eax
  151571:	73 0f                                           	jae    151582 <hiscore_grip_start+0x34>
  151573:	85 c0                                           	test   eax,eax
  151575:	74 0b                                           	je     151582 <hiscore_grip_start+0x34>
  151577:	8b 45 0c                                        	mov    eax,DWORD PTR [ebp+0xc]
  15157a:	c6 00 00                                        	mov    BYTE PTR [eax],0x0
  15157d:	e9 92 01 00 00                                  	jmp    151714 <hiscore_grip_start+0x1c6>
  151582:	8b 87 91 04 00 00                               	mov    eax,DWORD PTR [edi+0x491]
  151588:	89 45 e8                                        	mov    DWORD PTR [ebp-0x18],eax
  15158b:	8b 5d ec                                        	mov    ebx,DWORD PTR [ebp-0x14]
  15158e:	b9 ff ff 00 00                                  	mov    ecx,0xffff
  151593:	89 c2                                           	mov    edx,eax
  151595:	b8 00 3f 00 00                                  	mov    eax,0x3f00
  15159a:	cd 21                                           	int    0x21
  15159c:	89 c6                                           	mov    esi,eax
  15159e:	0f 92 c0                                        	setb   al
  1515a1:	0f b6 c0                                        	movzx  eax,al
  1515a4:	89 45 e0                                        	mov    DWORD PTR [ebp-0x20],eax
  1515a7:	73 13                                           	jae    1515bc <hiscore_grip_start+0x6e>
  1515a9:	b8 00 3e 00 00                                  	mov    eax,0x3e00
  1515ae:	8b 5d ec                                        	mov    ebx,DWORD PTR [ebp-0x14]
  1515b1:	31 c9                                           	xor    ecx,ecx
  1515b3:	89 ca                                           	mov    edx,ecx
  1515b5:	cd 21                                           	int    0x21
  1515b7:	e9 58 01 00 00                                  	jmp    151714 <hiscore_grip_start+0x1c6>
  1515bc:	0f b7 c6                                        	movzx  eax,si
  1515bf:	89 45 e4                                        	mov    DWORD PTR [ebp-0x1c],eax
  1515c2:	3d ff ff 00 00                                  	cmp    eax,0xffff
  1515c7:	75 44                                           	jne    15160d <hiscore_grip_start+0xbf>
  1515c9:	8d 55 f3                                        	lea    edx,[ebp-0xd]
  1515cc:	b8 00 3f 00 00                                  	mov    eax,0x3f00
  1515d1:	8b 5d ec                                        	mov    ebx,DWORD PTR [ebp-0x14]
  1515d4:	b9 01 00 00 00                                  	mov    ecx,0x1
  1515d9:	cd 21                                           	int    0x21
  1515db:	0f 92 c1                                        	setb   cl
  1515de:	0f b6 c9                                        	movzx  ecx,cl
  1515e1:	0f b7 f0                                        	movzx  esi,ax
  1515e4:	85 c9                                           	test   ecx,ecx
  1515e6:	74 0f                                           	je     1515f7 <hiscore_grip_start+0xa9>
  1515e8:	f7 de                                           	neg    esi
  1515ea:	b8 00 3e 00 00                                  	mov    eax,0x3e00
  1515ef:	8b 5d ec                                        	mov    ebx,DWORD PTR [ebp-0x14]
  1515f2:	8b 4d e0                                        	mov    ecx,DWORD PTR [ebp-0x20]
  1515f5:	eb 08                                           	jmp    1515ff <hiscore_grip_start+0xb1>
  1515f7:	b8 00 3e 00 00                                  	mov    eax,0x3e00
  1515fc:	8b 5d ec                                        	mov    ebx,DWORD PTR [ebp-0x14]
  1515ff:	89 ca                                           	mov    edx,ecx
  151601:	cd 21                                           	int    0x21
  151603:	85 f6                                           	test   esi,esi
  151605:	0f 85 09 01 00 00                               	jne    151714 <hiscore_grip_start+0x1c6>
  15160b:	eb 1b                                           	jmp    151628 <hiscore_grip_start+0xda>
  15160d:	b8 00 3e 00 00                                  	mov    eax,0x3e00
  151612:	8b 5d ec                                        	mov    ebx,DWORD PTR [ebp-0x14]
  151615:	8b 4d e0                                        	mov    ecx,DWORD PTR [ebp-0x20]
  151618:	89 ca                                           	mov    edx,ecx
  15161a:	cd 21                                           	int    0x21
  15161c:	81 e6 f0 ff 00 00                               	and    esi,0xfff0
  151622:	0f 84 ec 00 00 00                               	je     151714 <hiscore_grip_start+0x1c6>
  151628:	8b 45 e4                                        	mov    eax,DWORD PTR [ebp-0x1c]
  15162b:	89 87 c4 1c 02 00                               	mov    DWORD PTR [edi+0x21cc4],eax
  151631:	8b 45 e8                                        	mov    eax,DWORD PTR [ebp-0x18]
  151634:	89 87 c8 1c 02 00                               	mov    DWORD PTR [edi+0x21cc8],eax
  15163a:	ff 75 e4                                        	push   DWORD PTR [ebp-0x1c]
  15163d:	50                                              	push   eax
  15163e:	e8 40 e2 ff ff                                  	call   14f883 <hiscore_grip_attach>
  151643:	5a                                              	pop    edx
  151644:	59                                              	pop    ecx
  151645:	85 c0                                           	test   eax,eax
  151647:	0f 84 c7 00 00 00                               	je     151714 <hiscore_grip_start+0x1c6>
  15164d:	8d 9f af 1c 02 00                               	lea    ebx,[edi+0x21caf]
  151653:	6a 00                                           	push   0x0
  151655:	6a 00                                           	push   0x0
  151657:	68 a1 84 00 00                                  	push   0x84a1
  15165c:	53                                              	push   ebx
  15165d:	e8 3d e2 ff ff                                  	call   14f89f <hiscore_grip_call>
  151662:	83 c4 10                                        	add    esp,0x10
  151665:	66 48                                           	dec    ax
  151667:	74 0a                                           	je     151673 <hiscore_grip_start+0x125>
  151669:	e8 29 e2 ff ff                                  	call   14f897 <hiscore_grip_detach>
  15166e:	e9 a1 00 00 00                                  	jmp    151714 <hiscore_grip_start+0x1c6>
  151673:	6a 00                                           	push   0x0
  151675:	6a 00                                           	push   0x0
  151677:	68 b0 84 00 00                                  	push   0x84b0
  15167c:	53                                              	push   ebx
  15167d:	e8 1d e2 ff ff                                  	call   14f89f <hiscore_grip_call>
  151682:	89 87 f4 1c 02 00                               	mov    DWORD PTR [edi+0x21cf4],eax
  151688:	83 c4 10                                        	add    esp,0x10
  15168b:	a8 02                                           	test   al,0x2
  15168d:	75 15                                           	jne    1516a4 <hiscore_grip_start+0x156>
  15168f:	a8 04                                           	test   al,0x4
  151691:	75 18                                           	jne    1516ab <hiscore_grip_start+0x15d>
  151693:	a8 08                                           	test   al,0x8
  151695:	75 1b                                           	jne    1516b2 <hiscore_grip_start+0x164>
  151697:	a8 10                                           	test   al,0x10
  151699:	75 1e                                           	jne    1516b9 <hiscore_grip_start+0x16b>
  15169b:	c6 87 f8 1c 02 00 ff                            	mov    BYTE PTR [edi+0x21cf8],0xff
  1516a2:	eb 66                                           	jmp    15170a <hiscore_grip_start+0x1bc>
  1516a4:	b8 01 00 00 00                                  	mov    eax,0x1
  1516a9:	eb 13                                           	jmp    1516be <hiscore_grip_start+0x170>
  1516ab:	b8 02 00 00 00                                  	mov    eax,0x2
  1516b0:	eb 0c                                           	jmp    1516be <hiscore_grip_start+0x170>
  1516b2:	b8 03 00 00 00                                  	mov    eax,0x3
  1516b7:	eb 05                                           	jmp    1516be <hiscore_grip_start+0x170>
  1516b9:	b8 04 00 00 00                                  	mov    eax,0x4
  1516be:	88 87 f8 1c 02 00                               	mov    BYTE PTR [edi+0x21cf8],al
  1516c4:	6a 00                                           	push   0x0
  1516c6:	c1 e0 08                                        	shl    eax,0x8
  1516c9:	83 c8 02                                        	or     eax,0x2
  1516cc:	50                                              	push   eax
  1516cd:	68 b4 84 00 00                                  	push   0x84b4
  1516d2:	53                                              	push   ebx
  1516d3:	e8 c7 e1 ff ff                                  	call   14f89f <hiscore_grip_call>
  1516d8:	0f b7 d0                                        	movzx  edx,ax
  1516db:	89 d0                                           	mov    eax,edx
  1516dd:	d1 e8                                           	shr    eax,1
  1516df:	89 d1                                           	mov    ecx,edx
  1516e1:	c1 e9 02                                        	shr    ecx,0x2
  1516e4:	89 97 e0 1c 02 00                               	mov    DWORD PTR [edi+0x21ce0],edx
  1516ea:	8d 14 08                                        	lea    edx,[eax+ecx*1]
  1516ed:	89 97 e4 1c 02 00                               	mov    DWORD PTR [edi+0x21ce4],edx
  1516f3:	29 c8                                           	sub    eax,ecx
  1516f5:	89 87 e8 1c 02 00                               	mov    DWORD PTR [edi+0x21ce8],eax
  1516fb:	89 87 ec 1c 02 00                               	mov    DWORD PTR [edi+0x21cec],eax
  151701:	89 97 f0 1c 02 00                               	mov    DWORD PTR [edi+0x21cf0],edx
  151707:	83 c4 10                                        	add    esp,0x10
  15170a:	c7 87 cc 1c 02 00 01 00 00 00                   	mov    DWORD PTR [edi+0x21ccc],0x1
  151714:	8d 65 f4                                        	lea    esp,[ebp-0xc]
  151717:	5b                                              	pop    ebx
  151718:	5e                                              	pop    esi
  151719:	5f                                              	pop    edi
  15171a:	5d                                              	pop    ebp
  15171b:	c3                                              	ret

build/hiscore/grip-final/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0015171c <hiscore_grip_stop>:
  15171c:	55                                              	push   ebp
  15171d:	89 e5                                           	mov    ebp,esp
  15171f:	53                                              	push   ebx
  151720:	8b 5d 08                                        	mov    ebx,DWORD PTR [ebp+0x8]
  151723:	83 bb cc 1c 02 00 00                            	cmp    DWORD PTR [ebx+0x21ccc],0x0
  15172a:	74 25                                           	je     151751 <hiscore_grip_stop+0x35>
  15172c:	6a 00                                           	push   0x0
  15172e:	6a 00                                           	push   0x0
  151730:	68 a2 84 00 00                                  	push   0x84a2
  151735:	8d 83 af 1c 02 00                               	lea    eax,[ebx+0x21caf]
  15173b:	50                                              	push   eax
  15173c:	e8 5e e1 ff ff                                  	call   14f89f <hiscore_grip_call>
  151741:	e8 51 e1 ff ff                                  	call   14f897 <hiscore_grip_detach>
  151746:	31 c0                                           	xor    eax,eax
  151748:	89 83 cc 1c 02 00                               	mov    DWORD PTR [ebx+0x21ccc],eax
  15174e:	83 c4 10                                        	add    esp,0x10
  151751:	8b 5d fc                                        	mov    ebx,DWORD PTR [ebp-0x4]
  151754:	c9                                              	leave
  151755:	c3                                              	ret

build/hiscore/grip-final/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f89f <hiscore_grip_call>:
  14f89f:	60                                              	pusha
  14f8a0:	8b 74 24 24                                     	mov    esi,DWORD PTR [esp+0x24]
  14f8a4:	8b 44 24 28                                     	mov    eax,DWORD PTR [esp+0x28]
  14f8a8:	8b 5c 24 2c                                     	mov    ebx,DWORD PTR [esp+0x2c]
  14f8ac:	8b 4c 24 30                                     	mov    ecx,DWORD PTR [esp+0x30]
  14f8b0:	31 d2                                           	xor    edx,edx
  14f8b2:	1e                                              	push   ds
  14f8b3:	06                                              	push   es
  14f8b4:	ff 1e                                           	call   FWORD PTR [esi]
  14f8b6:	07                                              	pop    es
  14f8b7:	1f                                              	pop    ds
  14f8b8:	fc                                              	cld
  14f8b9:	89 44 24 1c                                     	mov    DWORD PTR [esp+0x1c],eax
  14f8bd:	61                                              	popa
  14f8be:	c3                                              	ret

build/hiscore/grip-final/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00151756 <hiscore_grip_poll>:
  151756:	55                                              	push   ebp
  151757:	89 e5                                           	mov    ebp,esp
  151759:	57                                              	push   edi
  15175a:	56                                              	push   esi
  15175b:	53                                              	push   ebx
  15175c:	83 ec 08                                        	sub    esp,0x8
  15175f:	8b 5d 08                                        	mov    ebx,DWORD PTR [ebp+0x8]
  151762:	0f b6 b3 f8 1c 02 00                            	movzx  esi,BYTE PTR [ebx+0x21cf8]
  151769:	83 bb cc 1c 02 00 00                            	cmp    DWORD PTR [ebx+0x21ccc],0x0
  151770:	0f 84 3c 01 00 00                               	je     1518b2 <hiscore_grip_poll+0x15c>
  151776:	81 fe ff 00 00 00                               	cmp    esi,0xff
  15177c:	0f 84 30 01 00 00                               	je     1518b2 <hiscore_grip_poll+0x15c>
  151782:	8d bb af 1c 02 00                               	lea    edi,[ebx+0x21caf]
  151788:	6a 00                                           	push   0x0
  15178a:	6a 00                                           	push   0x0
  15178c:	68 a0 84 00 00                                  	push   0x84a0
  151791:	57                                              	push   edi
  151792:	e8 08 e1 ff ff                                  	call   14f89f <hiscore_grip_call>
  151797:	c1 e6 08                                        	shl    esi,0x8
  15179a:	6a 07                                           	push   0x7
  15179c:	89 f0                                           	mov    eax,esi
  15179e:	89 75 f0                                        	mov    DWORD PTR [ebp-0x10],esi
  1517a1:	83 c8 01                                        	or     eax,0x1
  1517a4:	50                                              	push   eax
  1517a5:	68 c1 84 00 00                                  	push   0x84c1
  1517aa:	57                                              	push   edi
  1517ab:	e8 ef e0 ff ff                                  	call   14f89f <hiscore_grip_call>
  1517b0:	89 c6                                           	mov    esi,eax
  1517b2:	8b 4d f0                                        	mov    ecx,DWORD PTR [ebp-0x10]
  1517b5:	83 c9 02                                        	or     ecx,0x2
  1517b8:	83 c4 20                                        	add    esp,0x20
  1517bb:	6a 00                                           	push   0x0
  1517bd:	51                                              	push   ecx
  1517be:	89 4d ec                                        	mov    DWORD PTR [ebp-0x14],ecx
  1517c1:	68 c0 84 00 00                                  	push   0x84c0
  1517c6:	57                                              	push   edi
  1517c7:	e8 d3 e0 ff ff                                  	call   14f89f <hiscore_grip_call>
  1517cc:	0f b7 d0                                        	movzx  edx,ax
  1517cf:	89 55 f0                                        	mov    DWORD PTR [ebp-0x10],edx
  1517d2:	68 00 01 00 00                                  	push   0x100
  1517d7:	8b 4d ec                                        	mov    ecx,DWORD PTR [ebp-0x14]
  1517da:	51                                              	push   ecx
  1517db:	68 c0 84 00 00                                  	push   0x84c0
  1517e0:	57                                              	push   edi
  1517e1:	e8 b9 e0 ff ff                                  	call   14f89f <hiscore_grip_call>
  1517e6:	0f b7 c0                                        	movzx  eax,ax
  1517e9:	89 b3 d0 1c 02 00                               	mov    DWORD PTR [ebx+0x21cd0],esi
  1517ef:	8b 55 f0                                        	mov    edx,DWORD PTR [ebp-0x10]
  1517f2:	89 93 d8 1c 02 00                               	mov    DWORD PTR [ebx+0x21cd8],edx
  1517f8:	89 83 dc 1c 02 00                               	mov    DWORD PTR [ebx+0x21cdc],eax
  1517fe:	83 c4 20                                        	add    esp,0x20
  151801:	31 c9                                           	xor    ecx,ecx
  151803:	39 93 ec 1c 02 00                               	cmp    DWORD PTR [ebx+0x21cec],edx
  151809:	0f 9f c1                                        	setg   cl
  15180c:	39 93 f0 1c 02 00                               	cmp    DWORD PTR [ebx+0x21cf0],edx
  151812:	0f 9c c2                                        	setl   dl
  151815:	0f b6 d2                                        	movzx  edx,dl
  151818:	89 d7                                           	mov    edi,edx
  15181a:	31 d2                                           	xor    edx,edx
  15181c:	39 83 e4 1c 02 00                               	cmp    DWORD PTR [ebx+0x21ce4],eax
  151822:	0f 9c c2                                        	setl   dl
  151825:	89 55 f0                                        	mov    DWORD PTR [ebp-0x10],edx
  151828:	39 83 e8 1c 02 00                               	cmp    DWORD PTR [ebx+0x21ce8],eax
  15182e:	0f 9f c0                                        	setg   al
  151831:	0f b6 c0                                        	movzx  eax,al
  151834:	89 45 ec                                        	mov    DWORD PTR [ebp-0x14],eax
  151837:	89 c8                                           	mov    eax,ecx
  151839:	c1 e0 08                                        	shl    eax,0x8
  15183c:	89 fa                                           	mov    edx,edi
  15183e:	c1 e2 09                                        	shl    edx,0x9
  151841:	09 d0                                           	or     eax,edx
  151843:	89 f2                                           	mov    edx,esi
  151845:	80 e6 f0                                        	and    dh,0xf0
  151848:	09 d0                                           	or     eax,edx
  15184a:	8b 55 f0                                        	mov    edx,DWORD PTR [ebp-0x10]
  15184d:	c1 e2 0a                                        	shl    edx,0xa
  151850:	09 d0                                           	or     eax,edx
  151852:	8b 55 ec                                        	mov    edx,DWORD PTR [ebp-0x14]
  151855:	c1 e2 0b                                        	shl    edx,0xb
  151858:	09 d0                                           	or     eax,edx
  15185a:	89 83 d4 1c 02 00                               	mov    DWORD PTR [ebx+0x21cd4],eax
  151860:	ba 02 00 00 00                                  	mov    edx,0x2
  151865:	89 d8                                           	mov    eax,ebx
  151867:	e8 bc fc ff ff                                  	call   151528 <map_key>
  15186c:	89 f9                                           	mov    ecx,edi
  15186e:	ba 03 00 00 00                                  	mov    edx,0x3
  151873:	89 d8                                           	mov    eax,ebx
  151875:	e8 ae fc ff ff                                  	call   151528 <map_key>
  15187a:	8b 4d f0                                        	mov    ecx,DWORD PTR [ebp-0x10]
  15187d:	31 d2                                           	xor    edx,edx
  15187f:	89 d8                                           	mov    eax,ebx
  151881:	e8 a2 fc ff ff                                  	call   151528 <map_key>
  151886:	8b 4d ec                                        	mov    ecx,DWORD PTR [ebp-0x14]
  151889:	ba 01 00 00 00                                  	mov    edx,0x1
  15188e:	89 d8                                           	mov    eax,ebx
  151890:	e8 93 fc ff ff                                  	call   151528 <map_key>
  151895:	31 ff                                           	xor    edi,edi
  151897:	89 f0                                           	mov    eax,esi
  151899:	89 f9                                           	mov    ecx,edi
  15189b:	d3 e8                                           	shr    eax,cl
  15189d:	89 c1                                           	mov    ecx,eax
  15189f:	83 e1 01                                        	and    ecx,0x1
  1518a2:	8d 57 04                                        	lea    edx,[edi+0x4]
  1518a5:	89 d8                                           	mov    eax,ebx
  1518a7:	e8 7c fc ff ff                                  	call   151528 <map_key>
  1518ac:	47                                              	inc    edi
  1518ad:	83 ff 08                                        	cmp    edi,0x8
  1518b0:	75 e5                                           	jne    151897 <hiscore_grip_poll+0x141>
  1518b2:	8d 65 f4                                        	lea    esp,[ebp-0xc]
  1518b5:	5b                                              	pop    ebx
  1518b6:	5e                                              	pop    esi
  1518b7:	5f                                              	pop    edi
  1518b8:	5d                                              	pop    ebp
  1518b9:	c3                                              	ret
