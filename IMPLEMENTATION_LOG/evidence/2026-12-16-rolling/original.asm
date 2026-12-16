; 0xbcc attract stages, stage pointer, circuits and circuit pointer 0d 0c 05 cc 0b 02 00 00 00 03 00 00 00 03 01 00 00 d1 0b
; RALLY.EXE SHA256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b base file offset 0x200
     b59:	3c 05                	cmp    al,0x5
     b5b:	75 6c                	jne    0xbc9
     b5d:	90                   	nop
     b5e:	90                   	nop
     b5f:	8b 1e cf 0b          	mov    bx,WORD PTR ds:0xbcf
     b63:	8a 07                	mov    al,BYTE PTR [bx]
     b65:	a2 f1 04             	mov    ds:0x4f1,al
     b68:	3c 0d                	cmp    al,0xd
     b6a:	75 35                	jne    0xba1
     b6c:	90                   	nop
     b6d:	90                   	nop
     b6e:	50                   	push   ax
     b6f:	53                   	push   bx
     b70:	8b 1e dd 0b          	mov    bx,WORD PTR ds:0xbdd
     b74:	66 8b 07             	mov    eax,DWORD PTR [bx]
     b77:	66 f7 d0             	not    eax
     b7a:	be 10 06             	mov    si,0x610
     b7d:	81 c6 c0 00          	add    si,0xc0
     b81:	66 89 44 07          	mov    DWORD PTR [si+0x7],eax
     b85:	66 c7 44 13 78 56 34 	mov    DWORD PTR [si+0x13],0x12345678
     b8c:	12
     b8d:	83 c3 04             	add    bx,0x4
     b90:	81 fb dd 0b          	cmp    bx,0xbdd
     b94:	7c 05                	jl     0xb9b
     b96:	90                   	nop
     b97:	90                   	nop
     b98:	bb d1 0b             	mov    bx,0xbd1
     b9b:	89 1e dd 0b          	mov    WORD PTR ds:0xbdd,bx
     b9f:	5b                   	pop    bx
     ba0:	58                   	pop    ax
     ba1:	3c 0c                	cmp    al,0xc
     ba3:	75 11                	jne    0xbb6
     ba5:	90                   	nop
     ba6:	90                   	nop
     ba7:	be 10 06             	mov    si,0x610
     baa:	81 c6 c0 00          	add    si,0xc0
     bae:	66 c7 44 0b 00 00 00 	mov    DWORD PTR [si+0xb],0x0
     bb5:	00
     bb6:	43                   	inc    bx
     bb7:	81 fb cf 0b          	cmp    bx,0xbcf
     bbb:	7c 05                	jl     0xbc2
     bbd:	90                   	nop
     bbe:	90                   	nop
     bbf:	bb cc 0b             	mov    bx,0xbcc
     bc2:	89 1e cf 0b          	mov    WORD PTR ds:0xbcf,bx
     bc6:	eb 01                	jmp    0xbc9
     bc8:	90                   	nop
     bc9:	66 61                	popad
     bcb:	c3                   	ret
     f25:	66 60                	pushad
     f27:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     f2b:	e8 46 fa             	call   0x974
     f2e:	e8 ee f9             	call   0x91f
     f31:	ba d6 05             	mov    dx,0x5d6
     f34:	e8 b4 fa             	call   0x9eb
     f37:	e8 c3 f9             	call   0x8fd
     f3a:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     f3f:	be 10 06             	mov    si,0x610
     f42:	81 c6 c0 00          	add    si,0xc0
     f46:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     f4d:	00
     f4e:	66 61                	popad
     f50:	c3                   	ret
; START/START.EXE SHA256 3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a base file offset 0x6e00
   24c38:	83 3d 93 06 01 00 01 	cmp    DWORD PTR ds:0x10693,0x1
   24c3f:	0f 84 c6 e5 ff ff    	je     0x2320b
   24c45:	e8 72 f5 ff ff       	call   0x241bc
   24c4a:	e8 e5 fc ff ff       	call   0x24934
   24c4f:	a1 7b 06 01 00       	mov    eax,ds:0x1067b
   24c54:	2b 05 dc 48 02 00    	sub    eax,DWORD PTR ds:0x248dc
   24c5a:	83 f8 00             	cmp    eax,0x0
   24c5d:	7f 19                	jg     0x24c78
   24c5f:	a1 77 06 01 00       	mov    eax,ds:0x10677
   24c64:	c7 05 a3 06 01 00 05 	mov    DWORD PTR ds:0x106a3,0x5
   24c6b:	00 00 00
   24c6e:	c7 05 8f 06 01 00 01 	mov    DWORD PTR ds:0x1068f,0x1
   24c75:	00 00 00
   24c78:	a3 7b 06 01 00       	mov    ds:0x1067b,eax
   24c7d:	83 3d 8f 06 01 00 00 	cmp    DWORD PTR ds:0x1068f,0x0
   24c84:	0f 85 e3 01 00 00    	jne    0x24e6d
   24cd4:	a1 77 06 01 00       	mov    eax,ds:0x10677
   24cd9:	a3 7b 06 01 00       	mov    ds:0x1067b,eax
   24d65:	a1 77 06 01 00       	mov    eax,ds:0x10677
   24d6a:	a3 7b 06 01 00       	mov    ds:0x1067b,eax
   24f54:	83 3d 8f 06 01 00 00 	cmp    DWORD PTR ds:0x1068f,0x0
   24f5b:	0f 84 7e 00 00 00    	je     0x24fdf
   24f61:	66 c7 05 3d 17 03 00 	mov    WORD PTR ds:0x3173d,0x0
   24f68:	00 00
   24f6a:	a1 dc 48 02 00       	mov    eax,ds:0x248dc
   24f6f:	29 05 7f 06 01 00    	sub    DWORD PTR ds:0x1067f,eax
   24f75:	83 3d 7f 06 01 00 00 	cmp    DWORD PTR ds:0x1067f,0x0
   24f7c:	7f 61                	jg     0x24fdf
   24f7e:	c7 05 7f 06 01 00 00 	mov    DWORD PTR ds:0x1067f,0x0
   24f85:	00 00 00
   24f88:	83 3d 97 06 01 00 02 	cmp    DWORD PTR ds:0x10697,0x2
   24f8f:	74 32                	je     0x24fc3
   24f91:	83 3d 97 06 01 00 01 	cmp    DWORD PTR ds:0x10697,0x1
   24f98:	74 14                	je     0x24fae
   24f9a:	c7 05 97 06 01 00 01 	mov    DWORD PTR ds:0x10697,0x1
   24fa1:	00 00 00
   24fa4:	c7 05 1c 3e 03 00 02 	mov    DWORD PTR ds:0x33e1c,0x2
   24fab:	00 00 00
   24fae:	83 3d 1c 3e 03 00 00 	cmp    DWORD PTR ds:0x33e1c,0x0
   24fb5:	75 0a                	jne    0x24fc1
   24fb7:	c7 05 97 06 01 00 02 	mov    DWORD PTR ds:0x10697,0x2
   24fbe:	00 00 00
   24fc1:	eb 1c                	jmp    0x24fdf
   24fc3:	bb 0d 48 03 00       	mov    ebx,0x3480d
   24fc8:	81 c3 c0 00 00 00    	add    ebx,0xc0
   24fce:	a1 a3 06 01 00       	mov    eax,ds:0x106a3
   24fd3:	89 43 0b             	mov    DWORD PTR [ebx+0xb],eax
   24fd6:	c7 43 0f fe ff ff ff 	mov    DWORD PTR [ebx+0xf],0xfffffffe
   24fdd:	eb 01                	jmp    0x24fe0
   24fdf:	c3                   	ret
   24fe0:	e8 29 f9 ff ff       	call   0x2490e
   24fe5:	c7 05 93 06 01 00 01 	mov    DWORD PTR ds:0x10693,0x1
   24fec:	00 00 00
   24fef:	c6 05 0a 32 03 00 01 	mov    BYTE PTR ds:0x3320a,0x1
   4fe62:	9c                   	pushf
   4fe63:	60                   	pusha
   4fe64:	06                   	push   es
   4fe65:	1e                   	push   ds
   4fe66:	07                   	pop    es
   4fe67:	fc                   	cld
   4fe68:	e8 6a 06 00 00       	call   0x504d7
   4fe6d:	07                   	pop    es
   4fe6e:	61                   	popa
   4fe6f:	9d                   	popf
   4fe70:	e9 c3 4d fd ff       	jmp    0x24c38
; ROLLING.EXE SHA256 dc9641c0929ada856063ff0be34acb9777292b53fca4f941a3c07198a13748c1 base file offset 0xde00
     4e1:	c6 05 05 05 01 00 00 	mov    BYTE PTR ds:0x10505,0x0
     4e8:	a2 fc 41 02 00       	mov    ds:0x241fc,al
     4ed:	0f b6 d8             	movzx  ebx,al
     4f0:	80 e3 7f             	and    bl,0x7f
     4f3:	24 80                	and    al,0x80
     4f5:	b4 80                	mov    ah,0x80
     4f7:	2a e0                	sub    ah,al
     4f9:	88 a3 e3 05 01 00    	mov    BYTE PTR [ebx+0x105e3],ah
     4ff:	b0 20                	mov    al,0x20
     501:	e6 20                	out    0x20,al
     503:	61                   	popa
     504:	cf                   	iret
   22cd6:	c6 05 05 05 01 00 00 	mov    BYTE PTR ds:0x10505,0x0
   22cdd:	a2 fc 41 02 00       	mov    ds:0x241fc,al
   22ce2:	0f b6 d8             	movzx  ebx,al
   22ce5:	80 e3 7f             	and    bl,0x7f
   22ce8:	24 80                	and    al,0x80
   22cea:	b4 80                	mov    ah,0x80
   22cec:	2a e0                	sub    ah,al
   22cee:	88 a3 e3 05 01 00    	mov    BYTE PTR [ebx+0x105e3],ah
   22cf4:	e8 83 ee ff ff       	call   0x21b7c
   246c5:	80 3d e3 9d 06 00 00 	cmp    BYTE PTR ds:0x69de3,0x0
   246cc:	75 8b                	jne    0x24659
   246ce:	b8 08 00 00 00       	mov    eax,0x8
   246d3:	83 f8 08             	cmp    eax,0x8
   246d6:	0f 85 f9 01 00 00    	jne    0x248d5
   246dc:	b9 08 00 00 00       	mov    ecx,0x8
   246e1:	be e4 f5 05 00       	mov    esi,0x5f5e4
   246e6:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x0
   246ed:	00
   246ee:	72 08                	jb     0x246f8
   246f0:	81 c6 48 01 00 00    	add    esi,0x148
   246f6:	e2 ee                	loop   0x246e6
   246f8:	8b 86 e4 00 00 00    	mov    eax,DWORD PTR [esi+0xe4]
   246fe:	8b 9e d4 00 00 00    	mov    ebx,DWORD PTR [esi+0xd4]
   24704:	8b fe                	mov    edi,esi
   24706:	83 f8 ff             	cmp    eax,0xffffffff
   24709:	74 3d                	je     0x24748
   2470b:	b9 08 00 00 00       	mov    ecx,0x8
   24710:	be e4 f5 05 00       	mov    esi,0x5f5e4
   24715:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x0
   2471c:	00
   2471d:	72 21                	jb     0x24740
   2471f:	3b 9e d4 00 00 00    	cmp    ebx,DWORD PTR [esi+0xd4]
   24725:	75 19                	jne    0x24740
   24727:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   2472e:	74 10                	je     0x24740
   24730:	3b 86 e4 00 00 00    	cmp    eax,DWORD PTR [esi+0xe4]
   24736:	7c 10                	jl     0x24748
   24738:	ff 8e d4 00 00 00    	dec    DWORD PTR [esi+0xd4]
   2473e:	eb 08                	jmp    0x24748
   24740:	81 c6 48 01 00 00    	add    esi,0x148
   24746:	e2 cd                	loop   0x24715
   24748:	bb e4 f5 05 00       	mov    ebx,0x5f5e4
   2474d:	b9 08 00 00 00       	mov    ecx,0x8
   24752:	bd 64 00 00 00       	mov    ebp,0x64
   24757:	83 bb e4 00 00 00 ff 	cmp    DWORD PTR [ebx+0xe4],0xffffffff
   2475e:	74 1f                	je     0x2477f
   24760:	8b 83 e4 00 00 00    	mov    eax,DWORD PTR [ebx+0xe4]
   24766:	6b c0 0a             	imul   eax,eax,0xa
   24769:	c7 43 24 64 00 00 00 	mov    DWORD PTR [ebx+0x24],0x64
   24770:	29 43 24             	sub    DWORD PTR [ebx+0x24],eax
   24773:	66 c7 83 a2 00 00 00 	mov    WORD PTR [ebx+0xa2],0x0
   2477a:	00 00
   2477c:	83 ed 0a             	sub    ebp,0xa
   2477f:	81 c3 48 01 00 00    	add    ebx,0x148
   24785:	e2 d0                	loop   0x24757
   24787:	be b8 c2 06 00       	mov    esi,0x6c2b8
   2478c:	b9 08 00 00 00       	mov    ecx,0x8
   24791:	8b 1e                	mov    ebx,DWORD PTR [esi]
   24793:	83 bb e4 00 00 00 ff 	cmp    DWORD PTR [ebx+0xe4],0xffffffff
   2479a:	75 19                	jne    0x247b5
   2479c:	c7 83 d4 00 00 00 00 	mov    DWORD PTR [ebx+0xd4],0x0
   247a3:	00 00 00
   247a6:	89 6b 24             	mov    DWORD PTR [ebx+0x24],ebp
   247a9:	66 c7 83 a2 00 00 00 	mov    WORD PTR [ebx+0xa2],0x0
   247b0:	00 00
   247b2:	83 ed 0a             	sub    ebp,0xa
   247b5:	83 c6 08             	add    esi,0x8
   247b8:	e2 d7                	loop   0x24791
   247ba:	66 c7 05 c2 94 06 00 	mov    WORD PTR ds:0x694c2,0x0
   247c1:	00 00
   247c3:	e8 0e 7a 03 00       	call   0x5c1d6
   247c8:	66 c7 05 c2 94 06 00 	mov    WORD PTR ds:0x694c2,0x1
   247cf:	01 00
   247d1:	bf 00 00 0a 00       	mov    edi,0xa0000
   247d6:	2b 3d 55 01 01 00    	sub    edi,DWORD PTR ds:0x10155
   247dc:	81 c7 00 fa 00 00    	add    edi,0xfa00
   50024:	be e4 f5 05 00       	mov    esi,0x5f5e4
   50029:	b9 08 00 00 00       	mov    ecx,0x8
   5002e:	51                   	push   ecx
   5002f:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
   50032:	89 06                	mov    DWORD PTR [esi],eax
   50034:	8b 46 28             	mov    eax,DWORD PTR [esi+0x28]
   50037:	89 46 04             	mov    DWORD PTR [esi+0x4],eax
   5003a:	8b 46 44             	mov    eax,DWORD PTR [esi+0x44]
   5003d:	89 46 08             	mov    DWORD PTR [esi+0x8],eax
   50040:	8b 46 48             	mov    eax,DWORD PTR [esi+0x48]
   50043:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
   50046:	8b 86 cc 00 00 00    	mov    eax,DWORD PTR [esi+0xcc]
   5004c:	25 ff ff ff 0f       	and    eax,0xfffffff
   50051:	0f ba e0 00          	bt     eax,0x0
   50055:	0f 83 c1 00 00 00    	jae    0x5011c
   5005b:	0f ba e0 01          	bt     eax,0x1
   5005f:	0f 83 b7 00 00 00    	jae    0x5011c
   50065:	83 3d f8 19 03 00 00 	cmp    DWORD PTR ds:0x319f8,0x0
   5006c:	75 23                	jne    0x50091
   5006e:	66 83 3d 61 10 03 00 	cmp    WORD PTR ds:0x31061,0x0
   50075:	00
   50076:	75 19                	jne    0x50091
   50078:	0f b6 1d fc 41 02 00 	movzx  ebx,BYTE PTR ds:0x241fc
   5007f:	0f ba e3 07          	bt     ebx,0x7
   50083:	73 0c                	jae    0x50091
   50085:	81 3d e0 7f 07 00 ac 	cmp    DWORD PTR ds:0x77fe0,0xdac
   5008c:	0d 00 00
   5008f:	7c 1c                	jl     0x500ad
   50091:	80 3d ac 00 06 00 00 	cmp    BYTE PTR ds:0x600ac,0x0
   50098:	75 13                	jne    0x500ad
   5009a:	c6 05 ac 00 06 00 01 	mov    BYTE PTR ds:0x600ac,0x1
   500a1:	66 c7 05 c2 94 06 00 	mov    WORD PTR ds:0x694c2,0x2
   500a8:	02 00
   500aa:	eb 01                	jmp    0x500ad
   51a32:	a1 7a 84 07 00       	mov    eax,ds:0x7847a
   51a37:	2d 82 84 07 00       	sub    eax,0x78482
   51a3c:	99                   	cdq
   51a3d:	bb 0e 00 00 00       	mov    ebx,0xe
   51a42:	f7 fb                	idiv   ebx
   51a44:	6b c0 40             	imul   eax,eax,0x40
   51a47:	39 46 24             	cmp    DWORD PTR [esi+0x24],eax
   51a4a:	0f 8c 80 00 00 00    	jl     0x51ad0
   51a50:	0f ba e5 01          	bt     ebp,0x1
   51a54:	73 05                	jae    0x51a5b
   51a56:	e8 59 21 fd ff       	call   0x23bb4
   51a5b:	c7 86 10 01 00 00 ff 	mov    DWORD PTR [esi+0x110],0xffffffff
   51a62:	ff ff ff
   51a65:	66 ff 86 a2 00 00 00 	inc    WORD PTR [esi+0xa2]
   51a6c:	29 46 24             	sub    DWORD PTR [esi+0x24],eax
   594c4:	66 83 3d c2 94 06 00 	cmp    WORD PTR ds:0x694c2,0x0
   594cb:	00
   594cc:	75 01                	jne    0x594cf
   594ce:	c3                   	ret
   594cf:	8b 1d 00 42 02 00    	mov    ebx,DWORD PTR ds:0x24200
   594d5:	01 1d 52 93 06 00    	add    DWORD PTR ds:0x69352,ebx
   594db:	83 3d 52 93 06 00 14 	cmp    DWORD PTR ds:0x69352,0x14
   594e2:	7c ea                	jl     0x594ce
   594e4:	83 3d 52 93 06 00 64 	cmp    DWORD PTR ds:0x69352,0x64
   594eb:	7c 0b                	jl     0x594f8
   594ed:	e8 d3 b1 fc ff       	call   0x246c5
   594f2:	e8 3b 07 00 00       	call   0x59c32
   594f7:	c3                   	ret
   59b48:	81 3d 70 0f 04 00 00 	cmp    DWORD PTR ds:0x40f70,0x20000
   59b4f:	00 02 00
   59b52:	0f 8f d9 00 00 00    	jg     0x59c31
   59b58:	83 3d 4e 93 06 00 ba 	cmp    DWORD PTR ds:0x6934e,0xffffffba
   59b5f:	0f 8e cc 00 00 00    	jle    0x59c31
   59b65:	a1 00 42 02 00       	mov    eax,ds:0x24200
   59b6a:	29 05 4e 93 06 00    	sub    DWORD PTR ds:0x6934e,eax
   59b70:	83 3d 4e 93 06 00 00 	cmp    DWORD PTR ds:0x6934e,0x0
   59b77:	7f 28                	jg     0x59ba1
   59b79:	a1 cd a0 05 00       	mov    eax,ds:0x5a0cd
   59b7e:	c7 00 ff 9f 06 00    	mov    DWORD PTR [eax],0x69fff
   59b84:	83 c0 04             	add    eax,0x4
   59b87:	a3 cd a0 05 00       	mov    ds:0x5a0cd,eax
   59b8c:	80 3d 17 3d 03 00 00 	cmp    BYTE PTR ds:0x33d17,0x0
   59b93:	74 07                	je     0x59b9c
   59b95:	c6 05 17 3d 03 00 01 	mov    BYTE PTR ds:0x33d17,0x1
   59b9c:	e9 90 00 00 00       	jmp    0x59c31
   645d0:	83 3d c0 46 07 00 00 	cmp    DWORD PTR ds:0x746c0,0x0
   645d7:	75 0f                	jne    0x645e8
   645d9:	e8 46 f1 fb ff       	call   0x23724
   645de:	c7 05 e0 7f 07 00 00 	mov    DWORD PTR ds:0x77fe0,0x0
   645e5:	00 00 00
   645e8:	e8 d7 4e ff ff       	call   0x594c4
   645ed:	81 3d 70 0f 04 00 00 	cmp    DWORD PTR ds:0x40f70,0x140000
   645f4:	00 14 00
   645f7:	7f 05                	jg     0x645fe
   645f9:	e8 57 56 ff ff       	call   0x59c55
   645fe:	83 3d c0 46 07 00 02 	cmp    DWORD PTR ds:0x746c0,0x2
   64605:	7c 05                	jl     0x6460c
   64607:	e8 cd 50 fe ff       	call   0x496d9
   6460c:	83 3d ec 9e 06 00 01 	cmp    DWORD PTR ds:0x69eec,0x1
   64613:	74 64                	je     0x64679
   64615:	e8 bc 7b ff ff       	call   0x5c1d6
   6461a:	e8 05 ba fe ff       	call   0x50024
   6461f:	e8 04 ea fe ff       	call   0x53028
   64624:	e8 9b c5 fc ff       	call   0x30bc4
   64629:	e8 e7 ea fe ff       	call   0x53115
   6462e:	e8 2d c3 fc ff       	call   0x30960
   64633:	e8 b6 7e ff ff       	call   0x5c4ee
   64638:	e8 c7 1e ff ff       	call   0x56504
   6463d:	e8 d0 d7 fe ff       	call   0x51e12
   64642:	e8 ab 88 fe ff       	call   0x4cef2
   64647:	e8 66 7b fe ff       	call   0x4c1b2
   6464c:	e8 53 01 00 00       	call   0x647a4
   64651:	e8 15 eb fe ff       	call   0x5316b
   64656:	e8 4d 32 00 00       	call   0x678a8
   6465b:	e8 84 eb fd ff       	call   0x431e4
   64660:	e8 df 49 ff ff       	call   0x59044
   64665:	e8 87 f6 ff ff       	call   0x63cf1
   6466a:	e8 81 58 ff ff       	call   0x59ef0
   6466f:	e8 d4 54 ff ff       	call   0x59b48
   64674:	e8 6d 74 ff ff       	call   0x5bae6
   64679:	e8 f6 b7 fc ff       	call   0x2fe74
   6467e:	c6 05 e3 4b 07 00 7c 	mov    BYTE PTR ds:0x74be3,0x7c
   64685:	e8 10 05 00 00       	call   0x64b9a
   6468a:	e8 21 ee fe ff       	call   0x534b0
   6468f:	e8 ac 13 fe ff       	call   0x45a40
   64694:	c6 05 e3 4b 07 00 7f 	mov    BYTE PTR ds:0x74be3,0x7f
   6469b:	e8 fa 04 00 00       	call   0x64b9a
   646a0:	e8 27 00 00 00       	call   0x646cc
   646a5:	e8 07 fb fb ff       	call   0x241b1
   646aa:	e8 a9 e8 fe ff       	call   0x52f58
   646af:	e8 87 f0 fb ff       	call   0x2373b
   646b4:	be e4 f5 05 00       	mov    esi,0x5f5e4
   646b9:	ff 05 c0 46 07 00    	inc    DWORD PTR ds:0x746c0
   646bf:	c3                   	ret
; MAP/LEVEL02.MAP bytes 4062 SHA256 3617af2ad74350e09edbc4ebf9f041eb8cf42aeb3e72c9f6bb73bc2e9ff59aa5
; MUSIC/TRACK03.WAV bytes 53510396 SHA256 d9ea3d0d8c41855cb1f7ed44b35936cd6939d28f07d62064b03acb49e324ec3c
; MAP/LEVEL03.MAP bytes 3698 SHA256 f533172c3cff663072a303d3eb7fc06094c214b8146aa251c13d5cf342196707
; MUSIC/TRACK04.WAV bytes 52802444 SHA256 d746c0267186fb00192028d20b993c131adc01e2ed0efd9f40390e316308dd8f
; MAP/LEVEL13.MAP bytes 3670 SHA256 e190ad493f882fbbe998a44ad1216c33e8b648c7535a81cd54c19df3e88265f7
; MUSIC/TRACK06.WAV bytes 53987852 SHA256 267c15433b1b9389b2354fce391d34ef01e9c991952f111c0f45f32775e6626d
