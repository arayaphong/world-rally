
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000723d3 <.data+0x723d3>:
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

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00069cb4 <.data+0x69cb4>:
   69cb4:	a1 da 93 05 00       	mov    eax,ds:0x593da
   69cb9:	f7 d0                	not    eax
   69cbb:	0f b6 dc             	movzx  ebx,ah
   69cbe:	6b db 05             	imul   ebx,ebx,0x5
   69cc1:	02 d8                	add    bl,al
   69cc3:	8a 9b e8 c9 05 00    	mov    bl,BYTE PTR [ebx+0x5c9e8]
   69cc9:	88 1d e7 c9 05 00    	mov    BYTE PTR ds:0x5c9e7,bl
   69ccf:	c7 05 70 c5 05 00 ff 	mov    DWORD PTR ds:0x5c570,0xffffffff
   69cd6:	ff ff ff
   69cd9:	c7 05 5d c4 05 00 ff 	mov    DWORD PTR ds:0x5c45d,0xffffffff
   69ce0:	ff ff ff
   69ce3:	c7 05 6c c5 05 00 00 	mov    DWORD PTR ds:0x5c56c,0x0
   69cea:	00 00 00
   69ced:	e8 77 05 00 00       	call   0x6a269
   69cf2:	a1 fa 84 06 00       	mov    eax,ds:0x684fa
   69cf7:	83 e8 0a             	sub    eax,0xa
   69cfa:	01 05 6c ca 05 00    	add    DWORD PTR ds:0x5ca6c,eax
   69d00:	e8 3f 09 00 00       	call   0x6a644
   69d05:	e8 7b 03 00 00       	call   0x6a085
   69d0a:	e8 7b 09 00 00       	call   0x6a68a
   69d0f:	e8 e5 09 00 00       	call   0x6a6f9
   69d14:	e8 0d 0a 00 00       	call   0x6a726
   69d19:	e8 56 0a 00 00       	call   0x6a774
   69d1e:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a085 <.data+0x6a085>:
   6a085:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x0
   6a08c:	00
   6a08d:	0f 85 d0 00 00 00    	jne    0x6a163
   6a093:	bf 64 c3 05 00       	mov    edi,0x5c364
   6a098:	b9 08 00 00 00       	mov    ecx,0x8
   6a09d:	c7 47 04 ff ff ff ff 	mov    DWORD PTR [edi+0x4],0xffffffff
   6a0a4:	83 c6 08             	add    esi,0x8
   6a0a7:	e2 f4                	loop   0x6a09d
   6a0a9:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   6a0ae:	2d fe 84 06 00       	sub    eax,0x684fe
   6a0b3:	99                   	cdq
   6a0b4:	bb 0e 00 00 00       	mov    ebx,0xe
   6a0b9:	f7 fb                	idiv   ebx
   6a0bb:	c1 e0 06             	shl    eax,0x6
   6a0be:	8b e8                	mov    ebp,eax
   6a0c0:	be 98 f6 04 00       	mov    esi,0x4f698
   6a0c5:	b9 08 00 00 00       	mov    ecx,0x8
   6a0ca:	51                   	push   ecx
   6a0cb:	0f bf 86 a2 00 00 00 	movsx  eax,WORD PTR [esi+0xa2]
   6a0d2:	0f af c5             	imul   eax,ebp
   6a0d5:	03 46 24             	add    eax,DWORD PTR [esi+0x24]
   6a0d8:	bf 64 c3 05 00       	mov    edi,0x5c364
   6a0dd:	b9 07 00 00 00       	mov    ecx,0x7
   6a0e2:	3b 47 04             	cmp    eax,DWORD PTR [edi+0x4]
   6a0e5:	7f 05                	jg     0x6a0ec
   6a0e7:	83 c7 08             	add    edi,0x8
   6a0ea:	e2 f6                	loop   0x6a0e2
   6a0ec:	56                   	push   esi
   6a0ed:	8b cf                	mov    ecx,edi
   6a0ef:	bf a4 c3 05 00       	mov    edi,0x5c3a4
   6a0f4:	83 ef 08             	sub    edi,0x8
   6a0f7:	8b f7                	mov    esi,edi
   6a0f9:	83 ee 08             	sub    esi,0x8
   6a0fc:	3b cf                	cmp    ecx,edi
   6a0fe:	74 12                	je     0x6a112
   6a100:	8b 1e                	mov    ebx,DWORD PTR [esi]
   6a102:	89 1f                	mov    DWORD PTR [edi],ebx
   6a104:	8b 5e 04             	mov    ebx,DWORD PTR [esi+0x4]
   6a107:	89 5f 04             	mov    DWORD PTR [edi+0x4],ebx
   6a10a:	83 ee 08             	sub    esi,0x8
   6a10d:	83 ef 08             	sub    edi,0x8
   6a110:	eb ea                	jmp    0x6a0fc
   6a112:	5e                   	pop    esi
   6a113:	89 37                	mov    DWORD PTR [edi],esi
   6a115:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
   6a118:	81 c6 48 01 00 00    	add    esi,0x148
   6a11e:	59                   	pop    ecx
   6a11f:	e2 a9                	loop   0x6a0ca
   6a121:	be 64 c3 05 00       	mov    esi,0x5c364
   6a126:	b9 08 00 00 00       	mov    ecx,0x8
   6a12b:	8b 06                	mov    eax,DWORD PTR [esi]
   6a12d:	0f ba a0 cc 00 00 00 	bt     DWORD PTR [eax+0xcc],0x1
   6a134:	01
   6a135:	72 05                	jb     0x6a13c
   6a137:	83 c6 08             	add    esi,0x8
   6a13a:	e2 ef                	loop   0x6a12b
   6a13c:	83 b8 e4 00 00 00 ff 	cmp    DWORD PTR [eax+0xe4],0xffffffff
   6a143:	74 08                	je     0x6a14d
   6a145:	8b 80 e4 00 00 00    	mov    eax,DWORD PTR [eax+0xe4]
   6a14b:	eb 10                	jmp    0x6a15d
   6a14d:	81 ee 64 c3 05 00    	sub    esi,0x5c364
   6a153:	8b c6                	mov    eax,esi
   6a155:	99                   	cdq
   6a156:	bb 08 00 00 00       	mov    ebx,0x8
   6a15b:	f7 fb                	idiv   ebx
   6a15d:	66 a3 6c 80 06 00    	mov    ds:0x6806c,ax
   6a163:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a269 <.data+0x6a269>:
   6a269:	a1 da 93 05 00       	mov    eax,ds:0x593da
   6a26e:	f7 d0                	not    eax
   6a270:	0f b6 dc             	movzx  ebx,ah
   6a273:	6b db 05             	imul   ebx,ebx,0x5
   6a276:	02 d8                	add    bl,al
   6a278:	8b 1c 9d 70 ca 05 00 	mov    ebx,DWORD PTR [ebx*4+0x5ca70]
   6a27f:	89 1d 6c ca 05 00    	mov    DWORD PTR ds:0x5ca6c,ebx
   6a285:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a644 <.data+0x6a644>:
   6a644:	c7 05 3c c8 05 00 00 	mov    DWORD PTR ds:0x5c83c,0x0
   6a64b:	00 00 00
   6a64e:	be 98 f6 04 00       	mov    esi,0x4f698
   6a653:	b9 08 00 00 00       	mov    ecx,0x8
   6a658:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x0
   6a65f:	00
   6a660:	72 1f                	jb     0x6a681
   6a662:	c7 46 38 00 0a 00 00 	mov    DWORD PTR [esi+0x38],0xa00
   6a669:	c7 46 54 00 00 07 00 	mov    DWORD PTR [esi+0x54],0x70000
   6a670:	c7 46 58 00 80 00 00 	mov    DWORD PTR [esi+0x58],0x8000
   6a677:	c7 86 84 00 00 00 00 	mov    DWORD PTR [esi+0x84],0x100000
   6a67e:	00 10 00
   6a681:	81 c6 48 01 00 00    	add    esi,0x148
   6a687:	e2 cf                	loop   0x6a658
   6a689:	c3                   	ret
   6a68a:	a1 da 93 05 00       	mov    eax,ds:0x593da
   6a68f:	f7 d0                	not    eax
   6a691:	3c 00                	cmp    al,0x0
   6a693:	74 40                	je     0x6a6d5
   6a695:	be a4 c3 05 00       	mov    esi,0x5c3a4
   6a69a:	b9 08 00 00 00       	mov    ecx,0x8
   6a69f:	51                   	push   ecx
   6a6a0:	56                   	push   esi
   6a6a1:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   6a6a4:	8b 1e                	mov    ebx,DWORD PTR [esi]
   6a6a6:	8b ee                	mov    ebp,esi
   6a6a8:	50                   	push   eax
   6a6a9:	53                   	push   ebx
   6a6aa:	3b 46 04             	cmp    eax,DWORD PTR [esi+0x4]
   6a6ad:	7d 05                	jge    0x6a6b4
   6a6af:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   6a6b2:	8b ee                	mov    ebp,esi
   6a6b4:	83 c6 10             	add    esi,0x10
   6a6b7:	e2 f1                	loop   0x6a6aa
   6a6b9:	5b                   	pop    ebx
   6a6ba:	58                   	pop    eax
   6a6bb:	5e                   	pop    esi
   6a6bc:	59                   	pop    ecx
   6a6bd:	8b 55 04             	mov    edx,DWORD PTR [ebp+0x4]
   6a6c0:	89 56 04             	mov    DWORD PTR [esi+0x4],edx
   6a6c3:	8b 55 00             	mov    edx,DWORD PTR [ebp+0x0]
   6a6c6:	89 16                	mov    DWORD PTR [esi],edx
   6a6c8:	89 45 04             	mov    DWORD PTR [ebp+0x4],eax
   6a6cb:	89 5d 00             	mov    DWORD PTR [ebp+0x0],ebx
   6a6ce:	83 c6 10             	add    esi,0x10
   6a6d1:	e2 cc                	loop   0x6a69f
   6a6d3:	eb 23                	jmp    0x6a6f8
   6a6d5:	be a4 c3 05 00       	mov    esi,0x5c3a4
   6a6da:	bb 98 f6 04 00       	mov    ebx,0x4f698
   6a6df:	b9 08 00 00 00       	mov    ecx,0x8
   6a6e4:	c7 46 04 00 00 00 00 	mov    DWORD PTR [esi+0x4],0x0
   6a6eb:	89 1e                	mov    DWORD PTR [esi],ebx
   6a6ed:	81 c3 48 01 00 00    	add    ebx,0x148
   6a6f3:	83 c6 10             	add    esi,0x10
   6a6f6:	e2 ec                	loop   0x6a6e4
   6a6f8:	c3                   	ret
   6a6f9:	bf a4 c3 05 00       	mov    edi,0x5c3a4
   6a6fe:	b9 08 00 00 00       	mov    ecx,0x8
   6a703:	51                   	push   ecx
   6a704:	8b 07                	mov    eax,DWORD PTR [edi]
   6a706:	b9 07 00 00 00       	mov    ecx,0x7
   6a70b:	be 64 c3 05 00       	mov    esi,0x5c364
   6a710:	39 06                	cmp    DWORD PTR [esi],eax
   6a712:	74 05                	je     0x6a719
   6a714:	83 c6 08             	add    esi,0x8
   6a717:	e2 f7                	loop   0x6a710
   6a719:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   6a71c:	89 47 08             	mov    DWORD PTR [edi+0x8],eax
   6a71f:	83 c7 10             	add    edi,0x10
   6a722:	59                   	pop    ecx
   6a723:	e2 de                	loop   0x6a703
   6a725:	c3                   	ret
   6a726:	be a4 c3 05 00       	mov    esi,0x5c3a4
   6a72b:	b9 08 00 00 00       	mov    ecx,0x8
   6a730:	51                   	push   ecx
   6a731:	56                   	push   esi
   6a732:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   6a735:	8b 1e                	mov    ebx,DWORD PTR [esi]
   6a737:	8b 7e 08             	mov    edi,DWORD PTR [esi+0x8]
   6a73a:	8b ee                	mov    ebp,esi
   6a73c:	57                   	push   edi
   6a73d:	3b 46 04             	cmp    eax,DWORD PTR [esi+0x4]
   6a740:	75 0f                	jne    0x6a751
   6a742:	3b 7e 08             	cmp    edi,DWORD PTR [esi+0x8]
   6a745:	7d 05                	jge    0x6a74c
   6a747:	8b 7e 08             	mov    edi,DWORD PTR [esi+0x8]
   6a74a:	8b ee                	mov    ebp,esi
   6a74c:	83 c6 10             	add    esi,0x10
   6a74f:	e2 ec                	loop   0x6a73d
   6a751:	5f                   	pop    edi
   6a752:	5e                   	pop    esi
   6a753:	59                   	pop    ecx
   6a754:	8b 55 04             	mov    edx,DWORD PTR [ebp+0x4]
   6a757:	89 56 04             	mov    DWORD PTR [esi+0x4],edx
   6a75a:	8b 55 00             	mov    edx,DWORD PTR [ebp+0x0]
   6a75d:	89 16                	mov    DWORD PTR [esi],edx
   6a75f:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   6a762:	89 56 08             	mov    DWORD PTR [esi+0x8],edx
   6a765:	89 45 04             	mov    DWORD PTR [ebp+0x4],eax
   6a768:	89 5d 00             	mov    DWORD PTR [ebp+0x0],ebx
   6a76b:	89 7d 08             	mov    DWORD PTR [ebp+0x8],edi
   6a76e:	83 c6 10             	add    esi,0x10
   6a771:	e2 bd                	loop   0x6a730
   6a773:	c3                   	ret
   6a774:	a1 da 93 05 00       	mov    eax,ds:0x593da
   6a779:	f7 d0                	not    eax
   6a77b:	0f b6 dc             	movzx  ebx,ah
   6a77e:	6b db 05             	imul   ebx,ebx,0x5
   6a781:	02 d8                	add    bl,al
   6a783:	8b 1c 9d c5 ca 05 00 	mov    ebx,DWORD PTR [ebx*4+0x5cac5]
   6a78a:	89 1d c1 ca 05 00    	mov    DWORD PTR ds:0x5cac1,ebx
   6a790:	a1 da 93 05 00       	mov    eax,ds:0x593da
   6a795:	f7 d0                	not    eax
   6a797:	0f b6 dc             	movzx  ebx,ah
   6a79a:	6b db 05             	imul   ebx,ebx,0x5
   6a79d:	02 d8                	add    bl,al
   6a79f:	8b 1c 9d 00 ca 05 00 	mov    ebx,DWORD PTR [ebx*4+0x5ca00]
   6a7a6:	80 3d c0 ca 05 00 00 	cmp    BYTE PTR ds:0x5cac0,0x0
   6a7ad:	75 06                	jne    0x6a7b5
   6a7af:	81 eb 00 80 00 00    	sub    ebx,0x8000
   6a7b5:	89 1d fc c9 05 00    	mov    DWORD PTR ds:0x5c9fc,ebx
   6a7bb:	be a4 c3 05 00       	mov    esi,0x5c3a4
   6a7c0:	ba 50 ca 05 00       	mov    edx,0x5ca50
   6a7c5:	b9 08 00 00 00       	mov    ecx,0x8
   6a7ca:	8b 06                	mov    eax,DWORD PTR [esi]
   6a7cc:	0f ba a0 cc 00 00 00 	bt     DWORD PTR [eax+0xcc],0x0
   6a7d3:	00
   6a7d4:	72 0b                	jb     0x6a7e1
   6a7d6:	89 5e 0c             	mov    DWORD PTR [esi+0xc],ebx
   6a7d9:	89 58 34             	mov    DWORD PTR [eax+0x34],ebx
   6a7dc:	2b 1a                	sub    ebx,DWORD PTR [edx]
   6a7de:	83 c2 04             	add    edx,0x4
   6a7e1:	83 c6 10             	add    esi,0x10
   6a7e4:	e2 e4                	loop   0x6a7ca
   6a7e6:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary

Contents of section .data:
 6a7e8 00000000 00010101 01010101 01010101  ................
 6a7f8 01010101 00000000 00700500 00600600  .........p...`..
 6a808 00c00500 00800500 00000000 00e00500  ................
 6a818 00d00500 00c00500 00d00500 00000000  ................
 6a828 00f00500 00f00500 00e00500 00e00500  ................
 6a838 00000000 00000600 00e00500 00000600  ................
 6a848 00000600 00000000 002d0000 00240000  .........-...$..
 6a858 001f0000 00300000 00260000 00310000  .....0...&...1..
 6a868 00210000 00000000 20030000 58020000  .!...... ...X...
 6a878 58020000 58020000 00000000 90010000  X...X...........
 6a888 c8000000 90010000 20030000 00000000  ........ .......
 6a898 96000000 fa000000 90010000 c8000000  ................
 6a8a8 00000000 c8000000 c8000000 c8000000  ................
 6a8b8 c8000000 00000000 01000000 00ea0100  ................
 6a8c8 005e0100 005e0100 005e0100 00000000  .^...^...^......
 6a8d8 00d20000 005e0100 00480300 00d20000  .....^...H......
 6a8e8 00000000 008c0000 008c0000 008c0000  ................
 6a8f8 00460000 00000000 00000000 00000000  .F..............
 6a908 008c0000 008c0000 00000000 00        .............

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006a39a <.data+0x6a39a>:
   6a39a:	e8 85 fe ff ff       	call   0x6a224
   6a39f:	e8 e2 fe ff ff       	call   0x6a286
   6a3a4:	e8 50 03 00 00       	call   0x6a6f9
   6a3a9:	c7 05 40 c8 05 00 00 	mov    DWORD PTR ds:0x5c840,0x0
   6a3b0:	00 00 00
   6a3b3:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   6a3b8:	2d fe 84 06 00       	sub    eax,0x684fe
   6a3bd:	99                   	cdq
   6a3be:	bb 0e 00 00 00       	mov    ebx,0xe
   6a3c3:	f7 fb                	idiv   ebx
   6a3c5:	c1 e0 06             	shl    eax,0x6
   6a3c8:	2d e8 03 00 00       	sub    eax,0x3e8
   6a3cd:	8b e8                	mov    ebp,eax
   6a3cf:	be a4 c3 05 00       	mov    esi,0x5c3a4
   6a3d4:	b9 08 00 00 00       	mov    ecx,0x8
   6a3d9:	51                   	push   ecx
   6a3da:	8b 1e                	mov    ebx,DWORD PTR [esi]
   6a3dc:	0f ba a3 cc 00 00 00 	bt     DWORD PTR [ebx+0xcc],0x0
   6a3e3:	00
   6a3e4:	0f 82 9e 00 00 00    	jb     0x6a488
   6a3ea:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
   6a3ed:	f7 2d 5c 80 06 00    	imul   DWORD PTR ds:0x6805c
   6a3f3:	66 8b c2             	mov    ax,dx
   6a3f6:	c1 c0 10             	rol    eax,0x10
   6a3f9:	03 c5                	add    eax,ebp
   6a3fb:	50                   	push   eax
   6a3fc:	53                   	push   ebx
   6a3fd:	8b c3                	mov    eax,ebx
   6a3ff:	99                   	cdq
   6a400:	2d 98 f6 04 00       	sub    eax,0x4f698
   6a405:	bb 48 01 00 00       	mov    ebx,0x148
   6a40a:	f7 fb                	idiv   ebx
   6a40c:	8b 04 85 b8 27 05 00 	mov    eax,DWORD PTR [eax*4+0x527b8]
   6a413:	8b d0                	mov    edx,eax
   6a415:	5b                   	pop    ebx
   6a416:	58                   	pop    eax
   6a417:	03 c2                	add    eax,edx
   6a419:	8b 15 c1 ca 05 00    	mov    edx,DWORD PTR ds:0x5cac1
   6a41f:	0f af 56 0c          	imul   edx,DWORD PTR [esi+0xc]
   6a423:	c1 ea 10             	shr    edx,0x10
   6a426:	03 c2                	add    eax,edx
   6a428:	bf           	mov    edi,0x5c364

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000724af <.data+0x724af>:
   724af:	e8 e6 7e ff ff       	call   0x6a39a
   724b4:	e8 db 1e ff ff       	call   0x64394
   724b9:	e8 e8 d7 fe ff       	call   0x5fca6
   724be:	e8 e3 88 fe ff       	call   0x5ada6
   724c3:	e8 a6 7b fe ff       	call   0x5a06e
   724c8:	e8 53 01 00 00       	call   0x72620
   724cd:	e8 2d eb fe ff       	call   0x60fff
