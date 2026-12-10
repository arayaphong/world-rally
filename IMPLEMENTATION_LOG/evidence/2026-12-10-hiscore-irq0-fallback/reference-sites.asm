
build/hiscore/irq0-fallback-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

000005d8 <.data+0x5d8>:
     5d8:	66 50                                           	push   ax
     5da:	66 53                                           	push   bx
     5dc:	66 b8 04 02                                     	mov    ax,0x204
     5e0:	80 c3 08                                        	add    bl,0x8
     5e3:	cd 31                                           	int    0x31
     5e5:	66 5b                                           	pop    bx
     5e7:	66 58                                           	pop    ax
     5e9:	c3                                              	ret
     5ea:	66 50                                           	push   ax
     5ec:	66 53                                           	push   bx
     5ee:	66 b8 05 02                                     	mov    ax,0x205
     5f2:	80 c3 08                                        	add    bl,0x8
     5f5:	cd 31                                           	int    0x31
     5f7:	66 5b                                           	pop    bx
     5f9:	66 58                                           	pop    ax
     5fb:	c3                                              	ret

build/hiscore/irq0-fallback-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

000006e0 <.data+0x6e0>:
     6e0:	66 b8 00 09                                     	mov    ax,0x900
     6e4:	cd 31                                           	int    0x31
     6e6:	66 50                                           	push   ax
     6e8:	32 db                                           	xor    bl,bl
     6ea:	e8 e9 fe ff ff                                  	call   0x5d8
     6ef:	66 89 0d 0e 45 02 00                            	mov    WORD PTR ds:0x2450e,cx
     6f6:	89 15 0a 45 02 00                               	mov    DWORD PTR ds:0x2450a,edx
     6fc:	32 db                                           	xor    bl,bl
     6fe:	33 c9                                           	xor    ecx,ecx
     700:	66 8c c9                                        	mov    cx,cs
     703:	ba b1 2d 03 00                                  	mov    edx,0x32db1
     708:	e8 dd fe ff ff                                  	call   0x5ea
     70d:	b0 30                                           	mov    al,0x30
     70f:	e6 43                                           	out    0x43,al
     711:	b0 00                                           	mov    al,0x0
     713:	e6 40                                           	out    0x40,al
     715:	b0 41                                           	mov    al,0x41
     717:	e6 40                                           	out    0x40,al
     719:	e8 39 00 00 00                                  	call   0x757
     71e:	e4 21                                           	in     al,0x21
     720:	66 0f ba f0 00                                  	btr    ax,0x0
     725:	e6 21                                           	out    0x21,al
     727:	66 58                                           	pop    ax
     729:	cd 31                                           	int    0x31
     72b:	c3                                              	ret
     72c:	66 b8 00 09                                     	mov    ax,0x900
     730:	cd 31                                           	int    0x31
     732:	66 50                                           	push   ax
     734:	32 db                                           	xor    bl,bl
     736:	66 8b 0d 0e 45 02 00                            	mov    cx,WORD PTR ds:0x2450e
     73d:	8b 15 0a 45 02 00                               	mov    edx,DWORD PTR ds:0x2450a
     743:	e8 a2 fe ff ff                                  	call   0x5ea
     748:	b0 36                                           	mov    al,0x36
     74a:	e6 43                                           	out    0x43,al
     74c:	32 c0                                           	xor    al,al
     74e:	e6 40                                           	out    0x40,al
     750:	e6 40                                           	out    0x40,al
     752:	66 58                                           	pop    ax
     754:	cd 31                                           	int    0x31
     756:	c3                                              	ret
     757:	66 b8 00 09                                     	mov    ax,0x900
     75b:	cd 31                                           	int    0x31
     75d:	66 50                                           	push   ax
     75f:	b0 30                                           	mov    al,0x30
     761:	e6 43                                           	out    0x43,al
     763:	66 ba da 03                                     	mov    dx,0x3da
     767:	ec                                              	in     al,dx
     768:	a8 08                                           	test   al,0x8
     76a:	75 fb                                           	jne    0x767
     76c:	ec                                              	in     al,dx
     76d:	a8 08                                           	test   al,0x8
     76f:	74 fb                                           	je     0x76c
     771:	32 c0                                           	xor    al,al
     773:	e6 40                                           	out    0x40,al
     775:	e6 40                                           	out    0x40,al
     777:	ec                                              	in     al,dx
     778:	a8 08                                           	test   al,0x8
     77a:	75 fb                                           	jne    0x777
     77c:	ec                                              	in     al,dx
     77d:	a8 08                                           	test   al,0x8
     77f:	74 fb                                           	je     0x77c
     781:	e4 40                                           	in     al,0x40
     783:	8a e0                                           	mov    ah,al
     785:	e4 40                                           	in     al,0x40
     787:	86 c4                                           	xchg   ah,al
     789:	66 f7 d8                                        	neg    ax
     78c:	66 2d c0 00                                     	sub    ax,0xc0
     790:	66 a3 10 45 02 00                               	mov    ds:0x24510,ax
     796:	66 8b d8                                        	mov    bx,ax
     799:	ec                                              	in     al,dx
     79a:	a8 08                                           	test   al,0x8
     79c:	74 fb                                           	je     0x799
     79e:	ec                                              	in     al,dx
     79f:	a8 08                                           	test   al,0x8
     7a1:	75 fb                                           	jne    0x79e
     7a3:	8a c3                                           	mov    al,bl
     7a5:	e6 40                                           	out    0x40,al
     7a7:	8a c7                                           	mov    al,bh
     7a9:	e6 40                                           	out    0x40,al
     7ab:	66 58                                           	pop    ax
     7ad:	cd 31                                           	int    0x31
     7af:	c3                                              	ret
