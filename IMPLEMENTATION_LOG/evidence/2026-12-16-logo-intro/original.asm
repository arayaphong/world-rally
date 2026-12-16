; RALLY.EXE SHA256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b base file offset 0x200
     e72:	66 60                	pushad
     e74:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     e78:	e8 f9 fa             	call   0x974
     e7b:	e8 a1 fa             	call   0x91f
     e7e:	ba 84 05             	mov    dx,0x584
     e81:	e8 67 fb             	call   0x9eb
     e84:	e8 76 fa             	call   0x8fd
     e87:	be 10 06             	mov    si,0x610
     e8a:	81 c6 c0 00          	add    si,0xc0
     e8e:	66 c7 44 0f ff ff ff 	mov    DWORD PTR [si+0xf],0xffffffff
     e95:	ff
     e96:	c6 06 f1 04 05       	mov    BYTE PTR ds:0x4f1,0x5
     e9b:	66 61                	popad
     e9d:	c3                   	ret
     ec0:	66 60                	pushad
     ec2:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     ec6:	e8 ab fa             	call   0x974
     ec9:	ba a1 05             	mov    dx,0x5a1
     ecc:	e8 1c fb             	call   0x9eb
     ecf:	b8 13 00             	mov    ax,0x13
     ed2:	cd 10                	int    0x10
     ed4:	c6 06 f1 04 08       	mov    BYTE PTR ds:0x4f1,0x8
     ed9:	66 61                	popad
     edb:	c3                   	ret
; archive FADE SHA256 21812675bf6ccecc6265e24d53bb0f8924b09c2713cc1c28b6390a8e4f9c5abd
; LOGO/FADE.EXE SHA256 716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4 base file offset 0x240
      55:	b8 64 00             	mov    ax,0x64
      58:	50                   	push   ax
      59:	bb 04 00             	mov    bx,0x4
      5c:	b9 1e 05             	mov    cx,0x51e
      5f:	b8 34 00             	mov    ax,0x34
      62:	8c d2                	mov    dx,ss
      64:	0e                   	push   cs
      65:	e8 40 01             	call   0x1a8
      68:	b8 e8 03             	mov    ax,0x3e8
      6b:	0e                   	push   cs
      6c:	3e e8 94 02          	ds call 0x304
      70:	b8 64 00             	mov    ax,0x64
      73:	50                   	push   ax
      74:	bb 34 00             	mov    bx,0x34
      77:	8c d1                	mov    cx,ss
      79:	b8 04 00             	mov    ax,0x4
      7c:	ba 1e 05             	mov    dx,0x51e
      7f:	0e                   	push   cs
      80:	e8 25 01             	call   0x1a8
      aa:	b8 64 00             	mov    ax,0x64
      ad:	50                   	push   ax
      ae:	bb 04 00             	mov    bx,0x4
      b1:	b9 1e 05             	mov    cx,0x51e
      b4:	b8 34 00             	mov    ax,0x34
      b7:	8c d2                	mov    dx,ss
      b9:	0e                   	push   cs
      ba:	e8 eb 00             	call   0x1a8
      bd:	b8 e8 03             	mov    ax,0x3e8
      c0:	0e                   	push   cs
      c1:	e8 40 02             	call   0x304
      c4:	90                   	nop
      c5:	b8 64 00             	mov    ax,0x64
      c8:	50                   	push   ax
      c9:	bb 34 00             	mov    bx,0x34
      cc:	8c d1                	mov    cx,ss
      ce:	b8 04 00             	mov    ax,0x4
      d1:	ba 1e 05             	mov    dx,0x51e
      d4:	0e                   	push   cs
      d5:	e8 d0 00             	call   0x1a8
     227:	0e                   	push   cs
     228:	3e e8 74 00          	ds call 0x2a0
     22c:	b8 00 01             	mov    ax,0x100
     22f:	50                   	push   ax
     230:	31 c0                	xor    ax,ax
     232:	50                   	push   ax
     233:	8d 9e f2 fc          	lea    bx,[bp-0x30e]
     237:	16                   	push   ss
     238:	53                   	push   bx
     239:	16                   	push   ss
     23a:	1f                   	pop    ds
     23b:	0e                   	push   cs
     23c:	3e e8 2d 00          	ds call 0x26d
     240:	83 c4 08             	add    sp,0x8
     243:	ff 46 f6             	inc    WORD PTR [bp-0xa]
     246:	8b 46 f6             	mov    ax,WORD PTR [bp-0xa]
     249:	3b 46 0a             	cmp    ax,WORD PTR [bp+0xa]
     24c:	7d 03                	jge    0x251
     24e:	e9 7c ff             	jmp    0x1cd
     251:	89 ec                	mov    sp,bp
     253:	5d                   	pop    bp
     254:	5f                   	pop    di
     255:	5e                   	pop    si
     256:	ca 02 00             	retf   0x2
     26d:	c8 00 00 00          	enter  0x0,0x0
     271:	1e                   	push   ds
     272:	56                   	push   si
     273:	c5 76 06             	lds    si,DWORD PTR [bp+0x6]
     276:	ba c6 03             	mov    dx,0x3c6
     279:	b0 ff                	mov    al,0xff
     27b:	ee                   	out    dx,al
     27c:	b2 c8                	mov    dl,0xc8
     27e:	8b 4e 0c             	mov    cx,WORD PTR [bp+0xc]
     281:	8b 5e 0a             	mov    bx,WORD PTR [bp+0xa]
     284:	8a c3                	mov    al,bl
     286:	ee                   	out    dx,al
     287:	42                   	inc    dx
     288:	ac                   	lods   al,BYTE PTR ds:[si]
     289:	c0 e8 02             	shr    al,0x2
     28c:	ee                   	out    dx,al
     28d:	ac                   	lods   al,BYTE PTR ds:[si]
     28e:	c0 e8 02             	shr    al,0x2
     291:	ee                   	out    dx,al
     292:	ac                   	lods   al,BYTE PTR ds:[si]
     293:	c0 e8 02             	shr    al,0x2
     296:	ee                   	out    dx,al
     297:	4a                   	dec    dx
     298:	43                   	inc    bx
     299:	49                   	dec    cx
     29a:	75 e8                	jne    0x284
     29c:	5e                   	pop    si
     29d:	1f                   	pop    ds
     29e:	c9                   	leave
     29f:	cb                   	retf
; LOGO/SPLIT.EXE SHA256 1bbbe4123680306de2f30171a8ff6abffe86783fb08bd6a1a7be73169f3c7fac base file offset 0x4a00
   22ff5:	60                   	pusha
   22ff6:	83 3d 55 2c 03 00 00 	cmp    DWORD PTR ds:0x32c55,0x0
   22ffd:	0f 84 12 01 00 00    	je     0x23115
   23003:	83 3d 55 2c 03 00 01 	cmp    DWORD PTR ds:0x32c55,0x1
   2300a:	74 0d                	je     0x23019
   2300c:	83 3d 55 2c 03 00 02 	cmp    DWORD PTR ds:0x32c55,0x2
   23013:	74 79                	je     0x2308e
   23015:	90                   	nop
   23016:	90                   	nop
   23017:	90                   	nop
   23018:	90                   	nop
   23019:	83 3d 65 2c 03 00 01 	cmp    DWORD PTR ds:0x32c65,0x1
   23020:	74 11                	je     0x23033
   23022:	c7 05 65 2c 03 00 01 	mov    DWORD PTR ds:0x32c65,0x1
   23029:	00 00 00
   2302c:	c6 05 6a 2c 03 00 3f 	mov    BYTE PTR ds:0x32c6a,0x3f
   23033:	a0 6a 2c 03 00       	mov    al,ds:0x32c6a
   23038:	0f b6 15 69 2c 03 00 	movzx  edx,BYTE PTR ds:0x32c69
   2303f:	0f af 15 50 48 02 00 	imul   edx,DWORD PTR ds:0x24850
   23046:	2a c2                	sub    al,dl
   23048:	3c 00                	cmp    al,0x0
   2304a:	7d 16                	jge    0x23062
   2304c:	c7 05 55 2c 03 00 00 	mov    DWORD PTR ds:0x32c55,0x0
   23053:	00 00 00
   23056:	c7 05 65 2c 03 00 00 	mov    DWORD PTR ds:0x32c65,0x0
   2305d:	00 00 00
   23060:	b0 00                	mov    al,0x0
   23062:	a2 6a 2c 03 00       	mov    ds:0x32c6a,al
   23067:	8a 25 6a 2c 03 00    	mov    ah,BYTE PTR ds:0x32c6a
   2306d:	b9 00 03 00 00       	mov    ecx,0x300
   23072:	8b 35 74 2c 03 00    	mov    esi,DWORD PTR ds:0x32c74
   23078:	bf 80 2c 03 00       	mov    edi,0x32c80
   2307d:	ac                   	lods   al,BYTE PTR ds:[esi]
   2307e:	2a c4                	sub    al,ah
   23080:	3c 00                	cmp    al,0x0
   23082:	7d 02                	jge    0x23086
   23084:	b0 00                	mov    al,0x0
   23086:	aa                   	stos   BYTE PTR es:[edi],al
   23087:	e2 f4                	loop   0x2307d
   23089:	eb 77                	jmp    0x23102
   2308b:	90                   	nop
   2308c:	90                   	nop
   2308d:	90                   	nop
   2308e:	83 3d 65 2c 03 00 01 	cmp    DWORD PTR ds:0x32c65,0x1
   23095:	74 11                	je     0x230a8
   23097:	c7 05 65 2c 03 00 01 	mov    DWORD PTR ds:0x32c65,0x1
   2309e:	00 00 00
   230a1:	c6 05 6a 2c 03 00 00 	mov    BYTE PTR ds:0x32c6a,0x0
   230a8:	0f b6 05 6a 2c 03 00 	movzx  eax,BYTE PTR ds:0x32c6a
   230af:	0f b6 15 69 2c 03 00 	movzx  edx,BYTE PTR ds:0x32c69
   230b6:	0f af 15 50 48 02 00 	imul   edx,DWORD PTR ds:0x24850
   230bd:	02 c2                	add    al,dl
   230bf:	3c 3f                	cmp    al,0x3f
   230c1:	7e 16                	jle    0x230d9
   230c3:	c7 05 55 2c 03 00 00 	mov    DWORD PTR ds:0x32c55,0x0
   230ca:	00 00 00
   230cd:	c7 05 65 2c 03 00 00 	mov    DWORD PTR ds:0x32c65,0x0
   230d4:	00 00 00
   23721:	60                   	pusha
   23722:	be 00 00 0a 00       	mov    esi,0xa0000
   23727:	2b 35 d0 07 01 00    	sub    esi,DWORD PTR ds:0x107d0
   2372d:	81 c6 00 fa 00 00    	add    esi,0xfa00
   23733:	bf 46 36 03 00       	mov    edi,0x33646
   23738:	b9 18 00 00 00       	mov    ecx,0x18
   2373d:	c1 e1 03             	shl    ecx,0x3
   23740:	83 c1 1b             	add    ecx,0x1b
   23743:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   23745:	61                   	popa
   23746:	c3                   	ret
   23747:	60                   	pusha
   23748:	be 46 36 03 00       	mov    esi,0x33646
   2374d:	bf 00 00 0a 00       	mov    edi,0xa0000
   23752:	2b 3d d0 07 01 00    	sub    edi,DWORD PTR ds:0x107d0
   23758:	81 c7 00 fa 00 00    	add    edi,0xfa00
   2375e:	b9 18 00 00 00       	mov    ecx,0x18
   23763:	c1 e1 03             	shl    ecx,0x3
   23766:	83 c1 1b             	add    ecx,0x1b
   23769:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   2376b:	61                   	popa
   2376c:	c3                   	ret
   2376d:	51                   	push   ecx
   2376e:	56                   	push   esi
   2376f:	57                   	push   edi
   23770:	8b 35 b7 0c 01 00    	mov    esi,DWORD PTR ds:0x10cb7
   23776:	bf 00 00 0a 00       	mov    edi,0xa0000
   2377b:	2b 3d d0 07 01 00    	sub    edi,DWORD PTR ds:0x107d0
   23781:	b9 80 3e 00 00       	mov    ecx,0x3e80
   23786:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   23788:	5f                   	pop    edi
   23789:	5e                   	pop    esi
   2378a:	59                   	pop    ecx
   2378b:	c3                   	ret
   23976:	c7 05 77 06 01 00 d2 	mov    DWORD PTR ds:0x10677,0xd2
   2397d:	00 00 00
   23980:	c3                   	ret
   23981:	83 3d 6b 06 01 00 01 	cmp    DWORD PTR ds:0x1066b,0x1
   23988:	0f 84 6a e9 ff ff    	je     0x222f8
   2398e:	83 3d 73 06 01 00 01 	cmp    DWORD PTR ds:0x10673,0x1
   23995:	74 21                	je     0x239b8
   23997:	c7 05 73 06 01 00 01 	mov    DWORD PTR ds:0x10673,0x1
   2399e:	00 00 00
   239a1:	b0 00                	mov    al,0x0
   239a3:	b9 01 00 00 00       	mov    ecx,0x1
   239a8:	be 5b 00 01 00       	mov    esi,0x1005b
   239ad:	89 35 74 2c 03 00    	mov    DWORD PTR ds:0x32c74,esi
   239b3:	e8 c8 f5 ff ff       	call   0x22f80
   239b8:	e8 38 f6 ff ff       	call   0x22ff5
   239bd:	e8 ab fd ff ff       	call   0x2376d
   239c2:	e4 60                	in     al,0x60
   239c4:	0f ba e0 07          	bt     eax,0x7
   239c8:	72 16                	jb     0x239e0
   239ca:	c7 05 63 06 01 00 01 	mov    DWORD PTR ds:0x10663,0x1
   239d1:	00 00 00
   239d4:	c7 05 67 06 01 00 01 	mov    DWORD PTR ds:0x10667,0x1
   239db:	00 00 00
   239de:	eb 00                	jmp    0x239e0
   239e0:	a1 50 48 02 00       	mov    eax,ds:0x24850
   239e5:	29 05 77 06 01 00    	sub    DWORD PTR ds:0x10677,eax
   239eb:	83 3d 77 06 01 00 00 	cmp    DWORD PTR ds:0x10677,0x0
   239f2:	7f 1e                	jg     0x23a12
   239f4:	c7 05 77 06 01 00 00 	mov    DWORD PTR ds:0x10677,0x0
   239fb:	00 00 00
   239fe:	c7 05 63 06 01 00 01 	mov    DWORD PTR ds:0x10663,0x1
   23a05:	00 00 00
   23a08:	c7 05 67 06 01 00 01 	mov    DWORD PTR ds:0x10667,0x1
   23a0f:	00 00 00
   23a12:	83 3d 67 06 01 00 00 	cmp    DWORD PTR ds:0x10667,0x0
   23a19:	74 3d                	je     0x23a58
   23a1b:	83 3d 6f 06 01 00 02 	cmp    DWORD PTR ds:0x1066f,0x2
   23a22:	74 32                	je     0x23a56
   23a24:	83 3d 6f 06 01 00 01 	cmp    DWORD PTR ds:0x1066f,0x1
   23a2b:	74 14                	je     0x23a41
   23a2d:	c7 05 6f 06 01 00 01 	mov    DWORD PTR ds:0x1066f,0x1
   23a34:	00 00 00
   23a37:	c7 05 55 2c 03 00 02 	mov    DWORD PTR ds:0x32c55,0x2
   23a3e:	00 00 00
   23a41:	83 3d 55 2c 03 00 00 	cmp    DWORD PTR ds:0x32c55,0x0
   23a48:	75 0a                	jne    0x23a54
   23a4a:	c7 05 6f 06 01 00 02 	mov    DWORD PTR ds:0x1066f,0x2
   23a51:	00 00 00
   23a54:	eb 02                	jmp    0x23a58
   23a56:	eb 01                	jmp    0x23a59
   23a58:	c3                   	ret
   23a59:	e8 e9 fc ff ff       	call   0x23747
; BIGI/BIGI.EXE SHA256 6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb base file offset 0x8400
   6baa0:	0f b6 05 14 45 02 00 	movzx  eax,BYTE PTR ds:0x24514
   6baa7:	0f ba e0 07          	bt     eax,0x7
   6baab:	73 22                	jae    0x6bacf
   6baad:	83 3d c8 1c 03 00 01 	cmp    DWORD PTR ds:0x31cc8,0x1
   6bab4:	75 0c                	jne    0x6bac2
   6bab6:	f7 05 d0 1c 03 00 ff 	test   DWORD PTR ds:0x31cd0,0xfff
   6babd:	0f 00 00
   6bac0:	75 0d                	jne    0x6bacf
   6bac2:	66 f7 05 79 13 03 00 	test   WORD PTR ds:0x31379,0xff
   6bac9:	ff 00
   6bacb:	75 02                	jne    0x6bacf
   6bacd:	eb 42                	jmp    0x6bb11
   6bacf:	be 6c b7 07 00       	mov    esi,0x7b76c
   6bad4:	81 c6 c0 00 00 00    	add    esi,0xc0
   6bada:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   6bae1:	b8 00 00 00 00       	mov    eax,0x0
   6bae6:	b9 80 3e 00 00       	mov    ecx,0x3e80
   6baeb:	bf 00 00 0a 00       	mov    edi,0xa0000
   6baf0:	2b 3d 98 04 01 00    	sub    edi,DWORD PTR ds:0x10498
   6baf6:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   6baf8:	b8 00 00 00 00       	mov    eax,0x0
   6bafd:	b9 00 01 00 00       	mov    ecx,0x100
   6bb02:	be 43 00 01 00       	mov    esi,0x10043
   6bb07:	e8 a8 4b f9 ff       	call   0x6b4
   6bb0c:	e9 f2 0a 00 00       	jmp    0x6c603
   6c5f1:	be 6c b7 07 00       	mov    esi,0x7b76c
   6c5f6:	81 c6 c0 00 00 00    	add    esi,0xc0
   6c5fc:	c7 46 0b 00 00 00 00 	mov    DWORD PTR [esi+0xb],0x0
   6c603:	e8 65 f2 ff ff       	call   0x6b86d
   6c608:	c6 05 ed 2c 03 00 01 	mov    BYTE PTR ds:0x32ced,0x1
   6c60f:	c6 05 eb 2c 03 00 00 	mov    BYTE PTR ds:0x32ceb,0x0
   6c616:	c3                   	ret
; WorldRal/LOGO/LOGO.DAT bytes 63304 SHA256 5da3992b8dd44da72d38b25dfb012dca00b08be02920d880ab79d98656e22ad9
; F101 320x53 y=73 VGA SHA256 be592841074104ebf8bf365e5c946c4fffa2d2348b22cb9ae2cb99cd3af9746d
; F301 320x140 y=30 VGA SHA256 1cc65e1d49fc90aef34a8411f84aec6921c0a6b5143e68fa5582073142f5c3f5
; wrf/LOGO/SPLIT.RAW bytes 64800 SHA256 08fe2346926343d1fc311e0433633e510dde8847787a5610a0a6220582c3f140
; S070 320x200 y=0 VGA SHA256 aa6da466ab439bd79e658afa15813c382d2718fa910ea732cc3dcd46b10ae3a0
