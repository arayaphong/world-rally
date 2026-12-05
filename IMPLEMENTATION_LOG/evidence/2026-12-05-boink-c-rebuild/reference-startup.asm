
reference.elf:     file format elf32-i386


Disassembly of section .text:

000109d4 <_binary_image_bin_start+0x9d4>:
   109d4:	66 b8 00 09          	mov    ax,0x900
   109d8:	cd 31                	int    0x31
   109da:	66 50                	push   ax
   109dc:	32 db                	xor    bl,bl
   109de:	e8 e9 fe ff ff       	call   108cc <wrf_entry+0x290>
   109e3:	66 89 0d 02 48 02 00 	mov    WORD PTR ds:0x24802,cx
   109ea:	89 15 fe 47 02 00    	mov    DWORD PTR ds:0x247fe,edx
   109f0:	32 db                	xor    bl,bl
   109f2:	33 c9                	xor    ecx,ecx
   109f4:	66 8c c9             	mov    cx,cs
   109f7:	ba ac 24 03 00       	mov    edx,0x324ac
   109fc:	e8 dd fe ff ff       	call   108de <wrf_entry+0x2a2>
   10a01:	b0 30                	mov    al,0x30
   10a03:	e6 43                	out    0x43,al
   10a05:	b0 00                	mov    al,0x0
   10a07:	e6 40                	out    0x40,al
   10a09:	b0 41                	mov    al,0x41
   10a0b:	e6 40                	out    0x40,al
   10a0d:	e8 39 00 00 00       	call   10a4b <wrf_entry+0x40f>
   10a12:	e4 21                	in     al,0x21
   10a14:	66 0f ba f0 00       	btr    ax,0x0
   10a19:	e6 21                	out    0x21,al
   10a1b:	66 58                	pop    ax
   10a1d:	cd 31                	int    0x31
   10a1f:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

00010a4b <_binary_image_bin_start+0xa4b>:
   10a4b:	66 b8 00 09          	mov    ax,0x900
   10a4f:	cd 31                	int    0x31
   10a51:	66 50                	push   ax
   10a53:	b0 30                	mov    al,0x30
   10a55:	e6 43                	out    0x43,al
   10a57:	66 ba da 03          	mov    dx,0x3da
   10a5b:	ec                   	in     al,dx
   10a5c:	a8 08                	test   al,0x8
   10a5e:	75 fb                	jne    10a5b <wrf_entry+0x41f>
   10a60:	ec                   	in     al,dx
   10a61:	a8 08                	test   al,0x8
   10a63:	74 fb                	je     10a60 <wrf_entry+0x424>
   10a65:	32 c0                	xor    al,al
   10a67:	e6 40                	out    0x40,al
   10a69:	e6 40                	out    0x40,al
   10a6b:	ec                   	in     al,dx
   10a6c:	a8 08                	test   al,0x8
   10a6e:	75 fb                	jne    10a6b <wrf_entry+0x42f>
   10a70:	ec                   	in     al,dx
   10a71:	a8 08                	test   al,0x8
   10a73:	74 fb                	je     10a70 <wrf_entry+0x434>
   10a75:	e4 40                	in     al,0x40
   10a77:	8a e0                	mov    ah,al
   10a79:	e4 40                	in     al,0x40
   10a7b:	86 c4                	xchg   ah,al
   10a7d:	66 f7 d8             	neg    ax
   10a80:	66 2d c0 00          	sub    ax,0xc0
   10a84:	66 a3 04 48 02 00    	mov    ds:0x24804,ax
   10a8a:	66 8b d8             	mov    bx,ax
   10a8d:	ec                   	in     al,dx
   10a8e:	a8 08                	test   al,0x8
   10a90:	74 fb                	je     10a8d <wrf_entry+0x451>
   10a92:	ec                   	in     al,dx
   10a93:	a8 08                	test   al,0x8
   10a95:	75 fb                	jne    10a92 <wrf_entry+0x456>
   10a97:	8a c3                	mov    al,bl
   10a99:	e6 40                	out    0x40,al
   10a9b:	8a c7                	mov    al,bh
   10a9d:	e6 40                	out    0x40,al
   10a9f:	66 58                	pop    ax
   10aa1:	cd                   	.byte 0xcd

reference.elf:     file format elf32-i386


Disassembly of section .text:

00010b81 <_binary_image_bin_start+0xb81>:
   10b81:	50                   	push   eax
   10b82:	0f b7 05 0e 48 02 00 	movzx  eax,WORD PTR ds:0x2480e
   10b89:	66 3b 05 0e 48 02 00 	cmp    ax,WORD PTR ds:0x2480e
   10b90:	74 f7                	je     10b89 <wrf_entry+0x54d>
   10b92:	0f b7 05 0e 48 02 00 	movzx  eax,WORD PTR ds:0x2480e
   10b99:	3b 05 14 48 02 00    	cmp    eax,DWORD PTR ds:0x24814
   10b9f:	7d 0e                	jge    10baf <wrf_entry+0x573>
   10ba1:	a1 14 48 02 00       	mov    eax,ds:0x24814
   10ba6:	66 39 05 0e 48 02 00 	cmp    WORD PTR ds:0x2480e,ax
   10bad:	7c f7                	jl     10ba6 <wrf_entry+0x56a>
   10baf:	a3 10 48 02 00       	mov    ds:0x24810,eax
   10bb4:	66 c7 05 0e 48 02 00 	mov    WORD PTR ds:0x2480e,0x0
   10bbb:	00 00
   10bbd:	58                   	pop    eax
   10bbe:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

00032159 <_binary_image_bin_start+0x22159>:
   32159:	fb                   	sti
   3215a:	fc                   	cld
   3215b:	1e                   	push   ds
   3215c:	07                   	pop    es
   3215d:	e8 f7 e4 fd ff       	call   10659 <wrf_entry+0x1d>
   32162:	c7 05 ac 24 03 00 00 	mov    DWORD PTR ds:0x324ac,0x0
   32169:	00 00 00
   3216c:	89 25 51 16 03 00    	mov    DWORD PTR ds:0x31651,esp
   32172:	c6 05 92 27 03 00 00 	mov    BYTE PTR ds:0x32792,0x0
   32179:	e8 d6 0a 00 00       	call   32c54 <wrf_entry+0x22618>
   3217e:	0f 82 c1 02 00 00    	jb     32445 <wrf_entry+0x21e09>
   32184:	c7 05 55 21 03 00 01 	mov    DWORD PTR ds:0x32155,0x1
   3218b:	00 00 00
   3218e:	80 3d 92 27 03 00 0b 	cmp    BYTE PTR ds:0x32792,0xb
   32195:	0f 85 aa 02 00 00    	jne    32445 <wrf_entry+0x21e09>
   3219b:	c6 05 d0 23 03 00 00 	mov    BYTE PTR ds:0x323d0,0x0
   321a2:	e8 65 29 ff ff       	call   24b0c <wrf_entry+0x144d0>
   321a7:	e8 e7 ba 01 00       	call   4dc93 <wrf_entry+0x3d657>
   321ac:	e8 9c e7 fd ff       	call   1094d <wrf_entry+0x311>
   321b1:	c7 05 55 21 03 00 07 	mov    DWORD PTR ds:0x32155,0x7
   321b8:	00 00 00
   321bb:	0f 82 84 02 00 00    	jb     32445 <wrf_entry+0x21e09>
   321c1:	c7 05 55 21 03 00 02 	mov    DWORD PTR ds:0x32155,0x2
   321c8:	00 00 00
   321cb:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   321d2:	74 34                	je     32208 <wrf_entry+0x21bcc>
   321d4:	80 3d 83 26 06 00 10 	cmp    BYTE PTR ds:0x62683,0x10
   321db:	74 20                	je     321fd <wrf_entry+0x21bc1>
   321dd:	80 3d 83 26 06 00 20 	cmp    BYTE PTR ds:0x62683,0x20
   321e4:	74 17                	je     321fd <wrf_entry+0x21bc1>
   321e6:	80 3d 83 26 06 00 21 	cmp    BYTE PTR ds:0x62683,0x21
   321ed:	74 0e                	je     321fd <wrf_entry+0x21bc1>
   321ef:	80 3d 83 26 06 00 22 	cmp    BYTE PTR ds:0x62683,0x22
   321f6:	74 05                	je     321fd <wrf_entry+0x21bc1>
   321f8:	e9 48 02 00 00       	jmp    32445 <wrf_entry+0x21e09>
   321fd:	e8 5f 66 03 00       	call   68861 <wrf_entry+0x58225>
   32202:	0f 82 3d 02 00 00    	jb     32445 <wrf_entry+0x21e09>
   32208:	fb                   	sti
   32209:	e4 21                	in     al,0x21
   3220b:	66 50                	push   ax
   3220d:	c7 05 e3 16 03 00 00 	mov    DWORD PTR ds:0x316e3,0x0
   32214:	00 00 00
   32217:	e8 78 ba 01 00       	call   4dc94 <wrf_entry+0x3d658>
   3221c:	e8 da e6 fd ff       	call   108fb <wrf_entry+0x2bf>
   32221:	66 58                	pop    ax
   32223:	e6 21                	out    0x21,al

reference.elf:     file format elf32-i386


Disassembly of section .text:

00032334 <_binary_image_bin_start+0x22334>:
   32334:	c7 05 94 26 03 00 00 	mov    DWORD PTR ds:0x32694,0x0
   3233b:	00 00 00
   3233e:	e8 91 e6 fd ff       	call   109d4 <wrf_entry+0x398>
   32343:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   3234a:	74 1a                	je     32366 <wrf_entry+0x21d2a>
   3234c:	c7 05 55 21 03 00 09 	mov    DWORD PTR ds:0x32155,0x9
   32353:	00 00 00
   32356:	e8 98 65 03 00       	call   688f3 <wrf_entry+0x582b7>
   3235b:	0f 82 83 00 00 00    	jb     323e4 <wrf_entry+0x21da8>
   32361:	e8 da 6c 03 00       	call   69040 <wrf_entry+0x58a04>
   32366:	e8 68 0a 00 00       	call   32dd3 <wrf_entry+0x22797>
   3236b:	0f b7 05 0e 48 02 00 	movzx  eax,WORD PTR ds:0x2480e
   32372:	66 3b 05 0e 48 02 00 	cmp    ax,WORD PTR ds:0x2480e
   32379:	74 f7                	je     32372 <wrf_entry+0x21d36>
   3237b:	66 c7 05 0e 48 02 00 	mov    WORD PTR ds:0x2480e,0x0
   32382:	00 00
   32384:	0f b7 05 0e 48 02 00 	movzx  eax,WORD PTR ds:0x2480e
   3238b:	66 3b 05 0e 48 02 00 	cmp    ax,WORD PTR ds:0x2480e
   32392:	74 f7                	je     3238b <wrf_entry+0x21d4f>
   32394:	66 c7 05 0e 48 02 00 	mov    WORD PTR ds:0x2480e,0x0
   3239b:	00 00
   3239d:	c7 05 25 00 01 00 00 	mov    DWORD PTR ds:0x10025,0x0
   323a4:	00 00 00
   323a7:	83 3d 29 00 01 00 00 	cmp    DWORD PTR ds:0x10029,0x0
   323ae:	75 0a                	jne    323ba <wrf_entry+0x21d7e>
   323b0:	e8 cc e7 fd ff       	call   10b81 <wrf_entry+0x545>
   323b5:	e8 a8 68 04 00       	call   78c62 <wrf_entry+0x68626>
   323ba:	80 3d d0 23 03 00 01 	cmp    BYTE PTR ds:0x323d0,0x1
   323c1:	74 0e                	je     323d1 <wrf_entry+0x21d95>
   323c3:	80 3d ce 23 03 00 01 	cmp    BYTE PTR ds:0x323ce,0x1
   323ca:	74 05                	je     323d1 <wrf_entry+0x21d95>
   323cc:	eb d9                	jmp    323a7 <wrf_entry+0x21d6b>

reference.elf:     file format elf32-i386


Disassembly of section .text:

000323d1 <_binary_image_bin_start+0x223d1>:
   323d1:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   323d8:	74 0a                	je     323e4 <wrf_entry+0x21da8>
   323da:	e8 03 6d 03 00       	call   690e2 <wrf_entry+0x58aa6>
   323df:	e8 ab 65 03 00       	call   6898f <wrf_entry+0x58353>
   323e4:	e8 37 e6 fd ff       	call   10a20 <wrf_entry+0x3e4>

reference.elf:     file format elf32-i386


Disassembly of section .text:

000324b0 <_binary_image_bin_start+0x224b0>:
   324b0:	60                   	pusha
   324b1:	9c                   	pushf
   324b2:	80 3d 12 00 01 00 00 	cmp    BYTE PTR ds:0x10012,0x0
   324b9:	74 0e                	je     324c9 <wrf_entry+0x21e8d>
   324bb:	66 83 3d fc 25 03 00 	cmp    WORD PTR ds:0x325fc,0x1
   324c2:	01
   324c3:	0f 84 05 01 00 00    	je     325ce <wrf_entry+0x21f92>
   324c9:	83 3d ac 24 03 00 00 	cmp    DWORD PTR ds:0x324ac,0x0
   324d0:	75 17                	jne    324e9 <wrf_entry+0x21ead>
   324d2:	66 ba da 03          	mov    dx,0x3da
   324d6:	ec                   	in     al,dx
   324d7:	83 e0 08             	and    eax,0x8
   324da:	48                   	dec    eax
   324db:	f7 d8                	neg    eax
   324dd:	66 01 05 04 48 02 00 	add    WORD PTR ds:0x24804,ax
   324e4:	ec                   	in     al,dx
   324e5:	a8 08                	test   al,0x8
   324e7:	74 fb                	je     324e4 <wrf_entry+0x21ea8>
   324e9:	66 a1 04 48 02 00    	mov    ax,ds:0x24804
   324ef:	80 3d 12 00 01 00 00 	cmp    BYTE PTR ds:0x10012,0x0
   324f6:	74 07                	je     324ff <wrf_entry+0x21ec3>
   324f8:	66 2b 05 fe 25 03 00 	sub    ax,WORD PTR ds:0x325fe
   324ff:	e6 40                	out    0x40,al
   32501:	8a c4                	mov    al,ah
   32503:	e6 40                	out    0x40,al
   32505:	e4 60                	in     al,0x60

reference.elf:     file format elf32-i386


Disassembly of section .text:

00032584 <_binary_image_bin_start+0x22584>:
   32584:	83 3d ac 24 03 00 01 	cmp    DWORD PTR ds:0x324ac,0x1
   3258b:	74 07                	je     32594 <wrf_entry+0x21f58>
   3258d:	66 ff 05 0e 48 02 00 	inc    WORD PTR ds:0x2480e
   32594:	e8 9a da fd ff       	call   10033 <_binary_image_bin_start+0x33>
   32599:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   325a0:	74 0e                	je     325b0 <wrf_entry+0x21f74>
   325a2:	80 3d 83 26 06 00 10 	cmp    BYTE PTR ds:0x62683,0x10
   325a9:	75 05                	jne    325b0 <wrf_entry+0x21f74>
   325ab:	e8 75 68 03 00       	call   68e25 <wrf_entry+0x587e9>
   325b0:	66 a1 04 48 02 00    	mov    ax,ds:0x24804
   325b6:	66 01 05 fc 47 02 00 	add    WORD PTR ds:0x247fc,ax
   325bd:	73 08                	jae    325c7 <wrf_entry+0x21f8b>
   325bf:	9d                   	popf
   325c0:	61                   	popa
   325c1:	ff 2d fe 47 02 00    	jmp    FWORD PTR ds:0x247fe
   325c7:	b0 20                	mov    al,0x20
   325c9:	e6 20                	out    0x20,al
   325cb:	9d                   	popf
   325cc:	61                   	popa
   325cd:	cf                   	iret

reference.elf:     file format elf32-i386


Disassembly of section .text:

00032dc1 <_binary_image_bin_start+0x22dc1>:
   32dc1:	0f b6 05 d3 27 03 00 	movzx  eax,BYTE PTR ds:0x327d3
   32dc8:	a3 14 48 02 00       	mov    ds:0x24814,eax
   32dcd:	61                   	popa
   32dce:	f8                   	clc
   32dcf:	c3                   	ret
   32dd0:	61                   	popa
   32dd1:	f9                   	stc
   32dd2:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003b2d0 <_binary_image_bin_start+0x2b2d0>:
   3b2d0:	a1 cc b2 03 00       	mov    eax,ds:0x3b2cc
   3b2d5:	f7 d0                	not    eax
   3b2d7:	0f b6 dc             	movzx  ebx,ah
   3b2da:	6b db 05             	imul   ebx,ebx,0x5
   3b2dd:	02 d8                	add    bl,al
   3b2df:	8b 1c 9d 56 b3 03 00 	mov    ebx,DWORD PTR [ebx*4+0x3b356]
   3b2e6:	89 1d 52 b3 03 00    	mov    DWORD PTR ds:0x3b352,ebx
   3b2ec:	c7 05 4e b3 03 00 40 	mov    DWORD PTR ds:0x3b34e,0x140
   3b2f3:	01 00 00
   3b2f6:	e8 1f 00 00 00       	call   3b31a <wrf_entry+0x2acde>
   3b2fb:	e8 01 00 00 00       	call   3b301 <wrf_entry+0x2acc5>
   3b300:	c3                   	ret
   3b301:	8b 3d 78 0c 01 00    	mov    edi,DWORD PTR ds:0x10c78
   3b307:	be 94 de 03 00       	mov    esi,0x3de94
   3b30c:	81 c6 20 03 00 00    	add    esi,0x320
   3b312:	b9 80 3e 00 00       	mov    ecx,0x3e80
   3b317:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3b319:	c3                   	ret
   3b31a:	a1 cc b2 03 00       	mov    eax,ds:0x3b2cc
   3b31f:	f7 d0                	not    eax
   3b321:	0f b6 dc             	movzx  ebx,ah
   3b324:	6b db 05             	imul   ebx,ebx,0x5
   3b327:	02 d8                	add    bl,al
   3b329:	6b db 0f             	imul   ebx,ebx,0xf
   3b32c:	81 c3 6a b4 03 00    	add    ebx,0x3b46a
   3b332:	8b d3                	mov    edx,ebx
   3b334:	e8 bd 54 fd ff       	call   107f6 <wrf_entry+0x1ba>
   3b339:	ba 94 de 03 00       	mov    edx,0x3de94
   3b33e:	b9 20 fd 00 00       	mov    ecx,0xfd20
   3b343:	e8 60 55 fd ff       	call   108a8 <wrf_entry+0x26c>
   3b348:	e8 08 55 fd ff       	call   10855 <wrf_entry+0x219>
   3b34d:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

0004dc94 <_binary_image_bin_start+0x3dc94>:
   4dc94:	e8 3e 5c fe ff       	call   338d7 <wrf_entry+0x2329b>
   4dc99:	be fc 37 03 00       	mov    esi,0x337fc
   4dc9e:	81 c6 c0 00 00 00    	add    esi,0xc0
   4dca4:	8b 46 07             	mov    eax,DWORD PTR [esi+0x7]
   4dca7:	a3 cc b2 03 00       	mov    ds:0x3b2cc,eax
   4dcac:	c6 05 12 00 01 00 00 	mov    BYTE PTR ds:0x10012,0x0
   4dcb3:	b8 00 00 00 00       	mov    eax,0x0
   4dcb8:	b9 80 3e 00 00       	mov    ecx,0x3e80
   4dcbd:	bf 00 00 0a 00       	mov    edi,0xa0000
   4dcc2:	2b 3d 91 07 01 00    	sub    edi,DWORD PTR ds:0x10791
   4dcc8:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   4dcca:	b8 00 00 00 00       	mov    eax,0x0
   4dccf:	b9 00 01 00 00       	mov    ecx,0x100
   4dcd4:	be 3c 00 01 00       	mov    esi,0x1003c
   4dcd9:	e8 cf 2c fc ff       	call   109ad <wrf_entry+0x371>
   4dcde:	c7 05 e3 16 03 00 0f 	mov    DWORD PTR ds:0x316e3,0xf
   4dce5:	00 00 00
   4dce8:	b8 fc 18 01 00       	mov    eax,0x118fc
   4dced:	a3 78 0c 01 00       	mov    ds:0x10c78,eax
   4dcf2:	a1 85 07 01 00       	mov    eax,ds:0x10785
   4dcf7:	a3 38 00 01 00       	mov    ds:0x10038,eax
   4dcfc:	e8 cf d5 fe ff       	call   3b2d0 <wrf_entry+0x2ac94>
   4dd01:	e8 1d 5c fe ff       	call   33923 <wrf_entry+0x232e7>

reference.elf:     file format elf32-i386


Disassembly of section .text:

0004dd50 <_binary_image_bin_start+0x3dd50>:
   4dd50:	be 3c 03 01 00       	mov    esi,0x1033c
   4dd55:	89 35 2a 2e 03 00    	mov    DWORD PTR ds:0x32e2a,esi
   4dd5b:	e8 f4 53 fe ff       	call   33154 <wrf_entry+0x22b18>
   4dd60:	b0 00                	mov    al,0x0
   4dd62:	b9 00 01 00 00       	mov    ecx,0x100
   4dd67:	be 3c 03 01 00       	mov    esi,0x1033c
   4dd6c:	89 35 2a 2e 03 00    	mov    DWORD PTR ds:0x32e2a,esi
   4dd72:	e8 bf 53 fe ff       	call   33136 <wrf_entry+0x22afa>
   4dd77:	e8 f3 53 fe ff       	call   3316f <wrf_entry+0x22b33>
   4dd7c:	c7 05 0b 2e 03 00 01 	mov    DWORD PTR ds:0x32e0b,0x1
   4dd83:	00 00 00
   4dd86:	c6 05 1f 2e 03 00 04 	mov    BYTE PTR ds:0x32e1f,0x4
   4dd8d:	c7 05 34 00 01 00 00 	mov    DWORD PTR ds:0x10034,0x0
   4dd94:	00 00 00
   4dd97:	c3                   	ret
   4dd98:	e8 17 fe ff ff       	call   4dbb4 <wrf_entry+0x3d578>
   4dd9d:	e8 e1 5b fe ff       	call   33983 <wrf_entry+0x23347>
   4dda2:	e8 ef d7 fe ff       	call   3b596 <wrf_entry+0x2af5a>
   4dda7:	e8 ac 5b fe ff       	call   33958 <wrf_entry+0x2331c>
   4ddac:	81 3d 77 39 03 00 90 	cmp    DWORD PTR ds:0x33977,0x190
   4ddb3:	01 00 00
   4ddb6:	7c 02                	jl     4ddba <wrf_entry+0x3d77e>
   4ddb8:	eb 01                	jmp    4ddbb <wrf_entry+0x3d77f>
   4ddba:	c3                   	ret
   4ddbb:	e8 3d 5b fe ff       	call   338fd <wrf_entry+0x232c1>
   4ddc0:	c6 05 d0 23 03 00 01 	mov    BYTE PTR ds:0x323d0,0x1
   4ddc7:	c6 05 ce 23 03 00 00 	mov    BYTE PTR ds:0x323ce,0x0
   4ddce:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

00078c62 <_binary_image_bin_start+0x68c62>:
   78c62:	9c                   	pushf
   78c63:	60                   	pusha
   78c64:	06                   	push   es
   78c65:	1e                   	push   ds
   78c66:	07                   	pop    es
   78c67:	fc                   	cld
   78c68:	e8 6a 06 00 00       	call   792d7 <wrf_entry+0x68c9b>
   78c6d:	07                   	pop    es
   78c6e:	61                   	popa
   78c6f:	9d                   	popf
   78c70:	e9 23 51 fd ff       	jmp    4dd98 <wrf_entry+0x3d75c>

reference.elf:     file format elf32-i386


Disassembly of section .text:

00034af4 <_binary_image_bin_start+0x24af4>:
   34af4:	a1 a8 4b 03 00       	mov    eax,ds:0x34ba8
   34af9:	c1 e0 10             	shl    eax,0x10
   34afc:	99                   	cdq
   34afd:	8b 1d a0 4b 03 00    	mov    ebx,DWORD PTR ds:0x34ba0
   34b03:	f7 fb                	idiv   ebx
   34b05:	8b d0                	mov    edx,eax
   34b07:	c1 e0 10             	shl    eax,0x10
   34b0a:	8b d8                	mov    ebx,eax
   34b0c:	d1 eb                	shr    ebx,1
   34b0e:	2b d8                	sub    ebx,eax
   34b10:	bf 10 3e 03 00       	mov    edi,0x33e10
   34b15:	52                   	push   edx
   34b16:	8b 0d bc 4b 03 00    	mov    ecx,DWORD PTR ds:0x34bbc
   34b1c:	83 f9 00             	cmp    ecx,0x0
   34b1f:	74 19                	je     34b3a <wrf_entry+0x244fe>
   34b21:	66 c7 07 81 c6       	mov    WORD PTR [edi],0xc681
   34b26:	33 f6                	xor    esi,esi
   34b28:	c1 ea 10             	shr    edx,0x10
   34b2b:	03 d8                	add    ebx,eax
   34b2d:	73 01                	jae    34b30 <wrf_entry+0x244f4>
   34b2f:	46                   	inc    esi
   34b30:	03 f2                	add    esi,edx
   34b32:	e2 f7                	loop   34b2b <wrf_entry+0x244ef>
   34b34:	89 77 02             	mov    DWORD PTR [edi+0x2],esi
   34b37:	83 c7 06             	add    edi,0x6
   34b3a:	5a                   	pop    edx
   34b3b:	8b 0d a0 4b 03 00    	mov    ecx,DWORD PTR ds:0x34ba0
   34b41:	2b 0d c0 4b 03 00    	sub    ecx,DWORD PTR ds:0x34bc0
   34b47:	2b 0d bc 4b 03 00    	sub    ecx,DWORD PTR ds:0x34bbc
   34b4d:	81 fa ff ff 01 00    	cmp    edx,0x1ffff
   34b53:	7e 29                	jle    34b7e <wrf_entry+0x24542>
   34b55:	03 d8                	add    ebx,eax
   34b57:	73 07                	jae    34b60 <wrf_entry+0x24524>
   34b59:	66 c7 07 03 f3       	mov    WORD PTR [edi],0xf303
   34b5e:	eb 05                	jmp    34b65 <wrf_entry+0x24529>
   34b60:	66 c7 07 03 f2       	mov    WORD PTR [edi],0xf203
   34b65:	83 c7 02             	add    edi,0x2
   34b68:	c7 07 ac 0a c0 74    	mov    DWORD PTR [edi],0x74c00aac
   34b6e:	c7 47 04 02 88 07 47 	mov    DWORD PTR [edi+0x4],0x47078802
   34b75:	83 c7 08             	add    edi,0x8
   34b78:	e2 db                	loop   34b55 <wrf_entry+0x24519>
   34b7a:	c6 07 c3             	mov    BYTE PTR [edi],0xc3
   34b7d:	c3                   	ret
   34b7e:	03 d8                	add    ebx,eax
   34b80:	73 08                	jae    34b8a <wrf_entry+0x2454e>
   34b82:	c6 07 46             	mov    BYTE PTR [edi],0x46
   34b85:	83 c7 01             	add    edi,0x1
   34b88:	eb 00                	jmp    34b8a <wrf_entry+0x2454e>
   34b8a:	c7 07 ac 0a c0 74    	mov    DWORD PTR [edi],0x74c00aac
   34b90:	c7 47 04 02 88 07 47 	mov    DWORD PTR [edi+0x4],0x47078802
   34b97:	83 c7 08             	add    edi,0x8
   34b9a:	e2 e2                	loop   34b7e <wrf_entry+0x24542>
   34b9c:	c6 07 c3             	mov    BYTE PTR [edi],0xc3
   34b9f:	c3                   	ret
