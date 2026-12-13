# WorldRal/ROAD.EXE SHA-256 3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a
# Patched EXE file offsets, x86 32-bit Intel syntax. Selected instructions only.

# scene entry and control block
# range [0xde00, 0xde05)
de00:	e9 98 28 02 00                                  	jmp    0x3069d
# range [0x671e6, 0x67228)
671ed:	be 00 00 0a 00                                  	mov    esi,0xa0000
671f8:	81 c6 00 fa 00 00                               	add    esi,0xfa00
671fe:	b9 08 00 00 00                                  	mov    ecx,0x8
67203:	83 c6 18                                        	add    esi,0x18
67208:	81 7e 13 78 56 34 12                            	cmp    DWORD PTR [esi+0x13],0x12345678
6720f:	75 0a                                           	jne    0x6721b
67211:	8b 46 07                                        	mov    eax,DWORD PTR [esi+0x7]
67214:	a3 da 93 05 00                                  	mov    ds:0x593da,eax

# resource naming and song selection
# range [0x67f12, 0x67f60)
67f12:	a1 da 93 05 00                                  	mov    eax,ds:0x593da
67f4a:	a1 da 93 05 00                                  	mov    eax,ds:0x593da
67f51:	86 c4                                           	xchg   ah,al
67f53:	05 30 30 00 00                                  	add    eax,0x3030
67f5d:	66 ab                                           	stos   WORD PTR es:[edi],ax
# range [0x680d8, 0x680f4)
680d8:	a1 da 93 05 00                                  	mov    eax,ds:0x593da
680df:	0f b6 dc                                        	movzx  ebx,ah
680e7:	0f b6 83 cf b8 05 00                            	movzx  eax,BYTE PTR [ebx+0x5b8cf]
680ee:	a3 27 1e 02 00                                  	mov    ds:0x21e27,eax

# clock, dispatch and stream callback
# range [0x308f0, 0x30918)
308f0:	66 83 3d 01 82 06 00 00                         	cmp    WORD PTR ds:0x68201,0x0
308f8:	75 0a                                           	jne    0x30904
308fa:	e8 6f da fd ff                                  	call   0xe36e
308ff:	e8 5e 61 07 00                                  	call   0xa6a62
30904:	80 3d 1a 2b 02 00 01                            	cmp    BYTE PTR ds:0x22b1a,0x1
3090d:	80 3d 18 2b 02 00 01                            	cmp    BYTE PTR ds:0x22b18,0x1
30916:	eb d8                                           	jmp    0x308f0
# range [0xe36e, 0xe3ac)
e376:	66 3b 05 fe 41 01 00                            	cmp    ax,WORD PTR ds:0x141fe
e37d:	74 f7                                           	je     0xe376
e37f:	0f b7 05 fe 41 01 00                            	movzx  eax,WORD PTR ds:0x141fe
e39c:	a3 00 42 01 00                                  	mov    ds:0x14200,eax
e3a1:	66 c7 05 fe 41 01 00 00 00                      	mov    WORD PTR ds:0x141fe,0x0
# range [0xa6a62, 0xa6a75)
a6a68:	e8 6a 06 00 00                                  	call   0xa70d7
a6a70:	e9 d7 b9 fc ff                                  	jmp    0x7244c

# display, simulation and finish dispatch
# range [0x7244c, 0x7253c)
72464:	e8 eb 4e ff ff                                  	call   0x67354
7247a:	83 3d 3c 47 06 00 02                            	cmp    DWORD PTR ds:0x6473c,0x2
72481:	7c 05                                           	jl     0x72488
72483:	e8 a1 50 fe ff                                  	call   0x57529
72488:	83 3d 80 9f 05 00 01                            	cmp    DWORD PTR ds:0x59f80,0x1
7248f:	74 64                                           	je     0x724f5
72496:	e8 3d ba fe ff                                  	call   0x5ded8
724e6:	e8 99 58 ff ff                                  	call   0x67d84
724eb:	e8 ee 54 ff ff                                  	call   0x679de
72535:	ff 05 3c 47 06 00                               	inc    DWORD PTR ds:0x6473c

# car records and source of controls
# range [0x5ded8, 0x5dfe7)
5ded8:	be 98 f6 04 00                                  	mov    esi,0x4f698
5dedd:	b9 08 00 00 00                                  	mov    ecx,0x8
5defa:	8b 86 cc 00 00 00                               	mov    eax,DWORD PTR [esi+0xcc]
5df05:	0f ba e0 00                                     	bt     eax,0x0
5df09:	0f 83 a2 00 00 00                               	jae    0x5dfb1
5df0f:	0f ba e0 01                                     	bt     eax,0x1
5df13:	0f 83 98 00 00 00                               	jae    0x5dfb1
5df19:	0f b6 1d 14 29 05 00                            	movzx  ebx,BYTE PTR ds:0x52914
5df20:	80 bb e3 05 00 00 00                            	cmp    BYTE PTR [ebx+0x5e3],0x0
5df29:	0d 00 00 00 20                                  	or     eax,0x20000000
5dfb1:	89 86 cc 00 00 00                               	mov    DWORD PTR [esi+0xcc],eax
5dfb7:	0f ba e0 00                                     	bt     eax,0x0
5dfbb:	72 05                                           	jb     0x5dfc2
5dfbd:	e8 5d bd 00 00                                  	call   0x69d1f
5dfc2:	e8 ba 38 fd ff                                  	call   0x31881
5dfc7:	e8 af 03 00 00                                  	call   0x5e37b
5dfd6:	81 c6 48 01 00 00                               	add    esi,0x148

# distance, timing and individual finish
# range [0x5f8aa, 0x5f9ca)
5f8b2:	01 46 28                                        	add    DWORD PTR [esi+0x28],eax
5f8b5:	11 5e 24                                        	adc    DWORD PTR [esi+0x24],ebx
5f8db:	39 46 24                                        	cmp    DWORD PTR [esi+0x24],eax
5f8de:	0f 8c 80 00 00 00                               	jl     0x5f964
5f8f9:	66 ff 86 a2 00 00 00                            	inc    WORD PTR [esi+0xa2]
5f900:	29 46 24                                        	sub    DWORD PTR [esi+0x24],eax
5f903:	8b 86 d8 00 00 00                               	mov    eax,DWORD PTR [esi+0xd8]
5f91a:	66 83 be a2 00 00 00 01                         	cmp    WORD PTR [esi+0xa2],0x1
5f934:	89 86 e0 00 00 00                               	mov    DWORD PTR [esi+0xe0],eax
5f93a:	c7 86 d8 00 00 00 00 00 00 00                   	mov    DWORD PTR [esi+0xd8],0x0
5f975:	66 39 9e a2 00 00 00                            	cmp    WORD PTR [esi+0xa2],bx
5f97c:	7f 22                                           	jg     0x5f9a0
5f988:	a1 00 42 01 00                                  	mov    eax,ds:0x14200
5f98d:	01 86 d4 00 00 00                               	add    DWORD PTR [esi+0xd4],eax
5f998:	01 86 d8 00 00 00                               	add    DWORD PTR [esi+0xd8],eax
5f9a0:	83 be e4 00 00 00 ff                            	cmp    DWORD PTR [esi+0xe4],0xffffffff
5f9c3:	89 86 e4 00 00 00                               	mov    DWORD PTR [esi+0xe4],eax

# field finish
# range [0x67d84, 0x67e27)
67d89:	b9 08 00 00 00                                  	mov    ecx,0x8
67d97:	83 be e4 00 00 00 ff                            	cmp    DWORD PTR [esi+0xe4],0xffffffff
67da0:	43                                              	inc    ebx
67dab:	66 c7 05 50 95 05 00 01 00                      	mov    WORD PTR ds:0x59550,0x1
67db4:	81 c6 48 01 00 00                               	add    esi,0x148
67dbd:	83 fb 03                                        	cmp    ebx,0x3
67dce:	66 c7 05 52 95 05 00 02 00                      	mov    WORD PTR ds:0x59552,0x2
67de1:	66 c7 05 52 95 05 00 01 00                      	mov    WORD PTR ds:0x59552,0x1

# start timer and result transfer
# range [0x67257, 0x67275)
67257:	c7 05 de 93 05 00 d2 00 00 00                   	mov    DWORD PTR ds:0x593de,0xd2
# range [0x679de, 0x67a0e)
679de:	81 3d c0 0f 03 00 00 00 02 00                   	cmp    DWORD PTR ds:0x30fc0,0x20000
# range [0x32656, 0x326ce)
32672:	8b 83 d4 00 00 00                               	mov    eax,DWORD PTR [ebx+0xd4]
32678:	89 47 10                                        	mov    DWORD PTR [edi+0x10],eax
3267b:	8b 83 e0 00 00 00                               	mov    eax,DWORD PTR [ebx+0xe0]
32681:	89 47 14                                        	mov    DWORD PTR [edi+0x14],eax
32687:	83 c7 18                                        	add    edi,0x18
326a9:	c7 47 0b 06 00 00 00                            	mov    DWORD PTR [edi+0xb],0x6
# range [0x324b1, 0x324db)
324d3:	c7 47 0b 01 00 00 00                            	mov    DWORD PTR [edi+0xb],0x1
# range [0x30959, 0x3096e)
30959:	80 3d 18 2b 02 00 01                            	cmp    BYTE PTR ds:0x22b18,0x1
30962:	c6 05 18 2b 02 00 00                            	mov    BYTE PTR ds:0x22b18,0x0
30969:	e9 de fd ff ff                                  	jmp    0x3074c
# range [0xe0dd, 0xe0e1)
e0dd:	b4 4c                                           	mov    ah,0x4c
e0df:	cd 21                                           	int    0x21
