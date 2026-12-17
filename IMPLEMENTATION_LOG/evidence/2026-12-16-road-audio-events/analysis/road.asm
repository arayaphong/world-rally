   23879:	66 c7 05 c4 38 02 00 	mov    WORD PTR ds:0x238c4,0x0
   23880:	00 00
   23882:	be 3d 3f 02 00       	mov    esi,0x23f3d
   23887:	b9 08 00 00 00       	mov    ecx,0x8
   2388c:	51                   	push   ecx
   2388d:	56                   	push   esi
   2388e:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   23891:	a3 c0 38 02 00       	mov    ds:0x238c0,eax
   23896:	8b 36                	mov    esi,DWORD PTR [esi]
   23898:	bd 00 00 00 00       	mov    ebp,0x0
   2389d:	b9 03 00 00 00       	mov    ecx,0x3
   238a2:	51                   	push   ecx
   238a3:	e8 1e 00 00 00       	call   0x238c6
   238a8:	59                   	pop    ecx
   238a9:	83 c5 08             	add    ebp,0x8
   238ac:	e2 f4                	loop   0x238a2
   238ae:	66 83 05 c4 38 02 00 	add    WORD PTR ds:0x238c4,0x40
   238b5:	40
   238b6:	5e                   	pop    esi
   238b7:	59                   	pop    ecx
   238b8:	83 c6 08             	add    esi,0x8
   238bb:	e2 cf                	loop   0x2388c
   238bd:	c3                   	ret
   238be:	87 db                	xchg   ebx,ebx
   238c0:	00 00                	add    BYTE PTR [eax],al
   238c2:	00 00                	add    BYTE PTR [eax],al
   238c4:	00 00                	add    BYTE PTR [eax],al
   238c6:	66 8b 84 2e 24 01 00 	mov    ax,WORD PTR [esi+ebp*1+0x124]
   238cd:	00
   238ce:	66 8b bc 2e 2a 01 00 	mov    di,WORD PTR [esi+ebp*1+0x12a]
   238d5:	00
   238d6:	66 03 3d c4 38 02 00 	add    di,WORD PTR ds:0x238c4
   238dd:	66 3d ff ff          	cmp    ax,0xffff
   238e1:	75 01                	jne    0x238e4
   238e3:	c3                   	ret
   238e4:	ba ff ff ff ff       	mov    edx,0xffffffff
   238e9:	bb e4 36 02 00       	mov    ebx,0x236e4
   238ee:	8b 0d a1 26 08 00    	mov    ecx,DWORD PTR ds:0x826a1
   238f4:	66 39 03             	cmp    WORD PTR [ebx],ax
   238f7:	75 09                	jne    0x23902
   238f9:	39 73 04             	cmp    DWORD PTR [ebx+0x4],esi
   238fc:	0f 84 be 00 00 00    	je     0x239c0
   23902:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
   23906:	75 0c                	jne    0x23914
   23908:	8b d1                	mov    edx,ecx
   2390a:	2b 15 a1 26 08 00    	sub    edx,DWORD PTR ds:0x826a1
   23910:	f7 da                	neg    edx
   23912:	eb 11                	jmp    0x23925
   23914:	83 fa ff             	cmp    edx,0xffffffff
   23917:	75 0c                	jne    0x23925
   23919:	66 39 7b 02          	cmp    WORD PTR [ebx+0x2],di
   2391d:	7c 06                	jl     0x23925
   2391f:	66 8b 7b 02          	mov    di,WORD PTR [ebx+0x2]
   23923:	eb e3                	jmp    0x23908
   23925:	83 c3 08             	add    ebx,0x8
   23928:	e2 ca                	loop   0x238f4
   2392a:	83 fa ff             	cmp    edx,0xffffffff
   2392d:	0f 84 8c 00 00 00    	je     0x239bf
   23933:	81 3d c0 38 02 00 c0 	cmp    DWORD PTR ds:0x238c0,0xc0
   2393a:	00 00 00
   2393d:	0f 8f 7c 00 00 00    	jg     0x239bf
   23943:	52                   	push   edx
   23944:	6b d2 08             	imul   edx,edx,0x8
   23947:	81 c2 e4 36 02 00    	add    edx,0x236e4
   2394d:	66 89 02             	mov    WORD PTR [edx],ax
   23950:	66 8b bc 2e 2a 01 00 	mov    di,WORD PTR [esi+ebp*1+0x12a]
   23957:	00
   23958:	66 89 7a 02          	mov    WORD PTR [edx+0x2],di
   2395c:	89 72 04             	mov    DWORD PTR [edx+0x4],esi
   2395f:	5a                   	pop    edx
   23960:	03 15 9d 26 08 00    	add    edx,DWORD PTR ds:0x8269d
   23966:	66 8b 9c 2e 26 01 00 	mov    bx,WORD PTR [esi+ebp*1+0x126]
   2396d:	00
   2396e:	66 8b 8c 2e 28 01 00 	mov    cx,WORD PTR [esi+ebp*1+0x128]
   23975:	00
   23976:	50                   	push   eax
   23977:	53                   	push   ebx
   23978:	52                   	push   edx
   23979:	b8 3f 00 00 00       	mov    eax,0x3f
   2397e:	80 fd 0c             	cmp    ch,0xc
   23981:	75 03                	jne    0x23986
   23983:	0f b6 c1             	movzx  eax,cl
   23986:	83 3d c0 38 02 00 00 	cmp    DWORD PTR ds:0x238c0,0x0
   2398d:	74 07                	je     0x23996
   2398f:	8b c8                	mov    ecx,eax
   23991:	c1 e9 02             	shr    ecx,0x2
   23994:	2b c1                	sub    eax,ecx
   23996:	52                   	push   edx
   23997:	8b c8                	mov    ecx,eax
   23999:	f7 2d c0 38 02 00    	imul   DWORD PTR ds:0x238c0
   2399f:	bb c0 00 00 00       	mov    ebx,0xc0
   239a4:	f7 fb                	idiv   ebx
   239a6:	2b c8                	sub    ecx,eax
   239a8:	5a                   	pop    edx
   239a9:	8a c2                	mov    al,dl
   239ab:	8a d1                	mov    dl,cl
   239ad:	e8 65 59 06 00       	call   0x89317
   239b2:	b9 00 00 00 00       	mov    ecx,0x0
   239b7:	5a                   	pop    edx
   239b8:	5b                   	pop    ebx
   239b9:	58                   	pop    eax
   239ba:	e8 c2 57 06 00       	call   0x89181
   239bf:	c3                   	ret
   239c0:	66 89 7b 02          	mov    WORD PTR [ebx+0x2],di
   239c4:	8b d1                	mov    edx,ecx
   239c6:	2b 15 a1 26 08 00    	sub    edx,DWORD PTR ds:0x826a1
   239cc:	f7 da                	neg    edx
   239ce:	03 15 9d 26 08 00    	add    edx,DWORD PTR ds:0x8269d
   239d4:	81 3d c0 38 02 00 c0 	cmp    DWORD PTR ds:0x238c0,0xc0
   239db:	00 00 00
   239de:	7f 0b                	jg     0x239eb
   239e0:	66 83 bc 2e 26 01 00 	cmp    WORD PTR [esi+ebp*1+0x126],0xffff
   239e7:	00 ff
   239e9:	75 16                	jne    0x23a01
   239eb:	66 c7 84 2e 24 01 00 	mov    WORD PTR [esi+ebp*1+0x124],0xffff
   239f2:	00 ff ff
   239f5:	66 c7 03 ff ff       	mov    WORD PTR [ebx],0xffff
   239fa:	e8 4e 58 06 00       	call   0x8924d
   239ff:	eb 59                	jmp    0x23a5a
   23a01:	66 8b 9c 2e 26 01 00 	mov    bx,WORD PTR [esi+ebp*1+0x126]
   23a08:	00
   23a09:	66 8b 8c 2e 28 01 00 	mov    cx,WORD PTR [esi+ebp*1+0x128]
   23a10:	00
   23a11:	50                   	push   eax
   23a12:	53                   	push   ebx
   23a13:	52                   	push   edx
   23a14:	b8 3f 00 00 00       	mov    eax,0x3f
   23a19:	80 fd 0c             	cmp    ch,0xc
   23a1c:	75 03                	jne    0x23a21
   23a1e:	0f b6 c1             	movzx  eax,cl
   23a21:	83 3d c0 38 02 00 00 	cmp    DWORD PTR ds:0x238c0,0x0
   23a28:	74 07                	je     0x23a31
   23a2a:	8b c8                	mov    ecx,eax
   23a2c:	c1 e9 02             	shr    ecx,0x2
   23a2f:	2b c1                	sub    eax,ecx
   23a31:	52                   	push   edx
   23a32:	8b c8                	mov    ecx,eax
   23a34:	f7 2d c0 38 02 00    	imul   DWORD PTR ds:0x238c0
   23a3a:	bb c0 00 00 00       	mov    ebx,0xc0
   23a3f:	f7 fb                	idiv   ebx
   23a41:	2b c8                	sub    ecx,eax
   23a43:	5a                   	pop    edx
   23a44:	8a c2                	mov    al,dl
   23a46:	8a d1                	mov    dl,cl
   23a48:	e8 ca 58 06 00       	call   0x89317
   23a4d:	b9 00 00 00 00       	mov    ecx,0x0
   23a52:	5a                   	pop    edx
   23a53:	5b                   	pop    ebx
   23a54:	58                   	pop    eax
   23a55:	e8 d3 56 06 00       	call   0x8912d
   23a5a:	c3                   	ret
   23a94:	50                   	push   eax
   23a95:	53                   	push   ebx
   23a96:	51                   	push   ecx
   23a97:	52                   	push   edx
   23a98:	66 81 3e 00 10       	cmp    WORD PTR [esi],0x1000
   23a9d:	7c 07                	jl     0x23aa6
   23a9f:	b8 25 00 00 00       	mov    eax,0x25
   23aa4:	eb 14                	jmp    0x23aba
   23aa6:	0f b7 05 74 ce 04 00 	movzx  eax,WORD PTR ds:0x4ce74
   23aad:	c1 e8 04             	shr    eax,0x4
   23ab0:	83 e0 0f             	and    eax,0xf
   23ab3:	0b c0                	or     eax,eax
   23ab5:	74 2f                	je     0x23ae6
   23ab7:	83 c0 2b             	add    eax,0x2b
   23aba:	66 89 85 34 01 00 00 	mov    WORD PTR [ebp+0x134],ax
   23ac1:	66 8b 1d eb 3a 02 00 	mov    bx,WORD PTR ds:0x23aeb
   23ac8:	66 89 9d 36 01 00 00 	mov    WORD PTR [ebp+0x136],bx
   23acf:	66 8b 0d ed 3a 02 00 	mov    cx,WORD PTR ds:0x23aed
   23ad6:	66 89 8d 38 01 00 00 	mov    WORD PTR [ebp+0x138],cx
   23add:	66 c7 85 3a 01 00 00 	mov    WORD PTR [ebp+0x13a],0x20
   23ae4:	20 00
   23ae6:	5a                   	pop    edx
   23ae7:	59                   	pop    ecx
   23ae8:	5b                   	pop    ebx
   23ae9:	58                   	pop    eax
   23aea:	c3                   	ret
