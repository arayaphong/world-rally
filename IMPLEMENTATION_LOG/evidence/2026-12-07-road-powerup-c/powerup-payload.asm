
build/road/phase-1-3-9/powerup-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019c78c <road_powerup_abi>:
  19c78c:	e8 00 00 00 00       	call   19c791 <road_powerup_abi+0x5>
  19c791:	58                   	pop    eax
  19c792:	2d 91 c7 19 00       	sub    eax,0x19c791
  19c797:	50                   	push   eax
  19c798:	55                   	push   ebp
  19c799:	56                   	push   esi
  19c79a:	e8 4b 01 00 00       	call   19c8ea <road_powerup_dispatch>
  19c79f:	83 c4 0c             	add    esp,0xc
  19c7a2:	e9 7c 67 eb ff       	jmp    52f23 <road_powerup_resume>

0019c7a7 <road_powerup_reserve>:
  19c7a7:	56                   	push   esi
  19c7a8:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  19c7ac:	b9 01 00 00 00       	mov    ecx,0x1
  19c7b1:	e8 66 a3 eb ff       	call   56b1c <road_le_reserve_object>
  19c7b6:	31 c0                	xor    eax,eax
  19c7b8:	85 c9                	test   ecx,ecx
  19c7ba:	0f 94 c0             	sete   al
  19c7bd:	5e                   	pop    esi
  19c7be:	c3                   	ret

0019c7bf <road_powerup_place>:
  19c7bf:	53                   	push   ebx
  19c7c0:	56                   	push   esi
  19c7c1:	57                   	push   edi
  19c7c2:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  19c7c6:	e8 a4 a3 eb ff       	call   56b6f <road_le_place_object>
  19c7cb:	5f                   	pop    edi
  19c7cc:	5e                   	pop    esi
  19c7cd:	5b                   	pop    ebx
  19c7ce:	c3                   	ret

0019c7cf <object_capacity>:
  19c7cf:	31 d2                	xor    edx,edx
  19c7d1:	31 c9                	xor    ecx,ecx
  19c7d3:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
  19c7d7:	75 14                	jne    19c7ed <object_capacity+0x1e>
  19c7d9:	83 78 06 ff          	cmp    DWORD PTR [eax+0x6],0xffffffff
  19c7dd:	75 0e                	jne    19c7ed <object_capacity+0x1e>
  19c7df:	41                   	inc    ecx
  19c7e0:	83 f9 02             	cmp    ecx,0x2
  19c7e3:	75 08                	jne    19c7ed <object_capacity+0x1e>
  19c7e5:	b8 ff 00 00 00       	mov    eax,0xff
  19c7ea:	29 d0                	sub    eax,edx
  19c7ec:	c3                   	ret
  19c7ed:	42                   	inc    edx
  19c7ee:	83 c0 20             	add    eax,0x20
  19c7f1:	81 fa 00 01 00 00    	cmp    edx,0x100
  19c7f7:	75 da                	jne    19c7d3 <object_capacity+0x4>
  19c7f9:	31 c0                	xor    eax,eax
  19c7fb:	c3                   	ret

0019c7fc <place_behind_car>:
  19c7fc:	55                   	push   ebp
  19c7fd:	89 e5                	mov    ebp,esp
  19c7ff:	57                   	push   edi
  19c800:	56                   	push   esi
  19c801:	53                   	push   ebx
  19c802:	83 ec 08             	sub    esp,0x8
  19c805:	89 c7                	mov    edi,eax
  19c807:	89 d3                	mov    ebx,edx
  19c809:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19c80c:	66 89 45 ec          	mov    WORD PTR [ebp-0x14],ax
  19c810:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19c813:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19c816:	f7 d8                	neg    eax
  19c818:	19 f6                	sbb    esi,esi
  19c81a:	83 e6 09             	and    esi,0x9
  19c81d:	03 b7 f4 a2 05 00    	add    esi,DWORD PTR [edi+0x5a2f4]
  19c823:	69 c6 20 05 00 00    	imul   eax,esi,0x520
  19c829:	0f b7 84 07 16 59 03 	movzx  eax,WORD PTR [edi+eax*1+0x35916]
  19c830:	00
  19c831:	66 8b 84 07 b8 ed 03 	mov    ax,WORD PTR [edi+eax*1+0x3edb8]
  19c838:	00
  19c839:	66 d1 e8             	shr    ax,1
  19c83c:	66 89 45 ee          	mov    WORD PTR [ebp-0x12],ax
  19c840:	8b 42 24             	mov    eax,DWORD PTR [edx+0x24]
  19c843:	48                   	dec    eax
  19c844:	83 f8 ff             	cmp    eax,0xffffffff
  19c847:	7d 1b                	jge    19c864 <place_behind_car+0x68>
  19c849:	8b 87 f6 84 06 00    	mov    eax,DWORD PTR [edi+0x684f6]
  19c84f:	2d fe 84 06 00       	sub    eax,0x684fe
  19c854:	29 f8                	sub    eax,edi
  19c856:	bf 0e 00 00 00       	mov    edi,0xe
  19c85b:	99                   	cdq
  19c85c:	f7 ff                	idiv   edi
  19c85e:	c1 e0 06             	shl    eax,0x6
  19c861:	83 c0 3f             	add    eax,0x3f
  19c864:	66 89 31             	mov    WORD PTR [ecx],si
  19c867:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
  19c86a:	66 c1 ff 04          	sar    di,0x4
  19c86e:	8b 53 44             	mov    edx,DWORD PTR [ebx+0x44]
  19c871:	8d bc 17 90 01 00 00 	lea    edi,[edi+edx*1+0x190]
  19c878:	66 89 79 02          	mov    WORD PTR [ecx+0x2],di
  19c87c:	83 7d f0 01          	cmp    DWORD PTR [ebp-0x10],0x1
  19c880:	19 f6                	sbb    esi,esi
  19c882:	83 e6 16             	and    esi,0x16
  19c885:	83 c6 12             	add    esi,0x12
  19c888:	8b 53 70             	mov    edx,DWORD PTR [ebx+0x70]
  19c88b:	03 53 7c             	add    edx,DWORD PTR [ebx+0x7c]
  19c88e:	2b 53 60             	sub    edx,DWORD PTR [ebx+0x60]
  19c891:	2b 53 78             	sub    edx,DWORD PTR [ebx+0x78]
  19c894:	c1 fa 10             	sar    edx,0x10
  19c897:	66 2b 55 ee          	sub    dx,WORD PTR [ebp-0x12]
  19c89b:	29 f2                	sub    edx,esi
  19c89d:	66 89 51 04          	mov    WORD PTR [ecx+0x4],dx
  19c8a1:	89 41 06             	mov    DWORD PTR [ecx+0x6],eax
  19c8a4:	83 7d f0 00          	cmp    DWORD PTR [ebp-0x10],0x0
  19c8a8:	74 0e                	je     19c8b8 <place_behind_car+0xbc>
  19c8aa:	66 c7 41 0a 05 00    	mov    WORD PTR [ecx+0xa],0x5
  19c8b0:	0f b7 d2             	movzx  edx,dx
  19c8b3:	89 51 0c             	mov    DWORD PTR [ecx+0xc],edx
  19c8b6:	eb 24                	jmp    19c8dc <place_behind_car+0xe0>
  19c8b8:	c6 41 0a 03          	mov    BYTE PTR [ecx+0xa],0x3
  19c8bc:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19c8bf:	05 00 00 04 00       	add    eax,0x40000
  19c8c4:	89 41 0c             	mov    DWORD PTR [ecx+0xc],eax
  19c8c7:	66 8b 45 ee          	mov    ax,WORD PTR [ebp-0x12]
  19c8cb:	66 89 41 10          	mov    WORD PTR [ecx+0x10],ax
  19c8cf:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19c8d2:	01 f8                	add    eax,edi
  19c8d4:	66 89 41 12          	mov    WORD PTR [ecx+0x12],ax
  19c8d8:	66 89 51 1c          	mov    WORD PTR [ecx+0x1c],dx
  19c8dc:	89 4d 08             	mov    DWORD PTR [ebp+0x8],ecx
  19c8df:	58                   	pop    eax
  19c8e0:	5a                   	pop    edx
  19c8e1:	5b                   	pop    ebx
  19c8e2:	5e                   	pop    esi
  19c8e3:	5f                   	pop    edi
  19c8e4:	5d                   	pop    ebp
  19c8e5:	e9 d5 fe ff ff       	jmp    19c7bf <road_powerup_place>

0019c8ea <road_powerup_dispatch>:
  19c8ea:	55                   	push   ebp
  19c8eb:	89 e5                	mov    ebp,esp
  19c8ed:	57                   	push   edi
  19c8ee:	56                   	push   esi
  19c8ef:	53                   	push   ebx
  19c8f0:	83 ec 20             	sub    esp,0x20
  19c8f3:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
  19c8f6:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
  19c8f9:	8b 5d 10             	mov    ebx,DWORD PTR [ebp+0x10]
  19c8fc:	83 be 0c 01 00 00 00 	cmp    DWORD PTR [esi+0x10c],0x0
  19c903:	7e 0a                	jle    19c90f <road_powerup_dispatch+0x25>
  19c905:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xfffeffff
  19c90c:	ff fe ff
  19c90f:	8b 86 cc 00 00 00    	mov    eax,DWORD PTR [esi+0xcc]
  19c915:	0f ba e0 10          	bt     eax,0x10
  19c919:	0f 83 19 03 00 00    	jae    19cc38 <road_powerup_dispatch+0x34e>
  19c91f:	8b be 14 01 00 00    	mov    edi,DWORD PTR [esi+0x114]
  19c925:	83 ff ff             	cmp    edi,0xffffffff
  19c928:	74 19                	je     19c943 <road_powerup_dispatch+0x59>
  19c92a:	80 e2 02             	and    dl,0x2
  19c92d:	74 14                	je     19c943 <road_powerup_dispatch+0x59>
  19c92f:	c7 86 24 01 00 00 33 	mov    DWORD PTR [esi+0x124],0x1160033
  19c936:	00 16 01
  19c939:	c7 86 28 01 00 00 00 	mov    DWORD PTR [esi+0x128],0x370000
  19c940:	00 37 00
  19c943:	c7 86 14 01 00 00 ff 	mov    DWORD PTR [esi+0x114],0xffffffff
  19c94a:	ff ff ff
  19c94d:	8d 8b b4 70 05 00    	lea    ecx,[ebx+0x570b4]
  19c953:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
  19c956:	83 ff 03             	cmp    edi,0x3
  19c959:	74 39                	je     19c994 <road_powerup_dispatch+0xaa>
  19c95b:	7f 17                	jg     19c974 <road_powerup_dispatch+0x8a>
  19c95d:	83 ff 01             	cmp    edi,0x1
  19c960:	74 76                	je     19c9d8 <road_powerup_dispatch+0xee>
  19c962:	83 ff 02             	cmp    edi,0x2
  19c965:	0f 84 f1 01 00 00    	je     19cb5c <road_powerup_dispatch+0x272>
  19c96b:	85 ff                	test   edi,edi
  19c96d:	74 25                	je     19c994 <road_powerup_dispatch+0xaa>
  19c96f:	e9 c4 02 00 00       	jmp    19cc38 <road_powerup_dispatch+0x34e>
  19c974:	83 ff 05             	cmp    edi,0x5
  19c977:	0f 84 3d 02 00 00    	je     19cbba <road_powerup_dispatch+0x2d0>
  19c97d:	83 ff 06             	cmp    edi,0x6
  19c980:	0f 84 3f 02 00 00    	je     19cbc5 <road_powerup_dispatch+0x2db>
  19c986:	83 ff 04             	cmp    edi,0x4
  19c989:	0f 84 db 01 00 00    	je     19cb6a <road_powerup_dispatch+0x280>
  19c98f:	e9 a4 02 00 00       	jmp    19cc38 <road_powerup_dispatch+0x34e>
  19c994:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19c997:	e8 33 fe ff ff       	call   19c7cf <object_capacity>
  19c99c:	85 c0                	test   eax,eax
  19c99e:	0f 84 94 02 00 00    	je     19cc38 <road_powerup_dispatch+0x34e>
  19c9a4:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
  19c9a7:	e8 fb fd ff ff       	call   19c7a7 <road_powerup_reserve>
  19c9ac:	5a                   	pop    edx
  19c9ad:	85 c0                	test   eax,eax
  19c9af:	0f 84 83 02 00 00    	je     19cc38 <road_powerup_dispatch+0x34e>
  19c9b5:	31 c0                	xor    eax,eax
  19c9b7:	83 ff 03             	cmp    edi,0x3
  19c9ba:	0f 94 c0             	sete   al
  19c9bd:	89 45 0c             	mov    DWORD PTR [ebp+0xc],eax
  19c9c0:	31 c0                	xor    eax,eax
  19c9c2:	89 45 08             	mov    DWORD PTR [ebp+0x8],eax
  19c9c5:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19c9c8:	89 f2                	mov    edx,esi
  19c9ca:	89 d8                	mov    eax,ebx
  19c9cc:	8d 65 f4             	lea    esp,[ebp-0xc]
  19c9cf:	5b                   	pop    ebx
  19c9d0:	5e                   	pop    esi
  19c9d1:	5f                   	pop    edi
  19c9d2:	5d                   	pop    ebp
  19c9d3:	e9 24 fe ff ff       	jmp    19c7fc <place_behind_car>
  19c9d8:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19c9db:	e8 ef fd ff ff       	call   19c7cf <object_capacity>
  19c9e0:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19c9e3:	8b 83 f6 84 06 00    	mov    eax,DWORD PTR [ebx+0x684f6]
  19c9e9:	2d fe 84 06 00       	sub    eax,0x684fe
  19c9ee:	29 d8                	sub    eax,ebx
  19c9f0:	b9 0e 00 00 00       	mov    ecx,0xe
  19c9f5:	99                   	cdq
  19c9f6:	f7 f9                	idiv   ecx
  19c9f8:	c1 e0 06             	shl    eax,0x6
  19c9fb:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19c9fe:	8b 4e 24             	mov    ecx,DWORD PTR [esi+0x24]
  19ca01:	41                   	inc    ecx
  19ca02:	39 c1                	cmp    ecx,eax
  19ca04:	7c 02                	jl     19ca08 <road_powerup_dispatch+0x11e>
  19ca06:	29 c1                	sub    ecx,eax
  19ca08:	8d 91 00 0a 00 00    	lea    edx,[ecx+0xa00]
  19ca0e:	39 55 e8             	cmp    DWORD PTR [ebp-0x18],edx
  19ca11:	7e 05                	jle    19ca18 <road_powerup_dispatch+0x12e>
  19ca13:	31 ff                	xor    edi,edi
  19ca15:	89 7d e8             	mov    DWORD PTR [ebp-0x18],edi
  19ca18:	8d bb 98 f6 04 00    	lea    edi,[ebx+0x4f698]
  19ca1e:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
  19ca21:	8d bb d8 00 05 00    	lea    edi,[ebx+0x500d8]
  19ca27:	89 7d dc             	mov    DWORD PTR [ebp-0x24],edi
  19ca2a:	89 f7                	mov    edi,esi
  19ca2c:	c7 45 e0 ff ff ff ff 	mov    DWORD PTR [ebp-0x20],0xffffffff
  19ca33:	c7 45 e4 20 03 00 00 	mov    DWORD PTR [ebp-0x1c],0x320
  19ca3a:	8d 91 20 03 00 00    	lea    edx,[ecx+0x320]
  19ca40:	89 55 d8             	mov    DWORD PTR [ebp-0x28],edx
  19ca43:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19ca46:	8b 52 24             	mov    edx,DWORD PTR [edx+0x24]
  19ca49:	81 fa ff 09 00 00    	cmp    edx,0x9ff
  19ca4f:	7f 03                	jg     19ca54 <road_powerup_dispatch+0x16a>
  19ca51:	03 55 e8             	add    edx,DWORD PTR [ebp-0x18]
  19ca54:	39 ca                	cmp    edx,ecx
  19ca56:	7c 1c                	jl     19ca74 <road_powerup_dispatch+0x18a>
  19ca58:	3b 55 d8             	cmp    edx,DWORD PTR [ebp-0x28]
  19ca5b:	7f 17                	jg     19ca74 <road_powerup_dispatch+0x18a>
  19ca5d:	29 ca                	sub    edx,ecx
  19ca5f:	83 fa 2f             	cmp    edx,0x2f
  19ca62:	76 10                	jbe    19ca74 <road_powerup_dispatch+0x18a>
  19ca64:	39 55 e4             	cmp    DWORD PTR [ebp-0x1c],edx
  19ca67:	72 0b                	jb     19ca74 <road_powerup_dispatch+0x18a>
  19ca69:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19ca6c:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19ca6f:	89 c7                	mov    edi,eax
  19ca71:	89 55 e4             	mov    DWORD PTR [ebp-0x1c],edx
  19ca74:	81 45 ec 48 01 00 00 	add    DWORD PTR [ebp-0x14],0x148
  19ca7b:	8b 55 dc             	mov    edx,DWORD PTR [ebp-0x24]
  19ca7e:	39 55 ec             	cmp    DWORD PTR [ebp-0x14],edx
  19ca81:	75 c0                	jne    19ca43 <road_powerup_dispatch+0x159>
  19ca83:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19ca86:	89 83 cc 2c 05 00    	mov    DWORD PTR [ebx+0x52ccc],eax
  19ca8c:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19ca8f:	89 83 d0 2c 05 00    	mov    DWORD PTR [ebx+0x52cd0],eax
  19ca95:	83 7d d4 00          	cmp    DWORD PTR [ebp-0x2c],0x0
  19ca99:	0f 84 99 01 00 00    	je     19cc38 <road_powerup_dispatch+0x34e>
  19ca9f:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
  19caa2:	e8 00 fd ff ff       	call   19c7a7 <road_powerup_reserve>
  19caa7:	5a                   	pop    edx
  19caa8:	85 c0                	test   eax,eax
  19caaa:	0f 84 88 01 00 00    	je     19cc38 <road_powerup_dispatch+0x34e>
  19cab0:	8b 83 f4 a2 05 00    	mov    eax,DWORD PTR [ebx+0x5a2f4]
  19cab6:	83 c0 04             	add    eax,0x4
  19cab9:	69 d0 20 05 00 00    	imul   edx,eax,0x520
  19cabf:	0f b7 94 13 16 59 03 	movzx  edx,WORD PTR [ebx+edx*1+0x35916]
  19cac6:	00
  19cac7:	66 8b 94 13 b8 ed 03 	mov    dx,WORD PTR [ebx+edx*1+0x3edb8]
  19cace:	00
  19cacf:	66 d1 ea             	shr    dx,1
  19cad2:	66 89 83 b4 70 05 00 	mov    WORD PTR [ebx+0x570b4],ax
  19cad9:	8b 46 44             	mov    eax,DWORD PTR [esi+0x44]
  19cadc:	66 05 90 01          	add    ax,0x190
  19cae0:	66 89 83 b6 70 05 00 	mov    WORD PTR [ebx+0x570b6],ax
  19cae7:	8b 47 70             	mov    eax,DWORD PTR [edi+0x70]
  19caea:	03 47 7c             	add    eax,DWORD PTR [edi+0x7c]
  19caed:	2b 47 60             	sub    eax,DWORD PTR [edi+0x60]
  19caf0:	2b 47 78             	sub    eax,DWORD PTR [edi+0x78]
  19caf3:	c1 f8 10             	sar    eax,0x10
  19caf6:	29 d0                	sub    eax,edx
  19caf8:	83 e8 0f             	sub    eax,0xf
  19cafb:	66 89 83 b8 70 05 00 	mov    WORD PTR [ebx+0x570b8],ax
  19cb02:	8b 4e 24             	mov    ecx,DWORD PTR [esi+0x24]
  19cb05:	89 8b ba 70 05 00    	mov    DWORD PTR [ebx+0x570ba],ecx
  19cb0b:	c6 83 be 70 05 00 04 	mov    BYTE PTR [ebx+0x570be],0x4
  19cb12:	8b 4d e4             	mov    ecx,DWORD PTR [ebp-0x1c]
  19cb15:	83 e1 fe             	and    ecx,0xfffffffe
  19cb18:	89 8b c0 70 05 00    	mov    DWORD PTR [ebx+0x570c0],ecx
  19cb1e:	66 89 93 c4 70 05 00 	mov    WORD PTR [ebx+0x570c4],dx
  19cb25:	8b 57 44             	mov    edx,DWORD PTR [edi+0x44]
  19cb28:	66 81 c2 90 01       	add    dx,0x190
  19cb2d:	66 89 93 c6 70 05 00 	mov    WORD PTR [ebx+0x570c6],dx
  19cb34:	8b 75 e0             	mov    esi,DWORD PTR [ebp-0x20]
  19cb37:	89 b3 c8 70 05 00    	mov    DWORD PTR [ebx+0x570c8],esi
  19cb3d:	89 8b cc 70 05 00    	mov    DWORD PTR [ebx+0x570cc],ecx
  19cb43:	66 89 83 d0 70 05 00 	mov    WORD PTR [ebx+0x570d0],ax
  19cb4a:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19cb4d:	89 45 08             	mov    DWORD PTR [ebp+0x8],eax
  19cb50:	8d 65 f4             	lea    esp,[ebp-0xc]
  19cb53:	5b                   	pop    ebx
  19cb54:	5e                   	pop    esi
  19cb55:	5f                   	pop    edi
  19cb56:	5d                   	pop    ebp
  19cb57:	e9 63 fc ff ff       	jmp    19c7bf <road_powerup_place>
  19cb5c:	66 81 86 18 01 00 00 	add    WORD PTR [esi+0x118],0x1c2
  19cb63:	c2 01
  19cb65:	e9 ce 00 00 00       	jmp    19cc38 <road_powerup_dispatch+0x34e>
  19cb6a:	c7 86 14 01 00 00 04 	mov    DWORD PTR [esi+0x114],0x4
  19cb71:	00 00 00
  19cb74:	a9 00 00 00 06       	test   eax,0x6000000
  19cb79:	0f 85 b9 00 00 00    	jne    19cc38 <road_powerup_dispatch+0x34e>
  19cb7f:	66 83 bb 4c 29 05 00 	cmp    WORD PTR [ebx+0x5294c],0xffff
  19cb86:	ff
  19cb87:	0f 85 ab 00 00 00    	jne    19cc38 <road_powerup_dispatch+0x34e>
  19cb8d:	89 f0                	mov    eax,esi
  19cb8f:	29 d8                	sub    eax,ebx
  19cb91:	2d 98 f6 04 00       	sub    eax,0x4f698
  19cb96:	b9 48 01 00 00       	mov    ecx,0x148
  19cb9b:	99                   	cdq
  19cb9c:	f7 f9                	idiv   ecx
  19cb9e:	66 89 83 4c 29 05 00 	mov    WORD PTR [ebx+0x5294c],ax
  19cba5:	66 c7 83 4e 29 05 00 	mov    WORD PTR [ebx+0x5294e],0x78
  19cbac:	78 00
  19cbae:	c7 86 14 01 00 00 ff 	mov    DWORD PTR [esi+0x114],0xffffffff
  19cbb5:	ff ff ff
  19cbb8:	eb 7e                	jmp    19cc38 <road_powerup_dispatch+0x34e>
  19cbba:	66 81 86 1c 01 00 00 	add    WORD PTR [esi+0x11c],0x2bc
  19cbc1:	bc 02
  19cbc3:	eb 73                	jmp    19cc38 <road_powerup_dispatch+0x34e>
  19cbc5:	66 8b bb 0d 2f 05 00 	mov    di,WORD PTR [ebx+0x52f0d]
  19cbcc:	66 83 ff 03          	cmp    di,0x3
  19cbd0:	7f 66                	jg     19cc38 <road_powerup_dispatch+0x34e>
  19cbd2:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19cbd5:	e8 f5 fb ff ff       	call   19c7cf <object_capacity>
  19cbda:	47                   	inc    edi
  19cbdb:	66 89 bb 0d 2f 05 00 	mov    WORD PTR [ebx+0x52f0d],di
  19cbe2:	8d 93 13 2f 05 00    	lea    edx,[ebx+0x52f13]
  19cbe8:	89 93 0f 2f 05 00    	mov    DWORD PTR [ebx+0x52f0f],edx
  19cbee:	8d bb 15 2f 05 00    	lea    edi,[ebx+0x52f15]
  19cbf4:	8d 04 47             	lea    eax,[edi+eax*2]
  19cbf7:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19cbfa:	8d 83 23 2f 05 00    	lea    eax,[ebx+0x52f23]
  19cc00:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19cc03:	3b 7d ec             	cmp    edi,DWORD PTR [ebp-0x14]
  19cc06:	74 30                	je     19cc38 <road_powerup_dispatch+0x34e>
  19cc08:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
  19cc0b:	e8 97 fb ff ff       	call   19c7a7 <road_powerup_reserve>
  19cc10:	59                   	pop    ecx
  19cc11:	85 c0                	test   eax,eax
  19cc13:	74 23                	je     19cc38 <road_powerup_dispatch+0x34e>
  19cc15:	89 bb 0f 2f 05 00    	mov    DWORD PTR [ebx+0x52f0f],edi
  19cc1b:	6a 00                	push   0x0
  19cc1d:	0f bf 47 fe          	movsx  eax,WORD PTR [edi-0x2]
  19cc21:	50                   	push   eax
  19cc22:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19cc25:	89 f2                	mov    edx,esi
  19cc27:	89 d8                	mov    eax,ebx
  19cc29:	e8 ce fb ff ff       	call   19c7fc <place_behind_car>
  19cc2e:	83 c7 02             	add    edi,0x2
  19cc31:	58                   	pop    eax
  19cc32:	5a                   	pop    edx
  19cc33:	3b 7d e8             	cmp    edi,DWORD PTR [ebp-0x18]
  19cc36:	75 cb                	jne    19cc03 <road_powerup_dispatch+0x319>
  19cc38:	8d 65 f4             	lea    esp,[ebp-0xc]
  19cc3b:	5b                   	pop    ebx
  19cc3c:	5e                   	pop    esi
  19cc3d:	5f                   	pop    edi
  19cc3e:	5d                   	pop    ebp
  19cc3f:	c3                   	ret
