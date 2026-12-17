   24ca1:	8a 06                	mov    al,BYTE PTR [esi]
   24ca3:	03 cb                	add    ecx,ebx
   24ca5:	13 f2                	adc    esi,edx
   24ca7:	8a 26                	mov    ah,BYTE PTR [esi]
   24ca9:	03 cb                	add    ecx,ebx
   24cab:	13 f2                	adc    esi,edx
   24cad:	66 ab                	stos   WORD PTR es:[edi],ax
   24caf:	0e                   	push   cs
   24cb0:	00 00                	add    BYTE PTR [eax],al
   24cb2:	00 8a 06 03 f3 aa    	add    BYTE PTR [edx-0x550cfcfa],cl
   24cb8:	8a 06                	mov    al,BYTE PTR [esi]
   24cba:	03 f2                	add    esi,edx
   24cbc:	aa                   	stos   BYTE PTR es:[edi],al
   24cbd:	8a 06                	mov    al,BYTE PTR [esi]
   24cbf:	03 f3                	add    esi,ebx
   24cc1:	8a 06                	mov    al,BYTE PTR [esi]
   24cc3:	03 f2                	add    esi,edx
   24cc5:	8a 26                	mov    ah,BYTE PTR [esi]
   24cc7:	03 f3                	add    esi,ebx
   24cc9:	66 ab                	stos   WORD PTR es:[edi],ax
   24ccb:	8a 26                	mov    ah,BYTE PTR [esi]
   24ccd:	03 f2                	add    esi,edx
   24ccf:	66 ab                	stos   WORD PTR es:[edi],ax
   24cd1:	90                   	nop
   25452:	60                   	pusha
   25453:	8b cd                	mov    ecx,ebp
   25455:	8b ef                	mov    ebp,edi
   25457:	bf d1 4c 02 00       	mov    edi,0x24cd1
   2545c:	8b d8                	mov    ebx,eax
   2545e:	c1 e3 10             	shl    ebx,0x10
   25461:	8b c2                	mov    eax,edx
   25463:	c1 e0 10             	shl    eax,0x10
   25466:	0f ba e5 00          	bt     ebp,0x0
   2546a:	73 1a                	jae    0x25486
   2546c:	51                   	push   ecx
   2546d:	b9 05 00 00 00       	mov    ecx,0x5
   25472:	03 c3                	add    eax,ebx
   25474:	72 07                	jb     0x2547d
   25476:	be b3 4c 02 00       	mov    esi,0x24cb3
   2547b:	eb 05                	jmp    0x25482
   2547d:	be b8 4c 02 00       	mov    esi,0x24cb8
   25482:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   25484:	59                   	pop    ecx
   25485:	49                   	dec    ecx
   25486:	8b e9                	mov    ebp,ecx
   25488:	83 fd 02             	cmp    ebp,0x2
   2548b:	7c 33                	jl     0x254c0
   2548d:	b9 04 00 00 00       	mov    ecx,0x4
   25492:	03 c3                	add    eax,ebx
   25494:	72 07                	jb     0x2549d
   25496:	be bd 4c 02 00       	mov    esi,0x24cbd
   2549b:	eb 05                	jmp    0x254a2
   2549d:	be c1 4c 02 00       	mov    esi,0x24cc1
   254a2:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   254a4:	b9 06 00 00 00       	mov    ecx,0x6
   254a9:	03 c3                	add    eax,ebx
   254ab:	72 07                	jb     0x254b4
   254ad:	be c5 4c 02 00       	mov    esi,0x24cc5
   254b2:	eb 05                	jmp    0x254b9
   254b4:	be cb 4c 02 00       	mov    esi,0x24ccb
   254b9:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   254bb:	83 ed 02             	sub    ebp,0x2
   254be:	eb c8                	jmp    0x25488
   254c0:	83 fd 00             	cmp    ebp,0x0
   254c3:	74 17                	je     0x254dc
   254c5:	b9 05 00 00 00       	mov    ecx,0x5
   254ca:	03 c3                	add    eax,ebx
   254cc:	72 07                	jb     0x254d5
   254ce:	be b3 4c 02 00       	mov    esi,0x24cb3
   254d3:	eb 05                	jmp    0x254da
   254d5:	be b8 4c 02 00       	mov    esi,0x24cb8
   254da:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   254dc:	c6 07 c3             	mov    BYTE PTR [edi],0xc3
   254df:	61                   	popa
   254e0:	c3                   	ret
   25641:	57                   	push   edi
   25642:	56                   	push   esi
   25643:	50                   	push   eax
   25644:	51                   	push   ecx
   25645:	8b c8                	mov    ecx,eax
   25647:	e8 85 f6 ff ff       	call   0x24cd1
   2564c:	59                   	pop    ecx
   2564d:	58                   	pop    eax
   2564e:	5e                   	pop    esi
   2564f:	8b 3d 7a 4a 02 00    	mov    edi,DWORD PTR ds:0x24a7a
   25655:	81 e7 ff ff 00 00    	and    edi,0xffff
   2565b:	03 3d 76 4a 02 00    	add    edi,DWORD PTR ds:0x24a76
   25661:	89 3d 7a 4a 02 00    	mov    DWORD PTR ds:0x24a7a,edi
   25667:	c1 ef 10             	shr    edi,0x10
   2566a:	0f af 3d 66 4a 02 00 	imul   edi,DWORD PTR ds:0x24a66
   25671:	03 f7                	add    esi,edi
   25673:	5f                   	pop    edi
   25674:	81 c7 40 01 00 00    	add    edi,0x140
   2567a:	e2 c5                	loop   0x25641
   2567c:	61                   	popa
   2567d:	c3                   	ret
   259bf:	c1 e3 10             	shl    ebx,0x10
   259c2:	c1 fa 10             	sar    edx,0x10
   259c5:	0f ba e7 00          	bt     edi,0x0
   259c9:	73 07                	jae    0x259d2
   259cb:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   259cc:	4e                   	dec    esi
   259cd:	03 c3                	add    eax,ebx
   259cf:	13 f2                	adc    esi,edx
   259d1:	49                   	dec    ecx
   259d2:	51                   	push   ecx
   259d3:	d1 e9                	shr    ecx,1
   259d5:	0f af 0d af 4c 02 00 	imul   ecx,DWORD PTR ds:0x24caf
   259dc:	f7 d9                	neg    ecx
   259de:	81 c1 a7 62 02 00    	add    ecx,0x262a7
   259e4:	91                   	xchg   ecx,eax
   259e5:	ff e0                	jmp    eax
   259e7:	8a 06                	mov    al,BYTE PTR [esi]
   259e9:	03 cb                	add    ecx,ebx
   259eb:	13 f2                	adc    esi,edx
   259ed:	8a 26                	mov    ah,BYTE PTR [esi]
   259ef:	03 cb                	add    ecx,ebx
   259f1:	13 f2                	adc    esi,edx
   259f3:	66 ab                	stos   WORD PTR es:[edi],ax
   259f5:	8a 06                	mov    al,BYTE PTR [esi]
   259f7:	03 cb                	add    ecx,ebx
   259f9:	13 f2                	adc    esi,edx
   259fb:	8a 26                	mov    ah,BYTE PTR [esi]
   259fd:	03 cb                	add    ecx,ebx
   259ff:	13 f2                	adc    esi,edx
   25a01:	66 ab                	stos   WORD PTR es:[edi],ax
   26291:	8a 26                	mov    ah,BYTE PTR [esi]
   26293:	03 cb                	add    ecx,ebx
   26295:	13 f2                	adc    esi,edx
   26297:	66 ab                	stos   WORD PTR es:[edi],ax
   26299:	8a 06                	mov    al,BYTE PTR [esi]
   2629b:	03 cb                	add    ecx,ebx
   2629d:	13 f2                	adc    esi,edx
   2629f:	8a 26                	mov    ah,BYTE PTR [esi]
   262a1:	03 cb                	add    ecx,ebx
   262a3:	13 f2                	adc    esi,edx
   262a5:	66 ab                	stos   WORD PTR es:[edi],ax
   262a7:	59                   	pop    ecx
   262a8:	0f ba e1 00          	bt     ecx,0x0
   262ac:	73 01                	jae    0x262af
   262ae:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   2709c:	0f af 0d 9d 4c 02 00 	imul   ecx,DWORD PTR ds:0x24c9d
   270a3:	f7 d9                	neg    ecx
   270a5:	81 c1 45 79 02 00    	add    ecx,0x27945
   270ab:	ff e1                	jmp    ecx
   270ad:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   270ae:	81 ef 41 01 00 00    	sub    edi,0x141
   270b4:	03 c3                	add    eax,ebx
   270b6:	13 f2                	adc    esi,edx
   270b8:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   270b9:	81 ef 41 01 00 00    	sub    edi,0x141
   270bf:	03 c3                	add    eax,ebx
   270c1:	13 f2                	adc    esi,edx
   2793a:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   2793b:	81 ef 41 01 00 00    	sub    edi,0x141
   27941:	03 c3                	add    eax,ebx
   27943:	13 f2                	adc    esi,edx
   27945:	5f                   	pop    edi
   27946:	8b 0d 92 4a 02 00    	mov    ecx,DWORD PTR ds:0x24a92
