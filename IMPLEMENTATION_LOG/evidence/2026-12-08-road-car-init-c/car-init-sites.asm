
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000723b5 <.data+0x723b5>:
   723b5:	e8 ee 38 00 00       	call   0x75ca8
   723ba:	e8 0b 3d 00 00       	call   0x760ca
   723bf:	e8 aa e0 fe ff       	call   0x6046e
   723c4:	e8 01 00 fc ff       	call   0x323ca
   723c9:	e8 c8 4e ff ff       	call   0x67296
   723ce:	e8 a6 e1 fe ff       	call   0x60579
   723d3:	e8 dc 78 ff ff       	call   0x69cb4
   723d8:	e8 c2 3a 00 00       	call   0x75e9f
   723dd:	e8 98 3a 00 00       	call   0x75e7a
   723e2:	e8 6d fb fc ff       	call   0x41f54
   723e7:	e8 44 48 fc ff       	call   0x36c30
   723ec:	e8 9f b7 fc ff       	call   0x3db90
   723f1:	e8 f2 3b fe ff       	call   0x55fe8
   723f6:	e8 28 34 00 00       	call   0x75823
   723fb:	e8 95 4c ff ff       	call   0x67095
   72400:	e8 32 74 ff ff       	call   0x69837
   72405:	e8 9a 87 fe ff       	call   0x5aba4
   7240a:	e8 0b e3 fe ff       	call   0x6071a
   7240f:	e8 b0 eb fd ff       	call   0x50fc4
   72414:	e8 9b 27 fe ff       	call   0x54bb4
   72419:	e8 ef f5 ff ff       	call   0x71a0d

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006046e <.data+0x6046e>:
   6046e:	c7 05 6a 26 05 00 00 	mov    DWORD PTR ds:0x5266a,0x0
   60475:	00 00 00
   60478:	c7 05 da 11 05 00 00 	mov    DWORD PTR ds:0x511da,0x0
   6047f:	00 00 00
   60482:	c7 05 de 11 05 00 00 	mov    DWORD PTR ds:0x511de,0x0
   60489:	00 00 00
   6048c:	c7 05 e2 11 05 00 00 	mov    DWORD PTR ds:0x511e2,0x0
   60493:	00 00 00
   60496:	c7 05 71 27 05 00 00 	mov    DWORD PTR ds:0x52771,0x0
   6049d:	00 00 00
   604a0:	c6 05 6a 3d 02 00 ff 	mov    BYTE PTR ds:0x23d6a,0xff
   604a7:	c6 05 6b 3d 02 00 ff 	mov    BYTE PTR ds:0x23d6b,0xff
   604ae:	c6 05 6c 3d 02 00 ff 	mov    BYTE PTR ds:0x23d6c,0xff
   604b5:	c6 05 6d 3d 02 00 ff 	mov    BYTE PTR ds:0x23d6d,0xff
   604bc:	be 38 ec 04 00       	mov    esi,0x4ec38
   604c1:	bf 98 f6 04 00       	mov    edi,0x4f698
   604c6:	b9 08 00 00 00       	mov    ecx,0x8
   604cb:	51                   	push   ecx
   604cc:	b9 48 01 00 00       	mov    ecx,0x148
   604d1:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   604d3:	59                   	pop    ecx
   604d4:	81 3e 6d 65 6c 00    	cmp    DWORD PTR [esi],0x6c656d
   604da:	75 30                	jne    0x6050c
   604dc:	83 c6 04             	add    esi,0x4
   604df:	e2 ea                	loop   0x604cb
   604e1:	be 98 f6 04 00       	mov    esi,0x4f698
   604e6:	b9 08 00 00 00       	mov    ecx,0x8
   604eb:	8b 46 54             	mov    eax,DWORD PTR [esi+0x54]
   604ee:	89 46 5c             	mov    DWORD PTR [esi+0x5c],eax
   604f1:	8b 46 34             	mov    eax,DWORD PTR [esi+0x34]
   604f4:	89 46 3c             	mov    DWORD PTR [esi+0x3c],eax
   604f7:	8b 86 cc 00 00 00    	mov    eax,DWORD PTR [esi+0xcc]
   604fd:	89 86 d0 00 00 00    	mov    DWORD PTR [esi+0xd0],eax
   60503:	81 c6 48 01 00 00    	add    esi,0x148
   60509:	e2 e0                	loop   0x604eb
   6050b:	c3                   	ret
   6050c:	50                   	push   eax
   6050d:	57                   	push   edi
   6050e:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   60515:	46 01 00
   60518:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   6051f:	00 00 00
   60522:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   60529:	00 00 00
   6052c:	b8 00 00 00 00       	mov    eax,0x0
   60531:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   60537:	83 c0 00             	add    eax,0x0
   6053a:	bf 00 00 0a 00       	mov    edi,0xa0000
   6053f:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   60545:	03 f8                	add    edi,eax
   60547:	b8 53 27 05 00       	mov    eax,0x52753
   6054c:	e8 dc 1b fc ff       	call   0x2212d
   60551:	eb 1a                	jmp    0x6056d
   60553:	63 61 72             	arpl   WORD PTR [ecx+0x72],esp
   60556:	20 69 6e             	and    BYTE PTR [ecx+0x6e],ch
   60559:	69 74 20 77 72 6f 6e 	imul   esi,DWORD PTR [eax+eiz*1+0x77],0x676e6f72
   60560:	67
   60561:	20 73 69             	and    BYTE PTR [ebx+0x69],dh
   60564:	7a 65                	jp     0x605cb
   60566:	20 74 61 62          	and    BYTE PTR [ecx+eiz*2+0x62],dh
   6056a:	6c                   	ins    BYTE PTR es:[edi],dx
   6056b:	65 ff 5f 58          	call   FWORD PTR gs:[edi+0x58]
   6056f:	eb 9b                	jmp    0x6050c
	...
   60579:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   6057e:	2d fe 84 06 00       	sub    eax,0x684fe
   60583:	99                   	cdq
   60584:	bb 0e 00 00 00       	mov    ebx,0xe
   60589:	f7 fb                	idiv   ebx
   6058b:	c1 e0 06             	shl    eax,0x6
   6058e:	2d e8 03 00 00       	sub    eax,0x3e8
   60593:	bb b8 27 05 00       	mov    ebx,0x527b8
   60598:	be 98 f6 04 00       	mov    esi,0x4f698
   6059d:	b9 08 00 00 00       	mov    ecx,0x8
   605a2:	8b 13                	mov    edx,DWORD PTR [ebx]
   605a4:	03 d0                	add    edx,eax
   605a6:	89 56 24             	mov    DWORD PTR [esi+0x24],edx
   605a9:	83 c3 04             	add    ebx,0x4
   605ac:	81 c6 48 01 00 00    	add    esi,0x148
   605b2:	e2 ee                	loop   0x605a2
   605b4:	c3                   	ret
   605b5:	87 db                	xchg   ebx,ebx
   605b7:	90                   	nop
   605b8:	00 00                	add    BYTE PTR [eax],al
   605ba:	00 00                	add    BYTE PTR [eax],al
   605bc:	40                   	inc    eax
   605bd:	00 00                	add    BYTE PTR [eax],al
   605bf:	00 80 00 00 00 c0    	add    BYTE PTR [eax-0x40000000],al
   605c5:	00 00                	add    BYTE PTR [eax],al
   605c7:	00 00                	add    BYTE PTR [eax],al
   605c9:	01 00                	add    DWORD PTR [eax],eax
   605cb:	00 40 01             	add    BYTE PTR [eax+0x1],al
   605ce:	00 00                	add    BYTE PTR [eax],al
   605d0:	80 01 00             	add    BYTE PTR [ecx],0x0
   605d3:	00 c0                	add    al,al
   605d5:	01 00                	add    DWORD PTR [eax],eax
	...

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000323ca <.data+0x323ca>:
   323ca:	b8 08 00 00 00       	mov    eax,0x8
   323cf:	83 f8 08             	cmp    eax,0x8
   323d2:	0f 85 4e 03 00 00    	jne    0x32726
   323d8:	be 00 00 0a 00       	mov    esi,0xa0000
   323dd:	2b 35 55 01 00 00    	sub    esi,DWORD PTR ds:0x155
   323e3:	81 c6 00 fa 00 00    	add    esi,0xfa00
   323e9:	bf a4 c3 05 00       	mov    edi,0x5c3a4
   323ee:	b9 80 00 00 00       	mov    ecx,0x80
   323f3:	b8 08 00 00 00       	mov    eax,0x8
   323f8:	bd c0 01 00 00       	mov    ebp,0x1c0
   323fd:	50                   	push   eax
   323fe:	8b 1e                	mov    ebx,DWORD PTR [esi]
   32400:	69 db 48 01 00 00    	imul   ebx,ebx,0x148
   32406:	81 c3 98 f6 04 00    	add    ebx,0x4f698
   3240c:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
   32412:	83 e0 fc             	and    eax,0xfffffffc
   32415:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
   3241b:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   3241e:	83 e0 03             	and    eax,0x3
   32421:	09 83 cc 00 00 00    	or     DWORD PTR [ebx+0xcc],eax
   32427:	0f ba e0 01          	bt     eax,0x1
   3242b:	73 14                	jae    0x32441
   3242d:	0f b7 83 b6 00 00 00 	movzx  eax,WORD PTR [ebx+0xb6]
   32434:	a3 75 27 05 00       	mov    ds:0x52775,eax
   32439:	83 c0 30             	add    eax,0x30
   3243c:	a2 0d 66 04 00       	mov    ds:0x4660d,al
   32441:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   32444:	eb 04                	jmp    0x3244a
   32446:	14 00                	adc    al,0x0
   32448:	00 00                	add    BYTE PTR [eax],al
   3244a:	89 83 c8 00 00 00    	mov    DWORD PTR [ebx+0xc8],eax
   32450:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
   32453:	89 4b 44             	mov    DWORD PTR [ebx+0x44],ecx
   32456:	f7 d9                	neg    ecx
   32458:	89 1f                	mov    DWORD PTR [edi],ebx
   3245a:	8b 1e                	mov    ebx,DWORD PTR [esi]
   3245c:	89 2c 9d b8 27 05 00 	mov    DWORD PTR [ebx*4+0x527b8],ebp
   32463:	83 ed 40             	sub    ebp,0x40
   32466:	83 c6 18             	add    esi,0x18
   32469:	83 c7 10             	add    edi,0x10
   3246c:	58                   	pop    eax
   3246d:	48                   	dec    eax
   3246e:	75 8d                	jne    0x323fd
   32470:	81 7e 13 78 56 34 12 	cmp    DWORD PTR [esi+0x13],0x12345678
   32477:	0f 85 52 02 00 00    	jne    0x326cf
   3247d:	c7 46 13 00 00 00 00 	mov    DWORD PTR [esi+0x13],0x0
   32484:	8a 06                	mov    al,BYTE PTR [esi]
   32486:	a2 ae 46 02 00       	mov    ds:0x246ae,al
   3248b:	8a 46 01             	mov    al,BYTE PTR [esi+0x1]
   3248e:	a2 af 46 02 00       	mov    ds:0x246af,al
   32493:	8a 46 02             	mov    al,BYTE PTR [esi+0x2]
   32496:	a2 b0 46 02 00       	mov    ds:0x246b0,al
   3249b:	8b 46 03             	mov    eax,DWORD PTR [esi+0x3]
   3249e:	a3 9c 49 02 00       	mov    ds:0x2499c,eax
   324a3:	8b 46 0f             	mov    eax,DWORD PTR [esi+0xf]
   324a6:	f7 d0                	not    eax
   324a8:	a2 c0 ca 05 00       	mov    ds:0x5cac0,al
   324ad:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000326cf <.data+0x326cf>:
   326cf:	50                   	push   eax
   326d0:	57                   	push   edi
   326d1:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   326d8:	46 01 00
   326db:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   326e2:	00 00 00
   326e5:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   326ec:	00 00 00
   326ef:	b8 64 00 00 00       	mov    eax,0x64
   326f4:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   326fa:	83 c0 32             	add    eax,0x32
   326fd:	bf 00 00 0a 00       	mov    edi,0xa0000
   32702:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   32708:	03 f8                	add    edi,eax
   3270a:	b8 16 49 02 00       	mov    eax,0x24916
   3270f:	e8 19 fa fe ff       	call   0x2212d
   32714:	eb 0c                	jmp    0x32722
   32716:	77 72                	ja     0x3278a
   32718:	6f                   	outs   dx,DWORD PTR ds:[esi]
   32719:	6e                   	outs   dx,BYTE PTR ds:[esi]
   3271a:	67 20 70 61          	and    BYTE PTR [bx+si+0x61],dh
   3271e:	72 61                	jb     0x32781
   32720:	6d                   	ins    DWORD PTR es:[edi],dx
   32721:	ff 5f 58             	call   FWORD PTR [edi+0x58]
   32724:	eb a9                	jmp    0x326cf

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067296 <.data+0x67296>:
   67296:	a1 da 93 05 00       	mov    eax,ds:0x593da
   6729b:	f7 d0                	not    eax
   6729d:	0f b6 dc             	movzx  ebx,ah
   672a0:	6b db 05             	imul   ebx,ebx,0x5
   672a3:	02 d8                	add    bl,al
   672a5:	b9 15 cb 05 00       	mov    ecx,0x5cb15
   672aa:	80 3d c0 ca 05 00 00 	cmp    BYTE PTR ds:0x5cac0,0x0
   672b1:	75 05                	jne    0x672b8
   672b3:	b9 29 cb 05 00       	mov    ecx,0x5cb29
   672b8:	66 0f b6 04 19       	movzx  ax,BYTE PTR [ecx+ebx*1]
   672bd:	66 a3 4e 95 05 00    	mov    ds:0x5954e,ax
   672c3:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary

Contents of section .data:
 6a915 040405 05050405 05050505 05050505 05 ................
 6a925 050505 05030405 05050505 05050505 05 ................
 6a935 050505 05050505 05                   ........

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00069cb4 <.data+0x69cb4>:
   69cb4:	a1 da 93 05 00       	mov    eax,ds:0x593da
   69cb9:	f7 d0                	not    eax
   69cbb:	0f b6 dc             	movzx  ebx,ah
   69cbe:	6b db 05             	imul   ebx,ebx,0x5
   69cc1:	02 d8                	add    bl,al
   69cc3:	8a 9b e8 c9 05 00    	mov    bl,BYTE PTR [ebx+0x5c9e8]
   69cc9:	88 1d e7 c9 05 00    	mov    BYTE PTR ds:0x5c9e7,bl
   69ccf:	c7 05 70 c5 05 00 ff 	mov    DWORD PTR ds:0x5c570,0xffffffff
   69cd6:	ff ff ff
   69cd9:	c7 05 5d c4 05 00 ff 	mov    DWORD PTR ds:0x5c45d,0xffffffff
   69ce0:	ff ff ff
   69ce3:	c7 05 6c c5 05 00 00 	mov    DWORD PTR ds:0x5c56c,0x0
   69cea:	00 00 00
   69ced:	e8 77 05 00 00       	call   0x6a269
   69cf2:	a1 fa 84 06 00       	mov    eax,ds:0x684fa
   69cf7:	83 e8 0a             	sub    eax,0xa
   69cfa:	01 05 6c ca 05 00    	add    DWORD PTR ds:0x5ca6c,eax
   69d00:	e8 3f 09 00 00       	call   0x6a644
   69d05:	e8 7b 03 00 00       	call   0x6a085
   69d0a:	e8 7b 09 00 00       	call   0x6a68a
   69d0f:	e8 e5 09 00 00       	call   0x6a6f9
   69d14:	e8 0d 0a 00 00       	call   0x6a726
   69d19:	e8 56 0a 00 00       	call   0x6a774
   69d1e:	c3                   	ret
