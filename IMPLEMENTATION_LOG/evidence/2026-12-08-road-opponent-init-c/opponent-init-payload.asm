
build/road/phase-1-3-9/opponent-init-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019e3d8 <road_opponents_init_abi>:
  19e3d8:	60                   	pusha
  19e3d9:	e8 00 00 00 00       	call   19e3de <road_opponents_init_abi+0x6>
  19e3de:	58                   	pop    eax
  19e3df:	2d de e3 19 00       	sub    eax,0x19e3de
  19e3e4:	fc                   	cld
  19e3e5:	50                   	push   eax
  19e3e6:	e8 0f 00 00 00       	call   19e3fa <road_opponents_prepare>
  19e3eb:	e8 95 de eb ff       	call   5c285 <road_opponents_rank_entry>
  19e3f0:	e8 a1 00 00 00       	call   19e496 <road_opponents_finish_init>
  19e3f5:	83 c4 04             	add    esp,0x4
  19e3f8:	61                   	popa
  19e3f9:	c3                   	ret

0019e3fa <road_opponents_prepare>:
  19e3fa:	55                   	push   ebp
  19e3fb:	89 e5                	mov    ebp,esp
  19e3fd:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19e400:	8b 88 da 93 05 00    	mov    ecx,DWORD PTR [eax+0x593da]
  19e406:	f7 d1                	not    ecx
  19e408:	0f b6 d5             	movzx  edx,ch
  19e40b:	8d 14 92             	lea    edx,[edx+edx*4]
  19e40e:	0f b6 c9             	movzx  ecx,cl
  19e411:	01 ca                	add    edx,ecx
  19e413:	8a 8c 10 e8 c9 05 00 	mov    cl,BYTE PTR [eax+edx*1+0x5c9e8]
  19e41a:	88 88 e7 c9 05 00    	mov    BYTE PTR [eax+0x5c9e7],cl
  19e420:	c7 80 70 c5 05 00 ff 	mov    DWORD PTR [eax+0x5c570],0xffffffff
  19e427:	ff ff ff
  19e42a:	c7 80 5d c4 05 00 ff 	mov    DWORD PTR [eax+0x5c45d],0xffffffff
  19e431:	ff ff ff
  19e434:	31 c9                	xor    ecx,ecx
  19e436:	89 88 6c c5 05 00    	mov    DWORD PTR [eax+0x5c56c],ecx
  19e43c:	8b 88 fa 84 06 00    	mov    ecx,DWORD PTR [eax+0x684fa]
  19e442:	8b 94 90 70 ca 05 00 	mov    edx,DWORD PTR [eax+edx*4+0x5ca70]
  19e449:	8d 54 11 f6          	lea    edx,[ecx+edx*1-0xa]
  19e44d:	89 90 6c ca 05 00    	mov    DWORD PTR [eax+0x5ca6c],edx
  19e453:	31 d2                	xor    edx,edx
  19e455:	89 90 3c c8 05 00    	mov    DWORD PTR [eax+0x5c83c],edx
  19e45b:	8d 90 d0 f6 04 00    	lea    edx,[eax+0x4f6d0]
  19e461:	05 10 01 05 00       	add    eax,0x50110
  19e466:	f6 82 94 00 00 00 01 	test   BYTE PTR [edx+0x94],0x1
  19e46d:	75 1b                	jne    19e48a <road_opponents_prepare+0x90>
  19e46f:	c7 02 00 0a 00 00    	mov    DWORD PTR [edx],0xa00
  19e475:	c7 42 1c 00 00 07 00 	mov    DWORD PTR [edx+0x1c],0x70000
  19e47c:	c7 42 20 00 80 00 00 	mov    DWORD PTR [edx+0x20],0x8000
  19e483:	c7 42 4c 00 00 10 00 	mov    DWORD PTR [edx+0x4c],0x100000
  19e48a:	81 c2 48 01 00 00    	add    edx,0x148
  19e490:	39 c2                	cmp    edx,eax
  19e492:	75 d2                	jne    19e466 <road_opponents_prepare+0x6c>
  19e494:	5d                   	pop    ebp
  19e495:	c3                   	ret

0019e496 <road_opponents_finish_init>:
  19e496:	55                   	push   ebp
  19e497:	89 e5                	mov    ebp,esp
  19e499:	57                   	push   edi
  19e49a:	56                   	push   esi
  19e49b:	53                   	push   ebx
  19e49c:	83 ec 10             	sub    esp,0x10
  19e49f:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19e4a2:	8b 90 da 93 05 00    	mov    edx,DWORD PTR [eax+0x593da]
  19e4a8:	f7 d2                	not    edx
  19e4aa:	0f b6 ca             	movzx  ecx,dl
  19e4ad:	0f b6 d6             	movzx  edx,dh
  19e4b0:	8d 14 92             	lea    edx,[edx+edx*4]
  19e4b3:	8d 3c 0a             	lea    edi,[edx+ecx*1]
  19e4b6:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
  19e4b9:	85 c9                	test   ecx,ecx
  19e4bb:	75 29                	jne    19e4e6 <road_opponents_finish_init+0x50>
  19e4bd:	8d 90 98 f6 04 00    	lea    edx,[eax+0x4f698]
  19e4c3:	89 94 08 a4 c3 05 00 	mov    DWORD PTR [eax+ecx*1+0x5c3a4],edx
  19e4ca:	31 db                	xor    ebx,ebx
  19e4cc:	89 9c 08 a8 c3 05 00 	mov    DWORD PTR [eax+ecx*1+0x5c3a8],ebx
  19e4d3:	81 c2 48 01 00 00    	add    edx,0x148
  19e4d9:	83 c1 10             	add    ecx,0x10
  19e4dc:	81 f9 80 00 00 00    	cmp    ecx,0x80
  19e4e2:	75 df                	jne    19e4c3 <road_opponents_finish_init+0x2d>
  19e4e4:	eb 73                	jmp    19e559 <road_opponents_finish_init+0xc3>
  19e4e6:	89 c2                	mov    edx,eax
  19e4e8:	31 c9                	xor    ecx,ecx
  19e4ea:	89 4d e8             	mov    DWORD PTR [ebp-0x18],ecx
  19e4ed:	41                   	inc    ecx
  19e4ee:	89 d7                	mov    edi,edx
  19e4f0:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
  19e4f3:	8b 5d e8             	mov    ebx,DWORD PTR [ebp-0x18]
  19e4f6:	c1 e3 04             	shl    ebx,0x4
  19e4f9:	8d 9c 18 a4 c3 05 00 	lea    ebx,[eax+ebx*1+0x5c3a4]
  19e500:	8b 73 04             	mov    esi,DWORD PTR [ebx+0x4]
  19e503:	39 b7 b8 c3 05 00    	cmp    DWORD PTR [edi+0x5c3b8],esi
  19e509:	7e 0c                	jle    19e517 <road_opponents_finish_init+0x81>
  19e50b:	8d 9f b4 c3 05 00    	lea    ebx,[edi+0x5c3b4]
  19e511:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19e514:	89 75 e8             	mov    DWORD PTR [ebp-0x18],esi
  19e517:	ff 45 f0             	inc    DWORD PTR [ebp-0x10]
  19e51a:	83 c7 10             	add    edi,0x10
  19e51d:	83 7d f0 08          	cmp    DWORD PTR [ebp-0x10],0x8
  19e521:	75 d0                	jne    19e4f3 <road_opponents_finish_init+0x5d>
  19e523:	8b ba a4 c3 05 00    	mov    edi,DWORD PTR [edx+0x5c3a4]
  19e529:	89 7d f0             	mov    DWORD PTR [ebp-0x10],edi
  19e52c:	8b b2 a8 c3 05 00    	mov    esi,DWORD PTR [edx+0x5c3a8]
  19e532:	89 75 e8             	mov    DWORD PTR [ebp-0x18],esi
  19e535:	8b 33                	mov    esi,DWORD PTR [ebx]
  19e537:	8b 7b 04             	mov    edi,DWORD PTR [ebx+0x4]
  19e53a:	89 b2 a4 c3 05 00    	mov    DWORD PTR [edx+0x5c3a4],esi
  19e540:	89 ba a8 c3 05 00    	mov    DWORD PTR [edx+0x5c3a8],edi
  19e546:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19e549:	89 3b                	mov    DWORD PTR [ebx],edi
  19e54b:	8b 75 e8             	mov    esi,DWORD PTR [ebp-0x18]
  19e54e:	89 73 04             	mov    DWORD PTR [ebx+0x4],esi
  19e551:	83 c2 10             	add    edx,0x10
  19e554:	83 f9 07             	cmp    ecx,0x7
  19e557:	75 91                	jne    19e4ea <road_opponents_finish_init+0x54>
  19e559:	31 c9                	xor    ecx,ecx
  19e55b:	8b 9c 08 a4 c3 05 00 	mov    ebx,DWORD PTR [eax+ecx*1+0x5c3a4]
  19e562:	31 d2                	xor    edx,edx
  19e564:	39 9c 10 64 c3 05 00 	cmp    DWORD PTR [eax+edx*1+0x5c364],ebx
  19e56b:	74 08                	je     19e575 <road_opponents_finish_init+0xdf>
  19e56d:	83 c2 08             	add    edx,0x8
  19e570:	83 fa 38             	cmp    edx,0x38
  19e573:	75 ef                	jne    19e564 <road_opponents_finish_init+0xce>
  19e575:	8b 94 10 68 c3 05 00 	mov    edx,DWORD PTR [eax+edx*1+0x5c368]
  19e57c:	89 94 08 ac c3 05 00 	mov    DWORD PTR [eax+ecx*1+0x5c3ac],edx
  19e583:	83 c1 10             	add    ecx,0x10
  19e586:	81 f9 80 00 00 00    	cmp    ecx,0x80
  19e58c:	75 cd                	jne    19e55b <road_opponents_finish_init+0xc5>
  19e58e:	8d 90 a4 c3 05 00    	lea    edx,[eax+0x5c3a4]
  19e594:	31 c9                	xor    ecx,ecx
  19e596:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
  19e599:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19e59c:	ff 45 f0             	inc    DWORD PTR [ebp-0x10]
  19e59f:	8b 7a 04             	mov    edi,DWORD PTR [edx+0x4]
  19e5a2:	89 7d e8             	mov    DWORD PTR [ebp-0x18],edi
  19e5a5:	8b 5d f0             	mov    ebx,DWORD PTR [ebp-0x10]
  19e5a8:	89 de                	mov    esi,ebx
  19e5aa:	c1 e6 04             	shl    esi,0x4
  19e5ad:	8b 7d e8             	mov    edi,DWORD PTR [ebp-0x18]
  19e5b0:	39 bc 30 a8 c3 05 00 	cmp    DWORD PTR [eax+esi*1+0x5c3a8],edi
  19e5b7:	75 1d                	jne    19e5d6 <road_opponents_finish_init+0x140>
  19e5b9:	89 cf                	mov    edi,ecx
  19e5bb:	c1 e7 04             	shl    edi,0x4
  19e5be:	8b bc 38 ac c3 05 00 	mov    edi,DWORD PTR [eax+edi*1+0x5c3ac]
  19e5c5:	39 bc 30 ac c3 05 00 	cmp    DWORD PTR [eax+esi*1+0x5c3ac],edi
  19e5cc:	7e 02                	jle    19e5d0 <road_opponents_finish_init+0x13a>
  19e5ce:	89 d9                	mov    ecx,ebx
  19e5d0:	43                   	inc    ebx
  19e5d1:	83 fb 08             	cmp    ebx,0x8
  19e5d4:	75 d2                	jne    19e5a8 <road_opponents_finish_init+0x112>
  19e5d6:	8b 1a                	mov    ebx,DWORD PTR [edx]
  19e5d8:	89 5d e4             	mov    DWORD PTR [ebp-0x1c],ebx
  19e5db:	8b 5a 08             	mov    ebx,DWORD PTR [edx+0x8]
  19e5de:	c1 e1 04             	shl    ecx,0x4
  19e5e1:	8d 8c 08 a4 c3 05 00 	lea    ecx,[eax+ecx*1+0x5c3a4]
  19e5e8:	8b 31                	mov    esi,DWORD PTR [ecx]
  19e5ea:	8b 79 04             	mov    edi,DWORD PTR [ecx+0x4]
  19e5ed:	89 32                	mov    DWORD PTR [edx],esi
  19e5ef:	89 7a 04             	mov    DWORD PTR [edx+0x4],edi
  19e5f2:	8b 71 08             	mov    esi,DWORD PTR [ecx+0x8]
  19e5f5:	89 72 08             	mov    DWORD PTR [edx+0x8],esi
  19e5f8:	8b 7d e4             	mov    edi,DWORD PTR [ebp-0x1c]
  19e5fb:	89 39                	mov    DWORD PTR [ecx],edi
  19e5fd:	8b 75 e8             	mov    esi,DWORD PTR [ebp-0x18]
  19e600:	89 71 04             	mov    DWORD PTR [ecx+0x4],esi
  19e603:	89 59 08             	mov    DWORD PTR [ecx+0x8],ebx
  19e606:	83 c2 10             	add    edx,0x10
  19e609:	83 7d f0 07          	cmp    DWORD PTR [ebp-0x10],0x7
  19e60d:	75 8a                	jne    19e599 <road_opponents_finish_init+0x103>
  19e60f:	8b 75 ec             	mov    esi,DWORD PTR [ebp-0x14]
  19e612:	8b 94 b0 c5 ca 05 00 	mov    edx,DWORD PTR [eax+esi*4+0x5cac5]
  19e619:	89 90 c1 ca 05 00    	mov    DWORD PTR [eax+0x5cac1],edx
  19e61f:	8b 94 b0 00 ca 05 00 	mov    edx,DWORD PTR [eax+esi*4+0x5ca00]
  19e626:	80 b8 c0 ca 05 00 00 	cmp    BYTE PTR [eax+0x5cac0],0x0
  19e62d:	75 06                	jne    19e635 <road_opponents_finish_init+0x19f>
  19e62f:	81 ea 00 80 00 00    	sub    edx,0x8000
  19e635:	89 90 fc c9 05 00    	mov    DWORD PTR [eax+0x5c9fc],edx
  19e63b:	8d 98 50 ca 05 00    	lea    ebx,[eax+0x5ca50]
  19e641:	31 c9                	xor    ecx,ecx
  19e643:	8b b4 08 a4 c3 05 00 	mov    esi,DWORD PTR [eax+ecx*1+0x5c3a4]
  19e64a:	f6 86 cc 00 00 00 01 	test   BYTE PTR [esi+0xcc],0x1
  19e651:	75 0f                	jne    19e662 <road_opponents_finish_init+0x1cc>
  19e653:	89 94 08 b0 c3 05 00 	mov    DWORD PTR [eax+ecx*1+0x5c3b0],edx
  19e65a:	89 56 34             	mov    DWORD PTR [esi+0x34],edx
  19e65d:	2b 13                	sub    edx,DWORD PTR [ebx]
  19e65f:	83 c3 04             	add    ebx,0x4
  19e662:	83 c1 10             	add    ecx,0x10
  19e665:	81 f9 80 00 00 00    	cmp    ecx,0x80
  19e66b:	75 d6                	jne    19e643 <road_opponents_finish_init+0x1ad>
  19e66d:	83 c4 10             	add    esp,0x10
  19e670:	5b                   	pop    ebx
  19e671:	5e                   	pop    esi
  19e672:	5f                   	pop    edi
  19e673:	5d                   	pop    ebp
  19e674:	c3                   	ret
