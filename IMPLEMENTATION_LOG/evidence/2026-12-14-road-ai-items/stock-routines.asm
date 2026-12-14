# player key direction masks (0x50119–0x501b1, LE object 1)
00050119 <.data+0x50119>:
   50119:	0f b6 1d 14 29 05 00 	movzx  ebx,BYTE PTR ds:0x52914
   50120:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   50127:	74 05                	je     0x5012e
   50129:	0d 00 00 00 20       	or     eax,0x20000000
   5012e:	0f b6 1d 15 29 05 00 	movzx  ebx,BYTE PTR ds:0x52915
   50135:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5013c:	74 05                	je     0x50143
   5013e:	0d 00 00 00 10       	or     eax,0x10000000
   50143:	b9 00 00 00 80       	mov    ecx,0x80000000
   50148:	ba 00 00 00 40       	mov    edx,0x40000000
   5014d:	66 83 be 1a 01 00 00 	cmp    WORD PTR [esi+0x11a],0x0
   50154:	00
   50155:	7e 02                	jle    0x50159
   50157:	87 ca                	xchg   edx,ecx
   50159:	0f b6 1d 16 29 05 00 	movzx  ebx,BYTE PTR ds:0x52916
   50160:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   50167:	74 02                	je     0x5016b
   50169:	0b c1                	or     eax,ecx
   5016b:	0f b6 1d 17 29 05 00 	movzx  ebx,BYTE PTR ds:0x52917
   50172:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   50179:	74 02                	je     0x5017d
   5017b:	0b c2                	or     eax,edx
   5017d:	0f b6 1d 18 29 05 00 	movzx  ebx,BYTE PTR ds:0x52918
   50184:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5018b:	74 0f                	je     0x5019c
   5018d:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x0
   50194:	00
   50195:	75 05                	jne    0x5019c
   50197:	0d 00 00 00 08       	or     eax,0x8000000
   5019c:	0f b6 1d 19 29 05 00 	movzx  ebx,BYTE PTR ds:0x52919
   501a3:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   501aa:	74 05                	je     0x501b1
   501ac:	0d 00 00 01 00       	or     eax,0x10000

# field-box bonus pickup (0x4cc70–0x4cd27, LE object 1)
0004cc70 <.data+0x4cc70>:
   4cc70:	83 ff 08             	cmp    edi,0x8
   4cc73:	0f 85 b0 00 00 00    	jne    0x4cd29
   4cc79:	0f ba a5 cc 00 00 00 	bt     DWORD PTR [ebp+0xcc],0x0
   4cc80:	00
   4cc81:	0f 83 d2 00 00 00    	jae    0x4cd59
   4cc87:	39 b5 10 01 00 00    	cmp    DWORD PTR [ebp+0x110],esi
   4cc8d:	0f 84 c6 00 00 00    	je     0x4cd59
   4cc93:	83 bd 14 01 00 00 ff 	cmp    DWORD PTR [ebp+0x114],0xffffffff
   4cc9a:	0f 85 b9 00 00 00    	jne    0x4cd59
   4cca0:	c7 85 0c 01 00 00 00 	mov    DWORD PTR [ebp+0x10c],0x0
   4cca7:	00 00 00
   4ccaa:	89 b5 10 01 00 00    	mov    DWORD PTR [ebp+0x110],esi
   4ccb0:	53                   	push   ebx
   4ccb1:	0f b7 0d ca 29 05 00 	movzx  ecx,WORD PTR ds:0x529ca
   4ccb8:	bb cc 29 05 00       	mov    ebx,0x529cc
   4ccbd:	39 33                	cmp    DWORD PTR [ebx],esi
   4ccbf:	74 23                	je     0x4cce4
   4ccc1:	83 c3 08             	add    ebx,0x8
   4ccc4:	e2 f7                	loop   0x4ccbd
   4ccc6:	66 50                	push   ax
   4ccc8:	66 52                	push   dx
   4ccca:	66 ba c8 03          	mov    dx,0x3c8
   4ccce:	b0 00                	mov    al,0x0
   4ccd0:	ee                   	out    dx,al
   4ccd1:	66 ba c9 03          	mov    dx,0x3c9
   4ccd5:	b0 3f                	mov    al,0x3f
   4ccd7:	ee                   	out    dx,al
   4ccd8:	b0 00                	mov    al,0x0
   4ccda:	ee                   	out    dx,al
   4ccdb:	b0 00                	mov    al,0x0
   4ccdd:	ee                   	out    dx,al
   4ccde:	66 5a                	pop    dx
   4cce0:	66 58                	pop    ax
   4cce2:	eb 00                	jmp    0x4cce4
   4cce4:	5b                   	pop    ebx
   4cce5:	a1 a2 ce 04 00       	mov    eax,ds:0x4cea2
   4ccea:	83 f8 ff             	cmp    eax,0xffffffff
   4cced:	75 0a                	jne    0x4ccf9
   4ccef:	a1 5c 80 06 00       	mov    eax,ds:0x6805c
   4ccf4:	25 ff 00 00 00       	and    eax,0xff
   4ccf9:	40                   	inc    eax
   4ccfa:	3d 00 01 00 00       	cmp    eax,0x100
   4ccff:	7c 05                	jl     0x4cd06
   4cd01:	b8 00 00 00 00       	mov    eax,0x0
   4cd06:	a3 a2 ce 04 00       	mov    ds:0x4cea2,eax
   4cd0b:	0f b6 80 a6 ce 04 00 	movzx  eax,BYTE PTR [eax+0x4cea6]
   4cd12:	89 85 14 01 00 00    	mov    DWORD PTR [ebp+0x114],eax
   4cd18:	66 83 3d 6c 80 06 00 	cmp    WORD PTR ds:0x6806c,0x1
   4cd1f:	01
   4cd20:	75 05                	jne    0x4cd27
   4cd22:	83 f8 02             	cmp    eax,0x2
   4cd25:	74 be                	je     0x4cce5

# player HUD and cooldown (0x51df2–0x51ea6, LE object 1)
00051df2 <.data+0x51df2>:
   51df2:	0f ba e5 01          	bt     ebp,0x1
   51df6:	0f 83 a9 00 00 00    	jae    0x51ea5
   51dfc:	8b 86 d4 00 00 00    	mov    eax,DWORD PTR [esi+0xd4]
   51e02:	a3 6e 80 06 00       	mov    ds:0x6806e,eax
   51e07:	8b 86 d8 00 00 00    	mov    eax,DWORD PTR [esi+0xd8]
   51e0d:	a3 72 80 06 00       	mov    ds:0x68072,eax
   51e12:	8b 86 e0 00 00 00    	mov    eax,DWORD PTR [esi+0xe0]
   51e18:	a3 76 80 06 00       	mov    ds:0x68076,eax
   51e1d:	8b 86 e0 00 00 00    	mov    eax,DWORD PTR [esi+0xe0]
   51e23:	a3 76 80 06 00       	mov    ds:0x68076,eax
   51e28:	8b 86 c8 00 00 00    	mov    eax,DWORD PTR [esi+0xc8]
   51e2e:	a3 64 80 06 00       	mov    ds:0x68064,eax
   51e33:	66 8b 86 a2 00 00 00 	mov    ax,WORD PTR [esi+0xa2]
   51e3a:	66 a3 60 80 06 00    	mov    ds:0x68060,ax
   51e40:	66 8b 86 a4 00 00 00 	mov    ax,WORD PTR [esi+0xa4]
   51e47:	66 c1 e8 08          	shr    ax,0x8
   51e4b:	66 a3 62 80 06 00    	mov    ds:0x68062,ax
   51e51:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   51e54:	2b 46 40             	sub    eax,DWORD PTR [esi+0x40]
   51e57:	99                   	cdq
   51e58:	bb bd 0d 00 00       	mov    ebx,0xdbd
   51e5d:	f7 fb                	idiv   ebx
   51e5f:	a3 68 80 06 00       	mov    ds:0x68068,eax
   51e64:	8b 86 14 01 00 00    	mov    eax,DWORD PTR [esi+0x114]
   51e6a:	83 c0 09             	add    eax,0x9
   51e6d:	83 be 0c 01 00 00 00 	cmp    DWORD PTR [esi+0x10c],0x0
   51e74:	7e 2a                	jle    0x51ea0
   51e76:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   51e7c:	29 9e 0c 01 00 00    	sub    DWORD PTR [esi+0x10c],ebx
   51e82:	8b 5e 44             	mov    ebx,DWORD PTR [esi+0x44]
   51e85:	0b 5e 48             	or     ebx,DWORD PTR [esi+0x48]
   51e88:	33 5e 24             	xor    ebx,DWORD PTR [esi+0x24]
   51e8b:	03 5e 28             	add    ebx,DWORD PTR [esi+0x28]
   51e8e:	2b 5e 60             	sub    ebx,DWORD PTR [esi+0x60]
   51e91:	0f af 1d 5c 80 06 00 	imul   ebx,DWORD PTR ds:0x6805c
   51e98:	8a c3                	mov    al,bl
   51e9a:	02 c7                	add    al,bh
   51e9c:	24 07                	and    al,0x7
   51e9e:	04 08                	add    al,0x8
   51ea0:	a2 c0 a0 04 00       	mov    ds:0x4a0c0,al
   51ea5:	c3                   	ret

# contact effects (0x4c4ac–0x4c61c, LE object 1)
0004c4ac <.data+0x4c4ac>:
   4c4ac:	e8 e3 75 fd ff       	call   0x23a94
   4c4b1:	66 83 ff 04          	cmp    di,0x4
   4c4b5:	75 73                	jne    0x4c52a
   4c4b7:	90                   	nop
   4c4b8:	90                   	nop
   4c4b9:	90                   	nop
   4c4ba:	90                   	nop
   4c4bb:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   4c4c2:	00
   4c4c3:	7f 13                	jg     0x4c4d8
   4c4c5:	81 7d 2c 00 80 01 00 	cmp    DWORD PTR [ebp+0x2c],0x18000
   4c4cc:	7c 0a                	jl     0x4c4d8
   4c4ce:	81 8d cc 00 00 00 00 	or     DWORD PTR [ebp+0xcc],0x40000
   4c4d5:	00 04 00
   4c4d8:	0f ba a5 cc 00 00 00 	bt     DWORD PTR [ebp+0xcc],0x1
   4c4df:	01
   4c4e0:	73 0a                	jae    0x4c4ec
   4c4e2:	c7 05 d8 84 06 00 ec 	mov    DWORD PTR ds:0x684d8,0x684ec
   4c4e9:	84 06 00
   4c4ec:	66 c7 46 14 00 00    	mov    WORD PTR [esi+0x14],0x0
   4c4f2:	66 c7 46 16 00 00    	mov    WORD PTR [esi+0x16],0x0
   4c4f8:	8b 45 4c             	mov    eax,DWORD PTR [ebp+0x4c]
   4c4fb:	ba 28 00 00 00       	mov    edx,0x28
   4c500:	0f ba a5 cc 00 00 00 	bt     DWORD PTR [ebp+0xcc],0x0
   4c507:	00
   4c508:	72 03                	jb     0x4c50d
   4c50a:	c1 e2 04             	shl    edx,0x4
   4c50d:	0f af c2             	imul   eax,edx
   4c510:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   4c513:	8b 45 2c             	mov    eax,DWORD PTR [ebp+0x2c]
   4c516:	ba 46 00 00 00       	mov    edx,0x46
   4c51b:	0f af c2             	imul   eax,edx
   4c51e:	89 46 10             	mov    DWORD PTR [esi+0x10],eax
   4c521:	c6 46 0a 00          	mov    BYTE PTR [esi+0xa],0x0
   4c525:	e9 08 01 00 00       	jmp    0x4c632
   4c52a:	66 83 ff 05          	cmp    di,0x5
   4c52e:	75 42                	jne    0x4c572
   4c530:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   4c537:	00
   4c538:	7f 0a                	jg     0x4c544
   4c53a:	81 8d cc 00 00 00 00 	or     DWORD PTR [ebp+0xcc],0x40000
   4c541:	00 04 00
   4c544:	0f ba a5 cc 00 00 00 	bt     DWORD PTR [ebp+0xcc],0x1
   4c54b:	01
   4c54c:	73 0a                	jae    0x4c558
   4c54e:	c7 05 d8 84 06 00 e6 	mov    DWORD PTR ds:0x684d8,0x684e6
   4c555:	84 06 00
   4c558:	8b 45 2c             	mov    eax,DWORD PTR [ebp+0x2c]
   4c55b:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   4c55e:	c6 46 0a 01          	mov    BYTE PTR [esi+0xa],0x1
   4c562:	8b c7                	mov    eax,edi
   4c564:	66 33 c0             	xor    ax,ax
   4c567:	c1 c0 04             	rol    eax,0x4
   4c56a:	88 46 0b             	mov    BYTE PTR [esi+0xb],al
   4c56d:	e9 c0 00 00 00       	jmp    0x4c632
   4c572:	66 83 ff 07          	cmp    di,0x7
   4c576:	0f 85 a2 00 00 00    	jne    0x4c61e
   4c57c:	8b c7                	mov    eax,edi
   4c57e:	66 33 c0             	xor    ax,ax
   4c581:	c1 c0 04             	rol    eax,0x4
   4c584:	25 ff 00 00 00       	and    eax,0xff
   4c589:	83 f8 00             	cmp    eax,0x0
   4c58c:	75 3d                	jne    0x4c5cb
   4c58e:	8b 45 2c             	mov    eax,DWORD PTR [ebp+0x2c]
   4c591:	d1 e8                	shr    eax,1
   4c593:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   4c596:	c6 46 0a 01          	mov    BYTE PTR [esi+0xa],0x1
   4c59a:	c6 46 0b 00          	mov    BYTE PTR [esi+0xb],0x0
   4c59e:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   4c5a5:	00
   4c5a6:	7f 0a                	jg     0x4c5b2
   4c5a8:	81 8d cc 00 00 00 00 	or     DWORD PTR [ebp+0xcc],0x800000
   4c5af:	00 80 00
   4c5b2:	0f ba a5 cc 00 00 00 	bt     DWORD PTR [ebp+0xcc],0x1
   4c5b9:	01
   4c5ba:	73 0a                	jae    0x4c5c6
   4c5bc:	c7 05 d8 84 06 00 e6 	mov    DWORD PTR ds:0x684d8,0x684e6
   4c5c3:	84 06 00
   4c5c6:	eb 6a                	jmp    0x4c632
   4c5c8:	90                   	nop
   4c5c9:	90                   	nop
   4c5ca:	90                   	nop
   4c5cb:	83 f8 01             	cmp    eax,0x1
   4c5ce:	75 1e                	jne    0x4c5ee
   4c5d0:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
   4c5d3:	d1 f8                	sar    eax,1
   4c5d5:	39 46 18             	cmp    DWORD PTR [esi+0x18],eax
   4c5d8:	7f 14                	jg     0x4c5ee
   4c5da:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   4c5e1:	00
   4c5e2:	7f 0a                	jg     0x4c5ee
   4c5e4:	81 8d cc 00 00 00 00 	or     DWORD PTR [ebp+0xcc],0x800000
   4c5eb:	00 80 00
   4c5ee:	83 f8 03             	cmp    eax,0x3
   4c5f1:	75 29                	jne    0x4c61c
   4c5f3:	c6 46 0b 01          	mov    BYTE PTR [esi+0xb],0x1
   4c5f7:	66 83 bd 1c 01 00 00 	cmp    WORD PTR [ebp+0x11c],0x0
   4c5fe:	00
   4c5ff:	7e 10                	jle    0x4c611
   4c601:	66 c7 05 eb 3a 02 00 	mov    WORD PTR ds:0x23aeb,0xaa
   4c608:	aa 00
   4c60a:	e8 e0 74 fd ff       	call   0x23aef
   4c60f:	eb 09                	jmp    0x4c61a
   4c611:	66 c7 85 1a 01 00 00 	mov    WORD PTR [ebp+0x11a],0x13b
   4c618:	3b 01
   4c61a:	eb 16                	jmp    0x4c632

# dispatch gate (0x52a4c–0x52a96, LE object 1)
00052a4c <.data+0x52a4c>:
   52a4c:	60                   	pusha
   52a4d:	83 be 0c 01 00 00 00 	cmp    DWORD PTR [esi+0x10c],0x0
   52a54:	7e 0a                	jle    0x52a60
   52a56:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xfffeffff
   52a5d:	ff fe ff
   52a60:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x10
   52a67:	10
   52a68:	0f 83 b5 04 00 00    	jae    0x52f23
   52a6e:	83 be 14 01 00 00 ff 	cmp    DWORD PTR [esi+0x114],0xffffffff
   52a75:	74 05                	je     0x52a7c
   52a77:	e8 f2 12 fd ff       	call   0x23d6e
   52a7c:	8b 86 14 01 00 00    	mov    eax,DWORD PTR [esi+0x114]
   52a82:	c1 e0 02             	shl    eax,0x2
   52a85:	05 9a 2a 05 00       	add    eax,0x52a9a
   52a8a:	c7 86 14 01 00 00 ff 	mov    DWORD PTR [esi+0x114],0xffffffff
   52a91:	ff ff ff
   52a94:	ff 20                	jmp    DWORD PTR [eax]

# single rear object and homing target (0x52aba–0x52ccf, LE object 1)
00052aba <.data+0x52aba>:
   52aba:	8b de                	mov    ebx,esi
   52abc:	8b 35 80 6c 05 00    	mov    esi,DWORD PTR ds:0x56c80
   52ac2:	be b4 70 05 00       	mov    esi,0x570b4
   52ac7:	8b 46 06             	mov    eax,DWORD PTR [esi+0x6]
   52aca:	8b 6b 24             	mov    ebp,DWORD PTR [ebx+0x24]
   52acd:	83 ed 01             	sub    ebp,0x1
   52ad0:	83 fd ff             	cmp    ebp,0xffffffff
   52ad3:	7d 1e                	jge    0x52af3
   52ad5:	50                   	push   eax
   52ad6:	52                   	push   edx
   52ad7:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   52adc:	2d fe 84 06 00       	sub    eax,0x684fe
   52ae1:	99                   	cdq
   52ae2:	b9 0e 00 00 00       	mov    ecx,0xe
   52ae7:	f7 f9                	idiv   ecx
   52ae9:	6b c0 40             	imul   eax,eax,0x40
   52aec:	83 c0 3f             	add    eax,0x3f
   52aef:	8b e8                	mov    ebp,eax
   52af1:	5a                   	pop    edx
   52af2:	58                   	pop    eax
   52af3:	b9 01 00 00 00       	mov    ecx,0x1
   52af8:	e8 1f 40 00 00       	call   0x56b1c
   52afd:	83 f9 00             	cmp    ecx,0x0
   52b00:	0f 85 1d 04 00 00    	jne    0x52f23
   52b06:	a1 f4 a2 05 00       	mov    eax,ds:0x5a2f4
   52b0b:	66 89 06             	mov    WORD PTR [esi],ax
   52b0e:	69 c0 20 05 00 00    	imul   eax,eax,0x520
   52b14:	05 16 59 03 00       	add    eax,0x35916
   52b19:	0f b7 00             	movzx  eax,WORD PTR [eax]
   52b1c:	05 b6 ed 03 00       	add    eax,0x3edb6
   52b21:	0f b7 50 02          	movzx  edx,WORD PTR [eax+0x2]
   52b25:	d1 ea                	shr    edx,1
   52b27:	c7 46 0c 00 00 00 00 	mov    DWORD PTR [esi+0xc],0x0
   52b2e:	66 89 56 10          	mov    WORD PTR [esi+0x10],dx
   52b32:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
   52b35:	05 90 01 00 00       	add    eax,0x190
   52b3a:	66 89 46 02          	mov    WORD PTR [esi+0x2],ax
   52b3e:	66 89 46 12          	mov    WORD PTR [esi+0x12],ax
   52b42:	8b 43 60             	mov    eax,DWORD PTR [ebx+0x60]
   52b45:	03 43 78             	add    eax,DWORD PTR [ebx+0x78]
   52b48:	2b 43 7c             	sub    eax,DWORD PTR [ebx+0x7c]
   52b4b:	2b 43 70             	sub    eax,DWORD PTR [ebx+0x70]
   52b4e:	f7 d8                	neg    eax
   52b50:	c1 f8 10             	sar    eax,0x10
   52b53:	2b c2                	sub    eax,edx
   52b55:	66 2d 28 00          	sub    ax,0x28
   52b59:	66 89 46 04          	mov    WORD PTR [esi+0x4],ax
   52b5d:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
   52b61:	66 89 46 1c          	mov    WORD PTR [esi+0x1c],ax
   52b65:	89 6e 06             	mov    DWORD PTR [esi+0x6],ebp
   52b68:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
   52b6b:	05 00 00 04 00       	add    eax,0x40000
   52b70:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   52b73:	c6 46 0a 03          	mov    BYTE PTR [esi+0xa],0x3
   52b77:	e8 f3 3f 00 00       	call   0x56b6f
   52b7c:	e9 a2 03 00 00       	jmp    0x52f23
   52b81:	8b de                	mov    ebx,esi
   52b83:	8b 6b 24             	mov    ebp,DWORD PTR [ebx+0x24]
   52b86:	83 c5 01             	add    ebp,0x1
   52b89:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   52b8e:	2d fe 84 06 00       	sub    eax,0x684fe
   52b93:	99                   	cdq
   52b94:	b9 0e 00 00 00       	mov    ecx,0xe
   52b99:	f7 f9                	idiv   ecx
   52b9b:	c1 e0 06             	shl    eax,0x6
   52b9e:	3b e8                	cmp    ebp,eax
   52ba0:	7c 02                	jl     0x52ba4
   52ba2:	2b e8                	sub    ebp,eax
   52ba4:	8b cd                	mov    ecx,ebp
   52ba6:	81 c1 00 0a 00 00    	add    ecx,0xa00
   52bac:	2b d2                	sub    edx,edx
   52bae:	3b c8                	cmp    ecx,eax
   52bb0:	7c 02                	jl     0x52bb4
   52bb2:	8b d0                	mov    edx,eax
   52bb4:	c7 05 cc 2c 05 00 20 	mov    DWORD PTR ds:0x52ccc,0x320
   52bbb:	03 00 00
   52bbe:	c7 05 d0 2c 05 00 ff 	mov    DWORD PTR ds:0x52cd0,0xffffffff
   52bc5:	ff ff ff
   52bc8:	be 98 f6 04 00       	mov    esi,0x4f698
   52bcd:	b9 08 00 00 00       	mov    ecx,0x8
   52bd2:	55                   	push   ebp
   52bd3:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
   52bd6:	3d 00 0a 00 00       	cmp    eax,0xa00
   52bdb:	7d 02                	jge    0x52bdf
   52bdd:	03 c2                	add    eax,edx
   52bdf:	3b c5                	cmp    eax,ebp
   52be1:	7c 2a                	jl     0x52c0d
   52be3:	81 c5 20 03 00 00    	add    ebp,0x320
   52be9:	3b c5                	cmp    eax,ebp
   52beb:	7f 20                	jg     0x52c0d
   52bed:	81 ed 20 03 00 00    	sub    ebp,0x320
   52bf3:	2b c5                	sub    eax,ebp
   52bf5:	3b 05 cc 2c 05 00    	cmp    eax,DWORD PTR ds:0x52ccc
   52bfb:	7f 10                	jg     0x52c0d
   52bfd:	83 f8 30             	cmp    eax,0x30
   52c00:	7c 0b                	jl     0x52c0d
   52c02:	a3 cc 2c 05 00       	mov    ds:0x52ccc,eax
   52c07:	89 35 d0 2c 05 00    	mov    DWORD PTR ds:0x52cd0,esi
   52c0d:	5d                   	pop    ebp
   52c0e:	81 c6 48 01 00 00    	add    esi,0x148
   52c14:	e2 bc                	loop   0x52bd2
   52c16:	03 2d cc 2c 05 00    	add    ebp,DWORD PTR ds:0x52ccc
   52c1c:	be b4 70 05 00       	mov    esi,0x570b4
   52c21:	b9 01 00 00 00       	mov    ecx,0x1
   52c26:	e8 f1 3e 00 00       	call   0x56b1c
   52c2b:	83 f9 00             	cmp    ecx,0x0
   52c2e:	0f 85 ef 02 00 00    	jne    0x52f23
   52c34:	a1 cc 2c 05 00       	mov    eax,ds:0x52ccc
   52c39:	83 e0 fe             	and    eax,0xfffffffe
   52c3c:	89 46 18             	mov    DWORD PTR [esi+0x18],eax
   52c3f:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   52c42:	8b 43 24             	mov    eax,DWORD PTR [ebx+0x24]
   52c45:	89 46 06             	mov    DWORD PTR [esi+0x6],eax
   52c48:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
   52c4b:	05 90 01 00 00       	add    eax,0x190
   52c50:	66 89 46 02          	mov    WORD PTR [esi+0x2],ax
   52c54:	66 89 46 12          	mov    WORD PTR [esi+0x12],ax
   52c58:	a1 d0 2c 05 00       	mov    eax,ds:0x52cd0
   52c5d:	89 46 14             	mov    DWORD PTR [esi+0x14],eax
   52c60:	83 f8 ff             	cmp    eax,0xffffffff
   52c63:	74 02                	je     0x52c67
   52c65:	8b d8                	mov    ebx,eax
   52c67:	a1 f4 a2 05 00       	mov    eax,ds:0x5a2f4
   52c6c:	83 c0 04             	add    eax,0x4
   52c6f:	66 89 06             	mov    WORD PTR [esi],ax
   52c72:	69 c0 20 05 00 00    	imul   eax,eax,0x520
   52c78:	05 16 59 03 00       	add    eax,0x35916
   52c7d:	0f b7 00             	movzx  eax,WORD PTR [eax]
   52c80:	05 b6 ed 03 00       	add    eax,0x3edb6
   52c85:	0f b7 50 02          	movzx  edx,WORD PTR [eax+0x2]
   52c89:	d1 ea                	shr    edx,1
   52c8b:	66 89 56 10          	mov    WORD PTR [esi+0x10],dx
   52c8f:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
   52c92:	05 90 01 00 00       	add    eax,0x190
   52c97:	66 89 46 12          	mov    WORD PTR [esi+0x12],ax
   52c9b:	8b 43 60             	mov    eax,DWORD PTR [ebx+0x60]
   52c9e:	03 43 78             	add    eax,DWORD PTR [ebx+0x78]
   52ca1:	2b 43 7c             	sub    eax,DWORD PTR [ebx+0x7c]
   52ca4:	2b 43 70             	sub    eax,DWORD PTR [ebx+0x70]
   52ca7:	f7 d8                	neg    eax
   52ca9:	c1 f8 10             	sar    eax,0x10
   52cac:	2b c2                	sub    eax,edx
   52cae:	66 2d 0f 00          	sub    ax,0xf
   52cb2:	66 89 46 04          	mov    WORD PTR [esi+0x4],ax
   52cb6:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
   52cba:	66 89 46 1c          	mov    WORD PTR [esi+0x1c],ax
   52cbe:	c6 46 0a 04          	mov    BYTE PTR [esi+0xa],0x4
   52cc2:	e8 a8 3e 00 00       	call   0x56b6f
   52cc7:	e9 57 02 00 00       	jmp    0x52f23
   52ccc:	00 00                	add    BYTE PTR [eax],al
	...

# boost, trap, delayed effect, protection, and burst (0x52cd4–0x52f0d, LE object 1)
00052cd4 <.data+0x52cd4>:
   52cd4:	66 81 86 18 01 00 00 	add    WORD PTR [esi+0x118],0x1c2
   52cdb:	c2 01
   52cdd:	e9 41 02 00 00       	jmp    0x52f23
   52ce2:	8b de                	mov    ebx,esi
   52ce4:	8b 35 80 6c 05 00    	mov    esi,DWORD PTR ds:0x56c80
   52cea:	be b4 70 05 00       	mov    esi,0x570b4
   52cef:	8b 46 06             	mov    eax,DWORD PTR [esi+0x6]
   52cf2:	8b 6b 24             	mov    ebp,DWORD PTR [ebx+0x24]
   52cf5:	83 ed 01             	sub    ebp,0x1
   52cf8:	83 fd ff             	cmp    ebp,0xffffffff
   52cfb:	7d 1e                	jge    0x52d1b
   52cfd:	50                   	push   eax
   52cfe:	52                   	push   edx
   52cff:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   52d04:	2d fe 84 06 00       	sub    eax,0x684fe
   52d09:	99                   	cdq
   52d0a:	b9 0e 00 00 00       	mov    ecx,0xe
   52d0f:	f7 f9                	idiv   ecx
   52d11:	6b c0 40             	imul   eax,eax,0x40
   52d14:	83 c0 3f             	add    eax,0x3f
   52d17:	8b e8                	mov    ebp,eax
   52d19:	5a                   	pop    edx
   52d1a:	58                   	pop    eax
   52d1b:	b9 01 00 00 00       	mov    ecx,0x1
   52d20:	e8 f7 3d 00 00       	call   0x56b1c
   52d25:	83 f9 00             	cmp    ecx,0x0
   52d28:	0f 85 f5 01 00 00    	jne    0x52f23
   52d2e:	a1 f4 a2 05 00       	mov    eax,ds:0x5a2f4
   52d33:	83 c0 09             	add    eax,0x9
   52d36:	66 89 06             	mov    WORD PTR [esi],ax
   52d39:	69 c0 20 05 00 00    	imul   eax,eax,0x520
   52d3f:	05 16 59 03 00       	add    eax,0x35916
   52d44:	0f b7 00             	movzx  eax,WORD PTR [eax]
   52d47:	05 b6 ed 03 00       	add    eax,0x3edb6
   52d4c:	0f b7 50 02          	movzx  edx,WORD PTR [eax+0x2]
   52d50:	d1 ea                	shr    edx,1
   52d52:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
   52d55:	05 90 01 00 00       	add    eax,0x190
   52d5a:	66 89 46 02          	mov    WORD PTR [esi+0x2],ax
   52d5e:	8b 43 60             	mov    eax,DWORD PTR [ebx+0x60]
   52d61:	03 43 78             	add    eax,DWORD PTR [ebx+0x78]
   52d64:	2b 43 7c             	sub    eax,DWORD PTR [ebx+0x7c]
   52d67:	2b 43 70             	sub    eax,DWORD PTR [ebx+0x70]
   52d6a:	f7 d8                	neg    eax
   52d6c:	c1 f8 10             	sar    eax,0x10
   52d6f:	83 e8 12             	sub    eax,0x12
   52d72:	2b c2                	sub    eax,edx
   52d74:	66 89 46 04          	mov    WORD PTR [esi+0x4],ax
   52d78:	66 89 46 0c          	mov    WORD PTR [esi+0xc],ax
   52d7c:	66 c7 46 0e 00 00    	mov    WORD PTR [esi+0xe],0x0
   52d82:	89 6e 06             	mov    DWORD PTR [esi+0x6],ebp
   52d85:	c6 46 0a 05          	mov    BYTE PTR [esi+0xa],0x5
   52d89:	c6 46 0b 00          	mov    BYTE PTR [esi+0xb],0x0
   52d8d:	e8 dd 3d 00 00       	call   0x56b6f
   52d92:	e9 8c 01 00 00       	jmp    0x52f23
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
   52dec:	66 81 86 1c 01 00 00 	add    WORD PTR [esi+0x11c],0x2bc
   52df3:	bc 02
   52df5:	e9 29 01 00 00       	jmp    0x52f23
   52dfa:	66 83 3d 0d 2f 05 00 	cmp    WORD PTR ds:0x52f0d,0x4
   52e01:	04
   52e02:	0f 8d 03 01 00 00    	jge    0x52f0b
   52e08:	66 ff 05 0d 2f 05 00 	inc    WORD PTR ds:0x52f0d
   52e0f:	b9 07 00 00 00       	mov    ecx,0x7
   52e14:	c7 05 0f 2f 05 00 13 	mov    DWORD PTR ds:0x52f0f,0x52f13
   52e1b:	2f 05 00
   52e1e:	60                   	pusha
   52e1f:	8b de                	mov    ebx,esi
   52e21:	8b 35 80 6c 05 00    	mov    esi,DWORD PTR ds:0x56c80
   52e27:	be b4 70 05 00       	mov    esi,0x570b4
   52e2c:	8b 46 06             	mov    eax,DWORD PTR [esi+0x6]
   52e2f:	8b 6b 24             	mov    ebp,DWORD PTR [ebx+0x24]
   52e32:	83 ed 01             	sub    ebp,0x1
   52e35:	83 fd ff             	cmp    ebp,0xffffffff
   52e38:	7d 1e                	jge    0x52e58
   52e3a:	50                   	push   eax
   52e3b:	52                   	push   edx
   52e3c:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   52e41:	2d fe 84 06 00       	sub    eax,0x684fe
   52e46:	99                   	cdq
   52e47:	b9 0e 00 00 00       	mov    ecx,0xe
   52e4c:	f7 f9                	idiv   ecx
   52e4e:	6b c0 40             	imul   eax,eax,0x40
   52e51:	83 c0 3f             	add    eax,0x3f
   52e54:	8b e8                	mov    ebp,eax
   52e56:	5a                   	pop    edx
   52e57:	58                   	pop    eax
   52e58:	b9 01 00 00 00       	mov    ecx,0x1
   52e5d:	e8 ba 3c 00 00       	call   0x56b1c
   52e62:	83 f9 00             	cmp    ecx,0x0
   52e65:	0f 85 b8 00 00 00    	jne    0x52f23
   52e6b:	a1 f4 a2 05 00       	mov    eax,ds:0x5a2f4
   52e70:	66 89 06             	mov    WORD PTR [esi],ax
   52e73:	69 c0 20 05 00 00    	imul   eax,eax,0x520
   52e79:	05 16 59 03 00       	add    eax,0x35916
   52e7e:	0f b7 00             	movzx  eax,WORD PTR [eax]
   52e81:	05 b6 ed 03 00       	add    eax,0x3edb6
   52e86:	0f b7 50 02          	movzx  edx,WORD PTR [eax+0x2]
   52e8a:	d1 ea                	shr    edx,1
   52e8c:	c7 46 0c 00 00 00 00 	mov    DWORD PTR [esi+0xc],0x0
   52e93:	66 89 56 10          	mov    WORD PTR [esi+0x10],dx
   52e97:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
   52e9a:	05 90 01 00 00       	add    eax,0x190
   52e9f:	8b 0d 0f 2f 05 00    	mov    ecx,DWORD PTR ds:0x52f0f
   52ea5:	66 8b 09             	mov    cx,WORD PTR [ecx]
   52ea8:	66 c1 f9 04          	sar    cx,0x4
   52eac:	66 03 c1             	add    ax,cx
   52eaf:	66 89 46 02          	mov    WORD PTR [esi+0x2],ax
   52eb3:	8b 0d 0f 2f 05 00    	mov    ecx,DWORD PTR ds:0x52f0f
   52eb9:	83 05 0f 2f 05 00 02 	add    DWORD PTR ds:0x52f0f,0x2
   52ec0:	66 03 01             	add    ax,WORD PTR [ecx]
   52ec3:	66 89 46 12          	mov    WORD PTR [esi+0x12],ax
   52ec7:	8b 43 60             	mov    eax,DWORD PTR [ebx+0x60]
   52eca:	03 43 78             	add    eax,DWORD PTR [ebx+0x78]
   52ecd:	2b 43 7c             	sub    eax,DWORD PTR [ebx+0x7c]
   52ed0:	2b 43 70             	sub    eax,DWORD PTR [ebx+0x70]
   52ed3:	f7 d8                	neg    eax
   52ed5:	c1 f8 10             	sar    eax,0x10
   52ed8:	2b c2                	sub    eax,edx
   52eda:	66 2d 28 00          	sub    ax,0x28
   52ede:	66 89 46 04          	mov    WORD PTR [esi+0x4],ax
   52ee2:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
   52ee6:	66 89 46 1c          	mov    WORD PTR [esi+0x1c],ax
   52eea:	89 6e 06             	mov    DWORD PTR [esi+0x6],ebp
   52eed:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
   52ef0:	05 00 00 04 00       	add    eax,0x40000
   52ef5:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   52ef8:	c6 46 0a 03          	mov    BYTE PTR [esi+0xa],0x3
   52efc:	e8 6e 3c 00 00       	call   0x56b6f
   52f01:	61                   	popa
   52f02:	e2 02                	loop   0x52f06
   52f04:	eb 05                	jmp    0x52f0b
   52f06:	e9 13 ff ff ff       	jmp    0x52e1e
   52f0b:	eb 16                	jmp    0x52f23

# moving-object insertion (0x56b1c–0x56b4a, LE object 1)
00056b1c <.data+0x56b1c>:
   56b1c:	53                   	push   ebx
   56b1d:	56                   	push   esi
   56b1e:	57                   	push   edi
   56b1f:	6b c9 20             	imul   ecx,ecx,0x20
   56b22:	bf 94 90 05 00       	mov    edi,0x59094
   56b27:	2b f9                	sub    edi,ecx
   56b29:	3b f7                	cmp    esi,edi
   56b2b:	7d 19                	jge    0x56b46
   56b2d:	8b de                	mov    ebx,esi
   56b2f:	8b f7                	mov    esi,edi
   56b31:	03 f9                	add    edi,ecx
   56b33:	b9 08 00 00 00       	mov    ecx,0x8
   56b38:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   56b3a:	83 ee 40             	sub    esi,0x40
   56b3d:	83 ef 40             	sub    edi,0x40
   56b40:	3b fb                	cmp    edi,ebx
   56b42:	75 ef                	jne    0x56b33
   56b44:	33 c9                	xor    ecx,ecx
   56b46:	5f                   	pop    edi
   56b47:	5e                   	pop    esi
   56b48:	5b                   	pop    ebx
   56b49:	c3                   	ret

# AI timed delivery (0x5c424–0x5c45d, LE object 1)
0005c424 <.data+0x5c424>:
   5c424:	83 3d 5d c4 05 00 00 	cmp    DWORD PTR ds:0x5c45d,0x0
   5c42b:	7c 2f                	jl     0x5c45c
   5c42d:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5c432:	29 05 5d c4 05 00    	sub    DWORD PTR ds:0x5c45d,eax
   5c438:	83 3d 5d c4 05 00 00 	cmp    DWORD PTR ds:0x5c45d,0x0
   5c43f:	7d 1b                	jge    0x5c45c
   5c441:	a1 65 c4 05 00       	mov    eax,ds:0x5c465
   5c446:	8b 1d 61 c4 05 00    	mov    ebx,DWORD PTR ds:0x5c461
   5c44c:	89 83 14 01 00 00    	mov    DWORD PTR [ebx+0x114],eax
   5c452:	81 8b cc 00 00 00 00 	or     DWORD PTR [ebx+0xcc],0x10000
   5c459:	00 01 00
   5c45c:	c3                   	ret

# AI selects and schedules (0x5c486–0x5c56a, LE object 1)
0005c486 <.data+0x5c486>:
   5c486:	83 3d 6c ca 05 00 00 	cmp    DWORD PTR ds:0x5ca6c,0x0
   5c48d:	7f 0a                	jg     0x5c499
   5c48f:	c7 05 6c c5 05 00 01 	mov    DWORD PTR ds:0x5c56c,0x1
   5c496:	00 00 00
   5c499:	83 3d 6c c5 05 00 01 	cmp    DWORD PTR ds:0x5c56c,0x1
   5c4a0:	0f 85 c3 00 00 00    	jne    0x5c569
   5c4a6:	bb 64 c3 05 00       	mov    ebx,0x5c364
   5c4ab:	b9 08 00 00 00       	mov    ecx,0x8
   5c4b0:	8b 03                	mov    eax,DWORD PTR [ebx]
   5c4b2:	0f ba a0 cc 00 00 00 	bt     DWORD PTR [eax+0xcc],0x0
   5c4b9:	00
   5c4ba:	0f 82 a9 00 00 00    	jb     0x5c569
   5c4c0:	8b 03                	mov    eax,DWORD PTR [ebx]
   5c4c2:	0f ba a0 cc 00 00 00 	bt     DWORD PTR [eax+0xcc],0x0
   5c4c9:	00
   5c4ca:	72 05                	jb     0x5c4d1
   5c4cc:	83 c3 08             	add    ebx,0x8
   5c4cf:	e2 ef                	loop   0x5c4c0
   5c4d1:	8b 43 04             	mov    eax,DWORD PTR [ebx+0x4]
   5c4d4:	8b 2b                	mov    ebp,DWORD PTR [ebx]
   5c4d6:	83 eb 08             	sub    ebx,0x8
   5c4d9:	8b 53 04             	mov    edx,DWORD PTR [ebx+0x4]
   5c4dc:	2b d0                	sub    edx,eax
   5c4de:	8b 1b                	mov    ebx,DWORD PTR [ebx]
   5c4e0:	81 fa 80 02 00 00    	cmp    edx,0x280
   5c4e6:	0f 8f 7d 00 00 00    	jg     0x5c569
   5c4ec:	81 fa 80 00 00 00    	cmp    edx,0x80
   5c4f2:	7c 75                	jl     0x5c569
   5c4f4:	90                   	nop
   5c4f5:	90                   	nop
   5c4f6:	90                   	nop
   5c4f7:	90                   	nop
   5c4f8:	8b 0d 70 c5 05 00    	mov    ecx,DWORD PTR ds:0x5c570
   5c4fe:	83 f9 ff             	cmp    ecx,0xffffffff
   5c501:	75 09                	jne    0x5c50c
   5c503:	8b 0d 5c 80 06 00    	mov    ecx,DWORD PTR ds:0x6805c
   5c509:	83 e1 0f             	and    ecx,0xf
   5c50c:	41                   	inc    ecx
   5c50d:	83 f9 13             	cmp    ecx,0x13
   5c510:	7c 05                	jl     0x5c517
   5c512:	b9 00 00 00 00       	mov    ecx,0x0
   5c517:	89 0d 70 c5 05 00    	mov    DWORD PTR ds:0x5c570,ecx
   5c51d:	81 fa 00 01 00 00    	cmp    edx,0x100
   5c523:	7c 08                	jl     0x5c52d
   5c525:	81 c1 74 c5 05 00    	add    ecx,0x5c574
   5c52b:	eb 06                	jmp    0x5c533
   5c52d:	81 c1 87 c5 05 00    	add    ecx,0x5c587
   5c533:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x0
   5c53a:	00
   5c53b:	75 2c                	jne    0x5c569
   5c53d:	0f b6 01             	movzx  eax,BYTE PTR [ecx]
   5c540:	a3 65 c4 05 00       	mov    ds:0x5c465,eax
   5c545:	89 1d 61 c4 05 00    	mov    DWORD PTR ds:0x5c461,ebx
   5c54b:	c7 05 5d c4 05 00 23 	mov    DWORD PTR ds:0x5c45d,0x23
   5c552:	00 00 00
   5c555:	e8 53 77 fc ff       	call   0x23cad
   5c55a:	c7 05 6c c5 05 00 00 	mov    DWORD PTR ds:0x5c56c,0x0
   5c561:	00 00 00
   5c564:	e8 00 ff ff ff       	call   0x5c469
   5c569:	c3                   	ret
