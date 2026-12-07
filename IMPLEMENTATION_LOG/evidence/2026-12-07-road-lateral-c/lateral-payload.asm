
build/road/phase-1-3-9/lateral-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019c510 <road_lateral_abi>:
  19c510:	60                   	pusha
  19c511:	89 e1                	mov    ecx,esp
  19c513:	e8 00 00 00 00       	call   19c518 <road_lateral_abi+0x8>
  19c518:	58                   	pop    eax
  19c519:	2d 18 c5 19 00       	sub    eax,0x19c518
  19c51e:	51                   	push   ecx
  19c51f:	50                   	push   eax
  19c520:	56                   	push   esi
  19c521:	e8 09 00 00 00       	call   19c52f <road_lateral_update>
  19c526:	83 c4 0c             	add    esp,0xc
  19c529:	61                   	popa
  19c52a:	e9 8e 58 eb ff       	jmp    51dbd <road_lateral_resume>

0019c52f <road_lateral_update>:
  19c52f:	55                   	push   ebp
  19c530:	89 e5                	mov    ebp,esp
  19c532:	57                   	push   edi
  19c533:	56                   	push   esi
  19c534:	53                   	push   ebx
  19c535:	83 ec 18             	sub    esp,0x18
  19c538:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19c53b:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  19c53e:	8b 9f 00 42 01 00    	mov    ebx,DWORD PTR [edi+0x14200]
  19c544:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c547:	f6 40 08 02          	test   BYTE PTR [eax+0x8],0x2
  19c54b:	74 5b                	je     19c5a8 <road_lateral_update+0x79>
  19c54d:	8b 71 4c             	mov    esi,DWORD PTR [ecx+0x4c]
  19c550:	89 b4 9f 28 10 03 00 	mov    DWORD PTR [edi+ebx*4+0x31028],esi
  19c557:	89 f2                	mov    edx,esi
  19c559:	2b 94 9f 24 10 03 00 	sub    edx,DWORD PTR [edi+ebx*4+0x31024]
  19c560:	89 d0                	mov    eax,edx
  19c562:	99                   	cdq
  19c563:	f7 fb                	idiv   ebx
  19c565:	89 da                	mov    edx,ebx
  19c567:	83 fa 01             	cmp    edx,0x1
  19c56a:	76 0c                	jbe    19c578 <road_lateral_update+0x49>
  19c56c:	29 c6                	sub    esi,eax
  19c56e:	89 b4 97 24 10 03 00 	mov    DWORD PTR [edi+edx*4+0x31024],esi
  19c575:	4a                   	dec    edx
  19c576:	eb ef                	jmp    19c567 <road_lateral_update+0x38>
  19c578:	0f b6 87 cf 81 04 00 	movzx  eax,BYTE PTR [edi+0x481cf]
  19c57f:	0f af 87 fc 0f 03 00 	imul   eax,DWORD PTR [edi+0x30ffc]
  19c586:	6b c0 0c             	imul   eax,eax,0xc
  19c589:	01 87 ec 0f 03 00    	add    DWORD PTR [edi+0x30fec],eax
  19c58f:	8d 14 9f             	lea    edx,[edi+ebx*4]
  19c592:	31 c0                	xor    eax,eax
  19c594:	8b b4 82 fc 0f 03 00 	mov    esi,DWORD PTR [edx+eax*4+0x30ffc]
  19c59b:	89 b4 87 fc 0f 03 00 	mov    DWORD PTR [edi+eax*4+0x30ffc],esi
  19c5a2:	40                   	inc    eax
  19c5a3:	83 f8 0c             	cmp    eax,0xc
  19c5a6:	75 ec                	jne    19c594 <road_lateral_update+0x65>
  19c5a8:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c5ab:	8b 40 08             	mov    eax,DWORD PTR [eax+0x8]
  19c5ae:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19c5b1:	a8 01                	test   al,0x1
  19c5b3:	74 28                	je     19c5dd <road_lateral_update+0xae>
  19c5b5:	8b 81 8c 00 00 00    	mov    eax,DWORD PTR [ecx+0x8c]
  19c5bb:	03 41 74             	add    eax,DWORD PTR [ecx+0x74]
  19c5be:	03 41 4c             	add    eax,DWORD PTR [ecx+0x4c]
  19c5c1:	0f af c3             	imul   eax,ebx
  19c5c4:	89 c2                	mov    edx,eax
  19c5c6:	c1 e2 10             	shl    edx,0x10
  19c5c9:	31 db                	xor    ebx,ebx
  19c5cb:	03 51 48             	add    edx,DWORD PTR [ecx+0x48]
  19c5ce:	0f 92 c3             	setb   bl
  19c5d1:	89 51 48             	mov    DWORD PTR [ecx+0x48],edx
  19c5d4:	c1 f8 10             	sar    eax,0x10
  19c5d7:	80 c3 ff             	add    bl,0xff
  19c5da:	11 41 44             	adc    DWORD PTR [ecx+0x44],eax
  19c5dd:	8d 87 fe 84 06 00    	lea    eax,[edi+0x684fe]
  19c5e3:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19c5e6:	8b 87 f6 84 06 00    	mov    eax,DWORD PTR [edi+0x684f6]
  19c5ec:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19c5ef:	8b 19                	mov    ebx,DWORD PTR [ecx]
  19c5f1:	8b 41 24             	mov    eax,DWORD PTR [ecx+0x24]
  19c5f4:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19c5f7:	39 d8                	cmp    eax,ebx
  19c5f9:	7d 14                	jge    19c60f <road_lateral_update+0xe0>
  19c5fb:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19c5fe:	2b 45 f0             	sub    eax,DWORD PTR [ebp-0x10]
  19c601:	be 0e 00 00 00       	mov    esi,0xe
  19c606:	99                   	cdq
  19c607:	f7 fe                	idiv   esi
  19c609:	c1 e0 06             	shl    eax,0x6
  19c60c:	01 45 ec             	add    DWORD PTR [ebp-0x14],eax
  19c60f:	8b 75 ec             	mov    esi,DWORD PTR [ebp-0x14]
  19c612:	29 de                	sub    esi,ebx
  19c614:	89 da                	mov    edx,ebx
  19c616:	c1 ea 06             	shr    edx,0x6
  19c619:	6b d2 0e             	imul   edx,edx,0xe
  19c61c:	03 55 f0             	add    edx,DWORD PTR [ebp-0x10]
  19c61f:	f7 d3                	not    ebx
  19c621:	83 e3 63             	and    ebx,0x63
  19c624:	8d 43 01             	lea    eax,[ebx+0x1]
  19c627:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19c62a:	31 c0                	xor    eax,eax
  19c62c:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19c62f:	66 8b 42 0a          	mov    ax,WORD PTR [edx+0xa]
  19c633:	66 c1 f8 02          	sar    ax,0x2
  19c637:	98                   	cwde
  19c638:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19c63b:	83 c2 0e             	add    edx,0xe
  19c63e:	39 75 ec             	cmp    DWORD PTR [ebp-0x14],esi
  19c641:	7d 4a                	jge    19c68d <road_lateral_update+0x15e>
  19c643:	2b 75 ec             	sub    esi,DWORD PTR [ebp-0x14]
  19c646:	39 55 e8             	cmp    DWORD PTR [ebp-0x18],edx
  19c649:	75 03                	jne    19c64e <road_lateral_update+0x11f>
  19c64b:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19c64e:	66 8b 42 0a          	mov    ax,WORD PTR [edx+0xa]
  19c652:	66 c1 f8 02          	sar    ax,0x2
  19c656:	98                   	cwde
  19c657:	8b 5d e4             	mov    ebx,DWORD PTR [ebp-0x1c]
  19c65a:	29 c3                	sub    ebx,eax
  19c65c:	89 d8                	mov    eax,ebx
  19c65e:	81 fb 9f 05 00 00    	cmp    ebx,0x59f
  19c664:	7e 07                	jle    19c66d <road_lateral_update+0x13e>
  19c666:	2d 40 0b 00 00       	sub    eax,0xb40
  19c66b:	eb 0d                	jmp    19c67a <road_lateral_update+0x14b>
  19c66d:	81 fb 61 fa ff ff    	cmp    ebx,0xfffffa61
  19c673:	7d 05                	jge    19c67a <road_lateral_update+0x14b>
  19c675:	05 40 0b 00 00       	add    eax,0xb40
  19c67a:	0f af 45 ec          	imul   eax,DWORD PTR [ebp-0x14]
  19c67e:	c1 e0 0a             	shl    eax,0xa
  19c681:	01 45 dc             	add    DWORD PTR [ebp-0x24],eax
  19c684:	c7 45 ec 40 00 00 00 	mov    DWORD PTR [ebp-0x14],0x40
  19c68b:	eb a2                	jmp    19c62f <road_lateral_update+0x100>
  19c68d:	f7 d8                	neg    eax
  19c68f:	89 c3                	mov    ebx,eax
  19c691:	39 55 e8             	cmp    DWORD PTR [ebp-0x18],edx
  19c694:	74 03                	je     19c699 <road_lateral_update+0x16a>
  19c696:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19c699:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19c69c:	66 8b 40 0a          	mov    ax,WORD PTR [eax+0xa]
  19c6a0:	66 89 45 ec          	mov    WORD PTR [ebp-0x14],ax
  19c6a4:	89 c2                	mov    edx,eax
  19c6a6:	66 c1 fa 02          	sar    dx,0x2
  19c6aa:	0f bf d2             	movsx  edx,dx
  19c6ad:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19c6b0:	29 d0                	sub    eax,edx
  19c6b2:	3d 9f 05 00 00       	cmp    eax,0x59f
  19c6b7:	7e 07                	jle    19c6c0 <road_lateral_update+0x191>
  19c6b9:	2d 40 0b 00 00       	sub    eax,0xb40
  19c6be:	eb 0c                	jmp    19c6cc <road_lateral_update+0x19d>
  19c6c0:	3d 61 fa ff ff       	cmp    eax,0xfffffa61
  19c6c5:	7d 05                	jge    19c6cc <road_lateral_update+0x19d>
  19c6c7:	05 40 0b 00 00       	add    eax,0xb40
  19c6cc:	8b 55 10             	mov    edx,DWORD PTR [ebp+0x10]
  19c6cf:	89 5a 10             	mov    DWORD PTR [edx+0x10],ebx
  19c6d2:	0f af c6             	imul   eax,esi
  19c6d5:	c1 e0 0a             	shl    eax,0xa
  19c6d8:	8b 55 dc             	mov    edx,DWORD PTR [ebp-0x24]
  19c6db:	01 c2                	add    edx,eax
  19c6dd:	89 51 10             	mov    DWORD PTR [ecx+0x10],edx
  19c6e0:	8b 5d 10             	mov    ebx,DWORD PTR [ebp+0x10]
  19c6e3:	89 43 1c             	mov    DWORD PTR [ebx+0x1c],eax
  19c6e6:	89 73 18             	mov    DWORD PTR [ebx+0x18],esi
  19c6e9:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19c6ec:	89 33                	mov    DWORD PTR [ebx],esi
  19c6ee:	f6 81 cc 00 00 00 01 	test   BYTE PTR [ecx+0xcc],0x1
  19c6f5:	74 25                	je     19c71c <road_lateral_update+0x1ed>
  19c6f7:	89 d0                	mov    eax,edx
  19c6f9:	c1 e0 10             	shl    eax,0x10
  19c6fc:	8b 59 48             	mov    ebx,DWORD PTR [ecx+0x48]
  19c6ff:	89 de                	mov    esi,ebx
  19c701:	29 c6                	sub    esi,eax
  19c703:	89 71 48             	mov    DWORD PTR [ecx+0x48],esi
  19c706:	39 c3                	cmp    ebx,eax
  19c708:	0f 92 c3             	setb   bl
  19c70b:	0f b6 db             	movzx  ebx,bl
  19c70e:	c1 fa 10             	sar    edx,0x10
  19c711:	01 d3                	add    ebx,edx
  19c713:	29 59 44             	sub    DWORD PTR [ecx+0x44],ebx
  19c716:	8b 75 10             	mov    esi,DWORD PTR [ebp+0x10]
  19c719:	89 46 1c             	mov    DWORD PTR [esi+0x1c],eax
  19c71c:	8b 41 44             	mov    eax,DWORD PTR [ecx+0x44]
  19c71f:	8d 90 1f 03 00 00    	lea    edx,[eax+0x31f]
  19c725:	81 fa 3e 06 00 00    	cmp    edx,0x63e
  19c72b:	76 15                	jbe    19c742 <road_lateral_update+0x213>
  19c72d:	c1 f8 1f             	sar    eax,0x1f
  19c730:	25 c0 f9 ff ff       	and    eax,0xfffff9c0
  19c735:	05 20 03 00 00       	add    eax,0x320
  19c73a:	89 41 44             	mov    DWORD PTR [ecx+0x44],eax
  19c73d:	31 f6                	xor    esi,esi
  19c73f:	89 71 48             	mov    DWORD PTR [ecx+0x48],esi
  19c742:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c745:	c7 40 14 20 03 00 00 	mov    DWORD PTR [eax+0x14],0x320
  19c74c:	f6 45 e0 02          	test   BYTE PTR [ebp-0x20],0x2
  19c750:	74 2f                	je     19c781 <road_lateral_update+0x252>
  19c752:	8b 51 44             	mov    edx,DWORD PTR [ecx+0x44]
  19c755:	f7 da                	neg    edx
  19c757:	8b 8f f4 0f 03 00    	mov    ecx,DWORD PTR [edi+0x30ff4]
  19c75d:	89 d0                	mov    eax,edx
  19c75f:	29 c8                	sub    eax,ecx
  19c761:	d1 f8                	sar    eax,1
  19c763:	01 c1                	add    ecx,eax
  19c765:	89 8f f4 0f 03 00    	mov    DWORD PTR [edi+0x30ff4],ecx
  19c76b:	31 c9                	xor    ecx,ecx
  19c76d:	89 8f e0 0f 03 00    	mov    DWORD PTR [edi+0x30fe0],ecx
  19c773:	8b 7d 10             	mov    edi,DWORD PTR [ebp+0x10]
  19c776:	89 57 1c             	mov    DWORD PTR [edi+0x1c],edx
  19c779:	89 47 10             	mov    DWORD PTR [edi+0x10],eax
  19c77c:	31 db                	xor    ebx,ebx
  19c77e:	89 5f 18             	mov    DWORD PTR [edi+0x18],ebx
  19c781:	83 c4 18             	add    esp,0x18
  19c784:	5b                   	pop    ebx
  19c785:	5e                   	pop    esi
  19c786:	5f                   	pop    edi
  19c787:	5d                   	pop    ebp
  19c788:	c3                   	ret
