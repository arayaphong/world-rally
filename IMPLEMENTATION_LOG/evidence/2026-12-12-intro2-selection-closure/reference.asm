
# cup direction 0x3d5a7

build/intro2-selection-closure/shortcut.elf:     file format elf32-i386


Disassembly of section .text:

0003d5a7 <cup_input>:
   3d5a7:	60                   	pusha
   3d5a8:	83 3d 1f d8 03 00 00 	cmp    DWORD PTR ds:0x3d81f,0x0
   3d5af:	0f 85 5f 01 00 00    	jne    3d714 <cup_input+0x16d>
   3d5b5:	80 3d 4e 0c 01 00 00 	cmp    BYTE PTR ds:0x10c4e,0x0
   3d5bc:	75 23                	jne    3d5e1 <cup_input+0x3a>
   3d5be:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3d5c5:	75 0a                	jne    3d5d1 <cup_input+0x2a>
   3d5c7:	0f ba 25 18 20 03 00 	bt     DWORD PTR ds:0x32018,0x8
   3d5ce:	08
   3d5cf:	72 10                	jb     3d5e1 <cup_input+0x3a>
   3d5d1:	66 0f ba 25 81 16 03 	bt     WORD PTR ds:0x31681,0x0
   3d5d8:	00 00
   3d5da:	72 05                	jb     3d5e1 <cup_input+0x3a>
   3d5dc:	e9 85 00 00 00       	jmp    3d666 <cup_input+0xbf>
   3d5e1:	83 3d 16 d7 03 00 01 	cmp    DWORD PTR ds:0x3d716,0x1
   3d5e8:	74 7c                	je     3d666 <cup_input+0xbf>
   3d5ea:	90                   	nop
   3d5eb:	90                   	nop
   3d5ec:	90                   	nop
   3d5ed:	90                   	nop
   3d5ee:	83 3d 1a d7 03 00 01 	cmp    DWORD PTR ds:0x3d71a,0x1
   3d5f5:	74 6f                	je     3d666 <cup_input+0xbf>
   3d5f7:	c7 05 16 d7 03 00 01 	mov    DWORD PTR ds:0x3d716,0x1
   3d5fe:	00 00 00
   3d601:	c7 05 1e d7 03 00 01 	mov    DWORD PTR ds:0x3d71e,0x1
   3d608:	00 00 00
   3d60b:	c7 05 45 db 03 00 01 	mov    DWORD PTR ds:0x3db45,0x1
   3d612:	00 00 00
   3d615:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3d61a:	48                   	dec    eax
   3d61b:	83 f8 00             	cmp    eax,0x0
   3d61e:	7d 05                	jge    3d625 <cup_input+0x7e>
   3d620:	b8 03 00 00 00       	mov    eax,0x3
   3d625:	a3 18 dd 03 00       	mov    ds:0x3dd18,eax
   3d62a:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3d62f:	a3 4d db 03 00       	mov    ds:0x3db4d,eax
   3d634:	a1 18 dd 03 00       	mov    eax,ds:0x3dd18
   3d639:	a3 51 db 03 00       	mov    ds:0x3db51,eax
   3d63e:	66 50                	push   ax
   3d640:	66 53                	push   bx
   3d642:	66 51                	push   cx
   3d644:	52                   	push   edx
   3d645:	b0 25                	mov    al,0x25
   3d647:	66 bb 54 01          	mov    bx,0x154
   3d64b:	66 b9 00 00          	mov    cx,0x0
   3d64f:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3d655:	e8 27 ce 01 00       	call   5a481 <shortcut_input+0x1c51b>
   3d65a:	5a                   	pop    edx
   3d65b:	66 59                	pop    cx
   3d65d:	66 5b                	pop    bx
   3d65f:	66 58                	pop    ax
   3d661:	e9 ae 00 00 00       	jmp    3d714 <cup_input+0x16d>
   3d666:	80 3d 50 0c 01 00 00 	cmp    BYTE PTR ds:0x10c50,0x0
   3d66d:	75 23                	jne    3d692 <cup_input+0xeb>
   3d66f:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3d676:	75 0a                	jne    3d682 <cup_input+0xdb>
   3d678:	0f ba 25 18 20 03 00 	bt     DWORD PTR ds:0x32018,0x9
   3d67f:	09
   3d680:	72 10                	jb     3d692 <cup_input+0xeb>
   3d682:	66 0f ba 25 81 16 03 	bt     WORD PTR ds:0x31681,0x1
   3d689:	00 01
   3d68b:	72 05                	jb     3d692 <cup_input+0xeb>
   3d68d:	e9 82 00 00 00       	jmp    3d714 <cup_input+0x16d>
   3d692:	83 3d 1a d7 03 00 01 	cmp    DWORD PTR ds:0x3d71a,0x1
   3d699:	74 79                	je     3d714 <cup_input+0x16d>
   3d69b:	90                   	nop
   3d69c:	90                   	nop
   3d69d:	90                   	nop
   3d69e:	90                   	nop
   3d69f:	83 3d 16 d7 03 00 01 	cmp    DWORD PTR ds:0x3d716,0x1
   3d6a6:	74 6c                	je     3d714 <cup_input+0x16d>
   3d6a8:	c7 05 1a d7 03 00 01 	mov    DWORD PTR ds:0x3d71a,0x1
   3d6af:	00 00 00
   3d6b2:	c7 05 1e d7 03 00 01 	mov    DWORD PTR ds:0x3d71e,0x1
   3d6b9:	00 00 00
   3d6bc:	c7 05 45 db 03 00 01 	mov    DWORD PTR ds:0x3db45,0x1
   3d6c3:	00 00 00
   3d6c6:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3d6cb:	40                   	inc    eax
   3d6cc:	83 f8 03             	cmp    eax,0x3
   3d6cf:	7e 05                	jle    3d6d6 <cup_input+0x12f>
   3d6d1:	b8 00 00 00 00       	mov    eax,0x0
   3d6d6:	a3 18 dd 03 00       	mov    ds:0x3dd18,eax
   3d6db:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3d6e0:	a3 4d db 03 00       	mov    ds:0x3db4d,eax
   3d6e5:	a1 18 dd 03 00       	mov    eax,ds:0x3dd18
   3d6ea:	a3 51 db 03 00       	mov    ds:0x3db51,eax
   3d6ef:	66 50                	push   ax
   3d6f1:	66 53                	push   bx
   3d6f3:	66 51                	push   cx
   3d6f5:	52                   	push   edx
   3d6f6:	b0 25                	mov    al,0x25
   3d6f8:	66 bb 54 01          	mov    bx,0x154
   3d6fc:	66 b9 00 00          	mov    cx,0x0
   3d700:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3d706:	e8 76 cd 01 00       	call   5a481 <shortcut_input+0x1c51b>
   3d70b:	5a                   	pop    edx
   3d70c:	66 59                	pop    cx
   3d70e:	66 5b                	pop    bx
   3d710:	66 58                	pop    ax
   3d712:	eb 00                	jmp    3d714 <cup_input+0x16d>
   3d714:	61                   	popa
   3d715:	c3                   	ret

# cup confirm 0x3d722

build/intro2-selection-closure/shortcut.elf:     file format elf32-i386


Disassembly of section .text:

0003d722 <cup_accept>:
   3d722:	52                   	push   edx
   3d723:	83 3d 16 d7 03 00 00 	cmp    DWORD PTR ds:0x3d716,0x0
   3d72a:	0f 85 e4 00 00 00    	jne    3d814 <cup_accept+0xf2>
   3d730:	83 3d 1a d7 03 00 00 	cmp    DWORD PTR ds:0x3d71a,0x0
   3d737:	0f 85 d7 00 00 00    	jne    3d814 <cup_accept+0xf2>
   3d73d:	83 3d 14 dd 03 00 03 	cmp    DWORD PTR ds:0x3dd14,0x3
   3d744:	75 19                	jne    3d75f <cup_accept+0x3d>
   3d746:	0f b7 05 ae 35 03 00 	movzx  eax,WORD PTR ds:0x335ae
   3d74d:	0f ba e0 03          	bt     eax,0x3
   3d751:	72 0c                	jb     3d75f <cup_accept+0x3d>
   3d753:	83 e0 07             	and    eax,0x7
   3d756:	83 f8 07             	cmp    eax,0x7
   3d759:	0f 85 b5 00 00 00    	jne    3d814 <cup_accept+0xf2>
   3d75f:	80 3d 1f 0c 01 00 00 	cmp    BYTE PTR ds:0x10c1f,0x0
   3d766:	75 2b                	jne    3d793 <cup_accept+0x71>
   3d768:	80 3d 3c 0c 01 00 00 	cmp    BYTE PTR ds:0x10c3c,0x0
   3d76f:	75 22                	jne    3d793 <cup_accept+0x71>
   3d771:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3d778:	75 0c                	jne    3d786 <cup_accept+0x64>
   3d77a:	f7 05 18 20 03 00 ff 	test   DWORD PTR ds:0x32018,0xff
   3d781:	00 00 00
   3d784:	75 0d                	jne    3d793 <cup_accept+0x71>
   3d786:	66 f7 05 81 16 03 00 	test   WORD PTR ds:0x31681,0xf0
   3d78d:	f0 00
   3d78f:	75 02                	jne    3d793 <cup_accept+0x71>
   3d791:	eb 52                	jmp    3d7e5 <cup_accept+0xc3>
   3d793:	83 3d 1b d8 03 00 01 	cmp    DWORD PTR ds:0x3d81b,0x1
   3d79a:	74 49                	je     3d7e5 <cup_accept+0xc3>
   3d79c:	c7 05 1b d8 03 00 01 	mov    DWORD PTR ds:0x3d81b,0x1
   3d7a3:	00 00 00
   3d7a6:	b8 32 00 00 00       	mov    eax,0x32
   3d7ab:	2b d2                	sub    edx,edx
   3d7ad:	f7 35 20 48 02 00    	div    DWORD PTR ds:0x24820
   3d7b3:	a3 23 d8 03 00       	mov    ds:0x3d823,eax
   3d7b8:	c7 05 1f d8 03 00 01 	mov    DWORD PTR ds:0x3d81f,0x1
   3d7bf:	00 00 00
   3d7c2:	66 50                	push   ax
   3d7c4:	66 53                	push   bx
   3d7c6:	66 51                	push   cx
   3d7c8:	52                   	push   edx
   3d7c9:	b0 26                	mov    al,0x26
   3d7cb:	66 bb 54 01          	mov    bx,0x154
   3d7cf:	66 b9 00 00          	mov    cx,0x0
   3d7d3:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3d7d9:	e8 a3 cc 01 00       	call   5a481 <shortcut_input+0x1c51b>
   3d7de:	5a                   	pop    edx
   3d7df:	66 59                	pop    cx
   3d7e1:	66 5b                	pop    bx
   3d7e3:	66 58                	pop    ax
   3d7e5:	83 3d 1f d8 03 00 01 	cmp    DWORD PTR ds:0x3d81f,0x1
   3d7ec:	75 26                	jne    3d814 <cup_accept+0xf2>
   3d7ee:	ff 0d 23 d8 03 00    	dec    DWORD PTR ds:0x3d823
   3d7f4:	75 1e                	jne    3d814 <cup_accept+0xf2>
   3d7f6:	c7 05 1f d8 03 00 02 	mov    DWORD PTR ds:0x3d81f,0x2
   3d7fd:	00 00 00
   3d800:	c7 05 c8 d8 03 00 02 	mov    DWORD PTR ds:0x3d8c8,0x2
   3d807:	00 00 00
   3d80a:	c7 05 1e d7 03 00 01 	mov    DWORD PTR ds:0x3d71e,0x1
   3d811:	00 00 00
   3d814:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3d819:	5a                   	pop    edx
   3d81a:	c3                   	ret

# driver direction 0x3c198

build/intro2-selection-closure/shortcut.elf:     file format elf32-i386


Disassembly of section .text:

0003c198 <driver_input>:
   3c198:	60                   	pusha
   3c199:	83 3d ea c4 03 00 00 	cmp    DWORD PTR ds:0x3c4ea,0x0
   3c1a0:	0f 85 51 02 00 00    	jne    3c3f7 <driver_input+0x25f>
   3c1a6:	83 3d ba 5e 03 00 00 	cmp    DWORD PTR ds:0x35eba,0x0
   3c1ad:	7f 29                	jg     3c1d8 <driver_input+0x40>
   3c1af:	80 3d 4e 0c 01 00 00 	cmp    BYTE PTR ds:0x10c4e,0x0
   3c1b6:	75 20                	jne    3c1d8 <driver_input+0x40>
   3c1b8:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3c1bf:	75 0a                	jne    3c1cb <driver_input+0x33>
   3c1c1:	0f ba 25 18 20 03 00 	bt     DWORD PTR ds:0x32018,0x8
   3c1c8:	08
   3c1c9:	72 0d                	jb     3c1d8 <driver_input+0x40>
   3c1cb:	66 0f ba 25 81 16 03 	bt     WORD PTR ds:0x31681,0x0
   3c1d2:	00 00
   3c1d4:	72 02                	jb     3c1d8 <driver_input+0x40>
   3c1d6:	eb 64                	jmp    3c23c <driver_input+0xa4>
   3c1d8:	83 3d f9 c3 03 00 01 	cmp    DWORD PTR ds:0x3c3f9,0x1
   3c1df:	74 5b                	je     3c23c <driver_input+0xa4>
   3c1e1:	83 3d fd c3 03 00 01 	cmp    DWORD PTR ds:0x3c3fd,0x1
   3c1e8:	74 52                	je     3c23c <driver_input+0xa4>
   3c1ea:	c7 05 f9 c3 03 00 01 	mov    DWORD PTR ds:0x3c3f9,0x1
   3c1f1:	00 00 00
   3c1f4:	a1 14 b4 03 00       	mov    eax,ds:0x3b414
   3c1f9:	83 e8 2d             	sub    eax,0x2d
   3c1fc:	83 f8 00             	cmp    eax,0x0
   3c1ff:	7d 05                	jge    3c206 <driver_input+0x6e>
   3c201:	05 68 01 00 00       	add    eax,0x168
   3c206:	a3 20 b4 03 00       	mov    ds:0x3b420,eax
   3c20b:	83 3d ba 5e 03 00 00 	cmp    DWORD PTR ds:0x35eba,0x0
   3c212:	7f 23                	jg     3c237 <driver_input+0x9f>
   3c214:	66 50                	push   ax
   3c216:	66 53                	push   bx
   3c218:	66 51                	push   cx
   3c21a:	52                   	push   edx
   3c21b:	b0 25                	mov    al,0x25
   3c21d:	66 bb 54 01          	mov    bx,0x154
   3c221:	66 b9 00 00          	mov    cx,0x0
   3c225:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3c22b:	e8 51 e2 01 00       	call   5a481 <shortcut_input+0x1c51b>
   3c230:	5a                   	pop    edx
   3c231:	66 59                	pop    cx
   3c233:	66 5b                	pop    bx
   3c235:	66 58                	pop    ax
   3c237:	e9 83 00 00 00       	jmp    3c2bf <driver_input+0x127>
   3c23c:	80 3d 50 0c 01 00 00 	cmp    BYTE PTR ds:0x10c50,0x0
   3c243:	75 20                	jne    3c265 <driver_input+0xcd>
   3c245:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3c24c:	75 0a                	jne    3c258 <driver_input+0xc0>
   3c24e:	0f ba 25 18 20 03 00 	bt     DWORD PTR ds:0x32018,0x9
   3c255:	09
   3c256:	72 0d                	jb     3c265 <driver_input+0xcd>
   3c258:	66 0f ba 25 81 16 03 	bt     WORD PTR ds:0x31681,0x1
   3c25f:	00 01
   3c261:	72 02                	jb     3c265 <driver_input+0xcd>
   3c263:	eb 5a                	jmp    3c2bf <driver_input+0x127>
   3c265:	83 3d fd c3 03 00 01 	cmp    DWORD PTR ds:0x3c3fd,0x1
   3c26c:	74 51                	je     3c2bf <driver_input+0x127>
   3c26e:	83 3d f9 c3 03 00 01 	cmp    DWORD PTR ds:0x3c3f9,0x1
   3c275:	74 48                	je     3c2bf <driver_input+0x127>
   3c277:	c7 05 fd c3 03 00 01 	mov    DWORD PTR ds:0x3c3fd,0x1
   3c27e:	00 00 00
   3c281:	a1 14 b4 03 00       	mov    eax,ds:0x3b414
   3c286:	83 c0 2d             	add    eax,0x2d
   3c289:	3d 68 01 00 00       	cmp    eax,0x168
   3c28e:	7c 05                	jl     3c295 <driver_input+0xfd>
   3c290:	2d 68 01 00 00       	sub    eax,0x168
   3c295:	a3 20 b4 03 00       	mov    ds:0x3b420,eax
   3c29a:	66 50                	push   ax
   3c29c:	66 53                	push   bx
   3c29e:	66 51                	push   cx
   3c2a0:	52                   	push   edx
   3c2a1:	b0 25                	mov    al,0x25
   3c2a3:	66 bb 54 01          	mov    bx,0x154
   3c2a7:	66 b9 00 00          	mov    cx,0x0
   3c2ab:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3c2b1:	e8 cb e1 01 00       	call   5a481 <shortcut_input+0x1c51b>
   3c2b6:	5a                   	pop    edx
   3c2b7:	66 59                	pop    cx
   3c2b9:	66 5b                	pop    bx
   3c2bb:	66 58                	pop    ax
   3c2bd:	eb 00                	jmp    3c2bf <driver_input+0x127>
   3c2bf:	83 3d f9 c3 03 00 01 	cmp    DWORD PTR ds:0x3c3f9,0x1
   3c2c6:	0f 85 b2 00 00 00    	jne    3c37e <driver_input+0x1e6>
   3c2cc:	b8 02 00 00 00       	mov    eax,0x2
   3c2d1:	83 3d ba 5e 03 00 00 	cmp    DWORD PTR ds:0x35eba,0x0
   3c2d8:	7e 02                	jle    3c2dc <driver_input+0x144>
   3c2da:	d1 e0                	shl    eax,1
   3c2dc:	0f af 05 20 48 02 00 	imul   eax,DWORD PTR ds:0x24820
   3c2e3:	f7 d8                	neg    eax
   3c2e5:	03 05 14 b4 03 00    	add    eax,DWORD PTR ds:0x3b414
   3c2eb:	83 f8 00             	cmp    eax,0x0
   3c2ee:	7d 05                	jge    3c2f5 <driver_input+0x15d>
   3c2f0:	05 68 01 00 00       	add    eax,0x168
   3c2f5:	83 3d 20 b4 03 00 00 	cmp    DWORD PTR ds:0x3b420,0x0
   3c2fc:	75 50                	jne    3c34e <driver_input+0x1b6>
   3c2fe:	bb 02 00 00 00       	mov    ebx,0x2
   3c303:	83 3d ba 5e 03 00 00 	cmp    DWORD PTR ds:0x35eba,0x0
   3c30a:	7e 02                	jle    3c30e <driver_input+0x176>
   3c30c:	d1 e3                	shl    ebx,1
   3c30e:	0f af 1d 20 48 02 00 	imul   ebx,DWORD PTR ds:0x24820
   3c315:	f7 db                	neg    ebx
   3c317:	81 c3 68 01 00 00    	add    ebx,0x168
   3c31d:	4b                   	dec    ebx
   3c31e:	3b c3                	cmp    eax,ebx
   3c320:	7c 52                	jl     3c374 <driver_input+0x1dc>
   3c322:	c7 05 f9 c3 03 00 00 	mov    DWORD PTR ds:0x3c3f9,0x0
   3c329:	00 00 00
   3c32c:	c7 05 14 b4 03 00 00 	mov    DWORD PTR ds:0x3b414,0x0
   3c333:	00 00 00
   3c336:	83 3d ba 5e 03 00 00 	cmp    DWORD PTR ds:0x35eba,0x0
   3c33d:	0f 8e b4 00 00 00    	jle    3c3f7 <driver_input+0x25f>
   3c343:	ff 0d ba 5e 03 00    	dec    DWORD PTR ds:0x35eba
   3c349:	e9 a9 00 00 00       	jmp    3c3f7 <driver_input+0x25f>
   3c34e:	3b 05 20 b4 03 00    	cmp    eax,DWORD PTR ds:0x3b420
   3c354:	7f 1e                	jg     3c374 <driver_input+0x1dc>
   3c356:	c7 05 f9 c3 03 00 00 	mov    DWORD PTR ds:0x3c3f9,0x0
   3c35d:	00 00 00
   3c360:	a1 20 b4 03 00       	mov    eax,ds:0x3b420
   3c365:	83 3d ba 5e 03 00 00 	cmp    DWORD PTR ds:0x35eba,0x0
   3c36c:	7e 06                	jle    3c374 <driver_input+0x1dc>
   3c36e:	ff 0d ba 5e 03 00    	dec    DWORD PTR ds:0x35eba
   3c374:	a3 14 b4 03 00       	mov    ds:0x3b414,eax
   3c379:	eb 7c                	jmp    3c3f7 <driver_input+0x25f>
   3c37b:	90                   	nop
   3c37c:	90                   	nop
   3c37d:	90                   	nop
   3c37e:	83 3d fd c3 03 00 01 	cmp    DWORD PTR ds:0x3c3fd,0x1
   3c385:	75 70                	jne    3c3f7 <driver_input+0x25f>
   3c387:	90                   	nop
   3c388:	90                   	nop
   3c389:	90                   	nop
   3c38a:	90                   	nop
   3c38b:	b8 02 00 00 00       	mov    eax,0x2
   3c390:	0f af 05 20 48 02 00 	imul   eax,DWORD PTR ds:0x24820
   3c397:	03 05 14 b4 03 00    	add    eax,DWORD PTR ds:0x3b414
   3c39d:	3d 68 01 00 00       	cmp    eax,0x168
   3c3a2:	7c 05                	jl     3c3a9 <driver_input+0x211>
   3c3a4:	2d 68 01 00 00       	sub    eax,0x168
   3c3a9:	83 3d 20 b4 03 00 00 	cmp    DWORD PTR ds:0x3b420,0x0
   3c3b0:	75 27                	jne    3c3d9 <driver_input+0x241>
   3c3b2:	bb 02 00 00 00       	mov    ebx,0x2
   3c3b7:	0f af 1d 20 48 02 00 	imul   ebx,DWORD PTR ds:0x24820
   3c3be:	43                   	inc    ebx
   3c3bf:	3b c3                	cmp    eax,ebx
   3c3c1:	7f 2d                	jg     3c3f0 <driver_input+0x258>
   3c3c3:	c7 05 fd c3 03 00 00 	mov    DWORD PTR ds:0x3c3fd,0x0
   3c3ca:	00 00 00
   3c3cd:	c7 05 14 b4 03 00 00 	mov    DWORD PTR ds:0x3b414,0x0
   3c3d4:	00 00 00
   3c3d7:	eb 1e                	jmp    3c3f7 <driver_input+0x25f>
   3c3d9:	3b 05 20 b4 03 00    	cmp    eax,DWORD PTR ds:0x3b420
   3c3df:	7c 0f                	jl     3c3f0 <driver_input+0x258>
   3c3e1:	c7 05 fd c3 03 00 00 	mov    DWORD PTR ds:0x3c3fd,0x0
   3c3e8:	00 00 00
   3c3eb:	a1 20 b4 03 00       	mov    eax,ds:0x3b420
   3c3f0:	a3 14 b4 03 00       	mov    ds:0x3b414,eax
   3c3f5:	eb 00                	jmp    3c3f7 <driver_input+0x25f>
   3c3f7:	61                   	popa
   3c3f8:	c3                   	ret

# driver confirm 0x3c401

build/intro2-selection-closure/shortcut.elf:     file format elf32-i386


Disassembly of section .text:

0003c401 <driver_accept>:
   3c401:	52                   	push   edx
   3c402:	83 3d f9 c3 03 00 00 	cmp    DWORD PTR ds:0x3c3f9,0x0
   3c409:	0f 85 c9 00 00 00    	jne    3c4d8 <driver_accept+0xd7>
   3c40f:	83 3d fd c3 03 00 00 	cmp    DWORD PTR ds:0x3c3fd,0x0
   3c416:	0f 85 bc 00 00 00    	jne    3c4d8 <driver_accept+0xd7>
   3c41c:	83 3d ba 5e 03 00 00 	cmp    DWORD PTR ds:0x35eba,0x0
   3c423:	0f 8f af 00 00 00    	jg     3c4d8 <driver_accept+0xd7>
   3c429:	80 3d 1f 0c 01 00 00 	cmp    BYTE PTR ds:0x10c1f,0x0
   3c430:	75 2b                	jne    3c45d <driver_accept+0x5c>
   3c432:	80 3d 3c 0c 01 00 00 	cmp    BYTE PTR ds:0x10c3c,0x0
   3c439:	75 22                	jne    3c45d <driver_accept+0x5c>
   3c43b:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3c442:	75 0c                	jne    3c450 <driver_accept+0x4f>
   3c444:	f7 05 18 20 03 00 ff 	test   DWORD PTR ds:0x32018,0xff
   3c44b:	00 00 00
   3c44e:	75 0d                	jne    3c45d <driver_accept+0x5c>
   3c450:	66 f7 05 81 16 03 00 	test   WORD PTR ds:0x31681,0xf0
   3c457:	f0 00
   3c459:	75 02                	jne    3c45d <driver_accept+0x5c>
   3c45b:	eb 4a                	jmp    3c4a7 <driver_accept+0xa6>
   3c45d:	83 3d e6 c4 03 00 01 	cmp    DWORD PTR ds:0x3c4e6,0x1
   3c464:	74 41                	je     3c4a7 <driver_accept+0xa6>
   3c466:	c7 05 e6 c4 03 00 01 	mov    DWORD PTR ds:0x3c4e6,0x1
   3c46d:	00 00 00
   3c470:	c7 05 ee c4 03 00 32 	mov    DWORD PTR ds:0x3c4ee,0x32
   3c477:	00 00 00
   3c47a:	c7 05 ea c4 03 00 01 	mov    DWORD PTR ds:0x3c4ea,0x1
   3c481:	00 00 00
   3c484:	66 50                	push   ax
   3c486:	66 53                	push   bx
   3c488:	66 51                	push   cx
   3c48a:	52                   	push   edx
   3c48b:	b0 26                	mov    al,0x26
   3c48d:	66 bb 54 01          	mov    bx,0x154
   3c491:	66 b9 00 00          	mov    cx,0x0
   3c495:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3c49b:	e8 e1 df 01 00       	call   5a481 <shortcut_input+0x1c51b>
   3c4a0:	5a                   	pop    edx
   3c4a1:	66 59                	pop    cx
   3c4a3:	66 5b                	pop    bx
   3c4a5:	66 58                	pop    ax
   3c4a7:	83 3d ea c4 03 00 00 	cmp    DWORD PTR ds:0x3c4ea,0x0
   3c4ae:	74 28                	je     3c4d8 <driver_accept+0xd7>
   3c4b0:	a1 20 48 02 00       	mov    eax,ds:0x24820
   3c4b5:	29 05 ee c4 03 00    	sub    DWORD PTR ds:0x3c4ee,eax
   3c4bb:	83 3d ee c4 03 00 00 	cmp    DWORD PTR ds:0x3c4ee,0x0
   3c4c2:	7f 14                	jg     3c4d8 <driver_accept+0xd7>
   3c4c4:	c7 05 ee c4 03 00 00 	mov    DWORD PTR ds:0x3c4ee,0x0
   3c4cb:	00 00 00
   3c4ce:	c7 05 ea c4 03 00 02 	mov    DWORD PTR ds:0x3c4ea,0x2
   3c4d5:	00 00 00
   3c4d8:	b8 07 00 00 00       	mov    eax,0x7
   3c4dd:	8b 04 85 9a 5e 03 00 	mov    eax,DWORD PTR [eax*4+0x35e9a]
   3c4e4:	5a                   	pop    edx
   3c4e5:	c3                   	ret

# cup commit and shortcut parser 0x3df35

build/intro2-selection-closure/shortcut.elf:     file format elf32-i386


Disassembly of section .text:

0003df35 <cup_accept+0x813>:
   3df35:	bb 60 ec 03 00       	mov    ebx,0x3ec60
   3df3a:	81 c3 c0 00 00 00    	add    ebx,0xc0
   3df40:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3df45:	c1 e0 08             	shl    eax,0x8
   3df48:	a0 12 dd 03 00       	mov    al,ds:0x3dd12
   3df4d:	f7 d0                	not    eax
   3df4f:	89 43 07             	mov    DWORD PTR [ebx+0x7],eax
   3df52:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3df57:	8b 04 85 fd cd 03 00 	mov    eax,DWORD PTR [eax*4+0x3cdfd]
   3df5e:	f7 d0                	not    eax
   3df60:	89 43 03             	mov    DWORD PTR [ebx+0x3],eax
   3df63:	61                   	popa
   3df64:	f9                   	stc
   3df65:	c3                   	ret

0003df66 <shortcut_input>:
   3df66:	60                   	pusha
   3df67:	e4 60                	in     al,0x60
   3df69:	0f ba e0 07          	bt     eax,0x7
   3df6d:	73 0f                	jae    3df7e <shortcut_input+0x18>
   3df6f:	c7 05 05 e2 03 00 00 	mov    DWORD PTR ds:0x3e205,0x0
   3df76:	00 00 00
   3df79:	e9 de 00 00 00       	jmp    3e05c <shortcut_input+0xf6>
   3df7e:	83 3d 05 e2 03 00 01 	cmp    DWORD PTR ds:0x3e205,0x1
   3df85:	0f 84 d1 00 00 00    	je     3e05c <shortcut_input+0xf6>
   3df8b:	c7 05 05 e2 03 00 01 	mov    DWORD PTR ds:0x3e205,0x1
   3df92:	00 00 00
   3df95:	bb e3 e1 03 00       	mov    ebx,0x3e1e3
   3df9a:	03 1d fb e1 03 00    	add    ebx,DWORD PTR ds:0x3e1fb
   3dfa0:	8b 15 fb e1 03 00    	mov    edx,DWORD PTR ds:0x3e1fb
   3dfa6:	88 82 e3 e1 03 00    	mov    BYTE PTR [edx+0x3e1e3],al
   3dfac:	42                   	inc    edx
   3dfad:	3b 15 f7 e1 03 00    	cmp    edx,DWORD PTR ds:0x3e1f7
   3dfb3:	7c 06                	jl     3dfbb <shortcut_input+0x55>
   3dfb5:	2b 15 f7 e1 03 00    	sub    edx,DWORD PTR ds:0x3e1f7
   3dfbb:	89 15 fb e1 03 00    	mov    DWORD PTR ds:0x3e1fb,edx
   3dfc1:	8b 0d f7 e1 03 00    	mov    ecx,DWORD PTR ds:0x3e1f7
   3dfc7:	8b f3                	mov    esi,ebx
   3dfc9:	81 fe e3 e1 03 00    	cmp    esi,0x3e1e3
   3dfcf:	7d 06                	jge    3dfd7 <shortcut_input+0x71>
   3dfd1:	03 35 f7 e1 03 00    	add    esi,DWORD PTR ds:0x3e1f7
   3dfd7:	80 3e 13             	cmp    BYTE PTR [esi],0x13
   3dfda:	75 16                	jne    3dff2 <shortcut_input+0x8c>
   3dfdc:	8b de                	mov    ebx,esi
   3dfde:	43                   	inc    ebx
   3dfdf:	81 fb f7 e1 03 00    	cmp    ebx,0x3e1f7
   3dfe5:	7c 06                	jl     3dfed <shortcut_input+0x87>
   3dfe7:	2b 1d f7 e1 03 00    	sub    ebx,DWORD PTR ds:0x3e1f7
   3dfed:	80 3b 21             	cmp    BYTE PTR [ebx],0x21
   3dff0:	74 06                	je     3dff8 <shortcut_input+0x92>
   3dff2:	4e                   	dec    esi
   3dff3:	49                   	dec    ecx
   3dff4:	75 d3                	jne    3dfc9 <shortcut_input+0x63>
   3dff6:	eb 64                	jmp    3e05c <shortcut_input+0xf6>
   3dff8:	8b de                	mov    ebx,esi
   3dffa:	ba 00 00 00 00       	mov    edx,0x0
   3dfff:	8b f3                	mov    esi,ebx
   3e001:	8b 3c 95 1d e2 03 00 	mov    edi,DWORD PTR [edx*4+0x3e21d]
   3e008:	83 ff ff             	cmp    edi,0xffffffff
   3e00b:	74 4f                	je     3e05c <shortcut_input+0xf6>
   3e00d:	81 fe f7 e1 03 00    	cmp    esi,0x3e1f7
   3e013:	7c 06                	jl     3e01b <shortcut_input+0xb5>
   3e015:	2b 35 f7 e1 03 00    	sub    esi,DWORD PTR ds:0x3e1f7
   3e01b:	80 3f 00             	cmp    BYTE PTR [edi],0x0
   3e01e:	74 15                	je     3e035 <shortcut_input+0xcf>
   3e020:	b8 e3 e1 03 00       	mov    eax,0x3e1e3
   3e025:	03 05 fb e1 03 00    	add    eax,DWORD PTR ds:0x3e1fb
   3e02b:	3b f0                	cmp    esi,eax
   3e02d:	74 2d                	je     3e05c <shortcut_input+0xf6>
   3e02f:	a6                   	cmps   BYTE PTR ds:[esi],BYTE PTR es:[edi]
   3e030:	74 db                	je     3e00d <shortcut_input+0xa7>
   3e032:	42                   	inc    edx
   3e033:	eb ca                	jmp    3dfff <shortcut_input+0x99>
   3e035:	b8 00 00 00 00       	mov    eax,0x0
   3e03a:	8b 0d f7 e1 03 00    	mov    ecx,DWORD PTR ds:0x3e1f7
   3e040:	bf e3 e1 03 00       	mov    edi,0x3e1e3
   3e045:	f3 aa                	rep stos BYTE PTR es:[edi],al
   3e047:	c7 05 fb e1 03 00 00 	mov    DWORD PTR ds:0x3e1fb,0x0
   3e04e:	00 00 00
   3e051:	66 c7 05 ff e1 03 00 	mov    WORD PTR ds:0x3e1ff,0x0
   3e058:	00 00
   3e05a:	eb 07                	jmp    3e063 <shortcut_input+0xfd>
   3e05c:	ba ff ff ff ff       	mov    edx,0xffffffff
   3e061:	eb 00                	jmp    3e063 <shortcut_input+0xfd>
   3e063:	83 fa ff             	cmp    edx,0xffffffff
   3e066:	74 56                	je     3e0be <shortcut_input+0x158>
   3e068:	83 fa 04             	cmp    edx,0x4
   3e06b:	74 3b                	je     3e0a8 <shortcut_input+0x142>
   3e06d:	88 15 12 dd 03 00    	mov    BYTE PTR ds:0x3dd12,dl
   3e073:	c7 05 09 e2 03 00 00 	mov    DWORD PTR ds:0x3e209,0x0
   3e07a:	00 00 00
   3e07d:	c7 05 0d e2 03 00 00 	mov    DWORD PTR ds:0x3e20d,0x0
   3e084:	00 00 00
   3e087:	c7 05 11 e2 03 00 00 	mov    DWORD PTR ds:0x3e211,0x0
   3e08e:	00 00 00
   3e091:	c7 05 15 e2 03 00 00 	mov    DWORD PTR ds:0x3e215,0x0
   3e098:	00 00 00
   3e09b:	c7 04 95 09 e2 03 00 	mov    DWORD PTR [edx*4+0x3e209],0x1
   3e0a2:	01 00 00 00
   3e0a6:	eb 16                	jmp    3e0be <shortcut_input+0x158>
   3e0a8:	c7 04 95 09 e2 03 00 	mov    DWORD PTR [edx*4+0x3e209],0x1
   3e0af:	01 00 00 00
   3e0b3:	66 c7 05 ae 35 03 00 	mov    WORD PTR ds:0x335ae,0x7
   3e0ba:	07 00
   3e0bc:	eb 00                	jmp    3e0be <shortcut_input+0x158>

# driver commit 0x3c861

build/intro2-selection-closure/shortcut.elf:     file format elf32-i386


Disassembly of section .text:

0003c861 <driver_accept+0x460>:
   3c861:	b8 9a 5e 03 00       	mov    eax,0x35e9a
   3c866:	83 c0 1c             	add    eax,0x1c
   3c869:	8b 00                	mov    eax,DWORD PTR [eax]
   3c86b:	bf 60 ec 03 00       	mov    edi,0x3ec60
   3c870:	b9 00 00 00 00       	mov    ecx,0x0
   3c875:	3b 07                	cmp    eax,DWORD PTR [edi]
   3c877:	74 07                	je     3c880 <driver_accept+0x47f>
   3c879:	0f ba 77 04 00       	btr    DWORD PTR [edi+0x4],0x0
   3c87e:	eb 05                	jmp    3c885 <driver_accept+0x484>
   3c880:	0f ba 6f 04 00       	bts    DWORD PTR [edi+0x4],0x0
   3c885:	83 c7 18             	add    edi,0x18
   3c888:	41                   	inc    ecx
   3c889:	83 f9 08             	cmp    ecx,0x8
   3c88c:	7c e7                	jl     3c875 <driver_accept+0x474>
   3c88e:	f9                   	stc
   3c88f:	c3                   	ret
