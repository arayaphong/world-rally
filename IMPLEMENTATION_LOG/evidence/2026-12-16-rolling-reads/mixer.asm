; ROLLING.EXE SHA256 dc9641c0929ada856063ff0be34acb9777292b53fca4f941a3c07198a13748c1 data 0xde00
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
   89ce4:	8b 6b 10             	mov    ebp,DWORD PTR [ebx+0x10]
   89ce7:	8b d5                	mov    edx,ebp
   89ce9:	c1 e2 10             	shl    edx,0x10
   89cec:	c1 ed 10             	shr    ebp,0x10
   89cef:	66 53                	push   bx
   89cf1:	32 ff                	xor    bh,bh
   89cf3:	ff 25 d9 9b 09 00    	jmp    DWORD PTR ds:0x99bd9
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
   922ca:	8a 06                	mov    al,BYTE PTR [esi]
   922cc:	03 ca                	add    ecx,edx
   922ce:	13 f5                	adc    esi,ebp
   922d0:	8a 18                	mov    bl,BYTE PTR [eax]
   922d2:	66 01 1f             	add    WORD PTR [edi],bx
   922d5:	83 c7 02             	add    edi,0x2
   922d8:	8a 06                	mov    al,BYTE PTR [esi]
   922da:	03 ca                	add    ecx,edx
   922dc:	13 f5                	adc    esi,ebp
   922de:	8a 18                	mov    bl,BYTE PTR [eax]
   922e0:	66 01 1f             	add    WORD PTR [edi],bx
   922e3:	83 c7 02             	add    edi,0x2
   93412:	8a 06                	mov    al,BYTE PTR [esi]
   93414:	03 ca                	add    ecx,edx
   93416:	13 f5                	adc    esi,ebp
   93418:	8a 18                	mov    bl,BYTE PTR [eax]
   9341a:	66 01 1f             	add    WORD PTR [edi],bx
   9341d:	83 c7 02             	add    edi,0x2
   93420:	66 5b                	pop    bx
   93422:	0f b6 4b 02          	movzx  ecx,BYTE PTR [ebx+0x2]
   93426:	2b 34 8d 4c 29 09 00 	sub    esi,DWORD PTR [ecx*4+0x9294c]
   9342d:	83 fe 00             	cmp    esi,0x0
   93430:	7c 0b                	jl     0x9343d
   93432:	3b 34 8d 4c 2a 09 00 	cmp    esi,DWORD PTR [ecx*4+0x92a4c]
   93439:	7f 02                	jg     0x9343d
   9343b:	eb 07                	jmp    0x93444
   9343d:	8b 34 8d 4c 2b 09 00 	mov    esi,DWORD PTR [ecx*4+0x92b4c]
   93444:	89 73 04             	mov    DWORD PTR [ebx+0x4],esi
   93447:	83 fe 00             	cmp    esi,0x0
   9344a:	7c 0a                	jl     0x93456
   9344c:	81 fe 00 60 00 00    	cmp    esi,0x6000
   93452:	7f 02                	jg     0x93456
   93454:	eb 11                	jmp    0x93467
   93456:	83 3d 2c 1d 09 00 00 	cmp    DWORD PTR ds:0x91d2c,0x0
   9345d:	75 08                	jne    0x93467
   9345f:	0f ba 2d 2c 1d 09 00 	bts    DWORD PTR ds:0x91d2c,0x3
   93466:	03
   93467:	e9 d8 15 00 00       	jmp    0x94a44
   9346c:	ff 0d 03 9c 09 00    	dec    DWORD PTR ds:0x99c03
   93472:	c6 43 0c 01          	mov    BYTE PTR [ebx+0xc],0x1
   93476:	c6 03 00             	mov    BYTE PTR [ebx],0x0
   94a44:	c6 05 a5 26 09 00 01 	mov    BYTE PTR ds:0x926a5,0x1
   94a4b:	83 c3 4a             	add    ebx,0x4a
   94a4e:	5f                   	pop    edi
   94a4f:	59                   	pop    ecx
   94a50:	e2 02                	loop   0x94a54
   94a52:	eb 05                	jmp    0x94a59
   94a54:	e9 fd 51 ff ff       	jmp    0x89c56
