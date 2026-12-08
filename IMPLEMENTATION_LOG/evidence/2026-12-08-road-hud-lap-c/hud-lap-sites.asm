
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057614 <.data+0x57614>:
   57614:	81 05 65 06 00 00 80 	add    DWORD PTR ds:0x665,0x280
   5761b:	02 00 00
   5761e:	e8 5e 00 00 00       	call   0x57681
   57623:	e8 a1 05 00 00       	call   0x57bc9
   57628:	e8 a5 06 00 00       	call   0x57cd2
   5762d:	eb 05                	jmp    0x57634
   5762f:	e8 d9 09 00 00       	call   0x5800d

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005674c <.data+0x5674c>:
   5674c:	60                   	pusha
   5674d:	ff 35 65 06 00 00    	push   DWORD PTR ds:0x665
   56753:	bf 00 00 0a 00       	mov    edi,0xa0000
   56758:	2b 3d 55 01 00 00    	sub    edi,DWORD PTR ds:0x155
   5675e:	89 3d 65 06 00 00    	mov    DWORD PTR ds:0x665,edi
   56764:	e8 60 14 00 00       	call   0x57bc9
   56769:	8f 05 65 06 00 00    	pop    DWORD PTR ds:0x665
   5676f:	61                   	popa

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00057bc9 <.data+0x57bc9>:
   57bc9:	50                   	push   eax
   57bca:	57                   	push   edi
   57bcb:	c7 05 89 43 01 00 28 	mov    DWORD PTR ds:0x14389,0x14628
   57bd2:	46 01 00
   57bd5:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57bdc:	00 00 00
   57bdf:	c7 05 91 43 01 00 63 	mov    DWORD PTR ds:0x14391,0x63
   57be6:	00 00 00
   57be9:	bf 4a 00 00 00       	mov    edi,0x4a
   57bee:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57bf4:	83 c7 18             	add    edi,0x18
   57bf7:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57bfd:	b8 09 9e 04 00       	mov    eax,0x49e09
   57c02:	e8 26 a5 fc ff       	call   0x2212d
   57c07:	eb 04                	jmp    0x57c0d
   57c09:	6c                   	ins    BYTE PTR es:[edi],dx
   57c0a:	61                   	popa
   57c0b:	70 ff                	jo     0x57c0c
   57c0d:	5f                   	pop    edi
   57c0e:	58                   	pop    eax
   57c0f:	0f b7 05 60 80 06 00 	movzx  eax,WORD PTR ds:0x68060
   57c16:	66 3b 05 4e 95 05 00 	cmp    ax,WORD PTR ds:0x5954e
   57c1d:	7e 06                	jle    0x57c25
   57c1f:	66 a1 4e 95 05 00    	mov    ax,ds:0x5954e
   57c25:	60                   	pusha
   57c26:	c7 05 89 43 01 00 18 	mov    DWORD PTR ds:0x14389,0x16c18
   57c2d:	6c 01 00
   57c30:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57c37:	00 00 00
   57c3a:	c7 05 91 43 01 00 0b 	mov    DWORD PTR ds:0x14391,0xb
   57c41:	00 00 00
   57c44:	8b c0                	mov    eax,eax
   57c46:	bb 01 00 00 00       	mov    ebx,0x1
   57c4b:	bf 53 00 00 00       	mov    edi,0x53
   57c50:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57c56:	83 c7 18             	add    edi,0x18
   57c59:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57c5f:	e8 41 a4 fc ff       	call   0x220a5
   57c64:	61                   	popa
   57c65:	b8 bc a0 04 00       	mov    eax,0x4a0bc
   57c6a:	bf e0 67 00 00       	mov    edi,0x67e0
   57c6f:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57c75:	e8 b3 a4 fc ff       	call   0x2212d
   57c7a:	0f b7 05 4e 95 05 00 	movzx  eax,WORD PTR ds:0x5954e
   57c81:	60                   	pusha
   57c82:	c7 05 89 43 01 00 18 	mov    DWORD PTR ds:0x14389,0x16c18
   57c89:	6c 01 00
   57c8c:	c7 05 8d 43 01 00 08 	mov    DWORD PTR ds:0x1438d,0x8
   57c93:	00 00 00
   57c96:	c7 05 91 43 01 00 0b 	mov    DWORD PTR ds:0x14391,0xb
   57c9d:	00 00 00
   57ca0:	8b c0                	mov    eax,eax
   57ca2:	bb 01 00 00 00       	mov    ebx,0x1
   57ca7:	bf 53 00 00 00       	mov    edi,0x53
   57cac:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   57cb2:	83 c7 28             	add    edi,0x28
   57cb5:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   57cbb:	e8 e5 a3 fc ff       	call   0x220a5
   57cc0:	61                   	popa
   57cc1:	8b 15 b8 a0 04 00    	mov    edx,DWORD PTR ds:0x4a0b8
   57cc7:	e8 41 03 00 00       	call   0x5800d
   57ccc:	e8 f1 01 00 00       	call   0x57ec2
   57cd1:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000220a5 <.data+0x220a5>:
   220a5:	b9 30 30 30 30       	mov    ecx,0x30303030
   220aa:	be eb 42 01 00       	mov    esi,0x142eb
   220af:	89 0e                	mov    DWORD PTR [esi],ecx
   220b1:	89 4e 04             	mov    DWORD PTR [esi+0x4],ecx
   220b4:	89 4e 08             	mov    DWORD PTR [esi+0x8],ecx
   220b7:	89 4e 0c             	mov    DWORD PTR [esi+0xc],ecx
   220ba:	89 4e 10             	mov    DWORD PTR [esi+0x10],ecx
   220bd:	83 f8 00             	cmp    eax,0x0
   220c0:	7d 06                	jge    0x220c8
   220c2:	f7 d8                	neg    eax
   220c4:	c6 06 2d             	mov    BYTE PTR [esi],0x2d
   220c7:	46                   	inc    esi
   220c8:	03 f3                	add    esi,ebx
   220ca:	c6 06 ff             	mov    BYTE PTR [esi],0xff
   220cd:	4e                   	dec    esi
   220ce:	8b cb                	mov    ecx,ebx
   220d0:	bd 0a 00 00 00       	mov    ebp,0xa
   220d5:	99                   	cdq
   220d6:	f7 fd                	idiv   ebp
   220d8:	80 c2 30             	add    dl,0x30
   220db:	88 16                	mov    BYTE PTR [esi],dl
   220dd:	4e                   	dec    esi
   220de:	e2 f5                	loop   0x220d5
   220e0:	b8 eb 42 01 00       	mov    eax,0x142eb
   220e5:	e8 43 00 00 00       	call   0x2212d
   220ea:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0002212d <.data+0x2212d>:
   2212d:	81 3d f8 44 01 00 6d 	cmp    DWORD PTR ds:0x144f8,0x6c656d
   22134:	65 6c 00
   22137:	60                   	pusha
   22138:	57                   	push   edi
   22139:	50                   	push   eax
   2213a:	0f b6 00             	movzx  eax,BYTE PTR [eax]
   2213d:	05 95 43 01 00       	add    eax,0x14395
   22142:	0f b6 18             	movzx  ebx,BYTE PTR [eax]
   22145:	c1 e3 03             	shl    ebx,0x3
   22148:	03 1d 89 43 01 00    	add    ebx,DWORD PTR ds:0x14389
   2214e:	8b 15 91 43 01 00    	mov    edx,DWORD PTR ds:0x14391
   22154:	c1 e2 03             	shl    edx,0x3
   22157:	8b 33                	mov    esi,DWORD PTR [ebx]
   22159:	03 f2                	add    esi,edx
   2215b:	03 35 89 43 01 00    	add    esi,DWORD PTR ds:0x14389
   22161:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   22164:	03 da                	add    ebx,edx
   22166:	03 1d 89 43 01 00    	add    ebx,DWORD PTR ds:0x14389
   2216c:	ba 40 01 00 00       	mov    edx,0x140
   22171:	2b 15 8d 43 01 00    	sub    edx,DWORD PTR ds:0x1438d
   22177:	ff d3                	call   ebx
   22179:	58                   	pop    eax
   2217a:	40                   	inc    eax
   2217b:	5f                   	pop    edi
   2217c:	03 3d 8d 43 01 00    	add    edi,DWORD PTR ds:0x1438d
   22182:	80 38 00             	cmp    BYTE PTR [eax],0x0
   22185:	7f b1                	jg     0x22138
   22187:	61                   	popa
   22188:	c3                   	ret
