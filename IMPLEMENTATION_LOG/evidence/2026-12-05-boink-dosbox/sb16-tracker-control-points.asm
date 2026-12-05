
build/boink/coverage/reference-elf/reference.elf:     file format elf32-i386


Disassembly of section .text:

00032d24 <_binary_image_bin_start+0x22d24>:
   32d24:	03 00                	add    eax,DWORD PTR [eax]
   32d26:	3b 05 9d 26 06 00    	cmp    eax,DWORD PTR ds:0x6269d
   32d2c:	73 09                	jae    32d37 <wrf_entry+0x226fb>
   32d2e:	e8 e4 65 03 00       	call   69317 <wrf_entry+0x58cdb>
   32d33:	fe c0                	inc    al
   32d35:	eb ef                	jmp    32d26 <wrf_entry+0x226ea>
   32d37:	0f b6 05 9e 27 03 00 	movzx  eax,BYTE PTR ds:0x3279e
   32d3e:	a3 99 26 06 00       	mov    ds:0x62699,eax
   32d43:	a0 9f 27 03 00       	mov    al,ds:0x3279f
   32d48:	a2                   	.byte 0xa2

build/boink/coverage/reference-elf/reference.elf:     file format elf32-i386

Contents of section .text:
 62695 640000 00640000 00                   d...d...

build/boink/coverage/reference-elf/reference.elf:     file format elf32-i386


Disassembly of section .text:

00069b07 <_binary_image_bin_start+0x59b07>:
   69b07:	0f b6 56 14          	movzx  edx,BYTE PTR [esi+0x14]
   69b0b:	0f b6 5e 1a          	movzx  ebx,BYTE PTR [esi+0x1a]
   69b0f:	0f af d3             	imul   edx,ebx
   69b12:	c1 ea 06             	shr    edx,0x6
   69b15:	50                   	push   eax
   69b16:	55                   	push   ebp
   69b17:	8b c2                	mov    eax,edx
   69b19:	f7 25 99 26 06 00    	mul    DWORD PTR ds:0x62699
   69b1f:	8b 2d 95 26 06 00    	mov    ebp,DWORD PTR ds:0x62695
   69b25:	f7 f5                	div    ebp
   69b27:	8b d0                	mov    edx,eax
   69b29:	5d                   	pop    ebp
   69b2a:	58                   	pop    eax
   69b2b:	0f b7 14 55 4c 87 06 	movzx  edx,WORD PTR [edx*2+0x6874c]
   69b32:	00
   69b33:	81 c2 70 20 00 00    	add    edx,0x2070
   69b39:	e8 18 ef 00 00       	call   78a56 <wrf_entry+0x6841a>

build/boink/coverage/reference-elf/reference.elf:     file format elf32-i386


Disassembly of section .text:

00069c78 <_binary_image_bin_start+0x59c78>:
   69c78:	8b 43 08             	mov    eax,DWORD PTR [ebx+0x8]
   69c7b:	2b 43 04             	sub    eax,DWORD PTR [ebx+0x4]
   69c7e:	0f 88 e8 97 00 00    	js     7346c <wrf_entry+0x62e30>
   69c84:	33 d2                	xor    edx,edx
   69c86:	0f a4 c2 10          	shld   edx,eax,0x10
   69c8a:	c1 e0 10             	shl    eax,0x10
   69c8d:	f7 73 10             	div    DWORD PTR [ebx+0x10]
   69c90:	8b f0                	mov    esi,eax
   69c92:	a1 3c 1d 06 00       	mov    eax,ds:0x61d3c
   69c97:	3b f0                	cmp    esi,eax
   69c99:	0f 82 82 32 00 00    	jb     6cf21 <wrf_entry+0x5c8e5>
   69c9f:	a1 3c 1d 06 00       	mov    eax,ds:0x61d3c
   69ca4:	6b c0 0e             	imul   eax,eax,0xe
   69ca7:	f7 d8                	neg    eax
   69ca9:	05 c0 ce 06 00       	add    eax,0x6cec0
   69cae:	a3 d9 9b 06 00       	mov    ds:0x69bd9,eax
   69cb3:	0f b6 73 02          	movzx  esi,BYTE PTR [ebx+0x2]
   69cb7:	8b 34 b5 4c 29 06 00 	mov    esi,DWORD PTR [esi*4+0x6294c]
   69cbe:	03 73 04             	add    esi,DWORD PTR [ebx+0x4]
   69cc1:	33 c0                	xor    eax,eax
   69cc3:	8a 43 14             	mov    al,BYTE PTR [ebx+0x14]
   69cc6:	f6 63 1a             	mul    BYTE PTR [ebx+0x1a]
   69cc9:	66 c1 e8 06          	shr    ax,0x6
   69ccd:	f7 25 99 26 06 00    	mul    DWORD PTR ds:0x62699
   69cd3:	8b 2d 95 26 06 00    	mov    ebp,DWORD PTR ds:0x62695
   69cd9:	f7 f5                	div    ebp
   69cdb:	66 c1 e0 08          	shl    ax,0x8
   69cdf:	05 00 32 06 00       	add    eax,0x63200

build/boink/coverage/reference-elf/reference.elf:     file format elf32-i386


Disassembly of section .text:

0007018b <_binary_image_bin_start+0x6018b>:
   7018b:	c6 05 01 9c 06 00 01 	mov    BYTE PTR ds:0x69c01,0x1
   70192:	0f b6 43 02          	movzx  eax,BYTE PTR [ebx+0x2]
   70196:	8b 34 85 4c 2b 06 00 	mov    esi,DWORD PTR [eax*4+0x62b4c]
   7019d:	3b 34 85 4c 2c 06 00 	cmp    esi,DWORD PTR [eax*4+0x62c4c]
   701a4:	0f 84 c2 32 00 00    	je     7346c <wrf_entry+0x62e30>
   701aa:	8b 73 04             	mov    esi,DWORD PTR [ebx+0x4]
   701ad:	2b 73 08             	sub    esi,DWORD PTR [ebx+0x8]
   701b0:	03 34 85 4c 2b 06 00 	add    esi,DWORD PTR [eax*4+0x62b4c]
   701b7:	83 fe 00             	cmp    esi,0x0
   701ba:	7c 0b                	jl     701c7 <wrf_entry+0x5fb8b>
   701bc:	3b 34 85 4c 2a 06 00 	cmp    esi,DWORD PTR [eax*4+0x62a4c]
   701c3:	7f 02                	jg     701c7 <wrf_entry+0x5fb8b>
   701c5:	eb 07                	jmp    701ce <wrf_entry+0x5fb92>
   701c7:	8b 34 85 4c 2b 06 00 	mov    esi,DWORD PTR [eax*4+0x62b4c]
   701ce:	89 73 04             	mov    DWORD PTR [ebx+0x4],esi
   701d1:	83 fe 00             	cmp    esi,0x0
   701d4:	7c 0a                	jl     701e0 <wrf_entry+0x5fba4>
   701d6:	81 fe 00 60 00 00    	cmp    esi,0x6000
   701dc:	7f 02                	jg     701e0 <wrf_entry+0x5fba4>
   701de:	eb 11                	jmp    701f1 <wrf_entry+0x5fbb5>
   701e0:	83 3d 2c 1d 06 00 00 	cmp    DWORD PTR ds:0x61d2c,0x0
   701e7:	75 08                	jne    701f1 <wrf_entry+0x5fbb5>
   701e9:	0f ba 2d 2c 1d 06 00 	bts    DWORD PTR ds:0x61d2c,0x2
   701f0:	02
   701f1:	8b 34 85 4c 2c 06 00 	mov    esi,DWORD PTR [eax*4+0x62c4c]
   701f8:	89 73 08             	mov    DWORD PTR [ebx+0x8],esi
   701fb:	a1 3c 1d 06 00       	mov    eax,ds:0x61d3c
   70200:	d1 e0                	shl    eax,1
   70202:	05 40 1d 06 00       	add    eax,0x61d40
   70207:	2b c7                	sub    eax,edi
   70209:	d1 e8                	shr    eax,1
   7020b:	6b c0 0e             	imul   eax,eax,0xe
   7020e:	f7 d8                	neg    eax
   70210:	05 20 34 07 00       	add    eax,0x73420
   70215:	a3 d9 9b 06 00       	mov    ds:0x69bd9,eax
   7021a:	0f b6 43 02          	movzx  eax,BYTE PTR [ebx+0x2]
   7021e:	8b 34 85 4c 29 06 00 	mov    esi,DWORD PTR [eax*4+0x6294c]
   70225:	03 73 04             	add    esi,DWORD PTR [ebx+0x4]
   70228:	33 c0                	xor    eax,eax
   7022a:	8a 43 14             	mov    al,BYTE PTR [ebx+0x14]
   7022d:	f6 63 1a             	mul    BYTE PTR [ebx+0x1a]
   70230:	66 c1 e8 06          	shr    ax,0x6
   70234:	52                   	push   edx
   70235:	55                   	push   ebp
   70236:	f7 25 99 26 06 00    	mul    DWORD PTR ds:0x62699
   7023c:	8b 2d 95 26 06 00    	mov    ebp,DWORD PTR ds:0x62695
   70242:	f7 f5                	div    ebp
   70244:	5d                   	pop    ebp
   70245:	5a                   	pop    edx
   70246:	66 c1 e0 08          	shl    ax,0x8
   7024a:	05 00 32 06 00       	add    eax,0x63200
   7024f:	66 53                	push   bx
   70251:	32 ff                	xor    bh,bh
   70253:	ff 25 d9 9b 06 00    	jmp    DWORD PTR ds:0x69bd9

build/boink/coverage/reference-elf/reference.elf:     file format elf32-i386


Disassembly of section .text:

00075c84 <_binary_image_bin_start+0x65c84>:
   75c84:	be 40 1d 06 00       	mov    esi,0x61d40
   75c89:	8b 3d 38 1d 06 00    	mov    edi,DWORD PTR ds:0x61d38
   75c8f:	8b 0d 9d 26 06 00    	mov    ecx,DWORD PTR ds:0x6269d
   75c95:	03 0d a1 26 06 00    	add    ecx,DWORD PTR ds:0x626a1
   75c9b:	83 f9 00             	cmp    ecx,0x0
   75c9e:	0f 84 52 27 00 00    	je     783f6 <wrf_entry+0x67dba>
   75ca4:	83 f9 02             	cmp    ecx,0x2
   75ca7:	75 07                	jne    75cb0 <wrf_entry+0x65674>
   75ca9:	b9 07 00 00 00       	mov    ecx,0x7
   75cae:	eb 18                	jmp    75cc8 <wrf_entry+0x6568c>
   75cb0:	83 f9 04             	cmp    ecx,0x4
   75cb3:	75 07                	jne    75cbc <wrf_entry+0x65680>
   75cb5:	b9 06 00 00 00       	mov    ecx,0x6
   75cba:	eb 0c                	jmp    75cc8 <wrf_entry+0x6568c>
   75cbc:	83 f9 08             	cmp    ecx,0x8
   75cbf:	75 07                	jne    75cc8 <wrf_entry+0x6568c>
   75cc1:	b9 05 00 00 00       	mov    ecx,0x5
   75cc6:	eb 00                	jmp    75cc8 <wrf_entry+0x6568c>
   75cc8:	8b 2d 3c 1d 06 00    	mov    ebp,DWORD PTR ds:0x61d3c
   75cce:	6b ed 0b             	imul   ebp,ebp,0xb
   75cd1:	f7 dd                	neg    ebp
   75cd3:	81 c5 f6 83 07 00    	add    ebp,0x783f6
   75cd9:	ff e5                	jmp    ebp
   75cdb:	90                   	nop
   75cdc:	66 ad                	lods   ax,WORD PTR ds:[esi]
   75cde:	d3 e0                	shl    eax,cl
   75ce0:	2d 00 80 00 00       	sub    eax,0x8000
   75ce5:	66 ab                	stos   WORD PTR es:[edi],ax
   75ce7:	66 ad                	lods   ax,WORD PTR ds:[esi]
   75ce9:	d3 e0                	shl    eax,cl
   75ceb:	2d 00 80 00 00       	sub    eax,0x8000
   75cf0:	66 ab                	stos   WORD PTR es:[edi],ax
   75cf2:	66 ad                	lods   ax,WORD PTR ds:[esi]
   75cf4:	d3 e0                	shl    eax,cl
   75cf6:	2d 00 80 00 00       	sub    eax,0x8000
   75cfb:	66 ab                	stos   WORD PTR es:[edi],ax
   75cfd:	66 ad                	lods   ax,WORD PTR ds:[esi]
   75cff:	d3 e0                	shl    eax,cl
   75d01:	2d 00 80 00 00       	sub    eax,0x8000
   75d06:	66 ab                	stos   WORD PTR es:[edi],ax
   75d08:	66 ad                	lods   ax,WORD PTR ds:[esi]
   75d0a:	d3 e0                	shl    eax,cl
   75d0c:	2d                   	.byte 0x2d
   75d0d:	00                   	.byte 0
   75d0e:	80                   	.byte 0x80
