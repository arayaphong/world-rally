; ROAD.EXE SHA256 3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a data 0xde00
   88df6:	60                   	pusha
   88df7:	66 8b 15 85 26 09 00 	mov    dx,WORD PTR ds:0x92685
   88dfe:	66 83 c2 0e          	add    dx,0xe
   88e02:	80 3d 83 26 09 00 22 	cmp    BYTE PTR ds:0x92683,0x22
   88e09:	75 02                	jne    0x88e0d
   88e0b:	66 42                	inc    dx
   88e0d:	ec                   	in     al,dx
   88e0e:	b0 20                	mov    al,0x20
   88e10:	80 3d 89 26 09 00 08 	cmp    BYTE PTR ds:0x92689,0x8
   88e17:	72 02                	jb     0x88e1b
   88e19:	e6 a0                	out    0xa0,al
   88e1b:	e6 20                	out    0x20,al
   88e1d:	fb                   	sti
   88e1e:	e8 02 00 00 00       	call   0x88e25
   88e23:	61                   	popa
   88e24:	cf                   	iret
   88e25:	60                   	pusha
   88e26:	9c                   	pushf
   88e27:	fc                   	cld
   88e28:	80 3d 81 26 09 00 00 	cmp    BYTE PTR ds:0x92681,0x0
   88e2f:	0f 84 88 00 00 00    	je     0x88ebd
   89c08:	60                   	pusha
   89c09:	bf 40 1d 09 00       	mov    edi,0x91d40
   89c0e:	b8 00 00 00 00       	mov    eax,0x0
   89c13:	8b 0d 3c 1d 09 00    	mov    ecx,DWORD PTR ds:0x91d3c
   89c19:	d1 e9                	shr    ecx,1
   89c1b:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   89c1d:	8b 0d 3c 1d 09 00    	mov    ecx,DWORD PTR ds:0x91d3c
   89c23:	d1 e1                	shl    ecx,1
   89c25:	83 e1 03             	and    ecx,0x3
   89c28:	f3 aa                	rep stos BYTE PTR es:[edi],al
   89c2a:	bf 40 1d 09 00       	mov    edi,0x91d40
   89c2f:	bb 14 2e 09 00       	mov    ebx,0x92e14
   89c34:	8b 0d 9d 26 09 00    	mov    ecx,DWORD PTR ds:0x9269d
   89c3a:	03 0d a1 26 09 00    	add    ecx,DWORD PTR ds:0x926a1
   89c40:	83 f9 00             	cmp    ecx,0x0
   89c43:	0f 84 10 ae 00 00    	je     0x94a59
   89c49:	c6 05 a5 26 09 00 00 	mov    BYTE PTR ds:0x926a5,0x0
   89c50:	89 0d 03 9c 09 00    	mov    DWORD PTR ds:0x99c03,ecx
   89c56:	51                   	push   ecx
   89c57:	57                   	push   edi
   89c58:	33 c9                	xor    ecx,ecx
   89c5a:	c6 05 01 9c 09 00 00 	mov    BYTE PTR ds:0x99c01,0x0
   89c61:	c6 43 0c 00          	mov    BYTE PTR [ebx+0xc],0x0
   89c65:	80 3b 00             	cmp    BYTE PTR [ebx],0x0
   89c68:	0f 84 fe 97 00 00    	je     0x9346c
   89c6e:	83 7b 10 00          	cmp    DWORD PTR [ebx+0x10],0x0
   89c72:	0f 84 96 32 00 00    	je     0x8cf0e
   89c78:	8b 43 08             	mov    eax,DWORD PTR [ebx+0x8]
   89c7b:	2b 43 04             	sub    eax,DWORD PTR [ebx+0x4]
   89c7e:	0f 88 e8 97 00 00    	js     0x9346c
   89c84:	33 d2                	xor    edx,edx
   89c86:	0f a4 c2 10          	shld   edx,eax,0x10
   89c8a:	c1 e0 10             	shl    eax,0x10
   89c8d:	f7 73 10             	div    DWORD PTR [ebx+0x10]
   89c90:	8b f0                	mov    esi,eax
   89c92:	a1 3c 1d 09 00       	mov    eax,ds:0x91d3c
   89c97:	3b f0                	cmp    esi,eax
   89c99:	0f 82 82 32 00 00    	jb     0x8cf21
   89c9f:	a1 3c 1d 09 00       	mov    eax,ds:0x91d3c
   89ca4:	6b c0 0e             	imul   eax,eax,0xe
   89ca7:	f7 d8                	neg    eax
   89ca9:	05 c0 ce 09 00       	add    eax,0x9cec0
   89cae:	a3 d9 9b 09 00       	mov    ds:0x99bd9,eax
   89cb3:	0f b6 73 02          	movzx  esi,BYTE PTR [ebx+0x2]
   89cb7:	8b 34 b5 4c 29 09 00 	mov    esi,DWORD PTR [esi*4+0x9294c]
   89cbe:	03 73 04             	add    esi,DWORD PTR [ebx+0x4]
   89cc1:	33 c0                	xor    eax,eax
   89cc3:	8a 43 14             	mov    al,BYTE PTR [ebx+0x14]
   89cc6:	f6 63 1a             	mul    BYTE PTR [ebx+0x1a]
   89cc9:	66 c1 e8 06          	shr    ax,0x6
   89ccd:	f7 25 99 26 09 00    	mul    DWORD PTR ds:0x92699
   89cd3:	8b 2d 95 26 09 00    	mov    ebp,DWORD PTR ds:0x92695
   89cd9:	f7 f5                	div    ebp
   89cdb:	66 c1 e0 08          	shl    ax,0x8
   89cdf:	05 00 32 09 00       	add    eax,0x93200
   89ce4:	8b 6b 10             	mov    ebp,DWORD PTR [ebx+0x10]
   89ce7:	8b d5                	mov    edx,ebp
   89ce9:	c1 e2 10             	shl    edx,0x10
   89cec:	c1 ed 10             	shr    ebp,0x10
   89cef:	66 53                	push   bx
   89cf1:	32 ff                	xor    bh,bh
   89cf3:	ff 25 d9 9b 09 00    	jmp    DWORD PTR ds:0x99bd9
   8bd6a:	8a 06                	mov    al,BYTE PTR [esi]
   8bd6c:	03 ca                	add    ecx,edx
   8bd6e:	13 f5                	adc    esi,ebp
   8bd70:	8a 18                	mov    bl,BYTE PTR [eax]
   8bd72:	66 01 1f             	add    WORD PTR [edi],bx
   8bd75:	83 c7 02             	add    edi,0x2
   8bd78:	8a 06                	mov    al,BYTE PTR [esi]
   8bd7a:	03 ca                	add    ecx,edx
   8bd7c:	13 f5                	adc    esi,ebp
   8bd7e:	8a 18                	mov    bl,BYTE PTR [eax]
   8bd80:	66 01 1f             	add    WORD PTR [edi],bx
   8bd83:	83 c7 02             	add    edi,0x2
   8ceb2:	8a 06                	mov    al,BYTE PTR [esi]
   8ceb4:	03 ca                	add    ecx,edx
   8ceb6:	13 f5                	adc    esi,ebp
   8ceb8:	8a 18                	mov    bl,BYTE PTR [eax]
   8ceba:	66 01 1f             	add    WORD PTR [edi],bx
   8cebd:	83 c7 02             	add    edi,0x2
   8cec0:	66 5b                	pop    bx
   8cec2:	0f b6 4b 02          	movzx  ecx,BYTE PTR [ebx+0x2]
   8cec6:	2b 34 8d 4c 29 09 00 	sub    esi,DWORD PTR [ecx*4+0x9294c]
   8cecd:	83 fe 00             	cmp    esi,0x0
   8ced0:	7c 0b                	jl     0x8cedd
   8ced2:	3b 34 8d 4c 2a 09 00 	cmp    esi,DWORD PTR [ecx*4+0x92a4c]
   8ced9:	7f 02                	jg     0x8cedd
   8cedb:	eb 07                	jmp    0x8cee4
   8cedd:	8b 34 8d 4c 2b 09 00 	mov    esi,DWORD PTR [ecx*4+0x92b4c]
   8cee4:	89 73 04             	mov    DWORD PTR [ebx+0x4],esi
   8cee7:	83 fe 00             	cmp    esi,0x0
   8ceea:	7c 0a                	jl     0x8cef6
   8ceec:	81 fe 00 60 00 00    	cmp    esi,0x6000
   8cef2:	7f 02                	jg     0x8cef6
   8cef4:	eb 11                	jmp    0x8cf07
   8cef6:	83 3d 2c 1d 09 00 00 	cmp    DWORD PTR ds:0x91d2c,0x0
   8cefd:	75 08                	jne    0x8cf07
   8ceff:	0f ba 2d 2c 1d 09 00 	bts    DWORD PTR ds:0x91d2c,0x0
   8cf06:	00
   8cf07:	c6 05 a5 26 09 00 01 	mov    BYTE PTR ds:0x926a5,0x1
   8cf0e:	83 c3 4a             	add    ebx,0x4a
   8cf11:	5f                   	pop    edi
   8cf12:	59                   	pop    ecx
   8cf13:	e2 02                	loop   0x8cf17
   8cf15:	eb 05                	jmp    0x8cf1c
   8cf17:	e9 3a cd ff ff       	jmp    0x89c56
   8cf1c:	e9 38 7b 00 00       	jmp    0x94a59
   8cf21:	83 fe 00             	cmp    esi,0x0
   8cf24:	0f 84 61 32 00 00    	je     0x9018b
   8cf2a:	b8 44 01 0a 00       	mov    eax,0xa0144
   8cf2f:	6b f6 0e             	imul   esi,esi,0xe
   8cf32:	2b c6                	sub    eax,esi
   8cf34:	a3 d9 9b 09 00       	mov    ds:0x99bd9,eax
   8cf39:	0f b6 73 02          	movzx  esi,BYTE PTR [ebx+0x2]
   8cf3d:	8b 34 b5 4c 29 09 00 	mov    esi,DWORD PTR [esi*4+0x9294c]
   8cf44:	03 73 04             	add    esi,DWORD PTR [ebx+0x4]
   8cf47:	33 c0                	xor    eax,eax
   8cf49:	8a 43 14             	mov    al,BYTE PTR [ebx+0x14]
   8cf4c:	f6 63 1a             	mul    BYTE PTR [ebx+0x1a]
   8cf4f:	66 c1 e8 06          	shr    ax,0x6
   8cf53:	f7 25 99 26 09 00    	mul    DWORD PTR ds:0x92699
   8cf59:	8b 2d 95 26 09 00    	mov    ebp,DWORD PTR ds:0x92695
   8cf5f:	f7 f5                	div    ebp
   8cf61:	66 c1 e0 08          	shl    ax,0x8
   8cf65:	05 00 32 09 00       	add    eax,0x93200
   8cf6a:	8b 6b 10             	mov    ebp,DWORD PTR [ebx+0x10]
   8cf6d:	8b d5                	mov    edx,ebp
   8cf6f:	c1 e2 10             	shl    edx,0x10
   8cf72:	c1 ed 10             	shr    ebp,0x10
   8cf75:	66 53                	push   bx
   8cf77:	32 ff                	xor    bh,bh
   8cf79:	ff 25 d9 9b 09 00    	jmp    DWORD PTR ds:0x99bd9
   900aa:	8a 06                	mov    al,BYTE PTR [esi]
   900ac:	03 ca                	add    ecx,edx
   900ae:	13 f5                	adc    esi,ebp
   900b0:	8a 18                	mov    bl,BYTE PTR [eax]
   900b2:	66 01 1f             	add    WORD PTR [edi],bx
   900b5:	83 c7 02             	add    edi,0x2
   900b8:	8a 06                	mov    al,BYTE PTR [esi]
   900ba:	03 ca                	add    ecx,edx
   900bc:	13 f5                	adc    esi,ebp
   900be:	8a 18                	mov    bl,BYTE PTR [eax]
   900c0:	66 01 1f             	add    WORD PTR [edi],bx
   900c3:	83 c7 02             	add    edi,0x2
   900c6:	8a 06                	mov    al,BYTE PTR [esi]
   900c8:	03 ca                	add    ecx,edx
   900ca:	13 f5                	adc    esi,ebp
   900cc:	8a 18                	mov    bl,BYTE PTR [eax]
   900ce:	66 01 1f             	add    WORD PTR [edi],bx
   900d1:	83 c7 02             	add    edi,0x2
   900d4:	8a 06                	mov    al,BYTE PTR [esi]
   900d6:	03 ca                	add    ecx,edx
   900d8:	13 f5                	adc    esi,ebp
   900da:	8a 18                	mov    bl,BYTE PTR [eax]
   900dc:	66 01 1f             	add    WORD PTR [edi],bx
   900df:	83 c7 02             	add    edi,0x2
   900e2:	8a 06                	mov    al,BYTE PTR [esi]
   900e4:	03 ca                	add    ecx,edx
   900e6:	13 f5                	adc    esi,ebp
   900e8:	8a 18                	mov    bl,BYTE PTR [eax]
   900ea:	66 01 1f             	add    WORD PTR [edi],bx
   900ed:	83 c7 02             	add    edi,0x2
   900f0:	8a 06                	mov    al,BYTE PTR [esi]
   900f2:	03 ca                	add    ecx,edx
   900f4:	13 f5                	adc    esi,ebp
   900f6:	8a 18                	mov    bl,BYTE PTR [eax]
   900f8:	66 01 1f             	add    WORD PTR [edi],bx
   900fb:	83 c7 02             	add    edi,0x2
   900fe:	8a 06                	mov    al,BYTE PTR [esi]
   90100:	03 ca                	add    ecx,edx
   90102:	13 f5                	adc    esi,ebp
   90104:	8a 18                	mov    bl,BYTE PTR [eax]
   90106:	66 01 1f             	add    WORD PTR [edi],bx
   90109:	83 c7 02             	add    edi,0x2
   9010c:	8a 06                	mov    al,BYTE PTR [esi]
   9010e:	03 ca                	add    ecx,edx
   90110:	13 f5                	adc    esi,ebp
   90112:	8a 18                	mov    bl,BYTE PTR [eax]
   90114:	66 01 1f             	add    WORD PTR [edi],bx
   90117:	83 c7 02             	add    edi,0x2
   9011a:	8a 06                	mov    al,BYTE PTR [esi]
   9011c:	03 ca                	add    ecx,edx
   9011e:	13 f5                	adc    esi,ebp
   90120:	8a 18                	mov    bl,BYTE PTR [eax]
   90122:	66 01 1f             	add    WORD PTR [edi],bx
   90125:	83 c7 02             	add    edi,0x2
   90128:	8a 06                	mov    al,BYTE PTR [esi]
   9012a:	03 ca                	add    ecx,edx
   9012c:	13 f5                	adc    esi,ebp
   9012e:	8a 18                	mov    bl,BYTE PTR [eax]
   90130:	66 01 1f             	add    WORD PTR [edi],bx
   90133:	83 c7 02             	add    edi,0x2
   90136:	8a 06                	mov    al,BYTE PTR [esi]
   90138:	03 ca                	add    ecx,edx
   9013a:	13 f5                	adc    esi,ebp
   9013c:	8a 18                	mov    bl,BYTE PTR [eax]
   9013e:	66 01 1f             	add    WORD PTR [edi],bx
   90141:	83 c7 02             	add    edi,0x2
   90144:	66 5b                	pop    bx
   90146:	0f b6 43 02          	movzx  eax,BYTE PTR [ebx+0x2]
   9014a:	2b 34 85 4c 29 09 00 	sub    esi,DWORD PTR [eax*4+0x9294c]
   90151:	83 fe 00             	cmp    esi,0x0
   90154:	7c 0b                	jl     0x90161
   90156:	3b 34 85 4c 2a 09 00 	cmp    esi,DWORD PTR [eax*4+0x92a4c]
   9015d:	7f 02                	jg     0x90161
   9015f:	eb 07                	jmp    0x90168
   90161:	8b 34 85 4c 2b 09 00 	mov    esi,DWORD PTR [eax*4+0x92b4c]
   90168:	89 73 04             	mov    DWORD PTR [ebx+0x4],esi
   9016b:	83 fe 00             	cmp    esi,0x0
   9016e:	7c 0a                	jl     0x9017a
   90170:	81 fe 00 60 00 00    	cmp    esi,0x6000
   90176:	7f 02                	jg     0x9017a
   90178:	eb 11                	jmp    0x9018b
   9017a:	83 3d 2c 1d 09 00 00 	cmp    DWORD PTR ds:0x91d2c,0x0
   90181:	75 08                	jne    0x9018b
   90183:	0f ba 2d 2c 1d 09 00 	bts    DWORD PTR ds:0x91d2c,0x1
   9018a:	01
   9018b:	c6 05 01 9c 09 00 01 	mov    BYTE PTR ds:0x99c01,0x1
   90192:	0f b6 43 02          	movzx  eax,BYTE PTR [ebx+0x2]
   90196:	8b 34 85 4c 2b 09 00 	mov    esi,DWORD PTR [eax*4+0x92b4c]
   9019d:	3b 34 85 4c 2c 09 00 	cmp    esi,DWORD PTR [eax*4+0x92c4c]
   901a4:	0f 84 c2 32 00 00    	je     0x9346c
   901aa:	8b 73 04             	mov    esi,DWORD PTR [ebx+0x4]
   901ad:	2b 73 08             	sub    esi,DWORD PTR [ebx+0x8]
   901b0:	03 34 85 4c 2b 09 00 	add    esi,DWORD PTR [eax*4+0x92b4c]
   901b7:	83 fe 00             	cmp    esi,0x0
   901ba:	7c 0b                	jl     0x901c7
   901bc:	3b 34 85 4c 2a 09 00 	cmp    esi,DWORD PTR [eax*4+0x92a4c]
   901c3:	7f 02                	jg     0x901c7
   901c5:	eb 07                	jmp    0x901ce
   901c7:	8b 34 85 4c 2b 09 00 	mov    esi,DWORD PTR [eax*4+0x92b4c]
   901ce:	89 73 04             	mov    DWORD PTR [ebx+0x4],esi
   901d1:	83 fe 00             	cmp    esi,0x0
   901d4:	7c 0a                	jl     0x901e0
   901d6:	81 fe 00 60 00 00    	cmp    esi,0x6000
   901dc:	7f 02                	jg     0x901e0
   901de:	eb 11                	jmp    0x901f1
   901e0:	83 3d 2c 1d 09 00 00 	cmp    DWORD PTR ds:0x91d2c,0x0
   901e7:	75 08                	jne    0x901f1
   901e9:	0f ba 2d 2c 1d 09 00 	bts    DWORD PTR ds:0x91d2c,0x2
   901f0:	02
   901f1:	8b 34 85 4c 2c 09 00 	mov    esi,DWORD PTR [eax*4+0x92c4c]
   901f8:	89 73 08             	mov    DWORD PTR [ebx+0x8],esi
   901fb:	a1 3c 1d 09 00       	mov    eax,ds:0x91d3c
   90200:	d1 e0                	shl    eax,1
   90202:	05 40 1d 09 00       	add    eax,0x91d40
   90207:	2b c7                	sub    eax,edi
   90209:	d1 e8                	shr    eax,1
   9020b:	6b c0 0e             	imul   eax,eax,0xe
   9020e:	f7 d8                	neg    eax
   90210:	05 20 34 0a 00       	add    eax,0xa3420
   90215:	a3 d9 9b 09 00       	mov    ds:0x99bd9,eax
   9021a:	0f b6 43 02          	movzx  eax,BYTE PTR [ebx+0x2]
   9021e:	8b 34 85 4c 29 09 00 	mov    esi,DWORD PTR [eax*4+0x9294c]
   90225:	03 73 04             	add    esi,DWORD PTR [ebx+0x4]
   90228:	33 c0                	xor    eax,eax
   9022a:	8a 43 14             	mov    al,BYTE PTR [ebx+0x14]
   9022d:	f6 63 1a             	mul    BYTE PTR [ebx+0x1a]
   90230:	66 c1 e8 06          	shr    ax,0x6
   90234:	52                   	push   edx
   90235:	55                   	push   ebp
   90236:	f7 25 99 26 09 00    	mul    DWORD PTR ds:0x92699
   9023c:	8b 2d 95 26 09 00    	mov    ebp,DWORD PTR ds:0x92695
   90242:	f7 f5                	div    ebp
   90244:	5d                   	pop    ebp
   90245:	5a                   	pop    edx
   90246:	66 c1 e0 08          	shl    ax,0x8
   9024a:	05 00 32 09 00       	add    eax,0x93200
   9024f:	66 53                	push   bx
   90251:	32 ff                	xor    bh,bh
   90253:	ff 25 d9 9b 09 00    	jmp    DWORD PTR ds:0x99bd9
   9346c:	ff 0d 03 9c 09 00    	dec    DWORD PTR ds:0x99c03
   93472:	c6 43 0c 01          	mov    BYTE PTR [ebx+0xc],0x1
   93476:	c6 03 00             	mov    BYTE PTR [ebx],0x0
   93479:	a1 3c 1d 09 00       	mov    eax,ds:0x91d3c
   9347e:	d1 e0                	shl    eax,1
   93480:	05 40 1d 09 00       	add    eax,0x91d40
   93485:	2b c7                	sub    eax,edi
   93487:	d1 e8                	shr    eax,1
   93489:	6b c0 06             	imul   eax,eax,0x6
   9348c:	f7 d8                	neg    eax
   9348e:	05 44 4a 0a 00       	add    eax,0xa4a44
   93493:	a3 d9 9b 09 00       	mov    ds:0x99bd9,eax
   93498:	80 3d 01 9c 09 00 01 	cmp    BYTE PTR ds:0x99c01,0x1
   9349f:	74 06                	je     0x934a7
   934a1:	66 b8 80 00          	mov    ax,0x80
   934a5:	eb 41                	jmp    0x934e8
   934a7:	33 c0                	xor    eax,eax
   934a9:	8a 43 14             	mov    al,BYTE PTR [ebx+0x14]
   934ac:	f6 63 1a             	mul    BYTE PTR [ebx+0x1a]
   934af:	66 c1 e8 06          	shr    ax,0x6
   934b3:	52                   	push   edx
   934b4:	f7 25 99 26 09 00    	mul    DWORD PTR ds:0x92699
   934ba:	8b 2d 95 26 09 00    	mov    ebp,DWORD PTR ds:0x92695
   934c0:	f7 f5                	div    ebp
   934c2:	5a                   	pop    edx
   934c3:	66 c1 e0 08          	shl    ax,0x8
   934c7:	05 00 32 09 00       	add    eax,0x93200
   934cc:	8b 6b 10             	mov    ebp,DWORD PTR [ebx+0x10]
   934cf:	c1 ed 10             	shr    ebp,0x10
   934d2:	0f b6 73 02          	movzx  esi,BYTE PTR [ebx+0x2]
   934d6:	8b 34 b5 4c 29 09 00 	mov    esi,DWORD PTR [esi*4+0x9294c]
   934dd:	03 73 04             	add    esi,DWORD PTR [ebx+0x4]
   934e0:	2b f5                	sub    esi,ebp
   934e2:	8a 06                	mov    al,BYTE PTR [esi]
   934e4:	66 0f b6 00          	movzx  ax,BYTE PTR [eax]
   934e8:	ff 25 d9 9b 09 00    	jmp    DWORD PTR ds:0x99bd9
   94a38:	66 01 07             	add    WORD PTR [edi],ax
   94a3b:	83 c7 02             	add    edi,0x2
   94a3e:	66 01 07             	add    WORD PTR [edi],ax
   94a41:	83 c7 02             	add    edi,0x2
   94a44:	c6 05 a5 26 09 00 01 	mov    BYTE PTR ds:0x926a5,0x1
   94a4b:	83 c3 4a             	add    ebx,0x4a
   94a4e:	5f                   	pop    edi
   94a4f:	59                   	pop    ecx
   94a50:	e2 02                	loop   0x94a54
   94a52:	eb 05                	jmp    0x94a59
   94a54:	e9 fd 51 ff ff       	jmp    0x89c56
