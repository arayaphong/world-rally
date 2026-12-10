
build/hiscore/retrace-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

000233fe <.data+0x233fe>:
   233fe:	60                                              	pusha
   233ff:	80 3d 22 00 01 00 00                            	cmp    BYTE PTR ds:0x10022,0x0
   23406:	0f 84 ee 00 00 00                               	je     0x234fa
   2340c:	66 b8 00 09                                     	mov    ax,0x900
   23410:	cd 31                                           	int    0x31
   23412:	66 50                                           	push   ax
   23414:	e4 21                                           	in     al,0x21
   23416:	66 50                                           	push   ax
   23418:	b0 fe                                           	mov    al,0xfe
   2341a:	e6 21                                           	out    0x21,al
   2341c:	2b c0                                           	sub    eax,eax
   2341e:	b9 00 40 00 00                                  	mov    ecx,0x4000
   23423:	8b 3d 84 09 01 00                               	mov    edi,DWORD PTR ds:0x10984
   23429:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
   2342b:	b9 02 00 00 00                                  	mov    ecx,0x2
   23430:	51                                              	push   ecx
   23431:	b0 30                                           	mov    al,0x30
   23433:	e6 43                                           	out    0x43,al
   23435:	66 ba da 03                                     	mov    dx,0x3da
   23439:	ec                                              	in     al,dx
   2343a:	a8 08                                           	test   al,0x8
   2343c:	75 fb                                           	jne    0x23439
   2343e:	ec                                              	in     al,dx
   2343f:	a8 08                                           	test   al,0x8
   23441:	74 fb                                           	je     0x2343e
   23443:	32 c0                                           	xor    al,al
   23445:	e6 40                                           	out    0x40,al
   23447:	e6 40                                           	out    0x40,al
   23449:	ec                                              	in     al,dx
   2344a:	a8 08                                           	test   al,0x8
   2344c:	75 fb                                           	jne    0x23449
   2344e:	ec                                              	in     al,dx
   2344f:	a8 08                                           	test   al,0x8
   23451:	74 fb                                           	je     0x2344e
   23453:	e4 40                                           	in     al,0x40
   23455:	8a e0                                           	mov    ah,al
   23457:	e4 40                                           	in     al,0x40
   23459:	86 c4                                           	xchg   ah,al
   2345b:	66 f7 d8                                        	neg    ax
   2345e:	0f b7 c0                                        	movzx  eax,ax
   23461:	a3 f2 33 03 00                                  	mov    ds:0x333f2,eax
   23466:	b9 00 40 00 00                                  	mov    ecx,0x4000
   2346b:	8b 35 84 09 01 00                               	mov    esi,DWORD PTR ds:0x10984
   23471:	bf 00 00 0a 00                                  	mov    edi,0xa0000
   23476:	2b 3d 9d 04 01 00                               	sub    edi,DWORD PTR ds:0x1049d
   2347c:	66 ba da 03                                     	mov    dx,0x3da
   23480:	ec                                              	in     al,dx
   23481:	a8 08                                           	test   al,0x8
   23483:	75 fb                                           	jne    0x23480
   23485:	ec                                              	in     al,dx
   23486:	a8 08                                           	test   al,0x8
   23488:	74 fb                                           	je     0x23485
   2348a:	32 c0                                           	xor    al,al
   2348c:	e6 40                                           	out    0x40,al
   2348e:	e6 40                                           	out    0x40,al
   23490:	f3 a5                                           	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   23492:	e4 40                                           	in     al,0x40
   23494:	8a e0                                           	mov    ah,al
   23496:	e4 40                                           	in     al,0x40
   23498:	86 c4                                           	xchg   ah,al
   2349a:	66 f7 d8                                        	neg    ax
   2349d:	0f b7 c0                                        	movzx  eax,ax
   234a0:	a3 f6 33 03 00                                  	mov    ds:0x333f6,eax
   234a5:	a1 f2 33 03 00                                  	mov    eax,ds:0x333f2
   234aa:	c1 e0 10                                        	shl    eax,0x10
   234ad:	2b d2                                           	sub    edx,edx
   234af:	f7 3d f6 33 03 00                               	idiv   DWORD PTR ds:0x333f6
   234b5:	59                                              	pop    ecx
   234b6:	e2 02                                           	loop   0x234ba
   234b8:	eb 05                                           	jmp    0x234bf
   234ba:	e9 71 ff ff ff                                  	jmp    0x23430
   234bf:	3d 00 00 01 00                                  	cmp    eax,0x10000
   234c4:	7f 07                                           	jg     0x234cd
   234c6:	b8 00 00 01 00                                  	mov    eax,0x10000
   234cb:	eb 0c                                           	jmp    0x234d9
   234cd:	3d 00 10 0e 00                                  	cmp    eax,0xe1000
   234d2:	7c 05                                           	jl     0x234d9
   234d4:	b8 00 10 0e 00                                  	mov    eax,0xe1000
   234d9:	a3 fa 33 03 00                                  	mov    ds:0x333fa,eax
   234de:	2b c0                                           	sub    eax,eax
   234e0:	b9 00 40 00 00                                  	mov    ecx,0x4000
   234e5:	bf 00 00 0a 00                                  	mov    edi,0xa0000
   234ea:	2b 3d 9d 04 01 00                               	sub    edi,DWORD PTR ds:0x1049d
   234f0:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
   234f2:	66 58                                           	pop    ax
   234f4:	e6 21                                           	out    0x21,al
   234f6:	66 58                                           	pop    ax
   234f8:	cd 31                                           	int    0x31
   234fa:	61                                              	popa
   234fb:	c3                                              	ret

build/hiscore/retrace-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

000237c6 <.data+0x237c6>:
   237c6:	60                                              	pusha
   237c7:	80 3d 22 00 01 00 00                            	cmp    BYTE PTR ds:0x10022,0x0
   237ce:	74 4b                                           	je     0x2381b
   237d0:	66 a1 10 45 02 00                               	mov    ax,ds:0x24510
   237d6:	66 d1 e8                                        	shr    ax,1
   237d9:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   237e0:	74 16                                           	je     0x237f8
   237e2:	66 3b 05 a9 13 03 00                            	cmp    ax,WORD PTR ds:0x313a9
   237e9:	73 0d                                           	jae    0x237f8
   237eb:	66 a1 10 45 02 00                               	mov    ax,ds:0x24510
   237f1:	66 2b 05 a9 13 03 00                            	sub    ax,WORD PTR ds:0x313a9
   237f8:	0f b7 c0                                        	movzx  eax,ax
   237fb:	8b c8                                           	mov    ecx,eax
   237fd:	8b 1d fa 33 03 00                               	mov    ebx,DWORD PTR ds:0x333fa
   23803:	81 eb 00 00 01 00                               	sub    ebx,0x10000
   23809:	f7 eb                                           	imul   ebx
   2380b:	bb 00 38 0d 00                                  	mov    ebx,0xd3800
   23810:	f7 f3                                           	div    ebx
   23812:	2b c8                                           	sub    ecx,eax
   23814:	66 89 0d 45 2f 03 00                            	mov    WORD PTR ds:0x32f45,cx
   2381b:	61                                              	popa
   2381c:	c3                                              	ret

build/hiscore/retrace-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00000697 <.data+0x697>:
     697:	66 50                                           	push   ax
     699:	66 52                                           	push   dx
     69b:	66 ba da 03                                     	mov    dx,0x3da
     69f:	ec                                              	in     al,dx
     6a0:	eb 00                                           	jmp    0x6a2
     6a2:	a8 08                                           	test   al,0x8
     6a4:	74 07                                           	je     0x6ad
     6a6:	ec                                              	in     al,dx
     6a7:	eb 00                                           	jmp    0x6a9
     6a9:	a8 08                                           	test   al,0x8
     6ab:	74 f9                                           	je     0x6a6
     6ad:	ec                                              	in     al,dx
     6ae:	eb 00                                           	jmp    0x6b0
     6b0:	a8 08                                           	test   al,0x8
     6b2:	74 f9                                           	je     0x6ad
     6b4:	66 5a                                           	pop    dx
     6b6:	66 58                                           	pop    ax
     6b8:	c3                                              	ret

build/hiscore/retrace-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

0004e69c <.data+0x4e69c>:
   4e69c:	e8 48 5c fd ff                                  	call   0x242e9
   4e6a1:	c6 05 22 00 01 00 00                            	mov    BYTE PTR ds:0x10022,0x0
