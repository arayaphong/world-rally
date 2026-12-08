
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003dcc4 <.data+0x3dcc4>:
   3dcc4:	bb 00 0a 00 00       	mov    ebx,0xa00
   3dcc9:	0f af 1d 34 35 05 00 	imul   ebx,DWORD PTR ds:0x53534
   3dcd0:	c1 fb 0a             	sar    ebx,0xa
   3dcd3:	a1 f8 0f 03 00       	mov    eax,ds:0x30ff8
   3dcd8:	c1 e0 06             	shl    eax,0x6
   3dcdb:	03 c3                	add    eax,ebx
   3dcdd:	99                   	cdq
   3dcde:	bb 40 09 00 00       	mov    ebx,0x940
   3dce3:	f7 fb                	idiv   ebx
   3dce5:	03 05 18 06 03 00    	add    eax,DWORD PTR ds:0x30618
   3dceb:	a3 5c 06 03 00       	mov    ds:0x3065c,eax
   3dcf0:	bb 00 0a 00 00       	mov    ebx,0xa00
   3dcf5:	0f af 1d 34 35 05 00 	imul   ebx,DWORD PTR ds:0x53534
   3dcfc:	c1 fb 0a             	sar    ebx,0xa
   3dcff:	a1 f8 0f 03 00       	mov    eax,ds:0x30ff8
   3dd04:	c1 e0 06             	shl    eax,0x6
   3dd07:	03 c3                	add    eax,ebx
   3dd09:	99                   	cdq
   3dd0a:	bb 00 08 00 00       	mov    ebx,0x800
   3dd0f:	f7 fb                	idiv   ebx
   3dd11:	03 05 18 06 03 00    	add    eax,DWORD PTR ds:0x30618
   3dd17:	a3 74 06 03 00       	mov    ds:0x30674,eax
   3dd1c:	a1 24 06 03 00       	mov    eax,ds:0x30624
   3dd21:	8b 1d 34 06 03 00    	mov    ebx,DWORD PTR ds:0x30634
   3dd27:	29 1d 58 06 03 00    	sub    DWORD PTR ds:0x30658,ebx
   3dd2d:	19 05 54 06 03 00    	sbb    DWORD PTR ds:0x30654,eax
   3dd33:	a1 28 06 03 00       	mov    eax,ds:0x30628
   3dd38:	8b 1d 38 06 03 00    	mov    ebx,DWORD PTR ds:0x30638
   3dd3e:	29 1d 70 06 03 00    	sub    DWORD PTR ds:0x30670,ebx
   3dd44:	19 05 6c 06 03 00    	sbb    DWORD PTR ds:0x3066c,eax
   3dd4a:	c7 05 24 06 03 00 00 	mov    DWORD PTR ds:0x30624,0x0
   3dd51:	00 00 00
   3dd54:	c7 05 34 06 03 00 00 	mov    DWORD PTR ds:0x30634,0x0
   3dd5b:	00 00 00
   3dd5e:	c7 05 28 06 03 00 00 	mov    DWORD PTR ds:0x30628,0x0
   3dd65:	00 00 00
   3dd68:	c7 05 38 06 03 00 00 	mov    DWORD PTR ds:0x30638,0x0
   3dd6f:	00 00 00
   3dd72:	8b 35 1c 06 03 00    	mov    esi,DWORD PTR ds:0x3061c
   3dd78:	89 35 48 06 03 00    	mov    DWORD PTR ds:0x30648,esi
   3dd7e:	8b 35 20 06 03 00    	mov    esi,DWORD PTR ds:0x30620
   3dd84:	89 35 60 06 03 00    	mov    DWORD PTR ds:0x30660,esi
   3dd8a:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   3dd90:	89 3d 44 06 03 00    	mov    DWORD PTR ds:0x30644,edi
   3dd96:	b9 c8 00 00 00       	mov    ecx,0xc8
   3dd9b:	89 0d 50 06 03 00    	mov    DWORD PTR ds:0x30650,ecx
   3dda1:	ba 40 01 00 00       	mov    edx,0x140
   3dda6:	89 15 4c 06 03 00    	mov    DWORD PTR ds:0x3064c,edx
   3ddac:	e8 cb 00 00 00       	call   0x3de7c
   3ddb1:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003de7c <.data+0x3de7c>:
   3de7c:	8b 35 48 06 03 00    	mov    esi,DWORD PTR ds:0x30648
   3de82:	8b 1d 60 06 03 00    	mov    ebx,DWORD PTR ds:0x30660
   3de88:	8b 3d 44 06 03 00    	mov    edi,DWORD PTR ds:0x30644
   3de8e:	8b 0d 50 06 03 00    	mov    ecx,DWORD PTR ds:0x30650
   3de94:	a1 74 06 03 00       	mov    eax,ds:0x30674
   3de99:	8b 15 68 06 03 00    	mov    edx,DWORD PTR ds:0x30668
   3de9f:	83 f8 00             	cmp    eax,0x0
   3dea2:	7d 1b                	jge    0x3debf
   3dea4:	f7 da                	neg    edx
   3dea6:	3b c2                	cmp    eax,edx
   3dea8:	7f 03                	jg     0x3dead
   3deaa:	42                   	inc    edx
   3deab:	8b c2                	mov    eax,edx
   3dead:	a3 7c 06 03 00       	mov    ds:0x3067c,eax
   3deb2:	f7 d8                	neg    eax
   3deb4:	0f af 05 64 06 03 00 	imul   eax,DWORD PTR ds:0x30664
   3debb:	03 d8                	add    ebx,eax
   3debd:	eb 0b                	jmp    0x3deca
   3debf:	3b c2                	cmp    eax,edx
   3dec1:	7c 02                	jl     0x3dec5
   3dec3:	8b c2                	mov    eax,edx
   3dec5:	a3 7c 06 03 00       	mov    ds:0x3067c,eax
   3deca:	a1 6c 06 03 00       	mov    eax,ds:0x3066c
   3decf:	8b 15 64 06 03 00    	mov    edx,DWORD PTR ds:0x30664
   3ded5:	83 f8 00             	cmp    eax,0x0
   3ded8:	7e 02                	jle    0x3dedc
   3deda:	2b c2                	sub    eax,edx
   3dedc:	f7 da                	neg    edx
   3dede:	3b c2                	cmp    eax,edx
   3dee0:	7f 02                	jg     0x3dee4
   3dee2:	2b c2                	sub    eax,edx
   3dee4:	a3 6c 06 03 00       	mov    ds:0x3066c,eax
   3dee9:	2b d8                	sub    ebx,eax
   3deeb:	8b 15 80 06 03 00    	mov    edx,DWORD PTR ds:0x30680
   3def1:	f7 da                	neg    edx
   3def3:	39 15 54 06 03 00    	cmp    DWORD PTR ds:0x30654,edx
   3def9:	7f 06                	jg     0x3df01
   3defb:	29 15 54 06 03 00    	sub    DWORD PTR ds:0x30654,edx
   3df01:	83 3d 54 06 03 00 00 	cmp    DWORD PTR ds:0x30654,0x0
   3df08:	7e 14                	jle    0x3df1e
   3df0a:	8b 15 80 06 03 00    	mov    edx,DWORD PTR ds:0x30680
   3df10:	2b 15 54 06 03 00    	sub    edx,DWORD PTR ds:0x30654
   3df16:	f7 da                	neg    edx
   3df18:	89 15 54 06 03 00    	mov    DWORD PTR ds:0x30654,edx
   3df1e:	c7 05 ac 09 03 00 00 	mov    DWORD PTR ds:0x309ac,0x0
   3df25:	00 00 00
   3df28:	8b 15 5c 06 03 00    	mov    edx,DWORD PTR ds:0x3065c
   3df2e:	83 fa 00             	cmp    edx,0x0
   3df31:	7f 1d                	jg     0x3df50
   3df33:	f7 da                	neg    edx
   3df35:	3b 15 84 06 03 00    	cmp    edx,DWORD PTR ds:0x30684
   3df3b:	7e 06                	jle    0x3df43
   3df3d:	8b 15 84 06 03 00    	mov    edx,DWORD PTR ds:0x30684
   3df43:	c1 e2 02             	shl    edx,0x2
   3df46:	81 c2 88 06 03 00    	add    edx,0x30688
   3df4c:	03 32                	add    esi,DWORD PTR [edx]
   3df4e:	eb 13                	jmp    0x3df63
   3df50:	81 fa c8 00 00 00    	cmp    edx,0xc8
   3df56:	7e 05                	jle    0x3df5d
   3df58:	ba c8 00 00 00       	mov    edx,0xc8
   3df5d:	89 15 ac 09 03 00    	mov    DWORD PTR ds:0x309ac,edx
   3df63:	c7 05 14 06 03 00 38 	mov    DWORD PTR ds:0x30614,0x54f38
   3df6a:	4f 05 00
   3df6d:	53                   	push   ebx
   3df6e:	51                   	push   ecx
   3df6f:	57                   	push   edi
   3df70:	8b ee                	mov    ebp,esi
   3df72:	83 c5 14             	add    ebp,0x14
   3df75:	a1 54 06 03 00       	mov    eax,ds:0x30654
   3df7a:	2b 46 10             	sub    eax,DWORD PTR [esi+0x10]
   3df7d:	83 f8 00             	cmp    eax,0x0
   3df80:	0f 84 af 00 00 00    	je     0x3e035
   3df86:	7c 59                	jl     0x3dfe1
   3df88:	8b 4e 08             	mov    ecx,DWORD PTR [esi+0x8]
   3df8b:	03 c8                	add    ecx,eax
   3df8d:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   3df90:	8b d0                	mov    edx,eax
   3df92:	83 c2 14             	add    edx,0x14
   3df95:	03 d6                	add    edx,esi
   3df97:	8b 02                	mov    eax,DWORD PTR [edx]
   3df99:	c1 e8 10             	shr    eax,0x10
   3df9c:	3b c8                	cmp    ecx,eax
   3df9e:	0f 8e 8e 00 00 00    	jle    0x3e032
   3dfa4:	2b c8                	sub    ecx,eax
   3dfa6:	8b c1                	mov    eax,ecx
   3dfa8:	83 7e 04 00          	cmp    DWORD PTR [esi+0x4],0x0
   3dfac:	75 11                	jne    0x3dfbf
   3dfae:	8b 4e 14             	mov    ecx,DWORD PTR [esi+0x14]
   3dfb1:	c1 e9 10             	shr    ecx,0x10
   3dfb4:	8a 46 0d             	mov    al,BYTE PTR [esi+0xd]
   3dfb7:	88 46 0c             	mov    BYTE PTR [esi+0xc],al
   3dfba:	eb 76                	jmp    0x3e032
   3dfbc:	90                   	nop
   3dfbd:	90                   	nop
   3dfbe:	90                   	nop
   3dfbf:	f6 56 0c             	not    BYTE PTR [esi+0xc]
   3dfc2:	33 c9                	xor    ecx,ecx
   3dfc4:	80 7e 0c 00          	cmp    BYTE PTR [esi+0xc],0x0
   3dfc8:	74 08                	je     0x3dfd2
   3dfca:	8b 0a                	mov    ecx,DWORD PTR [edx]
   3dfcc:	81 e1 ff ff 00 00    	and    ecx,0xffff
   3dfd2:	c7 46 08 00 00 00 00 	mov    DWORD PTR [esi+0x8],0x0
   3dfd9:	83 c1 04             	add    ecx,0x4
   3dfdc:	29 4e 04             	sub    DWORD PTR [esi+0x4],ecx
   3dfdf:	eb a7                	jmp    0x3df88
   3dfe1:	83 3d 54 06 03 00 00 	cmp    DWORD PTR ds:0x30654,0x0
   3dfe8:	7d 4b                	jge    0x3e035
   3dfea:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   3dfee:	7e 05                	jle    0x3dff5
   3dff0:	a1 54 06 03 00       	mov    eax,ds:0x30654
   3dff5:	8b 4e 08             	mov    ecx,DWORD PTR [esi+0x8]
   3dff8:	03 c8                	add    ecx,eax
   3dffa:	0b c9                	or     ecx,ecx
   3dffc:	7f 34                	jg     0x3e032
   3dffe:	8b c1                	mov    eax,ecx
   3e000:	f6 56 0c             	not    BYTE PTR [esi+0xc]
   3e003:	8b 56 04             	mov    edx,DWORD PTR [esi+0x4]
   3e006:	83 c2 14             	add    edx,0x14
   3e009:	03 d6                	add    edx,esi
   3e00b:	80 7e 0c 00          	cmp    BYTE PTR [esi+0xc],0x0
   3e00f:	74 04                	je     0x3e015
   3e011:	33 d2                	xor    edx,edx
   3e013:	eb 05                	jmp    0x3e01a
   3e015:	8b 12                	mov    edx,DWORD PTR [edx]
   3e017:	c1 ea 10             	shr    edx,0x10
   3e01a:	83 c2 04             	add    edx,0x4
   3e01d:	03 56 04             	add    edx,DWORD PTR [esi+0x4]
   3e020:	89 56 04             	mov    DWORD PTR [esi+0x4],edx
   3e023:	83 c2 14             	add    edx,0x14
   3e026:	03 d6                	add    edx,esi
   3e028:	8b 12                	mov    edx,DWORD PTR [edx]
   3e02a:	c1 ea 10             	shr    edx,0x10
   3e02d:	89 56 08             	mov    DWORD PTR [esi+0x8],edx
   3e030:	eb c3                	jmp    0x3dff5
   3e032:	89 4e 08             	mov    DWORD PTR [esi+0x8],ecx
   3e035:	a1 54 06 03 00       	mov    eax,ds:0x30654
   3e03a:	89 46 10             	mov    DWORD PTR [esi+0x10],eax
   3e03d:	8b 15 4c 06 03 00    	mov    edx,DWORD PTR ds:0x3064c
   3e043:	a1 6c 06 03 00       	mov    eax,ds:0x3066c
   3e048:	03 d0                	add    edx,eax
   3e04a:	f7 d8                	neg    eax
   3e04c:	a3 78 06 03 00       	mov    ds:0x30678,eax
   3e051:	ad                   	lods   eax,DWORD PTR ds:[esi]
   3e052:	03 05 48 06 03 00    	add    eax,DWORD PTR ds:0x30648
   3e058:	83 3d ac 09 03 00 00 	cmp    DWORD PTR ds:0x309ac,0x0
   3e05f:	74 0b                	je     0x3e06c
   3e061:	ff 0d ac 09 03 00    	dec    DWORD PTR ds:0x309ac
   3e067:	8b c6                	mov    eax,esi
   3e069:	83 e8 04             	sub    eax,0x4
   3e06c:	50                   	push   eax
   3e06d:	8b 0d 14 06 03 00    	mov    ecx,DWORD PTR ds:0x30614
   3e073:	66 83 39 ff          	cmp    WORD PTR [ecx],0xffff
   3e077:	74 0a                	je     0x3e083
   3e079:	66 83 39 18          	cmp    WORD PTR [ecx],0x18
   3e07d:	0f 8c cd 01 00 00    	jl     0x3e250
   3e083:	ad                   	lods   eax,DWORD PTR ds:[esi]
   3e084:	83 c0 10             	add    eax,0x10
   3e087:	03 c6                	add    eax,esi
   3e089:	50                   	push   eax
   3e08a:	ad                   	lods   eax,DWORD PTR ds:[esi]
   3e08b:	8b c8                	mov    ecx,eax
   3e08d:	ad                   	lods   eax,DWORD PTR ds:[esi]
   3e08e:	5e                   	pop    esi
   3e08f:	0a c0                	or     al,al
   3e091:	74 0c                	je     0x3e09f
   3e093:	50                   	push   eax
   3e094:	8b 46 fc             	mov    eax,DWORD PTR [esi-0x4]
   3e097:	c1 e8 10             	shr    eax,0x10
   3e09a:	2b c1                	sub    eax,ecx
   3e09c:	03 f0                	add    esi,eax
   3e09e:	58                   	pop    eax
   3e09f:	91                   	xchg   ecx,eax
   3e0a0:	0a c9                	or     cl,cl
   3e0a2:	74 5f                	je     0x3e103
   3e0a4:	eb 04                	jmp    0x3e0aa
   3e0a6:	ad                   	lods   eax,DWORD PTR ds:[esi]
   3e0a7:	c1 e8 10             	shr    eax,0x10
   3e0aa:	2b d0                	sub    edx,eax
   3e0ac:	79 2b                	jns    0x3e0d9
   3e0ae:	03 c2                	add    eax,edx
   3e0b0:	03 d8                	add    ebx,eax
   3e0b2:	50                   	push   eax
   3e0b3:	83 f8 04             	cmp    eax,0x4
   3e0b6:	78 14                	js     0x3e0cc
   3e0b8:	8b cf                	mov    ecx,edi
   3e0ba:	f6 d1                	not    cl
   3e0bc:	fe c1                	inc    cl
   3e0be:	83 e1 03             	and    ecx,0x3
   3e0c1:	2b c1                	sub    eax,ecx
   3e0c3:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e0c5:	8b c8                	mov    ecx,eax
   3e0c7:	c1 e9 02             	shr    ecx,0x2
   3e0ca:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3e0cc:	8b c8                	mov    ecx,eax
   3e0ce:	83 e1 03             	and    ecx,0x3
   3e0d1:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e0d3:	58                   	pop    eax
   3e0d4:	e9 4f 01 00 00       	jmp    0x3e228
   3e0d9:	03 d8                	add    ebx,eax
   3e0db:	50                   	push   eax
   3e0dc:	83 f8 04             	cmp    eax,0x4
   3e0df:	78 14                	js     0x3e0f5
   3e0e1:	8b cf                	mov    ecx,edi
   3e0e3:	f6 d1                	not    cl
   3e0e5:	fe c1                	inc    cl
   3e0e7:	83 e1 03             	and    ecx,0x3
   3e0ea:	2b c1                	sub    eax,ecx
   3e0ec:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e0ee:	8b c8                	mov    ecx,eax
   3e0f0:	c1 e9 02             	shr    ecx,0x2
   3e0f3:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3e0f5:	8b c8                	mov    ecx,eax
   3e0f7:	83 e1 03             	and    ecx,0x3
   3e0fa:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e0fc:	58                   	pop    eax
   3e0fd:	eb 00                	jmp    0x3e0ff
   3e0ff:	ad                   	lods   eax,DWORD PTR ds:[esi]
   3e100:	c1 e8 10             	shr    eax,0x10
   3e103:	2b d0                	sub    edx,eax
   3e105:	0f 89 99 00 00 00    	jns    0x3e1a4
   3e10b:	3d ff 3f 00 00       	cmp    eax,0x3fff
   3e110:	7c 3e                	jl     0x3e150
   3e112:	03 d0                	add    edx,eax
   3e114:	2d ff 3f 00 00       	sub    eax,0x3fff
   3e119:	2b d0                	sub    edx,eax
   3e11b:	78 5d                	js     0x3e17a
   3e11d:	87 f3                	xchg   ebx,esi
   3e11f:	50                   	push   eax
   3e120:	83 f8 04             	cmp    eax,0x4
   3e123:	78 14                	js     0x3e139
   3e125:	8b cf                	mov    ecx,edi
   3e127:	f6 d1                	not    cl
   3e129:	fe c1                	inc    cl
   3e12b:	83 e1 03             	and    ecx,0x3
   3e12e:	2b c1                	sub    eax,ecx
   3e130:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e132:	8b c8                	mov    ecx,eax
   3e134:	c1 e9 02             	shr    ecx,0x2
   3e137:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3e139:	8b c8                	mov    ecx,eax
   3e13b:	83 e1 03             	and    ecx,0x3
   3e13e:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e140:	58                   	pop    eax
   3e141:	87 f3                	xchg   ebx,esi
   3e143:	8b f5                	mov    esi,ebp
   3e145:	80 7e f9 00          	cmp    BYTE PTR [esi-0x7],0x0
   3e149:	74 b4                	je     0x3e0ff
   3e14b:	e9 56 ff ff ff       	jmp    0x3e0a6
   3e150:	03 c2                	add    eax,edx
   3e152:	87 f3                	xchg   ebx,esi
   3e154:	50                   	push   eax
   3e155:	83 f8 04             	cmp    eax,0x4
   3e158:	78 14                	js     0x3e16e
   3e15a:	8b cf                	mov    ecx,edi
   3e15c:	f6 d1                	not    cl
   3e15e:	fe c1                	inc    cl
   3e160:	83 e1 03             	and    ecx,0x3
   3e163:	2b c1                	sub    eax,ecx
   3e165:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e167:	8b c8                	mov    ecx,eax
   3e169:	c1 e9 02             	shr    ecx,0x2
   3e16c:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3e16e:	8b c8                	mov    ecx,eax
   3e170:	83 e1 03             	and    ecx,0x3
   3e173:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e175:	58                   	pop    eax
   3e176:	87 f3                	xchg   ebx,esi
   3e178:	eb 55                	jmp    0x3e1cf
   3e17a:	03 c2                	add    eax,edx
   3e17c:	87 f3                	xchg   ebx,esi
   3e17e:	50                   	push   eax
   3e17f:	83 f8 04             	cmp    eax,0x4
   3e182:	78 14                	js     0x3e198
   3e184:	8b cf                	mov    ecx,edi
   3e186:	f6 d1                	not    cl
   3e188:	fe c1                	inc    cl
   3e18a:	83 e1 03             	and    ecx,0x3
   3e18d:	2b c1                	sub    eax,ecx
   3e18f:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e191:	8b c8                	mov    ecx,eax
   3e193:	c1 e9 02             	shr    ecx,0x2
   3e196:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3e198:	8b c8                	mov    ecx,eax
   3e19a:	83 e1 03             	and    ecx,0x3
   3e19d:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e19f:	58                   	pop    eax
   3e1a0:	87 f3                	xchg   ebx,esi
   3e1a2:	eb 57                	jmp    0x3e1fb
   3e1a4:	87 f3                	xchg   ebx,esi
   3e1a6:	50                   	push   eax
   3e1a7:	83 f8 04             	cmp    eax,0x4
   3e1aa:	78 14                	js     0x3e1c0
   3e1ac:	8b cf                	mov    ecx,edi
   3e1ae:	f6 d1                	not    cl
   3e1b0:	fe c1                	inc    cl
   3e1b2:	83 e1 03             	and    ecx,0x3
   3e1b5:	2b c1                	sub    eax,ecx
   3e1b7:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e1b9:	8b c8                	mov    ecx,eax
   3e1bb:	c1 e9 02             	shr    ecx,0x2
   3e1be:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3e1c0:	8b c8                	mov    ecx,eax
   3e1c2:	83 e1 03             	and    ecx,0x3
   3e1c5:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e1c7:	58                   	pop    eax
   3e1c8:	87 f3                	xchg   ebx,esi
   3e1ca:	e9 d7 fe ff ff       	jmp    0x3e0a6
   3e1cf:	83 3d 78 06 03 00 00 	cmp    DWORD PTR ds:0x30678,0x0
   3e1d6:	74 78                	je     0x3e250
   3e1d8:	90                   	nop
   3e1d9:	90                   	nop
   3e1da:	90                   	nop
   3e1db:	90                   	nop
   3e1dc:	2b 1d 4c 06 03 00    	sub    ebx,DWORD PTR ds:0x3064c
   3e1e2:	8b c2                	mov    eax,edx
   3e1e4:	f7 d8                	neg    eax
   3e1e6:	8b 15 78 06 03 00    	mov    edx,DWORD PTR ds:0x30678
   3e1ec:	c7 05 78 06 03 00 00 	mov    DWORD PTR ds:0x30678,0x0
   3e1f3:	00 00 00
   3e1f6:	e9 08 ff ff ff       	jmp    0x3e103
   3e1fb:	83 3d 78 06 03 00 00 	cmp    DWORD PTR ds:0x30678,0x0
   3e202:	74 4c                	je     0x3e250
   3e204:	2b 1d 4c 06 03 00    	sub    ebx,DWORD PTR ds:0x3064c
   3e20a:	8b c2                	mov    eax,edx
   3e20c:	f7 d8                	neg    eax
   3e20e:	05 ff 3f 00 00       	add    eax,0x3fff
   3e213:	8b 15 78 06 03 00    	mov    edx,DWORD PTR ds:0x30678
   3e219:	c7 05 78 06 03 00 00 	mov    DWORD PTR ds:0x30678,0x0
   3e220:	00 00 00
   3e223:	e9 db fe ff ff       	jmp    0x3e103
   3e228:	83 3d 78 06 03 00 00 	cmp    DWORD PTR ds:0x30678,0x0
   3e22f:	74 1f                	je     0x3e250
   3e231:	2b 1d 4c 06 03 00    	sub    ebx,DWORD PTR ds:0x3064c
   3e237:	8b c2                	mov    eax,edx
   3e239:	f7 d8                	neg    eax
   3e23b:	8b 15 78 06 03 00    	mov    edx,DWORD PTR ds:0x30678
   3e241:	c7 05 78 06 03 00 00 	mov    DWORD PTR ds:0x30678,0x0
   3e248:	00 00 00
   3e24b:	e9 5a fe ff ff       	jmp    0x3e0aa
   3e250:	83 05 14 06 03 00 0e 	add    DWORD PTR ds:0x30614,0xe
   3e257:	5e                   	pop    esi
   3e258:	5f                   	pop    edi
   3e259:	59                   	pop    ecx
   3e25a:	5b                   	pop    ebx
   3e25b:	03 1d 64 06 03 00    	add    ebx,DWORD PTR ds:0x30664
   3e261:	83 3d 7c 06 03 00 00 	cmp    DWORD PTR ds:0x3067c,0x0
   3e268:	74 32                	je     0x3e29c
   3e26a:	7f 24                	jg     0x3e290
   3e26c:	a1 68 06 03 00       	mov    eax,ds:0x30668
   3e271:	0f af 05 64 06 03 00 	imul   eax,DWORD PTR ds:0x30664
   3e278:	03 05 60 06 03 00    	add    eax,DWORD PTR ds:0x30660
   3e27e:	3b d8                	cmp    ebx,eax
   3e280:	7c 1a                	jl     0x3e29c
   3e282:	ff 05 7c 06 03 00    	inc    DWORD PTR ds:0x3067c
   3e288:	2b 1d 64 06 03 00    	sub    ebx,DWORD PTR ds:0x30664
   3e28e:	eb 0c                	jmp    0x3e29c
   3e290:	ff 0d 7c 06 03 00    	dec    DWORD PTR ds:0x3067c
   3e296:	2b 1d 64 06 03 00    	sub    ebx,DWORD PTR ds:0x30664
   3e29c:	81 c7 40 01 00 00    	add    edi,0x140
   3e2a2:	49                   	dec    ecx
   3e2a3:	0f 85 c4 fc ff ff    	jne    0x3df6d
   3e2a9:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003e2aa <.data+0x3e2aa>:
   3e2aa:	8b 0d fe 05 03 00    	mov    ecx,DWORD PTR ds:0x305fe
   3e2b0:	8b 35 20 06 03 00    	mov    esi,DWORD PTR ds:0x30620
   3e2b6:	81 c6 20 03 00 00    	add    esi,0x320
   3e2bc:	89 35 02 06 03 00    	mov    DWORD PTR ds:0x30602,esi
   3e2c2:	8b 3d 1c 06 03 00    	mov    edi,DWORD PTR ds:0x3061c
   3e2c8:	89 3d 06 06 03 00    	mov    DWORD PTR ds:0x30606,edi
   3e2ce:	66 c7 05 10 06 03 00 	mov    WORD PTR ds:0x30610,0x0
   3e2d5:	00 00
   3e2d7:	66 c7 05 0e 06 03 00 	mov    WORD PTR ds:0x3060e,0x0
   3e2de:	00 00
   3e2e0:	51                   	push   ecx
   3e2e1:	33 d2                	xor    edx,edx
   3e2e3:	8b ef                	mov    ebp,edi
   3e2e5:	83 c7 14             	add    edi,0x14
   3e2e8:	c7 45 04 00 00 00 00 	mov    DWORD PTR [ebp+0x4],0x0
   3e2ef:	c7 45 10 00 00 00 00 	mov    DWORD PTR [ebp+0x10],0x0
   3e2f6:	80 3e 00             	cmp    BYTE PTR [esi],0x0
   3e2f9:	75 49                	jne    0x3e344
   3e2fb:	c7 45 0c 00 00 00 00 	mov    DWORD PTR [ebp+0xc],0x0
   3e302:	56                   	push   esi
   3e303:	33 c9                	xor    ecx,ecx
   3e305:	3b 15 fa 05 03 00    	cmp    edx,DWORD PTR ds:0x305fa
   3e30b:	74 0a                	je     0x3e317
   3e30d:	80 3e 00             	cmp    BYTE PTR [esi],0x0
   3e310:	75 05                	jne    0x3e317
   3e312:	41                   	inc    ecx
   3e313:	42                   	inc    edx
   3e314:	46                   	inc    esi
   3e315:	eb ee                	jmp    0x3e305
   3e317:	5e                   	pop    esi
   3e318:	c1 e1 10             	shl    ecx,0x10
   3e31b:	66 8b 0d 10 06 03 00 	mov    cx,WORD PTR ds:0x30610
   3e322:	66 89 0d 0e 06 03 00 	mov    WORD PTR ds:0x3060e,cx
   3e329:	89 0f                	mov    DWORD PTR [edi],ecx
   3e32b:	c1 e9 10             	shr    ecx,0x10
   3e32e:	66 89 0d 10 06 03 00 	mov    WORD PTR ds:0x30610,cx
   3e335:	83 c7 04             	add    edi,0x4
   3e338:	03 f1                	add    esi,ecx
   3e33a:	3b 15 fa 05 03 00    	cmp    edx,DWORD PTR ds:0x305fa
   3e340:	74 6b                	je     0x3e3ad
   3e342:	eb 07                	jmp    0x3e34b
   3e344:	c7 45 0c ff ff 00 00 	mov    DWORD PTR [ebp+0xc],0xffff
   3e34b:	56                   	push   esi
   3e34c:	33 c9                	xor    ecx,ecx
   3e34e:	3b 15 fa 05 03 00    	cmp    edx,DWORD PTR ds:0x305fa
   3e354:	74 0b                	je     0x3e361
   3e356:	8a 06                	mov    al,BYTE PTR [esi]
   3e358:	3c 00                	cmp    al,0x0
   3e35a:	74 05                	je     0x3e361
   3e35c:	41                   	inc    ecx
   3e35d:	42                   	inc    edx
   3e35e:	46                   	inc    esi
   3e35f:	eb ed                	jmp    0x3e34e
   3e361:	5e                   	pop    esi
   3e362:	c1 e1 10             	shl    ecx,0x10
   3e365:	66 8b 0d 10 06 03 00 	mov    cx,WORD PTR ds:0x30610
   3e36c:	66 89 0d 0e 06 03 00 	mov    WORD PTR ds:0x3060e,cx
   3e373:	89 0f                	mov    DWORD PTR [edi],ecx
   3e375:	c1 e9 10             	shr    ecx,0x10
   3e378:	66 89 0d 10 06 03 00 	mov    WORD PTR ds:0x30610,cx
   3e37f:	83 c7 04             	add    edi,0x4
   3e382:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3e384:	3b 15 fa 05 03 00    	cmp    edx,DWORD PTR ds:0x305fa
   3e38a:	74 05                	je     0x3e391
   3e38c:	e9 71 ff ff ff       	jmp    0x3e302
   3e391:	66 8b 0d 10 06 03 00 	mov    cx,WORD PTR ds:0x30610
   3e398:	66 89 0d 0e 06 03 00 	mov    WORD PTR ds:0x3060e,cx
   3e39f:	c7 07 00 00 00 00    	mov    DWORD PTR [edi],0x0
   3e3a5:	83 c7 04             	add    edi,0x4
   3e3a8:	b9 00 00 00 00       	mov    ecx,0x0
   3e3ad:	b8 ff 3f 00 00       	mov    eax,0x3fff
   3e3b2:	03 c1                	add    eax,ecx
   3e3b4:	c1 e0 10             	shl    eax,0x10
   3e3b7:	66 a1 0e 06 03 00    	mov    ax,ds:0x3060e
   3e3bd:	89 47 fc             	mov    DWORD PTR [edi-0x4],eax
   3e3c0:	8b 45 14             	mov    eax,DWORD PTR [ebp+0x14]
   3e3c3:	c1 e8 10             	shr    eax,0x10
   3e3c6:	89 45 08             	mov    DWORD PTR [ebp+0x8],eax

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003e8fc <.data+0x3e8fc>:
   3e8fc:	bf 28 12 03 00       	mov    edi,0x31228
   3e901:	8b 35 f2 84 06 00    	mov    esi,DWORD PTR ds:0x684f2
   3e907:	0f bf 46 0a          	movsx  eax,WORD PTR [esi+0xa]
   3e90b:	c1 f8 03             	sar    eax,0x3
   3e90e:	f7 d8                	neg    eax
   3e910:	a3 08 0c 03 00       	mov    ds:0x30c08,eax
   3e915:	b9 2a 00 00 00       	mov    ecx,0x2a
   3e91a:	2b 3d ce 0f 03 00    	sub    edi,DWORD PTR ds:0x30fce
   3e920:	2b 3d ce 0f 03 00    	sub    edi,DWORD PTR ds:0x30fce
   3e926:	2b ed                	sub    ebp,ebp
   3e928:	51                   	push   ecx
   3e929:	0f bf 46 0a          	movsx  eax,WORD PTR [esi+0xa]
   3e92d:	c1 f8 03             	sar    eax,0x3
   3e930:	f7 d8                	neg    eax
   3e932:	b9 40 00 00 00       	mov    ecx,0x40
   3e937:	a3 08 0c 03 00       	mov    ds:0x30c08,eax
   3e93c:	bb 40 00 00 00       	mov    ebx,0x40
   3e941:	c1 e0 10             	shl    eax,0x10
   3e944:	99                   	cdq
   3e945:	f7 fb                	idiv   ebx
   3e947:	8b d0                	mov    edx,eax
   3e949:	8b c5                	mov    eax,ebp
   3e94b:	2b 15 0c 0c 03 00    	sub    edx,DWORD PTR ds:0x30c0c
   3e951:	03 c2                	add    eax,edx
   3e953:	c1 c8 10             	ror    eax,0x10
   3e956:	66 ab                	stos   WORD PTR es:[edi],ax
   3e958:	c1 c0 10             	rol    eax,0x10
   3e95b:	49                   	dec    ecx
   3e95c:	75 f3                	jne    0x3e951
   3e95e:	8b e8                	mov    ebp,eax
   3e960:	83 c6 0e             	add    esi,0xe
   3e963:	59                   	pop    ecx
   3e964:	49                   	dec    ecx
   3e965:	66 a1 28 12 03 00    	mov    ax,ds:0x31228
   3e96b:	c1 e0 10             	shl    eax,0x10
   3e96e:	2b e8                	sub    ebp,eax
   3e970:	c1 e8 10             	shr    eax,0x10
   3e973:	81 ef 80 00 00 00    	sub    edi,0x80
   3e979:	b2 40                	mov    dl,0x40
   3e97b:	66 29 07             	sub    WORD PTR [edi],ax
   3e97e:	83 c7 02             	add    edi,0x2
   3e981:	fe ca                	dec    dl
   3e983:	75 f6                	jne    0x3e97b

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00060fb9 <.data+0x60fb9>:
   60fb9:	ba a6 37 05 00       	mov    edx,0x537a6
   60fbe:	83 3d b5 31 05 00 00 	cmp    DWORD PTR ds:0x531b5,0x0
   60fc5:	75 05                	jne    0x60fcc
   60fc7:	ba 80 37 05 00       	mov    edx,0x53780
   60fcc:	b8 ea 31 05 00       	mov    eax,0x531ea
   60fd1:	8b 38                	mov    edi,DWORD PTR [eax]
   60fd3:	be fa 31 05 00       	mov    esi,0x531fa
   60fd8:	8b da                	mov    ebx,edx
   60fda:	2b df                	sub    ebx,edi
   60fdc:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   60fdd:	89 1f                	mov    DWORD PTR [edi],ebx
   60fdf:	83 c0 04             	add    eax,0x4
   60fe2:	3d fa 31 05 00       	cmp    eax,0x531fa
   60fe7:	75 e8                	jne    0x60fd1
   60fe9:	c3                   	ret
   60fea:	14 37                	adc    al,0x37
   60fec:	05 00 2f 37 05       	add    eax,0x5372f00
   60ff1:	00 5b 37             	add    BYTE PTR [ebx+0x37],bl
   60ff4:	05 00 7d 37 05       	add    eax,0x5377d00
   60ff9:	00 e9                	add    cl,ch
   60ffb:	86 05 00 00 c7 05    	xchg   BYTE PTR ds:0x5c70000,al
   61001:	18 43 05             	sbb    BYTE PTR [ebx+0x5],al
   61004:	00 38                	add    BYTE PTR [eax],bh
   61006:	43                   	inc    ebx
   61007:	05 00 bf 38 4f       	add    eax,0x4f38bf00
   6100c:	05 00 b9 c7 00       	add    eax,0xc7b900
   61011:	00 00                	add    BYTE PTR [eax],al
   61013:	b8 ff ff ff ff       	mov    eax,0xffffffff
   61018:	66 ab                	stos   WORD PTR es:[edi],ax
   6101a:	83 c7 0c             	add    edi,0xc
   6101d:	e2 f9                	loop   0x61018
   6101f:	c7 05 a4 10 03 00 28 	mov    DWORD PTR ds:0x310a4,0x31228
   61026:	12 03 00
   61029:	66 c7 05 de 0f 03 00 	mov    WORD PTR ds:0x30fde,0x0
   61030:	00 00
   61032:	8b 35 f2 84 06 00    	mov    esi,DWORD PTR ds:0x684f2
   61038:	bf 38 4f 05 00       	mov    edi,0x54f38
   6103d:	bd 40 00 00 00       	mov    ebp,0x40
   61042:	89 2d d2 0f 03 00    	mov    DWORD PTR ds:0x30fd2,ebp
   61048:	b8 40 00 00 00       	mov    eax,0x40
   6104d:	2b 05 ce 0f 03 00    	sub    eax,DWORD PTR ds:0x30fce
   61053:	a3 d6 0f 03 00       	mov    ds:0x30fd6,eax
   61058:	e8 77 00 00 00       	call   0x610d4
   6105d:	83 c6 0e             	add    esi,0xe
   61060:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   61066:	75 05                	jne    0x6106d
   61068:	be fe 84 06 00       	mov    esi,0x684fe
   6106d:	a1 d6 0f 03 00       	mov    eax,ds:0x30fd6
   61072:	03 c0                	add    eax,eax
   61074:	01 05 a4 10 03 00    	add    DWORD PTR ds:0x310a4,eax
   6107a:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   61080:	89 2d d2 0f 03 00    	mov    DWORD PTR ds:0x30fd2,ebp
   61086:	c7 05 d6 0f 03 00 40 	mov    DWORD PTR ds:0x30fd6,0x40
   6108d:	00 00 00
   61090:	e8 3f 00 00 00       	call   0x610d4
   61095:	83 c6 0e             	add    esi,0xe
   61098:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   6109e:	75 05                	jne    0x610a5
   610a0:	be fe 84 06 00       	mov    esi,0x684fe
   610a5:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   610ab:	89 2d d2 0f 03 00    	mov    DWORD PTR ds:0x30fd2,ebp
   610b1:	a1 d6 0f 03 00       	mov    eax,ds:0x30fd6
   610b6:	03 c0                	add    eax,eax
   610b8:	01 05 a4 10 03 00    	add    DWORD PTR ds:0x310a4,eax
   610be:	a1 d4 81 04 00       	mov    eax,ds:0x481d4
   610c3:	83 e8 40             	sub    eax,0x40
   610c6:	3b e8                	cmp    ebp,eax
   610c8:	7c c6                	jl     0x61090
   610ca:	c3                   	ret
   610cb:	62 00                	bound  eax,QWORD PTR [eax]
   610cd:	00 00                	add    BYTE PTR [eax],al
   610cf:	62 00                	bound  eax,QWORD PTR [eax]
   610d1:	00 00                	add    BYTE PTR [eax],al
   610d3:	90                   	nop
   610d4:	8b c6                	mov    eax,esi
   610d6:	83 c0 0e             	add    eax,0xe
   610d9:	3b 05 f6 84 06 00    	cmp    eax,DWORD PTR ds:0x684f6
   610df:	7c 05                	jl     0x610e6
   610e1:	b8 fe 84 06 00       	mov    eax,0x684fe
   610e6:	0f bf 40 02          	movsx  eax,WORD PTR [eax+0x2]
   610ea:	8b 1d f8 0f 03 00    	mov    ebx,DWORD PTR ds:0x30ff8
   610f0:	2b d8                	sub    ebx,eax
   610f2:	0f bf 4e 02          	movsx  ecx,WORD PTR [esi+0x2]
   610f6:	a1 f8 0f 03 00       	mov    eax,ds:0x30ff8
   610fb:	2b c1                	sub    eax,ecx
   610fd:	50                   	push   eax
   610fe:	53                   	push   ebx
   610ff:	93                   	xchg   ebx,eax
   61100:	2b c3                	sub    eax,ebx
   61102:	c1 e0 10             	shl    eax,0x10
   61105:	b9 40 00 00 00       	mov    ecx,0x40
   6110a:	2b 0d d6 0f 03 00    	sub    ecx,DWORD PTR ds:0x30fd6
   61110:	f7 e9                	imul   ecx
   61112:	bb 40 00 00 00       	mov    ebx,0x40
   61117:	f7 fb                	idiv   ebx
   61119:	c1 f8 10             	sar    eax,0x10
   6111c:	8b c8                	mov    ecx,eax
   6111e:	5b                   	pop    ebx
   6111f:	58                   	pop    eax
   61120:	03 c1                	add    eax,ecx
   61122:	50                   	push   eax
   61123:	53                   	push   ebx
   61124:	55                   	push   ebp
   61125:	83 ed 40             	sub    ebp,0x40
   61128:	a1 34 35 05 00       	mov    eax,ds:0x53534
   6112d:	f7 ed                	imul   ebp
   6112f:	c1 f8 10             	sar    eax,0x10
   61132:	8b c8                	mov    ecx,eax
   61134:	a1 34 35 05 00       	mov    eax,ds:0x53534
   61139:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   6113f:	f7 ed                	imul   ebp
   61141:	c1 f8 10             	sar    eax,0x10
   61144:	8b d0                	mov    edx,eax
   61146:	5d                   	pop    ebp
   61147:	5b                   	pop    ebx
   61148:	58                   	pop    eax
   61149:	03 c1                	add    eax,ecx
   6114b:	03 da                	add    ebx,edx
   6114d:	c1 e0 06             	shl    eax,0x6
   61150:	c1 e3 06             	shl    ebx,0x6
   61153:	99                   	cdq
   61154:	f7 fd                	idiv   ebp
   61156:	50                   	push   eax
   61157:	55                   	push   ebp
   61158:	8b c3                	mov    eax,ebx
   6115a:	99                   	cdq
   6115b:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   61161:	3b 2d d4 81 04 00    	cmp    ebp,DWORD PTR ds:0x481d4
   61167:	7c 07                	jl     0x61170
   61169:	8b 2d d4 81 04 00    	mov    ebp,DWORD PTR ds:0x481d4
   6116f:	4d                   	dec    ebp
   61170:	f7 fd                	idiv   ebp
   61172:	8b d8                	mov    ebx,eax
   61174:	8b d3                	mov    edx,ebx
   61176:	a1 18 43 05 00       	mov    eax,ds:0x54318
   6117b:	83 c2 65             	add    edx,0x65
   6117e:	66 3b 50 fc          	cmp    dx,WORD PTR [eax-0x4]
   61182:	7e 04                	jle    0x61188
   61184:	66 8b 50 fc          	mov    dx,WORD PTR [eax-0x4]
   61188:	66 89 10             	mov    WORD PTR [eax],dx
   6118b:	66 89 68 02          	mov    WORD PTR [eax+0x2],bp
   6118f:	83 05 18 43 05 00 04 	add    DWORD PTR ds:0x54318,0x4
   61196:	5d                   	pop    ebp
   61197:	58                   	pop    eax
   61198:	3b c3                	cmp    eax,ebx
   6119a:	0f 8e 93 01 00 00    	jle    0x61333
   611a0:	83 f8 9c             	cmp    eax,0xffffff9c
   611a3:	0f 8c 8a 01 00 00    	jl     0x61333
   611a9:	83 fb 63             	cmp    ebx,0x63
   611ac:	0f 8f 81 01 00 00    	jg     0x61333
   611b2:	50                   	push   eax
   611b3:	bf 38 4f 05 00       	mov    edi,0x54f38
   611b8:	83 c0 64             	add    eax,0x64
   611bb:	6b c0 0e             	imul   eax,eax,0xe
   611be:	03 f8                	add    edi,eax
   611c0:	58                   	pop    eax
   611c1:	55                   	push   ebp
   611c2:	2b c3                	sub    eax,ebx
   611c4:	8b c8                	mov    ecx,eax
   611c6:	b8 00 c8 00 00       	mov    eax,0xc800
   611cb:	99                   	cdq
   611cc:	f7 fd                	idiv   ebp
   611ce:	8b d8                	mov    ebx,eax
   611d0:	55                   	push   ebp
   611d1:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   611d7:	3b 2d d4 81 04 00    	cmp    ebp,DWORD PTR ds:0x481d4
   611dd:	7c 07                	jl     0x611e6
   611df:	8b 2d d4 81 04 00    	mov    ebp,DWORD PTR ds:0x481d4
   611e5:	4d                   	dec    ebp
   611e6:	b8 00 c8 00 00       	mov    eax,0xc800
   611eb:	99                   	cdq
   611ec:	f7 fd                	idiv   ebp
   611ee:	5d                   	pop    ebp
   611ef:	53                   	push   ebx
   611f0:	93                   	xchg   ebx,eax
   611f1:	2b c3                	sub    eax,ebx
   611f3:	c1 c0 10             	rol    eax,0x10
   611f6:	33 d2                	xor    edx,edx
   611f8:	f7 f9                	idiv   ecx
   611fa:	5b                   	pop    ebx
   611fb:	c1 c3 10             	rol    ebx,0x10
   611fe:	50                   	push   eax
   611ff:	53                   	push   ebx
   61200:	a1 f4 0f 03 00       	mov    eax,ds:0x30ff4
   61205:	c1 e0 06             	shl    eax,0x6
   61208:	99                   	cdq
   61209:	f7 fd                	idiv   ebp
   6120b:	05 a0 00 00 00       	add    eax,0xa0
   61210:	8b d8                	mov    ebx,eax
   61212:	03 2d d6 0f 03 00    	add    ebp,DWORD PTR ds:0x30fd6
   61218:	a1 f4 0f 03 00       	mov    eax,ds:0x30ff4
   6121d:	c1 e0 06             	shl    eax,0x6
   61220:	99                   	cdq
   61221:	f7 fd                	idiv   ebp
   61223:	05 a0 00 00 00       	add    eax,0xa0
   61228:	2b 2d d6 0f 03 00    	sub    ebp,DWORD PTR ds:0x30fd6
   6122e:	53                   	push   ebx
   6122f:	93                   	xchg   ebx,eax
   61230:	2b c3                	sub    eax,ebx
   61232:	c1 c0 10             	rol    eax,0x10
   61235:	99                   	cdq
   61236:	f7 f9                	idiv   ecx
   61238:	8b d0                	mov    edx,eax
   6123a:	5d                   	pop    ebp
   6123b:	c1 c5 10             	rol    ebp,0x10
   6123e:	5b                   	pop    ebx
   6123f:	58                   	pop    eax
   61240:	66 83 3f ff          	cmp    WORD PTR [edi],0xffff
   61244:	74 08                	je     0x6124e
   61246:	83 c7 0e             	add    edi,0xe
   61249:	e9 b5 00 00 00       	jmp    0x61303
   6124e:	51                   	push   ecx
   6124f:	50                   	push   eax
   61250:	52                   	push   edx
   61251:	55                   	push   ebp
   61252:	c1 fd 10             	sar    ebp,0x10
   61255:	66 8b 46 04          	mov    ax,WORD PTR [esi+0x4]
   61259:	66 ab                	stos   WORD PTR es:[edi],ax
   6125b:	66 8b 46 06          	mov    ax,WORD PTR [esi+0x6]
   6125f:	66 ab                	stos   WORD PTR es:[edi],ax
   61261:	66 8b 46 08          	mov    ax,WORD PTR [esi+0x8]
   61265:	66 ab                	stos   WORD PTR es:[edi],ax
   61267:	83 c7 02             	add    edi,0x2
   6126a:	c1 cb 10             	ror    ebx,0x10
   6126d:	66 8b c3             	mov    ax,bx
   61270:	25 ff ff 00 00       	and    eax,0xffff
   61275:	c1 c3 10             	rol    ebx,0x10
   61278:	66 ab                	stos   WORD PTR es:[edi],ax
   6127a:	8b c8                	mov    ecx,eax
   6127c:	b8 00 c8 00 00       	mov    eax,0xc800
   61281:	99                   	cdq
   61282:	f7 f9                	idiv   ecx
   61284:	8b c8                	mov    ecx,eax
   61286:	50                   	push   eax
   61287:	51                   	push   ecx
   61288:	83 e8 40             	sub    eax,0x40
   6128b:	b9 60 ff ff ff       	mov    ecx,0xffffff60
   61290:	99                   	cdq
   61291:	f7 f9                	idiv   ecx
   61293:	83 c0 03             	add    eax,0x3
   61296:	0b c0                	or     eax,eax
   61298:	7d 05                	jge    0x6129f
   6129a:	b8 00 00 00 00       	mov    eax,0x0
   6129f:	66 89 47 02          	mov    WORD PTR [edi+0x2],ax
   612a3:	59                   	pop    ecx
   612a4:	58                   	pop    eax
   612a5:	2b 05 d2 0f 03 00    	sub    eax,DWORD PTR ds:0x30fd2
   612ab:	ba 40 00 00 00       	mov    edx,0x40
   612b0:	2b 15 d6 0f 03 00    	sub    edx,DWORD PTR ds:0x30fd6
   612b6:	03 c2                	add    eax,edx
   612b8:	83 f8 3f             	cmp    eax,0x3f
   612bb:	7e 05                	jle    0x612c2
   612bd:	b8 3f 00 00 00       	mov    eax,0x3f
   612c2:	d1 c8                	ror    eax,1
   612c4:	66 89 47 fc          	mov    WORD PTR [edi-0x4],ax
   612c8:	d1 c0                	rol    eax,1
   612ca:	2b c2                	sub    eax,edx
   612cc:	03 c0                	add    eax,eax
   612ce:	03 05 a4 10 03 00    	add    eax,DWORD PTR ds:0x310a4
   612d4:	0f bf 10             	movsx  edx,WORD PTR [eax]
   612d7:	66 c7 07 00 00       	mov    WORD PTR [edi],0x0
   612dc:	8b c2                	mov    eax,edx
   612de:	0f bf 15 de 0f 03 00 	movsx  edx,WORD PTR ds:0x30fde
   612e5:	03 c2                	add    eax,edx
   612e7:	c1 e0 06             	shl    eax,0x6
   612ea:	99                   	cdq
   612eb:	f7 f9                	idiv   ecx
   612ed:	0f b7 57 fe          	movzx  edx,WORD PTR [edi-0x2]
   612f1:	d1 ea                	shr    edx,1
   612f3:	2b ea                	sub    ebp,edx
   612f5:	66 03 c5             	add    ax,bp
   612f8:	66 01 07             	add    WORD PTR [edi],ax
   612fb:	47                   	inc    edi
   612fc:	47                   	inc    edi
   612fd:	47                   	inc    edi
   612fe:	47                   	inc    edi
   612ff:	5d                   	pop    ebp
   61300:	5a                   	pop    edx
   61301:	58                   	pop    eax
   61302:	59                   	pop    ecx
   61303:	2b d8                	sub    ebx,eax
   61305:	2b ea                	sub    ebp,edx
   61307:	83 ef 0e             	sub    edi,0xe
   6130a:	81 ff 46 4f 05 00    	cmp    edi,0x54f46
   61310:	7f 06                	jg     0x61318
   61312:	66 c7 47 f4 ff ff    	mov    WORD PTR [edi-0xc],0xffff
   61318:	81 ff 1a 5a 05 00    	cmp    edi,0x55a1a
   6131e:	7e 06                	jle    0x61326
   61320:	66 c7 47 f4 ff ff    	mov    WORD PTR [edi-0xc],0xffff
   61326:	83 ef 0e             	sub    edi,0xe
   61329:	e2 02                	loop   0x6132d
   6132b:	eb 05                	jmp    0x61332
   6132d:	e9 0e ff ff ff       	jmp    0x61240
   61332:	5d                   	pop    ebp
   61333:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00061344 <.data+0x61344>:
   61344:	bb 38 4f 05 00       	mov    ebx,0x54f38
   61349:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   6134f:	b9 c7 00 00 00       	mov    ecx,0xc7
   61354:	51                   	push   ecx
   61355:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
   61359:	0f 84 22 01 00 00    	je     0x61481
   6135f:	0f b7 6b 08          	movzx  ebp,WORD PTR [ebx+0x8]
   61363:	b8 00 00 80 02       	mov    eax,0x2800000
   61368:	99                   	cdq
   61369:	f7 fd                	idiv   ebp
   6136b:	a3 0c 43 05 00       	mov    ds:0x5430c,eax
   61370:	c1 e0 10             	shl    eax,0x10
   61373:	66 8b 43 0c          	mov    ax,WORD PTR [ebx+0xc]
   61377:	a3 10 43 05 00       	mov    ds:0x54310,eax
   6137c:	0f bf 6b 0a          	movsx  ebp,WORD PTR [ebx+0xa]
   61380:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   61384:	83 fd 00             	cmp    ebp,0x0
   61387:	7e 04                	jle    0x6138d
   61389:	2b e8                	sub    ebp,eax
   6138b:	eb f7                	jmp    0x61384
   6138d:	66 3b 6b 0a          	cmp    bp,WORD PTR [ebx+0xa]
   61391:	74 5a                	je     0x613ed
   61393:	0f b7 33             	movzx  esi,WORD PTR [ebx]
   61396:	69 f6 00 50 00 00    	imul   esi,esi,0x5000
   6139c:	03 35 46 45 06 00    	add    esi,DWORD PTR ds:0x64546
   613a2:	8a 0e                	mov    cl,BYTE PTR [esi]
   613a4:	8a e9                	mov    ch,cl
   613a6:	c1 c1 08             	rol    ecx,0x8
   613a9:	8a cd                	mov    cl,ch
   613ab:	c1 c1 08             	rol    ecx,0x8
   613ae:	8a cd                	mov    cl,ch
   613b0:	89 0d 14 43 05 00    	mov    DWORD PTR ds:0x54314,ecx
   613b6:	0f b7 4b 06          	movzx  ecx,WORD PTR [ebx+0x6]
   613ba:	69 c9 80 02 00 00    	imul   ecx,ecx,0x280
   613c0:	03 f1                	add    esi,ecx
   613c2:	66 83 3b 17          	cmp    WORD PTR [ebx],0x17
   613c6:	7e 0e                	jle    0x613d6
   613c8:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   613cc:	03 e8                	add    ebp,eax
   613ce:	66 3b 6b 0a          	cmp    bp,WORD PTR [ebx+0xa]
   613d2:	7c f8                	jl     0x613cc
   613d4:	eb 17                	jmp    0x613ed
   613d6:	51                   	push   ecx
   613d7:	56                   	push   esi
   613d8:	55                   	push   ebp
   613d9:	e8 ba 00 00 00       	call   0x61498
   613de:	5d                   	pop    ebp
   613df:	5e                   	pop    esi
   613e0:	59                   	pop    ecx
   613e1:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   613e5:	03 e8                	add    ebp,eax
   613e7:	66 3b 6b 0a          	cmp    bp,WORD PTR [ebx+0xa]
   613eb:	7c e9                	jl     0x613d6
   613ed:	0f b7 73 02          	movzx  esi,WORD PTR [ebx+0x2]
   613f1:	69 f6 00 50 00 00    	imul   esi,esi,0x5000
   613f7:	03 35 46 45 06 00    	add    esi,DWORD PTR ds:0x64546
   613fd:	8a 0e                	mov    cl,BYTE PTR [esi]
   613ff:	8a e9                	mov    ch,cl
   61401:	c1 c1 08             	rol    ecx,0x8
   61404:	8a cd                	mov    cl,ch
   61406:	c1 c1 08             	rol    ecx,0x8
   61409:	8a cd                	mov    cl,ch
   6140b:	89 0d 14 43 05 00    	mov    DWORD PTR ds:0x54314,ecx
   61411:	0f b7 4b 06          	movzx  ecx,WORD PTR [ebx+0x6]
   61415:	69 c9 80 02 00 00    	imul   ecx,ecx,0x280
   6141b:	03 f1                	add    esi,ecx
   6141d:	66 83 7b 02 17       	cmp    WORD PTR [ebx+0x2],0x17
   61422:	7e 02                	jle    0x61426
   61424:	eb 07                	jmp    0x6142d
   61426:	55                   	push   ebp
   61427:	e8 6c 00 00 00       	call   0x61498
   6142c:	5d                   	pop    ebp
   6142d:	0f b7 73 04          	movzx  esi,WORD PTR [ebx+0x4]
   61431:	69 f6 00 50 00 00    	imul   esi,esi,0x5000
   61437:	03 35 46 45 06 00    	add    esi,DWORD PTR ds:0x64546
   6143d:	8a 0e                	mov    cl,BYTE PTR [esi]
   6143f:	8a e9                	mov    ch,cl
   61441:	c1 c1 08             	rol    ecx,0x8
   61444:	8a cd                	mov    cl,ch
   61446:	c1 c1 08             	rol    ecx,0x8
   61449:	8a cd                	mov    cl,ch
   6144b:	89 0d 14 43 05 00    	mov    DWORD PTR ds:0x54314,ecx
   61451:	0f b7 4b 06          	movzx  ecx,WORD PTR [ebx+0x6]
   61455:	69 c9 80 02 00 00    	imul   ecx,ecx,0x280
   6145b:	03 f1                	add    esi,ecx
   6145d:	66 83 7b 04 17       	cmp    WORD PTR [ebx+0x4],0x17
   61462:	7e 02                	jle    0x61466
   61464:	eb 1b                	jmp    0x61481
   61466:	0f bf 43 08          	movsx  eax,WORD PTR [ebx+0x8]
   6146a:	03 e8                	add    ebp,eax
   6146c:	81 fd 40 01 00 00    	cmp    ebp,0x140
   61472:	7d 0d                	jge    0x61481
   61474:	51                   	push   ecx
   61475:	56                   	push   esi
   61476:	55                   	push   ebp
   61477:	e8 1c 00 00 00       	call   0x61498
   6147c:	5d                   	pop    ebp
   6147d:	5e                   	pop    esi
   6147e:	59                   	pop    ecx
   6147f:	eb e5                	jmp    0x61466
   61481:	83 c3 0e             	add    ebx,0xe
   61484:	81 c7 40 01 00 00    	add    edi,0x140
   6148a:	59                   	pop    ecx
   6148b:	e2 02                	loop   0x6148f
   6148d:	eb 05                	jmp    0x61494
   6148f:	e9 c0 fe ff ff       	jmp    0x61354
   61494:	c3                   	ret
   61495:	87 db                	xchg   ebx,ebx
   61497:	90                   	nop
   61498:	53                   	push   ebx
   61499:	57                   	push   edi
   6149a:	8b c5                	mov    eax,ebp
   6149c:	3d 40 01 00 00       	cmp    eax,0x140
   614a1:	0f 8d 5f 0c 00 00    	jge    0x62106
   614a7:	0f b7 53 08          	movzx  edx,WORD PTR [ebx+0x8]
   614ab:	03 c2                	add    eax,edx
   614ad:	83 f8 00             	cmp    eax,0x0
   614b0:	0f 8e 50 0c 00 00    	jle    0x62106
   614b6:	2b d2                	sub    edx,edx
   614b8:	2b c9                	sub    ecx,ecx
   614ba:	3d 40 01 00 00       	cmp    eax,0x140
   614bf:	7c 0a                	jl     0x614cb
   614c1:	66 ba 40 01          	mov    dx,0x140
   614c5:	66 2b d5             	sub    dx,bp
   614c8:	83 c1 02             	add    ecx,0x2
   614cb:	c1 ca 10             	ror    edx,0x10
   614ce:	8b c5                	mov    eax,ebp
   614d0:	83 f8 00             	cmp    eax,0x0
   614d3:	7d 08                	jge    0x614dd
   614d5:	f7 d8                	neg    eax
   614d7:	66 8b d0             	mov    dx,ax
   614da:	f7 d8                	neg    eax
   614dc:	41                   	inc    ecx
   614dd:	8b 0c 8d e6 36 05 00 	mov    ecx,DWORD PTR [ecx*4+0x536e6]
   614e4:	ff e1                	jmp    ecx
   614e6:	70 37                	jo     0x6151f
   614e8:	05 00 40 37 05       	add    eax,0x5374000
   614ed:	00 20                	add    BYTE PTR [eax],ah
   614ef:	37                   	aaa
   614f0:	05 00 f6 36 05       	add    eax,0x536f600
   614f5:	00 c1                	add    cl,al
   614f7:	c2 10 0f             	ret    0xf10
   614fa:	b7 ea                	mov    bh,0xea
   614fc:	a1 0c 43 05 00       	mov    eax,ds:0x5430c
   61501:	c1 ea 10             	shr    edx,0x10
   61504:	2b ea                	sub    ebp,edx
   61506:	f7 ea                	imul   edx
   61508:	c1 e8 10             	shr    eax,0x10
   6150b:	03 f0                	add    esi,eax
   6150d:	0f b7 1d 0e 43 05 00 	movzx  ebx,WORD PTR ds:0x5430e
   61514:	e9 92 00 00 00       	jmp    0x615ab
   61519:	00 00                	add    BYTE PTR [eax],al
   6151b:	00 00                	add    BYTE PTR [eax],al
   6151d:	00 00                	add    BYTE PTR [eax],al
   6151f:	90                   	nop
   61520:	03 f8                	add    edi,eax
   61522:	c1 c2 10             	rol    edx,0x10
   61525:	0f b7 ea             	movzx  ebp,dx
   61528:	0f b7 1d 0e 43 05 00 	movzx  ebx,WORD PTR ds:0x5430e
   6152f:	eb 7a                	jmp    0x615ab
   61531:	00 00                	add    BYTE PTR [eax],al
   61533:	00 00                	add    BYTE PTR [eax],al
   61535:	00 00                	add    BYTE PTR [eax],al
   61537:	87 db                	xchg   ebx,ebx
   61539:	87 db                	xchg   ebx,ebx
   6153b:	87 db                	xchg   ebx,ebx
   6153d:	87 db                	xchg   ebx,ebx
   6153f:	90                   	nop
   61540:	8b ca                	mov    ecx,edx
   61542:	a1 0c 43 05 00       	mov    eax,ds:0x5430c
   61547:	0f b7 6b 08          	movzx  ebp,WORD PTR [ebx+0x8]
   6154b:	f7 e9                	imul   ecx
   6154d:	c1 e8 10             	shr    eax,0x10
   61550:	03 f0                	add    esi,eax
   61552:	2b e9                	sub    ebp,ecx
   61554:	0f b7 1d 0e 43 05 00 	movzx  ebx,WORD PTR ds:0x5430e
   6155b:	eb 4e                	jmp    0x615ab
   6155d:	00 00                	add    BYTE PTR [eax],al
   6155f:	00 00                	add    BYTE PTR [eax],al
   61561:	00 00                	add    BYTE PTR [eax],al
   61563:	87 db                	xchg   ebx,ebx
   61565:	87 db                	xchg   ebx,ebx
   61567:	87 db                	xchg   ebx,ebx
   61569:	87 db                	xchg   ebx,ebx
   6156b:	87 db                	xchg   ebx,ebx
   6156d:	87 db                	xchg   ebx,ebx
   6156f:	90                   	nop
   61570:	03 f8                	add    edi,eax
   61572:	0f b7 6b 08          	movzx  ebp,WORD PTR [ebx+0x8]
   61576:	0f b7 1d 0e 43 05 00 	movzx  ebx,WORD PTR ds:0x5430e
   6157d:	eb 2c                	jmp    0x615ab
   6157f:	00 00                	add    BYTE PTR [eax],al
   61581:	00 00                	add    BYTE PTR [eax],al
   61583:	00 00                	add    BYTE PTR [eax],al
   61585:	a1 10 43 05 00       	mov    eax,ds:0x54310
   6158a:	8a e0                	mov    ah,al
   6158c:	8b c8                	mov    ecx,eax
   6158e:	c1 e0 10             	shl    eax,0x10
   61591:	66 8b c1             	mov    ax,cx
   61594:	03 05 14 43 05 00    	add    eax,DWORD PTR ds:0x54314
   6159a:	8b cd                	mov    ecx,ebp
   6159c:	c1 e9 02             	shr    ecx,0x2
   6159f:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   615a1:	8b cd                	mov    ecx,ebp
   615a3:	83 e1 03             	and    ecx,0x3
   615a6:	f3 aa                	rep stos BYTE PTR es:[edi],al
   615a8:	5f                   	pop    edi
   615a9:	5b                   	pop    ebx
   615aa:	c3                   	ret
   615ab:	8b 0d 10 43 05 00    	mov    ecx,DWORD PTR ds:0x54310
   615b1:	b8 40 01 00 00       	mov    eax,0x140
   615b6:	2b c5                	sub    eax,ebp
   615b8:	8b e8                	mov    ebp,eax
   615ba:	c1 e0 03             	shl    eax,0x3
   615bd:	03 c5                	add    eax,ebp
   615bf:	05 c6 37 05 00       	add    eax,0x537c6
   615c4:	ff e0                	jmp    eax
   615c6:	8a 06                	mov    al,BYTE PTR [esi]
   615c8:	03 c1                	add    eax,ecx
   615ca:	13 f3                	adc    esi,ebx
   615cc:	88 07                	mov    BYTE PTR [edi],al
   615ce:	47                   	inc    edi

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000620fd <.data+0x620fd>:
   620fd:	8a 06                	mov    al,BYTE PTR [esi]
   620ff:	03 c1                	add    eax,ecx
   62101:	13 f3                	adc    esi,ebx
   62103:	88 07                	mov    BYTE PTR [edi],al
   62105:	47                   	inc    edi
   62106:	5f                   	pop    edi
   62107:	5b                   	pop    ebx
   62108:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000724be <.data+0x724be>:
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
