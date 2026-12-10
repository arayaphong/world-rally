
build/hiscore/directory-verified/coverage/reference-image.bin:     file format binary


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

build/hiscore/directory-final/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00022098 <.data+0x22098>:
   22098:	c3                   	ret

build/hiscore/directory-final/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

000220f8 <.data+0x220f8>:
   220f8:	c3                   	ret
