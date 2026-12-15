; ROAD.EXE SHA256 3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a
; LE object 1
   23bb4:	50                   	push   eax
   23bb5:	66 83 be a2 00 00 00 	cmp    WORD PTR [esi+0xa2],0x0
   23bbc:	00
   23bbd:	74 3d                	je     0x23bfc
   23bbf:	0f b7 05 4e 95 06 00 	movzx  eax,WORD PTR ds:0x6954e
   23bc6:	66 39 86 a2 00 00 00 	cmp    WORD PTR [esi+0xa2],ax
   23bcd:	74 2d                	je     0x23bfc
   23bcf:	b8 23 00 00 00       	mov    eax,0x23
   23bd4:	66 89 86 34 01 00 00 	mov    WORD PTR [esi+0x134],ax
   23bdb:	b8 ac 01 00 00       	mov    eax,0x1ac
   23be0:	66 89 86 36 01 00 00 	mov    WORD PTR [esi+0x136],ax
   23be7:	b8 00 00 00 00       	mov    eax,0x0
   23bec:	66 89 86 38 01 00 00 	mov    WORD PTR [esi+0x138],ax
   23bf3:	66 c7 86 3a 01 00 00 	mov    WORD PTR [esi+0x13a],0x1c
   23bfa:	1c 00
   23bfc:	58                   	pop    eax
   23bfd:	c3                   	ret
   51ac6:	a1 f6 84 07 00       	mov    eax,ds:0x784f6
   51acb:	2d fe 84 07 00       	sub    eax,0x784fe
   51ad0:	99                   	cdq
   51ad1:	bb 0e 00 00 00       	mov    ebx,0xe
   51ad6:	f7 fb                	idiv   ebx
   51ad8:	6b c0 40             	imul   eax,eax,0x40
   51adb:	39 46 24             	cmp    DWORD PTR [esi+0x24],eax
   51ade:	0f 8c 80 00 00 00    	jl     0x51b64
   51ae4:	0f ba e5 01          	bt     ebp,0x1
   51ae8:	73 05                	jae    0x51aef
   51aea:	e8 c5 20 fd ff       	call   0x23bb4
   51aef:	c7 86 10 01 00 00 ff 	mov    DWORD PTR [esi+0x110],0xffffffff
   51af6:	ff ff ff
   51af9:	66 ff 86 a2 00 00 00 	inc    WORD PTR [esi+0xa2]
   51b00:	29 46 24             	sub    DWORD PTR [esi+0x24],eax
   51b03:	8b 86 d8 00 00 00    	mov    eax,DWORD PTR [esi+0xd8]
   51b09:	83 be e0 00 00 00 00 	cmp    DWORD PTR [esi+0xe0],0x0
   51b10:	74 08                	je     0x51b1a
   51b12:	39 86 e0 00 00 00    	cmp    DWORD PTR [esi+0xe0],eax
   51b18:	7e 20                	jle    0x51b3a
   51b1a:	66 83 be a2 00 00 00 	cmp    WORD PTR [esi+0xa2],0x1
   51b21:	01
   51b22:	74 16                	je     0x51b3a
   51b24:	0f ba e5 01          	bt     ebp,0x1
   51b28:	73 0a                	jae    0x51b34
   51b2a:	c7 05 c5 9d 05 00 5e 	mov    DWORD PTR ds:0x59dc5,0x15e
   51b31:	01 00 00
   51b34:	89 86 e0 00 00 00    	mov    DWORD PTR [esi+0xe0],eax
   51b3a:	c7 86 d8 00 00 00 00 	mov    DWORD PTR [esi+0xd8],0x0
   51b41:	00 00 00
   51b44:	0f ba e5 01          	bt     ebp,0x1
   51b48:	73 1a                	jae    0x51b64
   51b4a:	0f b7 1d 4e 95 06 00 	movzx  ebx,WORD PTR ds:0x6954e
   51b51:	66 39 9e a2 00 00 00 	cmp    WORD PTR [esi+0xa2],bx
   51b58:	75 0a                	jne    0x51b64
   51b5a:	c7 05 6a 26 06 00 8c 	mov    DWORD PTR ds:0x6266a,0x8c
   51b61:	00 00 00
   51b64:	66 83 3d 52 95 06 00 	cmp    WORD PTR ds:0x69552,0x2
   51b6b:	02
   51b6c:	74 10                	je     0x51b7e
   51b6e:	0f b7 1d 4e 95 06 00 	movzx  ebx,WORD PTR ds:0x6954e
   51b75:	66 39 9e a2 00 00 00 	cmp    WORD PTR [esi+0xa2],bx
   51b7c:	7f 22                	jg     0x51ba0
   51b7e:	66 83 be a2 00 00 00 	cmp    WORD PTR [esi+0xa2],0x0
   51b85:	00
   51b86:	74 41                	je     0x51bc9
   51b88:	a1 00 42 02 00       	mov    eax,ds:0x24200
   51b8d:	01 86 d4 00 00 00    	add    DWORD PTR [esi+0xd4],eax
   51b93:	a1 00 42 02 00       	mov    eax,ds:0x24200
   51b98:	01 86 d8 00 00 00    	add    DWORD PTR [esi+0xd8],eax
   51b9e:	eb 29                	jmp    0x51bc9
   51ba0:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   51ba7:	75 20                	jne    0x51bc9
   51ba9:	bb 64 c3 06 00       	mov    ebx,0x6c364
   51bae:	b9 08 00 00 00       	mov    ecx,0x8
   51bb3:	3b 33                	cmp    esi,DWORD PTR [ebx]
   51bb5:	74 05                	je     0x51bbc
   51bb7:	83 c3 08             	add    ebx,0x8
   51bba:	e2 f7                	loop   0x51bb3
   51bbc:	b8 08 00 00 00       	mov    eax,0x8
   51bc1:	2b c1                	sub    eax,ecx
   51bc3:	89 86 e4 00 00 00    	mov    DWORD PTR [esi+0xe4],eax
   59f84:	be 98 f6 05 00       	mov    esi,0x5f698
   59f89:	b9 08 00 00 00       	mov    ecx,0x8
   59f8e:	66 8b 2d 4e 95 06 00 	mov    bp,WORD PTR ds:0x6954e
   59f95:	33 db                	xor    ebx,ebx
   59f97:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   59f9e:	74 14                	je     0x59fb4
   59fa0:	43                   	inc    ebx
   59fa1:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   59fa8:	01
   59fa9:	73 09                	jae    0x59fb4
   59fab:	66 c7 05 50 95 06 00 	mov    WORD PTR ds:0x69550,0x1
   59fb2:	01 00
   59fb4:	81 c6 48 01 00 00    	add    esi,0x148
   59fba:	49                   	dec    ecx
   59fbb:	75 da                	jne    0x59f97
   59fbd:	83 fb 03             	cmp    ebx,0x3
   59fc0:	7c 28                	jl     0x59fea
   59fc2:	81 3d 5c 80 07 00 10 	cmp    DWORD PTR ds:0x7805c,0xa410
   59fc9:	a4 00 00
   59fcc:	7c 09                	jl     0x59fd7
   59fce:	66 c7 05 52 95 06 00 	mov    WORD PTR ds:0x69552,0x2
   59fd5:	02 00
   59fd7:	66 83 3d 50 95 06 00 	cmp    WORD PTR ds:0x69550,0x1
   59fde:	01
   59fdf:	75 09                	jne    0x59fea
   59fe1:	66 c7 05 52 95 06 00 	mov    WORD PTR ds:0x69552,0x1
   59fe8:	01 00
   59fea:	66 83 3d 52 95 06 00 	cmp    WORD PTR ds:0x69552,0x2
   59ff1:	02
   59ff2:	74 66                	je     0x5a05a
   59ff4:	66 83 3d 50 95 06 00 	cmp    WORD PTR ds:0x69550,0x0
   59ffb:	00
   59ffc:	74 7e                	je     0x5a07c
   59ffe:	90                   	nop
   59fff:	90                   	nop
   5a000:	90                   	nop
   5a001:	90                   	nop
   5a002:	b9 08 00 00 00       	mov    ecx,0x8
   5a007:	be 98 f6 05 00       	mov    esi,0x5f698
   5a00c:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   5a013:	01
   5a014:	72 08                	jb     0x5a01e
   5a016:	81 c6 48 01 00 00    	add    esi,0x148
   5a01c:	e2 ee                	loop   0x5a00c
   5a01e:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   5a025:	74 55                	je     0x5a07c
   5a027:	83 be e4 00 00 00 03 	cmp    DWORD PTR [esi+0xe4],0x3
   5a02e:	7d 2a                	jge    0x5a05a
   5a030:	ff 05 7d a0 06 00    	inc    DWORD PTR ds:0x6a07d
   5a036:	a1 89 a1 05 00       	mov    eax,ds:0x5a189
   5a03b:	c7 00 e2 a0 06 00    	mov    DWORD PTR [eax],0x6a0e2
   5a041:	83 be e4 00 00 00 00 	cmp    DWORD PTR [esi+0xe4],0x0
   5a048:	74 06                	je     0x5a050
   5a04a:	c7 00 f1 a0 06 00    	mov    DWORD PTR [eax],0x6a0f1
   5a050:	83 c0 04             	add    eax,0x4
   5a053:	a3 89 a1 05 00       	mov    ds:0x5a189,eax
   5a058:	eb 22                	jmp    0x5a07c
   5a05a:	80 3d 77 9e 06 00 00 	cmp    BYTE PTR ds:0x69e77,0x0
   5a061:	75 19                	jne    0x5a07c
   5a063:	ff 05 81 a0 06 00    	inc    DWORD PTR ds:0x6a081
   5a069:	a1 89 a1 05 00       	mov    eax,ds:0x5a189
   5a06e:	c7 00 02 a1 06 00    	mov    DWORD PTR [eax],0x6a102
   5a074:	83 c0 04             	add    eax,0x4
   5a077:	a3 89 a1 05 00       	mov    ds:0x5a189,eax
   5a07c:	c3                   	ret
   64696:	e8 3d ba fe ff       	call   0x500d8
   6469b:	e8 1c ea fe ff       	call   0x530bc
   646a0:	e8 6f c5 fc ff       	call   0x30c14
   646a5:	e8 ff ea fe ff       	call   0x531a9
   646aa:	e8 01 c3 fc ff       	call   0x309b0
   646af:	e8 e6 7e ff ff       	call   0x5c59a
   646b4:	e8 db 1e ff ff       	call   0x56594
   646b9:	e8 e8 d7 fe ff       	call   0x51ea6
   646be:	e8 e3 88 fe ff       	call   0x4cfa6
   646c3:	e8 a6 7b fe ff       	call   0x4c26e
   646c8:	e8 53 01 00 00       	call   0x64820
   646cd:	e8 2d eb fe ff       	call   0x531ff
   646d2:	e8 4d 32 00 00       	call   0x67924
   646d7:	e8 58 eb fd ff       	call   0x43234
   646dc:	e8 f3 49 ff ff       	call   0x590d4
   646e1:	e8 b7 f6 ff ff       	call   0x63d9d
   646e6:	e8 99 58 ff ff       	call   0x59f84
