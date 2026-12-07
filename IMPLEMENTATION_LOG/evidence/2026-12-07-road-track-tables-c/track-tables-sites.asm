
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00075dc0 <.data+0x75dc0>:
   75dc0:	be fe 84 06 00       	mov    esi,0x684fe
   75dc5:	66 83 3e ff          	cmp    WORD PTR [esi],0xffff
   75dc9:	74 05                	je     0x75dd0
   75dcb:	83 c6 0e             	add    esi,0xe
   75dce:	eb f5                	jmp    0x75dc5
   75dd0:	89 35 f6 84 06 00    	mov    DWORD PTR ds:0x684f6,esi
   75dd6:	81 ee fe 84 06 00    	sub    esi,0x684fe
   75ddc:	8b c6                	mov    eax,esi
   75dde:	99                   	cdq
   75ddf:	bb 0e 00 00 00       	mov    ebx,0xe
   75de4:	f7 fb                	idiv   ebx
   75de6:	a3 fa 84 06 00       	mov    ds:0x684fa,eax
   75deb:	c7 05 64 80 06 00 00 	mov    DWORD PTR ds:0x68064,0x0
   75df2:	00 00 00
   75df5:	66 c7 05 60 80 06 00 	mov    WORD PTR ds:0x68060,0x0
   75dfc:	00 00
   75dfe:	66 c7 05 62 80 06 00 	mov    WORD PTR ds:0x68062,0x0
   75e05:	00 00
   75e07:	c7 05 d8 84 06 00 f0 	mov    DWORD PTR ds:0x684d8,0x684f0
   75e0e:	84 06 00
   75e11:	c7 05 d4 84 06 00 00 	mov    DWORD PTR ds:0x684d4,0x0
   75e18:	00 00 00
   75e1b:	c7 05 12 49 06 00 00 	mov    DWORD PTR ds:0x64912,0x0
   75e22:	00 00 00
   75e25:	8b 35 46 45 06 00    	mov    esi,DWORD PTR ds:0x64546
   75e2b:	83 c6 20             	add    esi,0x20
   75e2e:	89 35 0e 49 06 00    	mov    DWORD PTR ds:0x6490e,esi
   75e34:	c7 05 c8 0f 03 00 00 	mov    DWORD PTR ds:0x30fc8,0x0
   75e3b:	00 00 00
   75e3e:	66 c7 05 10 0c 03 00 	mov    WORD PTR ds:0x30c10,0x0
   75e45:	00 00
   75e47:	c7 05 c0 0f 03 00 00 	mov    DWORD PTR ds:0x30fc0,0xc80000
   75e4e:	00 c8 00
   75e51:	66 c7 05 3e 43 02 00 	mov    WORD PTR ds:0x2433e,0xffff
   75e58:	ff ff
   75e5a:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00075823 <.data+0x75823>:
   75823:	bf a4 7a 06 00       	mov    edi,0x67aa4
   75828:	b8 ce a5 06 00       	mov    eax,0x6a5ce
   7582d:	ab                   	stos   DWORD PTR es:[edi],eax
   7582e:	81 ff a4 7e 06 00    	cmp    edi,0x67ea4
   75834:	7d 23                	jge    0x75859
   75836:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   7583a:	75 0b                	jne    0x75847
   7583c:	83 c0 02             	add    eax,0x2
   7583f:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   75843:	74 07                	je     0x7584c
   75845:	eb e6                	jmp    0x7582d
   75847:	83 c0 08             	add    eax,0x8
   7584a:	eb ea                	jmp    0x75836
   7584c:	c7 07 ff ff ff ff    	mov    DWORD PTR [edi],0xffffffff
   75852:	89 3d a0 7a 06 00    	mov    DWORD PTR ds:0x67aa0,edi
   75858:	c3                   	ret
   75859:	bf 00 00 0a 00       	mov    edi,0xa0000
   7585e:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   75864:	b8 8e 7a 06 00       	mov    eax,0x67a8e
   75869:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   75870:	46 01 00
   75873:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   7587a:	00 00 00
   7587d:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   75884:	00 00 00
   75887:	e8 a1 c8 fa ff       	call   0x2212d
   7588c:	eb cb                	jmp    0x75859

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067095 <.data+0x67095>:
   67095:	c7 05 80 6c 05 00 b4 	mov    DWORD PTR ds:0x56c80,0x570b4
   6709c:	70 05 00
   6709f:	b9 00 10 00 00       	mov    ecx,0x1000
   670a4:	b8 ff ff ff ff       	mov    eax,0xffffffff
   670a9:	bf b4 70 05 00       	mov    edi,0x570b4
   670ae:	f3 66 ab             	rep stos WORD PTR es:[edi],ax
   670b1:	ba 00 00 00 00       	mov    edx,0x0
   670b6:	be fe 84 06 00       	mov    esi,0x684fe
   670bb:	8b 3d 80 6c 05 00    	mov    edi,DWORD PTR ds:0x56c80
   670c1:	0f b7 1e             	movzx  ebx,WORD PTR [esi]
   670c4:	c1 e3 02             	shl    ebx,0x2
   670c7:	81 c3 a4 7a 06 00    	add    ebx,0x67aa4
   670cd:	8b 0b                	mov    ecx,DWORD PTR [ebx]
   670cf:	66 83 39 ff          	cmp    WORD PTR [ecx],0xffff
   670d3:	74 55                	je     0x6712a
   670d5:	66 81 39 00 10       	cmp    WORD PTR [ecx],0x1000
   670da:	7d 49                	jge    0x67125
   670dc:	0f b7 19             	movzx  ebx,WORD PTR [ecx]
   670df:	6b db 24             	imul   ebx,ebx,0x24
   670e2:	81 c3 ee bc 04 00    	add    ebx,0x4bcee
   670e8:	66 8b 03             	mov    ax,WORD PTR [ebx]
   670eb:	66 c1 e8 0c          	shr    ax,0xc
   670ef:	24 0f                	and    al,0xf
   670f1:	3c 04                	cmp    al,0x4
   670f3:	74 06                	je     0x670fb
   670f5:	3c 05                	cmp    al,0x5
   670f7:	74 02                	je     0x670fb
   670f9:	eb 2a                	jmp    0x67125
   670fb:	8b 01                	mov    eax,DWORD PTR [ecx]
   670fd:	89 07                	mov    DWORD PTR [edi],eax
   670ff:	66 8b 41 04          	mov    ax,WORD PTR [ecx+0x4]
   67103:	66 89 47 04          	mov    WORD PTR [edi+0x4],ax
   67107:	0f b7 41 06          	movzx  eax,WORD PTR [ecx+0x6]
   6710b:	03 c2                	add    eax,edx
   6710d:	89 47 06             	mov    DWORD PTR [edi+0x6],eax
   67110:	ff 05 d6 93 05 00    	inc    DWORD PTR ds:0x593d6
   67116:	83 c7 20             	add    edi,0x20
   67119:	81 ff b4 90 05 00    	cmp    edi,0x590b4
   6711f:	74 7e                	je     0x6719f
   67121:	90                   	nop
   67122:	90                   	nop
   67123:	90                   	nop
   67124:	90                   	nop
   67125:	83 c1 08             	add    ecx,0x8
   67128:	eb a5                	jmp    0x670cf
   6712a:	83 c2 40             	add    edx,0x40
   6712d:	83 c6 0e             	add    esi,0xe
   67130:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   67136:	75 89                	jne    0x670c1
   67138:	bf ce a5 06 00       	mov    edi,0x6a5ce
   6713d:	83 3f ff             	cmp    DWORD PTR [edi],0xffffffff
   67140:	74 5c                	je     0x6719e
   67142:	66 83 3f ff          	cmp    WORD PTR [edi],0xffff
   67146:	75 03                	jne    0x6714b
   67148:	83 c7 02             	add    edi,0x2
   6714b:	57                   	push   edi
   6714c:	33 c9                	xor    ecx,ecx
   6714e:	33 d2                	xor    edx,edx
   67150:	57                   	push   edi
   67151:	66 83 3f ff          	cmp    WORD PTR [edi],0xffff
   67155:	74 09                	je     0x67160
   67157:	41                   	inc    ecx
   67158:	83 c2 08             	add    edx,0x8
   6715b:	83 c7 08             	add    edi,0x8
   6715e:	eb f1                	jmp    0x67151
   67160:	5f                   	pop    edi
   67161:	57                   	push   edi
   67162:	66 81 3f 00 10       	cmp    WORD PTR [edi],0x1000
   67167:	7d 1a                	jge    0x67183
   67169:	0f b7 07             	movzx  eax,WORD PTR [edi]
   6716c:	6b c0 24             	imul   eax,eax,0x24
   6716f:	05 ee bc 04 00       	add    eax,0x4bcee
   67174:	66 8b 00             	mov    ax,WORD PTR [eax]
   67177:	66 c1 e8 0c          	shr    ax,0xc
   6717b:	3c 04                	cmp    al,0x4
   6717d:	74 0a                	je     0x67189
   6717f:	3c 05                	cmp    al,0x5
   67181:	74 06                	je     0x67189
   67183:	5f                   	pop    edi
   67184:	83 c7 08             	add    edi,0x8
   67187:	eb 0e                	jmp    0x67197
   67189:	51                   	push   ecx
   6718a:	c1 e1 02             	shl    ecx,0x2
   6718d:	8b f7                	mov    esi,edi
   6718f:	83 c6 08             	add    esi,0x8
   67192:	f3 66 a5             	rep movs WORD PTR es:[edi],WORD PTR ds:[esi]
   67195:	59                   	pop    ecx
   67196:	5f                   	pop    edi
   67197:	e2 c8                	loop   0x67161
   67199:	5f                   	pop    edi
   6719a:	03 fa                	add    edi,edx
   6719c:	eb 9f                	jmp    0x6713d
   6719e:	c3                   	ret
   6719f:	bf 00 00 0a 00       	mov    edi,0xa0000
   671a4:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   671aa:	b8 b6 93 05 00       	mov    eax,0x593b6
   671af:	e8 79 af fb ff       	call   0x2212d
   671b4:	eb e9                	jmp    0x6719f

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00069837 <.data+0x69837>:
   69837:	66 c7 05 8b bb 05 00 	mov    WORD PTR ds:0x5bb8b,0x0
   6983e:	00 00
   69840:	c7 05 f1 ba 05 00 00 	mov    DWORD PTR ds:0x5baf1,0x0
   69847:	00 00 00
   6984a:	c7 05 f5 ba 05 00 00 	mov    DWORD PTR ds:0x5baf5,0x0
   69851:	00 00 00
   69854:	66 c7 05 f9 ba 05 00 	mov    WORD PTR ds:0x5baf9,0xffff
   6985b:	ff ff
   6985d:	bf 03 bb 05 00       	mov    edi,0x5bb03
   69862:	89 3d ff ba 05 00    	mov    DWORD PTR ds:0x5baff,edi
   69868:	b9 10 00 00 00       	mov    ecx,0x10
   6986d:	b8 ff ff ff ff       	mov    eax,0xffffffff
   69872:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   69874:	be fe 84 06 00       	mov    esi,0x684fe
   69879:	ba 03 bb 05 00       	mov    edx,0x5bb03
   6987e:	33 ed                	xor    ebp,ebp
   69880:	33 c9                	xor    ecx,ecx
   69882:	0f b7 1e             	movzx  ebx,WORD PTR [esi]
   69885:	c1 e3 02             	shl    ebx,0x2
   69888:	81 c3 a4 7a 06 00    	add    ebx,0x67aa4
   6988e:	8b 1b                	mov    ebx,DWORD PTR [ebx]
   69890:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
   69894:	74 46                	je     0x698dc
   69896:	0f b7 03             	movzx  eax,WORD PTR [ebx]
   69899:	3d 00 10 00 00       	cmp    eax,0x1000
   6989e:	7d 37                	jge    0x698d7
   698a0:	6b c0 24             	imul   eax,eax,0x24
   698a3:	05 ee bc 04 00       	add    eax,0x4bcee
   698a8:	66 8b 00             	mov    ax,WORD PTR [eax]
   698ab:	66 c1 e8 0c          	shr    ax,0xc
   698af:	66 3d 06 00          	cmp    ax,0x6
   698b3:	75 22                	jne    0x698d7
   698b5:	66 81 7b 04 e8 03    	cmp    WORD PTR [ebx+0x4],0x3e8
   698bb:	7d 1a                	jge    0x698d7
   698bd:	66 81 43 04 00 40    	add    WORD PTR [ebx+0x4],0x4000
   698c3:	89 2a                	mov    DWORD PTR [edx],ebp
   698c5:	0f b7 43 06          	movzx  eax,WORD PTR [ebx+0x6]
   698c9:	01 02                	add    DWORD PTR [edx],eax
   698cb:	89 5a 04             	mov    DWORD PTR [edx+0x4],ebx
   698ce:	83 c2 08             	add    edx,0x8
   698d1:	41                   	inc    ecx
   698d2:	83 f9 10             	cmp    ecx,0x10
   698d5:	74 13                	je     0x698ea
   698d7:	83 c3 08             	add    ebx,0x8
   698da:	eb b4                	jmp    0x69890
   698dc:	83 c5 40             	add    ebp,0x40
   698df:	83 c6 0e             	add    esi,0xe
   698e2:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   698e8:	75 98                	jne    0x69882
   698ea:	89 0d fb ba 05 00    	mov    DWORD PTR ds:0x5bafb,ecx
   698f0:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006071a <.data+0x6071a>:
   6071a:	c6 05 c0 a0 04 00 08 	mov    BYTE PTR ds:0x4a0c0,0x8
   60721:	66 c7 05 0d 2f 05 00 	mov    WORD PTR ds:0x52f0d,0x0
   60728:	00 00
   6072a:	66 c7 05 4c 29 05 00 	mov    WORD PTR ds:0x5294c,0xffff
   60731:	ff ff
   60733:	66 c7 05 4e 29 05 00 	mov    WORD PTR ds:0x5294e,0xffff
   6073a:	ff ff
   6073c:	c7 05 90 31 05 00 94 	mov    DWORD PTR ds:0x53190,0x53194
   60743:	31 05 00
   60746:	e8 09 00 00 00       	call   0x60754
   6074b:	c3                   	ret
	...
   60754:	66 c7 05 ca 29 05 00 	mov    WORD PTR ds:0x529ca,0x0
   6075b:	00 00
   6075d:	be fe 84 06 00       	mov    esi,0x684fe
   60762:	bf cc 29 05 00       	mov    edi,0x529cc
   60767:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   6076d:	74 5a                	je     0x607c9
   6076f:	0f b7 1e             	movzx  ebx,WORD PTR [esi]
   60772:	c1 e3 02             	shl    ebx,0x2
   60775:	81 c3 a4 7a 06 00    	add    ebx,0x67aa4
   6077b:	8b 1b                	mov    ebx,DWORD PTR [ebx]
   6077d:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
   60781:	74 41                	je     0x607c4
   60783:	0f b7 03             	movzx  eax,WORD PTR [ebx]
   60786:	3d 00 10 00 00       	cmp    eax,0x1000
   6078b:	7d 32                	jge    0x607bf
   6078d:	6b c0 24             	imul   eax,eax,0x24
   60790:	05 ee bc 04 00       	add    eax,0x4bcee
   60795:	66 8b 00             	mov    ax,WORD PTR [eax]
   60798:	66 c1 e8 0c          	shr    ax,0xc
   6079c:	66 3d 08 00          	cmp    ax,0x8
   607a0:	75 1d                	jne    0x607bf
   607a2:	89 1f                	mov    DWORD PTR [edi],ebx
   607a4:	c7 47 04 00 00 00 00 	mov    DWORD PTR [edi+0x4],0x0
   607ab:	83 c7 08             	add    edi,0x8
   607ae:	66 ff 05 ca 29 05 00 	inc    WORD PTR ds:0x529ca
   607b5:	66 83 3d ca 29 05 00 	cmp    WORD PTR ds:0x529ca,0x10
   607bc:	10
   607bd:	74 0a                	je     0x607c9
   607bf:	83 c3 08             	add    ebx,0x8
   607c2:	eb b9                	jmp    0x6077d
   607c4:	83 c6 0e             	add    esi,0xe
   607c7:	eb 9e                	jmp    0x60767
   607c9:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005aba4 <.data+0x5aba4>:
   5aba4:	be a4 7a 06 00       	mov    esi,0x67aa4
   5aba9:	33 c9                	xor    ecx,ecx
   5abab:	8b 1e                	mov    ebx,DWORD PTR [esi]
   5abad:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
   5abb1:	74 2b                	je     0x5abde
   5abb3:	0f b7 03             	movzx  eax,WORD PTR [ebx]
   5abb6:	3d 00 10 00 00       	cmp    eax,0x1000
   5abbb:	7d 1c                	jge    0x5abd9
   5abbd:	6b c0 24             	imul   eax,eax,0x24
   5abc0:	05 ee bc 04 00       	add    eax,0x4bcee
   5abc5:	66 8b 00             	mov    ax,WORD PTR [eax]
   5abc8:	66 c1 e8 0c          	shr    ax,0xc
   5abcc:	66 3d 09 00          	cmp    ax,0x9
   5abd0:	75 07                	jne    0x5abd9
   5abd2:	66 81 43 04 c8 00    	add    WORD PTR [ebx+0x4],0xc8
   5abd8:	41                   	inc    ecx
   5abd9:	83 c3 08             	add    ebx,0x8
   5abdc:	eb cf                	jmp    0x5abad
   5abde:	83 c6 04             	add    esi,0x4
   5abe1:	83 3e ff             	cmp    DWORD PTR [esi],0xffffffff
   5abe4:	74 02                	je     0x5abe8
   5abe6:	eb c3                	jmp    0x5abab
   5abe8:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000723b5 <.data+0x723b5>:
   723b5:	e8 ee 38 00 00       	call   0x75ca8
   723ba:	e8 0b 3d 00 00       	call   0x760ca
   723bf:	e8 aa e0 fe ff       	call   0x6046e
   723c4:	e8 01 00 fc ff       	call   0x323ca
   723c9:	e8 c8 4e ff ff       	call   0x67296
   723ce:	e8 a6 e1 fe ff       	call   0x60579
   723d3:	e8 dc 78 ff ff       	call   0x69cb4
   723d8:	e8 c2 3a 00 00       	call   0x75e9f
   723dd:	e8 98 3a 00 00       	call   0x75e7a
   723e2:	e8 6d fb fc ff       	call   0x41f54
   723e7:	e8 44 48 fc ff       	call   0x36c30
   723ec:	e8 9f b7 fc ff       	call   0x3db90
   723f1:	e8 f2 3b fe ff       	call   0x55fe8
   723f6:	e8 28 34 00 00       	call   0x75823
   723fb:	e8 95 4c ff ff       	call   0x67095
   72400:	e8 32 74 ff ff       	call   0x69837
   72405:	e8 9a 87 fe ff       	call   0x5aba4
   7240a:	e8 0b e3 fe ff       	call   0x6071a
   7240f:	e8 b0 eb fd ff       	call   0x50fc4
   72414:	e8 9b 27 fe ff       	call   0x54bb4
   72419:	e8 ef f5 ff ff       	call   0x71a0d
   7241e:	e8 38 f4 fb ff       	call   0x3185b
   72423:	e8 e0 f9 fb ff       	call   0x31e08
   72428:	e8 97 4e ff ff       	call   0x672c4
   7242d:	e8 d2 4e ff ff       	call   0x67304
   72432:	e8 41 bd f9 ff       	call   0xe178
   72437:	e8 90 55 ff ff       	call   0x679cc
   7243c:	c7 05 3c 47 06 00 00 	mov    DWORD PTR ds:0x6473c,0x0
   72443:	00 00 00
   72446:	e8 8d 5c ff ff       	call   0x680d8
   7244b:	c3                   	ret
