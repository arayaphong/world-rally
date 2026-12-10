
build/hiscore/grip-final/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00021a0a <.data+0x21a0a>:
   21a0a:	53                                              	push   ebx
   21a0b:	51                                              	push   ecx
   21a0c:	56                                              	push   esi
   21a0d:	57                                              	push   edi
   21a0e:	55                                              	push   ebp
   21a0f:	8b 1d a3 1c 03 00                               	mov    ebx,DWORD PTR ds:0x31ca3
   21a15:	85 db                                           	test   ebx,ebx
   21a17:	0f 85 86 01 00 00                               	jne    0x21ba3
   21a1d:	85 c0                                           	test   eax,eax
   21a1f:	0f 84 7e 01 00 00                               	je     0x21ba3
   21a25:	33 ff                                           	xor    edi,edi
   21a27:	66 8b fa                                        	mov    di,dx
   21a2a:	83 ff 10                                        	cmp    edi,0x10
   21a2d:	0f 8c 70 01 00 00                               	jl     0x21ba3
   21a33:	33 d2                                           	xor    edx,edx
   21a35:	8a 10                                           	mov    dl,BYTE PTR [eax]
   21a37:	83 fa 44                                        	cmp    edx,0x44
   21a3a:	0f 85 63 01 00 00                               	jne    0x21ba3
   21a40:	33 d2                                           	xor    edx,edx
   21a42:	8a 50 01                                        	mov    dl,BYTE PTR [eax+0x1]
   21a45:	83 fa 42                                        	cmp    edx,0x42
   21a48:	0f 85 55 01 00 00                               	jne    0x21ba3
   21a4e:	8a 50 02                                        	mov    dl,BYTE PTR [eax+0x2]
   21a51:	80 e2 0f                                        	and    dl,0xf
   21a54:	32 f7                                           	xor    dh,bh
   21a56:	8b ca                                           	mov    ecx,edx
   21a58:	c1 e1 0c                                        	shl    ecx,0xc
   21a5b:	8a 58 03                                        	mov    bl,BYTE PTR [eax+0x3]
   21a5e:	80 e3 0f                                        	and    bl,0xf
   21a61:	32 ff                                           	xor    bh,bh
   21a63:	c1 e3 08                                        	shl    ebx,0x8
   21a66:	0b cb                                           	or     ecx,ebx
   21a68:	8a 58 04                                        	mov    bl,BYTE PTR [eax+0x4]
   21a6b:	80 e3 0f                                        	and    bl,0xf
   21a6e:	32 ff                                           	xor    bh,bh
   21a70:	c1 e3 04                                        	shl    ebx,0x4
   21a73:	0b cb                                           	or     ecx,ebx
   21a75:	8a 58 05                                        	mov    bl,BYTE PTR [eax+0x5]
   21a78:	80 e3 0f                                        	and    bl,0xf
   21a7b:	32 ff                                           	xor    bh,bh
   21a7d:	0b cb                                           	or     ecx,ebx
   21a7f:	8a 50 06                                        	mov    dl,BYTE PTR [eax+0x6]
   21a82:	80 e2 0f                                        	and    dl,0xf
   21a85:	32 f6                                           	xor    dh,dh
   21a87:	8b da                                           	mov    ebx,edx
   21a89:	c1 e3 0c                                        	shl    ebx,0xc
   21a8c:	8a 50 07                                        	mov    dl,BYTE PTR [eax+0x7]
   21a8f:	80 e2 0f                                        	and    dl,0xf
   21a92:	c1 e2 08                                        	shl    edx,0x8
   21a95:	0b da                                           	or     ebx,edx
   21a97:	8a 50 08                                        	mov    dl,BYTE PTR [eax+0x8]
   21a9a:	80 e2 0f                                        	and    dl,0xf
   21a9d:	32 f6                                           	xor    dh,dh
   21a9f:	c1 e2 04                                        	shl    edx,0x4
   21aa2:	0b da                                           	or     ebx,edx
   21aa4:	8a 50 09                                        	mov    dl,BYTE PTR [eax+0x9]
   21aa7:	80 e2 0f                                        	and    dl,0xf
   21aaa:	66 0f b6 f2                                     	movzx  si,dl
   21aae:	0b f3                                           	or     esi,ebx
   21ab0:	8a 70 0a                                        	mov    dh,BYTE PTR [eax+0xa]
   21ab3:	80 e6 0f                                        	and    dh,0xf
   21ab6:	c0 e6 04                                        	shl    dh,0x4
   21ab9:	8a 50 0b                                        	mov    dl,BYTE PTR [eax+0xb]
   21abc:	80 e2 0f                                        	and    dl,0xf
   21abf:	0a d6                                           	or     dl,dh
   21ac1:	33 db                                           	xor    ebx,ebx
   21ac3:	66 8b d9                                        	mov    bx,cx
   21ac6:	0f b7 ee                                        	movzx  ebp,si
   21ac9:	03 eb                                           	add    ebp,ebx
   21acb:	c1 e5 04                                        	shl    ebp,0x4
   21ace:	3b fd                                           	cmp    edi,ebp
   21ad0:	7d 07                                           	jge    0x21ad9
   21ad2:	33 d9                                           	xor    ebx,ecx
   21ad4:	e9 56 01 00 00                                  	jmp    0x21c2f
   21ad9:	c1 e3 04                                        	shl    ebx,0x4
   21adc:	8d 3c 18                                        	lea    edi,[eax+ebx*1]
   21adf:	33 db                                           	xor    ebx,ebx
   21ae1:	eb 04                                           	jmp    0x21ae7
   21ae3:	32 14 1f                                        	xor    dl,BYTE PTR [edi+ebx*1]
   21ae6:	43                                              	inc    ebx
   21ae7:	33 c0                                           	xor    eax,eax
   21ae9:	66 8b c6                                        	mov    ax,si
   21aec:	c1 e0 04                                        	shl    eax,0x4
   21aef:	3b d8                                           	cmp    ebx,eax
   21af1:	7c f0                                           	jl     0x21ae3
   21af3:	84 d2                                           	test   dl,dl
   21af5:	0f 85 a8 00 00 00                               	jne    0x21ba3
   21afb:	b9 b7 1c 03 00                                  	mov    ecx,0x31cb7
   21b00:	8b de                                           	mov    ebx,esi
   21b02:	b8 00 01 00 00                                  	mov    eax,0x100
   21b07:	cd 31                                           	int    0x31
   21b09:	bb 00 00 00 00                                  	mov    ebx,0x0
   21b0e:	72 08                                           	jb     0x21b18
   21b10:	8b d8                                           	mov    ebx,eax
   21b12:	c1 e3 04                                        	shl    ebx,0x4
   21b15:	66 89 11                                        	mov    WORD PTR [ecx],dx
   21b18:	8b eb                                           	mov    ebp,ebx
   21b1a:	85 db                                           	test   ebx,ebx
   21b1c:	0f 84 81 00 00 00                               	je     0x21ba3
   21b22:	33 db                                           	xor    ebx,ebx
   21b24:	eb 0a                                           	jmp    0x21b30
   21b26:	8b d3                                           	mov    edx,ebx
   21b28:	8b 04 97                                        	mov    eax,DWORD PTR [edi+edx*4]
   21b2b:	89 44 95 00                                     	mov    DWORD PTR [ebp+edx*4+0x0],eax
   21b2f:	43                                              	inc    ebx
   21b30:	33 c0                                           	xor    eax,eax
   21b32:	66 8b c6                                        	mov    ax,si
   21b35:	c1 e0 02                                        	shl    eax,0x2
   21b38:	3b d8                                           	cmp    ebx,eax
   21b3a:	7c ea                                           	jl     0x21b26
   21b3c:	b8 00 00 00 00                                  	mov    eax,0x0
   21b41:	b9 01 00 00 00                                  	mov    ecx,0x1
   21b46:	cd 31                                           	int    0x31
   21b48:	73 02                                           	jae    0x21b4c
   21b4a:	33 c0                                           	xor    eax,eax
   21b4c:	66 a3 b5 1c 03 00                               	mov    ds:0x31cb5,ax
   21b52:	66 85 c0                                        	test   ax,ax
   21b55:	74 3a                                           	je     0x21b91
   21b57:	c1 e6 04                                        	shl    esi,0x4
   21b5a:	8b d5                                           	mov    edx,ebp
   21b5c:	8b d8                                           	mov    ebx,eax
   21b5e:	8b ca                                           	mov    ecx,edx
   21b60:	c1 e9 10                                        	shr    ecx,0x10
   21b63:	b8 07 00 00 00                                  	mov    eax,0x7
   21b68:	cd 31                                           	int    0x31
   21b6a:	72 10                                           	jb     0x21b7c
   21b6c:	8b d6                                           	mov    edx,esi
   21b6e:	4a                                              	dec    edx
   21b6f:	33 c9                                           	xor    ecx,ecx
   21b71:	b8 08 00 00 00                                  	mov    eax,0x8
   21b76:	cd 31                                           	int    0x31
   21b78:	72 02                                           	jb     0x21b7c
   21b7a:	33 c0                                           	xor    eax,eax
   21b7c:	84 c0                                           	test   al,al
   21b7e:	74 2a                                           	je     0x21baa
   21b80:	66 8b 1d b5 1c 03 00                            	mov    bx,WORD PTR ds:0x31cb5
   21b87:	b8 01 00 00 00                                  	mov    eax,0x1
   21b8c:	cd 31                                           	int    0x31
   21b8e:	0f 92 c0                                        	setb   al
   21b91:	66 8b 15 b7 1c 03 00                            	mov    dx,WORD PTR ds:0x31cb7
   21b98:	b8 01 01 00 00                                  	mov    eax,0x101
   21b9d:	cd 31                                           	int    0x31
   21b9f:	72 02                                           	jb     0x21ba3
   21ba1:	33 c0                                           	xor    eax,eax
   21ba3:	33 db                                           	xor    ebx,ebx
   21ba5:	e9 85 00 00 00                                  	jmp    0x21c2f
   21baa:	66 8b 1d b5 1c 03 00                            	mov    bx,WORD PTR ds:0x31cb5
   21bb1:	66 8c c9                                        	mov    cx,cs
   21bb4:	0f 02 c9                                        	lar    ecx,ecx
   21bb7:	66 c1 e9 08                                     	shr    cx,0x8
   21bbb:	b8 09 00 00 00                                  	mov    eax,0x9
   21bc0:	cd 31                                           	int    0x31
   21bc2:	0f 92 c0                                        	setb   al
   21bc5:	84 c0                                           	test   al,al
   21bc7:	75 b7                                           	jne    0x21b80
   21bc9:	33 db                                           	xor    ebx,ebx
   21bcb:	eb 0a                                           	jmp    0x21bd7
   21bcd:	8a 04 1f                                        	mov    al,BYTE PTR [edi+ebx*1]
   21bd0:	88 83 a7 1c 03 00                               	mov    BYTE PTR [ebx+0x31ca7],al
   21bd6:	43                                              	inc    ebx
   21bd7:	83 fb 0e                                        	cmp    ebx,0xe
   21bda:	72 f1                                           	jb     0x21bcd
   21bdc:	33 d2                                           	xor    edx,edx
   21bde:	66 89 15 a9 1c 03 00                            	mov    WORD PTR ds:0x31ca9,dx
   21be5:	66 a1 b5 1c 03 00                               	mov    ax,ds:0x31cb5
   21beb:	66 a3 ad 1c 03 00                               	mov    ds:0x31cad,ax
   21bf1:	66 a3 b3 1c 03 00                               	mov    ds:0x31cb3,ax
   21bf7:	66 89 55 12                                     	mov    WORD PTR [ebp+0x12],dx
   21bfb:	66 89 55 16                                     	mov    WORD PTR [ebp+0x16],dx
   21bff:	66 89 55 10                                     	mov    WORD PTR [ebp+0x10],dx
   21c03:	66 a1 b7 1c 03 00                               	mov    ax,ds:0x31cb7
   21c09:	66 89 45 14                                     	mov    WORD PTR [ebp+0x14],ax
   21c0d:	66 b8 90 84                                     	mov    ax,0x8490
   21c11:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21c17:	66 85 c0                                        	test   ax,ax
   21c1a:	0f 84 60 ff ff ff                               	je     0x21b80
   21c20:	c7 05 a3 1c 03 00 01 00 00 00                   	mov    DWORD PTR ds:0x31ca3,0x1
   21c2a:	bb 01 00 00 00                                  	mov    ebx,0x1
   21c2f:	8b c3                                           	mov    eax,ebx
   21c31:	5d                                              	pop    ebp
   21c32:	5f                                              	pop    edi
   21c33:	5e                                              	pop    esi
   21c34:	59                                              	pop    ecx
   21c35:	5b                                              	pop    ebx
   21c36:	c3                                              	ret
   21c37:	53                                              	push   ebx
   21c38:	52                                              	push   edx
   21c39:	83 3d a3 1c 03 00 00                            	cmp    DWORD PTR ds:0x31ca3,0x0
   21c40:	75 05                                           	jne    0x21c47
   21c42:	33 c0                                           	xor    eax,eax
   21c44:	5a                                              	pop    edx
   21c45:	5b                                              	pop    ebx
   21c46:	c3                                              	ret
   21c47:	66 b8 91 84                                     	mov    ax,0x8491
   21c4b:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21c51:	66 8b 1d b5 1c 03 00                            	mov    bx,WORD PTR ds:0x31cb5
   21c58:	b8 01 00 00 00                                  	mov    eax,0x1
   21c5d:	cd 31                                           	int    0x31
   21c5f:	0f 92 c0                                        	setb   al
   21c62:	84 c0                                           	test   al,al
   21c64:	75 dc                                           	jne    0x21c42
   21c66:	66 8b 15 b7 1c 03 00                            	mov    dx,WORD PTR ds:0x31cb7
   21c6d:	b8 01 01 00 00                                  	mov    eax,0x101
   21c72:	cd 31                                           	int    0x31
   21c74:	72 02                                           	jb     0x21c78
   21c76:	33 c0                                           	xor    eax,eax
   21c78:	84 c0                                           	test   al,al
   21c7a:	75 c6                                           	jne    0x21c42
   21c7c:	33 db                                           	xor    ebx,ebx
   21c7e:	89 1d a3 1c 03 00                               	mov    DWORD PTR ds:0x31ca3,ebx
   21c84:	b8 01 00 00 00                                  	mov    eax,0x1
   21c89:	5a                                              	pop    edx
   21c8a:	5b                                              	pop    ebx
   21c8b:	c3                                              	ret

build/hiscore/grip-final/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00021d08 <.data+0x21d08>:
   21d08:	60                                              	pusha
   21d09:	ba b9 1c 03 00                                  	mov    edx,0x31cb9
   21d0e:	e8 d7 eb fd ff                                  	call   0x8ea
   21d13:	73 0c                                           	jae    0x21d21
   21d15:	c6 05 ed 30 03 00 00                            	mov    BYTE PTR ds:0x330ed,0x0
   21d1c:	e9 10 01 00 00                                  	jmp    0x21e31
   21d21:	e8 dc e7 fd ff                                  	call   0x502
   21d26:	e8 48 e8 fd ff                                  	call   0x573
   21d2b:	a3 c4 1c 03 00                                  	mov    ds:0x31cc4,eax
   21d30:	a1 91 04 01 00                                  	mov    eax,ds:0x10491
   21d35:	a3 c8 1c 03 00                                  	mov    ds:0x31cc8,eax
   21d3a:	8b 15 c8 1c 03 00                               	mov    edx,DWORD PTR ds:0x31cc8
   21d40:	8b 0d c4 1c 03 00                               	mov    ecx,DWORD PTR ds:0x31cc4
   21d46:	e8 69 e8 fd ff                                  	call   0x5b4
   21d4b:	e8 11 e8 fd ff                                  	call   0x561
   21d50:	a1 c8 1c 03 00                                  	mov    eax,ds:0x31cc8
   21d55:	8b 15 c4 1c 03 00                               	mov    edx,DWORD PTR ds:0x31cc4
   21d5b:	e8 aa fc ff ff                                  	call   0x21a0a
   21d60:	83 f8 01                                        	cmp    eax,0x1
   21d63:	0f 85 c8 00 00 00                               	jne    0x21e31
   21d69:	66 b8 a1 84                                     	mov    ax,0x84a1
   21d6d:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21d73:	66 3d 01 00                                     	cmp    ax,0x1
   21d77:	0f 85 b4 00 00 00                               	jne    0x21e31
   21d7d:	66 b8 b0 84                                     	mov    ax,0x84b0
   21d81:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21d87:	a3 f4 1c 03 00                                  	mov    ds:0x31cf4,eax
   21d8c:	0f ba e0 01                                     	bt     eax,0x1
   21d90:	72 1e                                           	jb     0x21db0
   21d92:	0f ba e0 02                                     	bt     eax,0x2
   21d96:	72 21                                           	jb     0x21db9
   21d98:	0f ba e0 03                                     	bt     eax,0x3
   21d9c:	72 24                                           	jb     0x21dc2
   21d9e:	0f ba e0 04                                     	bt     eax,0x4
   21da2:	72 27                                           	jb     0x21dcb
   21da4:	c6 05 f8 1c 03 00 ff                            	mov    BYTE PTR ds:0x31cf8,0xff
   21dab:	eb 78                                           	jmp    0x21e25
   21dad:	90                                              	nop
   21dae:	90                                              	nop
   21daf:	90                                              	nop
   21db0:	c6 05 f8 1c 03 00 01                            	mov    BYTE PTR ds:0x31cf8,0x1
   21db7:	eb 1b                                           	jmp    0x21dd4
   21db9:	c6 05 f8 1c 03 00 02                            	mov    BYTE PTR ds:0x31cf8,0x2
   21dc0:	eb 12                                           	jmp    0x21dd4
   21dc2:	c6 05 f8 1c 03 00 03                            	mov    BYTE PTR ds:0x31cf8,0x3
   21dc9:	eb 09                                           	jmp    0x21dd4
   21dcb:	c6 05 f8 1c 03 00 04                            	mov    BYTE PTR ds:0x31cf8,0x4
   21dd2:	eb 00                                           	jmp    0x21dd4
   21dd4:	8a 3d f8 1c 03 00                               	mov    bh,BYTE PTR ds:0x31cf8
   21dda:	b3 02                                           	mov    bl,0x2
   21ddc:	66 b8 b4 84                                     	mov    ax,0x84b4
   21de0:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21de6:	25 ff ff 00 00                                  	and    eax,0xffff
   21deb:	a3 e0 1c 03 00                                  	mov    ds:0x31ce0,eax
   21df0:	a1 e0 1c 03 00                                  	mov    eax,ds:0x31ce0
   21df5:	d1 e8                                           	shr    eax,1
   21df7:	a3 e4 1c 03 00                                  	mov    ds:0x31ce4,eax
   21dfc:	a3 e8 1c 03 00                                  	mov    ds:0x31ce8,eax
   21e01:	a3 ec 1c 03 00                                  	mov    ds:0x31cec,eax
   21e06:	a3 f0 1c 03 00                                  	mov    ds:0x31cf0,eax
   21e0b:	d1 e8                                           	shr    eax,1
   21e0d:	01 05 e4 1c 03 00                               	add    DWORD PTR ds:0x31ce4,eax
   21e13:	29 05 e8 1c 03 00                               	sub    DWORD PTR ds:0x31ce8,eax
   21e19:	29 05 ec 1c 03 00                               	sub    DWORD PTR ds:0x31cec,eax
   21e1f:	01 05 f0 1c 03 00                               	add    DWORD PTR ds:0x31cf0,eax
   21e25:	c7 05 cc 1c 03 00 01 00 00 00                   	mov    DWORD PTR ds:0x31ccc,0x1
   21e2f:	61                                              	popa
   21e30:	c3                                              	ret
   21e31:	c7 05 cc 1c 03 00 00 00 00 00                   	mov    DWORD PTR ds:0x31ccc,0x0
   21e3b:	61                                              	popa
   21e3c:	c3                                              	ret
   21e3d:	60                                              	pusha
   21e3e:	83 3d cc 1c 03 00 00                            	cmp    DWORD PTR ds:0x31ccc,0x0
   21e45:	74 0f                                           	je     0x21e56
   21e47:	66 b8 a2 84                                     	mov    ax,0x84a2
   21e4b:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21e51:	e8 e1 fd ff ff                                  	call   0x21c37
   21e56:	61                                              	popa
   21e57:	c3                                              	ret
   21e58:	60                                              	pusha
   21e59:	83 3d cc 1c 03 00 00                            	cmp    DWORD PTR ds:0x31ccc,0x0
   21e60:	0f 84 0d 02 00 00                               	je     0x22073
   21e66:	80 3d f8 1c 03 00 ff                            	cmp    BYTE PTR ds:0x31cf8,0xff
   21e6d:	0f 84 00 02 00 00                               	je     0x22073
   21e73:	ba 00 00 00 00                                  	mov    edx,0x0
   21e78:	66 b8 a0 84                                     	mov    ax,0x84a0
   21e7c:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21e82:	8a 3d f8 1c 03 00                               	mov    bh,BYTE PTR ds:0x31cf8
   21e88:	b3 01                                           	mov    bl,0x1
   21e8a:	b5 00                                           	mov    ch,0x0
   21e8c:	b1 07                                           	mov    cl,0x7
   21e8e:	66 b8 c1 84                                     	mov    ax,0x84c1
   21e92:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21e98:	a3 d0 1c 03 00                                  	mov    ds:0x31cd0,eax
   21e9d:	a3 d4 1c 03 00                                  	mov    ds:0x31cd4,eax
   21ea2:	8a 3d f8 1c 03 00                               	mov    bh,BYTE PTR ds:0x31cf8
   21ea8:	b3 02                                           	mov    bl,0x2
   21eaa:	b5 00                                           	mov    ch,0x0
   21eac:	66 b8 c0 84                                     	mov    ax,0x84c0
   21eb0:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21eb6:	25 ff ff 00 00                                  	and    eax,0xffff
   21ebb:	a3 d8 1c 03 00                                  	mov    ds:0x31cd8,eax
   21ec0:	8a 3d f8 1c 03 00                               	mov    bh,BYTE PTR ds:0x31cf8
   21ec6:	b3 02                                           	mov    bl,0x2
   21ec8:	b5 01                                           	mov    ch,0x1
   21eca:	66 b8 c0 84                                     	mov    ax,0x84c0
   21ece:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21ed4:	25 ff ff 00 00                                  	and    eax,0xffff
   21ed9:	a3 dc 1c 03 00                                  	mov    ds:0x31cdc,eax
   21ede:	0f b6 15 fe 1c 03 00                            	movzx  edx,BYTE PTR ds:0x31cfe
   21ee5:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   21eec:	0f ba 35 d4 1c 03 00 08                         	btr    DWORD PTR ds:0x31cd4,0x8
   21ef4:	a1 d8 1c 03 00                                  	mov    eax,ds:0x31cd8
   21ef9:	3b 05 ec 1c 03 00                               	cmp    eax,DWORD PTR ds:0x31cec
   21eff:	7d 0f                                           	jge    0x21f10
   21f01:	80 8a 02 09 01 00 01                            	or     BYTE PTR [edx+0x10902],0x1
   21f08:	0f ba 2d d4 1c 03 00 08                         	bts    DWORD PTR ds:0x31cd4,0x8
   21f10:	0f b6 15 ff 1c 03 00                            	movzx  edx,BYTE PTR ds:0x31cff
   21f17:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   21f1e:	0f ba 35 d4 1c 03 00 09                         	btr    DWORD PTR ds:0x31cd4,0x9
   21f26:	a1 d8 1c 03 00                                  	mov    eax,ds:0x31cd8
   21f2b:	3b 05 f0 1c 03 00                               	cmp    eax,DWORD PTR ds:0x31cf0
   21f31:	7e 0f                                           	jle    0x21f42
   21f33:	80 8a 02 09 01 00 01                            	or     BYTE PTR [edx+0x10902],0x1
   21f3a:	0f ba 2d d4 1c 03 00 09                         	bts    DWORD PTR ds:0x31cd4,0x9
   21f42:	0f b6 15 fc 1c 03 00                            	movzx  edx,BYTE PTR ds:0x31cfc
   21f49:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   21f50:	0f ba 35 d4 1c 03 00 0a                         	btr    DWORD PTR ds:0x31cd4,0xa
   21f58:	a1 dc 1c 03 00                                  	mov    eax,ds:0x31cdc
   21f5d:	3b 05 e4 1c 03 00                               	cmp    eax,DWORD PTR ds:0x31ce4
   21f63:	7e 0f                                           	jle    0x21f74
   21f65:	80 8a 02 09 01 00 01                            	or     BYTE PTR [edx+0x10902],0x1
   21f6c:	0f ba 2d d4 1c 03 00 0a                         	bts    DWORD PTR ds:0x31cd4,0xa
   21f74:	0f b6 15 fd 1c 03 00                            	movzx  edx,BYTE PTR ds:0x31cfd
   21f7b:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   21f82:	0f ba 35 d4 1c 03 00 0b                         	btr    DWORD PTR ds:0x31cd4,0xb
   21f8a:	a1 dc 1c 03 00                                  	mov    eax,ds:0x31cdc
   21f8f:	3b 05 e8 1c 03 00                               	cmp    eax,DWORD PTR ds:0x31ce8
   21f95:	7d 0f                                           	jge    0x21fa6
   21f97:	80 8a 02 09 01 00 01                            	or     BYTE PTR [edx+0x10902],0x1
   21f9e:	0f ba 2d d4 1c 03 00 0b                         	bts    DWORD PTR ds:0x31cd4,0xb
   21fa6:	a1 d0 1c 03 00                                  	mov    eax,ds:0x31cd0
   21fab:	0f b6 15 00 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d00
   21fb2:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   21fb9:	0f ba e0 00                                     	bt     eax,0x0
   21fbd:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   21fc4:	0f b6 15 01 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d01
   21fcb:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   21fd2:	0f ba e0 01                                     	bt     eax,0x1
   21fd6:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   21fdd:	0f b6 15 02 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d02
   21fe4:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   21feb:	0f ba e0 02                                     	bt     eax,0x2
   21fef:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   21ff6:	0f b6 15 03 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d03
   21ffd:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   22004:	0f ba e0 03                                     	bt     eax,0x3
   22008:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   2200f:	0f b6 15 04 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d04
   22016:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   2201d:	0f ba e0 04                                     	bt     eax,0x4
   22021:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   22028:	0f b6 15 05 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d05
   2202f:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   22036:	0f ba e0 05                                     	bt     eax,0x5
   2203a:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   22041:	0f b6 15 06 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d06
   22048:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   2204f:	0f ba e0 06                                     	bt     eax,0x6
   22053:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   2205a:	0f b6 15 07 1d 03 00                            	movzx  edx,BYTE PTR ds:0x31d07
   22061:	80 a2 02 09 01 00 fe                            	and    BYTE PTR [edx+0x10902],0xfe
   22068:	0f ba e0 07                                     	bt     eax,0x7
   2206c:	80 92 02 09 01 00 00                            	adc    BYTE PTR [edx+0x10902],0x0
   22073:	61                                              	popa
   22074:	c3                                              	ret

build/hiscore/grip-final/coverage/reference-image.bin:     file format binary

Contents of section .data:
 21cb9 677269 702e676c 6c00                 grip.gll.
