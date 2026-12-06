
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005defa <.data+0x5defa>:
   5defa:	8b 86 cc 00 00 00    	mov    eax,DWORD PTR [esi+0xcc]
   5df00:	25 ff ff ff 0f       	and    eax,0xfffffff
   5df05:	0f ba e0 00          	bt     eax,0x0
   5df09:	0f 83 a2 00 00 00    	jae    0x5dfb1
   5df0f:	0f ba e0 01          	bt     eax,0x1
   5df13:	0f 83 98 00 00 00    	jae    0x5dfb1
   5df19:	0f b6 1d 14 29 05 00 	movzx  ebx,BYTE PTR ds:0x52914
   5df20:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5df27:	74 05                	je     0x5df2e
   5df29:	0d 00 00 00 20       	or     eax,0x20000000
   5df2e:	0f b6 1d 15 29 05 00 	movzx  ebx,BYTE PTR ds:0x52915
   5df35:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5df3c:	74 05                	je     0x5df43
   5df3e:	0d 00 00 00 10       	or     eax,0x10000000
   5df43:	b9 00 00 00 80       	mov    ecx,0x80000000
   5df48:	ba 00 00 00 40       	mov    edx,0x40000000
   5df4d:	66 83 be 1a 01 00 00 	cmp    WORD PTR [esi+0x11a],0x0
   5df54:	00
   5df55:	7e 02                	jle    0x5df59
   5df57:	87 ca                	xchg   edx,ecx
   5df59:	0f b6 1d 16 29 05 00 	movzx  ebx,BYTE PTR ds:0x52916
   5df60:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5df67:	74 02                	je     0x5df6b
   5df69:	0b c1                	or     eax,ecx
   5df6b:	0f b6 1d 17 29 05 00 	movzx  ebx,BYTE PTR ds:0x52917
   5df72:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5df79:	74 02                	je     0x5df7d
   5df7b:	0b c2                	or     eax,edx
   5df7d:	0f b6 1d 18 29 05 00 	movzx  ebx,BYTE PTR ds:0x52918
   5df84:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5df8b:	74 0f                	je     0x5df9c
   5df8d:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x0
   5df94:	00
   5df95:	75 05                	jne    0x5df9c
   5df97:	0d 00 00 00 08       	or     eax,0x8000000
   5df9c:	0f b6 1d 19 29 05 00 	movzx  ebx,BYTE PTR ds:0x52919
   5dfa3:	80 bb e3 05 00 00 00 	cmp    BYTE PTR [ebx+0x5e3],0x0
   5dfaa:	74 05                	je     0x5dfb1
   5dfac:	0d 00 00 01 00       	or     eax,0x10000
   5dfb1:	89 86 cc 00 00 00    	mov    DWORD PTR [esi+0xcc],eax
   5dfb7:	0f ba e0 00          	bt     eax,0x0
   5dfbb:	72 05                	jb     0x5dfc2
   5dfbd:	e8 5d bd 00 00       	call   0x69d1f
   5dfc2:	e8 ba 38 fd ff       	call   0x31881
   5dfc7:	e8 af 03 00 00       	call   0x5e37b
   5dfcc:	e8 16 00 00 00       	call   0x5dfe7
   5dfd1:	e8 76 28 00 00       	call   0x6084c
   5dfd6:	81 c6 48 01 00 00    	add    esi,0x148
   5dfdc:	59                   	pop    ecx
   5dfdd:	e2 02                	loop   0x5dfe1
   5dfdf:	eb 05                	jmp    0x5dfe6
   5dfe1:	e9 fc fe ff ff       	jmp    0x5dee2
   5dfe6:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00031881 <.data+0x31881>:
   31881:	66 c7 86 34 01 00 00 	mov    WORD PTR [esi+0x134],0xffff
   31888:	ff ff
   3188a:	66 c7 86 2e 01 00 00 	mov    WORD PTR [esi+0x12e],0xffff
   31891:	ff ff
   31893:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005e37b <.data+0x5e37b>:
   5e37b:	8b ae cc 00 00 00    	mov    ebp,DWORD PTR [esi+0xcc]
   5e381:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
   5e384:	c1 e8 06             	shr    eax,0x6
   5e387:	6b c0 0e             	imul   eax,eax,0xe
   5e38a:	05 fe 84 06 00       	add    eax,0x684fe
   5e38f:	8b 5e 44             	mov    ebx,DWORD PTR [esi+0x44]
   5e392:	81 fb 70 fe ff ff    	cmp    ebx,0xfffffe70
   5e398:	7c 0e                	jl     0x5e3a8
   5e39a:	81 fb 90 01 00 00    	cmp    ebx,0x190
   5e3a0:	7f 0c                	jg     0x5e3ae
   5e3a2:	0f b7 58 06          	movzx  ebx,WORD PTR [eax+0x6]
   5e3a6:	eb 0c                	jmp    0x5e3b4
   5e3a8:	0f             	movzx  ebx,WORD PTR [eax+0x4]

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005e4f8 <.data+0x5e4f8>:
   5e4f8:	80 3d c0 ca 05 00 00 	cmp    BYTE PTR ds:0x5cac0,0x0
   5e4ff:	75 1a                	jne    0x5e51b
   5e501:	0f ba e5 00          	bt     ebp,0x0
   5e505:	73 14                	jae    0x5e51b
   5e507:	8b 46 3c             	mov    eax,DWORD PTR [esi+0x3c]
   5e50a:	bb 5a 00 00 00       	mov    ebx,0x5a
   5e50f:	f7 eb                	imul   ebx
   5e511:	bb 64 00 00 00       	mov    ebx,0x64
   5e516:	f7 fb                	idiv   ebx
   5e518:	89 46 3c             	mov    DWORD PTR [esi+0x3c],eax
   5e51b:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5e51e:	3b 46 3c             	cmp    eax,DWORD PTR [esi+0x3c]
   5e521:	7e 16                	jle    0x5e539
   5e523:	8b 46 30             	mov    eax,DWORD PTR [esi+0x30]
   5e526:	29 46 2c             	sub    DWORD PTR [esi+0x2c],eax
   5e529:	81 e5 ff ff ff df    	and    ebp,0xdfffffff
   5e52f:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xdfffffff
   5e536:	ff ff df
   5e539:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5e53c:	c1 c8 10             	ror    eax,0x10
   5e53f:	0f bf d0             	movsx  edx,ax
   5e542:	66 2b c0             	sub    ax,ax
   5e545:	8b 5e 34             	mov    ebx,DWORD PTR [esi+0x34]
   5e548:	f7 fb                	idiv   ebx

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005ea32 <.data+0x5ea32>:
   5ea32:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
   5ea35:	f7 2d 00 42 01 00    	imul   DWORD PTR ds:0x14200
   5ea3b:	c1 e8 10             	shr    eax,0x10
   5ea3e:	66 01 86 a8 00 00 00 	add    WORD PTR [esi+0xa8],ax
   5ea45:	66 83 be a8 00 00 00 	cmp    WORD PTR [esi+0xa8],0x12
   5ea4c:	12
   5ea4d:	7e 10                	jle    0x5ea5f
   5ea4f:	66 c7 86 a8 00 00 00 	mov    WORD PTR [esi+0xa8],0x0
   5ea56:	00 00
   5ea58:	66 f7 96 aa 00 00 00 	not    WORD PTR [esi+0xaa]
   5ea5f:	39 7e 14             	cmp    DWORD PTR [esi+0x14],edi
   5ea62:	74 1e                	je     0x5ea82
   5ea64:	c7 86 8c 00 00 00 00 	mov    DWORD PTR [esi+0x8c],0x0
   5ea6b:	00 00 00
   5ea6e:	c7 86 90 00 00 00 00 	mov    DWORD PTR [esi+0x90],0x0
   5ea75:	00 00 00
   5ea78:	c7 86 94 00 00 00 00 	mov    DWORD PTR [esi+0x94],0x0
   5ea7f:	00 00 00
   5ea82:	89 7e 14             	mov    DWORD PTR [esi+0x14],edi
   5ea85:	83 be 94 00 00 00 00 	cmp    DWORD PTR [esi+0x94],0x0
   5ea8c:	74 71                	je     0x5eaff
   5ea8e:	90                   	nop
   5ea8f:	90                   	nop
   5ea90:	90                   	nop
   5ea91:	90                   	nop
   5ea92:	7f 37                	jg     0x5eacb
   5ea94:	a1 00 42 01 00       	mov    eax,ds:0x14200
   5ea99:	c1 e0 10             	shl    eax,0x10
   5ea9c:	01 86 94 00 00 00    	add    DWORD PTR [esi+0x94],eax
   5eaa2:	83 be 94 00 00   	cmp    DWORD PTR [esi+0x94],0x0

Prepared SETUP.CFG bytes at and around the default scan-code bindings
00000000: 0b 21 20 02 07 01 22 56 00 40 ff 08 64 48 50 4b  .! ..."V.@..dHPK
00000010: 4d 1c 36 00 00 48 50 4b 4d 1c 36 00 00 00 00 00  M.6..HPKM.6.....
00000020: 00                                               .
