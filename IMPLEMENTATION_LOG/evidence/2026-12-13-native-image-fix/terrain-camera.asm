
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0003e7b0 <.data+0x3e7b0>:
   3e7b0:	a1 ce 0f 03 00       	mov    eax,ds:0x30fce
   3e7b5:	50                   	push   eax
   3e7b6:	a1 f2 84 06 00       	mov    eax,ds:0x684f2
   3e7bb:	50                   	push   eax
   3e7bc:	83 3d ce 0f 03 00 00 	cmp    DWORD PTR ds:0x30fce,0x0
   3e7c3:	7d 2a                	jge    0x3e7ef
   3e7c5:	83 05 ce 0f 03 00 40 	add    DWORD PTR ds:0x30fce,0x40
   3e7cc:	83 2d f2 84 06 00 0e 	sub    DWORD PTR ds:0x684f2,0xe
   3e7d3:	81 3d f2 84 06 00 fe 	cmp    DWORD PTR ds:0x684f2,0x684fe
   3e7da:	84 06 00
   3e7dd:	7d 10                	jge    0x3e7ef
   3e7df:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   3e7e4:	2d fe 84 06 00       	sub    eax,0x684fe
   3e7e9:	01 05 f2 84 06 00    	add    DWORD PTR ds:0x684f2,eax
   3e7ef:	8b 35 f2 84 06 00    	mov    esi,DWORD PTR ds:0x684f2
   3e7f5:	83 c6 0e             	add    esi,0xe
   3e7f8:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   3e7fe:	7c 0c                	jl     0x3e80c
   3e800:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   3e805:	2d fe 84 06 00       	sub    eax,0x684fe
   3e80a:	2b f0                	sub    esi,eax
   3e80c:	bf 28 29 03 00       	mov    edi,0x32928
   3e811:	2b 3d ce 0f 03 00    	sub    edi,DWORD PTR ds:0x30fce
   3e817:	2b 3d ce 0f 03 00    	sub    edi,DWORD PTR ds:0x30fce
   3e81d:	8b 35 f2 84 06 00    	mov    esi,DWORD PTR ds:0x684f2
   3e823:	b9 2a 00 00 00       	mov    ecx,0x2a
   3e828:	51                   	push   ecx
   3e829:	0f bf 5e 02          	movsx  ebx,WORD PTR [esi+0x2]
   3e82d:	c1 e3 10             	shl    ebx,0x10
   3e830:	f7 db                	neg    ebx
   3e832:	83 c6 0e             	add    esi,0xe
   3e835:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   3e83b:	7c 05                	jl     0x3e842
   3e83d:	be fe 84 06 00       	mov    esi,0x684fe
   3e842:	0f bf 46 02          	movsx  eax,WORD PTR [esi+0x2]
   3e846:	c1 e0 10             	shl    eax,0x10
   3e849:	f7 d8                	neg    eax
   3e84b:	2b c3                	sub    eax,ebx
   3e84d:	c1 f8 06             	sar    eax,0x6
   3e850:	93                   	xchg   ebx,eax
   3e851:	b9 40 00 00 00       	mov    ecx,0x40
   3e856:	c1 c8 10             	ror    eax,0x10
   3e859:	66 ab                	stos   WORD PTR es:[edi],ax
   3e85b:	c1 c0 10             	rol    eax,0x10
   3e85e:	03 c3                	add    eax,ebx
   3e860:	49                   	dec    ecx
   3e861:	75 f3                	jne    0x3e856
   3e863:	59                   	pop    ecx
   3e864:	e2 c2                	loop   0x3e828
   3e866:	8b 35 f2 84 06 00    	mov    esi,DWORD PTR ds:0x684f2
   3e86c:	0f bf 5e 0a          	movsx  ebx,WORD PTR [esi+0xa]
   3e870:	c1 fb 03             	sar    ebx,0x3
   3e873:	83 c6 0e             	add    esi,0xe
   3e876:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   3e87c:	7c 05                	jl     0x3e883
   3e87e:	be fe 84 06 00       	mov    esi,0x684fe
   3e883:	0f bf 46 0a          	movsx  eax,WORD PTR [esi+0xa]
   3e887:	c1 f8 03             	sar    eax,0x3
   3e88a:	f7 d8                	neg    eax
   3e88c:	f7 db                	neg    ebx
   3e88e:	8b c8                	mov    ecx,eax
   3e890:	2b cb                	sub    ecx,ebx
   3e892:	81 f9 d0 02 00 00    	cmp    ecx,0x2d0
   3e898:	7c 05                	jl     0x3e89f
   3e89a:	2d a0 05 00 00       	sub    eax,0x5a0
   3e89f:	81 f9 30 fd ff ff    	cmp    ecx,0xfffffd30
   3e8a5:	7f 05                	jg     0x3e8ac
   3e8a7:	05 a0 05 00 00       	add    eax,0x5a0
   3e8ac:	c1 e0 10             	shl    eax,0x10
   3e8af:	c1 e3 10             	shl    ebx,0x10
   3e8b2:	2b c3                	sub    eax,ebx
   3e8b4:	f7 2d ce 0f 03 00    	imul   DWORD PTR ds:0x30fce
   3e8ba:	0f ac d0 06          	shrd   eax,edx,0x6
   3e8be:	03 c3                	add    eax,ebx
   3e8c0:	a3 ec 0f 03 00       	mov    ds:0x30fec,eax
   3e8c5:	8b 0d f0 0f 03 00    	mov    ecx,DWORD PTR ds:0x30ff0
   3e8cb:	2b c8                	sub    ecx,eax
   3e8cd:	c1 f9 10             	sar    ecx,0x10
   3e8d0:	a1 f0 0f 03 00       	mov    eax,ds:0x30ff0
   3e8d5:	81 f9 d0 02 00 00    	cmp    ecx,0x2d0
   3e8db:	7c 05                	jl     0x3e8e2
   3e8dd:	2d 00 00 a0 05       	sub    eax,0x5a00000
   3e8e2:	81 f9 30 fd ff ff    	cmp    ecx,0xfffffd30
   3e8e8:	7f 05                	jg     0x3e8ef
   3e8ea:	05 00 00 a0 05       	add    eax,0x5a00000
   3e8ef:	99                   	cdq
   3e8f0:	bb 40 00 00 00       	mov    ebx,0x40
   3e8f5:	f7 fb                	idiv   ebx
   3e8f7:	a3 0c 0c 03 00       	mov    ds:0x30c0c,eax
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
   3e985:	51                   	push   ecx
   3e986:	3b 35 f6 84 06 00    	cmp    esi,DWORD PTR ds:0x684f6
   3e98c:	7c 0c                	jl     0x3e99a
   3e98e:	2b 35 f6 84 06 00    	sub    esi,DWORD PTR ds:0x684f6
   3e994:	81 c6 fe 84 06 00    	add    esi,0x684fe
   3e99a:	0f bf 46 0a          	movsx  eax,WORD PTR [esi+0xa]
   3e99e:	c1 f8 03             	sar    eax,0x3
   3e9a1:	f7 d8                	neg    eax
   3e9a3:	b9 40 00 00 00       	mov    ecx,0x40
   3e9a8:	8b d8                	mov    ebx,eax
   3e9aa:	2b 1d 08 0c 03 00    	sub    ebx,DWORD PTR ds:0x30c08
   3e9b0:	81 fb d0 02 00 00    	cmp    ebx,0x2d0
   3e9b6:	7c 05                	jl     0x3e9bd
   3e9b8:	2d a0 05 00 00       	sub    eax,0x5a0
   3e9bd:	81 fb 30 fd ff ff    	cmp    ebx,0xfffffd30
   3e9c3:	7f 05                	jg     0x3e9ca
   3e9c5:	05 a0 05 00 00       	add    eax,0x5a0
   3e9ca:	a3 08 0c 03 00       	mov    ds:0x30c08,eax
   3e9cf:	bb 40 00 00 00       	mov    ebx,0x40
   3e9d4:	c1 e0 10             	shl    eax,0x10
   3e9d7:	99                   	cdq
   3e9d8:	f7 fb                	idiv   ebx
   3e9da:	8b d0                	mov    edx,eax
   3e9dc:	8b c5                	mov    eax,ebp
   3e9de:	2b 15 0c 0c 03 00    	sub    edx,DWORD PTR ds:0x30c0c
   3e9e4:	03 c2                	add    eax,edx
   3e9e6:	c1 c8 10             	ror    eax,0x10
   3e9e9:	66 ab                	stos   WORD PTR es:[edi],ax
   3e9eb:	c1 c0 10             	rol    eax,0x10
   3e9ee:	49                   	dec    ecx
   3e9ef:	75 f3                	jne    0x3e9e4
   3e9f1:	8b e8                	mov    ebp,eax
   3e9f3:	83 c6 0e             	add    esi,0xe
   3e9f6:	59                   	pop    ecx
   3e9f7:	49                   	dec    ecx
   3e9f8:	75 8b                	jne    0x3e985
   3e9fa:	58                   	pop    eax
   3e9fb:	a3 f2 84 06 00       	mov    ds:0x684f2,eax
   3ea00:	58                   	pop    eax
   3ea01:	a3 ce 0f 03 00       	mov    ds:0x30fce,eax
   3ea06:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00036a5a <.data+0x36a5a>:
   36a5a:	66 ad                	lods   ax,WORD PTR ds:[esi]
   36a5c:	98                   	cwde
   36a5d:	0f b7 5e 02          	movzx  ebx,WORD PTR [esi+0x2]
   36a61:	56                   	push   esi
   36a62:	8b f3                	mov    esi,ebx
   36a64:	8b c8                	mov    ecx,eax
   36a66:	8b de                	mov    ebx,esi
   36a68:	66 03 5d 0c          	add    bx,WORD PTR [ebp+0xc]
   36a6c:	66 8b 04 5d a8 11 03 	mov    ax,WORD PTR [ebx*2+0x311a8]
   36a73:	00
   36a74:	66 03 45 08          	add    ax,WORD PTR [ebp+0x8]
   36a78:	98                   	cwde
   36a79:	03 c1                	add    eax,ecx
   36a7b:	c1 e0 06             	shl    eax,0x6
   36a7e:	99                   	cdq
   36a7f:	f7 fb                	idiv   ebx
   36a81:	05 a0 00 00 00       	add    eax,0xa0
   36a86:	66 89 07             	mov    WORD PTR [edi],ax
   36a89:	8b de                	mov    ebx,esi
   36a8b:	66 03 5d 12          	add    bx,WORD PTR [ebp+0x12]
   36a8f:	66 8b 04 5d a8 11 03 	mov    ax,WORD PTR [ebx*2+0x311a8]
   36a96:	00
   36a97:	66 03 45 0e          	add    ax,WORD PTR [ebp+0xe]
   36a9b:	98                   	cwde
   36a9c:	03 c1                	add    eax,ecx
   36a9e:	c1 e0 06             	shl    eax,0x6
   36aa1:	99                   	cdq
   36aa2:	f7 fb                	idiv   ebx
   36aa4:	05 a0 00 00 00       	add    eax,0xa0
   36aa9:	66 89 47 04          	mov    WORD PTR [edi+0x4],ax
   36aad:	8b de                	mov    ebx,esi
   36aaf:	66 03 5d 18          	add    bx,WORD PTR [ebp+0x18]
   36ab3:	66 8b 04 5d a8 11 03 	mov    ax,WORD PTR [ebx*2+0x311a8]
   36aba:	00
   36abb:	66 03 45 14          	add    ax,WORD PTR [ebp+0x14]
   36abf:	98                   	cwde
   36ac0:	03 c1                	add    eax,ecx
   36ac2:	c1 e0 06             	shl    eax,0x6
   36ac5:	99                   	cdq
   36ac6:	f7 fb                	idiv   ebx
   36ac8:	05 a0 00 00 00       	add    eax,0xa0
   36acd:	66 89 47 08          	mov    WORD PTR [edi+0x8],ax
   36ad1:	8b de                	mov    ebx,esi
   36ad3:	66 03 5d 1e          	add    bx,WORD PTR [ebp+0x1e]
   36ad7:	66 8b 04 5d a8 11 03 	mov    ax,WORD PTR [ebx*2+0x311a8]
   36ade:	00
   36adf:	66 03 45 1a          	add    ax,WORD PTR [ebp+0x1a]
   36ae3:	98                   	cwde
   36ae4:	03 c1                	add    eax,ecx
   36ae6:	c1 e0 06             	shl    eax,0x6
   36ae9:	99                   	cdq
   36aea:	f7 fb                	idiv   ebx
   36aec:	05 a0 00 00 00       	add    eax,0xa0
   36af1:	66 89 47 0c          	mov    WORD PTR [edi+0xc],ax
   36af5:	8b de                	mov    ebx,esi
   36af7:	5e                   	pop    esi
   36af8:	66 ad                	lods   ax,WORD PTR ds:[esi]
   36afa:	98                   	cwde
   36afb:	83 eb 00             	sub    ebx,0x0
   36afe:	56                   	push   esi
   36aff:	8b f3                	mov    esi,ebx
   36b01:	8b c8                	mov    ecx,eax
   36b03:	8b de                	mov    ebx,esi
   36b05:	66 03 5d 0c          	add    bx,WORD PTR [ebp+0xc]
   36b09:	66 8b 04 5d a8 28 03 	mov    ax,WORD PTR [ebx*2+0x328a8]
   36b10:	00
   36b11:	66 03 45 0a          	add    ax,WORD PTR [ebp+0xa]
   36b15:	98                   	cwde
   36b16:	03 c1                	add    eax,ecx
   36b18:	c1 e0 06             	shl    eax,0x6
   36b1b:	53                   	push   ebx
   36b1c:	83 eb 40             	sub    ebx,0x40
   36b1f:	0f af 1d 34 35 05 00 	imul   ebx,DWORD PTR ds:0x53534
   36b26:	c1 fb 0a             	sar    ebx,0xa
   36b29:	03 c3                	add    eax,ebx
   36b2b:	5b                   	pop    ebx
   36b2c:	99                   	cdq
   36b2d:	f7 fb                	idiv   ebx
   36b2f:	83 c0 64             	add    eax,0x64
   36b32:	66 89 47 02          	mov    WORD PTR [edi+0x2],ax
