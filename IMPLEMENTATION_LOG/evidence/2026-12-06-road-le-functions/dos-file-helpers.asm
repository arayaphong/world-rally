
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000dfba <.data+0xdfba>:
    dfba:	50                   	push   eax
    dfbb:	52                   	push   edx
    dfbc:	b8 00 3d 00 00       	mov    eax,0x3d00
    dfc1:	cd 21                	int    0x21
    dfc3:	73 27                	jae    0xdfec
    dfc5:	51                   	push   ecx
    dfc6:	57                   	push   edi
    dfc7:	b9 00 02 00 00       	mov    ecx,0x200
    dfcc:	8b fa                	mov    edi,edx
    dfce:	b0 00                	mov    al,0x0
    dfd0:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
    dfd2:	4f                   	dec    edi
    dfd3:	b9 0e 00 00 00       	mov    ecx,0xe
    dfd8:	b0 5c                	mov    al,0x5c
    dfda:	fd                   	std
    dfdb:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
    dfdd:	fc                   	cld
    dfde:	83 c7 02             	add    edi,0x2
    dfe1:	8b d7                	mov    edx,edi
    dfe3:	b8 00 3d 00 00       	mov    eax,0x3d00
    dfe8:	cd 21                	int    0x21
    dfea:	5f                   	pop    edi
    dfeb:	59                   	pop    ecx
    dfec:	73 4c                	jae    0xe03a
    dfee:	66 b8 03 00          	mov    ax,0x3
    dff2:	cd 10                	int    0x10
    dff4:	ba 20 02 00 00       	mov    edx,0x220
    dff9:	b4 09                	mov    ah,0x9
    dffb:	cd 21                	int    0x21
    dffd:	5a                   	pop    edx
    dffe:	8b fa                	mov    edi,edx
    e000:	b9 00 02 00 00       	mov    ecx,0x200
    e005:	b0 00                	mov    al,0x0
    e007:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
    e009:	c6 47 ff 24          	mov    BYTE PTR [edi-0x1],0x24
    e00d:	b4 09                	mov    ah,0x9
    e00f:	cd 21                	int    0x21
    e011:	ba 36 02 00 00       	mov    edx,0x236
    e016:	b4 09                	mov    ah,0x9
    e018:	cd 21                	int    0x21
    e01a:	66 b8 02 4c          	mov    ax,0x4c02
    e01e:	cd 21                	int    0x21

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000e03a <.data+0xe03a>:
    e03a:	a3 a0 01 00 00       	mov    ds:0x1a0,eax
    e03f:	5a                   	pop    edx
    e040:	58                   	pop    eax
    e041:	c3                   	ret
    e042:	50                   	push   eax
    e043:	53                   	push   ebx
    e044:	8b 1d a0 01 00 00    	mov    ebx,DWORD PTR ds:0x1a0
    e04a:	b8 00 3e 00 00       	mov    eax,0x3e00
    e04f:	cd 21                	int    0x21
    e051:	5b                   	pop    ebx
    e052:	58                   	pop    eax
    e053:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000e054 <.data+0xe054>:
    e054:	51                   	push   ecx
    e055:	53                   	push   ebx
    e056:	52                   	push   edx
    e057:	8b 1d a0 01 00 00    	mov    ebx,DWORD PTR ds:0x1a0
    e05d:	66 b8 01 42          	mov    ax,0x4201
    e061:	66 b9 00 00          	mov    cx,0x0
    e065:	66 ba 00 00          	mov    dx,0x0
    e069:	cd 21                	int    0x21
    e06b:	66 52                	push   dx
    e06d:	66 50                	push   ax
    e06f:	66 b8 02 42          	mov    ax,0x4202
    e073:	66 b9 00 00          	mov    cx,0x0
    e077:	66 ba 00 00          	mov    dx,0x0
    e07b:	cd 21                	int    0x21
    e07d:	c1 e2 10             	shl    edx,0x10
    e080:	66 8b d0             	mov    dx,ax
    e083:	8b c2                	mov    eax,edx
    e085:	66 5a                	pop    dx
    e087:	66 59                	pop    cx
    e089:	50                   	push   eax
    e08a:	66 b8 00 42          	mov    ax,0x4200
    e08e:	cd 21                	int    0x21
    e090:	58                   	pop    eax
    e091:	5a                   	pop    edx
    e092:	5b                   	pop    ebx
    e093:	59                   	pop    ecx
    e094:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000e095 <.data+0xe095>:
    e095:	50                   	push   eax
    e096:	53                   	push   ebx
    e097:	b8 00 3f 00 00       	mov    eax,0x3f00
    e09c:	8b 1d a0 01 00 00    	mov    ebx,DWORD PTR ds:0x1a0
    e0a2:	cd 21                	int    0x21
    e0a4:	5b                   	pop    ebx
    e0a5:	58                   	pop    eax
    e0a6:	c3                   	ret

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
00030d3d: 73 65 74 75 70 5c 73 65 74 75 70 2e 63 66 67 00  setup\setup.cfg.
