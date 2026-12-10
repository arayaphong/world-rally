
build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

0001461c <.data+0x1461c>:
   1461c:	c7 05 14 48 02 00 6d 65 6c 00                   	mov    DWORD PTR ds:0x24814,0x6c656d
   14626:	60                                              	pusha
   14627:	be b1 47 02 00                                  	mov    esi,0x247b1
   1462c:	b9 63 00 00 00                                  	mov    ecx,0x63
   14631:	33 c0                                           	xor    eax,eax
   14633:	ac                                              	lods   al,BYTE PTR ds:[esi]
   14634:	bf b1 46 02 00                                  	mov    edi,0x246b1
   14639:	03 f8                                           	add    edi,eax
   1463b:	b8 63 00 00 00                                  	mov    eax,0x63
   14640:	2b c1                                           	sub    eax,ecx
   14642:	88 07                                           	mov    BYTE PTR [edi],al
   14644:	49                                              	dec    ecx
   14645:	75 ec                                           	jne    0x14633
   14647:	61                                              	popa
   14648:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00014818 <.data+0x14818>:
   14818:	e8 ff fd ff ff                                  	call   0x1461c
   1481d:	be cf 48 02 00                                  	mov    esi,0x248cf
   14822:	8d 56 04                                        	lea    edx,[esi+0x4]
   14825:	e8 d8 bc fe ff                                  	call   0x502
   1482a:	72 1c                                           	jb     0x14848
   1482c:	e8 42 bd fe ff                                  	call   0x573
   14831:	8b c8                                           	mov    ecx,eax
   14833:	8b 16                                           	mov    edx,DWORD PTR [esi]
   14835:	e8 7a bd fe ff                                  	call   0x5b4
   1483a:	e8 22 bd fe ff                                  	call   0x561
   1483f:	83 c6 16                                        	add    esi,0x16
   14842:	83 3e ff                                        	cmp    DWORD PTR [esi],0xffffffff
   14845:	75 db                                           	jne    0x14822
   14847:	c3                                              	ret

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386

Contents of section .text:
 248cf 44 49020064 6174615c 666f6e74 387838 DI..data\font8x8
 248df 32 2e636f64 00346f02 00646174 615c66 2.cod.4o..data\f
 248ef 6f 6e743878 31362e63 6f6400d8 770200 ont8x16.cod..w..
 248ff 64 6174615c 666f6e31 36783136 2e636f data\fon16x16.co
 2490f 64 0090ad02 00646174 615c7370 643136 d.....data\spd16
 2491f 78 31362e63 6f640054 bc020064 617461 x16.cod.T...data
 2492f 5c 666e7433 32783332 2e636f64 00ffff \fnt32x32.cod...
 2493f ff ff87db                            ....

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

0004492d <.data+0x4492d>:
   4492d:	60                                              	pusha
   4492e:	ba ea 48 05 00                                  	mov    edx,0x548ea
   44933:	e8 ca bb fb ff                                  	call   0x502
   44938:	e8 36 bc fb ff                                  	call   0x573
   4493d:	8b c8                                           	mov    ecx,eax
   4493f:	8b 15 44 00 01 00                               	mov    edx,DWORD PTR ds:0x10044
   44945:	89 15 56 45 03 00                               	mov    DWORD PTR ds:0x34556,edx
   4494b:	e8 64 bc fb ff                                  	call   0x5b4
   44950:	01 05 44 00 01 00                               	add    DWORD PTR ds:0x10044,eax
   44956:	e8 06 bc fb ff                                  	call   0x561
   4495b:	a1 56 45 03 00                                  	mov    eax,ds:0x34556
   44960:	05 20 03 00 00                                  	add    eax,0x320
   44965:	b9 00 00 00 00                                  	mov    ecx,0x0
   4496a:	89 04 8d fd 48 05 00                            	mov    DWORD PTR [ecx*4+0x548fd],eax
   44971:	05 00 01 00 00                                  	add    eax,0x100
   44976:	41                                              	inc    ecx
   44977:	83 f9 08                                        	cmp    ecx,0x8
   4497a:	7c ee                                           	jl     0x4496a
   4497c:	a3 1d 49 05 00                                  	mov    ds:0x5491d,eax
   44981:	a3 21 49 05 00                                  	mov    ds:0x54921,eax
   44986:	a3 25 49 05 00                                  	mov    ds:0x54925,eax
   4498b:	05 00 01 00 00                                  	add    eax,0x100
   44990:	a3 29 49 05 00                                  	mov    ds:0x54929,eax
   44995:	05 00 01 00 00                                  	add    eax,0x100
   4499a:	a3 d4 4b 05 00                                  	mov    ds:0x54bd4,eax
   4499f:	05 00 02 00 00                                  	add    eax,0x200
   449a4:	a3 d8 4b 05 00                                  	mov    ds:0x54bd8,eax
   449a9:	61                                              	popa
   449aa:	c3                                              	ret

build/hiscore/analysis/image.bin:     file format binary


Disassembly of section .data:

00045bca <.data+0x45bca>:
   45bca:	c7 05 98 85 05 00 bc 85 05 00                   	mov    DWORD PTR ds:0x58598,0x585bc
   45bd4:	c7 05 7c 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d7c,0x55d8c
   45bde:	c7 05 80 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d80,0x55d8c
   45be8:	c7 05 84 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d84,0x55d8c
   45bf2:	c7 05 88 5d 05 00 8c 5d 05 00                   	mov    DWORD PTR ds:0x55d88,0x55d8c
   45bfc:	ba 1d 5c 05 00                                  	mov    edx,0x55c1d
   45c01:	e8 fc a8 fb ff                                  	call   0x502
   45c06:	e8 68 a9 fb ff                                  	call   0x573
   45c0b:	8b c8                                           	mov    ecx,eax
   45c0d:	ba 78 62 05 00                                  	mov    edx,0x56278
   45c12:	e8 9d a9 fb ff                                  	call   0x5b4
   45c17:	e8 45 a9 fb ff                                  	call   0x561
   45c1c:	c3                                              	ret
