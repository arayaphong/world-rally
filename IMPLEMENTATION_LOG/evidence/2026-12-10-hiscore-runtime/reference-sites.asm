
build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00000348 <.data+0x348>:
     348:	e9 2c 28 02 00                                  	jmp    0x22b79

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00000365 <.data+0x365>:
     365:	c7 05 a1 04 01 00 00 00 00 00                   	mov    DWORD PTR ds:0x104a1,0x0
     36f:	66 b8 00 05                                     	mov    ax,0x500
     373:	bf 61 04 01 00                                  	mov    edi,0x10461
     378:	cd 31                                           	int    0x31
     37a:	8b 1d 61 04 01 00                               	mov    ebx,DWORD PTR ds:0x10461
     380:	b8 00 00 00 00                                  	mov    eax,0x0
     385:	83 f8 00                                        	cmp    eax,0x0
     388:	74 17                                           	je     0x3a1
     38a:	83 fb 00                                        	cmp    ebx,0x0
     38d:	7d 07                                           	jge    0x396
     38f:	83 0d a1 04 01 00 01                            	or     DWORD PTR ds:0x104a1,0x1
     396:	bb 00 00 00 00                                  	mov    ebx,0x0
     39b:	89 1d 61 04 01 00                               	mov    DWORD PTR ds:0x10461,ebx
     3a1:	66 b8 01 05                                     	mov    ax,0x501
     3a5:	66 8b cb                                        	mov    cx,bx
     3a8:	c1 eb 10                                        	shr    ebx,0x10
     3ab:	cd 31                                           	int    0x31
     3ad:	73 2d                                           	jae    0x3dc
     3af:	bb 00 00 38 00                                  	mov    ebx,0x380000
     3b4:	66 b8 01 05                                     	mov    ax,0x501
     3b8:	66 8b cb                                        	mov    cx,bx
     3bb:	c1 eb 10                                        	shr    ebx,0x10
     3be:	cd 31                                           	int    0x31
     3c0:	73 1a                                           	jae    0x3dc
     3c2:	bb 00 38 2e 00                                  	mov    ebx,0x2e3800
     3c7:	66 b8 01 05                                     	mov    ax,0x501
     3cb:	66 8b cb                                        	mov    cx,bx
     3ce:	c1 eb 10                                        	shr    ebx,0x10
     3d1:	cd 31                                           	int    0x31
     3d3:	73 07                                           	jae    0x3dc
     3d5:	83 0d a1 04 01 00 02                            	or     DWORD PTR ds:0x104a1,0x2
     3dc:	c1 e3 10                                        	shl    ebx,0x10
     3df:	66 8b d9                                        	mov    bx,cx
     3e2:	89 1d 91 04 01 00                               	mov    DWORD PTR ds:0x10491,ebx
     3e8:	03 1d 61 04 01 00                               	add    ebx,DWORD PTR ds:0x10461
     3ee:	83 eb 04                                        	sub    ebx,0x4
     3f1:	89 1d 95 04 01 00                               	mov    DWORD PTR ds:0x10495,ebx
     3f7:	66 89 35 9b 04 01 00                            	mov    WORD PTR ds:0x1049b,si
     3fe:	66 89 3d 99 04 01 00                            	mov    WORD PTR ds:0x10499,di
     405:	66 b8 06 00                                     	mov    ax,0x6
     409:	66 8c cb                                        	mov    bx,cs
     40c:	cd 31                                           	int    0x31
     40e:	c1 e1 10                                        	shl    ecx,0x10
     411:	66 8b ca                                        	mov    cx,dx
     414:	89 0d 9d 04 01 00                               	mov    DWORD PTR ds:0x1049d,ecx
     41a:	83 3d a1 04 01 00 00                            	cmp    DWORD PTR ds:0x104a1,0x0
     421:	75 01                                           	jne    0x424
     423:	c3                                              	ret
     424:	ff 35 a1 04 01 00                               	push   DWORD PTR ds:0x104a1
     42a:	66 b8 03 00                                     	mov    ax,0x3
     42e:	cd 10                                           	int    0x10
     430:	b9 20 00 00 00                                  	mov    ecx,0x20
     435:	ba a5 04 01 00                                  	mov    edx,0x104a5
     43a:	51                                              	push   ecx
     43b:	52                                              	push   edx
     43c:	d1 2d a1 04 01 00                               	shr    DWORD PTR ds:0x104a1,1
     442:	73 04                                           	jae    0x448
     444:	b4 09                                           	mov    ah,0x9
     446:	cd 21                                           	int    0x21
     448:	5a                                              	pop    edx
     449:	59                                              	pop    ecx
     44a:	83 c2 17                                        	add    edx,0x17
     44d:	e2 eb                                           	loop   0x43a
     44f:	8f 05 a1 04 01 00                               	pop    DWORD PTR ds:0x104a1
     455:	a1 a1 04 01 00                                  	mov    eax,ds:0x104a1
     45a:	83 c0 0a                                        	add    eax,0xa
     45d:	b4 4c                                           	mov    ah,0x4c
     45f:	cd 21                                           	int    0x21

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

000004d3 <.data+0x4d3>:
     4d3:	66 b8 02 05                                     	mov    ax,0x502
     4d7:	66 8b 35 9b 04 01 00                            	mov    si,WORD PTR ds:0x1049b
     4de:	66 8b 3d 99 04 01 00                            	mov    di,WORD PTR ds:0x10499
     4e5:	cd 31                                           	int    0x31
     4e7:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

000005fc <.data+0x5fc>:
     5fc:	b4 4c                                           	mov    ah,0x4c
     5fe:	cd 21                                           	int    0x21
     600:	66 b8 ff 0c                                     	mov    ax,0xcff
     604:	cd 21                                           	int    0x21
     606:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

000008cb <.data+0x8cb>:
     8cb:	50                                              	push   eax
     8cc:	51                                              	push   ecx
     8cd:	52                                              	push   edx
     8ce:	57                                              	push   edi
     8cf:	b0 00                                           	mov    al,0x0
     8d1:	b9 ff ff 00 00                                  	mov    ecx,0xffff
     8d6:	8b fa                                           	mov    edi,edx
     8d8:	f2 ae                                           	repnz scas al,BYTE PTR es:[edi]
     8da:	4f                                              	dec    edi
     8db:	c6 07 24                                        	mov    BYTE PTR [edi],0x24
     8de:	b4 09                                           	mov    ah,0x9
     8e0:	cd 21                                           	int    0x21
     8e2:	c6 07 00                                        	mov    BYTE PTR [edi],0x0
     8e5:	5f                                              	pop    edi
     8e6:	5a                                              	pop    edx
     8e7:	59                                              	pop    ecx
     8e8:	58                                              	pop    eax
     8e9:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00021e3d <.data+0x21e3d>:
   21e3d:	60                                              	pusha
   21e3e:	83 3d cc 1c 03 00 00                            	cmp    DWORD PTR ds:0x31ccc,0x0
   21e45:	74 0f                                           	je     0x21e56
   21e47:	66 b8 a2 84                                     	mov    ax,0x84a2
   21e4b:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21e51:	e8 e1 fd ff ff                                  	call   0x21c37
   21e56:	61                                              	popa
   21e57:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022b79 <.data+0x22b79>:
   22b79:	fb                                              	sti
   22b7a:	fc                                              	cld
   22b7b:	1e                                              	push   ds
   22b7c:	07                                              	pop    es
   22b7d:	e8 e3 d7 fd ff                                  	call   0x365
   22b82:	c7 05 d4 2d 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x32dd4,0x0
   22b8c:	89 25 5d 13 03 00                               	mov    DWORD PTR ds:0x3135d,esp
   22b92:	c6 05 d9 30 03 00 00                            	mov    BYTE PTR ds:0x330d9,0x0
   22b99:	e8 fd 09 00 00                                  	call   0x2359b
   22b9e:	0f 82 a1 01 00 00                               	jb     0x22d45
   22ba4:	c7 05 75 2b 03 00 01 00 00 00                   	mov    DWORD PTR ds:0x32b75,0x1
   22bae:	80 3d d9 30 03 00 0b                            	cmp    BYTE PTR ds:0x330d9,0xb
   22bb5:	0f 85 8a 01 00 00                               	jne    0x22d45
   22bbb:	c6 05 f1 2c 03 00 00                            	mov    BYTE PTR ds:0x32cf1,0x0
   22bc2:	e8 51 1c ff ff                                  	call   0x14818

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00022d45 <.data+0x22d45>:
   22d45:	fb                                              	sti
   22d46:	b0 00                                           	mov    al,0x0
   22d48:	e6 21                                           	out    0x21,al
   22d4a:	e8 b1 d8 fd ff                                  	call   0x600
   22d4f:	e8 19 d9 fd ff                                  	call   0x66d
   22d54:	e8 e4 f0 ff ff                                  	call   0x21e3d
   22d59:	e8 75 d7 fd ff                                  	call   0x4d3
   22d5e:	a1 75 2b 03 00                                  	mov    eax,ds:0x32b75
   22d63:	8b 14 85 bc 27 03 00                            	mov    edx,DWORD PTR [eax*4+0x327bc]
   22d6a:	83 f8 00                                        	cmp    eax,0x0
   22d6d:	0f 84 89 d8 fd ff                               	je     0x5fc
   22d73:	66 50                                           	push   ax
   22d75:	66 b8 03 00                                     	mov    ax,0x3
   22d79:	cd 10                                           	int    0x10
   22d7b:	e8 4b db fd ff                                  	call   0x8cb
   22d80:	66 58                                           	pop    ax
   22d82:	e9 75 d8 fd ff                                  	jmp    0x5fc
