; LE+0x306c9 inline text 74 68 65 20 65 6e 64 ff
; CREDITS/CREDITS.EXE sha256 022249c24093a52e9acf5ba41a6f23ec60fa81ca99ffe77d06f3123517eb32f0, file offset 0x5e00, cpu i386
   23e17:	60                   	pusha
   23e18:	83 3d 77 3a 03 00 00 	cmp    DWORD PTR ds:0x33a77,0x0
   23e1f:	0f 84 12 01 00 00    	je     0x23f37
   23e25:	83 3d 77 3a 03 00 01 	cmp    DWORD PTR ds:0x33a77,0x1
   23e2c:	74 0d                	je     0x23e3b
   23e2e:	83 3d 77 3a 03 00 02 	cmp    DWORD PTR ds:0x33a77,0x2
   23e35:	74 79                	je     0x23eb0
   23e37:	90                   	nop
   23e38:	90                   	nop
   23e39:	90                   	nop
   23e3a:	90                   	nop
   23e3b:	83 3d 87 3a 03 00 01 	cmp    DWORD PTR ds:0x33a87,0x1
   23e42:	74 11                	je     0x23e55
   23e44:	c7 05 87 3a 03 00 01 	mov    DWORD PTR ds:0x33a87,0x1
   23e4b:	00 00 00
   23e4e:	c6 05 8c 3a 03 00 3f 	mov    BYTE PTR ds:0x33a8c,0x3f
   23e55:	a0 8c 3a 03 00       	mov    al,ds:0x33a8c
   23e5a:	0f b6 15 8b 3a 03 00 	movzx  edx,BYTE PTR ds:0x33a8b
   23e61:	0f af 15 94 4d 02 00 	imul   edx,DWORD PTR ds:0x24d94
   23e68:	2a c2                	sub    al,dl
   23e6a:	3c 00                	cmp    al,0x0
   23e6c:	7d 16                	jge    0x23e84
   23e6e:	c7 05 77 3a 03 00 00 	mov    DWORD PTR ds:0x33a77,0x0
   23e75:	00 00 00
   23e78:	c7 05 87 3a 03 00 00 	mov    DWORD PTR ds:0x33a87,0x0
   23e7f:	00 00 00
   23e82:	b0 00                	mov    al,0x0
   23e84:	a2 8c 3a 03 00       	mov    ds:0x33a8c,al
   23e89:	8a 25 8c 3a 03 00    	mov    ah,BYTE PTR ds:0x33a8c
   23e8f:	b9 00 03 00 00       	mov    ecx,0x300
   23e94:	8b 35 96 3a 03 00    	mov    esi,DWORD PTR ds:0x33a96
   23e9a:	bf a2 3a 03 00       	mov    edi,0x33aa2
   23e9f:	ac                   	lods   al,BYTE PTR ds:[esi]
   23ea0:	2a c4                	sub    al,ah
   23ea2:	3c 00                	cmp    al,0x0
   23ea4:	7d 02                	jge    0x23ea8
   23ea6:	b0 00                	mov    al,0x0
   23ea8:	aa                   	stos   BYTE PTR es:[edi],al
   23ea9:	e2 f4                	loop   0x23e9f
   23eab:	eb 77                	jmp    0x23f24
   23ead:	90                   	nop
   23eae:	90                   	nop
   23eaf:	90                   	nop
   23eb0:	83 3d 87 3a 03 00 01 	cmp    DWORD PTR ds:0x33a87,0x1
   23eb7:	74 11                	je     0x23eca
   23eb9:	c7 05 87 3a 03 00 01 	mov    DWORD PTR ds:0x33a87,0x1
   23ec0:	00 00 00
   23ec3:	c6 05 8c 3a 03 00 00 	mov    BYTE PTR ds:0x33a8c,0x0
   23eca:	0f b6 05 8c 3a 03 00 	movzx  eax,BYTE PTR ds:0x33a8c
   23ed1:	0f b6 15 8b 3a 03 00 	movzx  edx,BYTE PTR ds:0x33a8b
   23ed8:	0f af 15 94 4d 02 00 	imul   edx,DWORD PTR ds:0x24d94
   23edf:	02 c2                	add    al,dl
   23ee1:	3c 3f                	cmp    al,0x3f
   23ee3:	7e 16                	jle    0x23efb
   23ee5:	c7 05 77 3a 03 00 00 	mov    DWORD PTR ds:0x33a77,0x0
   23eec:	00 00 00
   23eef:	c7 05 87 3a 03 00 00 	mov    DWORD PTR ds:0x33a87,0x0
   23ef6:	00 00 00
   23ef9:	b0 3f                	mov    al,0x3f
   23efb:	a2 8c 3a 03 00       	mov    ds:0x33a8c,al
   23f00:	8a 25 8c 3a 03 00    	mov    ah,BYTE PTR ds:0x33a8c
   23f06:	b9 00 03 00 00       	mov    ecx,0x300
   23f0b:	8b 35 96 3a 03 00    	mov    esi,DWORD PTR ds:0x33a96
   23f11:	bf a2 3a 03 00       	mov    edi,0x33aa2
   23f16:	ac                   	lods   al,BYTE PTR ds:[esi]
   23f17:	2a c4                	sub    al,ah
   23f19:	3c 00                	cmp    al,0x0
   23f1b:	7d 02                	jge    0x23f1f
   23f1d:	b0 00                	mov    al,0x0
   23f1f:	aa                   	stos   BYTE PTR es:[edi],al
   23f20:	e2 f4                	loop   0x23f16
   23f22:	eb 00                	jmp    0x23f24
   23f24:	b0 00                	mov    al,0x0
   23f26:	b9 00 01 00 00       	mov    ecx,0x100
   23f2b:	be a2 3a 03 00       	mov    esi,0x33aa2
   23f30:	e8 6d fe ff ff       	call   0x23da2
   23f35:	eb 00                	jmp    0x23f37
   23f37:	61                   	popa
   23f38:	c3                   	ret
   23f39:	60                   	pusha
   23f3a:	83 3d 7b 3a 03 00 00 	cmp    DWORD PTR ds:0x33a7b,0x0
   23f41:	0f 84 0a 01 00 00    	je     0x24051
   23f47:	83 3d 7b 3a 03 00 01 	cmp    DWORD PTR ds:0x33a7b,0x1
   23f4e:	74 0d                	je     0x23f5d
   23f50:	83 3d 7b 3a 03 00 02 	cmp    DWORD PTR ds:0x33a7b,0x2
   23f57:	74 76                	je     0x23fcf
   23f59:	90                   	nop
   23f5a:	90                   	nop
   23f5b:	90                   	nop
   23f5c:	90                   	nop
   23f5d:	83 3d 87 3a 03 00 01 	cmp    DWORD PTR ds:0x33a87,0x1
   23f64:	74 11                	je     0x23f77
   23f66:	c7 05 87 3a 03 00 01 	mov    DWORD PTR ds:0x33a87,0x1
   23f6d:	00 00 00
   23f70:	c6 05 8c 3a 03 00 3f 	mov    BYTE PTR ds:0x33a8c,0x3f
   23f77:	8a 25 8c 3a 03 00    	mov    ah,BYTE PTR ds:0x33a8c
   23f7d:	80 fc 00             	cmp    ah,0x0
   23f80:	7d 16                	jge    0x23f98
   23f82:	c7 05 7b 3a 03 00 00 	mov    DWORD PTR ds:0x33a7b,0x0
   23f89:	00 00 00
   23f8c:	c7 05 87 3a 03 00 00 	mov    DWORD PTR ds:0x33a87,0x0
   23f93:	00 00 00
   23f96:	b4 00                	mov    ah,0x0
   23f98:	b9 00 03 00 00       	mov    ecx,0x300
   23f9d:	8b 35 96 3a 03 00    	mov    esi,DWORD PTR ds:0x33a96
   23fa3:	bf a2 3a 03 00       	mov    edi,0x33aa2
   23fa8:	ac                   	lods   al,BYTE PTR ds:[esi]
   23fa9:	02 c4                	add    al,ah
   23fab:	3c 3f                	cmp    al,0x3f
   23fad:	7e 02                	jle    0x23fb1
   23faf:	b0 3f                	mov    al,0x3f
   23fb1:	aa                   	stos   BYTE PTR es:[edi],al
   23fb2:	e2 f4                	loop   0x23fa8
   23fb4:	0f b6 15 8b 3a 03 00 	movzx  edx,BYTE PTR ds:0x33a8b
   23fbb:	0f af 15 94 4d 02 00 	imul   edx,DWORD PTR ds:0x24d94
   23fc2:	2a e2                	sub    ah,dl
   23fc4:	88 25 8c 3a 03 00    	mov    BYTE PTR ds:0x33a8c,ah
   23fca:	eb 72                	jmp    0x2403e
   23fcc:	90                   	nop
   23fcd:	90                   	nop
   23fce:	90                   	nop
   23fcf:	83 3d 87 3a 03 00 01 	cmp    DWORD PTR ds:0x33a87,0x1
   23fd6:	74 11                	je     0x23fe9
   23fd8:	c7 05 87 3a 03 00 01 	mov    DWORD PTR ds:0x33a87,0x1
   23fdf:	00 00 00
   23fe2:	c6 05 8c 3a 03 00 00 	mov    BYTE PTR ds:0x33a8c,0x0
   23fe9:	8a 25 8c 3a 03 00    	mov    ah,BYTE PTR ds:0x33a8c
   23fef:	80 fc 3f             	cmp    ah,0x3f
   23ff2:	7e 16                	jle    0x2400a
   23ff4:	c7 05 7b 3a 03 00 00 	mov    DWORD PTR ds:0x33a7b,0x0
   23ffb:	00 00 00
   23ffe:	c7 05 87 3a 03 00 00 	mov    DWORD PTR ds:0x33a87,0x0
   24005:	00 00 00
   24008:	b4 3f                	mov    ah,0x3f
   2400a:	b9 00 03 00 00       	mov    ecx,0x300
   2400f:	8b 35 96 3a 03 00    	mov    esi,DWORD PTR ds:0x33a96
   24015:	bf a2 3a 03 00       	mov    edi,0x33aa2
   2401a:	ac                   	lods   al,BYTE PTR ds:[esi]
   2401b:	02 c4                	add    al,ah
   2401d:	3c 3f                	cmp    al,0x3f
   2401f:	7e 02                	jle    0x24023
   24021:	b0 3f                	mov    al,0x3f
   24023:	aa                   	stos   BYTE PTR es:[edi],al
   24024:	e2 f4                	loop   0x2401a
   24026:	0f b6 15 8b 3a 03 00 	movzx  edx,BYTE PTR ds:0x33a8b
   2402d:	0f af 15 94 4d 02 00 	imul   edx,DWORD PTR ds:0x24d94
   24034:	02 e2                	add    ah,dl
   24036:	88 25 8c 3a 03 00    	mov    BYTE PTR ds:0x33a8c,ah
   2403c:	eb 00                	jmp    0x2403e
   2403e:	b0 00                	mov    al,0x0
   24040:	b9 00 01 00 00       	mov    ecx,0x100
   24045:	be a2 3a 03 00       	mov    esi,0x33aa2
   2404a:	e8 53 fd ff ff       	call   0x23da2
   2404f:	eb 00                	jmp    0x24051
   24051:	61                   	popa
   24052:	c3                   	ret
   24543:	60                   	pusha
   24544:	be 00 00 0a 00       	mov    esi,0xa0000
   24549:	2b 35 12 0d 01 00    	sub    esi,DWORD PTR ds:0x10d12
   2454f:	81 c6 00 fa 00 00    	add    esi,0xfa00
   24555:	bf 68 44 03 00       	mov    edi,0x34468
   2455a:	b9 18 00 00 00       	mov    ecx,0x18
   2455f:	c1 e1 03             	shl    ecx,0x3
   24562:	83 c1 1b             	add    ecx,0x1b
   24565:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   24567:	61                   	popa
   24568:	c3                   	ret
   24569:	60                   	pusha
   2456a:	be 68 44 03 00       	mov    esi,0x34468
   2456f:	bf 00 00 0a 00       	mov    edi,0xa0000
   24574:	2b 3d 12 0d 01 00    	sub    edi,DWORD PTR ds:0x10d12
   2457a:	81 c7 00 fa 00 00    	add    edi,0xfa00
   24580:	b9 18 00 00 00       	mov    ecx,0x18
   24585:	c1 e1 03             	shl    ecx,0x3
   24588:	83 c1 1b             	add    ecx,0x1b
   2458b:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   2458d:	61                   	popa
   2458e:	c3                   	ret
   3033f:	51                   	push   ecx
   30340:	56                   	push   esi
   30341:	57                   	push   edi
   30342:	8b 35 f9 11 01 00    	mov    esi,DWORD PTR ds:0x111f9
   30348:	bf 00 00 0a 00       	mov    edi,0xa0000
   3034d:	2b 3d 12 0d 01 00    	sub    edi,DWORD PTR ds:0x10d12
   30353:	b9 80 3e 00 00       	mov    ecx,0x3e80
   30358:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3035a:	5f                   	pop    edi
   3035b:	5e                   	pop    esi
   3035c:	59                   	pop    ecx
   3035d:	c3                   	ret
   3051b:	b8 84 00 01 00       	mov    eax,0x10084
   30520:	a3 ad 05 01 00       	mov    ds:0x105ad,eax
   30525:	c7 05 6c 00 01 00 00 	mov    DWORD PTR ds:0x1006c,0x0
   3052c:	00 00 00
   3052f:	c7 05 b1 05 01 00 00 	mov    DWORD PTR ds:0x105b1,0x0
   30536:	00 00 00
   30539:	b8 00 0f 00 00       	mov    eax,0xf00
   3053e:	01 05 f9 11 01 00    	add    DWORD PTR ds:0x111f9,eax
   30544:	e8 d5 fe ff ff       	call   0x3041e
   30549:	ba 45 00 01 00       	mov    edx,0x10045
   3054e:	e8 24 08 fd ff       	call   0xd77
   30553:	e8 90 08 fd ff       	call   0xde8
   30558:	8b c8                	mov    ecx,eax
   3055a:	8b 15 41 00 01 00    	mov    edx,DWORD PTR ds:0x10041
   30560:	89 15 59 00 01 00    	mov    DWORD PTR ds:0x10059,edx
   30566:	e8 be 08 fd ff       	call   0xe29
   3056b:	01 05 41 00 01 00    	add    DWORD PTR ds:0x10041,eax
   30571:	e8 60 08 fd ff       	call   0xdd6
   30576:	b9 c0 00 00 00       	mov    ecx,0xc0
   3057b:	8b 35 59 00 01 00    	mov    esi,DWORD PTR ds:0x10059
   30581:	83 c6 20             	add    esi,0x20
   30584:	bf b5 05 01 00       	mov    edi,0x105b5
   30589:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3058b:	be b5 05 01 00       	mov    esi,0x105b5
   30590:	89 35 96 3a 03 00    	mov    DWORD PTR ds:0x33a96,esi
   30596:	e8 25 38 ff ff       	call   0x23dc0
   3059b:	b0 00                	mov    al,0x0
   3059d:	b9 00 01 00 00       	mov    ecx,0x100
   305a2:	be b5 05 01 00       	mov    esi,0x105b5
   305a7:	89 35 96 3a 03 00    	mov    DWORD PTR ds:0x33a96,esi
   305ad:	e8 f0 37 ff ff       	call   0x23da2
   305b2:	e8 24 38 ff ff       	call   0x23ddb
   305b7:	c7 05 77 3a 03 00 01 	mov    DWORD PTR ds:0x33a77,0x1
   305be:	00 00 00
   305c1:	c6 05 8b 3a 03 00 01 	mov    BYTE PTR ds:0x33a8b,0x1
   305c8:	c7 05 b5 0b 01 00 00 	mov    DWORD PTR ds:0x10bb5,0x0
   305cf:	00 00 00
   305d2:	c7 05 b9 0b 01 00 bc 	mov    DWORD PTR ds:0x10bb9,0x2bc
   305d9:	02 00 00
   30654:	e8 be 37 ff ff       	call   0x23e17
   30659:	e8 db 38 ff ff       	call   0x23f39
   3065e:	e8 dc fc ff ff       	call   0x3033f
   30663:	83 3d b5 0b 01 00 02 	cmp    DWORD PTR ds:0x10bb5,0x2
   3066a:	0f 8c e0 00 00 00    	jl     0x30750
   30670:	8b 35 59 00 01 00    	mov    esi,DWORD PTR ds:0x10059
   30676:	81 c6 20 03 00 00    	add    esi,0x320
   3067c:	8b 3d f9 11 01 00    	mov    edi,DWORD PTR ds:0x111f9
   30682:	b9 80 3e 00 00       	mov    ecx,0x3e80
   30687:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   30689:	50                   	push   eax
   3068a:	57                   	push   edi
   3068b:	c7 05 1d 4f 02 00 50 	mov    DWORD PTR ds:0x24f1d,0x28050
   30692:	80 02 00
   30695:	c7 05 21 4f 02 00 10 	mov    DWORD PTR ds:0x24f21,0x10
   3069c:	00 00 00
   3069f:	c7 05 25 4f 02 00 2b 	mov    DWORD PTR ds:0x24f25,0x2b
   306a6:	00 00 00
   306a9:	bf 5c 00 00 00       	mov    edi,0x5c
   306ae:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   306b4:	83 c7 68             	add    edi,0x68
   306b7:	03 3d f9 11 01 00    	add    edi,DWORD PTR ds:0x111f9
   306bd:	b8 c9 06 04 00       	mov    eax,0x406c9
   306c2:	e8 fa 47 fe ff       	call   0x14ec1
   306c7:	eb 08                	jmp    0x306d1
   306d1:	5f                   	pop    edi
   306d2:	58                   	pop    eax
   306d3:	83 3d b5 0b 01 00 03 	cmp    DWORD PTR ds:0x10bb5,0x3
   306da:	0f 8d 08 02 00 00    	jge    0x308e8
   306e0:	a1 b9 0b 01 00       	mov    eax,ds:0x10bb9
   306e5:	2b 05 94 4d 02 00    	sub    eax,DWORD PTR ds:0x24d94
   306eb:	83 f8 00             	cmp    eax,0x0
   306ee:	7f 0f                	jg     0x306ff
   306f0:	c7 05 b5 0b 01 00 03 	mov    DWORD PTR ds:0x10bb5,0x3
   306f7:	00 00 00
   306fa:	b8 00 00 00 00       	mov    eax,0x0
   306ff:	a3 b9 0b 01 00       	mov    ds:0x10bb9,eax
   30704:	83 3d b5 0b 01 00 03 	cmp    DWORD PTR ds:0x10bb5,0x3
   3070b:	7d 3e                	jge    0x3074b
   3070d:	80 3d 93 11 01 00 00 	cmp    BYTE PTR ds:0x11193,0x0
   30714:	75 2b                	jne    0x30741
   30716:	80 3d b0 11 01 00 00 	cmp    BYTE PTR ds:0x111b0,0x0
   3071d:	75 22                	jne    0x30741
   3071f:	83 3d 84 25 03 00 01 	cmp    DWORD PTR ds:0x32584,0x1
   30726:	75 0c                	jne    0x30734
   30728:	f7 05 8c 25 03 00 ff 	test   DWORD PTR ds:0x3258c,0xff
   3072f:	00 00 00
   30732:	75 0d                	jne    0x30741
   30734:	66 f7 05 f5 1b 03 00 	test   WORD PTR ds:0x31bf5,0xf0
   3073b:	f0 00
   3073d:	75 02                	jne    0x30741
   3073f:	eb 0a                	jmp    0x3074b
   30741:	c7 05 b5 0b 01 00 03 	mov    DWORD PTR ds:0x10bb5,0x3
   30748:	00 00 00
   3074b:	e9 98 01 00 00       	jmp    0x308e8
   30750:	8b 35 59 00 01 00    	mov    esi,DWORD PTR ds:0x10059
   30756:	81 c6 20 03 00 00    	add    esi,0x320
   3075c:	8b 3d f9 11 01 00    	mov    edi,DWORD PTR ds:0x111f9
   30762:	b9 80 3e 00 00       	mov    ecx,0x3e80
   30767:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   30769:	8b 3d f9 11 01 00    	mov    edi,DWORD PTR ds:0x111f9
   3076f:	a1 b1 05 01 00       	mov    eax,ds:0x105b1
   30774:	c1 f8 10             	sar    eax,0x10
   30777:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   3077d:	2b f8                	sub    edi,eax
   3077f:	8b 1d ad 05 01 00    	mov    ebx,DWORD PTR ds:0x105ad
   30785:	83 3d b5 0b 01 00 01 	cmp    DWORD PTR ds:0x10bb5,0x1
   3078c:	0f 8d 81 00 00 00    	jge    0x30813
   30792:	80 3d 93 11 01 00 00 	cmp    BYTE PTR ds:0x11193,0x0
   30799:	75 3a                	jne    0x307d5
   3079b:	80 3d b0 11 01 00 00 	cmp    BYTE PTR ds:0x111b0,0x0
   307a2:	75 31                	jne    0x307d5
   307a4:	83 3d 84 25 03 00 01 	cmp    DWORD PTR ds:0x32584,0x1
   307ab:	75 0c                	jne    0x307b9
   307ad:	f7 05 8c 25 03 00 ff 	test   DWORD PTR ds:0x3258c,0xff
   307b4:	00 00 00
   307b7:	75 1c                	jne    0x307d5
   307b9:	66 f7 05 f5 1b 03 00 	test   WORD PTR ds:0x31bf5,0xf0
   307c0:	f0 00
   307c2:	75 11                	jne    0x307d5
   307c4:	81 fb 41 05 01 00    	cmp    ebx,0x10541
   307ca:	75 47                	jne    0x30813
   307cc:	83 3d b5 0b 01 00 00 	cmp    DWORD PTR ds:0x10bb5,0x0
   307d3:	75 3e                	jne    0x30813
   307d5:	c7 05 7b 3a 03 00 02 	mov    DWORD PTR ds:0x33a7b,0x2
   307dc:	00 00 00
   307df:	c6 05 8b 3a 03 00 02 	mov    BYTE PTR ds:0x33a8b,0x2
   307e6:	c7 05 b5 0b 01 00 01 	mov    DWORD PTR ds:0x10bb5,0x1
   307ed:	00 00 00
   307f0:	66 50                	push   ax
   307f2:	66 53                	push   bx
   307f4:	66 51                	push   cx
   307f6:	52                   	push   edx
   307f7:	b0 2c                	mov    al,0x2c
   307f9:	66 bb 54 01          	mov    bx,0x154
   307fd:	66 b9 00 00          	mov    cx,0x0
   30801:	8b 15 9d 52 05 00    	mov    edx,DWORD PTR ds:0x5529d
   30807:	e8 75 b5 01 00       	call   0x4bd81
   3080c:	5a                   	pop    edx
   3080d:	66 59                	pop    cx
   3080f:	66 5b                	pop    bx
   30811:	66 58                	pop    ax
   30813:	b9 12 00 00 00       	mov    ecx,0x12
   30818:	51                   	push   ecx
   30819:	57                   	push   edi
   3081a:	b8 f0 25 00 00       	mov    eax,0x25f0
   3081f:	0f b6 0b             	movzx  ecx,BYTE PTR [ebx]
   30822:	43                   	inc    ebx
   30823:	0f af c1             	imul   eax,ecx
   30826:	05 8f 45 03 00       	add    eax,0x3458f
   3082b:	a3 1d 4f 02 00       	mov    ds:0x24f1d,eax
   30830:	c7 05 21 4f 02 00 08 	mov    DWORD PTR ds:0x24f21,0x8
   30837:	00 00 00
   3083a:	c7 05 25 4f 02 00 63 	mov    DWORD PTR ds:0x24f25,0x63
   30841:	00 00 00
   30844:	8b c3                	mov    eax,ebx
   30846:	50                   	push   eax
   30847:	51                   	push   ecx
   30848:	57                   	push   edi
   30849:	8b f8                	mov    edi,eax
   3084b:	2a c0                	sub    al,al
   3084d:	b9 ff ff 00 00       	mov    ecx,0xffff
   30852:	57                   	push   edi
   30853:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   30855:	5f                   	pop    edi
   30856:	f7 d9                	neg    ecx
   30858:	81 c1 ff ff 00 00    	add    ecx,0xffff
   3085e:	49                   	dec    ecx
   3085f:	03 d9                	add    ebx,ecx
   30861:	43                   	inc    ebx
   30862:	0f af 0d 21 4f 02 00 	imul   ecx,DWORD PTR ds:0x24f21
   30869:	d1 e9                	shr    ecx,1
   3086b:	f7 d9                	neg    ecx
   3086d:	81 c1 a0 00 00 00    	add    ecx,0xa0
   30873:	8b d1                	mov    edx,ecx
   30875:	5f                   	pop    edi
   30876:	59                   	pop    ecx
   30877:	58                   	pop    eax
   30878:	03 fa                	add    edi,edx
   3087a:	60                   	pusha
   3087b:	e8 41 46 fe ff       	call   0x14ec1
   30880:	61                   	popa
   30881:	81 fb ad 05 01 00    	cmp    ebx,0x105ad
   30887:	7c 05                	jl     0x3088e
   30889:	bb 84 00 01 00       	mov    ebx,0x10084
   3088e:	5f                   	pop    edi
   3088f:	81 c7 00 0f 00 00    	add    edi,0xf00
   30895:	59                   	pop    ecx
   30896:	e2 02                	loop   0x3089a
   30898:	eb 05                	jmp    0x3089f
   3089a:	e9 79 ff ff ff       	jmp    0x30818
   3089f:	bb 00 40 00 00       	mov    ebx,0x4000
   308a4:	0f af 1d 94 4d 02 00 	imul   ebx,DWORD PTR ds:0x24d94
   308ab:	03 1d b1 05 01 00    	add    ebx,DWORD PTR ds:0x105b1
   308b1:	81 fb 00 00 0c 00    	cmp    ebx,0xc0000
   308b7:	7c 29                	jl     0x308e2
   308b9:	81 eb 00 00 0c 00    	sub    ebx,0xc0000
   308bf:	2a c0                	sub    al,al
   308c1:	b9 00 01 00 00       	mov    ecx,0x100
   308c6:	8b 3d ad 05 01 00    	mov    edi,DWORD PTR ds:0x105ad
   308cc:	47                   	inc    edi
   308cd:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   308cf:	81 ff ad 05 01 00    	cmp    edi,0x105ad
   308d5:	7c 05                	jl     0x308dc
   308d7:	bf 84 00 01 00       	mov    edi,0x10084
   308dc:	89 3d ad 05 01 00    	mov    DWORD PTR ds:0x105ad,edi
   308e2:	89 1d b1 05 01 00    	mov    DWORD PTR ds:0x105b1,ebx
   308e8:	83 3d b5 0b 01 00 01 	cmp    DWORD PTR ds:0x10bb5,0x1
   308ef:	75 5c                	jne    0x3094d
   308f1:	83 3d 7b 3a 03 00 00 	cmp    DWORD PTR ds:0x33a7b,0x0
   308f8:	75 53                	jne    0x3094d
   308fa:	c7 05 7b 3a 03 00 01 	mov    DWORD PTR ds:0x33a7b,0x1
   30901:	00 00 00
   30904:	c6 05 8b 3a 03 00 02 	mov    BYTE PTR ds:0x33a8b,0x2
   3090b:	c7 05 b5 0b 01 00 02 	mov    DWORD PTR ds:0x10bb5,0x2
   30912:	00 00 00
   30915:	be b5 05 01 00       	mov    esi,0x105b5
   3091a:	b9 20 00 00 00       	mov    ecx,0x20
   3091f:	b8 00 00 00 00       	mov    eax,0x0
   30924:	0f b6 16             	movzx  edx,BYTE PTR [esi]
   30927:	03 c2                	add    eax,edx
   30929:	0f b6 56 01          	movzx  edx,BYTE PTR [esi+0x1]
   3092d:	03 c2                	add    eax,edx
   3092f:	0f b6 56 02          	movzx  edx,BYTE PTR [esi+0x2]
   30933:	03 c2                	add    eax,edx
   30935:	bb 03 00 00 00       	mov    ebx,0x3
   3093a:	2b d2                	sub    edx,edx
   3093c:	f7 f3                	div    ebx
   3093e:	88 06                	mov    BYTE PTR [esi],al
   30940:	88 46 01             	mov    BYTE PTR [esi+0x1],al
   30943:	88 46 02             	mov    BYTE PTR [esi+0x2],al
   30946:	83 c6 03             	add    esi,0x3
   30949:	e2 d4                	loop   0x3091f
   3094b:	eb 43                	jmp    0x30990
   3094d:	83 3d b5 0b 01 00 03 	cmp    DWORD PTR ds:0x10bb5,0x3
   30954:	75 26                	jne    0x3097c
   30956:	83 3d 7b 3a 03 00 00 	cmp    DWORD PTR ds:0x33a7b,0x0
   3095d:	75 1d                	jne    0x3097c
   3095f:	c7 05 77 3a 03 00 02 	mov    DWORD PTR ds:0x33a77,0x2
   30966:	00 00 00
   30969:	c6 05 8b 3a 03 00 01 	mov    BYTE PTR ds:0x33a8b,0x1
   30970:	c7 05 b5 0b 01 00 04 	mov    DWORD PTR ds:0x10bb5,0x4
   30977:	00 00 00
   3097a:	eb 14                	jmp    0x30990
   3097c:	83 3d b5 0b 01 00 04 	cmp    DWORD PTR ds:0x10bb5,0x4
   30983:	75 0b                	jne    0x30990
   30985:	83 3d 77 3a 03 00 00 	cmp    DWORD PTR ds:0x33a77,0x0
   3098c:	75 02                	jne    0x30990
   3098e:	eb 01                	jmp    0x30991
   30990:	c3                   	ret
   30991:	e8 d3 3b ff ff       	call   0x24569
   30996:	c6 05 22 2f 03 00 01 	mov    BYTE PTR ds:0x32f22,0x1
   3099d:	c6 05 20 2f 03 00 00 	mov    BYTE PTR ds:0x32f20,0x0
   309a4:	c3                   	ret
; RALLY.EXE sha256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b, file offset 0x200, cpu i8086
     e55:	66 60                	pushad
     e57:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     e5b:	e8 16 fb             	call   0x974
     e5e:	e8 be fa             	call   0x91f
     e61:	ba 70 05             	mov    dx,0x570
     e64:	e8 84 fb             	call   0x9eb
     e67:	e8 93 fa             	call   0x8fd
     e6a:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     e6f:	66 61                	popad
     e71:	c3                   	ret
