; RALLY.EXE SHA256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b base file offset 0x200
     aa2:	b4 4d                	mov    ah,0x4d
     aa4:	cd 21                	int    0x21
     aa6:	c3                   	ret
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
     fc7:	b4 0f                	mov    ah,0xf
     fc9:	cd 10                	int    0x10
     fcb:	a2 0e 06             	mov    ds:0x60e,al
     fce:	b8 13 00             	mov    ax,0x13
     fd1:	cd 10                	int    0x10
     fd3:	be 10 06             	mov    si,0x610
     fd6:	81 c6 c0 00          	add    si,0xc0
     fda:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     fe1:	00
     fe2:	c6 06 f1 04 02       	mov    BYTE PTR ds:0x4f1,0x2
     fe7:	8a 1e f1 04          	mov    bl,BYTE PTR ds:0x4f1
     feb:	80 fb ff             	cmp    bl,0xff
     fee:	74 24                	je     0x1014
     ff0:	90                   	nop
     ff1:	90                   	nop
     ff2:	81 e3 ff 00          	and    bx,0xff
     ff6:	d1 e3                	shl    bx,1
     ff8:	81 c3 f3 04          	add    bx,0x4f3
     ffc:	8b 1f                	mov    bx,WORD PTR [bx]
     ffe:	ff d3                	call   bx
    1000:	83 3e 03 00 00       	cmp    WORD PTR ds:0x3,0x0
    1005:	75 0d                	jne    0x1014
    1007:	90                   	nop
    1008:	90                   	nop
    1009:	e8 96 fa             	call   0xaa2
    100c:	3c 00                	cmp    al,0x0
    100e:	75 0d                	jne    0x101d
    1010:	90                   	nop
    1011:	90                   	nop
    1012:	eb d3                	jmp    0xfe7
    1014:	e8 8b fa             	call   0xaa2
    1017:	3c 00                	cmp    al,0x0
    1019:	74 0a                	je     0x1025
    101b:	90                   	nop
    101c:	90                   	nop
    101d:	2a e4                	sub    ah,ah
    101f:	05 0b 00             	add    ax,0xb
    1022:	a3 03 00             	mov    ds:0x3,ax
    1025:	b4 0f                	mov    ah,0xf
    1027:	cd 10                	int    0x10
    1029:	3c 03                	cmp    al,0x3
    102b:	74 09                	je     0x1036
    102d:	90                   	nop
    102e:	90                   	nop
    102f:	b4 00                	mov    ah,0x0
    1031:	a0 0e 06             	mov    al,ds:0x60e
    1034:	cd 10                	int    0x10
    1036:	8b 1e 03 00          	mov    bx,WORD PTR ds:0x3
    103a:	d1 e3                	shl    bx,1
    103c:	81 c3 05 00          	add    bx,0x5
    1040:	8b 17                	mov    dx,WORD PTR [bx]
    1042:	b4 09                	mov    ah,0x9
    1044:	cd 21                	int    0x21
    1046:	83 3e 03 00 09       	cmp    WORD PTR ds:0x3,0x9
    104b:	74 09                	je     0x1056
    104d:	90                   	nop
    104e:	90                   	nop
    104f:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
    1053:	e8 1e f9             	call   0x974
    1056:	a1 03 00             	mov    ax,ds:0x3
    1059:	b4 4c                	mov    ah,0x4c
    105b:	cd 21                	int    0x21
; START/START.EXE SHA256 3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a base file offset 0x6e00
; table 0x6f8 03000000020000000c000000ffffffff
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
   24c8a:	80 3d 0a 0d 01 00 00 	cmp    BYTE PTR ds:0x10d0a,0x0
   24c91:	75 2a                	jne    0x24cbd
   24c93:	83 3d cc 20 03 00 01 	cmp    DWORD PTR ds:0x320cc,0x1
   24c9a:	75 0a                	jne    0x24ca6
   24c9c:	0f ba 25 d4 20 03 00 	bt     DWORD PTR ds:0x320d4,0xa
   24ca3:	0a
   24ca4:	72 17                	jb     0x24cbd
   24ca6:	66 0f ba 25 3d 17 03 	bt     WORD PTR ds:0x3173d,0x2
   24cad:	00 02
   24caf:	72 0c                	jb     0x24cbd
   24cb1:	c7 05 83 06 01 00 00 	mov    DWORD PTR ds:0x10683,0x0
   24cb8:	00 00 00
   24cbb:	eb 5e                	jmp    0x24d1b
   24cbd:	83 3d 83 06 01 00 01 	cmp    DWORD PTR ds:0x10683,0x1
   24cc4:	0f 84 a3 01 00 00    	je     0x24e6d
   24cca:	c7 05 83 06 01 00 01 	mov    DWORD PTR ds:0x10683,0x1
   24cd1:	00 00 00
   24cd4:	a1 77 06 01 00       	mov    eax,ds:0x10677
   24cd9:	a3 7b 06 01 00       	mov    ds:0x1067b,eax
   24cde:	a1 9b 06 01 00       	mov    eax,ds:0x1069b
   24ce3:	48                   	dec    eax
   24ce4:	83 f8 00             	cmp    eax,0x0
   24ce7:	7d 05                	jge    0x24cee
   24ce9:	a1 9f 06 01 00       	mov    eax,ds:0x1069f
   24cee:	a3 9b 06 01 00       	mov    ds:0x1069b,eax
   24cf3:	66 50                	push   ax
   24cf5:	66 53                	push   bx
   24cf7:	66 51                	push   cx
   24cf9:	52                   	push   edx
   24cfa:	b0 21                	mov    al,0x21
   24cfc:	66 bb 54 01          	mov    bx,0x154
   24d00:	66 b9 00 00          	mov    cx,0x0
   24d04:	8b 15 9d 98 04 00    	mov    edx,DWORD PTR ds:0x4989d
   24d0a:	e8 72 b6 01 00       	call   0x40381
   24d0f:	5a                   	pop    edx
   24d10:	66 59                	pop    cx
   24d12:	66 5b                	pop    bx
   24d14:	66 58                	pop    ax
   24d16:	e9 52 01 00 00       	jmp    0x24e6d
   24d1b:	80 3d 12 0d 01 00 00 	cmp    BYTE PTR ds:0x10d12,0x0
   24d22:	75 2a                	jne    0x24d4e
   24d24:	83 3d cc 20 03 00 01 	cmp    DWORD PTR ds:0x320cc,0x1
   24d2b:	75 0a                	jne    0x24d37
   24d2d:	0f ba 25 d4 20 03 00 	bt     DWORD PTR ds:0x320d4,0xb
   24d34:	0b
   24d35:	72 17                	jb     0x24d4e
   24d37:	66 0f ba 25 3d 17 03 	bt     WORD PTR ds:0x3173d,0x3
   24d3e:	00 03
   24d40:	72 0c                	jb     0x24d4e
   24d42:	c7 05 87 06 01 00 00 	mov    DWORD PTR ds:0x10687,0x0
   24d49:	00 00 00
   24d4c:	eb 61                	jmp    0x24daf
   24d4e:	83 3d 87 06 01 00 01 	cmp    DWORD PTR ds:0x10687,0x1
   24d55:	0f 84 12 01 00 00    	je     0x24e6d
   24d5b:	c7 05 87 06 01 00 01 	mov    DWORD PTR ds:0x10687,0x1
   24d62:	00 00 00
   24d65:	a1 77 06 01 00       	mov    eax,ds:0x10677
   24d6a:	a3 7b 06 01 00       	mov    ds:0x1067b,eax
   24d6f:	a1 9b 06 01 00       	mov    eax,ds:0x1069b
   24d74:	40                   	inc    eax
   24d75:	3b 05 9f 06 01 00    	cmp    eax,DWORD PTR ds:0x1069f
   24d7b:	7e 05                	jle    0x24d82
   24d7d:	b8 00 00 00 00       	mov    eax,0x0
   24d82:	a3 9b 06 01 00       	mov    ds:0x1069b,eax
   24d87:	66 50                	push   ax
   24d89:	66 53                	push   bx
   24d8b:	66 51                	push   cx
   24d8d:	52                   	push   edx
   24d8e:	b0 21                	mov    al,0x21
   24d90:	66 bb 54 01          	mov    bx,0x154
   24d94:	66 b9 00 00          	mov    cx,0x0
   24d98:	8b 15 9d 98 04 00    	mov    edx,DWORD PTR ds:0x4989d
   24d9e:	e8 de b5 01 00       	call   0x40381
   24da3:	5a                   	pop    edx
   24da4:	66 59                	pop    cx
   24da6:	66 5b                	pop    bx
   24da8:	66 58                	pop    ax
   24daa:	e9 be 00 00 00       	jmp    0x24e6d
   24daf:	80 3d de 0c 01 00 00 	cmp    BYTE PTR ds:0x10cde,0x0
   24db6:	75 35                	jne    0x24ded
   24db8:	80 3d fb 0c 01 00 00 	cmp    BYTE PTR ds:0x10cfb,0x0
   24dbf:	75 2c                	jne    0x24ded
   24dc1:	83 3d cc 20 03 00 01 	cmp    DWORD PTR ds:0x320cc,0x1
   24dc8:	75 0c                	jne    0x24dd6
   24dca:	f7 05 d4 20 03 00 ff 	test   DWORD PTR ds:0x320d4,0xff
   24dd1:	00 00 00
   24dd4:	75 17                	jne    0x24ded
   24dd6:	66 f7 05 3d 17 03 00 	test   WORD PTR ds:0x3173d,0xf0
   24ddd:	f0 00
   24ddf:	75 0c                	jne    0x24ded
   24de1:	c7 05 8b 06 01 00 00 	mov    DWORD PTR ds:0x1068b,0x0
   24de8:	00 00 00
   24deb:	eb 57                	jmp    0x24e44
   24ded:	83 3d 8b 06 01 00 01 	cmp    DWORD PTR ds:0x1068b,0x1
   24df4:	74 77                	je     0x24e6d
   24df6:	90                   	nop
   24df7:	90                   	nop
   24df8:	90                   	nop
   24df9:	90                   	nop
   24dfa:	c7 05 8b 06 01 00 01 	mov    DWORD PTR ds:0x1068b,0x1
   24e01:	00 00 00
   24e04:	c7 05 8f 06 01 00 01 	mov    DWORD PTR ds:0x1068f,0x1
   24e0b:	00 00 00
   24e0e:	a1 9b 06 01 00       	mov    eax,ds:0x1069b
   24e13:	8b 04 85 f8 06 01 00 	mov    eax,DWORD PTR [eax*4+0x106f8]
   24e1a:	a3 a3 06 01 00       	mov    ds:0x106a3,eax
   24e1f:	66 50                	push   ax
   24e21:	66 53                	push   bx
   24e23:	66 51                	push   cx
   24e25:	52                   	push   edx
   24e26:	b0 22                	mov    al,0x22
   24e28:	66 bb 54 01          	mov    bx,0x154
   24e2c:	66 b9 00 00          	mov    cx,0x0
   24e30:	8b 15 9d 98 04 00    	mov    edx,DWORD PTR ds:0x4989d
   24e36:	e8 46 b5 01 00       	call   0x40381
   24e3b:	5a                   	pop    edx
   24e3c:	66 59                	pop    cx
   24e3e:	66 5b                	pop    bx
   24e40:	66 58                	pop    ax
   24e42:	eb 29                	jmp    0x24e6d
   24e44:	80 3d c3 0c 01 00 00 	cmp    BYTE PTR ds:0x10cc3,0x0
   24e4b:	74 20                	je     0x24e6d
   24e4d:	c7 05 8b 06 01 00 01 	mov    DWORD PTR ds:0x1068b,0x1
   24e54:	00 00 00
   24e57:	c7 05 8f 06 01 00 01 	mov    DWORD PTR ds:0x1068f,0x1
   24e5e:	00 00 00
   24e61:	c7 05 a3 06 01 00 ff 	mov    DWORD PTR ds:0x106a3,0xffffffff
   24e68:	ff ff ff
   24e6b:	eb 00                	jmp    0x24e6d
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
; wrf/START/BG_LOGO.RAW bytes 64800 SHA256 ffe180b6f66267c674d4a48bf73dbe3cef68e24b2089ab06ea7b1c025fee8cf6
; wrf/MUSIC/TRACK19.WAV bytes 4965116 SHA256 b150fe04900e26e62fae90550e060bdfe2d2c38b1c14af4db8920a87b618761a
