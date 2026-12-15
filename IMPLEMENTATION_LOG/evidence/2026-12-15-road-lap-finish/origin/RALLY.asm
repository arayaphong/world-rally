; RALLY.EXE SHA256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b
; MZ image after 512 bytes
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
