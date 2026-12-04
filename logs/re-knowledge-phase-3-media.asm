# WorldRal/ROAD.EXE SHA-256 3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a
# Patched physical file offsets. x86 32-bit Intel syntax.

# VGA mode query [0xe13a, 0xe145)
e13a:	66 50                                           	push   ax
e13c:	b4 0f                                           	mov    ah,0xf
e13e:	cd 10                                           	int    0x10
e140:	f8                                              	clc
e141:	3c 13                                           	cmp    al,0x13
e143:	75 03                                           	jne    0xe148

# sample two indexed pixels [0x34643, 0x34651)
34643:	8a 06                                           	mov    al,BYTE PTR [esi]
34645:	03 cb                                           	add    ecx,ebx
34647:	13 f2                                           	adc    esi,edx
34649:	8a 26                                           	mov    ah,BYTE PTR [esi]
3464b:	03 cb                                           	add    ecx,ebx
3464d:	13 f2                                           	adc    esi,edx
3464f:	66 ab                                           	stos   WORD PTR es:[edi],ax

# scene display dispatch [0x7247a, 0x72488)
7247a:	83 3d 3c 47 06 00 02                            	cmp    DWORD PTR ds:0x6473c,0x2
72481:	7c 05                                           	jl     0x72488
72483:	e8 a1 50 fe ff                                  	call   0x57529

# display path selection [0x575fe, 0x5760b)
575fe:	80 3d ce 81 04 00 00                            	cmp    BYTE PTR ds:0x481ce,0x0
57605:	0f 85 5c ea ff ff                               	jne    0x56067

# buffer to VGA [0x5763e, 0x57679)
5763e:	8b 1d 7d 98 04 00                               	mov    ebx,DWORD PTR ds:0x4987d
57644:	bf 00 00 0a 00                                  	mov    edi,0xa0000
57649:	2b 3d 55 01 00 00                               	sub    edi,DWORD PTR ds:0x155
5764f:	81 c7 40 01 00 00                               	add    edi,0x140
57655:	8b 35 65 06 00 00                               	mov    esi,DWORD PTR ds:0x665
5765b:	81 c6 40 01 00 00                               	add    esi,0x140
57661:	03 f3                                           	add    esi,ebx
57663:	03 f3                                           	add    esi,ebx
57665:	03 f3                                           	add    esi,ebx
57667:	03 f3                                           	add    esi,ebx
57669:	b9 e0 3d 00 00                                  	mov    ecx,0x3de0
5766e:	2b cb                                           	sub    ecx,ebx
57670:	f3 a5                                           	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
57672:	33 c0                                           	xor    eax,eax
57674:	8b cb                                           	mov    ecx,ebx
57676:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
57678:	c3                                              	ret

# write VGA palette [0x6732c, 0x6734e)
6732c:	e8 47 6e fa ff                                  	call   0xe178
67331:	b9 00 03 00 00                                  	mov    ecx,0x300
67336:	ba c8 03 00 00                                  	mov    edx,0x3c8
6733b:	b0 00                                           	mov    al,0x0
6733d:	ee                                              	out    dx,al
6733e:	66 ba c9 03                                     	mov    dx,0x3c9
67342:	be cc 98 05 00                                  	mov    esi,0x598cc
67347:	ac                                              	lods   al,BYTE PTR ds:[esi]
67348:	ee                                              	out    dx,al
67349:	eb 00                                           	jmp    0x6734b
6734b:	e2 fa                                           	loop   0x67347
6734d:	c3                                              	ret

# music play dispatch [0x2fb99, 0x2fb9e)
2fb99:	e9 62 6e 07 00                                  	jmp    0xa6a00

# scene poll dispatch [0x308ff, 0x30904)
308ff:	e8 5e 61 07 00                                  	call   0xa6a62

# IRQ mix dispatch [0x96cb8, 0x96cbd)
96cb8:	e8 b8 fd 00 00                                  	call   0xa6a75

# poll then continue scene [0xa6a62, 0xa6a75)
a6a62:	9c                                              	pushf
a6a63:	60                                              	pusha
a6a64:	06                                              	push   es
a6a65:	1e                                              	push   ds
a6a66:	07                                              	pop    es
a6a67:	fc                                              	cld
a6a68:	e8 6a 06 00 00                                  	call   0xa70d7
a6a6d:	07                                              	pop    es
a6a6e:	61                                              	popa
a6a6f:	9d                                              	popf
a6a70:	e9 d7 b9 fc ff                                  	jmp    0x7244c

# game effects then PCM in IRQ [0xa6a75, 0xa6ab4)
a6a75:	e8 8e 0f ff ff                                  	call   0x97a08
a6a7a:	9c                                              	pushf
a6a7b:	60                                              	pusha
a6a7c:	06                                              	push   es
a6a7d:	1e                                              	push   ds
a6a7e:	07                                              	pop    es
a6a7f:	fc                                              	cld
a6a80:	e8 00 00 00 00                                  	call   0xa6a85
a6a85:	5d                                              	pop    ebp
a6a86:	81 ed 85 8c 09 00                               	sub    ebp,0x98c85
a6a8c:	0f b7 85 87 26 08 00                            	movzx  eax,WORD PTR [ebp+0x82687]
a6a93:	50                                              	push   eax
a6a94:	0f b6 85 83 26 08 00                            	movzx  eax,BYTE PTR [ebp+0x82683]
a6a9b:	50                                              	push   eax
a6a9c:	ff b5 3c 1d 08 00                               	push   DWORD PTR [ebp+0x81d3c]
a6aa2:	ff b5 38 1d 08 00                               	push   DWORD PTR [ebp+0x81d38]
a6aa8:	e8 ca 06 00 00                                  	call   0xa7177
a6aad:	83 c4 10                                        	add    esp,0x10
a6ab0:	07                                              	pop    es
a6ab1:	61                                              	popa
a6ab2:	9d                                              	popf
a6ab3:	c3                                              	ret

# construct level digits [0x67f4a, 0x67f5f)
67f4a:	a1 da 93 05 00                                  	mov    eax,ds:0x593da
67f4f:	f7 d0                                           	not    eax
67f51:	86 c4                                           	xchg   ah,al
67f53:	05 30 30 00 00                                  	add    eax,0x3030
67f58:	bf fd 83 06 00                                  	mov    edi,0x683fd
67f5d:	66 ab                                           	stos   WORD PTR es:[edi],ax

# select track number [0x680d8, 0x680f4)
680d8:	a1 da 93 05 00                                  	mov    eax,ds:0x593da
680dd:	f7 d0                                           	not    eax
680df:	0f b6 dc                                        	movzx  ebx,ah
680e2:	6b db 05                                        	imul   ebx,ebx,0x5
680e5:	02 d8                                           	add    bl,al
680e7:	0f b6 83 cf b8 05 00                            	movzx  eax,BYTE PTR [ebx+0x5b8cf]
680ee:	a3 27 1e 02 00                                  	mov    ds:0x21e27,eax
680f3:	c3                                              	ret
