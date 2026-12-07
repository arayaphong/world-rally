
build/road/phase-1-3-9/lap-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019c214 <road_rank_abi>:
  19c214:	75 19                	jne    19c22f <road_rank_abi+0x1b>
  19c216:	60                   	pusha
  19c217:	89 e1                	mov    ecx,esp
  19c219:	e8 00 00 00 00       	call   19c21e <road_rank_abi+0xa>
  19c21e:	58                   	pop    eax
  19c21f:	2d 1e c2 19 00       	sub    eax,0x19c21e
  19c224:	51                   	push   ecx
  19c225:	50                   	push   eax
  19c226:	e8 25 00 00 00       	call   19c250 <road_rank_update>
  19c22b:	83 c4 08             	add    esp,0x8
  19c22e:	61                   	popa
  19c22f:	c3                   	ret

0019c230 <road_lap_abi>:
  19c230:	60                   	pusha
  19c231:	89 e1                	mov    ecx,esp
  19c233:	e8 00 00 00 00       	call   19c238 <road_lap_abi+0x8>
  19c238:	58                   	pop    eax
  19c239:	2d 38 c2 19 00       	sub    eax,0x19c238
  19c23e:	51                   	push   ecx
  19c23f:	50                   	push   eax
  19c240:	55                   	push   ebp
  19c241:	56                   	push   esi
  19c242:	e8 48 01 00 00       	call   19c38f <road_lap_update>
  19c247:	83 c4 10             	add    esp,0x10
  19c24a:	61                   	popa
  19c24b:	e9 79 59 eb ff       	jmp    51bc9 <road_lap_resume>

0019c250 <road_rank_update>:
  19c250:	55                   	push   ebp
  19c251:	89 e5                	mov    ebp,esp
  19c253:	57                   	push   edi
  19c254:	56                   	push   esi
  19c255:	53                   	push   ebx
  19c256:	83 ec 14             	sub    esp,0x14
  19c259:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19c25c:	8b 5d 0c             	mov    ebx,DWORD PTR [ebp+0xc]
  19c25f:	8b 81 f6 84 06 00    	mov    eax,DWORD PTR [ecx+0x684f6]
  19c265:	2d fe 84 06 00       	sub    eax,0x684fe
  19c26a:	29 c8                	sub    eax,ecx
  19c26c:	c7 43 10 0e 00 00 00 	mov    DWORD PTR [ebx+0x10],0xe
  19c273:	be 0e 00 00 00       	mov    esi,0xe
  19c278:	99                   	cdq
  19c279:	f7 fe                	idiv   esi
  19c27b:	89 53 14             	mov    DWORD PTR [ebx+0x14],edx
  19c27e:	c1 e0 06             	shl    eax,0x6
  19c281:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19c284:	c7 81 68 c3 05 00 ff 	mov    DWORD PTR [ecx+0x5c368],0xffffffff
  19c28b:	ff ff ff
  19c28e:	8d 81 98 f6 04 00    	lea    eax,[ecx+0x4f698]
  19c294:	8d b9 d8 00 05 00    	lea    edi,[ecx+0x500d8]
  19c29a:	89 7d e4             	mov    DWORD PTR [ebp-0x1c],edi
  19c29d:	0f bf 90 a2 00 00 00 	movsx  edx,WORD PTR [eax+0xa2]
  19c2a4:	0f af 55 ec          	imul   edx,DWORD PTR [ebp-0x14]
  19c2a8:	03 50 24             	add    edx,DWORD PTR [eax+0x24]
  19c2ab:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19c2ae:	31 f6                	xor    esi,esi
  19c2b0:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19c2b3:	39 bc f1 68 c3 05 00 	cmp    DWORD PTR [ecx+esi*8+0x5c368],edi
  19c2ba:	7c 0f                	jl     19c2cb <road_rank_update+0x7b>
  19c2bc:	46                   	inc    esi
  19c2bd:	83 fe 07             	cmp    esi,0x7
  19c2c0:	75 ee                	jne    19c2b0 <road_rank_update+0x60>
  19c2c2:	c7 45 e8 38 00 00 00 	mov    DWORD PTR [ebp-0x18],0x38
  19c2c9:	eb 0a                	jmp    19c2d5 <road_rank_update+0x85>
  19c2cb:	8d 3c f5 00 00 00 00 	lea    edi,[esi*8+0x0]
  19c2d2:	89 7d e8             	mov    DWORD PTR [ebp-0x18],edi
  19c2d5:	8d 91 94 c3 05 00    	lea    edx,[ecx+0x5c394]
  19c2db:	8d b4 f1 5c c3 05 00 	lea    esi,[ecx+esi*8+0x5c35c]
  19c2e2:	89 75 e0             	mov    DWORD PTR [ebp-0x20],esi
  19c2e5:	39 55 e0             	cmp    DWORD PTR [ebp-0x20],edx
  19c2e8:	74 16                	je     19c300 <road_rank_update+0xb0>
  19c2ea:	8b 32                	mov    esi,DWORD PTR [edx]
  19c2ec:	8b 7a 04             	mov    edi,DWORD PTR [edx+0x4]
  19c2ef:	89 72 08             	mov    DWORD PTR [edx+0x8],esi
  19c2f2:	89 7a 0c             	mov    DWORD PTR [edx+0xc],edi
  19c2f5:	8b 7a 0c             	mov    edi,DWORD PTR [edx+0xc]
  19c2f8:	89 7b 10             	mov    DWORD PTR [ebx+0x10],edi
  19c2fb:	83 ea 08             	sub    edx,0x8
  19c2fe:	eb e5                	jmp    19c2e5 <road_rank_update+0x95>
  19c300:	8b 7d e8             	mov    edi,DWORD PTR [ebp-0x18]
  19c303:	8d 94 39 64 c3 05 00 	lea    edx,[ecx+edi*1+0x5c364]
  19c30a:	89 02                	mov    DWORD PTR [edx],eax
  19c30c:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19c30f:	89 7a 04             	mov    DWORD PTR [edx+0x4],edi
  19c312:	05 48 01 00 00       	add    eax,0x148
  19c317:	39 45 e4             	cmp    DWORD PTR [ebp-0x1c],eax
  19c31a:	75 81                	jne    19c29d <road_rank_update+0x4d>
  19c31c:	89 13                	mov    DWORD PTR [ebx],edx
  19c31e:	8b 91 64 c3 05 00    	mov    edx,DWORD PTR [ecx+0x5c364]
  19c324:	31 c0                	xor    eax,eax
  19c326:	f6 82 cc 00 00 00 02 	test   BYTE PTR [edx+0xcc],0x2
  19c32d:	75 0f                	jne    19c33e <road_rank_update+0xee>
  19c32f:	40                   	inc    eax
  19c330:	83 f8 08             	cmp    eax,0x8
  19c333:	74 09                	je     19c33e <road_rank_update+0xee>
  19c335:	8b 94 c1 64 c3 05 00 	mov    edx,DWORD PTR [ecx+eax*8+0x5c364]
  19c33c:	eb e8                	jmp    19c326 <road_rank_update+0xd6>
  19c33e:	be 08 00 00 00       	mov    esi,0x8
  19c343:	29 c6                	sub    esi,eax
  19c345:	89 73 18             	mov    DWORD PTR [ebx+0x18],esi
  19c348:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
  19c34b:	89 7b 08             	mov    DWORD PTR [ebx+0x8],edi
  19c34e:	8d 34 c5 00 00 00 00 	lea    esi,[eax*8+0x0]
  19c355:	8b 92 e4 00 00 00    	mov    edx,DWORD PTR [edx+0xe4]
  19c35b:	83 fa ff             	cmp    edx,0xffffffff
  19c35e:	74 0c                	je     19c36c <road_rank_update+0x11c>
  19c360:	8d 84 31 64 c3 05 00 	lea    eax,[ecx+esi*1+0x5c364]
  19c367:	89 43 04             	mov    DWORD PTR [ebx+0x4],eax
  19c36a:	eb 11                	jmp    19c37d <road_rank_update+0x12d>
  19c36c:	89 73 04             	mov    DWORD PTR [ebx+0x4],esi
  19c36f:	31 d2                	xor    edx,edx
  19c371:	89 53 14             	mov    DWORD PTR [ebx+0x14],edx
  19c374:	c7 43 10 08 00 00 00 	mov    DWORD PTR [ebx+0x10],0x8
  19c37b:	89 c2                	mov    edx,eax
  19c37d:	66 89 91 6c 80 06 00 	mov    WORD PTR [ecx+0x6806c],dx
  19c384:	89 53 1c             	mov    DWORD PTR [ebx+0x1c],edx
  19c387:	83 c4 14             	add    esp,0x14
  19c38a:	5b                   	pop    ebx
  19c38b:	5e                   	pop    esi
  19c38c:	5f                   	pop    edi
  19c38d:	5d                   	pop    ebp
  19c38e:	c3                   	ret

0019c38f <road_lap_update>:
  19c38f:	55                   	push   ebp
  19c390:	89 e5                	mov    ebp,esp
  19c392:	57                   	push   edi
  19c393:	56                   	push   esi
  19c394:	53                   	push   ebx
  19c395:	83 ec 08             	sub    esp,0x8
  19c398:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19c39b:	8b 5d 14             	mov    ebx,DWORD PTR [ebp+0x14]
  19c39e:	8b 43 1c             	mov    eax,DWORD PTR [ebx+0x1c]
  19c3a1:	c7 43 10 0e 00 00 00 	mov    DWORD PTR [ebx+0x10],0xe
  19c3a8:	be 0e 00 00 00       	mov    esi,0xe
  19c3ad:	99                   	cdq
  19c3ae:	f7 fe                	idiv   esi
  19c3b0:	89 53 14             	mov    DWORD PTR [ebx+0x14],edx
  19c3b3:	c1 e0 06             	shl    eax,0x6
  19c3b6:	8b 7d 10             	mov    edi,DWORD PTR [ebp+0x10]
  19c3b9:	66 8b b7 4e 95 05 00 	mov    si,WORD PTR [edi+0x5954e]
  19c3c0:	89 43 1c             	mov    DWORD PTR [ebx+0x1c],eax
  19c3c3:	8b 51 24             	mov    edx,DWORD PTR [ecx+0x24]
  19c3c6:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19c3c9:	39 c2                	cmp    edx,eax
  19c3cb:	0f 8c ac 00 00 00    	jl     19c47d <road_lap_update+0xee>
  19c3d1:	66 8b 91 a2 00 00 00 	mov    dx,WORD PTR [ecx+0xa2]
  19c3d8:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  19c3db:	83 e7 02             	and    edi,0x2
  19c3de:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
  19c3e1:	74 1e                	je     19c401 <road_lap_update+0x72>
  19c3e3:	66 39 d6             	cmp    si,dx
  19c3e6:	74 19                	je     19c401 <road_lap_update+0x72>
  19c3e8:	66 85 d2             	test   dx,dx
  19c3eb:	74 14                	je     19c401 <road_lap_update+0x72>
  19c3ed:	c7 81 34 01 00 00 23 	mov    DWORD PTR [ecx+0x134],0x1ac0023
  19c3f4:	00 ac 01
  19c3f7:	c7 81 38 01 00 00 00 	mov    DWORD PTR [ecx+0x138],0x1c0000
  19c3fe:	00 1c 00
  19c401:	c7 81 10 01 00 00 ff 	mov    DWORD PTR [ecx+0x110],0xffffffff
  19c408:	ff ff ff
  19c40b:	42                   	inc    edx
  19c40c:	66 89 91 a2 00 00 00 	mov    WORD PTR [ecx+0xa2],dx
  19c413:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19c416:	29 c7                	sub    edi,eax
  19c418:	89 79 24             	mov    DWORD PTR [ecx+0x24],edi
  19c41b:	8b b9 d8 00 00 00    	mov    edi,DWORD PTR [ecx+0xd8]
  19c421:	89 7b 1c             	mov    DWORD PTR [ebx+0x1c],edi
  19c424:	66 83 fa 01          	cmp    dx,0x1
  19c428:	74 2d                	je     19c457 <road_lap_update+0xc8>
  19c42a:	8b 81 e0 00 00 00    	mov    eax,DWORD PTR [ecx+0xe0]
  19c430:	39 f8                	cmp    eax,edi
  19c432:	7f 04                	jg     19c438 <road_lap_update+0xa9>
  19c434:	85 c0                	test   eax,eax
  19c436:	75 1f                	jne    19c457 <road_lap_update+0xc8>
  19c438:	83 7d ec 00          	cmp    DWORD PTR [ebp-0x14],0x0
  19c43c:	74 0d                	je     19c44b <road_lap_update+0xbc>
  19c43e:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c441:	c7 80 c5 9d 04 00 5e 	mov    DWORD PTR [eax+0x49dc5],0x15e
  19c448:	01 00 00
  19c44b:	8b 81 d8 00 00 00    	mov    eax,DWORD PTR [ecx+0xd8]
  19c451:	89 81 e0 00 00 00    	mov    DWORD PTR [ecx+0xe0],eax
  19c457:	31 ff                	xor    edi,edi
  19c459:	89 b9 d8 00 00 00    	mov    DWORD PTR [ecx+0xd8],edi
  19c45f:	83 7d ec 00          	cmp    DWORD PTR [ebp-0x14],0x0
  19c463:	74 18                	je     19c47d <road_lap_update+0xee>
  19c465:	0f b7 c6             	movzx  eax,si
  19c468:	89 43 10             	mov    DWORD PTR [ebx+0x10],eax
  19c46b:	66 39 d6             	cmp    si,dx
  19c46e:	75 0d                	jne    19c47d <road_lap_update+0xee>
  19c470:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c473:	c7 80 6a 26 05 00 8c 	mov    DWORD PTR [eax+0x5266a],0x8c
  19c47a:	00 00 00
  19c47d:	66 8b 81 a2 00 00 00 	mov    ax,WORD PTR [ecx+0xa2]
  19c484:	8b 7d 10             	mov    edi,DWORD PTR [ebp+0x10]
  19c487:	66 83 bf 52 95 05 00 	cmp    WORD PTR [edi+0x59552],0x2
  19c48e:	02
  19c48f:	74 58                	je     19c4e9 <road_lap_update+0x15a>
  19c491:	0f b7 d6             	movzx  edx,si
  19c494:	89 53 10             	mov    DWORD PTR [ebx+0x10],edx
  19c497:	66 39 f0             	cmp    ax,si
  19c49a:	7e 4d                	jle    19c4e9 <road_lap_update+0x15a>
  19c49c:	83 b9 e4 00 00 00 ff 	cmp    DWORD PTR [ecx+0xe4],0xffffffff
  19c4a3:	75 61                	jne    19c506 <road_lap_update+0x177>
  19c4a5:	31 c0                	xor    eax,eax
  19c4a7:	8b 75 10             	mov    esi,DWORD PTR [ebp+0x10]
  19c4aa:	39 8c c6 64 c3 05 00 	cmp    DWORD PTR [esi+eax*8+0x5c364],ecx
  19c4b1:	74 0d                	je     19c4c0 <road_lap_update+0x131>
  19c4b3:	40                   	inc    eax
  19c4b4:	83 f8 08             	cmp    eax,0x8
  19c4b7:	75 ee                	jne    19c4a7 <road_lap_update+0x118>
  19c4b9:	be 40 00 00 00       	mov    esi,0x40
  19c4be:	eb 07                	jmp    19c4c7 <road_lap_update+0x138>
  19c4c0:	8d 34 c5 00 00 00 00 	lea    esi,[eax*8+0x0]
  19c4c7:	89 81 e4 00 00 00    	mov    DWORD PTR [ecx+0xe4],eax
  19c4cd:	89 43 1c             	mov    DWORD PTR [ebx+0x1c],eax
  19c4d0:	ba 08 00 00 00       	mov    edx,0x8
  19c4d5:	29 c2                	sub    edx,eax
  19c4d7:	89 53 18             	mov    DWORD PTR [ebx+0x18],edx
  19c4da:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c4dd:	8d 84 30 64 c3 05 00 	lea    eax,[eax+esi*1+0x5c364]
  19c4e4:	89 43 10             	mov    DWORD PTR [ebx+0x10],eax
  19c4e7:	eb 1d                	jmp    19c506 <road_lap_update+0x177>
  19c4e9:	66 85 c0             	test   ax,ax
  19c4ec:	74 18                	je     19c506 <road_lap_update+0x177>
  19c4ee:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c4f1:	8b 80 00 42 01 00    	mov    eax,DWORD PTR [eax+0x14200]
  19c4f7:	01 81 d4 00 00 00    	add    DWORD PTR [ecx+0xd4],eax
  19c4fd:	01 81 d8 00 00 00    	add    DWORD PTR [ecx+0xd8],eax
  19c503:	89 43 1c             	mov    DWORD PTR [ebx+0x1c],eax
  19c506:	58                   	pop    eax
  19c507:	5a                   	pop    edx
  19c508:	5b                   	pop    ebx
  19c509:	5e                   	pop    esi
  19c50a:	5f                   	pop    edi
  19c50b:	5d                   	pop    ebp
  19c50c:	c3                   	ret
