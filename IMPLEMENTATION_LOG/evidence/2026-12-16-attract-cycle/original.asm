; 0xbcc attract stages, stage pointer, circuits and circuit pointer 0d 0c 05 cc 0b 02 00 00 00 03 00 00 00 03 01 00 00 d1 0b
; RALLY.EXE SHA256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b base file offset 0x200
     aa7:	66 60                	pushad
     aa9:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     aad:	e8 c4 fe             	call   0x974
     ab0:	e8 6c fe             	call   0x91f
     ab3:	ba 13 05             	mov    dx,0x513
     ab6:	e8 32 ff             	call   0x9eb
     ab9:	e8 41 fe             	call   0x8fd
     abc:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     ac1:	be 10 06             	mov    si,0x610
     ac4:	81 c6 c0 00          	add    si,0xc0
     ac8:	66 83 7c 0b 00       	cmp    DWORD PTR [si+0xb],0x0
     acd:	75 0d                	jne    0xadc
     acf:	90                   	nop
     ad0:	90                   	nop
     ad1:	66 c7 44 0b 00 00 00 	mov    DWORD PTR [si+0xb],0x0
     ad8:	00
     ad9:	eb 1a                	jmp    0xaf5
     adb:	90                   	nop
     adc:	66 83 7c 0b 01       	cmp    DWORD PTR [si+0xb],0x1
     ae1:	75 0d                	jne    0xaf0
     ae3:	90                   	nop
     ae4:	90                   	nop
     ae5:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     aec:	00
     aed:	eb 06                	jmp    0xaf5
     aef:	90                   	nop
     af0:	c6 06 f1 04 ff       	mov    BYTE PTR ds:0x4f1,0xff
     af5:	66 61                	popad
     af7:	c3                   	ret
     af8:	66 60                	pushad
     afa:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     afe:	e8 73 fe             	call   0x974
     b01:	e8 1b fe             	call   0x91f
     b04:	ba 21 05             	mov    dx,0x521
     b07:	e8 e1 fe             	call   0x9eb
     b0a:	e8 f0 fd             	call   0x8fd
     b0d:	bb 18 00             	mov    bx,0x18
     b10:	b1 03                	mov    cl,0x3
     b12:	d3 e3                	shl    bx,cl
     b14:	81 c3 10 06          	add    bx,0x610
     b18:	66 8b 47 0b          	mov    eax,DWORD PTR [bx+0xb]
     b1c:	a2 f1 04             	mov    ds:0x4f1,al
     b1f:	3c 02                	cmp    al,0x2
     b21:	75 14                	jne    0xb37
     b23:	90                   	nop
     b24:	90                   	nop
     b25:	be 10 06             	mov    si,0x610
     b28:	81 c6 c0 00          	add    si,0xc0
     b2c:	66 c7 44 0b 00 00 00 	mov    DWORD PTR [si+0xb],0x0
     b33:	00
     b34:	e9 92 00             	jmp    0xbc9
     b37:	3c 0c                	cmp    al,0xc
     b39:	75 1e                	jne    0xb59
     b3b:	90                   	nop
     b3c:	90                   	nop
     b3d:	bb cc 0b             	mov    bx,0xbcc
     b40:	83 c3 02             	add    bx,0x2
     b43:	89 1e cf 0b          	mov    WORD PTR ds:0xbcf,bx
     b47:	be 10 06             	mov    si,0x610
     b4a:	81 c6 c0 00          	add    si,0xc0
     b4e:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     b55:	00
     b56:	eb 71                	jmp    0xbc9
     b58:	90                   	nop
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
     ef9:	66 60                	pushad
     efb:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     eff:	e8 72 fa             	call   0x974
     f02:	e8 1a fa             	call   0x91f
     f05:	ba c2 05             	mov    dx,0x5c2
     f08:	e8 e0 fa             	call   0x9eb
     f0b:	e8 ef f9             	call   0x8fd
     f0e:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     f13:	be 10 06             	mov    si,0x610
     f16:	81 c6 c0 00          	add    si,0xc0
     f1a:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     f21:	00
     f22:	66 61                	popad
     f24:	c3                   	ret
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
   24a14:	e8 cf fe ff ff       	call   0x248e8
   24a19:	c6 05 1f 00 01 00 00 	mov    BYTE PTR ds:0x1001f,0x0
   24a20:	b8 c8 19 01 00       	mov    eax,0x119c8
   24a25:	a3 44 0d 01 00       	mov    ds:0x10d44,eax
   24a2a:	c7 05 9d 98 04 00 00 	mov    DWORD PTR ds:0x4989d,0x0
   24a31:	00 00 00
   24a34:	be 0d 00 01 00       	mov    esi,0x1000d
   24a39:	bf 72 97 04 00       	mov    edi,0x49772
   24a3e:	8b 0d 1b 00 01 00    	mov    ecx,DWORD PTR ds:0x1001b
   24a44:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   24a46:	a1 51 08 01 00       	mov    eax,ds:0x10851
   24a4b:	05 00 00 20 00       	add    eax,0x200000
   24a50:	a3 2e 00 01 00       	mov    ds:0x1002e,eax
   24a55:	a1 51 08 01 00       	mov    eax,ds:0x10851
   24a5a:	a3 41 00 01 00       	mov    ds:0x10041,eax
   24a5f:	ba 45 00 01 00       	mov    edx,0x10045
   24a64:	e8 59 be fd ff       	call   0x8c2
   24a69:	e8 c5 be fd ff       	call   0x933
   24a6e:	8b c8                	mov    ecx,eax
   24a70:	8b 15 41 00 01 00    	mov    edx,DWORD PTR ds:0x10041
   24a76:	89 15 73 00 01 00    	mov    DWORD PTR ds:0x10073,edx
   24a7c:	e8 f3 be fd ff       	call   0x974
   24a81:	01 05 41 00 01 00    	add    DWORD PTR ds:0x10041,eax
   24a87:	e8 95 be fd ff       	call   0x921
   24a8c:	8b 35 73 00 01 00    	mov    esi,DWORD PTR ds:0x10073
   24a92:	81 c6 20 03 00 00    	add    esi,0x320
   24a98:	8b 3d 44 0d 01 00    	mov    edi,DWORD PTR ds:0x10d44
   24a9e:	b9 80 3e 00 00       	mov    ecx,0x3e80
   24aa3:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   24aa5:	c7 05 83 06 01 00 00 	mov    DWORD PTR ds:0x10683,0x0
   24aac:	00 00 00
   24aaf:	c7 05 87 06 01 00 00 	mov    DWORD PTR ds:0x10687,0x0
   24ab6:	00 00 00
   24ab9:	c7 05 8b 06 01 00 00 	mov    DWORD PTR ds:0x1068b,0x0
   24ac0:	00 00 00
   24ac3:	c7 05 8f 06 01 00 00 	mov    DWORD PTR ds:0x1068f,0x0
   24aca:	00 00 00
   24acd:	c7 05 93 06 01 00 00 	mov    DWORD PTR ds:0x10693,0x0
   24ad4:	00 00 00
   24ad7:	c7 05 9b 06 01 00 00 	mov    DWORD PTR ds:0x1069b,0x0
   24ade:	00 00 00
   24ae1:	a1 b7 06 01 00       	mov    eax,ds:0x106b7
   24ae6:	c1 e8 02             	shr    eax,0x2
   24ae9:	48                   	dec    eax
   24aea:	a3 9f 06 01 00       	mov    ds:0x1069f,eax
   24aef:	be 0d 48 03 00       	mov    esi,0x3480d
   24af4:	81 c6 c0 00 00 00    	add    esi,0xc0
   24afa:	83 7e 0b 00          	cmp    DWORD PTR [esi+0xb],0x0
   24afe:	74 2b                	je     0x24b2b
   24b00:	b8 00 00 00 00       	mov    eax,0x0
   24b05:	b9 80 3e 00 00       	mov    ecx,0x3e80
   24b0a:	bf 00 00 0a 00       	mov    edi,0xa0000
   24b0f:	2b 3d 5d 08 01 00    	sub    edi,DWORD PTR ds:0x1085d
   24b15:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   24b17:	b8 00 00 00 00       	mov    eax,0x0
   24b1c:	b9 00 01 00 00       	mov    ecx,0x100
   24b21:	be 77 03 01 00       	mov    esi,0x10377
   24b26:	e8 4e bf fd ff       	call   0xa79
   24b2b:	b9 c0 00 00 00       	mov    ecx,0xc0
   24b30:	8b 35 73 00 01 00    	mov    esi,DWORD PTR ds:0x10073
   24b36:	83 c6 20             	add    esi,0x20
   24b39:	bf 77 00 01 00       	mov    edi,0x10077
   24b3e:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   24b40:	be 77 00 01 00       	mov    esi,0x10077
   24b45:	89 35 3b 3e 03 00    	mov    DWORD PTR ds:0x33e3b,esi
   24b4b:	e8 15 f6 ff ff       	call   0x24165
   24b50:	b0 00                	mov    al,0x0
   24b52:	b9 00 01 00 00       	mov    ecx,0x100
   24b57:	be 77 00 01 00       	mov    esi,0x10077
   24b5c:	89 35 3b 3e 03 00    	mov    DWORD PTR ds:0x33e3b,esi
   24b62:	e8 e0 f5 ff ff       	call   0x24147
   24b67:	e8 14 f6 ff ff       	call   0x24180
   24b6c:	c6 05 30 3e 03 00 04 	mov    BYTE PTR ds:0x33e30,0x4
   24b73:	c7 05 1c 3e 03 00 00 	mov    DWORD PTR ds:0x33e1c,0x0
   24b7a:	00 00 00
   24b7d:	c7 05 97 06 01 00 00 	mov    DWORD PTR ds:0x10697,0x0
   24b84:	00 00 00
   24b87:	be 0d 48 03 00       	mov    esi,0x3480d
   24b8c:	81 c6 c0 00 00 00    	add    esi,0xc0
   24b92:	83 7e 0b 00          	cmp    DWORD PTR [esi+0xb],0x0
   24b96:	74 0a                	je     0x24ba2
   24b98:	c7 05 1c 3e 03 00 01 	mov    DWORD PTR ds:0x33e1c,0x1
   24b9f:	00 00 00
   24ba2:	c7 05 77 06 01 00 bc 	mov    DWORD PTR ds:0x10677,0x2bc
   24ba9:	02 00 00
   24bac:	c7 05 7b 06 01 00 bc 	mov    DWORD PTR ds:0x1067b,0x2bc
   24bb3:	02 00 00
   24bb6:	c7 05 7f 06 01 00 0a 	mov    DWORD PTR ds:0x1067f,0xa
   24bbd:	00 00 00
   24bc0:	c6 05 fc 20 03 00 00 	mov    BYTE PTR ds:0x320fc,0x0
   24bc7:	c6 05 fd 20 03 00 00 	mov    BYTE PTR ds:0x320fd,0x0
   24bce:	c6 05 fe 20 03 00 00 	mov    BYTE PTR ds:0x320fe,0x0
   24bd5:	c6 05 ff 20 03 00 00 	mov    BYTE PTR ds:0x320ff,0x0
   24bdc:	c6 05 00 21 03 00 00 	mov    BYTE PTR ds:0x32100,0x0
   24be3:	c6 05 01 21 03 00 00 	mov    BYTE PTR ds:0x32101,0x0
   24bea:	c6 05 02 21 03 00 00 	mov    BYTE PTR ds:0x32102,0x0
   24bf1:	c6 05 03 21 03 00 00 	mov    BYTE PTR ds:0x32103,0x0
   24bf8:	c6 05 04 21 03 00 00 	mov    BYTE PTR ds:0x32104,0x0
   24bff:	c6 05 05 21 03 00 00 	mov    BYTE PTR ds:0x32105,0x0
   24c06:	c6 05 06 21 03 00 00 	mov    BYTE PTR ds:0x32106,0x0
   24c0d:	c6 05 07 21 03 00 00 	mov    BYTE PTR ds:0x32107,0x0
   24c14:	c6 05 23 17 03 00 00 	mov    BYTE PTR ds:0x31723,0x0
   24c1b:	c6 05 25 17 03 00 00 	mov    BYTE PTR ds:0x31725,0x0
   24c22:	c6 05 27 17 03 00 00 	mov    BYTE PTR ds:0x31727,0x0
   24c29:	c6 05 29 17 03 00 00 	mov    BYTE PTR ds:0x31729,0x0
   24c30:	c6 05 2b 17 03 00 00 	mov    BYTE PTR ds:0x3172b,0x0
   24c37:	c3                   	ret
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
   24ff6:	c6 05 08 32 03 00 00 	mov    BYTE PTR ds:0x33208,0x0
   24ffd:	c3                   	ret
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
; HISCORE/HISCORE.EXE SHA256 514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d base file offset 0x6400
   22cc8:	83 3d 39 00 01 00 00 	cmp    DWORD PTR ds:0x10039,0x0
   22ccf:	75 0a                	jne    0x22cdb
   22cd1:	e8 b7 db fd ff       	call   0x88d
   22cd6:	e8 bb ba 02 00       	call   0x4e796
   22cdb:	80 3d f1 2c 03 00 01 	cmp    BYTE PTR ds:0x32cf1,0x1
   22ce2:	74 0e                	je     0x22cf2
   22ce4:	80 3d ef 2c 03 00 01 	cmp    BYTE PTR ds:0x32cef,0x1
   22ceb:	74 05                	je     0x22cf2
   22ced:	eb d9                	jmp    0x22cc8
   45a4a:	60                   	pusha
   45a4b:	e8 73 ef ff ff       	call   0x449c3
   45a50:	e8 d8 ee ff ff       	call   0x4492d
   45a55:	8b 35 56 45 03 00    	mov    esi,DWORD PTR ds:0x34556
   45a5b:	83 c6 20             	add    esi,0x20
   45a5e:	bf 66 45 03 00       	mov    edi,0x34566
   45a63:	b9 00 03 00 00       	mov    ecx,0x300
   45a68:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   45a6a:	e8 6d f1 ff ff       	call   0x44bdc
   45a6f:	e8 76 fe ff ff       	call   0x458ea
   45a74:	be 66 45 03 00       	mov    esi,0x34566
   45a79:	89 35 3c 38 03 00    	mov    DWORD PTR ds:0x3383c,esi
   45a7f:	e8 e2 e0 fd ff       	call   0x23b66
   45a84:	61                   	popa
   45a85:	c3                   	ret
   45a86:	60                   	pusha
   45a87:	b0 00                	mov    al,0x0
   45a89:	b9 00 01 00 00       	mov    ecx,0x100
   45a8e:	be 66 45 03 00       	mov    esi,0x34566
   45a93:	89 35 3c 38 03 00    	mov    DWORD PTR ds:0x3383c,esi
   45a99:	e8 aa e0 fd ff       	call   0x23b48
   45a9e:	e8 de e0 fd ff       	call   0x23b81
   45aa3:	c7 05 1d 38 03 00 01 	mov    DWORD PTR ds:0x3381d,0x1
   45aaa:	00 00 00
   45aad:	c6 05 31 38 03 00 04 	mov    BYTE PTR ds:0x33831,0x4
   45ab4:	c7 05 e6 48 05 00 00 	mov    DWORD PTR ds:0x548e6,0x0
   45abb:	00 00 00
   45abe:	be 0e 42 03 00       	mov    esi,0x3420e
   45ac3:	81 c6 c0 00 00 00    	add    esi,0xc0
   45ac9:	83 7e 0b 00          	cmp    DWORD PTR [esi+0xb],0x0
   45acd:	74 16                	je     0x45ae5
   45acf:	c7 05 cf 59 05 00 bc 	mov    DWORD PTR ds:0x559cf,0x2bc
   45ad6:	02 00 00
   45ad9:	c7 05 d3 59 05 00 bc 	mov    DWORD PTR ds:0x559d3,0x2bc
   45ae0:	02 00 00
   45ae3:	eb 14                	jmp    0x45af9
   45ae5:	c7 05 cf 59 05 00 d2 	mov    DWORD PTR ds:0x559cf,0xd2
   45aec:	00 00 00
   45aef:	c7 05 d3 59 05 00 d2 	mov    DWORD PTR ds:0x559d3,0xd2
   45af6:	00 00 00
   45af9:	c7 05 5e 45 03 00 00 	mov    DWORD PTR ds:0x3455e,0x0
   45b00:	00 00 00
   45b03:	c7 05 62 45 03 00 00 	mov    DWORD PTR ds:0x34562,0x0
   45b0a:	00 00 00
   45b0d:	61                   	popa
   45b0e:	c3                   	ret
   45b0f:	60                   	pusha
   45b10:	e8 37 fe ff ff       	call   0x4594c
   45b15:	e8 bd fe ff ff       	call   0x459d7
   45b1a:	80 3d 03 09 01 00 00 	cmp    BYTE PTR ds:0x10903,0x0
   45b21:	74 0f                	je     0x45b32
   45b23:	c7 05 5e 45 03 00 01 	mov    DWORD PTR ds:0x3455e,0x1
   45b2a:	00 00 00
   45b2d:	eb 62                	jmp    0x45b91
   45b2f:	90                   	nop
   45b30:	90                   	nop
   45b31:	90                   	nop
   45b32:	0f b6 05 18 45 02 00 	movzx  eax,BYTE PTR ds:0x24518
   45b39:	0f ba e0 07          	bt     eax,0x7
   45b3d:	73 19                	jae    0x45b58
   45b3f:	f7 05 d4 1c 03 00 ff 	test   DWORD PTR ds:0x31cd4,0xff
   45b46:	00 00 00
   45b49:	75 0d                	jne    0x45b58
   45b4b:	66 f7 05 7d 13 03 00 	test   WORD PTR ds:0x3137d,0xf0
   45b52:	f0 00
   45b54:	75 02                	jne    0x45b58
   45b56:	eb 39                	jmp    0x45b91
   45b58:	83 3d e6 48 05 00 00 	cmp    DWORD PTR ds:0x548e6,0x0
   45b5f:	74 26                	je     0x45b87
   45b61:	81 3d e6 48 05 00 c8 	cmp    DWORD PTR ds:0x548e6,0xc8
   45b68:	00 00 00
   45b6b:	74 1a                	je     0x45b87
   45b6d:	81 3d e6 48 05 00 90 	cmp    DWORD PTR ds:0x548e6,0x190
   45b74:	01 00 00
   45b77:	74 0e                	je     0x45b87
   45b79:	81 3d e6 48 05 00 58 	cmp    DWORD PTR ds:0x548e6,0x258
   45b80:	02 00 00
   45b83:	74 02                	je     0x45b87
   45b85:	eb 0a                	jmp    0x45b91
   45b87:	c7 05 d3 59 05 00 00 	mov    DWORD PTR ds:0x559d3,0x0
   45b8e:	00 00 00
   45b91:	83 3d 5e 45 03 00 00 	cmp    DWORD PTR ds:0x3455e,0x0
   45b98:	74 2a                	je     0x45bc4
   45b9a:	83 3d 62 45 03 00 00 	cmp    DWORD PTR ds:0x34562,0x0
   45ba1:	74 0b                	je     0x45bae
   45ba3:	83 3d 1d 38 03 00 00 	cmp    DWORD PTR ds:0x3381d,0x0
   45baa:	74 1b                	je     0x45bc7
   45bac:	eb 16                	jmp    0x45bc4
   45bae:	c7 05 62 45 03 00 01 	mov    DWORD PTR ds:0x34562,0x1
   45bb5:	00 00 00
   45bb8:	c7 05 1d 38 03 00 02 	mov    DWORD PTR ds:0x3381d,0x2
   45bbf:	00 00 00
   45bc2:	eb 00                	jmp    0x45bc4
   45bc4:	61                   	popa
   45bc5:	f8                   	clc
   45bc6:	c3                   	ret
   45bc7:	61                   	popa
   45bc8:	f9                   	stc
   45bc9:	c3                   	ret
   4e701:	e8 b7 54 fd ff       	call   0x23bbd
   4e706:	e8 b1 fe ff ff       	call   0x4e5bc
   4e70b:	e8 cb fe ff ff       	call   0x4e5db
   4e710:	e8 1d 75 ff ff       	call   0x45c32
   4e715:	e8 f5 73 ff ff       	call   0x45b0f
   4e71a:	72 03                	jb     0x4e71f
   4e71c:	eb 00                	jmp    0x4e71e
   4e71e:	c3                   	ret
   4e71f:	e8 eb 5b fd ff       	call   0x2430f
   4e724:	c6 05 f1 2c 03 00 01 	mov    BYTE PTR ds:0x32cf1,0x1
   4e72b:	c6 05 ef 2c 03 00 00 	mov    BYTE PTR ds:0x32cef,0x0
   4e732:	c3                   	ret
; BIGI/BIGI.EXE SHA256 6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb base file offset 0x8400
   6baa0:	0f b6 05 14 45 02 00 	movzx  eax,BYTE PTR ds:0x24514
   6baa7:	0f ba e0 07          	bt     eax,0x7
   6baab:	73 22                	jae    0x6bacf
   6baad:	83 3d c8 1c 03 00 01 	cmp    DWORD PTR ds:0x31cc8,0x1
   6bab4:	75 0c                	jne    0x6bac2
   6bab6:	f7 05 d0 1c 03 00 ff 	test   DWORD PTR ds:0x31cd0,0xfff
   6babd:	0f 00 00
   6bac0:	75 0d                	jne    0x6bacf
   6bac2:	66 f7 05 79 13 03 00 	test   WORD PTR ds:0x31379,0xff
   6bac9:	ff 00
   6bacb:	75 02                	jne    0x6bacf
   6bacd:	eb 42                	jmp    0x6bb11
   6bacf:	be 6c b7 07 00       	mov    esi,0x7b76c
   6bad4:	81 c6 c0 00 00 00    	add    esi,0xc0
   6bada:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   6bae1:	b8 00 00 00 00       	mov    eax,0x0
   6bae6:	b9 80 3e 00 00       	mov    ecx,0x3e80
   6baeb:	bf 00 00 0a 00       	mov    edi,0xa0000
   6baf0:	2b 3d 98 04 01 00    	sub    edi,DWORD PTR ds:0x10498
   6baf6:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   6baf8:	b8 00 00 00 00       	mov    eax,0x0
   6bafd:	b9 00 01 00 00       	mov    ecx,0x100
   6bb02:	be 43 00 01 00       	mov    esi,0x10043
   6bb07:	e8 a8 4b f9 ff       	call   0x6b4
   6bb0c:	e9 f2 0a 00 00       	jmp    0x6c603
   6bb11:	e8 02 b6 fb ff       	call   0x27118
   6bb16:	e8 1f b7 fb ff       	call   0x2723a
   6bb1b:	e8 34 b8 fb ff       	call   0x27354
   6bb20:	e8 77 b9 fb ff       	call   0x2749c
   6bb25:	e8 6a fd ff ff       	call   0x6b894
   6bb2a:	83 3d 00 00 01 00 00 	cmp    DWORD PTR ds:0x10000,0x0
   6bb31:	74 4b                	je     0x6bb7e
   6bb33:	83 3d 00 00 01 00 01 	cmp    DWORD PTR ds:0x10000,0x1
   6bb3a:	74 61                	je     0x6bb9d
   6bb3c:	83 3d 00 00 01 00 02 	cmp    DWORD PTR ds:0x10000,0x2
   6bb43:	74 77                	je     0x6bbbc
   6bb45:	83 3d 00 00 01 00 03 	cmp    DWORD PTR ds:0x10000,0x3
   6bb4c:	0f 84 86 00 00 00    	je     0x6bbd8
   6bb52:	83 3d 00 00 01 00 04 	cmp    DWORD PTR ds:0x10000,0x4
   6bb59:	0f 84 91 00 00 00    	je     0x6bbf0
   6bb5f:	83 3d 00 00 01 00 05 	cmp    DWORD PTR ds:0x10000,0x5
   6bb66:	0f 84 9c 00 00 00    	je     0x6bc08
   6bb6c:	83 3d 00 00 01 00 06 	cmp    DWORD PTR ds:0x10000,0x6
   6bb73:	0f 84 a7 00 00 00    	je     0x6bc20
   6bb79:	e9 73 0a 00 00       	jmp    0x6c5f1
   6bb7e:	e8 7f de ff ff       	call   0x69a02
   6bb83:	0f 83 a3 00 00 00    	jae    0x6bc2c
   6bb89:	c7 05 00 00 01 00 01 	mov    DWORD PTR ds:0x10000,0x1
   6bb90:	00 00 00
   6bb93:	e8 dd df ff ff       	call   0x69b75
   6bb98:	e9 8f 00 00 00       	jmp    0x6bc2c
   6bb9d:	e8 ee e3 ff ff       	call   0x69f90
   6bba2:	0f 83 84 00 00 00    	jae    0x6bc2c
   6bba8:	c7 05 00 00 01 00 02 	mov    DWORD PTR ds:0x10000,0x2
   6bbaf:	00 00 00
   6bbb2:	e8 1a e5 ff ff       	call   0x6a0d1
   6bbb7:	eb 73                	jmp    0x6bc2c
   6bbb9:	90                   	nop
   6bbba:	90                   	nop
   6bbbb:	90                   	nop
   6bbbc:	e8 ab e5 ff ff       	call   0x6a16c
   6bbc1:	73 69                	jae    0x6bc2c
   6bbc3:	90                   	nop
   6bbc4:	90                   	nop
   6bbc5:	90                   	nop
   6bbc6:	90                   	nop
   6bbc7:	c7 05 00 00 01 00 03 	mov    DWORD PTR ds:0x10000,0x3
   6bbce:	00 00 00
   6bbd1:	e8 56 e8 ff ff       	call   0x6a42c
   6bbd6:	eb 54                	jmp    0x6bc2c
   6bbd8:	e8 f0 e8 ff ff       	call   0x6a4cd
   6bbdd:	73 4d                	jae    0x6bc2c
   6bbdf:	c7 05 00 00 01 00 04 	mov    DWORD PTR ds:0x10000,0x4
   6bbe6:	00 00 00
   6bbe9:	e8 8c ea ff ff       	call   0x6a67a
   6bbee:	eb 3c                	jmp    0x6bc2c
   6bbf0:	e8 44 eb ff ff       	call   0x6a739
   6bbf5:	73 35                	jae    0x6bc2c
   6bbf7:	c7 05 00 00 01 00 05 	mov    DWORD PTR ds:0x10000,0x5
   6bbfe:	00 00 00
   6bc01:	e8 fc ec ff ff       	call   0x6a902
   6bc06:	eb 24                	jmp    0x6bc2c
   6bc08:	e8 a0 ed ff ff       	call   0x6a9ad
   6bc0d:	73 1d                	jae    0x6bc2c
   6bc0f:	c7 05 00 00 01 00 06 	mov    DWORD PTR ds:0x10000,0x6
   6bc16:	00 00 00
   6bc19:	e8 5d ef ff ff       	call   0x6ab7b
   6bc1e:	eb 0c                	jmp    0x6bc2c
   6bc20:	e8 0e f0 ff ff       	call   0x6ac33
   6bc25:	73 05                	jae    0x6bc2c
   6bc27:	e9 c5 09 00 00       	jmp    0x6c5f1
   6bc2c:	e9 bf 09 00 00       	jmp    0x6c5f0
   6c684:	e9 17 f4 ff ff       	jmp    0x6baa0
; MAP/LEVEL02.MAP bytes 4062 SHA256 3617af2ad74350e09edbc4ebf9f041eb8cf42aeb3e72c9f6bb73bc2e9ff59aa5
; MUSIC/TRACK03.WAV bytes 53510396 SHA256 d9ea3d0d8c41855cb1f7ed44b35936cd6939d28f07d62064b03acb49e324ec3c
; MAP/LEVEL03.MAP bytes 3698 SHA256 f533172c3cff663072a303d3eb7fc06094c214b8146aa251c13d5cf342196707
; MUSIC/TRACK04.WAV bytes 52802444 SHA256 d746c0267186fb00192028d20b993c131adc01e2ed0efd9f40390e316308dd8f
; MAP/LEVEL13.MAP bytes 3670 SHA256 e190ad493f882fbbe998a44ad1216c33e8b648c7535a81cd54c19df3e88265f7
; MUSIC/TRACK06.WAV bytes 53987852 SHA256 267c15433b1b9389b2354fce391d34ef01e9c991952f111c0f45f32775e6626d
