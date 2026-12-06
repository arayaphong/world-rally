
# Outer race loop (file offsets; object 1 starts at 0xde00)

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000308f0 <.data+0x308f0>:
   308f0:	66 83 3d 01 82 06 00 	cmp    WORD PTR ds:0x68201,0x0
   308f7:	00
   308f8:	75 0a                	jne    0x30904
   308fa:	e8 6f da fd ff       	call   0xe36e
   308ff:	e8 5e 61 07 00       	call   0xa6a62
   30904:	80 3d 1a 2b 02 00 01 	cmp    BYTE PTR ds:0x22b1a,0x1
   3090b:	74 0e                	je     0x3091b
   3090d:	80 3d 18 2b 02 00 01 	cmp    BYTE PTR ds:0x22b18,0x1
   30914:	74 05                	je     0x3091b
   30916:	eb d8                	jmp    0x308f0

# WAV wrapper (file offsets; object 1 starts at 0xde00)

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000a6a62 <.data+0xa6a62>:
   a6a62:	9c                   	pushf
   a6a63:	60                   	pusha
   a6a64:	06                   	push   es
   a6a65:	1e                   	push   ds
   a6a66:	07                   	pop    es
   a6a67:	fc                   	cld
   a6a68:	e8 6a 06 00 00       	call   0xa70d7
   a6a6d:	07                   	pop    es
   a6a6e:	61                   	popa
   a6a6f:	9d                   	popf
   a6a70:	e9 d7 b9 fc ff       	jmp    0x7244c

# Scene update (file offsets; object 1 starts at 0xde00)

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0007244c <.data+0x7244c>:
   7244c:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   72453:	75 0f                	jne    0x72464
   72455:	e8 ca f0 fb ff       	call   0x31524
   7245a:	c7 05 5c 80 06 00 00 	mov    DWORD PTR ds:0x6805c,0x0
   72461:	00 00 00
   72464:	e8 eb 4e ff ff       	call   0x67354
   72469:	81 3d c0 0f 03 00 00 	cmp    DWORD PTR ds:0x30fc0,0x140000
   72470:	00 14 00
   72473:	7f 05                	jg     0x7247a
   72475:	e8 71 56 ff ff       	call   0x67aeb
   7247a:	83 3d 3c 47 06 00 02 	cmp    DWORD PTR ds:0x6473c,0x2
   72481:	7c 05                	jl     0x72488
   72483:	e8 a1 50 fe ff       	call   0x57529
   72488:	83 3d 80 9f 05 00 01 	cmp    DWORD PTR ds:0x59f80,0x1
   7248f:	74 64                	je     0x724f5
   72491:	e8 ef 7b ff ff       	call   0x6a085
   72496:	e8 3d ba fe ff       	call   0x5ded8
   7249b:	e8 1c ea fe ff       	call   0x60ebc
   724a0:	e8 6f c5 fc ff       	call   0x3ea14
   724a5:	e8 ff ea fe ff       	call   0x60fa9
   724aa:	e8 01 c3 fc ff       	call   0x3e7b0
   724af:	e8 e6 7e ff ff       	call   0x6a39a
   724b4:	e8 db 1e ff ff       	call   0x64394
   724b9:	e8 e8 d7 fe ff       	call   0x5fca6
   724be:	e8 e3 88 fe ff       	call   0x5ada6
   724c3:	e8 a6 7b fe ff       	call   0x5a06e
   724c8:	e8 53 01 00 00       	call   0x72620
   724cd:	e8 2d eb fe ff       	call   0x60fff
   724d2:	e8 4d 32 00 00       	call   0x75724
   724d7:	e8 58 eb fd ff       	call   0x51034
   724dc:	e8 f3 49 ff ff       	call   0x66ed4
   724e1:	e8 b7 f6 ff ff       	call   0x71b9d
   724e6:	e8 99 58 ff ff       	call   0x67d84
   724eb:	e8 ee 54 ff ff       	call   0x679de
   724f0:	e8 98 74 ff ff       	call   0x6998d
   724f5:	e8 ca b7 fc ff       	call   0x3dcc4
   724fa:	c6 05 5f 4c 06 00 7c 	mov    BYTE PTR ds:0x64c5f,0x7c
   72501:	e8 10 05 00 00       	call   0x72a16
   72506:	e8 39 ee fe ff       	call   0x61344
   7250b:	e8 80 13 fe ff       	call   0x53890
   72510:	c6 05 5f 4c 06 00 7f 	mov    BYTE PTR ds:0x64c5f,0x7f
   72517:	e8 fa 04 00 00       	call   0x72a16
   7251c:	e8 27 00 00 00       	call   0x72548
   72521:	e8 e1 fa fb ff       	call   0x32007
   72526:	e8 c1 e8 fe ff       	call   0x60dec
   7252b:	e8 0b f0 fb ff       	call   0x3153b
   72530:	be 98 f6 04 00       	mov    esi,0x4f698
   72535:	ff 05 3c 47 06 00    	inc    DWORD PTR ds:0x6473c
   7253b:	c3                   	ret

# Eight-car update (file offsets; object 1 starts at 0xde00)

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005ded8 <.data+0x5ded8>:
   5ded8:	be 98 f6 04 00       	mov    esi,0x4f698
   5dedd:	b9 08 00 00 00       	mov    ecx,0x8
   5dee2:	51                   	push   ecx
   5dee3:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
   5dee6:	89 06                	mov    DWORD PTR [esi],eax
   5dee8:	8b 46 28             	mov    eax,DWORD PTR [esi+0x28]
   5deeb:	89 46 04             	mov    DWORD PTR [esi+0x4],eax
   5deee:	8b 46 44             	mov    eax,DWORD PTR [esi+0x44]
   5def1:	89 46 08             	mov    DWORD PTR [esi+0x8],eax
   5def4:	8b 46 48             	mov    eax,DWORD PTR [esi+0x48]
   5def7:	89 46 0c             	mov    DWORD PTR [esi+0xc],eax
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
