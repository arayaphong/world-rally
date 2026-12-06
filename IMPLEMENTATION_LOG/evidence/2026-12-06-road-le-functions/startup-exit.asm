
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000e0dd <.data+0xe0dd>:
    e0dd:	b4 4c                	mov    ah,0x4c
    e0df:	cd 21                	int    0x21
    e0e1:	66 b8 ff 0c          	mov    ax,0xcff
    e0e5:	cd 21                	int    0x21
    e0e7:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000306bd <.data+0x306bd>:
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

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003098f <.data+0x3098f>:
   3098f:	fb                   	sti
   30990:	b0 00                	mov    al,0x0
   30992:	e6 21                	out    0x21,al
   30994:	e8 48 d7 fd ff       	call   0xe0e1
   30999:	e8 b0 d7 fd ff       	call   0xe14e
   3099e:	e8 be ef ff ff       	call   0x2f961
   309a3:	e8 e3 d5 fd ff       	call   0xdf8b

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000311bb <.data+0x311bb>:
   311bb:	60                   	pusha
   311bc:	e8 aa ff ff ff       	call   0x3116b
   311c1:	ba 3d 2f 02 00       	mov    edx,0x22f3d
   311c6:	e8 00 d2 fd ff       	call   0xe3cb
   311cb:	72 1b                	jb     0x311e8
   311cd:	e8 e8 cd fd ff       	call   0xdfba
   311d2:	72 14                	jb     0x311e8
   311d4:	ba f9 2e 02 00       	mov    edx,0x22ef9
   311d9:	b9 44 00 00 00       	mov    ecx,0x44
   311de:	e8 b2 ce fd ff       	call   0xe095
   311e3:	e8 5a ce fd ff       	call   0xe042
