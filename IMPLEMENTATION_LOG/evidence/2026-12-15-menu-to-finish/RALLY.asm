; RALLY.EXE e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b MZ header 0x200
     a14:	b8 00 4b             	mov    ax,0x4b00
     a17:	cd 21                	int    0x21
     c87:	66 60                	pushad
     c89:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     c8d:	e8 e4 fc             	call   0x974
     c90:	e8 8c fc             	call   0x91f
     c93:	ba 5c 05             	mov    dx,0x55c
     c96:	e8 52 fd             	call   0x9eb
     c99:	e8 61 fc             	call   0x8fd
     c9c:	bb 18 00             	mov    bx,0x18
     c9f:	b1 03                	mov    cl,0x3
     ca1:	d3 e3                	shl    bx,cl
     ca3:	81 c3 10 06          	add    bx,0x610
     ca7:	66 8b 47 0b          	mov    eax,DWORD PTR [bx+0xb]
     cab:	3c 06                	cmp    al,0x6
     cad:	75 04                	jne    0xcb3
     caf:	90                   	nop
     cb0:	90                   	nop
     cb1:	b0 0b                	mov    al,0xb
     cb3:	a2 f1 04             	mov    ds:0x4f1,al
     cb6:	c6 06 fb 08 00       	mov    BYTE PTR ds:0x8fb,0x0
     cbb:	66 61                	popad
     cbd:	c3                   	ret
     dec:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     df0:	e8 81 fb             	call   0x974
     df3:	e8 29 fb             	call   0x91f
     df6:	ba 65 05             	mov    dx,0x565
     df9:	e8 ef fb             	call   0x9eb
     dfc:	e8 fe fa             	call   0x8fd
     dff:	80 3e fb 08 00       	cmp    BYTE PTR ds:0x8fb,0x0
     e04:	75 44                	jne    0xe4a
     e06:	90                   	nop
     e07:	90                   	nop
     e08:	be 10 06             	mov    si,0x610
     e0b:	81 c6 c0 00          	add    si,0xc0
     e0f:	66 83 7c 0b 00       	cmp    DWORD PTR [si+0xb],0x0
     e14:	75 0a                	jne    0xe20
     e16:	90                   	nop
     e17:	90                   	nop
     e18:	c6 06 f1 04 04       	mov    BYTE PTR ds:0x4f1,0x4
     e1d:	eb 33                	jmp    0xe52
     e1f:	90                   	nop
     e20:	66 83 7c 0b 01       	cmp    DWORD PTR [si+0xb],0x1
     e25:	75 12                	jne    0xe39
     e27:	90                   	nop
     e28:	90                   	nop
     e29:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     e30:	00
     e31:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     e36:	eb 1a                	jmp    0xe52
     e38:	90                   	nop
     e39:	66 83 7c 0b 02       	cmp    DWORD PTR [si+0xb],0x2
     e3e:	75 0a                	jne    0xe4a
     e40:	90                   	nop
     e41:	90                   	nop
     e42:	c6 06 f1 04 07       	mov    BYTE PTR ds:0x4f1,0x7
     e47:	eb 09                	jmp    0xe52
     e49:	90                   	nop
     e4a:	c6 06 f1 04 ff       	mov    BYTE PTR ds:0x4f1,0xff
     e4f:	eb 01                	jmp    0xe52
     e51:	90                   	nop
     e52:	66 61                	popad
     e54:	c3                   	ret
     edc:	66 60                	pushad
     ede:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     ee2:	e8 8f fa             	call   0x974
     ee5:	e8 37 fa             	call   0x91f
     ee8:	ba af 05             	mov    dx,0x5af
     eeb:	e8 fd fa             	call   0x9eb
     eee:	e8 0c fa             	call   0x8fd
     ef1:	c6 06 f1 04 06       	mov    BYTE PTR ds:0x4f1,0x6
     ef6:	66 61                	popad
     ef8:	c3                   	ret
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
