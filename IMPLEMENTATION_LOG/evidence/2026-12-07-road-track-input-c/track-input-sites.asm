
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000306b6 <.data+0x306b6>:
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
   306f5:	c7 05 99 28 02 00 07 	mov    DWORD PTR ds:0x22899,0x7
   306fc:	00 00 00
   306ff:	0f 82 8a 02 00 00    	jb     0x3098f
   30705:	c7 05 99 28 02 00 02 	mov    DWORD PTR ds:0x22899,0x2
   3070c:	00 00 00
   3070f:	80 3d 83 26 08 00 00 	cmp    BYTE PTR ds:0x82683,0x0
   30716:	74 34                	je     0x3074c
   30718:	80 3d 83 26 08 00 10 	cmp    BYTE PTR ds:0x82683,0x10
   3071f:	74 20                	je     0x30741
   30721:	80 3d 83 26 08 00 20 	cmp    BYTE PTR ds:0x82683,0x20
   30728:	74 17                	je     0x30741
   3072a:	80 3d 83 26 08 00 21 	cmp    BYTE PTR ds:0x82683,0x21
   30731:	74 0e                	je     0x30741
   30733:	80 3d 83 26 08 00 22 	cmp    BYTE PTR ds:0x82683,0x22
   3073a:	74 05                	je     0x30741
   3073c:	e9 4e 02 00 00       	jmp    0x3098f
   30741:	e8 1b 5f 06 00       	call   0x96661
   30746:	0f 82 43 02 00 00    	jb     0x3098f
   3074c:	fb                   	sti
   3074d:	e4 21                	in     al,0x21
   3074f:	66 50                	push   ax
   30751:	c7 05 27 1e 02 00 00 	mov    DWORD PTR ds:0x21e27,0x0
   30758:	00 00 00
   3075b:	e8 1a 1c 04 00       	call   0x7237a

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
   311e8:	c7 05 f0 19 02 00 00 	mov    DWORD PTR ds:0x219f0,0x0
   311ef:	00 00 00
   311f2:	80 3d 0c 2f 02 00 01 	cmp    BYTE PTR ds:0x22f0c,0x1
   311f9:	75 0d                	jne    0x31208
   311fb:	e4 21                	in     al,0x21
   311fd:	66 50                	push   ax
   311ff:	e8 28 e6 ff ff       	call   0x2f82c
   31204:	66 58                	pop    ax
   31206:	e6 21                	out    0x21,al
   31208:	8b 15 5b 31 02 00    	mov    edx,DWORD PTR ds:0x2315b
   3120e:	e8 09 ff ff ff       	call   0x3111c
   31213:	0f 82 71 02 00 00    	jb     0x3148a
   31219:	a0 03 2f 02 00       	mov    al,ds:0x22f03
   3121e:	a2 da 20 02 00       	mov    ds:0x220da,al
   31223:	a0 fa 2e 02 00       	mov    al,ds:0x22efa
   31228:	a2 83 26 08 00       	mov    ds:0x82683,al
   3122d:	66 a1 fb 2e 02 00    	mov    ax,ds:0x22efb
   31233:	66 a3 85 26 08 00    	mov    ds:0x82685,ax
   31239:	a0 fd 2e 02 00       	mov    al,ds:0x22efd
   3123e:	a2 89 26 08 00       	mov    ds:0x82689,al
   31243:	a0 fe 2e 02 00       	mov    al,ds:0x22efe
   31248:	a2 8b 26 08 00       	mov    ds:0x8268b,al
   3124d:	66 a1 ff 2e 02 00    	mov    ax,ds:0x22eff
   31253:	66 a3 87 26 08 00    	mov    ds:0x82687,ax
   31259:	0f b6 05 04 2f 02 00 	movzx  eax,BYTE PTR ds:0x22f04
   31260:	a3 a1 26 08 00       	mov    ds:0x826a1,eax
   31265:	c7 05 9d 26 08 00 04 	mov    DWORD PTR ds:0x8269d,0x4
   3126c:	00 00 00
   3126f:	80 3d 01 2f 02 00 00 	cmp    BYTE PTR ds:0x22f01,0x0
   31276:	75 0a                	jne    0x31282
   31278:	c7 05 9d 26 08 00 00 	mov    DWORD PTR ds:0x8269d,0x0
   3127f:	00 00 00
   31282:	a1 9d 26 08 00       	mov    eax,ds:0x8269d
   31287:	03 05 a1 26 08 00    	add    eax,DWORD PTR ds:0x826a1
   3128d:	83 f8 00             	cmp    eax,0x0
   31290:	75 07                	jne    0x31299
   31292:	c6 05 83 26 08 00 00 	mov    BYTE PTR ds:0x82683,0x0
   31299:	80 3d 83 26 08 00 00 	cmp    BYTE PTR ds:0x82683,0x0
   312a0:	74 28                	je     0x312ca
   312a2:	b8 00 00 00 00       	mov    eax,0x0
   312a7:	8a 15 02 2f 02 00    	mov    dl,BYTE PTR ds:0x22f02
   312ad:	3b 05 9d 26 08 00    	cmp    eax,DWORD PTR ds:0x8269d
   312b3:	73 09                	jae    0x312be
   312b5:	e8 5d 5e 06 00       	call   0x97117
   312ba:	fe c0                	inc    al
   312bc:	eb ef                	jmp    0x312ad
   312be:	0f b6 05 05 2f 02 00 	movzx  eax,BYTE PTR ds:0x22f05
   312c5:	a3 99 26 08 00       	mov    ds:0x82699,eax
   312ca:	a0 06 2f 02 00       	mov    al,ds:0x22f06
   312cf:	a2 14 29 05 00       	mov    ds:0x52914,al
   312d4:	a0 07 2f 02 00       	mov    al,ds:0x22f07
   312d9:	a2 15 29 05 00       	mov    ds:0x52915,al
   312de:	a0 08 2f 02 00       	mov    al,ds:0x22f08
   312e3:	a2 16 29 05 00       	mov    ds:0x52916,al
   312e8:	a0 09 2f 02 00       	mov    al,ds:0x22f09
   312ed:	a2 17 29 05 00       	mov    ds:0x52917,al
   312f2:	a0 0a 2f 02 00       	mov    al,ds:0x22f0a
   312f7:	a2 18 29 05 00       	mov    ds:0x52918,al
   312fc:	a0 0b 2f 02 00       	mov    al,ds:0x22f0b
   31301:	a2 19 29 05 00       	mov    ds:0x52919,al
   31306:	83 3d f0 19 02 00 01 	cmp    DWORD PTR ds:0x219f0,0x1
   3130d:	0f 85 84 00 00 00    	jne    0x31397
   31313:	c6 05 45 10 02 00 00 	mov    BYTE PTR ds:0x21045,0x0
   3131a:	a0 0e 2f 02 00       	mov    al,ds:0x22f0e
   3131f:	a2 20 1a 02 00       	mov    ds:0x21a20,al
   31324:	a0 0f 2f 02 00       	mov    al,ds:0x22f0f
   31329:	a2 21 1a 02 00       	mov    ds:0x21a21,al
   3132e:	a0 10 2f 02 00       	mov    al,ds:0x22f10
   31333:	a2 22 1a 02 00       	mov    ds:0x21a22,al
   31338:	a0 11 2f 02 00       	mov    al,ds:0x22f11
   3133d:	a2 23 1a 02 00       	mov    ds:0x21a23,al
   31342:	a0 12 2f 02 00       	mov    al,ds:0x22f12
   31347:	a2 24 1a 02 00       	mov    ds:0x21a24,al
   3134c:	a0 13 2f 02 00       	mov    al,ds:0x22f13
   31351:	a2 25 1a 02 00       	mov    ds:0x21a25,al
   31356:	a0 14 2f 02 00       	mov    al,ds:0x22f14
   3135b:	a2 26 1a 02 00       	mov    ds:0x21a26,al
   31360:	a0 15 2f 02 00       	mov    al,ds:0x22f15
   31365:	a2 27 1a 02 00       	mov    ds:0x21a27,al
   3136a:	a0 16 2f 02 00       	mov    al,ds:0x22f16
   3136f:	a2 28 1a 02 00       	mov    ds:0x21a28,al
   31374:	a0 17 2f 02 00       	mov    al,ds:0x22f17
   31379:	a2 29 1a 02 00       	mov    ds:0x21a29,al
   3137e:	a0 18 2f 02 00       	mov    al,ds:0x22f18
   31383:	a2 2a 1a 02 00       	mov    ds:0x21a2a,al
   31388:	a0 19 2f 02 00       	mov    al,ds:0x22f19
   3138d:	a2 2b 1a 02 00       	mov    ds:0x21a2b,al
   31392:	e9 a2 00 00 00       	jmp    0x31439
   31397:	a0 0d 2f 02 00       	mov    al,ds:0x22f0d
   3139c:	a2 45 10 02 00       	mov    ds:0x21045,al
   313a1:	a0 0e 2f 02 00       	mov    al,ds:0x22f0e
   313a6:	a2 47 10 02 00       	mov    ds:0x21047,al
   313ab:	a0 0f 2f 02 00       	mov    al,ds:0x22f0f
   313b0:	a2 49 10 02 00       	mov    ds:0x21049,al
   313b5:	a0 10 2f 02 00       	mov    al,ds:0x22f10
   313ba:	a2 4b 10 02 00       	mov    ds:0x2104b,al
   313bf:	a0 11 2f 02 00       	mov    al,ds:0x22f11
   313c4:	a2 4d 10 02 00       	mov    ds:0x2104d,al
   313c9:	a0 12 2f 02 00       	mov    al,ds:0x22f12
   313ce:	a2 4f 10 02 00       	mov    ds:0x2104f,al
   313d3:	a0 13 2f 02 00       	mov    al,ds:0x22f13
   313d8:	a2 51 10 02 00       	mov    ds:0x21051,al
   313dd:	a0 14 2f 02 00       	mov    al,ds:0x22f14
   313e2:	a2 53 10 02 00       	mov    ds:0x21053,al
   313e7:	a0 15 2f 02 00       	mov    al,ds:0x22f15
   313ec:	a2 55 10 02 00       	mov    ds:0x21055,al
   313f1:	66 a1 1a 2f 02 00    	mov    ax,ds:0x22f1a
   313f7:	66 a3 7b 10 02 00    	mov    ds:0x2107b,ax
   313fd:	66 a1 1c 2f 02 00    	mov    ax,ds:0x22f1c
   31403:	66 a3 81 10 02 00    	mov    ds:0x21081,ax
   31409:	66 a1 1e 2f 02 00    	mov    ax,ds:0x22f1e
   3140f:	66 a3 7d 10 02 00    	mov    ds:0x2107d,ax
   31415:	66 a1 20 2f 02 00    	mov    ax,ds:0x22f20
   3141b:	66 a3 83 10 02 00    	mov    ds:0x21083,ax
   31421:	66 a1 22 2f 02 00    	mov    ax,ds:0x22f22
   31427:	66 a3 7f 10 02 00    	mov    ds:0x2107f,ax
   3142d:	66 a1 24 2f 02 00    	mov    ax,ds:0x22f24
   31433:	66 a3 85 10 02 00    	mov    ds:0x21085,ax
   31439:	a0 34 2f 02 00       	mov    al,ds:0x22f34
   3143e:	a2 ce 81 04 00       	mov    ds:0x481ce,al
   31443:	a0 35 2f 02 00       	mov    al,ds:0x22f35
   31448:	a2 cf 81 04 00       	mov    ds:0x481cf,al
   3144d:	0f b6 05 36 2f 02 00 	movzx  eax,BYTE PTR ds:0x22f36
   31454:	a3 d0 81 04 00       	mov    ds:0x481d0,eax
   31459:	a0 37 2f 02 00       	mov    al,ds:0x22f37
   3145e:	a2 f8 8b 02 00       	mov    ds:0x28bf8,al
   31463:	0f b6 05 38 2f 02 00 	movzx  eax,BYTE PTR ds:0x22f38
   3146a:	a3 b5 31 05 00       	mov    ds:0x531b5,eax
   3146f:	0f b6 05 39 2f 02 00 	movzx  eax,BYTE PTR ds:0x22f39
   31476:	a3 04 40 02 00       	mov    ds:0x24004,eax
   3147b:	0f b6 05 3a 2f 02 00 	movzx  eax,BYTE PTR ds:0x22f3a
   31482:	a3 04 42 01 00       	mov    ds:0x14204,eax
   31487:	61                   	popa
   31488:	f8                   	clc
   31489:	c3                   	ret
   3148a:	61                   	popa
   3148b:	f9                   	stc
   3148c:	c3                   	ret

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

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0007237a <.data+0x7237a>:
   7237a:	a1 49 01 00 00       	mov    eax,ds:0x149
   7237f:	05 00 70 16 00       	add    eax,0x167000
   72384:	83 c0 10             	add    eax,0x10
   72387:	83 e0 f0             	and    eax,0xfffffff0
   7238a:	a3 42 45 06 00       	mov    ds:0x64542,eax
   7238f:	be 0e 45 06 00       	mov    esi,0x6450e
   72394:	bf 46 45 06 00       	mov    edi,0x64546
   72399:	b9 0d 00 00 00       	mov    ecx,0xd
   7239e:	ab                   	stos   DWORD PTR es:[edi],eax
   7239f:	03 06                	add    eax,DWORD PTR [esi]
   723a1:	83 c6 04             	add    esi,0x4
   723a4:	e2 f8                	loop   0x7239e
   723a6:	e8 0e ec fe ff       	call   0x60fb9
   723ab:	e8 78 4e ff ff       	call   0x67228
   723b0:	e8 5d 5b ff ff       	call   0x67f12
   723b5:	e8 ee 38 00 00       	call   0x75ca8

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00075ca8 <.data+0x75ca8>:
   75ca8:	c7 05 ec 0f 03 00 00 	mov    DWORD PTR ds:0x30fec,0x0
   75caf:	00 00 00
   75cb2:	c7 05 f0 0f 03 00 00 	mov    DWORD PTR ds:0x30ff0,0x0
   75cb9:	00 00 00
   75cbc:	c7 05 ce 0f 03 00 00 	mov    DWORD PTR ds:0x30fce,0x0
   75cc3:	00 00 00
   75cc6:	c7 05 f4 0f 03 00 00 	mov    DWORD PTR ds:0x30ff4,0x0
   75ccd:	00 00 00
   75cd0:	c7 05 f8 0f 03 00 62 	mov    DWORD PTR ds:0x30ff8,0x62
   75cd7:	00 00 00
   75cda:	c7 05 f2 84 06 00 fe 	mov    DWORD PTR ds:0x684f2,0x684fe
   75ce1:	84 06 00
   75ce4:	ba 52 84 06 00       	mov    edx,0x68452
   75ce9:	e8 cc 82 f9 ff       	call   0xdfba
   75cee:	0f 82 b1 02 00 00    	jb     0x75fa5
   75cf4:	e8 5b 83 f9 ff       	call   0xe054
   75cf9:	3d d0 20 00 00       	cmp    eax,0x20d0
   75cfe:	0f 8d a8 02 00 00    	jge    0x75fac
   75d04:	ba fe 84 06 00       	mov    edx,0x684fe
   75d09:	8b c8                	mov    ecx,eax
   75d0b:	e8 85 83 f9 ff       	call   0xe095
   75d10:	0f 82 8f 02 00 00    	jb     0x75fa5
   75d16:	e8 27 83 f9 ff       	call   0xe042
   75d1b:	ba 72 84 06 00       	mov    edx,0x68472
   75d20:	e8 95 82 f9 ff       	call   0xdfba
   75d25:	0f 82 7a 02 00 00    	jb     0x75fa5
   75d2b:	e8 24 83 f9 ff       	call   0xe054
   75d30:	3d 00 12 00 00       	cmp    eax,0x1200
   75d35:	0f 8d 78 02 00 00    	jge    0x75fb3
   75d3b:	ba 1e a3 04 00       	mov    edx,0x4a31e
   75d40:	8b c8                	mov    ecx,eax
   75d42:	e8 4e 83 f9 ff       	call   0xe095
   75d47:	0f 82 58 02 00 00    	jb     0x75fa5
   75d4d:	e8 f0 82 f9 ff       	call   0xe042
   75d52:	ba 62 84 06 00       	mov    edx,0x68462
   75d57:	e8 5e 82 f9 ff       	call   0xdfba
   75d5c:	0f 82 43 02 00 00    	jb     0x75fa5
   75d62:	e8 ed 82 f9 ff       	call   0xe054
   75d67:	3d d0 07 00 00       	cmp    eax,0x7d0
   75d6c:	0f 8d 48 02 00 00    	jge    0x75fba
   75d72:	ba 1e b5 04 00       	mov    edx,0x4b51e
   75d77:	8b c8                	mov    ecx,eax
   75d79:	e8 17 83 f9 ff       	call   0xe095
   75d7e:	0f 82 21 02 00 00    	jb     0x75fa5
   75d84:	e8 b9 82 f9 ff       	call   0xe042
   75d89:	ba 82 84 06 00       	mov    edx,0x68482
   75d8e:	e8 27 82 f9 ff       	call   0xdfba
   75d93:	0f 82 0c 02 00 00    	jb     0x75fa5
   75d99:	e8 b6 82 f9 ff       	call   0xe054
   75d9e:	3d 00 38 00 00       	cmp    eax,0x3800
   75da3:	0f 8f 18 02 00 00    	jg     0x75fc1
   75da9:	ba ce a5 06 00       	mov    edx,0x6a5ce
   75dae:	8b c8                	mov    ecx,eax
   75db0:	e8 e0 82 f9 ff       	call   0xe095
   75db5:	0f 82 ea 01 00 00    	jb     0x75fa5
   75dbb:	e8 82 82 f9 ff       	call   0xe042
   75dc0:	be fe 84 06 00       	mov    esi,0x684fe
   75dc5:	66 83 3e ff          	cmp    WORD PTR [esi],0xffff
   75dc9:	74 05                	je     0x75dd0
   75dcb:	83 c6 0e             	add    esi,0xe
   75dce:	eb f5                	jmp    0x75dc5

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00075fa5 <.data+0x75fa5>:
   75fa5:	b8 22 82 06 00       	mov    eax,0x68222
   75faa:	eb 1c                	jmp    0x75fc8
   75fac:	b8 4b 82 06 00       	mov    eax,0x6824b
   75fb1:	eb 15                	jmp    0x75fc8
   75fb3:	b8 65 82 06 00       	mov    eax,0x68265
   75fb8:	eb 0e                	jmp    0x75fc8
   75fba:	b8 83 82 06 00       	mov    eax,0x68283
   75fbf:	eb 07                	jmp    0x75fc8
   75fc1:	b8 a3 82 06 00       	mov    eax,0x682a3
   75fc6:	eb 00                	jmp    0x75fc8
   75fc8:	bf 00 50 0a 00       	mov    edi,0xa5000
   75fcd:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   75fd3:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   75fda:	46 01 00
   75fdd:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   75fe4:	00 00 00
   75fe7:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   75fee:	00 00 00
   75ff1:	e8 37 c1 fa ff       	call   0x2212d
   75ff6:	66 c7 05 01 82 06 00 	mov    WORD PTR ds:0x68201,0x1
   75ffd:	01 00
   75fff:	eb c7                	jmp    0x75fc8

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000e3cb <.data+0xe3cb>:
    e3cb:	50                   	push   eax
    e3cc:	52                   	push   edx
    e3cd:	b8 02 3d 00 00       	mov    eax,0x3d02
    e3d2:	cd 21                	int    0x21
    e3d4:	72 0a                	jb     0xe3e0
    e3d6:	a3 a0 01 00 00       	mov    ds:0x1a0,eax
    e3db:	e8 62 fc ff ff       	call   0xe042
    e3e0:	5a                   	pop    edx
    e3e1:	58                   	pop    eax
    e3e2:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003116b <.data+0x3116b>:
   3116b:	60                   	pusha
   3116c:	ba 4d 31 02 00       	mov    edx,0x2314d
   31171:	e8 44 ce fd ff       	call   0xdfba
   31176:	ba 4d 2f 02 00       	mov    edx,0x22f4d
   3117b:	b9 00 02 00 00       	mov    ecx,0x200
   31180:	e8 10 cf fd ff       	call   0xe095
   31185:	e8 b8 ce fd ff       	call   0xe042
   3118a:	bf 4d 2f 02 00       	mov    edi,0x22f4d
   3118f:	89 3d 57 31 02 00    	mov    DWORD PTR ds:0x23157,edi
   31195:	b0 0d                	mov    al,0xd
   31197:	e8 f4 fd ff ff       	call   0x30f90
   3119c:	8b f8                	mov    edi,eax
   3119e:	c6 07 00             	mov    BYTE PTR [edi],0x0
   311a1:	83 c7 02             	add    edi,0x2
   311a4:	89 3d 5b 31 02 00    	mov    DWORD PTR ds:0x2315b,edi
   311aa:	b0 0d                	mov    al,0xd
   311ac:	e8 df fd ff ff       	call   0x30f90
   311b1:	8b f8                	mov    edi,eax
   311b3:	c6 07 00             	mov    BYTE PTR [edi],0x0
   311b6:	83 c7 02             	add    edi,0x2
   311b9:	61                   	popa
   311ba:	c3                   	ret
