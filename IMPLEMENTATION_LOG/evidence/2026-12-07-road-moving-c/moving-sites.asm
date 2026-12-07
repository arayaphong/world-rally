
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00064394 <.data+0x64394>:
   64394:	be b4 70 05 00       	mov    esi,0x570b4
   64399:	66 83 3e ff          	cmp    WORD PTR [esi],0xffff
   6439d:	0f 84 56 05 00 00    	je     0x648f9
   643a3:	80 7e 0a 00          	cmp    BYTE PTR [esi+0xa],0x0
   643a7:	75 58                	jne    0x64401
   643a9:	81 7e 10 00 80 00 00 	cmp    DWORD PTR [esi+0x10],0x8000
   643b0:	7d 06                	jge    0x643b8
   643b2:	66 c7 46 0a ff ff    	mov    WORD PTR [esi+0xa],0xffff
   643b8:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   643be:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
   643c1:	8b d8                	mov    ebx,eax
   643c3:	c1 f8 05             	sar    eax,0x5
   643c6:	29 46 0c             	sub    DWORD PTR [esi+0xc],eax
   643c9:	2b 5e 0c             	sub    ebx,DWORD PTR [esi+0xc]
   643cc:	66 8b c3             	mov    ax,bx
   643cf:	c1 fb 10             	sar    ebx,0x10
   643d2:	66 01 46 14          	add    WORD PTR [esi+0x14],ax
   643d6:	66 11 5e 02          	adc    WORD PTR [esi+0x2],bx
   643da:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
   643dd:	8b d8                	mov    ebx,eax
   643df:	c1 f8 05             	sar    eax,0x5
   643e2:	29 46 10             	sub    DWORD PTR [esi+0x10],eax
   643e5:	2b 5e 10             	sub    ebx,DWORD PTR [esi+0x10]
   643e8:	66 8b c3             	mov    ax,bx
   643eb:	c1 fb 10             	sar    ebx,0x10
   643ee:	66 01 46 16          	add    WORD PTR [esi+0x16],ax
   643f2:	11 5e 06             	adc    DWORD PTR [esi+0x6],ebx
   643f5:	e2 c7                	loop   0x643be
   643f7:	e8 73 05 00 00       	call   0x6496f
   643fc:	e9 f0 04 00 00       	jmp    0x648f1
   64401:	80 7e 0a 01          	cmp    BYTE PTR [esi+0xa],0x1
   64405:	0f 85 41 01 00 00    	jne    0x6454c
   6440b:	0f b6 5e 0b          	movzx  ebx,BYTE PTR [esi+0xb]
   6440f:	c1 e3 03             	shl    ebx,0x3
   64412:	81 c3 34 65 05 00    	add    ebx,0x56534
   64418:	43                   	inc    ebx
   64419:	b9 00 00 00 00       	mov    ecx,0x0
   6441e:	ba 07 00 00 00       	mov    edx,0x7
   64423:	80 3b 00             	cmp    BYTE PTR [ebx],0x0
   64426:	74 05                	je     0x6442d
   64428:	41                   	inc    ecx
   64429:	43                   	inc    ebx
   6442a:	4a                   	dec    edx
   6442b:	75 f6                	jne    0x64423
   6442d:	83 f9 00             	cmp    ecx,0x0
   64430:	74 0d                	je     0x6443f
   64432:	e8 e5 04 00 00       	call   0x6491c
   64437:	0b c9                	or     ecx,ecx
   64439:	0f 85 08 01 00 00    	jne    0x64547
   6443f:	8b c6                	mov    eax,esi
   64441:	bf fc 6a 05 00       	mov    edi,0x56afc
   64446:	b9 08 00 00 00       	mov    ecx,0x8
   6444b:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6444d:	8b f0                	mov    esi,eax
   6444f:	56                   	push   esi
   64450:	0f b6 5e 0b          	movzx  ebx,BYTE PTR [esi+0xb]
   64454:	c1 e3 03             	shl    ebx,0x3
   64457:	81 c3 34 65 05 00    	add    ebx,0x56534
   6445d:	bf fc 6a 05 00       	mov    edi,0x56afc
   64462:	b9 08 00 00 00       	mov    ecx,0x8
   64467:	0f b6 03             	movzx  eax,BYTE PTR [ebx]
   6446a:	66 03 07             	add    ax,WORD PTR [edi]
   6446d:	66 89 06             	mov    WORD PTR [esi],ax
   64470:	69 c0 20 05 00 00    	imul   eax,eax,0x520
   64476:	05 16 59 03 00       	add    eax,0x35916
   6447b:	0f b7 00             	movzx  eax,WORD PTR [eax]
   6447e:	05 b6 ed 03 00       	add    eax,0x3edb6
   64483:	66 8b 40 02          	mov    ax,WORD PTR [eax+0x2]
   64487:	66 d1 e8             	shr    ax,1
   6448a:	66 89 46 18          	mov    WORD PTR [esi+0x18],ax
   6448e:	66 0f be 43 20       	movsx  ax,BYTE PTR [ebx+0x20]
   64493:	66 03 47 02          	add    ax,WORD PTR [edi+0x2]
   64497:	66 89 46 02          	mov    WORD PTR [esi+0x2],ax
   6449b:	66 0f be 43 40       	movsx  ax,BYTE PTR [ebx+0x40]
   644a0:	66 03 47 04          	add    ax,WORD PTR [edi+0x4]
   644a4:	66 89 46 04          	mov    WORD PTR [esi+0x4],ax
   644a8:	8b 47 06             	mov    eax,DWORD PTR [edi+0x6]
   644ab:	89 46 06             	mov    DWORD PTR [esi+0x6],eax
   644ae:	c6 46 0a 02          	mov    BYTE PTR [esi+0xa],0x2
   644b2:	c6 46 0b 04          	mov    BYTE PTR [esi+0xb],0x4
   644b6:	66 c7 46 14 00 00    	mov    WORD PTR [esi+0x14],0x0
   644bc:	66 c7 46 16 00 00    	mov    WORD PTR [esi+0x16],0x0
   644c2:	c6 46 1e 00          	mov    BYTE PTR [esi+0x1e],0x0
   644c6:	c6 46 1f 10          	mov    BYTE PTR [esi+0x1f],0x10
   644ca:	28 4e 1f             	sub    BYTE PTR [esi+0x1f],cl
   644cd:	0f be 53 20          	movsx  edx,BYTE PTR [ebx+0x20]
   644d1:	0b d2                	or     edx,edx
   644d3:	78 02                	js     0x644d7
   644d5:	f7 da                	neg    edx
   644d7:	c1 e2 11             	shl    edx,0x11
   644da:	0f be 43 40          	movsx  eax,BYTE PTR [ebx+0x40]
   644de:	c1 e0 12             	shl    eax,0x12
   644e1:	03 d0                	add    edx,eax
   644e3:	8b 47 0c             	mov    eax,DWORD PTR [edi+0xc]
   644e6:	6b c0 32             	imul   eax,eax,0x32
   644e9:	03 c2                	add    eax,edx
   644eb:	83 f8 00             	cmp    eax,0x0
   644ee:	7d 02                	jge    0x644f2
   644f0:	33 c0                	xor    eax,eax
   644f2:	89 46 10             	mov    DWORD PTR [esi+0x10],eax
   644f5:	0f be 53 40          	movsx  edx,BYTE PTR [ebx+0x40]
   644f9:	d1 fa                	sar    edx,1
   644fb:	0f be 43 20          	movsx  eax,BYTE PTR [ebx+0x20]
   644ff:	03 c2                	add    eax,edx
   64501:	c1 e0 12             	shl    eax,0x12
   64504:	8b d6                	mov    edx,esi
   64506:	c1 ea 04             	shr    edx,0x4
   64509:	81 e2 00 00 0f 00    	and    edx,0xf0000
   6450f:	0f ba e1 00          	bt     ecx,0x0
   64513:	73 02                	jae    0x64517
   64515:	f7 da                	neg    edx
   64517:	03 c2                	add    eax,edx
   64519:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   6451c:	8b c6                	mov    eax,esi
   6451e:	c1 e8 03             	shr    eax,0x3
   64521:	83 e0 3f             	and    eax,0x3f
   64524:	83 c0 3f             	add    eax,0x3f
   64527:	88 46 1a             	mov    BYTE PTR [esi+0x1a],al
   6452a:	c6 46 1b 00          	mov    BYTE PTR [esi+0x1b],0x0
   6452e:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
   64532:	66 89 46 1c          	mov    WORD PTR [esi+0x1c],ax
   64536:	43                   	inc    ebx
   64537:	80 3b 00             	cmp    BYTE PTR [ebx],0x0
   6453a:	74 0a                	je     0x64546
   6453c:	83 c6 20             	add    esi,0x20
   6453f:	49                   	dec    ecx
   64540:	0f 85 21 ff ff ff    	jne    0x64467
   64546:	5e                   	pop    esi
   64547:	e9 a5 03 00 00       	jmp    0x648f1
   6454c:	80 7e 0a 02          	cmp    BYTE PTR [esi+0xa],0x2
   64550:	0f 85 e0 00 00 00    	jne    0x64636
   64556:	80 7e 0b 00          	cmp    BYTE PTR [esi+0xb],0x0
   6455a:	75 10                	jne    0x6456c
   6455c:	66 c7 46 0a ff ff    	mov    WORD PTR [esi+0xa],0xffff
   64562:	e8 e3 03 00 00       	call   0x6494a
   64567:	e9 c5 00 00 00       	jmp    0x64631
   6456c:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   64572:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
   64575:	8b d8                	mov    ebx,eax
   64577:	c1 f8 05             	sar    eax,0x5
   6457a:	29 46 0c             	sub    DWORD PTR [esi+0xc],eax
   6457d:	2b 5e 0c             	sub    ebx,DWORD PTR [esi+0xc]
   64580:	66 8b c3             	mov    ax,bx
   64583:	c1 fb 10             	sar    ebx,0x10
   64586:	66 01 46 14          	add    WORD PTR [esi+0x14],ax
   6458a:	66 11 5e 02          	adc    WORD PTR [esi+0x2],bx
   6458e:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
   64591:	8b d8                	mov    ebx,eax
   64593:	c1 f8 05             	sar    eax,0x5
   64596:	3d 00 00 08 00       	cmp    eax,0x80000
   6459b:	7e 05                	jle    0x645a2
   6459d:	b8 00 00 08 00       	mov    eax,0x80000
   645a2:	29 46 10             	sub    DWORD PTR [esi+0x10],eax
   645a5:	2b 5e 10             	sub    ebx,DWORD PTR [esi+0x10]
   645a8:	66 8b c3             	mov    ax,bx
   645ab:	c1 fb 10             	sar    ebx,0x10
   645ae:	66 01 46 16          	add    WORD PTR [esi+0x16],ax
   645b2:	11 5e 06             	adc    DWORD PTR [esi+0x6],ebx
   645b5:	0f b6 5e 1a          	movzx  ebx,BYTE PTR [esi+0x1a]
   645b9:	d1 eb                	shr    ebx,1
   645bb:	0f b6 46 1b          	movzx  eax,BYTE PTR [esi+0x1b]
   645bf:	fe 46 1b             	inc    BYTE PTR [esi+0x1b]
   645c2:	2b c3                	sub    eax,ebx
   645c4:	0f af c0             	imul   eax,eax
   645c7:	c1 e8 04             	shr    eax,0x4
   645ca:	0f af db             	imul   ebx,ebx
   645cd:	c1 eb 04             	shr    ebx,0x4
   645d0:	2b d8                	sub    ebx,eax
   645d2:	f7 db                	neg    ebx
   645d4:	66 03 5e 1c          	add    bx,WORD PTR [esi+0x1c]
   645d8:	66 8b 46 18          	mov    ax,WORD PTR [esi+0x18]
   645dc:	66 f7 d8             	neg    ax
   645df:	66 3b d8             	cmp    bx,ax
   645e2:	7c 13                	jl     0x645f7
   645e4:	66 8b d8             	mov    bx,ax
   645e7:	66 48                	dec    ax
   645e9:	66 89 46 1c          	mov    WORD PTR [esi+0x1c],ax
   645ed:	fe 4e 0b             	dec    BYTE PTR [esi+0xb]
   645f0:	c6 46 1b 00          	mov    BYTE PTR [esi+0x1b],0x0
   645f4:	d0 6e 1a             	shr    BYTE PTR [esi+0x1a],1
   645f7:	66 89 5e 04          	mov    WORD PTR [esi+0x4],bx
   645fb:	49                   	dec    ecx
   645fc:	0f 85 70 ff ff ff    	jne    0x64572
   64602:	0f be 46 1f          	movsx  eax,BYTE PTR [esi+0x1f]
   64606:	83 e8 01             	sub    eax,0x1
   64609:	3a 46 1e             	cmp    al,BYTE PTR [esi+0x1e]
   6460c:	78 02                	js     0x64610
   6460e:	eb 19                	jmp    0x64629
   64610:	66 c7 46 04 00 40    	mov    WORD PTR [esi+0x4],0x4000
   64616:	b0 10                	mov    al,0x10
   64618:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   6461e:	00 5e 1e             	add    BYTE PTR [esi+0x1e],bl
   64621:	38 46 1e             	cmp    BYTE PTR [esi+0x1e],al
   64624:	7c 03                	jl     0x64629
   64626:	28 5e 1e             	sub    BYTE PTR [esi+0x1e],bl
   64629:	88 46 1f             	mov    BYTE PTR [esi+0x1f],al
   6462c:	e8 3e 03 00 00       	call   0x6496f
   64631:	e9 bb 02 00 00       	jmp    0x648f1
   64636:	80 7e 0a 03          	cmp    BYTE PTR [esi+0xa],0x3
   6463a:	0f 85 ae 00 00 00    	jne    0x646ee
   64640:	66 8b 5e 12          	mov    bx,WORD PTR [esi+0x12]
   64644:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   6464a:	66 8b c3             	mov    ax,bx
   6464d:	66 2b 46 02          	sub    ax,WORD PTR [esi+0x2]
   64651:	66 c1 f8 04          	sar    ax,0x4
   64655:	66 01 46 02          	add    WORD PTR [esi+0x2],ax
   64659:	e2 ef                	loop   0x6464a
   6465b:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   64661:	c1 e3 0e             	shl    ebx,0xe
   64664:	8b 4e 0c             	mov    ecx,DWORD PTR [esi+0xc]
   64667:	03 cb                	add    ecx,ebx
   64669:	89 4e 0c             	mov    DWORD PTR [esi+0xc],ecx
   6466c:	c1 f9 10             	sar    ecx,0x10
   6466f:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
   64673:	66 03 46 10          	add    ax,WORD PTR [esi+0x10]
   64677:	66 3d 00 00          	cmp    ax,0x0
   6467b:	7d 04                	jge    0x64681
   6467d:	66 01 4e 04          	add    WORD PTR [esi+0x4],cx
   64681:	8b 46 06             	mov    eax,DWORD PTR [esi+0x6]
   64684:	c1 e8 06             	shr    eax,0x6
   64687:	6b c0 0e             	imul   eax,eax,0xe
   6468a:	05 fe 84 06 00       	add    eax,0x684fe
   6468f:	66 83 7e 02 00       	cmp    WORD PTR [esi+0x2],0x0
   64694:	7c 0e                	jl     0x646a4
   64696:	66 81 7e 02 20 03    	cmp    WORD PTR [esi+0x2],0x320
   6469c:	7f 0c                	jg     0x646aa
   6469e:	0f b7 58 06          	movzx  ebx,WORD PTR [eax+0x6]
   646a2:	eb 0a                	jmp    0x646ae
   646a4:	0f b7 58 04          	movzx  ebx,WORD PTR [eax+0x4]
   646a8:	eb 04                	jmp    0x646ae
   646aa:	0f b7 58 08          	movzx  ebx,WORD PTR [eax+0x8]
   646ae:	66 83 fb 18          	cmp    bx,0x18
   646b2:	7c 1c                	jl     0x646d0
   646b4:	66 01 4e 04          	add    WORD PTR [esi+0x4],cx
   646b8:	66 83 7e 04 32       	cmp    WORD PTR [esi+0x4],0x32
   646bd:	7c 2a                	jl     0x646e9
   646bf:	c7 46 0c 00 00 00 00 	mov    DWORD PTR [esi+0xc],0x0
   646c6:	c6 46 0a 01          	mov    BYTE PTR [esi+0xa],0x1
   646ca:	c6 46 0b 00          	mov    BYTE PTR [esi+0xb],0x0
   646ce:	eb 19                	jmp    0x646e9
   646d0:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
   646d4:	66 03 46 10          	add    ax,WORD PTR [esi+0x10]
   646d8:	66 3d 00 00          	cmp    ax,0x0
   646dc:	7e 0b                	jle    0x646e9
   646de:	66 8b 5e 10          	mov    bx,WORD PTR [esi+0x10]
   646e2:	66 f7 db             	neg    bx
   646e5:	66 89 5e 04          	mov    WORD PTR [esi+0x4],bx
   646e9:	e9 03 02 00 00       	jmp    0x648f1
   646ee:	80 7e 0a 04          	cmp    BYTE PTR [esi+0xa],0x4
   646f2:	0f 85 f9 00 00 00    	jne    0x647f1
   646f8:	bd 00 00 00 00       	mov    ebp,0x0
   646fd:	83 7e 18 00          	cmp    DWORD PTR [esi+0x18],0x0
   64701:	7e 11                	jle    0x64714
   64703:	8b 2d 00 42 01 00    	mov    ebp,DWORD PTR ds:0x14200
   64709:	c1 e5 02             	shl    ebp,0x2
   6470c:	29 6e 18             	sub    DWORD PTR [esi+0x18],ebp
   6470f:	eb 7f                	jmp    0x64790
   64711:	90                   	nop
   64712:	90                   	nop
   64713:	90                   	nop
   64714:	8b 7e 02             	mov    edi,DWORD PTR [esi+0x2]
   64717:	8b 56 06             	mov    edx,DWORD PTR [esi+0x6]
   6471a:	b9 05 00 00 00       	mov    ecx,0x5
   6471f:	e8 f8 01 00 00       	call   0x6491c
   64724:	83 f9 00             	cmp    ecx,0x0
   64727:	75 62                	jne    0x6478b
   64729:	56                   	push   esi
   6472a:	b9 06 00 00 00       	mov    ecx,0x6
   6472f:	b8 bb 6a 05 00       	mov    eax,0x56abb
   64734:	8b 1d f4 a2 05 00    	mov    ebx,DWORD PTR ds:0x5a2f4
   6473a:	83 c3 06             	add    ebx,0x6
   6473d:	66 89 1e             	mov    WORD PTR [esi],bx
   64740:	c6 46 0a 06          	mov    BYTE PTR [esi+0xa],0x6
   64744:	89 7e 14             	mov    DWORD PTR [esi+0x14],edi
   64747:	83 c0 03             	add    eax,0x3
   6474a:	89 46 10             	mov    DWORD PTR [esi+0x10],eax
   6474d:	83 e8 03             	sub    eax,0x3
   64750:	8a 18                	mov    bl,BYTE PTR [eax]
   64752:	88 5e 0b             	mov    BYTE PTR [esi+0xb],bl
   64755:	0f be 58 01          	movsx  ebx,BYTE PTR [eax+0x1]
   64759:	66 03 df             	add    bx,di
   6475c:	66 89 5e 02          	mov    WORD PTR [esi+0x2],bx
   64760:	c1 cf 10             	ror    edi,0x10
   64763:	0f be 58 02          	movsx  ebx,BYTE PTR [eax+0x2]
   64767:	66 03 df             	add    bx,di
   6476a:	66 89 5e 04          	mov    WORD PTR [esi+0x4],bx
   6476e:	c1 c7 10             	rol    edi,0x10
   64771:	c6 46 0c 04          	mov    BYTE PTR [esi+0xc],0x4
   64775:	c6 46 0d 00          	mov    BYTE PTR [esi+0xd],0x0
   64779:	8a 5e 0b             	mov    bl,BYTE PTR [esi+0xb]
   6477c:	88 5e 0e             	mov    BYTE PTR [esi+0xe],bl
   6477f:	89 56 06             	mov    DWORD PTR [esi+0x6],edx
   64782:	83 c0 09             	add    eax,0x9
   64785:	83 c6 20             	add    esi,0x20
   64788:	e2 aa                	loop   0x64734
   6478a:	5e                   	pop    esi
   6478b:	e9 61 01 00 00       	jmp    0x648f1
   64790:	83 7e 14 ff          	cmp    DWORD PTR [esi+0x14],0xffffffff
   64794:	75 05                	jne    0x6479b
   64796:	01 6e 06             	add    DWORD PTR [esi+0x6],ebp
   64799:	eb 28                	jmp    0x647c3
   6479b:	8b 5e 14             	mov    ebx,DWORD PTR [esi+0x14]
   6479e:	8b 5b 24             	mov    ebx,DWORD PTR [ebx+0x24]
   647a1:	2b 5e 18             	sub    ebx,DWORD PTR [esi+0x18]
   647a4:	83 fb 00             	cmp    ebx,0x0
   647a7:	7d 17                	jge    0x647c0
   647a9:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   647ae:	2d fe 84 06 00       	sub    eax,0x684fe
   647b3:	c1 e8 06             	shr    eax,0x6
   647b6:	99                   	cdq
   647b7:	b9 0e 00 00 00       	mov    ecx,0xe
   647bc:	f7 f9                	idiv   ecx
   647be:	03 d8                	add    ebx,eax
   647c0:	89 5e 06             	mov    DWORD PTR [esi+0x6],ebx
   647c3:	8b 46 18             	mov    eax,DWORD PTR [esi+0x18]
   647c6:	8b 5e 0c             	mov    ebx,DWORD PTR [esi+0xc]
   647c9:	d1 fb                	sar    ebx,1
   647cb:	2b c3                	sub    eax,ebx
   647cd:	0f af c0             	imul   eax,eax
   647d0:	8b 5e 0c             	mov    ebx,DWORD PTR [esi+0xc]
   647d3:	d1 fb                	sar    ebx,1
   647d5:	0f af db             	imul   ebx,ebx
   647d8:	2b d8                	sub    ebx,eax
   647da:	c1 fb 07             	sar    ebx,0x7
   647dd:	0f bf 56 1c          	movsx  edx,WORD PTR [esi+0x1c]
   647e1:	2b d3                	sub    edx,ebx
   647e3:	66 89 56 04          	mov    WORD PTR [esi+0x4],dx
   647e7:	e8 83 01 00 00       	call   0x6496f
   647ec:	e9 00 01 00 00       	jmp    0x648f1
   647f1:	80 7e 0a 05          	cmp    BYTE PTR [esi+0xa],0x5
   647f5:	75 5f                	jne    0x64856
   647f7:	0f b7 46 0e          	movzx  eax,WORD PTR [esi+0xe]
   647fb:	25 ff 03 00 00       	and    eax,0x3ff
   64800:	2d 00 02 00 00       	sub    eax,0x200
   64805:	f7 e8                	imul   eax
   64807:	bb 00 80 00 00       	mov    ebx,0x8000
   6480c:	f7 fb                	idiv   ebx
   6480e:	66 81 7e 0e ff 03    	cmp    WORD PTR [esi+0xe],0x3ff
   64814:	7e 05                	jle    0x6481b
   64816:	f7 d8                	neg    eax
   64818:	83 c0 10             	add    eax,0x10
   6481b:	66 03 46 0c          	add    ax,WORD PTR [esi+0xc]
   6481f:	66 89 46 04          	mov    WORD PTR [esi+0x4],ax
   64823:	0f b7 46 0e          	movzx  eax,WORD PTR [esi+0xe]
   64827:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   6482d:	c1 e3 06             	shl    ebx,0x6
   64830:	03 c3                	add    eax,ebx
   64832:	3d 00 08 00 00       	cmp    eax,0x800
   64837:	7c 05                	jl     0x6483e
   64839:	2d 00 08 00 00       	sub    eax,0x800
   6483e:	66 89 46 0e          	mov    WORD PTR [esi+0xe],ax
   64842:	80 7e 0b 00          	cmp    BYTE PTR [esi+0xb],0x0
   64846:	0f 84 a5 00 00 00    	je     0x648f1
   6484c:	e8 f9 00 00 00       	call   0x6494a
   64851:	e9 9b 00 00 00       	jmp    0x648f1
   64856:	80 7e 0a 06          	cmp    BYTE PTR [esi+0xa],0x6
   6485a:	0f 85 91 00 00 00    	jne    0x648f1
   64860:	a1 00 42 01 00       	mov    eax,ds:0x14200
   64865:	8a 5e 0e             	mov    bl,BYTE PTR [esi+0xe]
   64868:	2a d8                	sub    bl,al
   6486a:	79 3a                	jns    0x648a6
   6486c:	8a 5e 0b             	mov    bl,BYTE PTR [esi+0xb]
   6486f:	fe 46 0d             	inc    BYTE PTR [esi+0xd]
   64872:	80 66 0d 01          	and    BYTE PTR [esi+0xd],0x1
   64876:	75 2e                	jne    0x648a6
   64878:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
   6487b:	83 46 10 02          	add    DWORD PTR [esi+0x10],0x2
   6487f:	8b 7e 14             	mov    edi,DWORD PTR [esi+0x14]
   64882:	0f be 08             	movsx  ecx,BYTE PTR [eax]
   64885:	66 03 cf             	add    cx,di
   64888:	66 89 4e 02          	mov    WORD PTR [esi+0x2],cx
   6488c:	c1 ef 10             	shr    edi,0x10
   6488f:	0f be 48 01          	movsx  ecx,BYTE PTR [eax+0x1]
   64893:	66 03 cf             	add    cx,di
   64896:	66 89 4e 04          	mov    WORD PTR [esi+0x4],cx
   6489a:	fe 4e 0c             	dec    BYTE PTR [esi+0xc]
   6489d:	75 07                	jne    0x648a6
   6489f:	e8 a6 00 00 00       	call   0x6494a
   648a4:	eb 4b                	jmp    0x648f1
   648a6:	88 5e 0e             	mov    BYTE PTR [esi+0xe],bl
   648a9:	0f b6 46 0d          	movzx  eax,BYTE PTR [esi+0xd]
   648ad:	03 05 f4 a2 05 00    	add    eax,DWORD PTR ds:0x5a2f4
   648b3:	83 c0 06             	add    eax,0x6
   648b6:	66 89 06             	mov    WORD PTR [esi],ax
   648b9:	eb 36                	jmp    0x648f1

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000648f1 <.data+0x648f1>:
   648f1:	83 c6 20             	add    esi,0x20
   648f4:	e9 a0 fa ff ff       	jmp    0x64399
   648f9:	c3                   	ret
   648fa:	87 db                	xchg   ebx,ebx
	...
   6491c:	53                   	push   ebx
   6491d:	56                   	push   esi
   6491e:	57                   	push   edi
   6491f:	6b c9 20             	imul   ecx,ecx,0x20
   64922:	bf 94 90 05 00       	mov    edi,0x59094
   64927:	2b f9                	sub    edi,ecx
   64929:	3b f7                	cmp    esi,edi
   6492b:	7d 19                	jge    0x64946
   6492d:	8b de                	mov    ebx,esi
   6492f:	8b f7                	mov    esi,edi
   64931:	03 f9                	add    edi,ecx
   64933:	b9 08 00 00 00       	mov    ecx,0x8
   64938:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6493a:	83 ee 40             	sub    esi,0x40
   6493d:	83 ef 40             	sub    edi,0x40
   64940:	3b fb                	cmp    edi,ebx
   64942:	75 ef                	jne    0x64933
   64944:	33 c9                	xor    ecx,ecx
   64946:	5f                   	pop    edi
   64947:	5e                   	pop    esi
   64948:	5b                   	pop    ebx
   64949:	c3                   	ret
   6494a:	56                   	push   esi
   6494b:	8b fe                	mov    edi,esi
   6494d:	83 c6 20             	add    esi,0x20
   64950:	b9 b4 90 05 00       	mov    ecx,0x590b4
   64955:	2b cf                	sub    ecx,edi
   64957:	8b d9                	mov    ebx,ecx
   64959:	c1 e9 02             	shr    ecx,0x2
   6495c:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6495e:	5e                   	pop    esi
   6495f:	3b 35 80 6c 05 00    	cmp    esi,DWORD PTR ds:0x56c80
   64965:	7d 07                	jge    0x6496e
   64967:	83 2d 80 6c 05 00 20 	sub    DWORD PTR ds:0x56c80,0x20
   6496e:	c3                   	ret
   6496f:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   64974:	2d fe 84 06 00       	sub    eax,0x684fe
   64979:	bb 0e 00 00 00       	mov    ebx,0xe
   6497e:	99                   	cdq
   6497f:	f7 fb                	idiv   ebx
   64981:	6b c0 40             	imul   eax,eax,0x40
   64984:	39 46 06             	cmp    DWORD PTR [esi+0x6],eax
   64987:	7c 03                	jl     0x6498c
   64989:	29 46 06             	sub    DWORD PTR [esi+0x6],eax
   6498c:	83 7e 06 00          	cmp    DWORD PTR [esi+0x6],0x0
   64990:	7d 03                	jge    0x64995
   64992:	01 46 06             	add    DWORD PTR [esi+0x6],eax
   64995:	33 db                	xor    ebx,ebx
   64997:	8b 46 06             	mov    eax,DWORD PTR [esi+0x6]
   6499a:	83 7e e6 ff          	cmp    DWORD PTR [esi-0x1a],0xffffffff
   6499e:	74 07                	je     0x649a7
   649a0:	39 46 e6             	cmp    DWORD PTR [esi-0x1a],eax
   649a3:	7c 02                	jl     0x649a7
   649a5:	f6 d3                	not    bl
   649a7:	83 7e 26 ff          	cmp    DWORD PTR [esi+0x26],0xffffffff
   649ab:	74 07                	je     0x649b4
   649ad:	39 46 26             	cmp    DWORD PTR [esi+0x26],eax
   649b0:	7d 02                	jge    0x649b4
   649b2:	f6 d7                	not    bh
   649b4:	66 83 fb 00          	cmp    bx,0x0
   649b8:	74 4b                	je     0x64a05
   649ba:	66 83 fb ff          	cmp    bx,0xffff
   649be:	0f 84 82 00 00 00    	je     0x64a46
   649c4:	80 fb ff             	cmp    bl,0xff
   649c7:	74 3d                	je     0x64a06
   649c9:	56                   	push   esi
   649ca:	b9 08 00 00 00       	mov    ecx,0x8
   649cf:	bf fc 6a 05 00       	mov    edi,0x56afc
   649d4:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   649d6:	8b fe                	mov    edi,esi
   649d8:	83 ef 20             	sub    edi,0x20
   649db:	33 c9                	xor    ecx,ecx
   649dd:	8b 47 06             	mov    eax,DWORD PTR [edi+0x6]
   649e0:	8b df                	mov    ebx,edi
   649e2:	83 c3 20             	add    ebx,0x20
   649e5:	83 c1 08             	add    ecx,0x8
   649e8:	83 7b 06 ff          	cmp    DWORD PTR [ebx+0x6],0xffffffff
   649ec:	74 05                	je     0x649f3
   649ee:	3b 43 06             	cmp    eax,DWORD PTR [ebx+0x6]
   649f1:	7f ef                	jg     0x649e2
   649f3:	83 e9 08             	sub    ecx,0x8
   649f6:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   649f8:	be fc 6a 05 00       	mov    esi,0x56afc
   649fd:	b9 08 00 00 00       	mov    ecx,0x8
   64a02:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   64a04:	5e                   	pop    esi
   64a05:	c3                   	ret
   64a06:	56                   	push   esi
   64a07:	b9 08 00 00 00       	mov    ecx,0x8
   64a0c:	bf fc 6a 05 00       	mov    edi,0x56afc
   64a11:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   64a13:	83 ee 20             	sub    esi,0x20
   64a16:	8b fe                	mov    edi,esi
   64a18:	83 ee 20             	sub    esi,0x20
   64a1b:	8b 47 06             	mov    eax,DWORD PTR [edi+0x6]
   64a1e:	83 7e 06 ff          	cmp    DWORD PTR [esi+0x6],0xffffffff
   64a22:	74 14                	je     0x64a38
   64a24:	3b 46 06             	cmp    eax,DWORD PTR [esi+0x6]
   64a27:	7d 0f                	jge    0x64a38
   64a29:	b9 08 00 00 00       	mov    ecx,0x8
   64a2e:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   64a30:	83 ee 40             	sub    esi,0x40
   64a33:	83 ef 40             	sub    edi,0x40
   64a36:	eb e6                	jmp    0x64a1e
   64a38:	be fc 6a 05 00       	mov    esi,0x56afc
   64a3d:	b9 08 00 00 00       	mov    ecx,0x8
   64a42:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   64a44:	5e                   	pop    esi
   64a45:	c3                   	ret
   64a46:	66 50                	push   ax
   64a48:	66 52                	push   dx
   64a4a:	66 ba c8 03          	mov    dx,0x3c8
   64a4e:	b0 00                	mov    al,0x0
   64a50:	ee                   	out    dx,al
   64a51:	66 ba c9 03          	mov    dx,0x3c9
   64a55:	b0 3f                	mov    al,0x3f
   64a57:	ee                   	out    dx,al
   64a58:	b0 00                	mov    al,0x0
   64a5a:	ee                   	out    dx,al
   64a5b:	b0 00                	mov    al,0x0
   64a5d:	ee                   	out    dx,al
   64a5e:	66 5a                	pop    dx
   64a60:	66 58                	pop    ax
   64a62:	66 50                	push   ax
   64a64:	66 52                	push   dx
   64a66:	66 ba c8 03          	mov    dx,0x3c8
   64a6a:	b0 00                	mov    al,0x0
   64a6c:	ee                   	out    dx,al
   64a6d:	66 ba c9 03          	mov    dx,0x3c9
   64a71:	b0 00                	mov    al,0x0
   64a73:	ee                   	out    dx,al
   64a74:	b0 00                	mov    al,0x0
   64a76:	ee                   	out    dx,al
   64a77:	b0 3f                	mov    al,0x3f
   64a79:	ee                   	out    dx,al
   64a7a:	66 5a                	pop    dx
   64a7c:	66 58                	pop    ax
   64a7e:	eb c6                	jmp    0x64a46
