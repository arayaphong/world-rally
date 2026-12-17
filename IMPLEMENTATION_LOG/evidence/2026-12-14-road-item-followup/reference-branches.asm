# ROAD.EXE SHA-256 3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a
# Addresses are offsets within LE object 1.
# Direct little-endian address operands for 0x52f0d: 0x52924, 0x52dfd, 0x52e0b
# Direct little-endian address operands for 0x6806c: 0x498a2, 0x49fe8, 0x4cd1b, 0x5c35f
# Direct little-endian address operands for 0x5ca6c: 0x30e58, 0x5befc, 0x5c481, 0x5c488
# Bonus table indices 16..20: 2 2 1 2 5
00030e4d <.data+0x30e4d>:
   30e4d:	83 3d ce 0f 03 00 40 	cmp    DWORD PTR ds:0x30fce,0x40
   30e54:	7c 2d                	jl     0x30e83
   30e56:	ff 0d 6c ca 05 00    	dec    DWORD PTR ds:0x5ca6c
   30e5c:	83 2d ce 0f 03 00 40 	sub    DWORD PTR ds:0x30fce,0x40
   30e63:	83 05 f2 84 06 00 0e 	add    DWORD PTR ds:0x684f2,0xe
0004cc8d <.data+0x4cc8d>:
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
   4cd27:	eb 2b                	jmp    0x4cd54
0004c5ce <.data+0x4c5ce>:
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
00051e5f <.data+0x51e5f>:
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
0005291a <.data+0x5291a>:
   5291a:	c6 05 c0 a0 04 00 08 	mov    BYTE PTR ds:0x4a0c0,0x8
   52921:	66 c7 05 0d 2f 05 00 	mov    WORD PTR ds:0x52f0d,0x0
   52928:	00 00
   5292a:	66 c7 05 4c 29 05 00 	mov    WORD PTR ds:0x5294c,0xffff
   52931:	ff ff
   52933:	66 c7 05 4e 29 05 00 	mov    WORD PTR ds:0x5294e,0xffff
   5293a:	ff ff
   5293c:	c7 05 90 31 05 00 94 	mov    DWORD PTR ds:0x53190,0x53194
   52943:	31 05 00
   52946:	e8 09 00 00 00       	call   0x52954
   5294b:	c3                   	ret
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
00052dfa <.data+0x52dfa>:
   52dfa:	66 83 3d 0d 2f 05 00 	cmp    WORD PTR ds:0x52f0d,0x4
   52e01:	04
   52e02:	0f 8d 03 01 00 00    	jge    0x52f0b
   52e08:	66 ff 05 0d 2f 05 00 	inc    WORD PTR ds:0x52f0d
   52e0f:	b9 07 00 00 00       	mov    ecx,0x7
   52e14:	c7 05 0f 2f 05 00 13 	mov    DWORD PTR ds:0x52f0f,0x52f13
   52e1b:	2f 05 00
   52e1e:	60                   	pusha
00056990 <.data+0x56990>:
   56990:	83 7e 14 ff          	cmp    DWORD PTR [esi+0x14],0xffffffff
   56994:	75 05                	jne    0x5699b
   56996:	01 6e 06             	add    DWORD PTR [esi+0x6],ebp
   56999:	eb 28                	jmp    0x569c3
   5699b:	8b 5e 14             	mov    ebx,DWORD PTR [esi+0x14]
   5699e:	8b 5b 24             	mov    ebx,DWORD PTR [ebx+0x24]
   569a1:	2b 5e 18             	sub    ebx,DWORD PTR [esi+0x18]
   569a4:	83 fb 00             	cmp    ebx,0x0
   569a7:	7d 17                	jge    0x569c0
   569a9:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   569ae:	2d fe 84 06 00       	sub    eax,0x684fe
   569b3:	c1 e8 06             	shr    eax,0x6
   569b6:	99                   	cdq
   569b7:	b9 0e 00 00 00       	mov    ecx,0xe
   569bc:	f7 f9                	idiv   ecx
   569be:	03 d8                	add    ebx,eax
   569c0:	89 5e 06             	mov    DWORD PTR [esi+0x6],ebx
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
00056b6f <.data+0x56b6f>:
   56b6f:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   56b74:	2d fe 84 06 00       	sub    eax,0x684fe
   56b79:	bb 0e 00 00 00       	mov    ebx,0xe
   56b7e:	99                   	cdq
   56b7f:	f7 fb                	idiv   ebx
   56b81:	6b c0 40             	imul   eax,eax,0x40
   56b84:	39 46 06             	cmp    DWORD PTR [esi+0x6],eax
   56b87:	7c 03                	jl     0x56b8c
   56b89:	29 46 06             	sub    DWORD PTR [esi+0x6],eax
   56b8c:	83 7e 06 00          	cmp    DWORD PTR [esi+0x6],0x0
   56b90:	7d 03                	jge    0x56b95
   56b92:	01 46 06             	add    DWORD PTR [esi+0x6],eax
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
	...
   5c469:	a1 da 93 05 00       	mov    eax,ds:0x593da
   5c46e:	f7 d0                	not    eax
   5c470:	0f b6 dc             	movzx  ebx,ah
   5c473:	6b db 05             	imul   ebx,ebx,0x5
   5c476:	02 d8                	add    bl,al
   5c478:	8b 1c 9d 70 ca 05 00 	mov    ebx,DWORD PTR [ebx*4+0x5ca70]
   5c47f:	89 1d 6c ca 05 00    	mov    DWORD PTR ds:0x5ca6c,ebx
   5c485:	c3                   	ret
0005c53d <.data+0x5c53d>:
   5c53d:	0f b6 01             	movzx  eax,BYTE PTR [ecx]
   5c540:	a3 65 c4 05 00       	mov    ds:0x5c465,eax
   5c545:	89 1d 61 c4 05 00    	mov    DWORD PTR ds:0x5c461,ebx
   5c54b:	c7 05 5d c4 05 00 23 	mov    DWORD PTR ds:0x5c45d,0x23
   5c552:	00 00 00
   5c555:	e8 53 77 fc ff       	call   0x23cad
   5c55a:	c7 05 6c c5 05 00 00 	mov    DWORD PTR ds:0x5c56c,0x0
   5c561:	00 00 00
   5c564:	e8 00 ff ff ff       	call   0x5c469
