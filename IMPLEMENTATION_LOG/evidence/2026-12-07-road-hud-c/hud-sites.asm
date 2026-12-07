
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005fbf2 <.data+0x5fbf2>:
   5fbf2:	0f ba e5 01          	bt     ebp,0x1
   5fbf6:	0f 83 a9 00 00 00    	jae    0x5fca5
   5fbfc:	8b 86 d4 00 00 00    	mov    eax,DWORD PTR [esi+0xd4]
   5fc02:	a3 6e 80 06 00       	mov    ds:0x6806e,eax
   5fc07:	8b 86 d8 00 00 00    	mov    eax,DWORD PTR [esi+0xd8]
   5fc0d:	a3 72 80 06 00       	mov    ds:0x68072,eax
   5fc12:	8b 86 e0 00 00 00    	mov    eax,DWORD PTR [esi+0xe0]
   5fc18:	a3 76 80 06 00       	mov    ds:0x68076,eax
   5fc1d:	8b 86 e0 00 00 00    	mov    eax,DWORD PTR [esi+0xe0]
   5fc23:	a3 76 80 06 00       	mov    ds:0x68076,eax
   5fc28:	8b 86 c8 00 00 00    	mov    eax,DWORD PTR [esi+0xc8]
   5fc2e:	a3 64 80 06 00       	mov    ds:0x68064,eax
   5fc33:	66 8b 86 a2 00 00 00 	mov    ax,WORD PTR [esi+0xa2]
   5fc3a:	66 a3 60 80 06 00    	mov    ds:0x68060,ax
   5fc40:	66 8b 86 a4 00 00 00 	mov    ax,WORD PTR [esi+0xa4]
   5fc47:	66 c1 e8 08          	shr    ax,0x8
   5fc4b:	66 a3 62 80 06 00    	mov    ds:0x68062,ax
   5fc51:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5fc54:	2b 46 40             	sub    eax,DWORD PTR [esi+0x40]
   5fc57:	99                   	cdq
   5fc58:	bb bd 0d 00 00       	mov    ebx,0xdbd
   5fc5d:	f7 fb                	idiv   ebx
   5fc5f:	a3 68 80 06 00       	mov    ds:0x68068,eax
   5fc64:	8b 86 14 01 00 00    	mov    eax,DWORD PTR [esi+0x114]
   5fc6a:	83 c0 09             	add    eax,0x9
   5fc6d:	83 be 0c 01 00 00 00 	cmp    DWORD PTR [esi+0x10c],0x0
   5fc74:	7e 2a                	jle    0x5fca0
   5fc76:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   5fc7c:	29 9e 0c 01 00 00    	sub    DWORD PTR [esi+0x10c],ebx
   5fc82:	8b 5e 44             	mov    ebx,DWORD PTR [esi+0x44]
   5fc85:	0b 5e 48             	or     ebx,DWORD PTR [esi+0x48]
   5fc88:	33 5e 24             	xor    ebx,DWORD PTR [esi+0x24]
   5fc8b:	03 5e 28             	add    ebx,DWORD PTR [esi+0x28]
   5fc8e:	2b 5e 60             	sub    ebx,DWORD PTR [esi+0x60]
   5fc91:	0f af 1d 5c 80 06 00 	imul   ebx,DWORD PTR ds:0x6805c
   5fc98:	8a c3                	mov    al,bl
   5fc9a:	02 c7                	add    al,bh
   5fc9c:	24 07                	and    al,0x7
   5fc9e:	04 08                	add    al,0x8
   5fca0:	a2 c0 a0 04 00       	mov    ds:0x4a0c0,al
   5fca5:	c3                   	ret
