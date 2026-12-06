
build/boink/rebuild/verified-c/game/WorldRal/RALLY.EXE:     file format binary


Disassembly of section .data:

00010c87 <.data+0xe87>:
   10c87:	66 60                	pushad
   10c89:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
   10c8d:	e8 e4 fc             	call   0x10974
   10c90:	e8 8c fc             	call   0x1091f
   10c93:	ba 5c 05             	mov    dx,0x55c
   10c96:	e8 52 fd             	call   0x109eb
   10c99:	e8 61 fc             	call   0x108fd
   10c9c:	bb 18 00             	mov    bx,0x18
   10c9f:	b1 03                	mov    cl,0x3
   10ca1:	d3 e3                	shl    bx,cl
   10ca3:	81 c3 10 06          	add    bx,0x610
   10ca7:	66 8b 47 0b          	mov    eax,DWORD PTR [bx+0xb]
   10cab:	3c 06                	cmp    al,0x6
   10cad:	75 04                	jne    0x10cb3
   10caf:	90                   	nop
   10cb0:	90                   	nop
   10cb1:	b0 0b                	mov    al,0xb
   10cb3:	a2 f1 04             	mov    ds:0x4f1,al
   10cb6:	c6 06 fb 08 00       	mov    BYTE PTR ds:0x8fb,0x0
   10cbb:	66 61                	popad
   10cbd:	c3                   	ret
