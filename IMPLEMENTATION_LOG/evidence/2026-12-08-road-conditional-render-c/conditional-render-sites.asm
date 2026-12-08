# GNU objdump on the WAV ROAD.EXE. Displayed addresses are file offsets.
# Subtract 0xde00 to get the original LE object 1 coordinate.

# Scene CALL sites LE 0x646f5 to 0x6472f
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

# Shadow LE 0x45a90 to 0x45bb2
   53890:	66 83 3d bd 5b 04 00 	cmp    WORD PTR ds:0x45bbd,0xffff
   53897:	ff
   53898:	0f 84 0b 01 00 00    	je     0x539a9
   5389e:	66 ff 05 bf 5b 04 00 	inc    WORD PTR ds:0x45bbf
   538a5:	66 a1 bd 5b 04 00    	mov    ax,ds:0x45bbd
   538ab:	66 39 05 bf 5b 04 00 	cmp    WORD PTR ds:0x45bbf,ax
   538b2:	7e 09                	jle    0x538bd
   538b4:	66 c7 05 bf 5b 04 00 	mov    WORD PTR ds:0x45bbf,0x0
   538bb:	00 00
   538bd:	66 83 3d bf 5b 04 00 	cmp    WORD PTR ds:0x45bbf,0x0
   538c4:	00
   538c5:	74 01                	je     0x538c8
   538c7:	c3                   	ret
   538c8:	66 f7 1d b3 5b 04 00 	neg    WORD PTR ds:0x45bb3
   538cf:	0f b7 15 b5 5b 04 00 	movzx  edx,WORD PTR ds:0x45bb5
   538d6:	03 d2                	add    edx,edx
   538d8:	81 c2 c5 5b 04 00    	add    edx,0x45bc5
   538de:	0f be 42 01          	movsx  eax,BYTE PTR [edx+0x1]
   538e2:	0f b7 2d c3 5b 04 00 	movzx  ebp,WORD PTR ds:0x45bc3
   538e9:	8b 3d f8 0f 03 00    	mov    edi,DWORD PTR ds:0x30ff8
   538ef:	83 c7 6c             	add    edi,0x6c
   538f2:	2b fd                	sub    edi,ebp
   538f4:	0f bf 1d b9 5b 04 00 	movsx  ebx,WORD PTR ds:0x45bb9
   538fb:	2b fb                	sub    edi,ebx
   538fd:	03 f8                	add    edi,eax
   538ff:	83 ff 00             	cmp    edi,0x0
   53902:	0f 8c a1 00 00 00    	jl     0x539a9
   53908:	81 ff c6 00 00 00    	cmp    edi,0xc6
   5390e:	0f 8f 95 00 00 00    	jg     0x539a9
   53914:	57                   	push   edi
   53915:	03 fd                	add    edi,ebp
   53917:	81 ff c6 00 00 00    	cmp    edi,0xc6
   5391d:	7e 08                	jle    0x53927
   5391f:	81 ef c7 00 00 00    	sub    edi,0xc7
   53925:	2b ef                	sub    ebp,edi
   53927:	5f                   	pop    edi
   53928:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5392e:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   53934:	0f be 02             	movsx  eax,BYTE PTR [edx]
   53937:	03 f8                	add    edi,eax
   53939:	0f bf 05 b3 5b 04 00 	movsx  eax,WORD PTR ds:0x45bb3
   53940:	03 f8                	add    edi,eax
   53942:	0f bf 05 b7 5b 04 00 	movsx  eax,WORD PTR ds:0x45bb7
   53949:	05 a0 00 00 00       	add    eax,0xa0
   5394e:	03 f8                	add    edi,eax
   53950:	0f b7 05 c1 5b 04 00 	movzx  eax,WORD PTR ds:0x45bc1
   53957:	d1 e8                	shr    eax,1
   53959:	2b f8                	sub    edi,eax
   5395b:	0f b7 35 b5 5b 04 00 	movzx  esi,WORD PTR ds:0x45bb5
   53962:	c1 e6 02             	shl    esi,0x2
   53965:	0f b7 05 c3 5b 04 00 	movzx  eax,WORD PTR ds:0x45bc3
   5396c:	0f af f0             	imul   esi,eax
   5396f:	03 35 52 45 06 00    	add    esi,DWORD PTR ds:0x64552
   53975:	b8 3f 3f 3f 3f       	mov    eax,0x3f3f3f3f
   5397a:	33 c9                	xor    ecx,ecx
   5397c:	33 d2                	xor    edx,edx
   5397e:	83 c7 04             	add    edi,0x4
   53981:	8b df                	mov    ebx,edi
   53983:	66 8b 16             	mov    dx,WORD PTR [esi]
   53986:	03 fa                	add    edi,edx
   53988:	66 8b 56 02          	mov    dx,WORD PTR [esi+0x2]
   5398c:	8b ca                	mov    ecx,edx
   5398e:	c1 e9 02             	shr    ecx,0x2
   53991:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   53993:	66 8b ca             	mov    cx,dx
   53996:	83 e1 03             	and    ecx,0x3
   53999:	f3 aa                	rep stos BYTE PTR es:[edi],al
   5399b:	8b fb                	mov    edi,ebx
   5399d:	81 c7 40 01 00 00    	add    edi,0x140
   539a3:	83 c6 04             	add    esi,0x4
   539a6:	4d                   	dec    ebp
   539a7:	75 d8                	jne    0x53981
   539a9:	66 c7 05 bd 5b 04 00 	mov    WORD PTR ds:0x45bbd,0xffff
   539b0:	ff ff
   539b2:	c3                   	ret

# Impact LE 0x64748 to 0x6480d
   72548:	83 3d 14 48 06 00 ff 	cmp    DWORD PTR ds:0x64814,0xffffffff
   7254f:	0f 84 b8 00 00 00    	je     0x7260d
   72555:	81 3d 18 48 06 00 60 	cmp    DWORD PTR ds:0x64818,0xffffff60
   7255c:	ff ff ff
   7255f:	0f 8c a8 00 00 00    	jl     0x7260d
   72565:	81 3d 18 48 06 00 a0 	cmp    DWORD PTR ds:0x64818,0xa0
   7256c:	00 00 00
   7256f:	0f 8f 98 00 00 00    	jg     0x7260d
   72575:	8b 1d 14 48 06 00    	mov    ebx,DWORD PTR ds:0x64814
   7257b:	c1 e3 03             	shl    ebx,0x3
   7257e:	03 1d 72 45 06 00    	add    ebx,DWORD PTR ds:0x64572
   72584:	8b 33                	mov    esi,DWORD PTR [ebx]
   72586:	83 c6 20             	add    esi,0x20
   72589:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   7258c:	83 c3 20             	add    ebx,0x20
   7258f:	03 35 72 45 06 00    	add    esi,DWORD PTR ds:0x64572
   72595:	03 1d 72 45 06 00    	add    ebx,DWORD PTR ds:0x64572
   7259b:	8b 3d 1c 48 06 00    	mov    edi,DWORD PTR ds:0x6481c
   725a1:	83 c7 63             	add    edi,0x63
   725a4:	83 ef 0c             	sub    edi,0xc
   725a7:	83 ff 02             	cmp    edi,0x2
   725aa:	7c 61                	jl     0x7260d
   725ac:	81 ff c7 00 00 00    	cmp    edi,0xc7
   725b2:	7f 59                	jg     0x7260d
   725b4:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   725ba:	03 3d 18 48 06 00    	add    edi,DWORD PTR ds:0x64818
   725c0:	83 ef 0c             	sub    edi,0xc
   725c3:	81 c7 a0 00 00 00    	add    edi,0xa0
   725c9:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   725cf:	ba 28 01 00 00       	mov    edx,0x128
   725d4:	ff d3                	call   ebx
   725d6:	a1 00 42 01 00       	mov    eax,ds:0x14200
   725db:	01 05 10 48 06 00    	add    DWORD PTR ds:0x64810,eax
   725e1:	83 3d 10 48 06 00 04 	cmp    DWORD PTR ds:0x64810,0x4
   725e8:	7c 23                	jl     0x7260d
   725ea:	c7 05 10 48 06 00 00 	mov    DWORD PTR ds:0x64810,0x0
   725f1:	00 00 00
   725f4:	ff 05 14 48 06 00    	inc    DWORD PTR ds:0x64814
   725fa:	83 3d 14 48 06 00 04 	cmp    DWORD PTR ds:0x64814,0x4
   72601:	7c 0a                	jl     0x7260d
   72603:	c7 05 14 48 06 00 ff 	mov    DWORD PTR ds:0x64814,0xffffffff
   7260a:	ff ff ff
   7260d:	c3                   	ret

# Driver LE 0x24207 to 0x2430d
   32007:	81 3d fd 41 02 00 60 	cmp    DWORD PTR ds:0x241fd,0xffffff60
   3200e:	ff ff ff
   32011:	0f 8c f6 00 00 00    	jl     0x3210d
   32017:	81 3d fd 41 02 00 a0 	cmp    DWORD PTR ds:0x241fd,0xa0
   3201e:	00 00 00
   32021:	0f 8f e6 00 00 00    	jg     0x3210d
   32027:	83 3d 34 43 02 00 ff 	cmp    DWORD PTR ds:0x24334,0xffffffff
   3202e:	0f 84 d9 00 00 00    	je     0x3210d
   32034:	66 83 3d 3e 43 02 00 	cmp    WORD PTR ds:0x2433e,0xffff
   3203b:	ff
   3203c:	0f 84 cb 00 00 00    	je     0x3210d
   32042:	0f b7 05 3e 43 02 00 	movzx  eax,WORD PTR ds:0x2433e
   32049:	83 f8 09             	cmp    eax,0x9
   3204c:	7c 05                	jl     0x32053
   3204e:	83 e8 09             	sub    eax,0x9
   32051:	eb f6                	jmp    0x32049
   32053:	6b c0 10             	imul   eax,eax,0x10
   32056:	66 83 3d 40 43 02 00 	cmp    WORD PTR ds:0x24340,0x0
   3205d:	00
   3205e:	74 03                	je     0x32063
   32060:	83 c0 08             	add    eax,0x8
   32063:	8b 15 34 43 02 00    	mov    edx,DWORD PTR ds:0x24334
   32069:	c1 e2 02             	shl    edx,0x2
   3206c:	81 c2 56 45 06 00    	add    edx,0x64556
   32072:	8b 12                	mov    edx,DWORD PTR [edx]
   32074:	8b 34 02             	mov    esi,DWORD PTR [edx+eax*1]
   32077:	81 c6 90 00 00 00    	add    esi,0x90
   3207d:	03 f2                	add    esi,edx
   3207f:	8b 5c 02 04          	mov    ebx,DWORD PTR [edx+eax*1+0x4]
   32083:	81 c3 90 00 00 00    	add    ebx,0x90
   32089:	03 da                	add    ebx,edx
   3208b:	0f b7 05 3e 43 02 00 	movzx  eax,WORD PTR ds:0x2433e
   32092:	c1 e0 03             	shl    eax,0x3
   32095:	05 42 43 02 00       	add    eax,0x24342
   3209a:	8b 15 34 43 02 00    	mov    edx,DWORD PTR ds:0x24334
   320a0:	69 d2 d8 00 00 00    	imul   edx,edx,0xd8
   320a6:	03 c2                	add    eax,edx
   320a8:	0f b7 15 40 43 02 00 	movzx  edx,WORD PTR ds:0x24340
   320af:	c1 e2 02             	shl    edx,0x2
   320b2:	03 c2                	add    eax,edx
   320b4:	0f bf 38             	movsx  edi,WORD PTR [eax]
   320b7:	0f bf 50 02          	movsx  edx,WORD PTR [eax+0x2]
   320bb:	03 3d fd 41 02 00    	add    edi,DWORD PTR ds:0x241fd
   320c1:	03 15 01 42 02 00    	add    edx,DWORD PTR ds:0x24201
   320c7:	69 d2 40 01 00 00    	imul   edx,edx,0x140
   320cd:	03 fa                	add    edi,edx
   320cf:	0f bf 05 3c 43 02 00 	movsx  eax,WORD PTR ds:0x2433c
   320d6:	83 c0 5d             	add    eax,0x5d
   320d9:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   320df:	83 c0 48             	add    eax,0x48
   320e2:	03 f8                	add    edi,eax
   320e4:	81 ff 40 e7 00 00    	cmp    edi,0xe740
   320ea:	7d 21                	jge    0x3210d
   320ec:	03 3d 65 06 00 00    	add    edi,DWORD PTR ds:0x665
   320f2:	8b 15 34 43 02 00    	mov    edx,DWORD PTR ds:0x24334
   320f8:	c1 e2 02             	shl    edx,0x2
   320fb:	81 c2 10 43 02 00    	add    edx,0x24310
   32101:	8b 12                	mov    edx,DWORD PTR [edx]
   32103:	f7 da                	neg    edx
   32105:	81 c2 40 01 00 00    	add    edx,0x140
   3210b:	ff d3                	call   ebx
   3210d:	c3                   	ret

# Loaded asset reads at LE 0x680cb through 0x6819d
   75ecb:	ba 15 84 06 00       	mov    edx,0x68415
   75ed0:	e8 e5 80 f9 ff       	call   0xdfba
   75ed5:	0f 82 c3 00 00 00    	jb     0x75f9e
   75edb:	8b 15 56 45 06 00    	mov    edx,DWORD PTR ds:0x64556
   75ee1:	8b 0d 1e 45 06 00    	mov    ecx,DWORD PTR ds:0x6451e
   75ee7:	e8 a9 81 f9 ff       	call   0xe095
   75eec:	0f 82 ac 00 00 00    	jb     0x75f9e
   75ef2:	e8 4b 81 f9 ff       	call   0xe042
   75ef7:	ba 23 84 06 00       	mov    edx,0x68423
   75efc:	e8 b9 80 f9 ff       	call   0xdfba
   75f01:	0f 82 97 00 00 00    	jb     0x75f9e
   75f07:	8b 15 5a 45 06 00    	mov    edx,DWORD PTR ds:0x6455a
   75f0d:	8b 0d 22 45 06 00    	mov    ecx,DWORD PTR ds:0x64522
   75f13:	e8 7d 81 f9 ff       	call   0xe095
   75f18:	0f 82 80 00 00 00    	jb     0x75f9e
   75f1e:	e8 1f 81 f9 ff       	call   0xe042
   75f23:	ba 32 84 06 00       	mov    edx,0x68432
   75f28:	e8 8d 80 f9 ff       	call   0xdfba
   75f2d:	72 6f                	jb     0x75f9e
   75f2f:	90                   	nop
   75f30:	90                   	nop
   75f31:	90                   	nop
   75f32:	90                   	nop
   75f33:	8b 15 5e 45 06 00    	mov    edx,DWORD PTR ds:0x6455e
   75f39:	8b 0d 26 45 06 00    	mov    ecx,DWORD PTR ds:0x64526
   75f3f:	e8 51 81 f9 ff       	call   0xe095
   75f44:	72 58                	jb     0x75f9e
   75f46:	e8 f7 80 f9 ff       	call   0xe042
   75f4b:	ba 41 84 06 00       	mov    edx,0x68441
   75f50:	e8 65 80 f9 ff       	call   0xdfba
   75f55:	72 47                	jb     0x75f9e
   75f57:	8b 15 72 45 06 00    	mov    edx,DWORD PTR ds:0x64572
   75f5d:	8b 0d 3a 45 06 00    	mov    ecx,DWORD PTR ds:0x6453a
   75f63:	e8 2d 81 f9 ff       	call   0xe095
   75f68:	72 34                	jb     0x75f9e
   75f6a:	e8 d3 80 f9 ff       	call   0xe042
   75f6f:	c7 05 14 48 06 00 ff 	mov    DWORD PTR ds:0x64814,0xffffffff
   75f76:	ff ff ff
   75f79:	ba 04 84 06 00       	mov    edx,0x68404
   75f7e:	e8 37 80 f9 ff       	call   0xdfba
   75f83:	72 20                	jb     0x75fa5
   75f85:	8b 15 52 45 06 00    	mov    edx,DWORD PTR ds:0x64552
   75f8b:	8b 0d 1a 45 06 00    	mov    ecx,DWORD PTR ds:0x6451a
   75f91:	e8 ff 80 f9 ff       	call   0xe095
   75f96:	72 0d                	jb     0x75fa5
   75f98:	e8 a5 80 f9 ff       	call   0xe042
   75f9d:	c3                   	ret

# Asset filenames at LE 0x68404 through 0x68452
# 00076204: 64 61 74 61 5c 73 68 61 64 6f 77 73 2e 64 61 74  data\shadows.dat
# 00076214: 00 64 61 74 61 5c 64 75 73 74 2e 63 6f 64 00 64  .data\dust.cod.d
# 00076224: 61 74 61 5c 64 75 73 74 32 2e 63 6f 64 00 64 61  ata\dust2.cod.da
# 00076234: 74 61 5c 64 75 73 74 33 2e 63 6f 64 00 64 61 74  ta\dust3.cod.dat
# 00076244: 61 5c 69 6d 70 61 63 74 31 2e 63 6f 64 00        a\impact1.cod.
