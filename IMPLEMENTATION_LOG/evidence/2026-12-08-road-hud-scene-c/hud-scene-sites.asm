
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057ec2 <.data+0x57ec2>:
   57ec2:	be 8d a1 04 00       	mov    esi,0x4a18d
   57ec7:	8b 0d 89 a1 04 00    	mov    ecx,DWORD PTR ds:0x4a189
   57ecd:	2b ce                	sub    ecx,esi
   57ecf:	c1 e9 02             	shr    ecx,0x2
   57ed2:	83 f9 00             	cmp    ecx,0x0
   57ed5:	0f 84 a3 00 00 00    	je     0x57f7e
   57edb:	56                   	push   esi
   57edc:	8b 36                	mov    esi,DWORD PTR [esi]
   57ede:	66 ad                	lods   ax,WORD PTR ds:[esi]
   57ee0:	0f b7 c0             	movzx  eax,ax
   57ee3:	83 f8 00             	cmp    eax,0x0
   57ee6:	75 20                	jne    0x57f08
   57ee8:	c7 05 89 43 01 00 bc 	mov    DWORD PTR ds:0x14389,0x174bc
   57eef:	74 01 00
   57ef2:	c7 05 8d 43 01 00 10 	mov    DWORD PTR ds:0x1438d,0x10
   57ef9:	00 00 00
   57efc:	c7 05 91 43 01 00 2b 	mov    DWORD PTR ds:0x14391,0x2b
   57f03:	00 00 00
   57f06:	eb 4a                	jmp    0x57f52
   57f08:	83 f8 01             	cmp    eax,0x1
   57f0b:	75 20                	jne    0x57f2d
   57f0d:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57f14:	46 01 00
   57f17:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57f1e:	00 00 00
   57f21:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57f28:	00 00 00
   57f2b:	eb 25                	jmp    0x57f52
   57f2d:	83 f8 02             	cmp    eax,0x2
   57f30:	75 20                	jne    0x57f52
   57f32:	c7 05 89 43 01 00 38 	mov    DWORD PTR ds:0x14389,0x1b938
   57f39:	b9 01 00
   57f3c:	c7 05 8d 43 01 00 20 	mov    DWORD PTR ds:0x1438d,0x20
   57f43:	00 00 00
   57f46:	c7 05 91 43 01 00 16 	mov    DWORD PTR ds:0x14391,0x16
   57f4d:	00 00 00
   57f50:	eb 00                	jmp    0x57f52
   57f52:	66 ad                	lods   ax,WORD PTR ds:[esi]
   57f54:	0f b7 f8             	movzx  edi,ax
   57f57:	66 ad                	lods   ax,WORD PTR ds:[esi]
   57f59:	0f b7 c0             	movzx  eax,ax
   57f5c:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   57f62:	03 f8                	add    edi,eax
   57f64:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57f6a:	8b c6                	mov    eax,esi
   57f6c:	e8 bc a1 fc ff       	call   0x2212d
   57f71:	5e                   	pop    esi
   57f72:	83 c6 04             	add    esi,0x4
   57f75:	e2 02                	loop   0x57f79
   57f77:	eb 05                	jmp    0x57f7e
   57f79:	e9 5d ff ff ff       	jmp    0x57edb
   57f7e:	c7 05 89 a1 04 00 8d 	mov    DWORD PTR ds:0x4a189,0x4a18d
   57f85:	a1 04 00
   57f88:	c3                   	ret
   57f89:	8d a1 04 00 00 00    	lea    esp,[ecx+0x4]
	...
   5800b:	00 00                	add    BYTE PTR [eax],al
   5800d:	8b 3d d8 84 06 00    	mov    edi,DWORD PTR ds:0x684d8
   58013:	0f b7 17             	movzx  edx,WORD PTR [edi]
   58016:	c1 e2 02             	shl    edx,0x2
   58019:	89 15 b8 a0 04 00    	mov    DWORD PTR ds:0x4a0b8,edx
   5801f:	ba e0 00 00 00       	mov    edx,0xe0
   58024:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   5802a:	81 c7 e0 4b 00 00    	add    edi,0x4be0
   58030:	bb 1e a3 04 00       	mov    ebx,0x4a31e
   58035:	8b 33                	mov    esi,DWORD PTR [ebx]
   58037:	81 c6 26 a3 04 00    	add    esi,0x4a326
   5803d:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   58040:	81 c3 26 a3 04 00    	add    ebx,0x4a326
   58046:	ff d3                	call   ebx
   58048:	b9 08 00 00 00       	mov    ecx,0x8
   5804d:	bb 0e a3 04 00       	mov    ebx,0x4a30e
   58052:	be 98 f6 04 00       	mov    esi,0x4f698
   58057:	51                   	push   ecx
   58058:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
   5805b:	99                   	cdq
   5805c:	bf 40 00 00 00       	mov    edi,0x40
   58061:	f7 ff                	idiv   edi
   58063:	8b c8                	mov    ecx,eax
   58065:	03 c9                	add    ecx,ecx
   58067:	81 c1 1e b5 04 00    	add    ecx,0x4b51e
   5806d:	0f b6 41 01          	movzx  eax,BYTE PTR [ecx+0x1]
   58071:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   58077:	0f b6 39             	movzx  edi,BYTE PTR [ecx]
   5807a:	03 f8                	add    edi,eax
   5807c:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   58082:	81 c7 e0 4b 00 00    	add    edi,0x4be0
   58088:	8b 86 cc 00 00 00    	mov    eax,DWORD PTR [esi+0xcc]
   5808e:	0f ba e0 00          	bt     eax,0x0
   58092:	73 04                	jae    0x58098
   58094:	8b ef                	mov    ebp,edi
   58096:	eb 2d                	jmp    0x580c5
   58098:	81 ef 82 02 00 00    	sub    edi,0x282
   5809e:	60                   	pusha
   5809f:	8b c3                	mov    eax,ebx
   580a1:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   580a8:	46 01 00
   580ab:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   580b2:	00 00 00
   580b5:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   580bc:	00 00 00
   580bf:	e8 69 a0 fc ff       	call   0x2212d
   580c4:	61                   	popa
   580c5:	83 c3 02             	add    ebx,0x2
   580c8:	81 c6 48 01 00 00    	add    esi,0x148
   580ce:	59                   	pop    ecx
   580cf:	e2 86                	loop   0x58057
   580d1:	8b fd                	mov    edi,ebp
   580d3:	81 ef 82 02 00 00    	sub    edi,0x282
   580d9:	60                   	pusha
   580da:	b8 0c a3 04 00       	mov    eax,0x4a30c
   580df:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   580e6:	46 01 00
   580e9:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   580f0:	00 00 00
   580f3:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   580fa:	00 00 00
   580fd:	e8 2b a0 fc ff       	call   0x2212d
   58102:	61                   	popa
   58103:	8b 15 b8 a0 04 00    	mov    edx,DWORD PTR ds:0x4a0b8
   58109:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057cc1 <.data+0x57cc1>:
   57cc1:	8b 15 b8 a0 04 00    	mov    edx,DWORD PTR ds:0x4a0b8
   57cc7:	e8 41 03 00 00       	call   0x5800d
   57ccc:	e8 f1 01 00 00       	call   0x57ec2
   57cd1:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005760b <.data+0x5760b>:
   5760b:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   57612:	74 64                	je     0x57678
   57614:	81 05 65 06 00 00 80 	add    DWORD PTR ds:0x665,0x280
   5761b:	02 00 00
   5761e:	e8 5e 00 00 00       	call   0x57681
   57623:	e8 a1 05 00 00       	call   0x57bc9
   57628:	e8 a5 06 00 00       	call   0x57cd2
   5762d:	eb 05                	jmp    0x57634
   5762f:	e8 d9 09 00 00       	call   0x5800d
   57634:	81 2d 65 06 00 00 80 	sub    DWORD PTR ds:0x665,0x280
   5763b:	02 00 00
   5763e:	8b 1d 7d 98 04 00    	mov    ebx,DWORD PTR ds:0x4987d

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00056711 <.data+0x56711>:
   56711:	00 00                	add    BYTE PTR [eax],al
   56713:	74 24                	je     0x56739
   56715:	60                   	pusha
   56716:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   5671c:	bf 00 00 0a 00       	mov    edi,0xa0000
   56721:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   56727:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   5672d:	e8 4f 0f 00 00       	call   0x57681
   56732:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   56738:	61                   	popa
   56739:	b9 54 00 00 00       	mov    ecx,0x54
   5673e:	e8 71 00 00 00       	call   0x567b4
   56743:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   5674a:	74 24                	je     0x56770
   5674c:	60                   	pusha
   5674d:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   56753:	bf 00 00 0a 00       	mov    edi,0xa0000
   56758:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   5675e:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   56764:	e8 60 14 00 00       	call   0x57bc9
   56769:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   5676f:	61                   	popa
   56770:	59                   	pop    ecx
   56771:	81 e9 9a 00 00 00    	sub    ecx,0x9a
   56777:	e8 38 00 00 00       	call   0x567b4
   5677c:	83 3d 3c 47 06 00 00 	cmp    DWORD PTR ds:0x6473c,0x0
   56783:	74 24                	je     0x567a9
   56785:	60                   	pusha
   56786:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   5678c:	bf 00 00 0a 00       	mov    edi,0xa0000
   56791:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   56797:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   5679d:	e8 30 15 00 00       	call   0x57cd2
   567a2:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   567a8:	61                   	popa
   567a9:	33 c0                	xor    eax,eax
   567ab:	8b 0d 7d 98 04 00    	mov    ecx,DWORD PTR ds:0x4987d
   567b1:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   567b3:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057528 <.data+0x57528>:
   57528:	00 83 3d 6a 26 05    	add    BYTE PTR [ebx+0x5266a3d],al
   5752e:	00 00                	add    BYTE PTR [eax],al
   57530:	7e 28                	jle    0x5755a
   57532:	66 83 3d 13 bc 05 00 	cmp    WORD PTR ds:0x5bc13,0x0
   57539:	00
   5753a:	7c 13                	jl     0x5754f
   5753c:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   57541:	c7 00 f8 96 04 00    	mov    DWORD PTR [eax],0x496f8
   57547:	83 c0 04             	add    eax,0x4
   5754a:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   5754f:	a1 00 42 01 00       	mov    eax,ds:0x14200
   57554:	29 05 6a 26 05 00    	sub    DWORD PTR ds:0x5266a,eax
   5755a:	66 83 3d 50 95 05 00 	cmp    WORD PTR ds:0x59550,0x1
   57561:	01
   57562:	75 55                	jne    0x575b9
   57564:	66 83 3d 52 95 05 00 	cmp    WORD PTR ds:0x59552,0x2
   5756b:	02
   5756c:	74 4b                	je     0x575b9
   5756e:	be 98 f6 04 00       	mov    esi,0x4f698
   57573:	b9 08 00 00 00       	mov    ecx,0x8
   57578:	0f ba a6 cc 00 00 00 	bt     DWORD PTR [esi+0xcc],0x1
   5757f:	01
   57580:	73 12                	jae    0x57594
   57582:	83 be e4 00 00 00 01 	cmp    DWORD PTR [esi+0xe4],0x1
   57589:	7f 2e                	jg     0x575b9
   5758b:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   57592:	74 25                	je     0x575b9
   57594:	81 c6 48 01 00 00    	add    esi,0x148
   5759a:	e2 dc                	loop   0x57578
   5759c:	66 83 3d 13 bc 05 00 	cmp    WORD PTR ds:0x5bc13,0x0
   575a3:	00
   575a4:	7c 13                	jl     0x575b9
   575a6:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   575ab:	c7 00 08 97 04 00    	mov    DWORD PTR [eax],0x49708
   575b1:	83 c0 04             	add    eax,0x4
   575b4:	a3 89 a1 04 00       	mov    ds:0x4a189,eax

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00060e07 <.data+0x60e07>:
   60e07:	3d d2 00 00 00       	cmp    eax,0xd2
   60e0c:	7d 26                	jge    0x60e34
   60e0e:	83 f8 00             	cmp    eax,0x0
   60e11:	7e 21                	jle    0x60e34
   60e13:	99                   	cdq
   60e14:	bb 46 00 00 00       	mov    ebx,0x46
   60e19:	f7 fb                	idiv   ebx
   60e1b:	c1 e0 03             	shl    eax,0x3
   60e1e:	05 a4 30 05 00       	add    eax,0x530a4
   60e23:	8b 1d 89 a1 04 00    	mov    ebx,DWORD PTR ds:0x4a189
   60e29:	89 03                	mov    DWORD PTR [ebx],eax
   60e2b:	83 c3 04             	add    ebx,0x4
   60e2e:	89 1d 89 a1 04 00    	mov    DWORD PTR ds:0x4a189,ebx

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000679fb <.data+0x679fb>:
   679fb:	a1 00 42 01 00       	mov    eax,ds:0x14200
   67a00:	29 05 de 93 05 00    	sub    DWORD PTR ds:0x593de,eax
   67a06:	83 3d de 93 05 00 00 	cmp    DWORD PTR ds:0x593de,0x0
   67a0d:	7f 28                	jg     0x67a37
   67a0f:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67a14:	c7 00 a6 a0 05 00    	mov    DWORD PTR [eax],0x5a0a6
   67a1a:	83 c0 04             	add    eax,0x4
   67a1d:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67a22:	80 3d 6d 3d 02 00 00 	cmp    BYTE PTR ds:0x23d6d,0x0
   67a29:	74 07                	je     0x67a32
   67a2b:	c6 05 6d 3d 02 00 01 	mov    BYTE PTR ds:0x23d6d,0x1
   67a32:	e9 90 00 00 00       	jmp    0x67ac7
   67a37:	83 3d de 93 05 00 46 	cmp    DWORD PTR ds:0x593de,0x46
   67a3e:	7f 25                	jg     0x67a65
   67a40:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67a45:	c7 00 9b a0 05 00    	mov    DWORD PTR [eax],0x5a09b
   67a4b:	83 c0 04             	add    eax,0x4
   67a4e:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67a53:	80 3d 6c 3d 02 00 00 	cmp    BYTE PTR ds:0x23d6c,0x0
   67a5a:	74 07                	je     0x67a63
   67a5c:	c6 05 6c 3d 02 00 01 	mov    BYTE PTR ds:0x23d6c,0x1
   67a63:	eb 62                	jmp    0x67ac7
   67a65:	81 3d de 93 05 00 8c 	cmp    DWORD PTR ds:0x593de,0x8c
   67a6c:	00 00 00
   67a6f:	7f 25                	jg     0x67a96
   67a71:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67a76:	c7 00 90 a0 05 00    	mov    DWORD PTR [eax],0x5a090
   67a7c:	83 c0 04             	add    eax,0x4
   67a7f:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67a84:	80 3d 6b 3d 02 00 00 	cmp    BYTE PTR ds:0x23d6b,0x0
   67a8b:	74 07                	je     0x67a94
   67a8d:	c6 05 6b 3d 02 00 01 	mov    BYTE PTR ds:0x23d6b,0x1
   67a94:	eb 31                	jmp    0x67ac7
   67a96:	81 3d de 93 05 00 d2 	cmp    DWORD PTR ds:0x593de,0xd2
   67a9d:	00 00 00
   67aa0:	7f 25                	jg     0x67ac7
   67aa2:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67aa7:	c7 00 85 a0 05 00    	mov    DWORD PTR [eax],0x5a085
   67aad:	83 c0 04             	add    eax,0x4
   67ab0:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67ab5:	80 3d 6a 3d 02 00 00 	cmp    BYTE PTR ds:0x23d6a,0x0
   67abc:	74 07                	je     0x67ac5
   67abe:	c6 05 6a 3d 02 00 01 	mov    BYTE PTR ds:0x23d6a,0x1
   67ac5:	eb 00                	jmp    0x67ac7

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067e1e <.data+0x67e1e>:
   67e1e:	83 be e4 00 00 00 ff 	cmp    DWORD PTR [esi+0xe4],0xffffffff
   67e25:	74 55                	je     0x67e7c
   67e27:	83 be e4 00 00 00 03 	cmp    DWORD PTR [esi+0xe4],0x3
   67e2e:	7d 2a                	jge    0x67e5a
   67e30:	ff 05 7d a0 05 00    	inc    DWORD PTR ds:0x5a07d
   67e36:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67e3b:	c7 00 e2 a0 05 00    	mov    DWORD PTR [eax],0x5a0e2
   67e41:	83 be e4 00 00 00 00 	cmp    DWORD PTR [esi+0xe4],0x0
   67e48:	74 06                	je     0x67e50
   67e4a:	c7 00 f1 a0 05 00    	mov    DWORD PTR [eax],0x5a0f1
   67e50:	83 c0 04             	add    eax,0x4
   67e53:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67e58:	eb 22                	jmp    0x67e7c
   67e5a:	80 3d 77 9e 05 00 00 	cmp    BYTE PTR ds:0x59e77,0x0
   67e61:	75 19                	jne    0x67e7c
   67e63:	ff 05 81 a0 05 00    	inc    DWORD PTR ds:0x5a081
   67e69:	a1 89 a1 04 00       	mov    eax,ds:0x4a189
   67e6e:	c7 00 02 a1 05 00    	mov    DWORD PTR [eax],0x5a102
   67e74:	83 c0 04             	add    eax,0x4
   67e77:	a3 89 a1 04 00       	mov    ds:0x4a189,eax
   67e7c:	c3                   	ret
