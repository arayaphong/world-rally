
build/hiscore/setup-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00022b92 <.data+0x22b92>:
   22b92:	c6 05 d9 30 03 00 00                            	mov    BYTE PTR ds:0x330d9,0x0
   22b99:	e8 fd 09 00 00                                  	call   0x2359b
   22b9e:	0f 82 a1 01 00 00                               	jb     0x22d45
   22ba4:	c7 05 75 2b 03 00 01 00 00 00                   	mov    DWORD PTR ds:0x32b75,0x1
   22bae:	80 3d d9 30 03 00 0b                            	cmp    BYTE PTR ds:0x330d9,0xb
   22bb5:	0f 85 8a 01 00 00                               	jne    0x22d45
   22bbb:	c6 05 f1 2c 03 00 00                            	mov    BYTE PTR ds:0x32cf1,0x0
   22bc2:	e8 51 1c ff ff                                  	call   0x14818

build/hiscore/setup-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

000234fc <.data+0x234fc>:
   234fc:	52                                              	push   edx
   234fd:	8a 12                                           	mov    dl,BYTE PTR [edx]
   234ff:	80 ea 41                                        	sub    dl,0x41
   23502:	80 fa 1a                                        	cmp    dl,0x1a
   23505:	7e 03                                           	jle    0x2350a
   23507:	80 ea 20                                        	sub    dl,0x20
   2350a:	b4 0e                                           	mov    ah,0xe
   2350c:	cd 21                                           	int    0x21
   2350e:	5a                                              	pop    edx
   2350f:	e8 84 eb ff ff                                  	call   0x22098
   23514:	83 3d 75 2b 03 00 14                            	cmp    DWORD PTR ds:0x32b75,0x14
   2351b:	7d 0d                                           	jge    0x2352a
   2351d:	e8 d6 eb ff ff                                  	call   0x220f8
   23522:	b4 3b                                           	mov    ah,0x3b
   23524:	cd 21                                           	int    0x21
   23526:	72 02                                           	jb     0x2352a
   23528:	f8                                              	clc
   23529:	c3                                              	ret
   2352a:	f9                                              	stc
   2352b:	c3                                              	ret
   2352c:	c3                                              	ret
   2352d:	52                                              	push   edx
   2352e:	8a 12                                           	mov    dl,BYTE PTR [edx]
   23530:	80 ea 41                                        	sub    dl,0x41
   23533:	80 fa 1a                                        	cmp    dl,0x1a
   23536:	7e 03                                           	jle    0x2353b
   23538:	80 ea 20                                        	sub    dl,0x20
   2353b:	b4 0e                                           	mov    ah,0xe
   2353d:	cd 21                                           	int    0x21
   2353f:	5a                                              	pop    edx
   23540:	b4 3b                                           	mov    ah,0x3b
   23542:	cd 21                                           	int    0x21
   23544:	72 02                                           	jb     0x23548
   23546:	f8                                              	clc
   23547:	c3                                              	ret
   23548:	f9                                              	stc
   23549:	c3                                              	ret
   2354a:	c3                                              	ret
   2354b:	60                                              	pusha
   2354c:	ba 2d 33 03 00                                  	mov    edx,0x3332d
   23551:	e8 ac cf fd ff                                  	call   0x502
   23556:	ba 2d 31 03 00                                  	mov    edx,0x3312d
   2355b:	b9 00 02 00 00                                  	mov    ecx,0x200
   23560:	e8 4f d0 fd ff                                  	call   0x5b4
   23565:	e8 f7 cf fd ff                                  	call   0x561
   2356a:	bf 2d 31 03 00                                  	mov    edi,0x3312d
   2356f:	89 3d 37 33 03 00                               	mov    DWORD PTR ds:0x33337,edi
   23575:	b0 0d                                           	mov    al,0xd
   23577:	e8 f4 fd ff ff                                  	call   0x23370
   2357c:	8b f8                                           	mov    edi,eax
   2357e:	c6 07 00                                        	mov    BYTE PTR [edi],0x0
   23581:	83 c7 02                                        	add    edi,0x2
   23584:	89 3d 3b 33 03 00                               	mov    DWORD PTR ds:0x3333b,edi
   2358a:	b0 0d                                           	mov    al,0xd
   2358c:	e8 df fd ff ff                                  	call   0x23370
   23591:	8b f8                                           	mov    edi,eax
   23593:	c6 07 00                                        	mov    BYTE PTR [edi],0x0
   23596:	83 c7 02                                        	add    edi,0x2
   23599:	61                                              	popa
   2359a:	c3                                              	ret
   2359b:	60                                              	pusha
   2359c:	e8 aa ff ff ff                                  	call   0x2354b
   235a1:	ba 1d 31 03 00                                  	mov    edx,0x3311d
   235a6:	e8 3f d3 fd ff                                  	call   0x8ea
   235ab:	72 1b                                           	jb     0x235c8
   235ad:	e8 50 cf fd ff                                  	call   0x502
   235b2:	72 14                                           	jb     0x235c8
   235b4:	ba d9 30 03 00                                  	mov    edx,0x330d9
   235b9:	b9 44 00 00 00                                  	mov    ecx,0x44
   235be:	e8 f1 cf fd ff                                  	call   0x5b4
   235c3:	e8 99 cf fd ff                                  	call   0x561
   235c8:	c7 05 cc 1c 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x31ccc,0x0
   235d2:	80 3d ec 30 03 00 01                            	cmp    BYTE PTR ds:0x330ec,0x1
   235d9:	75 0d                                           	jne    0x235e8
   235db:	e4 21                                           	in     al,0x21
   235dd:	66 50                                           	push   ax
   235df:	e8 24 e7 ff ff                                  	call   0x21d08
   235e4:	66 58                                           	pop    ax
   235e6:	e6 21                                           	out    0x21,al
   235e8:	8b 15 3b 33 03 00                               	mov    edx,DWORD PTR ds:0x3333b
   235ee:	e8 09 ff ff ff                                  	call   0x234fc
   235f3:	0f 82 ca 01 00 00                               	jb     0x237c3
   235f9:	a0 e3 30 03 00                                  	mov    al,ds:0x330e3
   235fe:	a2 b6 23 03 00                                  	mov    ds:0x323b6,al
   23603:	a0 e6 30 03 00                                  	mov    al,ds:0x330e6
   23608:	a2 3d 00 01 00                                  	mov    ds:0x1003d,al
   2360d:	a0 e7 30 03 00                                  	mov    al,ds:0x330e7
   23612:	a2 3e 00 01 00                                  	mov    ds:0x1003e,al
   23617:	a0 e8 30 03 00                                  	mov    al,ds:0x330e8
   2361c:	a2 3f 00 01 00                                  	mov    ds:0x1003f,al
   23621:	a0 e9 30 03 00                                  	mov    al,ds:0x330e9
   23626:	a2 40 00 01 00                                  	mov    ds:0x10040,al
   2362b:	a0 ea 30 03 00                                  	mov    al,ds:0x330ea
   23630:	a2 41 00 01 00                                  	mov    ds:0x10041,al
   23635:	a0 eb 30 03 00                                  	mov    al,ds:0x330eb
   2363a:	a2 42 00 01 00                                  	mov    ds:0x10042,al
   2363f:	83 3d cc 1c 03 00 01                            	cmp    DWORD PTR ds:0x31ccc,0x1
   23646:	0f 85 84 00 00 00                               	jne    0x236d0
   2364c:	c6 05 61 13 03 00 00                            	mov    BYTE PTR ds:0x31361,0x0
   23653:	a0 ee 30 03 00                                  	mov    al,ds:0x330ee
   23658:	a2 fc 1c 03 00                                  	mov    ds:0x31cfc,al
   2365d:	a0 ef 30 03 00                                  	mov    al,ds:0x330ef
   23662:	a2 fd 1c 03 00                                  	mov    ds:0x31cfd,al
   23667:	a0 f0 30 03 00                                  	mov    al,ds:0x330f0
   2366c:	a2 fe 1c 03 00                                  	mov    ds:0x31cfe,al
   23671:	a0 f1 30 03 00                                  	mov    al,ds:0x330f1
   23676:	a2 ff 1c 03 00                                  	mov    ds:0x31cff,al
   2367b:	a0 f2 30 03 00                                  	mov    al,ds:0x330f2
   23680:	a2 00 1d 03 00                                  	mov    ds:0x31d00,al
   23685:	a0 f3 30 03 00                                  	mov    al,ds:0x330f3
   2368a:	a2 01 1d 03 00                                  	mov    ds:0x31d01,al
   2368f:	a0 f4 30 03 00                                  	mov    al,ds:0x330f4
   23694:	a2 02 1d 03 00                                  	mov    ds:0x31d02,al
   23699:	a0 f5 30 03 00                                  	mov    al,ds:0x330f5
   2369e:	a2 03 1d 03 00                                  	mov    ds:0x31d03,al
   236a3:	a0 f6 30 03 00                                  	mov    al,ds:0x330f6
   236a8:	a2 04 1d 03 00                                  	mov    ds:0x31d04,al
   236ad:	a0 f7 30 03 00                                  	mov    al,ds:0x330f7
   236b2:	a2 05 1d 03 00                                  	mov    ds:0x31d05,al
   236b7:	a0 f8 30 03 00                                  	mov    al,ds:0x330f8
   236bc:	a2 06 1d 03 00                                  	mov    ds:0x31d06,al
   236c1:	a0 f9 30 03 00                                  	mov    al,ds:0x330f9
   236c6:	a2 07 1d 03 00                                  	mov    ds:0x31d07,al
   236cb:	e9 a2 00 00 00                                  	jmp    0x23772
   236d0:	a0 ed 30 03 00                                  	mov    al,ds:0x330ed
   236d5:	a2 61 13 03 00                                  	mov    ds:0x31361,al
   236da:	a0 ee 30 03 00                                  	mov    al,ds:0x330ee
   236df:	a2 63 13 03 00                                  	mov    ds:0x31363,al
   236e4:	a0 ef 30 03 00                                  	mov    al,ds:0x330ef
   236e9:	a2 65 13 03 00                                  	mov    ds:0x31365,al
   236ee:	a0 f0 30 03 00                                  	mov    al,ds:0x330f0
   236f3:	a2 67 13 03 00                                  	mov    ds:0x31367,al
   236f8:	a0 f1 30 03 00                                  	mov    al,ds:0x330f1
   236fd:	a2 69 13 03 00                                  	mov    ds:0x31369,al
   23702:	a0 f2 30 03 00                                  	mov    al,ds:0x330f2
   23707:	a2 6b 13 03 00                                  	mov    ds:0x3136b,al
   2370c:	a0 f3 30 03 00                                  	mov    al,ds:0x330f3
   23711:	a2 6d 13 03 00                                  	mov    ds:0x3136d,al
   23716:	a0 f4 30 03 00                                  	mov    al,ds:0x330f4
   2371b:	a2 6f 13 03 00                                  	mov    ds:0x3136f,al
   23720:	a0 f5 30 03 00                                  	mov    al,ds:0x330f5
   23725:	a2 71 13 03 00                                  	mov    ds:0x31371,al
   2372a:	66 a1 fa 30 03 00                               	mov    ax,ds:0x330fa
   23730:	66 a3 97 13 03 00                               	mov    ds:0x31397,ax
   23736:	66 a1 fc 30 03 00                               	mov    ax,ds:0x330fc
   2373c:	66 a3 9d 13 03 00                               	mov    ds:0x3139d,ax
   23742:	66 a1 fe 30 03 00                               	mov    ax,ds:0x330fe
   23748:	66 a3 99 13 03 00                               	mov    ds:0x31399,ax
   2374e:	66 a1 00 31 03 00                               	mov    ax,ds:0x33100
   23754:	66 a3 9f 13 03 00                               	mov    ds:0x3139f,ax
   2375a:	66 a1 02 31 03 00                               	mov    ax,ds:0x33102
   23760:	66 a3 9b 13 03 00                               	mov    ds:0x3139b,ax
   23766:	66 a1 04 31 03 00                               	mov    ax,ds:0x33104
   2376c:	66 a3 a1 13 03 00                               	mov    ds:0x313a1,ax
   23772:	a0 14 31 03 00                                  	mov    al,ds:0x33114
   23777:	a2 22 00 01 00                                  	mov    ds:0x10022,al
   2377c:	a0 15 31 03 00                                  	mov    al,ds:0x33115
   23781:	a2 23 00 01 00                                  	mov    ds:0x10023,al
   23786:	0f b6 05 16 31 03 00                            	movzx  eax,BYTE PTR ds:0x33116
   2378d:	a3 24 00 01 00                                  	mov    ds:0x10024,eax
   23792:	a0 17 31 03 00                                  	mov    al,ds:0x33117
   23797:	a2 28 00 01 00                                  	mov    ds:0x10028,al
   2379c:	0f b6 05 18 31 03 00                            	movzx  eax,BYTE PTR ds:0x33118
   237a3:	a3 29 00 01 00                                  	mov    ds:0x10029,eax
   237a8:	0f b6 05 19 31 03 00                            	movzx  eax,BYTE PTR ds:0x33119
   237af:	a3 2d 00 01 00                                  	mov    ds:0x1002d,eax
   237b4:	0f b6 05 1a 31 03 00                            	movzx  eax,BYTE PTR ds:0x3311a
   237bb:	a3 20 45 02 00                                  	mov    ds:0x24520,eax
   237c0:	61                                              	popa
   237c1:	f8                                              	clc
   237c2:	c3                                              	ret
   237c3:	61                                              	popa
   237c4:	f9                                              	stc
   237c5:	c3                                              	ret

build/hiscore/setup-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

000008ea <.data+0x8ea>:
     8ea:	50                                              	push   eax
     8eb:	52                                              	push   edx
     8ec:	b8 02 3d 00 00                                  	mov    eax,0x3d02
     8f1:	cd 21                                           	int    0x21
     8f3:	72 0a                                           	jb     0x8ff
     8f5:	a3 e8 04 01 00                                  	mov    ds:0x104e8,eax
     8fa:	e8 62 fc ff ff                                  	call   0x561
     8ff:	5a                                              	pop    edx
     900:	58                                              	pop    eax
     901:	c3                                              	ret
