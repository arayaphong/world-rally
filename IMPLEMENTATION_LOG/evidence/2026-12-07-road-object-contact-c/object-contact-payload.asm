
build/road/phase-1-3-9/object-contact-c/release-v3/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019b2bc <road_object_contact_abi>:
  19b2bc:	60                   	pusha
  19b2bd:	e8 00 00 00 00       	call   19b2c2 <road_object_contact_abi+0x6>
  19b2c2:	58                   	pop    eax
  19b2c3:	2d c2 b2 19 00       	sub    eax,0x19b2c2
  19b2c8:	50                   	push   eax
  19b2c9:	55                   	push   ebp
  19b2ca:	e8 dd 00 00 00       	call   19b3ac <road_object_contact_detect>
  19b2cf:	83 c4 08             	add    esp,0x8
  19b2d2:	61                   	popa
  19b2d3:	81 c5 40 0a 00 00    	add    ebp,0xa40
  19b2d9:	b9 00 00 00 00       	mov    ecx,0x0
  19b2de:	c3                   	ret

0019b2df <road_object_contact_sound>:
  19b2df:	55                   	push   ebp
  19b2e0:	56                   	push   esi
  19b2e1:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  19b2e5:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  19b2e9:	e8 a6 87 e8 ff       	call   23a94 <road_le_object_contact_sound>
  19b2ee:	5e                   	pop    esi
  19b2ef:	5d                   	pop    ebp
  19b2f0:	c3                   	ret

0019b2f1 <road_object_contact_flash>:
  19b2f1:	66 ba c8 03          	mov    dx,0x3c8
  19b2f5:	31 c0                	xor    eax,eax
  19b2f7:	ee                   	out    dx,al
  19b2f8:	66 42                	inc    dx
  19b2fa:	b0 3f                	mov    al,0x3f
  19b2fc:	ee                   	out    dx,al
  19b2fd:	31 c0                	xor    eax,eax
  19b2ff:	ee                   	out    dx,al
  19b300:	ee                   	out    dx,al
  19b301:	c3                   	ret

0019b302 <record_impact>:
  19b302:	55                   	push   ebp
  19b303:	89 e5                	mov    ebp,esp
  19b305:	57                   	push   edi
  19b306:	56                   	push   esi
  19b307:	53                   	push   ebx
  19b308:	53                   	push   ebx
  19b309:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
  19b30c:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19b30f:	f6 82 cc 00 00 00 02 	test   BYTE PTR [edx+0xcc],0x2
  19b316:	0f 84 8a 00 00 00    	je     19b3a6 <record_impact+0xa4>
  19b31c:	8b 4d 10             	mov    ecx,DWORD PTR [ebp+0x10]
  19b31f:	be 4c 03 00 00       	mov    esi,0x34c
  19b324:	0f a3 ce             	bt     esi,ecx
  19b327:	72 7d                	jb     19b3a6 <record_impact+0xa4>
  19b329:	0f bf 4b 06          	movsx  ecx,WORD PTR [ebx+0x6]
  19b32d:	03 4d 0c             	add    ecx,DWORD PTR [ebp+0xc]
  19b330:	8b 72 78             	mov    esi,DWORD PTR [edx+0x78]
  19b333:	03 72 60             	add    esi,DWORD PTR [edx+0x60]
  19b336:	8b 7a 7c             	mov    edi,DWORD PTR [edx+0x7c]
  19b339:	29 f7                	sub    edi,esi
  19b33b:	89 fe                	mov    esi,edi
  19b33d:	c1 fe 10             	sar    esi,0x10
  19b340:	29 ce                	sub    esi,ecx
  19b342:	83 ee 2e             	sub    esi,0x2e
  19b345:	66 d1 fe             	sar    si,1
  19b348:	01 f1                	add    ecx,esi
  19b34a:	8b 72 44             	mov    esi,DWORD PTR [edx+0x44]
  19b34d:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19b350:	66 8b 57 02          	mov    dx,WORD PTR [edi+0x2]
  19b354:	66 8b 3b             	mov    di,WORD PTR [ebx]
  19b357:	8d 94 3a 70 fe ff ff 	lea    edx,[edx+edi*1-0x190]
  19b35e:	66 03 53 04          	add    dx,WORD PTR [ebx+0x4]
  19b362:	01 f2                	add    edx,esi
  19b364:	66 d1 fa             	sar    dx,1
  19b367:	0f bf d2             	movsx  edx,dx
  19b36a:	8d 5a ce             	lea    ebx,[edx-0x32]
  19b36d:	39 f3                	cmp    ebx,esi
  19b36f:	7f 09                	jg     19b37a <record_impact+0x78>
  19b371:	8d 5a 32             	lea    ebx,[edx+0x32]
  19b374:	39 de                	cmp    esi,ebx
  19b376:	7f 02                	jg     19b37a <record_impact+0x78>
  19b378:	89 d6                	mov    esi,edx
  19b37a:	0f bf c9             	movsx  ecx,cx
  19b37d:	03 88 f8 0f 03 00    	add    ecx,DWORD PTR [eax+0x30ff8]
  19b383:	89 88 1c 48 06 00    	mov    DWORD PTR [eax+0x6481c],ecx
  19b389:	03 b0 f4 0f 03 00    	add    esi,DWORD PTR [eax+0x30ff4]
  19b38f:	89 b0 18 48 06 00    	mov    DWORD PTR [eax+0x64818],esi
  19b395:	83 b8 14 48 06 00 ff 	cmp    DWORD PTR [eax+0x64814],0xffffffff
  19b39c:	75 08                	jne    19b3a6 <record_impact+0xa4>
  19b39e:	31 d2                	xor    edx,edx
  19b3a0:	89 90 14 48 06 00    	mov    DWORD PTR [eax+0x64814],edx
  19b3a6:	58                   	pop    eax
  19b3a7:	5b                   	pop    ebx
  19b3a8:	5e                   	pop    esi
  19b3a9:	5f                   	pop    edi
  19b3aa:	5d                   	pop    ebp
  19b3ab:	c3                   	ret

0019b3ac <road_object_contact_detect>:
  19b3ac:	55                   	push   ebp
  19b3ad:	89 e5                	mov    ebp,esp
  19b3af:	57                   	push   edi
  19b3b0:	56                   	push   esi
  19b3b1:	53                   	push   ebx
  19b3b2:	83 ec 44             	sub    esp,0x44
  19b3b5:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  19b3b8:	8d 87 fe 84 06 00    	lea    eax,[edi+0x684fe]
  19b3be:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19b3c1:	8b 87 f6 84 06 00    	mov    eax,DWORD PTR [edi+0x684f6]
  19b3c7:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19b3ca:	8d b7 fe 84 06 00    	lea    esi,[edi+0x684fe]
  19b3d0:	29 f0                	sub    eax,esi
  19b3d2:	b9 0e 00 00 00       	mov    ecx,0xe
  19b3d7:	99                   	cdq
  19b3d8:	f7 f9                	idiv   ecx
  19b3da:	c1 e0 06             	shl    eax,0x6
  19b3dd:	89 45 c0             	mov    DWORD PTR [ebp-0x40],eax
  19b3e0:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19b3e3:	8d 83 40 0a 00 00    	lea    eax,[ebx+0xa40]
  19b3e9:	89 45 b8             	mov    DWORD PTR [ebp-0x48],eax
  19b3ec:	8b 83 d0 00 00 00    	mov    eax,DWORD PTR [ebx+0xd0]
  19b3f2:	25 00 00 80 00       	and    eax,0x800000
  19b3f7:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19b3fa:	0f 85 4b 03 00 00    	jne    19b74b <road_object_contact_detect+0x39f>
  19b400:	31 c9                	xor    ecx,ecx
  19b402:	89 8f 98 cd 04 00    	mov    DWORD PTR [edi+0x4cd98],ecx
  19b408:	8d b7 b4 70 05 00    	lea    esi,[edi+0x570b4]
  19b40e:	0f b7 16             	movzx  edx,WORD PTR [esi]
  19b411:	66 83 fa ff          	cmp    dx,0xffff
  19b415:	75 1b                	jne    19b432 <road_object_contact_detect+0x86>
  19b417:	83 bf 98 cd 04 00 00 	cmp    DWORD PTR [edi+0x4cd98],0x0
  19b41e:	0f 85 27 03 00 00    	jne    19b74b <road_object_contact_detect+0x39f>
  19b424:	8b 45 c0             	mov    eax,DWORD PTR [ebp-0x40]
  19b427:	89 87 98 cd 04 00    	mov    DWORD PTR [edi+0x4cd98],eax
  19b42d:	e9 11 03 00 00       	jmp    19b743 <road_object_contact_detect+0x397>
  19b432:	66 81 fa ff 0f       	cmp    dx,0xfff
  19b437:	0f 87 06 03 00 00    	ja     19b743 <road_object_contact_detect+0x397>
  19b43d:	8b 46 06             	mov    eax,DWORD PTR [esi+0x6]
  19b440:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19b443:	8b 8f 98 cd 04 00    	mov    ecx,DWORD PTR [edi+0x4cd98]
  19b449:	01 c1                	add    ecx,eax
  19b44b:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
  19b44e:	8b 4b 24             	mov    ecx,DWORD PTR [ebx+0x24]
  19b451:	3b 4d f0             	cmp    ecx,DWORD PTR [ebp-0x10]
  19b454:	0f 8f e9 02 00 00    	jg     19b743 <road_object_contact_detect+0x397>
  19b45a:	6b d2 24             	imul   edx,edx,0x24
  19b45d:	8d 84 17 ee bc 04 00 	lea    eax,[edi+edx*1+0x4bcee]
  19b464:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19b467:	83 c1 14             	add    ecx,0x14
  19b46a:	89 8f a0 cd 04 00    	mov    DWORD PTR [edi+0x4cda0],ecx
  19b470:	0f b7 40 02          	movzx  eax,WORD PTR [eax+0x2]
  19b474:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19b477:	29 c2                	sub    edx,eax
  19b479:	89 97 9c cd 04 00    	mov    DWORD PTR [edi+0x4cd9c],edx
  19b47f:	39 ca                	cmp    edx,ecx
  19b481:	0f 8f bc 02 00 00    	jg     19b743 <road_object_contact_detect+0x397>
  19b487:	8b 45 dc             	mov    eax,DWORD PTR [ebp-0x24]
  19b48a:	66 8b 10             	mov    dx,WORD PTR [eax]
  19b48d:	66 89 97 74 ce 04 00 	mov    WORD PTR [edi+0x4ce74],dx
  19b494:	66 c1 ea 0c          	shr    dx,0xc
  19b498:	66 89 55 e4          	mov    WORD PTR [ebp-0x1c],dx
  19b49c:	0f b7 c2             	movzx  eax,dx
  19b49f:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19b4a2:	8b 45 dc             	mov    eax,DWORD PTR [ebp-0x24]
  19b4a5:	83 c0 04             	add    eax,0x4
  19b4a8:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19b4ab:	8b 45 dc             	mov    eax,DWORD PTR [ebp-0x24]
  19b4ae:	83 c0 24             	add    eax,0x24
  19b4b1:	89 45 c8             	mov    DWORD PTR [ebp-0x38],eax
  19b4b4:	b9 40 00 00 00       	mov    ecx,0x40
  19b4b9:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19b4bc:	99                   	cdq
  19b4bd:	f7 f9                	idiv   ecx
  19b4bf:	89 55 c4             	mov    DWORD PTR [ebp-0x3c],edx
  19b4c2:	6b c0 0e             	imul   eax,eax,0xe
  19b4c5:	8b 4d ec             	mov    ecx,DWORD PTR [ebp-0x14]
  19b4c8:	01 c1                	add    ecx,eax
  19b4ca:	89 4d cc             	mov    DWORD PTR [ebp-0x34],ecx
  19b4cd:	8b 4d ec             	mov    ecx,DWORD PTR [ebp-0x14]
  19b4d0:	8d 44 01 0e          	lea    eax,[ecx+eax*1+0xe]
  19b4d4:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19b4d7:	3b 45 e8             	cmp    eax,DWORD PTR [ebp-0x18]
  19b4da:	75 33                	jne    19b50f <road_object_contact_detect+0x163>
  19b4dc:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19b4df:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19b4e2:	eb 2b                	jmp    19b50f <road_object_contact_detect+0x163>
  19b4e4:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19b4e7:	66 8b 08             	mov    cx,WORD PTR [eax]
  19b4ea:	66 83 f9 ff          	cmp    cx,0xffff
  19b4ee:	74 2c                	je     19b51c <road_object_contact_detect+0x170>
  19b4f0:	0f bf 46 02          	movsx  eax,WORD PTR [esi+0x2]
  19b4f4:	2d 90 01 00 00       	sub    eax,0x190
  19b4f9:	8b 53 44             	mov    edx,DWORD PTR [ebx+0x44]
  19b4fc:	01 c1                	add    ecx,eax
  19b4fe:	66 89 4d d8          	mov    WORD PTR [ebp-0x28],cx
  19b502:	8d 4a 29             	lea    ecx,[edx+0x29]
  19b505:	66 39 4d d8          	cmp    WORD PTR [ebp-0x28],cx
  19b509:	7e 1d                	jle    19b528 <road_object_contact_detect+0x17c>
  19b50b:	83 45 f0 08          	add    DWORD PTR [ebp-0x10],0x8
  19b50f:	8b 4d c8             	mov    ecx,DWORD PTR [ebp-0x38]
  19b512:	39 4d f0             	cmp    DWORD PTR [ebp-0x10],ecx
  19b515:	75 cd                	jne    19b4e4 <road_object_contact_detect+0x138>
  19b517:	e9 27 02 00 00       	jmp    19b743 <road_object_contact_detect+0x397>
  19b51c:	66 83 78 02 ff       	cmp    WORD PTR [eax+0x2],0xffff
  19b521:	75 cd                	jne    19b4f0 <road_object_contact_detect+0x144>
  19b523:	e9 1b 02 00 00       	jmp    19b743 <road_object_contact_detect+0x397>
  19b528:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19b52b:	66 03 41 04          	add    ax,WORD PTR [ecx+0x4]
  19b52f:	83 ea 29             	sub    edx,0x29
  19b532:	66 39 d0             	cmp    ax,dx
  19b535:	7c d4                	jl     19b50b <road_object_contact_detect+0x15f>
  19b537:	8b 45 cc             	mov    eax,DWORD PTR [ebp-0x34]
  19b53a:	66 8b 48 02          	mov    cx,WORD PTR [eax+0x2]
  19b53e:	0f bf 46 04          	movsx  eax,WORD PTR [esi+0x4]
  19b542:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19b545:	8b 45 d4             	mov    eax,DWORD PTR [ebp-0x2c]
  19b548:	66 8b 40 02          	mov    ax,WORD PTR [eax+0x2]
  19b54c:	66 89 45 bc          	mov    WORD PTR [ebp-0x44],ax
  19b550:	29 c8                	sub    eax,ecx
  19b552:	98                   	cwde
  19b553:	0f af 45 c4          	imul   eax,DWORD PTR [ebp-0x3c]
  19b557:	c1 e0 0a             	shl    eax,0xa
  19b55a:	c1 e1 10             	shl    ecx,0x10
  19b55d:	01 c8                	add    eax,ecx
  19b55f:	c1 f8 10             	sar    eax,0x10
  19b562:	8b 4d d8             	mov    ecx,DWORD PTR [ebp-0x28]
  19b565:	29 c1                	sub    ecx,eax
  19b567:	89 4d d8             	mov    DWORD PTR [ebp-0x28],ecx
  19b56a:	8b 4b 78             	mov    ecx,DWORD PTR [ebx+0x78]
  19b56d:	03 4b 60             	add    ecx,DWORD PTR [ebx+0x60]
  19b570:	8b 43 7c             	mov    eax,DWORD PTR [ebx+0x7c]
  19b573:	29 c8                	sub    eax,ecx
  19b575:	c1 f8 10             	sar    eax,0x10
  19b578:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19b57b:	8b 4d d8             	mov    ecx,DWORD PTR [ebp-0x28]
  19b57e:	66 03 4a 02          	add    cx,WORD PTR [edx+0x2]
  19b582:	66 39 c1             	cmp    cx,ax
  19b585:	7f 84                	jg     19b50b <road_object_contact_detect+0x15f>
  19b587:	83 e8 2e             	sub    eax,0x2e
  19b58a:	8b 4d d8             	mov    ecx,DWORD PTR [ebp-0x28]
  19b58d:	66 03 4a 06          	add    cx,WORD PTR [edx+0x6]
  19b591:	66 39 c8             	cmp    ax,cx
  19b594:	0f 8f 71 ff ff ff    	jg     19b50b <road_object_contact_detect+0x15f>
  19b59a:	ff 75 d0             	push   DWORD PTR [ebp-0x30]
  19b59d:	ff 75 d8             	push   DWORD PTR [ebp-0x28]
  19b5a0:	52                   	push   edx
  19b5a1:	89 f1                	mov    ecx,esi
  19b5a3:	89 da                	mov    edx,ebx
  19b5a5:	89 f8                	mov    eax,edi
  19b5a7:	e8 56 fd ff ff       	call   19b302 <record_impact>
  19b5ac:	83 c4 0c             	add    esp,0xc
  19b5af:	66 83 7d e4 03       	cmp    WORD PTR [ebp-0x1c],0x3
  19b5b4:	75 0a                	jne    19b5c0 <road_object_contact_detect+0x214>
  19b5b6:	83 7b 2c 00          	cmp    DWORD PTR [ebx+0x2c],0x0
  19b5ba:	0f 84 4b ff ff ff    	je     19b50b <road_object_contact_detect+0x15f>
  19b5c0:	8b 45 dc             	mov    eax,DWORD PTR [ebp-0x24]
  19b5c3:	66 8b 10             	mov    dx,WORD PTR [eax]
  19b5c6:	66 c1 ea 08          	shr    dx,0x8
  19b5ca:	89 d0                	mov    eax,edx
  19b5cc:	89 55 bc             	mov    DWORD PTR [ebp-0x44],edx
  19b5cf:	83 e0 0f             	and    eax,0xf
  19b5d2:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19b5d5:	c7 87 eb 3a 02 00 68 	mov    DWORD PTR [edi+0x23aeb],0x168
  19b5dc:	01 00 00
  19b5df:	56                   	push   esi
  19b5e0:	53                   	push   ebx
  19b5e1:	e8 f9 fc ff ff       	call   19b2df <road_object_contact_sound>
  19b5e6:	58                   	pop    eax
  19b5e7:	5a                   	pop    edx
  19b5e8:	66 83 7d e4 05       	cmp    WORD PTR [ebp-0x1c],0x5
  19b5ed:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19b5f0:	74 7d                	je     19b66f <road_object_contact_detect+0x2c3>
  19b5f2:	66 83 7d e4 07       	cmp    WORD PTR [ebp-0x1c],0x7
  19b5f7:	8b 55 bc             	mov    edx,DWORD PTR [ebp-0x44]
  19b5fa:	0f 84 aa 00 00 00    	je     19b6aa <road_object_contact_detect+0x2fe>
  19b600:	66 83 7d e4 04       	cmp    WORD PTR [ebp-0x1c],0x4
  19b605:	0f 85 00 ff ff ff    	jne    19b50b <road_object_contact_detect+0x15f>
  19b60b:	66 83 bb 1c 01 00 00 	cmp    WORD PTR [ebx+0x11c],0x0
  19b612:	00
  19b613:	7f 13                	jg     19b628 <road_object_contact_detect+0x27c>
  19b615:	81 7b 2c ff 7f 01 00 	cmp    DWORD PTR [ebx+0x2c],0x17fff
  19b61c:	7e 0a                	jle    19b628 <road_object_contact_detect+0x27c>
  19b61e:	81 8b cc 00 00 00 00 	or     DWORD PTR [ebx+0xcc],0x40000
  19b625:	00 04 00
  19b628:	f6 83 cc 00 00 00 02 	test   BYTE PTR [ebx+0xcc],0x2
  19b62f:	74 0c                	je     19b63d <road_object_contact_detect+0x291>
  19b631:	8d 87 ec 84 06 00    	lea    eax,[edi+0x684ec]
  19b637:	89 87 d8 84 06 00    	mov    DWORD PTR [edi+0x684d8],eax
  19b63d:	31 c0                	xor    eax,eax
  19b63f:	89 46 14             	mov    DWORD PTR [esi+0x14],eax
  19b642:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19b648:	83 e0 01             	and    eax,0x1
  19b64b:	83 f8 01             	cmp    eax,0x1
  19b64e:	19 c0                	sbb    eax,eax
  19b650:	25 58 02 00 00       	and    eax,0x258
  19b655:	83 c0 28             	add    eax,0x28
  19b658:	0f af 43 4c          	imul   eax,DWORD PTR [ebx+0x4c]
  19b65c:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
  19b65f:	6b 43 2c 46          	imul   eax,DWORD PTR [ebx+0x2c],0x46
  19b663:	89 46 10             	mov    DWORD PTR [esi+0x10],eax
  19b666:	c6 46 0a 00          	mov    BYTE PTR [esi+0xa],0x0
  19b66a:	e9 dc 00 00 00       	jmp    19b74b <road_object_contact_detect+0x39f>
  19b66f:	66 83 bb 1c 01 00 00 	cmp    WORD PTR [ebx+0x11c],0x0
  19b676:	00
  19b677:	7f 0a                	jg     19b683 <road_object_contact_detect+0x2d7>
  19b679:	81 8b cc 00 00 00 00 	or     DWORD PTR [ebx+0xcc],0x40000
  19b680:	00 04 00
  19b683:	f6 83 cc 00 00 00 02 	test   BYTE PTR [ebx+0xcc],0x2
  19b68a:	74 0c                	je     19b698 <road_object_contact_detect+0x2ec>
  19b68c:	8d 97 e6 84 06 00    	lea    edx,[edi+0x684e6]
  19b692:	89 97 d8 84 06 00    	mov    DWORD PTR [edi+0x684d8],edx
  19b698:	8b 53 2c             	mov    edx,DWORD PTR [ebx+0x2c]
  19b69b:	89 56 0c             	mov    DWORD PTR [esi+0xc],edx
  19b69e:	c6 46 0a 01          	mov    BYTE PTR [esi+0xa],0x1
  19b6a2:	88 46 0b             	mov    BYTE PTR [esi+0xb],al
  19b6a5:	e9 a1 00 00 00       	jmp    19b74b <road_object_contact_detect+0x39f>
  19b6aa:	66 85 c0             	test   ax,ax
  19b6ad:	75 39                	jne    19b6e8 <road_object_contact_detect+0x33c>
  19b6af:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19b6b2:	d1 e8                	shr    eax,1
  19b6b4:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
  19b6b7:	66 c7 46 0a 01 00    	mov    WORD PTR [esi+0xa],0x1
  19b6bd:	66 83 bb 1c 01 00 00 	cmp    WORD PTR [ebx+0x11c],0x0
  19b6c4:	00
  19b6c5:	7f 0a                	jg     19b6d1 <road_object_contact_detect+0x325>
  19b6c7:	81 8b cc 00 00 00 00 	or     DWORD PTR [ebx+0xcc],0x800000
  19b6ce:	00 80 00
  19b6d1:	f6 83 cc 00 00 00 02 	test   BYTE PTR [ebx+0xcc],0x2
  19b6d8:	74 71                	je     19b74b <road_object_contact_detect+0x39f>
  19b6da:	8d 87 e6 84 06 00    	lea    eax,[edi+0x684e6]
  19b6e0:	89 87 d8 84 06 00    	mov    DWORD PTR [edi+0x684d8],eax
  19b6e6:	eb 63                	jmp    19b74b <road_object_contact_detect+0x39f>
  19b6e8:	66 48                	dec    ax
  19b6ea:	74 07                	je     19b6f3 <road_object_contact_detect+0x347>
  19b6ec:	89 d0                	mov    eax,edx
  19b6ee:	83 e0 0f             	and    eax,0xf
  19b6f1:	eb 1e                	jmp    19b711 <road_object_contact_detect+0x365>
  19b6f3:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
  19b6f6:	d1 f8                	sar    eax,1
  19b6f8:	3b 46 18             	cmp    eax,DWORD PTR [esi+0x18]
  19b6fb:	7c 14                	jl     19b711 <road_object_contact_detect+0x365>
  19b6fd:	66 83 bb 1c 01 00 00 	cmp    WORD PTR [ebx+0x11c],0x0
  19b704:	00
  19b705:	7f 0a                	jg     19b711 <road_object_contact_detect+0x365>
  19b707:	81 8b cc 00 00 00 00 	or     DWORD PTR [ebx+0xcc],0x800000
  19b70e:	00 80 00
  19b711:	83 f8 03             	cmp    eax,0x3
  19b714:	75 35                	jne    19b74b <road_object_contact_detect+0x39f>
  19b716:	c6 46 0b 01          	mov    BYTE PTR [esi+0xb],0x1
  19b71a:	66 83 bb 1c 01 00 00 	cmp    WORD PTR [ebx+0x11c],0x0
  19b721:	00
  19b722:	7e 14                	jle    19b738 <road_object_contact_detect+0x38c>
  19b724:	66 c7 87 eb 3a 02 00 	mov    WORD PTR [edi+0x23aeb],0xaa
  19b72b:	aa 00
  19b72d:	66 c7 83 36 01 00 00 	mov    WORD PTR [ebx+0x136],0xaa
  19b734:	aa 00
  19b736:	eb 13                	jmp    19b74b <road_object_contact_detect+0x39f>
  19b738:	66 c7 83 1a 01 00 00 	mov    WORD PTR [ebx+0x11a],0x13b
  19b73f:	3b 01
  19b741:	eb 08                	jmp    19b74b <road_object_contact_detect+0x39f>
  19b743:	83 c6 20             	add    esi,0x20
  19b746:	e9 c3 fc ff ff       	jmp    19b40e <road_object_contact_detect+0x62>
  19b74b:	c7 83 ec 00 00 00 ff 	mov    DWORD PTR [ebx+0xec],0x7fffffff
  19b752:	ff ff 7f
  19b755:	31 c0                	xor    eax,eax
  19b757:	89 43 68             	mov    DWORD PTR [ebx+0x68],eax
  19b75a:	89 87 7e ce 04 00    	mov    DWORD PTR [edi+0x4ce7e],eax
  19b760:	89 87 82 ce 04 00    	mov    DWORD PTR [edi+0x4ce82],eax
  19b766:	c7 87 86 ce 04 00 ff 	mov    DWORD PTR [edi+0x4ce86],0x7fffffff
  19b76d:	ff ff 7f
  19b770:	31 c0                	xor    eax,eax
  19b772:	89 87 92 ce 04 00    	mov    DWORD PTR [edi+0x4ce92],eax
  19b778:	89 87 96 ce 04 00    	mov    DWORD PTR [edi+0x4ce96],eax
  19b77e:	c7 87 9a ce 04 00 00 	mov    DWORD PTR [edi+0x4ce9a],0x80000000
  19b785:	00 00 80
  19b788:	8b 43 24             	mov    eax,DWORD PTR [ebx+0x24]
  19b78b:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19b78e:	83 e0 3f             	and    eax,0x3f
  19b791:	83 c0 40             	add    eax,0x40
  19b794:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19b797:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19b79a:	2b 45 ec             	sub    eax,DWORD PTR [ebp-0x14]
  19b79d:	89 45 cc             	mov    DWORD PTR [ebp-0x34],eax
  19b7a0:	be 80 00 00 00       	mov    esi,0x80
  19b7a5:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19b7a8:	8d 54 30 c0          	lea    edx,[eax+esi*1-0x40]
  19b7ac:	c1 fa 06             	sar    edx,0x6
  19b7af:	6b d2 0e             	imul   edx,edx,0xe
  19b7b2:	03 55 ec             	add    edx,DWORD PTR [ebp-0x14]
  19b7b5:	3b 55 e8             	cmp    edx,DWORD PTR [ebp-0x18]
  19b7b8:	72 03                	jb     19b7bd <road_object_contact_detect+0x411>
  19b7ba:	2b 55 cc             	sub    edx,DWORD PTR [ebp-0x34]
  19b7bd:	3b 55 ec             	cmp    edx,DWORD PTR [ebp-0x14]
  19b7c0:	73 03                	jae    19b7c5 <road_object_contact_detect+0x419>
  19b7c2:	03 55 cc             	add    edx,DWORD PTR [ebp-0x34]
  19b7c5:	0f bf 42 02          	movsx  eax,WORD PTR [edx+0x2]
  19b7c9:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19b7cc:	89 87 76 ce 04 00    	mov    DWORD PTR [edi+0x4ce76],eax
  19b7d2:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19b7d5:	3b 55 e8             	cmp    edx,DWORD PTR [ebp-0x18]
  19b7d8:	73 03                	jae    19b7dd <road_object_contact_detect+0x431>
  19b7da:	8d 42 0e             	lea    eax,[edx+0xe]
  19b7dd:	0f bf 40 02          	movsx  eax,WORD PTR [eax+0x2]
  19b7e1:	89 87 7a ce 04 00    	mov    DWORD PTR [edi+0x4ce7a],eax
  19b7e7:	0f b7 12             	movzx  edx,WORD PTR [edx]
  19b7ea:	8b 8c 97 a4 7a 06 00 	mov    ecx,DWORD PTR [edi+edx*4+0x67aa4]
  19b7f1:	2b 45 d4             	sub    eax,DWORD PTR [ebp-0x2c]
  19b7f4:	89 45 c4             	mov    DWORD PTR [ebp-0x3c],eax
  19b7f7:	0f b7 01             	movzx  eax,WORD PTR [ecx]
  19b7fa:	66 83 f8 ff          	cmp    ax,0xffff
  19b7fe:	0f 84 c6 00 00 00    	je     19b8ca <road_object_contact_detect+0x51e>
  19b804:	66 3d ff 0f          	cmp    ax,0xfff
  19b808:	0f 87 b4 00 00 00    	ja     19b8c2 <road_object_contact_detect+0x516>
  19b80e:	6b c0 24             	imul   eax,eax,0x24
  19b811:	8d 84 07 ee bc 04 00 	lea    eax,[edi+eax*1+0x4bcee]
  19b818:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19b81b:	66 8b 00             	mov    ax,WORD PTR [eax]
  19b81e:	66 89 45 f0          	mov    WORD PTR [ebp-0x10],ax
  19b822:	66 c1 e8 0c          	shr    ax,0xc
  19b826:	66 83 f8 03          	cmp    ax,0x3
  19b82a:	0f 85 92 00 00 00    	jne    19b8c2 <road_object_contact_detect+0x516>
  19b830:	0f b7 41 06          	movzx  eax,WORD PTR [ecx+0x6]
  19b834:	89 45 c8             	mov    DWORD PTR [ebp-0x38],eax
  19b837:	01 f0                	add    eax,esi
  19b839:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19b83c:	39 45 d8             	cmp    DWORD PTR [ebp-0x28],eax
  19b83f:	7f 14                	jg     19b855 <road_object_contact_detect+0x4a9>
  19b841:	8d 97 7e ce 04 00    	lea    edx,[edi+0x4ce7e]
  19b847:	89 55 dc             	mov    DWORD PTR [ebp-0x24],edx
  19b84a:	3b 87 86 ce 04 00    	cmp    eax,DWORD PTR [edi+0x4ce86]
  19b850:	0f 9d c0             	setge  al
  19b853:	eb 15                	jmp    19b86a <road_object_contact_detect+0x4be>
  19b855:	8d 97 92 ce 04 00    	lea    edx,[edi+0x4ce92]
  19b85b:	89 55 dc             	mov    DWORD PTR [ebp-0x24],edx
  19b85e:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19b861:	3b 87 9a ce 04 00    	cmp    eax,DWORD PTR [edi+0x4ce9a]
  19b867:	0f 9c c0             	setl   al
  19b86a:	84 c0                	test   al,al
  19b86c:	75 54                	jne    19b8c2 <road_object_contact_detect+0x516>
  19b86e:	8b 55 dc             	mov    edx,DWORD PTR [ebp-0x24]
  19b871:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19b874:	89 42 08             	mov    DWORD PTR [edx+0x8],eax
  19b877:	0f b7 51 02          	movzx  edx,WORD PTR [ecx+0x2]
  19b87b:	89 d0                	mov    eax,edx
  19b87d:	8b 55 dc             	mov    edx,DWORD PTR [ebp-0x24]
  19b880:	89 02                	mov    DWORD PTR [edx],eax
  19b882:	8b 55 c8             	mov    edx,DWORD PTR [ebp-0x38]
  19b885:	0f af 55 c4          	imul   edx,DWORD PTR [ebp-0x3c]
  19b889:	89 d0                	mov    eax,edx
  19b88b:	c1 e0 10             	shl    eax,0x10
  19b88e:	c1 f8 16             	sar    eax,0x16
  19b891:	03 45 d4             	add    eax,DWORD PTR [ebp-0x2c]
  19b894:	0f b7 51 04          	movzx  edx,WORD PTR [ecx+0x4]
  19b898:	29 d0                	sub    eax,edx
  19b89a:	8b 55 dc             	mov    edx,DWORD PTR [ebp-0x24]
  19b89d:	89 42 04             	mov    DWORD PTR [edx+0x4],eax
  19b8a0:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19b8a3:	39 55 d8             	cmp    DWORD PTR [ebp-0x28],edx
  19b8a6:	7f 1a                	jg     19b8c2 <road_object_contact_detect+0x516>
  19b8a8:	8b 45 d0             	mov    eax,DWORD PTR [ebp-0x30]
  19b8ab:	0f bf 40 04          	movsx  eax,WORD PTR [eax+0x4]
  19b8af:	89 87 8a ce 04 00    	mov    DWORD PTR [edi+0x4ce8a],eax
  19b8b5:	8b 45 d0             	mov    eax,DWORD PTR [ebp-0x30]
  19b8b8:	0f bf 40 08          	movsx  eax,WORD PTR [eax+0x8]
  19b8bc:	89 87 8e ce 04 00    	mov    DWORD PTR [edi+0x4ce8e],eax
  19b8c2:	83 c1 08             	add    ecx,0x8
  19b8c5:	e9 2d ff ff ff       	jmp    19b7f7 <road_object_contact_detect+0x44b>
  19b8ca:	83 ee 40             	sub    esi,0x40
  19b8cd:	83 fe c0             	cmp    esi,0xffffffc0
  19b8d0:	0f 85 cf fe ff ff    	jne    19b7a5 <road_object_contact_detect+0x3f9>
  19b8d6:	8b 87 86 ce 04 00    	mov    eax,DWORD PTR [edi+0x4ce86]
  19b8dc:	3d ff ff ff 7f       	cmp    eax,0x7fffffff
  19b8e1:	74 71                	je     19b954 <road_object_contact_detect+0x5a8>
  19b8e3:	8b 8f 9a ce 04 00    	mov    ecx,DWORD PTR [edi+0x4ce9a]
  19b8e9:	81 f9 00 00 00 80    	cmp    ecx,0x80000000
  19b8ef:	74 63                	je     19b954 <road_object_contact_detect+0x5a8>
  19b8f1:	29 c8                	sub    eax,ecx
  19b8f3:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19b8f6:	83 f8 1f             	cmp    eax,0x1f
  19b8f9:	7f 59                	jg     19b954 <road_object_contact_detect+0x5a8>
  19b8fb:	8b 87 7e ce 04 00    	mov    eax,DWORD PTR [edi+0x4ce7e]
  19b901:	2d 90 01 00 00       	sub    eax,0x190
  19b906:	8b 53 44             	mov    edx,DWORD PTR [ebx+0x44]
  19b909:	8b b7 8a ce 04 00    	mov    esi,DWORD PTR [edi+0x4ce8a]
  19b90f:	01 c6                	add    esi,eax
  19b911:	89 75 dc             	mov    DWORD PTR [ebp-0x24],esi
  19b914:	8d 72 29             	lea    esi,[edx+0x29]
  19b917:	39 75 dc             	cmp    DWORD PTR [ebp-0x24],esi
  19b91a:	7f 38                	jg     19b954 <road_object_contact_detect+0x5a8>
  19b91c:	03 87 8e ce 04 00    	add    eax,DWORD PTR [edi+0x4ce8e]
  19b922:	83 ea 29             	sub    edx,0x29
  19b925:	39 d0                	cmp    eax,edx
  19b927:	7c 2b                	jl     19b954 <road_object_contact_detect+0x5a8>
  19b929:	8b b7 96 ce 04 00    	mov    esi,DWORD PTR [edi+0x4ce96]
  19b92f:	8b 87 82 ce 04 00    	mov    eax,DWORD PTR [edi+0x4ce82]
  19b935:	29 f0                	sub    eax,esi
  19b937:	c1 e0 10             	shl    eax,0x10
  19b93a:	99                   	cdq
  19b93b:	f7 7d f0             	idiv   DWORD PTR [ebp-0x10]
  19b93e:	89 43 68             	mov    DWORD PTR [ebx+0x68],eax
  19b941:	8b 55 d8             	mov    edx,DWORD PTR [ebp-0x28]
  19b944:	29 ca                	sub    edx,ecx
  19b946:	0f af d0             	imul   edx,eax
  19b949:	c1 e6 10             	shl    esi,0x10
  19b94c:	01 f2                	add    edx,esi
  19b94e:	89 93 ec 00 00 00    	mov    DWORD PTR [ebx+0xec],edx
  19b954:	83 7d e0 00          	cmp    DWORD PTR [ebp-0x20],0x0
  19b958:	0f 85 84 04 00 00    	jne    19bde2 <road_object_contact_detect+0xa36>
  19b95e:	31 c0                	xor    eax,eax
  19b960:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19b963:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19b966:	83 e0 c0             	and    eax,0xffffffc0
  19b969:	89 45 b0             	mov    DWORD PTR [ebp-0x50],eax
  19b96c:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19b96f:	89 87 98 cd 04 00    	mov    DWORD PTR [edi+0x4cd98],eax
  19b975:	83 c0 80             	add    eax,0xffffff80
  19b978:	0f 84 5a 04 00 00    	je     19bdd8 <road_object_contact_detect+0xa2c>
  19b97e:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19b981:	03 45 d8             	add    eax,DWORD PTR [ebp-0x28]
  19b984:	c1 e8 06             	shr    eax,0x6
  19b987:	6b c0 0e             	imul   eax,eax,0xe
  19b98a:	03 45 ec             	add    eax,DWORD PTR [ebp-0x14]
  19b98d:	8b 75 e8             	mov    esi,DWORD PTR [ebp-0x18]
  19b990:	39 f0                	cmp    eax,esi
  19b992:	72 07                	jb     19b99b <road_object_contact_detect+0x5ef>
  19b994:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19b997:	29 f2                	sub    edx,esi
  19b999:	01 d0                	add    eax,edx
  19b99b:	0f bf 70 02          	movsx  esi,WORD PTR [eax+0x2]
  19b99f:	66 89 75 d4          	mov    WORD PTR [ebp-0x2c],si
  19b9a3:	89 75 d0             	mov    DWORD PTR [ebp-0x30],esi
  19b9a6:	89 b7 76 ce 04 00    	mov    DWORD PTR [edi+0x4ce76],esi
  19b9ac:	8d 50 0e             	lea    edx,[eax+0xe]
  19b9af:	3b 55 e8             	cmp    edx,DWORD PTR [ebp-0x18]
  19b9b2:	72 03                	jb     19b9b7 <road_object_contact_detect+0x60b>
  19b9b4:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19b9b7:	0f bf 52 02          	movsx  edx,WORD PTR [edx+0x2]
  19b9bb:	66 89 55 cc          	mov    WORD PTR [ebp-0x34],dx
  19b9bf:	89 97 7a ce 04 00    	mov    DWORD PTR [edi+0x4ce7a],edx
  19b9c5:	0f b7 00             	movzx  eax,WORD PTR [eax]
  19b9c8:	8b 84 87 a4 7a 06 00 	mov    eax,DWORD PTR [edi+eax*4+0x67aa4]
  19b9cf:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19b9d2:	8b 45 b0             	mov    eax,DWORD PTR [ebp-0x50]
  19b9d5:	03 45 d8             	add    eax,DWORD PTR [ebp-0x28]
  19b9d8:	89 45 b4             	mov    DWORD PTR [ebp-0x4c],eax
  19b9db:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19b9de:	0f b7 00             	movzx  eax,WORD PTR [eax]
  19b9e1:	66 83 f8 ff          	cmp    ax,0xffff
  19b9e5:	0f 84 e4 03 00 00    	je     19bdcf <road_object_contact_detect+0xa23>
  19b9eb:	66 3d ff 0f          	cmp    ax,0xfff
  19b9ef:	77 0a                	ja     19b9fb <road_object_contact_detect+0x64f>
  19b9f1:	6b c0 24             	imul   eax,eax,0x24
  19b9f4:	ba ee bc 04 00       	mov    edx,0x4bcee
  19b9f9:	eb 0d                	jmp    19ba08 <road_object_contact_detect+0x65c>
  19b9fb:	2d 00 10 00 00       	sub    eax,0x1000
  19ba00:	6b c0 24             	imul   eax,eax,0x24
  19ba03:	ba be 95 02 00       	mov    edx,0x295be
  19ba08:	01 d0                	add    eax,edx
  19ba0a:	01 f8                	add    eax,edi
  19ba0c:	66 8b 50 02          	mov    dx,WORD PTR [eax+0x2]
  19ba10:	66 d1 ea             	shr    dx,1
  19ba13:	0f b7 f2             	movzx  esi,dx
  19ba16:	89 75 dc             	mov    DWORD PTR [ebp-0x24],esi
  19ba19:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19ba1c:	0f b7 76 06          	movzx  esi,WORD PTR [esi+0x6]
  19ba20:	89 75 c8             	mov    DWORD PTR [ebp-0x38],esi
  19ba23:	8b 75 b4             	mov    esi,DWORD PTR [ebp-0x4c]
  19ba26:	8b 4d c8             	mov    ecx,DWORD PTR [ebp-0x38]
  19ba29:	01 f1                	add    ecx,esi
  19ba2b:	8b 75 dc             	mov    esi,DWORD PTR [ebp-0x24]
  19ba2e:	01 ce                	add    esi,ecx
  19ba30:	8b 55 e4             	mov    edx,DWORD PTR [ebp-0x1c]
  19ba33:	39 d6                	cmp    esi,edx
  19ba35:	0f 8c 8b 03 00 00    	jl     19bdc6 <road_object_contact_detect+0xa1a>
  19ba3b:	2b 4d dc             	sub    ecx,DWORD PTR [ebp-0x24]
  19ba3e:	83 c2 14             	add    edx,0x14
  19ba41:	39 d1                	cmp    ecx,edx
  19ba43:	0f 8f 7d 03 00 00    	jg     19bdc6 <road_object_contact_detect+0xa1a>
  19ba49:	89 8f 9c cd 04 00    	mov    DWORD PTR [edi+0x4cd9c],ecx
  19ba4f:	89 97 a0 cd 04 00    	mov    DWORD PTR [edi+0x4cda0],edx
  19ba55:	66 8b 30             	mov    si,WORD PTR [eax]
  19ba58:	66 89 75 c4          	mov    WORD PTR [ebp-0x3c],si
  19ba5c:	66 89 b7 74 ce 04 00 	mov    WORD PTR [edi+0x4ce74],si
  19ba63:	8d 70 04             	lea    esi,[eax+0x4]
  19ba66:	83 c0 24             	add    eax,0x24
  19ba69:	89 45 bc             	mov    DWORD PTR [ebp-0x44],eax
  19ba6c:	0f bf 45 cc          	movsx  eax,WORD PTR [ebp-0x34]
  19ba70:	0f bf 55 d4          	movsx  edx,WORD PTR [ebp-0x2c]
  19ba74:	29 d0                	sub    eax,edx
  19ba76:	0f af 45 c8          	imul   eax,DWORD PTR [ebp-0x38]
  19ba7a:	c1 e0 10             	shl    eax,0x10
  19ba7d:	c1 f8 16             	sar    eax,0x16
  19ba80:	89 45 c8             	mov    DWORD PTR [ebp-0x38],eax
  19ba83:	3b 75 bc             	cmp    esi,DWORD PTR [ebp-0x44]
  19ba86:	0f 84 3a 03 00 00    	je     19bdc6 <road_object_contact_detect+0xa1a>
  19ba8c:	66 8b 16             	mov    dx,WORD PTR [esi]
  19ba8f:	66 81 fa 00 80       	cmp    dx,0x8000
  19ba94:	75 0c                	jne    19baa2 <road_object_contact_detect+0x6f6>
  19ba96:	66 81 7e 02 00 80    	cmp    WORD PTR [esi+0x2],0x8000
  19ba9c:	0f 84 24 03 00 00    	je     19bdc6 <road_object_contact_detect+0xa1a>
  19baa2:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
  19baa5:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19baa8:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19baab:	0f bf 40 02          	movsx  eax,WORD PTR [eax+0x2]
  19baaf:	2d 90 01 00 00       	sub    eax,0x190
  19bab4:	01 c2                	add    edx,eax
  19bab6:	8b 4d dc             	mov    ecx,DWORD PTR [ebp-0x24]
  19bab9:	83 c1 29             	add    ecx,0x29
  19babc:	66 39 ca             	cmp    dx,cx
  19babf:	0f 8f f9 02 00 00    	jg     19bdbe <road_object_contact_detect+0xa12>
  19bac5:	66 03 46 04          	add    ax,WORD PTR [esi+0x4]
  19bac9:	8b 4d dc             	mov    ecx,DWORD PTR [ebp-0x24]
  19bacc:	8d 51 d7             	lea    edx,[ecx-0x29]
  19bacf:	66 39 d0             	cmp    ax,dx
  19bad2:	0f 8c e6 02 00 00    	jl     19bdbe <road_object_contact_detect+0xa12>
  19bad8:	8b 45 c8             	mov    eax,DWORD PTR [ebp-0x38]
  19badb:	03 45 d0             	add    eax,DWORD PTR [ebp-0x30]
  19bade:	89 87 9e ce 04 00    	mov    DWORD PTR [edi+0x4ce9e],eax
  19bae4:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19bae7:	0f bf 51 04          	movsx  edx,WORD PTR [ecx+0x4]
  19baeb:	29 c2                	sub    edx,eax
  19baed:	8b 4b 78             	mov    ecx,DWORD PTR [ebx+0x78]
  19baf0:	03 4b 60             	add    ecx,DWORD PTR [ebx+0x60]
  19baf3:	8b 43 7c             	mov    eax,DWORD PTR [ebx+0x7c]
  19baf6:	29 c8                	sub    eax,ecx
  19baf8:	c1 f8 10             	sar    eax,0x10
  19bafb:	66 8b 4e 02          	mov    cx,WORD PTR [esi+0x2]
  19baff:	01 d1                	add    ecx,edx
  19bb01:	66 39 c1             	cmp    cx,ax
  19bb04:	0f 8f b4 02 00 00    	jg     19bdbe <road_object_contact_detect+0xa12>
  19bb0a:	83 e8 2e             	sub    eax,0x2e
  19bb0d:	66 8b 4e 06          	mov    cx,WORD PTR [esi+0x6]
  19bb11:	01 d1                	add    ecx,edx
  19bb13:	66 39 c8             	cmp    ax,cx
  19bb16:	0f 8f a2 02 00 00    	jg     19bdbe <road_object_contact_detect+0xa12>
  19bb1c:	8b 45 c4             	mov    eax,DWORD PTR [ebp-0x3c]
  19bb1f:	66 c1 e8 0c          	shr    ax,0xc
  19bb23:	66 89 45 e4          	mov    WORD PTR [ebp-0x1c],ax
  19bb27:	0f b7 c0             	movzx  eax,ax
  19bb2a:	50                   	push   eax
  19bb2b:	52                   	push   edx
  19bb2c:	56                   	push   esi
  19bb2d:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19bb30:	89 da                	mov    edx,ebx
  19bb32:	89 f8                	mov    eax,edi
  19bb34:	e8 c9 f7 ff ff       	call   19b302 <record_impact>
  19bb39:	c7 87 eb 3a 02 00 68 	mov    DWORD PTR [edi+0x23aeb],0x168
  19bb40:	01 00 00
  19bb43:	83 c4 0c             	add    esp,0xc
  19bb46:	66 83 7d e4 01       	cmp    WORD PTR [ebp-0x1c],0x1
  19bb4b:	0f 87 e2 00 00 00    	ja     19bc33 <road_object_contact_detect+0x887>
  19bb51:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19bb54:	0f bf 50 02          	movsx  edx,WORD PTR [eax+0x2]
  19bb58:	81 ea 90 01 00 00    	sub    edx,0x190
  19bb5e:	66 83 7d e4 00       	cmp    WORD PTR [ebp-0x1c],0x0
  19bb63:	75 25                	jne    19bb8a <road_object_contact_detect+0x7de>
  19bb65:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19bb6b:	66 c7 87 ed 3a 02 00 	mov    WORD PTR [edi+0x23aed],0xc20
  19bb72:	20 0c
  19bb74:	0d 00 00 02 00       	or     eax,0x20000
  19bb79:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19bb7f:	66 8b 06             	mov    ax,WORD PTR [esi]
  19bb82:	01 d0                	add    eax,edx
  19bb84:	66 39 45 dc          	cmp    WORD PTR [ebp-0x24],ax
  19bb88:	7d 04                	jge    19bb8e <road_object_contact_detect+0x7e2>
  19bb8a:	31 c9                	xor    ecx,ecx
  19bb8c:	eb 19                	jmp    19bba7 <road_object_contact_detect+0x7fb>
  19bb8e:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
  19bb92:	01 d0                	add    eax,edx
  19bb94:	66 39 45 dc          	cmp    WORD PTR [ebp-0x24],ax
  19bb98:	7f f0                	jg     19bb8a <road_object_contact_detect+0x7de>
  19bb9a:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19bb9d:	01 c0                	add    eax,eax
  19bb9f:	31 c9                	xor    ecx,ecx
  19bba1:	3b 43 34             	cmp    eax,DWORD PTR [ebx+0x34]
  19bba4:	0f 9f c1             	setg   cl
  19bba7:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19bbad:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19bbb0:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19bbb3:	66 81 38 ff 0f       	cmp    WORD PTR [eax],0xfff
  19bbb8:	7f 20                	jg     19bbda <road_object_contact_detect+0x82e>
  19bbba:	85 c9                	test   ecx,ecx
  19bbbc:	75 2a                	jne    19bbe8 <road_object_contact_detect+0x83c>
  19bbbe:	83 bb 3c 01 00 00 00 	cmp    DWORD PTR [ebx+0x13c],0x0
  19bbc5:	7e 17                	jle    19bbde <road_object_contact_detect+0x832>
  19bbc7:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19bbca:	25 ff ff fd ff       	and    eax,0xfffdffff
  19bbcf:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19bbd5:	e9 08 02 00 00       	jmp    19bde2 <road_object_contact_detect+0xa36>
  19bbda:	85 c9                	test   ecx,ecx
  19bbdc:	75 0a                	jne    19bbe8 <road_object_contact_detect+0x83c>
  19bbde:	66 83 bb a6 00 00 00 	cmp    WORD PTR [ebx+0xa6],0xf
  19bbe5:	0f
  19bbe6:	7e 1b                	jle    19bc03 <road_object_contact_detect+0x857>
  19bbe8:	66 c7 87 ed 3a 02 00 	mov    WORD PTR [edi+0x23aed],0x0
  19bbef:	00 00
  19bbf1:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19bbf4:	25 ff ff 7d ff       	and    eax,0xff7dffff
  19bbf9:	0d 00 00 80 00       	or     eax,0x800000
  19bbfe:	e9 a8 01 00 00       	jmp    19bdab <road_object_contact_detect+0x9ff>
  19bc03:	66 8b 0e             	mov    cx,WORD PTR [esi]
  19bc06:	66 8b 76 04          	mov    si,WORD PTR [esi+0x4]
  19bc0a:	29 ce                	sub    esi,ecx
  19bc0c:	66 d1 fe             	sar    si,1
  19bc0f:	01 d1                	add    ecx,edx
  19bc11:	01 ce                	add    esi,ecx
  19bc13:	0f bf f6             	movsx  esi,si
  19bc16:	ba 00 00 20 00       	mov    edx,0x200000
  19bc1b:	3b 75 dc             	cmp    esi,DWORD PTR [ebp-0x24]
  19bc1e:	7d 05                	jge    19bc25 <road_object_contact_detect+0x879>
  19bc20:	ba 00 00 40 00       	mov    edx,0x400000
  19bc25:	0b 55 e4             	or     edx,DWORD PTR [ebp-0x1c]
  19bc28:	89 93 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],edx
  19bc2e:	e9 7e 01 00 00       	jmp    19bdb1 <road_object_contact_detect+0xa05>
  19bc33:	66 83 7d e4 02       	cmp    WORD PTR [ebp-0x1c],0x2
  19bc38:	75 3e                	jne    19bc78 <road_object_contact_detect+0x8cc>
  19bc3a:	83 bb 3c 01 00 00 00 	cmp    DWORD PTR [ebx+0x13c],0x0
  19bc41:	0f 8f 9b 01 00 00    	jg     19bde2 <road_object_contact_detect+0xa36>
  19bc47:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19bc4a:	85 c0                	test   eax,eax
  19bc4c:	0f 84 90 01 00 00    	je     19bde2 <road_object_contact_detect+0xa36>
  19bc52:	3d ff 7f 02 00       	cmp    eax,0x27fff
  19bc57:	0f 8e 54 01 00 00    	jle    19bdb1 <road_object_contact_detect+0xa05>
  19bc5d:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19bc63:	a9 00 00 00 06       	test   eax,0x6000000
  19bc68:	0f 85 43 01 00 00    	jne    19bdb1 <road_object_contact_detect+0xa05>
  19bc6e:	0d 00 00 08 00       	or     eax,0x80000
  19bc73:	e9 33 01 00 00       	jmp    19bdab <road_object_contact_detect+0x9ff>
  19bc78:	66 83 7d e4 06       	cmp    WORD PTR [ebp-0x1c],0x6
  19bc7d:	75 5c                	jne    19bcdb <road_object_contact_detect+0x92f>
  19bc7f:	f6 83 cc 00 00 00 02 	test   BYTE PTR [ebx+0xcc],0x2
  19bc86:	0f 84 25 01 00 00    	je     19bdb1 <road_object_contact_detect+0xa05>
  19bc8c:	66 8b 87 8b bb 05 00 	mov    ax,WORD PTR [edi+0x5bb8b]
  19bc93:	66 39 83 a2 00 00 00 	cmp    WORD PTR [ebx+0xa2],ax
  19bc9a:	0f 85 11 01 00 00    	jne    19bdb1 <road_object_contact_detect+0xa05>
  19bca0:	8b 87 ff ba 05 00    	mov    eax,DWORD PTR [edi+0x5baff]
  19bca6:	8b 97 fb ba 05 00    	mov    edx,DWORD PTR [edi+0x5bafb]
  19bcac:	8d 94 d7 03 bb 05 00 	lea    edx,[edi+edx*8+0x5bb03]
  19bcb3:	39 d0                	cmp    eax,edx
  19bcb5:	0f 8d f6 00 00 00    	jge    19bdb1 <road_object_contact_detect+0xa05>
  19bcbb:	8b 48 04             	mov    ecx,DWORD PTR [eax+0x4]
  19bcbe:	8b 50 0c             	mov    edx,DWORD PTR [eax+0xc]
  19bcc1:	66 81 41 04 00 40    	add    WORD PTR [ecx+0x4],0x4000
  19bcc7:	66 81 6a 04 00 40    	sub    WORD PTR [edx+0x4],0x4000
  19bccd:	83 c0 08             	add    eax,0x8
  19bcd0:	89 87 ff ba 05 00    	mov    DWORD PTR [edi+0x5baff],eax
  19bcd6:	e9 d6 00 00 00       	jmp    19bdb1 <road_object_contact_detect+0xa05>
  19bcdb:	66 83 7d e4 08       	cmp    WORD PTR [ebp-0x1c],0x8
  19bce0:	0f 85 a5 00 00 00    	jne    19bd8b <road_object_contact_detect+0x9df>
  19bce6:	f6 83 cc 00 00 00 01 	test   BYTE PTR [ebx+0xcc],0x1
  19bced:	0f 84 ef 00 00 00    	je     19bde2 <road_object_contact_detect+0xa36>
  19bcf3:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19bcf6:	3b 83 10 01 00 00    	cmp    eax,DWORD PTR [ebx+0x110]
  19bcfc:	0f 84 e0 00 00 00    	je     19bde2 <road_object_contact_detect+0xa36>
  19bd02:	83 bb 14 01 00 00 ff 	cmp    DWORD PTR [ebx+0x114],0xffffffff
  19bd09:	0f 85 d3 00 00 00    	jne    19bde2 <road_object_contact_detect+0xa36>
  19bd0f:	31 f6                	xor    esi,esi
  19bd11:	89 b3 0c 01 00 00    	mov    DWORD PTR [ebx+0x10c],esi
  19bd17:	89 83 10 01 00 00    	mov    DWORD PTR [ebx+0x110],eax
  19bd1d:	0f b7 87 ca 29 05 00 	movzx  eax,WORD PTR [edi+0x529ca]
  19bd24:	39 45 e0             	cmp    DWORD PTR [ebp-0x20],eax
  19bd27:	73 14                	jae    19bd3d <road_object_contact_detect+0x991>
  19bd29:	8b 75 e0             	mov    esi,DWORD PTR [ebp-0x20]
  19bd2c:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19bd2f:	3b 8c f7 cc 29 05 00 	cmp    ecx,DWORD PTR [edi+esi*8+0x529cc]
  19bd36:	74 0f                	je     19bd47 <road_object_contact_detect+0x99b>
  19bd38:	ff 45 e0             	inc    DWORD PTR [ebp-0x20]
  19bd3b:	eb e7                	jmp    19bd24 <road_object_contact_detect+0x978>
  19bd3d:	3b 45 e0             	cmp    eax,DWORD PTR [ebp-0x20]
  19bd40:	75 05                	jne    19bd47 <road_object_contact_detect+0x99b>
  19bd42:	e8 aa f5 ff ff       	call   19b2f1 <road_object_contact_flash>
  19bd47:	66 8b 97 6c 80 06 00 	mov    dx,WORD PTR [edi+0x6806c]
  19bd4e:	8b 87 a2 ce 04 00    	mov    eax,DWORD PTR [edi+0x4cea2]
  19bd54:	83 f8 ff             	cmp    eax,0xffffffff
  19bd57:	75 07                	jne    19bd60 <road_object_contact_detect+0x9b4>
  19bd59:	0f b6 87 5c 80 06 00 	movzx  eax,BYTE PTR [edi+0x6805c]
  19bd60:	40                   	inc    eax
  19bd61:	3d ff 00 00 00       	cmp    eax,0xff
  19bd66:	7e 02                	jle    19bd6a <road_object_contact_detect+0x9be>
  19bd68:	31 c0                	xor    eax,eax
  19bd6a:	89 87 a2 ce 04 00    	mov    DWORD PTR [edi+0x4cea2],eax
  19bd70:	0f b6 84 07 a6 ce 04 	movzx  eax,BYTE PTR [edi+eax*1+0x4cea6]
  19bd77:	00
  19bd78:	89 83 14 01 00 00    	mov    DWORD PTR [ebx+0x114],eax
  19bd7e:	66 83 fa 01          	cmp    dx,0x1
  19bd82:	75 2d                	jne    19bdb1 <road_object_contact_detect+0xa05>
  19bd84:	83 f8 02             	cmp    eax,0x2
  19bd87:	74 c5                	je     19bd4e <road_object_contact_detect+0x9a2>
  19bd89:	eb 26                	jmp    19bdb1 <road_object_contact_detect+0xa05>
  19bd8b:	66 83 7d e4 09       	cmp    WORD PTR [ebp-0x1c],0x9
  19bd90:	75 1f                	jne    19bdb1 <road_object_contact_detect+0xa05>
  19bd92:	81 7b 2c ff 7f 02 00 	cmp    DWORD PTR [ebx+0x2c],0x27fff
  19bd99:	7e 16                	jle    19bdb1 <road_object_contact_detect+0xa05>
  19bd9b:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19bda1:	a9 00 00 00 06       	test   eax,0x6000000
  19bda6:	75 09                	jne    19bdb1 <road_object_contact_detect+0xa05>
  19bda8:	80 cc 80             	or     ah,0x80
  19bdab:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19bdb1:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
  19bdb4:	53                   	push   ebx
  19bdb5:	e8 25 f5 ff ff       	call   19b2df <road_object_contact_sound>
  19bdba:	5a                   	pop    edx
  19bdbb:	59                   	pop    ecx
  19bdbc:	eb 24                	jmp    19bde2 <road_object_contact_detect+0xa36>
  19bdbe:	83 c6 08             	add    esi,0x8
  19bdc1:	e9 bd fc ff ff       	jmp    19ba83 <road_object_contact_detect+0x6d7>
  19bdc6:	83 45 f0 08          	add    DWORD PTR [ebp-0x10],0x8
  19bdca:	e9 0c fc ff ff       	jmp    19b9db <road_object_contact_detect+0x62f>
  19bdcf:	83 45 d8 40          	add    DWORD PTR [ebp-0x28],0x40
  19bdd3:	e9 94 fb ff ff       	jmp    19b96c <road_object_contact_detect+0x5c0>
  19bdd8:	c7 87 98 cd 04 00 40 	mov    DWORD PTR [edi+0x4cd98],0x40
  19bddf:	00 00 00
  19bde2:	81 c3 48 01 00 00    	add    ebx,0x148
  19bde8:	39 5d b8             	cmp    DWORD PTR [ebp-0x48],ebx
  19bdeb:	0f 85 fb f5 ff ff    	jne    19b3ec <road_object_contact_detect+0x40>
  19bdf1:	8d 65 f4             	lea    esp,[ebp-0xc]
  19bdf4:	5b                   	pop    ebx
  19bdf5:	5e                   	pop    esi
  19bdf6:	5f                   	pop    edi
  19bdf7:	5d                   	pop    ebp
  19bdf8:	c3                   	ret
