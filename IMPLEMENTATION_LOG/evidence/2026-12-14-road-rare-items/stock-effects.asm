# ROAD player-only item cue (LE 0x23d6e–0x23db0)
00023d6e <.data+0x23d6e>:
   23d6e:	0f ba e5 01          	bt     ebp,0x1
   23d72:	73 2d                	jae    0x23da1
   23d74:	53                   	push   ebx
   23d75:	66 bb 16 01          	mov    bx,0x116
   23d79:	66 89 9e 26 01 00 00 	mov    WORD PTR [esi+0x126],bx
   23d80:	bb 00 00 00 00       	mov    ebx,0x0
   23d85:	66 89 9e 28 01 00 00 	mov    WORD PTR [esi+0x128],bx
   23d8c:	66 bb 33 00          	mov    bx,0x33
   23d90:	66 89 9e 24 01 00 00 	mov    WORD PTR [esi+0x124],bx
   23d97:	66 c7 86 2a 01 00 00 	mov    WORD PTR [esi+0x12a],0x37
   23d9e:	37 00
   23da0:	5b                   	pop    ebx
   23da1:	c3                   	ret
   23da2:	ff                   	(bad)
   23da3:	ff 53 66             	call   DWORD PTR [ebx+0x66]
   23da6:	bb ac 01 66 89       	mov    ebx,0x896601ac
   23dab:	9e                   	sahf
   23dac:	26 01 00             	add    DWORD PTR es:[eax],eax
	...

# ROAD jump flags produce an ascending arc (LE 0x50fa4–0x510b0)
00050fa4 <.data+0x50fa4>:
   50fa4:	0f ba e5 13          	bt     ebp,0x13
   50fa8:	73 02                	jae    0x50fac
   50faa:	eb 17                	jmp    0x50fc3
   50fac:	0f ba e5 0f          	bt     ebp,0xf
   50fb0:	73 02                	jae    0x50fb4
   50fb2:	eb 0f                	jmp    0x50fc3
   50fb4:	0f ba e5 1b          	bt     ebp,0x1b
   50fb8:	0f 83 f2 00 00 00    	jae    0x510b0
   50fbe:	e8 c1 2b fd ff       	call   0x23b84
   50fc3:	83 7e 2c 00          	cmp    DWORD PTR [esi+0x2c],0x0
   50fc7:	0f 84 e3 00 00 00    	je     0x510b0
   50fcd:	66 c7 86 a4 00 00 00 	mov    WORD PTR [esi+0xa4],0x0
   50fd4:	00 00
   50fd6:	66 c7 86 9c 00 00 00 	mov    WORD PTR [esi+0x9c],0x3
   50fdd:	03 00
   50fdf:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   50fe2:	03 c0                	add    eax,eax
   50fe4:	3b 46 34             	cmp    eax,DWORD PTR [esi+0x34]
   50fe7:	7e 03                	jle    0x50fec
   50fe9:	8b 46 34             	mov    eax,DWORD PTR [esi+0x34]
   50fec:	99                   	cdq
   50fed:	8b 5e 34             	mov    ebx,DWORD PTR [esi+0x34]
   50ff0:	c1 fb 10             	sar    ebx,0x10
   50ff3:	f7 fb                	idiv   ebx
   50ff5:	8b 9e 84 00 00 00    	mov    ebx,DWORD PTR [esi+0x84]
   50ffb:	80 3d c0 ca 05 00 00 	cmp    BYTE PTR ds:0x5cac0,0x0
   51002:	75 11                	jne    0x51015
   51004:	c1 fb 02             	sar    ebx,0x2
   51007:	0f ba e5 00          	bt     ebp,0x0
   5100b:	73 02                	jae    0x5100f
   5100d:	d1 fb                	sar    ebx,1
   5100f:	03 9e 84 00 00 00    	add    ebx,DWORD PTR [esi+0x84]
   51015:	0f ba e5 13          	bt     ebp,0x13
   51019:	72 08                	jb     0x51023
   5101b:	0f ba e5 0f          	bt     ebp,0xf
   5101f:	73 26                	jae    0x51047
   51021:	d1 fb                	sar    ebx,1
   51023:	0f ba e5 0f          	bt     ebp,0xf
   51027:	72 1a                	jb     0x51043
   51029:	d1 7e 2c             	sar    DWORD PTR [esi+0x2c],1
   5102c:	d1 7e 40             	sar    DWORD PTR [esi+0x40],1
   5102f:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   51036:	01
   51037:	73 0a                	jae    0x51043
   51039:	c7 05 d8 84 06 00 ec 	mov    DWORD PTR ds:0x684d8,0x684ec
   51040:	84 06 00
   51043:	d1 fb                	sar    ebx,1
   51045:	eb 2d                	jmp    0x51074
   51047:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x0
   5104e:	00
   5104f:	7e 23                	jle    0x51074
   51051:	50                   	push   eax
   51052:	51                   	push   ecx
   51053:	8b c6                	mov    eax,esi
   51055:	2d 98 f6 04 00       	sub    eax,0x4f698
   5105a:	99                   	cdq
   5105b:	b9 48 01 00 00       	mov    ecx,0x148
   51060:	f7 f9                	idiv   ecx
   51062:	8b d0                	mov    edx,eax
   51064:	59                   	pop    ecx
   51065:	58                   	pop    eax
   51066:	66 3b 15 4c 29 05 00 	cmp    dx,WORD PTR ds:0x5294c
   5106d:	74 05                	je     0x51074
   5106f:	8b 46 34             	mov    eax,DWORD PTR [esi+0x34]
   51072:	d1 f8                	sar    eax,1
   51074:	f7 eb                	imul   ebx
   51076:	66 8b c2             	mov    ax,dx
   51079:	c1 c8 10             	ror    eax,0x10
   5107c:	c7 46 78 00 00 00 00 	mov    DWORD PTR [esi+0x78],0x0
   51083:	c7 46 7c 00 00 00 00 	mov    DWORD PTR [esi+0x7c],0x0
   5108a:	89 86 80 00 00 00    	mov    DWORD PTR [esi+0x80],eax
   51090:	89 86 88 00 00 00    	mov    DWORD PTR [esi+0x88],eax
   51096:	81 cd 00 00 00 04    	or     ebp,0x4000000
   5109c:	81 8e cc 00 00 00 00 	or     DWORD PTR [esi+0xcc],0x4000000
   510a3:	00 00 04
   510a6:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xfeffffff
   510ad:	ff ff fe

# ROAD selector 4 (LE 0x52d97–0x52dec)
00052d97 <.data+0x52d97>:
   52d97:	c7 86 14 01 00 00 04 	mov    DWORD PTR [esi+0x114],0x4
   52d9e:	00 00 00
   52da1:	f7 86 cc 00 00 00 00 	test   DWORD PTR [esi+0xcc],0x6000000
   52da8:	00 00 06
   52dab:	0f 85 72 01 00 00    	jne    0x52f23
   52db1:	66 83 3d 4c 29 05 00 	cmp    WORD PTR ds:0x5294c,0xffff
   52db8:	ff
   52db9:	0f 85 64 01 00 00    	jne    0x52f23
   52dbf:	8b c6                	mov    eax,esi
   52dc1:	2d 98 f6 04 00       	sub    eax,0x4f698
   52dc6:	99                   	cdq
   52dc7:	bb 48 01 00 00       	mov    ebx,0x148
   52dcc:	f7 fb                	idiv   ebx
   52dce:	66 a3 4c 29 05 00    	mov    ds:0x5294c,ax
   52dd4:	66 c7 05 4e 29 05 00 	mov    WORD PTR ds:0x5294e,0x78
   52ddb:	78 00
   52ddd:	c7 86 14 01 00 00 ff 	mov    DWORD PTR [esi+0x114],0xffffffff
   52de4:	ff ff ff
   52de7:	e9 37 01 00 00       	jmp    0x52f23

# ROAD selector 7 (LE 0x52f21–0x52f24)
00052f21 <.data+0x52f21>:
   52f21:	eb 00                	jmp    0x52f23
   52f23:	61                   	popa

# ROAD timer requests a jump except on its owner (LE 0x52f9f–0x52feb)
00052f9f <.data+0x52f9f>:
   52f9f:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x0
   52fa6:	00
   52fa7:	7e 22                	jle    0x52fcb
   52fa9:	8b c6                	mov    eax,esi
   52fab:	2d 98 f6 04 00       	sub    eax,0x4f698
   52fb0:	99                   	cdq
   52fb1:	bb 48 01 00 00       	mov    ebx,0x148
   52fb6:	f7 fb                	idiv   ebx
   52fb8:	66 3b 05 4c 29 05 00 	cmp    ax,WORD PTR ds:0x5294c
   52fbf:	74 0a                	je     0x52fcb
   52fc1:	81 8e cc 00 00 00 00 	or     DWORD PTR [esi+0xcc],0x8000000
   52fc8:	00 00 08
   52fcb:	66 83 be 1c 01 00 00 	cmp    WORD PTR [esi+0x11c],0x0
   52fd2:	00
   52fd3:	7e 0c                	jle    0x52fe1
   52fd5:	a1 00 42 01 00       	mov    eax,ds:0x14200
   52fda:	66 29 86 1c 01 00 00 	sub    WORD PTR [esi+0x11c],ax
   52fe1:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xfffeffff
   52fe8:	ff fe ff

# ROAD timer decrement, palette update and camera shake (LE 0x530bc–0x5318d)
000530bc <.data+0x530bc>:
   530bc:	66 83 3d 4c 29 05 00 	cmp    WORD PTR ds:0x5294c,0xffff
   530c3:	ff
   530c4:	74 1f                	je     0x530e5
   530c6:	a1 00 42 01 00       	mov    eax,ds:0x14200
   530cb:	66 29 05 4e 29 05 00 	sub    WORD PTR ds:0x5294e,ax
   530d2:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x0
   530d9:	00
   530da:	7f 09                	jg     0x530e5
   530dc:	66 c7 05 4c 29 05 00 	mov    WORD PTR ds:0x5294c,0xffff
   530e3:	ff ff
   530e5:	c7 05 50 29 05 00 00 	mov    DWORD PTR ds:0x52950,0x0
   530ec:	00 00 00
   530ef:	66 83 3d 4c 29 05 00 	cmp    WORD PTR ds:0x5294c,0xffff
   530f6:	ff
   530f7:	0f 84 90 00 00 00    	je     0x5318d
   530fd:	66 ba c8 03          	mov    dx,0x3c8
   53101:	b0 c0                	mov    al,0xc0
   53103:	ee                   	out    dx,al
   53104:	66 ba c9 03          	mov    dx,0x3c9
   53108:	8b 35 46 45 06 00    	mov    esi,DWORD PTR ds:0x64546
   5310e:	81 c6 40 ff ff ff    	add    esi,0xffffff40
   53114:	b9 20 00 00 00       	mov    ecx,0x20
   53119:	66 83 3d 4e 29 05 00 	cmp    WORD PTR ds:0x5294e,0x10
   53120:	10
   53121:	7c 18                	jl     0x5313b
   53123:	66 83 3d 11 bc 05 00 	cmp    WORD PTR ds:0x5bc11,0x0
   5312a:	00
   5312b:	7c 0e                	jl     0x5313b
   5312d:	ac                   	lods   al,BYTE PTR ds:[esi]
   5312e:	ee                   	out    dx,al
   5312f:	b0 00                	mov    al,0x0
   53131:	46                   	inc    esi
   53132:	ee                   	out    dx,al
   53133:	b0 00                	mov    al,0x0
   53135:	46                   	inc    esi
   53136:	ee                   	out    dx,al
   53137:	e2 f4                	loop   0x5312d
   53139:	eb 08                	jmp    0x53143
   5313b:	ac                   	lods   al,BYTE PTR ds:[esi]
   5313c:	ee                   	out    dx,al
   5313d:	ac                   	lods   al,BYTE PTR ds:[esi]
   5313e:	ee                   	out    dx,al
   5313f:	ac                   	lods   al,BYTE PTR ds:[esi]
   53140:	ee                   	out    dx,al
   53141:	e2 f8                	loop   0x5313b
   53143:	81 3d d8 84 06 00 f0 	cmp    DWORD PTR ds:0x684d8,0x684f0
   5314a:	84 06 00
   5314d:	7c 0a                	jl     0x53159
   5314f:	c7 05 d8 84 06 00 de 	mov    DWORD PTR ds:0x684d8,0x684de
   53156:	84 06 00
   53159:	a1 90 31 05 00       	mov    eax,ds:0x53190
   5315e:	0f be 00             	movsx  eax,BYTE PTR [eax]
   53161:	a3 50 29 05 00       	mov    ds:0x52950,eax
   53166:	29 05 f8 0f 03 00    	sub    DWORD PTR ds:0x30ff8,eax
   5316c:	a1 00 42 01 00       	mov    eax,ds:0x14200
   53171:	01 05 90 31 05 00    	add    DWORD PTR ds:0x53190,eax
   53177:	81 3d 90 31 05 00 a9 	cmp    DWORD PTR ds:0x53190,0x531a9
   5317e:	31 05 00
   53181:	7c 0a                	jl     0x5318d
   53183:	c7 05 90 31 05 00 94 	mov    DWORD PTR ds:0x53190,0x53194
   5318a:	31 05 00

# ROLLING field-box producer (LE 0x4cc54–0x4cc70)
0004cc54 <.data+0x4cc54>:
   4cc54:	0f b6 80 f2 cd 04 00 	movzx  eax,BYTE PTR [eax+0x4cdf2]
   4cc5b:	89 85 14 01 00 00    	mov    DWORD PTR [ebp+0x114],eax
   4cc61:	66 83 3d f0 7f 06 00 	cmp    WORD PTR ds:0x67ff0,0x1
   4cc68:	01
   4cc69:	75 05                	jne    0x4cc70
   4cc6b:	83 f8 02             	cmp    eax,0x2
   4cc6e:	74 b9                	je     0x4cc29

# ROLLING AI delivery (LE 0x5c395–0x5c3b1)
0005c395 <.data+0x5c395>:
   5c395:	a1 b9 c3 05 00       	mov    eax,ds:0x5c3b9
   5c39a:	8b 1d b5 c3 05 00    	mov    ebx,DWORD PTR ds:0x5c3b5
   5c3a0:	89 83 14 01 00 00    	mov    DWORD PTR [ebx+0x114],eax
   5c3a6:	81 8b cc 00 00 00 00 	or     DWORD PTR [ebx+0xcc],0x10000
   5c3ad:	00 01 00
   5c3b0:	c3                   	ret

# ROLLING selector 4 (LE 0x52d03–0x52d58)
00052d03 <.data+0x52d03>:
   52d03:	c7 86 14 01 00 00 04 	mov    DWORD PTR [esi+0x114],0x4
   52d0a:	00 00 00
   52d0d:	f7 86 cc 00 00 00 00 	test   DWORD PTR [esi+0xcc],0x6000000
   52d14:	00 00 06
   52d17:	0f 85 72 01 00 00    	jne    0x52e8f
   52d1d:	66 83 3d b8 28 05 00 	cmp    WORD PTR ds:0x528b8,0xffff
   52d24:	ff
   52d25:	0f 85 64 01 00 00    	jne    0x52e8f
   52d2b:	8b c6                	mov    eax,esi
   52d2d:	2d e4 f5 04 00       	sub    eax,0x4f5e4
   52d32:	99                   	cdq
   52d33:	bb 48 01 00 00       	mov    ebx,0x148
   52d38:	f7 fb                	idiv   ebx
   52d3a:	66 a3 b8 28 05 00    	mov    ds:0x528b8,ax
   52d40:	66 c7 05 ba 28 05 00 	mov    WORD PTR ds:0x528ba,0x78
   52d47:	78 00
   52d49:	c7 86 14 01 00 00 ff 	mov    DWORD PTR [esi+0x114],0xffffffff
   52d50:	ff ff ff
   52d53:	e9 37 01 00 00       	jmp    0x52e8f

# ROLLING selector 7 (LE 0x52e8d–0x52e90)
00052e8d <.data+0x52e8d>:
   52e8d:	eb 00                	jmp    0x52e8f
   52e8f:	61                   	popa
