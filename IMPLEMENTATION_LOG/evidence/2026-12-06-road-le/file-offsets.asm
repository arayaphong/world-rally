
# MZ real-mode stub

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000009e <.data+0x9e>:
      9e:	fc                   	cld
      9f:	16                   	push   ss
      a0:	07                   	pop    es
      a1:	bf 00 01             	mov    di,0x100
      a4:	8b f7                	mov    si,di
      a6:	57                   	push   di
      a7:	b9 59 16             	mov    cx,0x1659
      aa:	f3 a5                	rep movs WORD PTR es:[di],WORD PTR ds:[si]
      ac:	06                   	push   es
      ad:	1e                   	push   ds
      ae:	07                   	pop    es
      af:	1f                   	pop    ds
      b0:	5f                   	pop    di
      b1:	be 22 02             	mov    si,0x222

# Protected-mode entry JMP

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000de00 <.data+0xde00>:
    de00:	e9 98 28 02 00       	jmp    0x3069d

# First LE fixup operand

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000de1d <.data+0xde1d>:
    de1d:	c7 05 59 01 00 00 00 	mov    DWORD PTR ds:0x159,0x0
    de24:	00 00 00

# ROAD initializer

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003069d <.data+0x3069d>:
   3069d:	fb                   	sti
   3069e:	fc                   	cld
   3069f:	1e                   	push   ds
   306a0:	07                   	pop    es
   306a1:	e8 77 d7 fd ff       	call   0xde1d
   306a6:	c7 05 1c 2c 02 00 00 	mov    DWORD PTR ds:0x22c1c,0x0
   306ad:	00 00 00
   306b0:	89 25 41 10 02 00    	mov    DWORD PTR ds:0x21041,esp
   306b6:	c6 05 f9 2e 02 00 00 	mov    BYTE PTR ds:0x22ef9,0x0
   306bd:	e8 f9 0a 00 00       	call   0x311bb
   306c2:	0f 82 c7 02 00 00    	jb     0x3098f
   306c8:	c7 05 99 28 02 00 01 	mov    DWORD PTR ds:0x22899,0x1
   306cf:	00 00 00
   306d2:	80 3d f9 2e 02 00 0b 	cmp    BYTE PTR ds:0x22ef9,0xb
   306d9:	0f 85 b0 02 00 00    	jne    0x3098f
   306df:	c6 05 1a 2b 02 00 00 	mov    BYTE PTR ds:0x22b1a,0x0
   306e6:	e8 11 1c ff ff       	call   0x222fc
   306eb:	e8 f6 6a 03 00       	call   0x671e6
   306f0:	e8 45 da fd ff       	call   0xe13a

# Scotland selector reader

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000671e6 <.data+0x671e6>:
   671e6:	c6 05 77 9e 05 00 00 	mov    BYTE PTR ds:0x59e77,0x0
   671ed:	be 00 00 0a 00       	mov    esi,0xa0000
   671f2:	2b 35 55 01 00 00    	sub    esi,DWORD PTR ds:0x155
   671f8:	81 c6 00 fa 00 00    	add    esi,0xfa00
   671fe:	b9 08 00 00 00       	mov    ecx,0x8
   67203:	83 c6 18             	add    esi,0x18
   67206:	e2 fb                	loop   0x67203
   67208:	81 7e 13 78 56 34 12 	cmp    DWORD PTR [esi+0x13],0x12345678
   6720f:	75 0a                	jne    0x6721b
   67211:	8b 46 07             	mov    eax,DWORD PTR [esi+0x7]
   67214:	a3 da 93 05 00       	mov    ds:0x593da,eax
   67219:	eb 0c                	jmp    0x67227
   6721b:	b8 00 01 00 00       	mov    eax,0x100
   67220:	f7 d0                	not    eax
   67222:	a3 da 93 05 00       	mov    ds:0x593da,eax
   67227:	c3                   	ret

# Resource digits

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067f12 <.data+0x67f12>:
   67f12:	a1 da 93 05 00       	mov    eax,ds:0x593da
   67f17:	f7 d0                	not    eax
   67f19:	0f b6 dc             	movzx  ebx,ah
   67f1c:	6b db 05             	imul   ebx,ebx,0x5
   67f1f:	02 d8                	add    bl,al
   67f21:	6b db 11             	imul   ebx,ebx,0x11
   67f24:	be e3 b8 05 00       	mov    esi,0x5b8e3
   67f29:	03 f3                	add    esi,ebx
   67f2b:	bf 72 25 08 00       	mov    edi,0x82572
   67f30:	b9 11 00 00 00       	mov    ecx,0x11
   67f35:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   67f37:	be bf a3 05 00       	mov    esi,0x5a3bf
   67f3c:	03 f3                	add    esi,ebx
   67f3e:	bf 60 24 08 00       	mov    edi,0x82460
   67f43:	b9 11 00 00 00       	mov    ecx,0x11
   67f48:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   67f4a:	a1 da 93 05 00       	mov    eax,ds:0x593da
   67f4f:	f7 d0                	not    eax
   67f51:	86 c4                	xchg   ah,al
   67f53:	05 30 30 00 00       	add    eax,0x3030
   67f58:	bf fd 83 06 00       	mov    edi,0x683fd
   67f5d:	66 ab                	stos   WORD PTR es:[edi],ax
