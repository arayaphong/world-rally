; RALLY.EXE e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b file +0x200
     cbe:	66 60                	pushad
     cc0:	80 3e fb 08 00       	cmp    BYTE PTR ds:0x8fb,0x0
     cc5:	0f 84 23 01          	je     0xdec
     dec:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     df0:	e8 81 fb             	call   0x974
     df3:	e8 29 fb             	call   0x91f
     df6:	ba 65 05             	mov    dx,0x565
     df9:	e8 ef fb             	call   0x9eb
     dfc:	e8 fe fa             	call   0x8fd
     dff:	80 3e fb 08 00       	cmp    BYTE PTR ds:0x8fb,0x0
     e04:	75 44                	jne    0xe4a
     e06:	90                   	nop
     e07:	90                   	nop
     e08:	be 10 06             	mov    si,0x610
     e0b:	81 c6 c0 00          	add    si,0xc0
     e0f:	66 83 7c 0b 00       	cmp    DWORD PTR [si+0xb],0x0
     e14:	75 0a                	jne    0xe20
     e16:	90                   	nop
     e17:	90                   	nop
     e18:	c6 06 f1 04 04       	mov    BYTE PTR ds:0x4f1,0x4
     e1d:	eb 33                	jmp    0xe52
     e1f:	90                   	nop
     e20:	66 83 7c 0b 01       	cmp    DWORD PTR [si+0xb],0x1
     e25:	75 12                	jne    0xe39
     e27:	90                   	nop
     e28:	90                   	nop
     e29:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     e30:	00
     e31:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     e36:	eb 1a                	jmp    0xe52
     e38:	90                   	nop
     e39:	66 83 7c 0b 02       	cmp    DWORD PTR [si+0xb],0x2
     e3e:	75 0a                	jne    0xe4a
     e40:	90                   	nop
     e41:	90                   	nop
     e42:	c6 06 f1 04 07       	mov    BYTE PTR ds:0x4f1,0x7
     e47:	eb 09                	jmp    0xe52
     e49:	90                   	nop
     e4a:	c6 06 f1 04 ff       	mov    BYTE PTR ds:0x4f1,0xff
     e4f:	eb 01                	jmp    0xe52
     e51:	90                   	nop
     e52:	66 61                	popad
     e54:	c3                   	ret
; GO/GOV.EXE 02afe34090944bc49358f0ff0342570ed6b0c39738de940d7fa2d9f8a65e7e77 file +0x9600
   23370:	60                   	pusha
   23371:	be 00 00 0a 00       	mov    esi,0xa0000
   23376:	2b 35 be 04 01 00    	sub    esi,DWORD PTR ds:0x104be
   2337c:	81 c6 00 fa 00 00    	add    esi,0xfa00
   23382:	bf 95 32 03 00       	mov    edi,0x33295
   23387:	b9 18 00 00 00       	mov    ecx,0x18
   2338c:	c1 e1 03             	shl    ecx,0x3
   2338f:	83 c1 1b             	add    ecx,0x1b
   23392:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   23394:	61                   	popa
   23395:	c3                   	ret
   23396:	60                   	pusha
   23397:	be 95 32 03 00       	mov    esi,0x33295
   2339c:	bf 00 00 0a 00       	mov    edi,0xa0000
   233a1:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   233a7:	81 c7 00 fa 00 00    	add    edi,0xfa00
   233ad:	b9 18 00 00 00       	mov    ecx,0x18
   233b2:	c1 e1 03             	shl    ecx,0x3
   233b5:	83 c1 1b             	add    ecx,0x1b
   233b8:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   233ba:	61                   	popa
   233bb:	c3                   	ret
   34fbf:	bb 95 32 03 00       	mov    ebx,0x33295
   34fc4:	8b 3d 00 00 01 00    	mov    edi,DWORD PTR ds:0x10000
   34fca:	89 3d 59 4d 03 00    	mov    DWORD PTR ds:0x34d59,edi
   34fd0:	81 05 00 00 01 00 00 	add    DWORD PTR ds:0x10000,0xfa00
   34fd7:	fa 00 00
   34fda:	b9 80 3e 00 00       	mov    ecx,0x3e80
   34fdf:	2b c0                	sub    eax,eax
   34fe1:	57                   	push   edi
   34fe2:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   34fe4:	5f                   	pop    edi
   34fe5:	bd 00 00 00 00       	mov    ebp,0x0
   34fea:	57                   	push   edi
   34feb:	8b 03                	mov    eax,DWORD PTR [ebx]
   34fed:	8b 34 85 29 4e 04 00 	mov    esi,DWORD PTR [eax*4+0x44e29]
   34ff4:	81 c6 20 03 00 00    	add    esi,0x320
   34ffa:	3e 8b 0c ad 69 4e 04 	mov    ecx,DWORD PTR ds:[ebp*4+0x44e69]
   35001:	00
   35002:	69 c9 40 01 00 00    	imul   ecx,ecx,0x140
   35008:	03 f9                	add    edi,ecx
   3500a:	3e 8b 0c ad 49 4e 04 	mov    ecx,DWORD PTR ds:[ebp*4+0x44e49]
   35011:	00
   35012:	03 f9                	add    edi,ecx
   35014:	57                   	push   edi
   35015:	ba 20 00 00 00       	mov    edx,0x20
   3501a:	57                   	push   edi
   3501b:	b9 20 00 00 00       	mov    ecx,0x20
   35020:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   35022:	5f                   	pop    edi
   35023:	81 c7 40 01 00 00    	add    edi,0x140
   35029:	4a                   	dec    edx
   3502a:	75 ee                	jne    0x3501a
   3502c:	5f                   	pop    edi
   3502d:	60                   	pusha
   3502e:	c7 05 c9 46 02 00 78 	mov    DWORD PTR ds:0x246c9,0x2bc78
   35035:	bc 02 00
   35038:	c7 05 cd 46 02 00 20 	mov    DWORD PTR ds:0x246cd,0x20
   3503f:	00 00 00
   35042:	c7 05 d1 46 02 00 16 	mov    DWORD PTR ds:0x246d1,0x16
   35049:	00 00 00
   3504c:	8b c5                	mov    eax,ebp
   3504e:	bb 01 00 00 00       	mov    ebx,0x1
   35053:	83 ef 20             	sub    edi,0x20
   35056:	e8 8a f5 fd ff       	call   0x145e5
   3505b:	61                   	popa
   3505c:	60                   	pusha
   3505d:	8b 4b 08             	mov    ecx,DWORD PTR [ebx+0x8]
   35060:	2b d2                	sub    edx,edx
   35062:	83 c7 28             	add    edi,0x28
   35065:	83 f9 00             	cmp    ecx,0x0
   35068:	7e 54                	jle    0x350be
   3506a:	49                   	dec    ecx
   3506b:	50                   	push   eax
   3506c:	a1 b3 4e 04 00       	mov    eax,ds:0x44eb3
   35071:	6b c0 06             	imul   eax,eax,0x6
   35074:	3b d0                	cmp    edx,eax
   35076:	75 0f                	jne    0x35087
   35078:	a1 b3 4e 04 00       	mov    eax,ds:0x44eb3
   3507d:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   35083:	03 f8                	add    edi,eax
   35085:	2b d2                	sub    edx,edx
   35087:	58                   	pop    eax
   35088:	03 fa                	add    edi,edx
   3508a:	8b 35 ab 4e 04 00    	mov    esi,DWORD PTR ds:0x44eab
   35090:	81 c6 20 03 00 00    	add    esi,0x320
   35096:	51                   	push   ecx
   35097:	57                   	push   edi
   35098:	8b 0d bb 4e 04 00    	mov    ecx,DWORD PTR ds:0x44ebb
   3509e:	51                   	push   ecx
   3509f:	57                   	push   edi
   350a0:	8b 0d b3 4e 04 00    	mov    ecx,DWORD PTR ds:0x44eb3
   350a6:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   350a8:	5f                   	pop    edi
   350a9:	81 c7 40 01 00 00    	add    edi,0x140
   350af:	59                   	pop    ecx
   350b0:	e2 ec                	loop   0x3509e
   350b2:	5f                   	pop    edi
   350b3:	59                   	pop    ecx
   350b4:	2b fa                	sub    edi,edx
   350b6:	03 15 b3 4e 04 00    	add    edx,DWORD PTR ds:0x44eb3
   350bc:	eb a7                	jmp    0x35065
   350be:	83 7b 10 00          	cmp    DWORD PTR [ebx+0x10],0x0
   350c2:	0f 84 85 00 00 00    	je     0x3514d
   350c8:	83 fd 00             	cmp    ebp,0x0
   350cb:	75 07                	jne    0x350d4
   350cd:	b9 03 00 00 00       	mov    ecx,0x3
   350d2:	eb 1d                	jmp    0x350f1
   350d4:	83 fd 01             	cmp    ebp,0x1
   350d7:	75 07                	jne    0x350e0
   350d9:	b9 02 00 00 00       	mov    ecx,0x2
   350de:	eb 11                	jmp    0x350f1
   350e0:	83 fd 02             	cmp    ebp,0x2
   350e3:	75 07                	jne    0x350ec
   350e5:	b9 01 00 00 00       	mov    ecx,0x1
   350ea:	eb 05                	jmp    0x350f1
   350ec:	b9 00 00 00 00       	mov    ecx,0x0
   350f1:	01 4b 08             	add    DWORD PTR [ebx+0x8],ecx
   350f4:	83 f9 00             	cmp    ecx,0x0
   350f7:	7e 54                	jle    0x3514d
   350f9:	49                   	dec    ecx
   350fa:	50                   	push   eax
   350fb:	a1 b7 4e 04 00       	mov    eax,ds:0x44eb7
   35100:	6b c0 06             	imul   eax,eax,0x6
   35103:	3b d0                	cmp    edx,eax
   35105:	75 0f                	jne    0x35116
   35107:	a1 b7 4e 04 00       	mov    eax,ds:0x44eb7
   3510c:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   35112:	03 f8                	add    edi,eax
   35114:	2b d2                	sub    edx,edx
   35116:	58                   	pop    eax
   35117:	03 fa                	add    edi,edx
   35119:	8b 35 af 4e 04 00    	mov    esi,DWORD PTR ds:0x44eaf
   3511f:	81 c6 20 03 00 00    	add    esi,0x320
   35125:	51                   	push   ecx
   35126:	57                   	push   edi
   35127:	8b 0d bf 4e 04 00    	mov    ecx,DWORD PTR ds:0x44ebf
   3512d:	51                   	push   ecx
   3512e:	57                   	push   edi
   3512f:	8b 0d b7 4e 04 00    	mov    ecx,DWORD PTR ds:0x44eb7
   35135:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   35137:	5f                   	pop    edi
   35138:	81 c7 40 01 00 00    	add    edi,0x140
   3513e:	59                   	pop    ecx
   3513f:	e2 ec                	loop   0x3512d
   35141:	5f                   	pop    edi
   35142:	59                   	pop    ecx
   35143:	2b fa                	sub    edi,edx
   35145:	03 15 b7 4e 04 00    	add    edx,DWORD PTR ds:0x44eb7
   3514b:	eb a7                	jmp    0x350f4
   35314:	60                   	pusha
   35315:	be 95 32 03 00       	mov    esi,0x33295
   3531a:	bf 54 52 04 00       	mov    edi,0x45254
   3531f:	b9 30 00 00 00       	mov    ecx,0x30
   35324:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   35326:	be 54 52 04 00       	mov    esi,0x45254
   3532b:	8b fe                	mov    edi,esi
   3532d:	83 c7 18             	add    edi,0x18
   35330:	ba 00 00 00 00       	mov    edx,0x0
   35335:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   35338:	3b 47 08             	cmp    eax,DWORD PTR [edi+0x8]
   3533b:	7f 3f                	jg     0x3537c
   3533d:	7c 09                	jl     0x35348
   3533f:	8b 47 04             	mov    eax,DWORD PTR [edi+0x4]
   35342:	0f ba e0 00          	bt     eax,0x0
   35346:	73 34                	jae    0x3537c
   35348:	ba 01 00 00 00       	mov    edx,0x1
   3534d:	56                   	push   esi
   3534e:	57                   	push   edi
   3534f:	bf 3c 52 04 00       	mov    edi,0x4523c
   35354:	b9 18 00 00 00       	mov    ecx,0x18
   35359:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3535b:	5f                   	pop    edi
   3535c:	5e                   	pop    esi
   3535d:	56                   	push   esi
   3535e:	57                   	push   edi
   3535f:	87 f7                	xchg   edi,esi
   35361:	b9 18 00 00 00       	mov    ecx,0x18
   35366:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   35368:	5f                   	pop    edi
   35369:	5e                   	pop    esi
   3536a:	56                   	push   esi
   3536b:	57                   	push   edi
   3536c:	be 3c 52 04 00       	mov    esi,0x4523c
   35371:	b9 18 00 00 00       	mov    ecx,0x18
   35376:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   35378:	5f                   	pop    edi
   35379:	5e                   	pop    esi
   3537a:	eb 00                	jmp    0x3537c
   3537c:	83 c6 18             	add    esi,0x18
   3537f:	83 c7 18             	add    edi,0x18
   35382:	81 ff 14 53 04 00    	cmp    edi,0x45314
   35388:	7c ab                	jl     0x35335
   3538a:	83 fa 01             	cmp    edx,0x1
   3538d:	74 97                	je     0x35326
   3538f:	bb 54 52 04 00       	mov    ebx,0x45254
   3576d:	60                   	pusha
   3576e:	c7 05 67 21 03 00 10 	mov    DWORD PTR ds:0x32167,0x10
   35775:	00 00 00
   35778:	c7 05 81 4d 04 00 00 	mov    DWORD PTR ds:0x44d81,0x10000
   3577f:	00 01 00
   35782:	c7 05 7d 4d 04 00 00 	mov    DWORD PTR ds:0x44d7d,0x0
   35789:	00 00 00
   3578c:	b0 00                	mov    al,0x0
   3578e:	b9 00 01 00 00       	mov    ecx,0x100
   35793:	be 5d 4d 03 00       	mov    esi,0x34d5d
   35798:	e8 3d af fc ff       	call   0x6da
   3579d:	b0 00                	mov    al,0x0
   3579f:	b9 00 01 00 00       	mov    ecx,0x100
   357a4:	be 5d 4d 03 00       	mov    esi,0x34d5d
   357a9:	89 35 2a fd 05 00    	mov    DWORD PTR ds:0x5fd2a,esi
   357af:	e8 82 a8 01 00       	call   0x50036
   357b4:	e8 b6 a8 01 00       	call   0x5006f
   357b9:	c7 05 0b fd 05 00 01 	mov    DWORD PTR ds:0x5fd0b,0x1
   357c0:	00 00 00
   357c3:	c6 05 1f fd 05 00 08 	mov    BYTE PTR ds:0x5fd1f,0x8
   357ca:	c7 05 c3 4e 04 00 00 	mov    DWORD PTR ds:0x44ec3,0x0
   357d1:	00 00 00
   357d4:	c7 05 c7 4e 04 00 0a 	mov    DWORD PTR ds:0x44ec7,0xa
   357db:	00 00 00
   357de:	c7 05 cb 4e 04 00 0a 	mov    DWORD PTR ds:0x44ecb,0xa
   357e5:	00 00 00
   357e8:	c7 05 71 56 04 00 00 	mov    DWORD PTR ds:0x45671,0x0
   357ef:	00 00 00
   357f2:	c7 05 69 56 04 00 14 	mov    DWORD PTR ds:0x45669,0x14
   357f9:	00 00 00
   357fc:	c7 05 6d 56 04 00 14 	mov    DWORD PTR ds:0x4566d,0x14
   35803:	00 00 00
   35806:	be 95 32 03 00       	mov    esi,0x33295
   3580b:	2b c9                	sub    ecx,ecx
   3580d:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   35810:	0f ba e0 00          	bt     eax,0x0
   35814:	72 06                	jb     0x3581c
   35816:	83 c6 18             	add    esi,0x18
   35819:	41                   	inc    ecx
   3581a:	eb f1                	jmp    0x3580d
   3581c:	89 0d cf 4e 04 00    	mov    DWORD PTR ds:0x44ecf,ecx
   35822:	c7 05 15 5b 04 00 00 	mov    DWORD PTR ds:0x45b15,0x0
   35829:	00 00 00
   3582c:	c7 05 e7 4e 04 00 ea 	mov    DWORD PTR ds:0x44ee7,0x1ea
   35833:	01 00 00
   35836:	c7 05 eb 4e 04 00 00 	mov    DWORD PTR ds:0x44eeb,0x0
   3583d:	00 00 00
   35840:	b8 d7 4e 04 00       	mov    eax,0x44ed7
   35845:	a3 d3 4e 04 00       	mov    ds:0x44ed3,eax
   3584a:	61                   	popa
   3584b:	c3                   	ret
   3584c:	60                   	pusha
   3584d:	c7 05 67 21 03 00 10 	mov    DWORD PTR ds:0x32167,0x10
   35854:	00 00 00
   35857:	e8 b8 fa ff ff       	call   0x35314
   3585c:	e8 2e fc ff ff       	call   0x3548f
   35861:	be 5d 4d 03 00       	mov    esi,0x34d5d
   35866:	89 35 2a fd 05 00    	mov    DWORD PTR ds:0x5fd2a,esi
   3586c:	c6 86 dc 02 00 00 00 	mov    BYTE PTR [esi+0x2dc],0x0
   35873:	c6 86 dd 02 00 00 00 	mov    BYTE PTR [esi+0x2dd],0x0
   3587a:	c6 86 de 02 00 00 00 	mov    BYTE PTR [esi+0x2de],0x0
   35881:	c6 86 df 02 00 00 3f 	mov    BYTE PTR [esi+0x2df],0x3f
   35888:	c6 86 e0 02 00 00 00 	mov    BYTE PTR [esi+0x2e0],0x0
   3588f:	c6 86 e1 02 00 00 00 	mov    BYTE PTR [esi+0x2e1],0x0
   35896:	c6 86 f1 02 00 00 3f 	mov    BYTE PTR [esi+0x2f1],0x3f
   3589d:	c6 86 f2 02 00 00 3f 	mov    BYTE PTR [esi+0x2f2],0x3f
   358a4:	c6 86 f3 02 00 00 3f 	mov    BYTE PTR [esi+0x2f3],0x3f
   358ab:	c6 86 f3 00 00 00 14 	mov    BYTE PTR [esi+0xf3],0x14
   358b2:	c6 86 f4 00 00 00 1c 	mov    BYTE PTR [esi+0xf4],0x1c
   358b9:	c6 86 f5 00 00 00 1c 	mov    BYTE PTR [esi+0xf5],0x1c
   358c0:	c6 86 f6 00 00 00 1e 	mov    BYTE PTR [esi+0xf6],0x1e
   358c7:	c6 86 f7 00 00 00 26 	mov    BYTE PTR [esi+0xf7],0x26
   358ce:	c6 86 f8 00 00 00 26 	mov    BYTE PTR [esi+0xf8],0x26
   358d5:	c6 86 f9 00 00 00 28 	mov    BYTE PTR [esi+0xf9],0x28
   358dc:	c6 86 fa 00 00 00 30 	mov    BYTE PTR [esi+0xfa],0x30
   358e3:	c6 86 fb 00 00 00 30 	mov    BYTE PTR [esi+0xfb],0x30
   358ea:	c7 05 81 4d 04 00 00 	mov    DWORD PTR ds:0x44d81,0x10000
   358f1:	00 01 00
   358f4:	c7 05 7d 4d 04 00 00 	mov    DWORD PTR ds:0x44d7d,0x0
   358fb:	00 00 00
   358fe:	b0 00                	mov    al,0x0
   35900:	b9 00 01 00 00       	mov    ecx,0x100
   35905:	be 5d 4d 03 00       	mov    esi,0x34d5d
   3590a:	e8 cb ad fc ff       	call   0x6da
   3590f:	b0 00                	mov    al,0x0
   35911:	b9 00 01 00 00       	mov    ecx,0x100
   35916:	be 5d 4d 03 00       	mov    esi,0x34d5d
   3591b:	89 35 2a fd 05 00    	mov    DWORD PTR ds:0x5fd2a,esi
   35921:	e8 10 a7 01 00       	call   0x50036
   35926:	e8 44 a7 01 00       	call   0x5006f
   3592b:	c7 05 0b fd 05 00 01 	mov    DWORD PTR ds:0x5fd0b,0x1
   35932:	00 00 00
   35935:	c6 05 1f fd 05 00 08 	mov    BYTE PTR ds:0x5fd1f,0x8
   3593c:	c7 05 c3 4e 04 00 00 	mov    DWORD PTR ds:0x44ec3,0x0
   35943:	00 00 00
   35946:	c7 05 c7 4e 04 00 0a 	mov    DWORD PTR ds:0x44ec7,0xa
   3594d:	00 00 00
   35950:	c7 05 cb 4e 04 00 0a 	mov    DWORD PTR ds:0x44ecb,0xa
   35957:	00 00 00
   3595a:	be 54 52 04 00       	mov    esi,0x45254
   3595f:	2b c9                	sub    ecx,ecx
   35961:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   35964:	0f ba e0 00          	bt     eax,0x0
   35968:	72 06                	jb     0x35970
   3596a:	83 c6 18             	add    esi,0x18
   3596d:	41                   	inc    ecx
   3596e:	eb f1                	jmp    0x35961
   35970:	89 0d cf 4e 04 00    	mov    DWORD PTR ds:0x44ecf,ecx
   35976:	c7 05 15 5b 04 00 00 	mov    DWORD PTR ds:0x45b15,0x0
   3597d:	00 00 00
   35980:	c7 05 e7 4e 04 00 ea 	mov    DWORD PTR ds:0x44ee7,0x1ea
   35987:	01 00 00
   3598a:	c7 05 eb 4e 04 00 00 	mov    DWORD PTR ds:0x44eeb,0x0
   35991:	00 00 00
   35994:	b8 dc 4e 04 00       	mov    eax,0x44edc
   35999:	a3 d3 4e 04 00       	mov    ds:0x44ed3,eax
   3599e:	61                   	popa
   3599f:	c3                   	ret
   35a83:	a1 40 45 02 00       	mov    eax,ds:0x24540
   35a88:	29 05 e7 4e 04 00    	sub    DWORD PTR ds:0x44ee7,eax
   35a8e:	83 3d e7 4e 04 00 00 	cmp    DWORD PTR ds:0x44ee7,0x0
   35a95:	7e 48                	jle    0x35adf
   35a97:	80 3d 3f 09 01 00 00 	cmp    BYTE PTR ds:0x1093f,0x0
   35a9e:	75 3f                	jne    0x35adf
   35aa0:	80 3d 5c 09 01 00 00 	cmp    BYTE PTR ds:0x1095c,0x0
   35aa7:	75 36                	jne    0x35adf
   35aa9:	83 3d 30 1d 03 00 01 	cmp    DWORD PTR ds:0x31d30,0x1
   35ab0:	75 0c                	jne    0x35abe
   35ab2:	f7 05 38 1d 03 00 ff 	test   DWORD PTR ds:0x31d38,0xff
   35ab9:	00 00 00
   35abc:	75 21                	jne    0x35adf
   35abe:	66 f7 05 a1 13 03 00 	test   WORD PTR ds:0x313a1,0xf0
   35ac5:	f0 00
   35ac7:	75 16                	jne    0x35adf
   35ac9:	c7 05 20 03 01 00 00 	mov    DWORD PTR ds:0x10320,0x0
   35ad0:	00 00 00
   35ad3:	c7 05 15 5b 04 00 00 	mov    DWORD PTR ds:0x45b15,0x0
   35ada:	00 00 00
   35add:	eb 30                	jmp    0x35b0f
   35adf:	83 3d 20 03 01 00 01 	cmp    DWORD PTR ds:0x10320,0x1
   35ae6:	74 27                	je     0x35b0f
   35ae8:	c7 05 20 03 01 00 01 	mov    DWORD PTR ds:0x10320,0x1
   35aef:	00 00 00
   35af2:	c7 05 15 5b 04 00 01 	mov    DWORD PTR ds:0x45b15,0x1
   35af9:	00 00 00
   35afc:	c7 05 0b fd 05 00 02 	mov    DWORD PTR ds:0x5fd0b,0x2
   35b03:	00 00 00
   35b06:	c6 05 1f fd 05 00 08 	mov    BYTE PTR ds:0x5fd1f,0x8
   35b0d:	eb 00                	jmp    0x35b0f
   35b0f:	61                   	popa
   35b10:	f8                   	clc
   35b11:	c3                   	ret
   35b12:	61                   	popa
   35b13:	f9                   	stc
   35b14:	c3                   	ret
   362f2:	83 3d 66 63 04 00 01 	cmp    DWORD PTR ds:0x46366,0x1
   362f9:	75 0b                	jne    0x36306
   362fb:	83 3d 0b fd 05 00 00 	cmp    DWORD PTR ds:0x5fd0b,0x0
   36302:	74 5f                	je     0x36363
   36304:	eb 5a                	jmp    0x36360
   36306:	a1 40 45 02 00       	mov    eax,ds:0x24540
   3630b:	29 05 76 5e 04 00    	sub    DWORD PTR ds:0x45e76,eax
   36311:	83 3d 76 5e 04 00 00 	cmp    DWORD PTR ds:0x45e76,0x0
   36318:	7e 16                	jle    0x36330
   3631a:	c7 05 20 03 01 00 00 	mov    DWORD PTR ds:0x10320,0x0
   36321:	00 00 00
   36324:	c7 05 66 63 04 00 00 	mov    DWORD PTR ds:0x46366,0x0
   3632b:	00 00 00
   3632e:	eb 30                	jmp    0x36360
   36330:	83 3d 20 03 01 00 01 	cmp    DWORD PTR ds:0x10320,0x1
   36337:	74 27                	je     0x36360
   36339:	c7 05 20 03 01 00 01 	mov    DWORD PTR ds:0x10320,0x1
   36340:	00 00 00
   36343:	c7 05 66 63 04 00 01 	mov    DWORD PTR ds:0x46366,0x1
   3634a:	00 00 00
   3634d:	c7 05 0b fd 05 00 02 	mov    DWORD PTR ds:0x5fd0b,0x2
   36354:	00 00 00
   36357:	c6 05 1f fd 05 00 08 	mov    BYTE PTR ds:0x5fd1f,0x8
   3635e:	eb 00                	jmp    0x36360
   36360:	61                   	popa
   36361:	f8                   	clc
   36362:	c3                   	ret
   36363:	61                   	popa
   36364:	f9                   	stc
   3a552:	be 95 32 03 00       	mov    esi,0x33295
   3a557:	81 c6 c0 00 00 00    	add    esi,0xc0
   3a55d:	8b 46 03             	mov    eax,DWORD PTR [esi+0x3]
   3a560:	f7 d0                	not    eax
   3a562:	a3 72 63 04 00       	mov    ds:0x46372,eax
   3a567:	c7 05 7f 63 04 00 00 	mov    DWORD PTR ds:0x4637f,0x0
   3a56e:	00 00 00
   3a571:	c7 05 77 63 04 00 00 	mov    DWORD PTR ds:0x46377,0x0
   3a578:	00 00 00
   3a57b:	c7 05 7b 63 04 00 46 	mov    DWORD PTR ds:0x4637b,0x46
   3a582:	00 00 00
   3a585:	61                   	popa
   3a586:	c3                   	ret
   3a587:	60                   	pusha
   3a588:	83 3d 87 67 04 00 09 	cmp    DWORD PTR ds:0x46787,0x9
   3a58f:	74 55                	je     0x3a5e6
   3a591:	b9 00 00 00 00       	mov    ecx,0x0
   3a596:	83 3c 8d f1 7b 04 00 	cmp    DWORD PTR [ecx*4+0x47bf1],0x0
   3a59d:	00
   3a59e:	75 40                	jne    0x3a5e0
   3a5a0:	83 3c 8d 19 7c 04 00 	cmp    DWORD PTR [ecx*4+0x47c19],0x1
   3a5a7:	01
   3a5a8:	74 36                	je     0x3a5e0
   3a5aa:	8b 04 8d 69 7c 04 00 	mov    eax,DWORD PTR [ecx*4+0x47c69]
   3a5b1:	2b 05 40 45 02 00    	sub    eax,DWORD PTR ds:0x24540
   3a5b7:	83 f8 00             	cmp    eax,0x0
   3a5ba:	7f 1d                	jg     0x3a5d9
   3a5bc:	8b 04 8d 41 7c 04 00 	mov    eax,DWORD PTR [ecx*4+0x47c41]
   3a5c3:	c7 04 8d f1 7b 04 00 	mov    DWORD PTR [ecx*4+0x47bf1],0x1
   3a5ca:	01 00 00 00
   3a5ce:	c7 04 8d 19 7c 04 00 	mov    DWORD PTR [ecx*4+0x47c19],0x1
   3a5d5:	01 00 00 00
   3a5d9:	89 04 8d 69 7c 04 00 	mov    DWORD PTR [ecx*4+0x47c69],eax
   3a5e0:	41                   	inc    ecx
   3a5e1:	83 f9 0a             	cmp    ecx,0xa
   3a5e4:	7c b0                	jl     0x3a596
   3a5e6:	61                   	popa
   3a5e7:	c3                   	ret
   3a5e8:	60                   	pusha
   3a5e9:	83 3d 87 67 04 00 09 	cmp    DWORD PTR ds:0x46787,0x9
   3a5f0:	74 64                	je     0x3a656
   3a5f2:	90                   	nop
   3a5f3:	90                   	nop
   3a5f4:	90                   	nop
   3a5f5:	90                   	nop
   3a5f6:	80 3d 6e 09 01 00 00 	cmp    BYTE PTR ds:0x1096e,0x0
   3a5fd:	75 2b                	jne    0x3a62a
   3a5ff:	80 3d 70 09 01 00 00 	cmp    BYTE PTR ds:0x10970,0x0
   3a606:	75 22                	jne    0x3a62a
   3a608:	83 3d 30 1d 03 00 01 	cmp    DWORD PTR ds:0x31d30,0x1
   3a60f:	75 0c                	jne    0x3a61d
   3a611:	f7 05 38 1d 03 00 00 	test   DWORD PTR ds:0x31d38,0xf00
   3a618:	0f 00 00
   3a61b:	75 0d                	jne    0x3a62a
   3a61d:	66 f7 05 a1 13 03 00 	test   WORD PTR ds:0x313a1,0xf
   3a624:	0f 00
   3a626:	75 02                	jne    0x3a62a
   3a628:	eb 15                	jmp    0x3a63f
   3a62a:	83 3d 7f 67 04 00 01 	cmp    DWORD PTR ds:0x4677f,0x1
   3a631:	74 16                	je     0x3a649
   3a633:	c7 05 7f 67 04 00 01 	mov    DWORD PTR ds:0x4677f,0x1
   3a63a:	00 00 00
   3a63d:	eb 42                	jmp    0x3a681
   3a63f:	c7 05 7f 67 04 00 00 	mov    DWORD PTR ds:0x4677f,0x0
   3a646:	00 00 00
   3a649:	83 3d 83 67 04 00 01 	cmp    DWORD PTR ds:0x46783,0x1
   3a650:	0f 85 b7 00 00 00    	jne    0x3a70d
   3a656:	83 3d 87 67 04 00 09 	cmp    DWORD PTR ds:0x46787,0x9
   3a65d:	75 22                	jne    0x3a681
   3a65f:	a1 40 45 02 00       	mov    eax,ds:0x24540
   3a664:	29 05 97 67 04 00    	sub    DWORD PTR ds:0x46797,eax
   3a66a:	83 3d 97 67 04 00 00 	cmp    DWORD PTR ds:0x46797,0x0
   3a671:	0f 8f 96 00 00 00    	jg     0x3a70d
   3a677:	a1 93 67 04 00       	mov    eax,ds:0x46793
   3a67c:	a3 97 67 04 00       	mov    ds:0x46797,eax
   3a681:	c7 05 83 67 04 00 00 	mov    DWORD PTR ds:0x46783,0x0
   3a688:	00 00 00
   3a68b:	b9 00 00 00 00       	mov    ecx,0x0
   3a690:	c7 04 8d f1 7b 04 00 	mov    DWORD PTR [ecx*4+0x47bf1],0x0
   3a697:	00 00 00 00
   3a69b:	c7 04 8d 19 7c 04 00 	mov    DWORD PTR [ecx*4+0x47c19],0x0
   3a6a2:	00 00 00 00
   3a6a6:	41                   	inc    ecx
   3a6a7:	83 f9 0a             	cmp    ecx,0xa
   3a6aa:	7c e4                	jl     0x3a690
   3a6ac:	a1 87 67 04 00       	mov    eax,ds:0x46787
   3a6b1:	48                   	dec    eax
   3a6b2:	a3 87 67 04 00       	mov    ds:0x46787,eax
   3a6b7:	83 f8 00             	cmp    eax,0x0
   3a6ba:	7c 54                	jl     0x3a710
   3a6bc:	66 50                	push   ax
   3a6be:	66 53                	push   bx
   3a6c0:	66 51                	push   cx
   3a6c2:	52                   	push   edx
   3a6c3:	b0 29                	mov    al,0x29
   3a6c5:	66 bb 54 01          	mov    bx,0x154
   3a6c9:	66 b9 00 00          	mov    cx,0x0
   3a6cd:	8b 15 9d 58 07 00    	mov    edx,DWORD PTR ds:0x7589d
   3a6d3:	e8 a9 1c 03 00       	call   0x6c381
   3a6d8:	5a                   	pop    edx
   3a6d9:	66 59                	pop    cx
   3a6db:	66 5b                	pop    bx
   3a6dd:	66 58                	pop    ax
   3a6df:	8b 15 8f 67 04 00    	mov    edx,DWORD PTR ds:0x4678f
   3a6e5:	89 15 8b 67 04 00    	mov    DWORD PTR ds:0x4678b,edx
   3a6eb:	a3 8f 67 04 00       	mov    ds:0x4678f,eax
   3a6f0:	bb 00 00 00 00       	mov    ebx,0x0
   3a6f5:	b9 00 00 00 00       	mov    ecx,0x0
   3a6fa:	c7 83 05 7b 04 00 00 	mov    DWORD PTR [ebx+0x47b05],0x0
   3a701:	00 00 00
   3a704:	83 c3 0c             	add    ebx,0xc
   3a707:	41                   	inc    ecx
   3a708:	83 f9 0a             	cmp    ecx,0xa
   3a70b:	7c ed                	jl     0x3a6fa
   3a70d:	61                   	popa
   3a70e:	f8                   	clc
   3a70f:	c3                   	ret
   3a710:	61                   	popa
   3a711:	f9                   	stc
   3a712:	c3                   	ret
   3a774:	83 3d 7f 63 04 00 01 	cmp    DWORD PTR ds:0x4637f,0x1
   3a77b:	74 0f                	je     0x3a78c
   3a77d:	e8 05 fe ff ff       	call   0x3a587
   3a782:	e8 b9 f7 ff ff       	call   0x39f40
   3a787:	e8 5b f8 ff ff       	call   0x39fe7
   3a78c:	e8 d9 f8 ff ff       	call   0x3a06a
   3a791:	e8 7d ff ff ff       	call   0x3a713
   3a796:	50                   	push   eax
   3a797:	57                   	push   edi
   3a798:	c7 05 c9 46 02 00 68 	mov    DWORD PTR ds:0x246c9,0x24968
   3a79f:	49 02 00
   3a7a2:	c7 05 cd 46 02 00 08 	mov    DWORD PTR ds:0x246cd,0x8
   3a7a9:	00 00 00
   3a7ac:	c7 05 d1 46 02 00 63 	mov    DWORD PTR ds:0x246d1,0x63
   3a7b3:	00 00 00
   3a7b6:	bf b1 00 00 00       	mov    edi,0xb1
   3a7bb:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   3a7c1:	83 c7 04             	add    edi,0x4
   3a7c4:	03 3d a5 09 01 00    	add    edi,DWORD PTR ds:0x109a5
   3a7ca:	b8 d6 a7 04 00       	mov    eax,0x4a7d6
   3a7cf:	e8 99 9e fd ff       	call   0x1466d
   3a7d4:	eb 06                	jmp    0x3a7dc
   3a7d6:	ef                   	out    dx,eax
   3a7d7:	60                   	pusha
   3a7d8:	7c 24                	jl     0x3a7fe
   3a7da:	3b ff                	cmp    edi,edi
   3a7dc:	5f                   	pop    edi
   3a7dd:	58                   	pop    eax
   3a7de:	60                   	pusha
   3a7df:	c7 05 c9 46 02 00 68 	mov    DWORD PTR ds:0x246c9,0x24968
   3a7e6:	49 02 00
   3a7e9:	c7 05 cd 46 02 00 08 	mov    DWORD PTR ds:0x246cd,0x8
   3a7f0:	00 00 00
   3a7f3:	c7 05 d1 46 02 00 63 	mov    DWORD PTR ds:0x246d1,0x63
   3a7fa:	00 00 00
   3a7fd:	a1 72 63 04 00       	mov    eax,ds:0x46372
   3a802:	bb 01 00 00 00       	mov    ebx,0x1
   3a807:	bf b0 00 00 00       	mov    edi,0xb0
   3a80c:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   3a812:	83 c7 2c             	add    edi,0x2c
   3a815:	03 3d a5 09 01 00    	add    edi,DWORD PTR ds:0x109a5
   3a81b:	e8 c5 9d fd ff       	call   0x145e5
   3a820:	61                   	popa
   3a821:	83 3d 7f 63 04 00 01 	cmp    DWORD PTR ds:0x4637f,0x1
   3a828:	74 21                	je     0x3a84b
   3a82a:	83 3d 77 63 04 00 00 	cmp    DWORD PTR ds:0x46377,0x0
   3a831:	75 18                	jne    0x3a84b
   3a833:	e8 b0 fd ff ff       	call   0x3a5e8
   3a838:	a1 87 67 04 00       	mov    eax,ds:0x46787
   3a83d:	73 0c                	jae    0x3a84b
   3a83f:	c7 05 7f 63 04 00 01 	mov    DWORD PTR ds:0x4637f,0x1
   3a846:	00 00 00
   3a849:	eb 59                	jmp    0x3a8a4
   3a84b:	83 3d 77 63 04 00 02 	cmp    DWORD PTR ds:0x46377,0x2
   3a852:	75 12                	jne    0x3a866
   3a854:	83 3d 0b fd 05 00 00 	cmp    DWORD PTR ds:0x5fd0b,0x0
   3a85b:	0f 84 e9 00 00 00    	je     0x3a94a
   3a861:	e9 a0 00 00 00       	jmp    0x3a906
   3a866:	80 3d 3f 09 01 00 00 	cmp    BYTE PTR ds:0x1093f,0x0
   3a86d:	75 35                	jne    0x3a8a4
   3a86f:	80 3d 5c 09 01 00 00 	cmp    BYTE PTR ds:0x1095c,0x0
   3a876:	75 2c                	jne    0x3a8a4
   3a878:	83 3d 30 1d 03 00 01 	cmp    DWORD PTR ds:0x31d30,0x1
   3a87f:	75 0c                	jne    0x3a88d
   3a881:	f7 05 38 1d 03 00 ff 	test   DWORD PTR ds:0x31d38,0xff
   3a888:	00 00 00
   3a88b:	75 17                	jne    0x3a8a4
   3a88d:	66 f7 05 a1 13 03 00 	test   WORD PTR ds:0x313a1,0xf0
   3a894:	f0 00
   3a896:	75 0c                	jne    0x3a8a4
   3a898:	c7 05 20 03 01 00 00 	mov    DWORD PTR ds:0x10320,0x0
   3a89f:	00 00 00
   3a8a2:	eb 62                	jmp    0x3a906
   3a8a4:	83 3d 4c a9 04 00 01 	cmp    DWORD PTR ds:0x4a94c,0x1
   3a8ab:	74 59                	je     0x3a906
   3a8ad:	c7 05 20 03 01 00 01 	mov    DWORD PTR ds:0x10320,0x1
   3a8b4:	00 00 00
   3a8b7:	c7 05 4c a9 04 00 01 	mov    DWORD PTR ds:0x4a94c,0x1
   3a8be:	00 00 00
   3a8c1:	c7 05 77 63 04 00 01 	mov    DWORD PTR ds:0x46377,0x1
   3a8c8:	00 00 00
   3a8cb:	83 3d 7f 63 04 00 01 	cmp    DWORD PTR ds:0x4637f,0x1
   3a8d2:	74 32                	je     0x3a906
   3a8d4:	c1 2d 77 64 04 00 02 	shr    DWORD PTR ds:0x46477,0x2
   3a8db:	ff 0d 72 63 04 00    	dec    DWORD PTR ds:0x46372
   3a8e1:	66 50                	push   ax
   3a8e3:	66 53                	push   bx
   3a8e5:	66 51                	push   cx
   3a8e7:	52                   	push   edx
   3a8e8:	b0 2a                	mov    al,0x2a
   3a8ea:	66 bb 54 01          	mov    bx,0x154
   3a8ee:	66 b9 00 00          	mov    cx,0x0
   3a8f2:	8b 15 9d 58 07 00    	mov    edx,DWORD PTR ds:0x7589d
   3a8f8:	e8 84 1a 03 00       	call   0x6c381
   3a8fd:	5a                   	pop    edx
   3a8fe:	66 59                	pop    cx
   3a900:	66 5b                	pop    bx
   3a902:	66 58                	pop    ax
   3a904:	eb 00                	jmp    0x3a906
   3a906:	83 3d 77 63 04 00 01 	cmp    DWORD PTR ds:0x46377,0x1
   3a90d:	75 39                	jne    0x3a948
   3a90f:	83 3d 7f 63 04 00 01 	cmp    DWORD PTR ds:0x4637f,0x1
   3a916:	74 15                	je     0x3a92d
   3a918:	8b 15 40 45 02 00    	mov    edx,DWORD PTR ds:0x24540
   3a91e:	29 15 7b 63 04 00    	sub    DWORD PTR ds:0x4637b,edx
   3a924:	83 3d 7b 63 04 00 00 	cmp    DWORD PTR ds:0x4637b,0x0
   3a92b:	7f 1b                	jg     0x3a948
   3a92d:	c7 05 77 63 04 00 02 	mov    DWORD PTR ds:0x46377,0x2
   3a934:	00 00 00
   3a937:	c7 05 0b fd 05 00 02 	mov    DWORD PTR ds:0x5fd0b,0x2
   3a93e:	00 00 00
   3a941:	c6 05 1f fd 05 00 04 	mov    BYTE PTR ds:0x5fd1f,0x4
   3a948:	f8                   	clc
   3a949:	c3                   	ret
   3a94a:	f9                   	stc
   4fc75:	a1 40 45 02 00       	mov    eax,ds:0x24540
   4fc7a:	29 05 96 f1 05 00    	sub    DWORD PTR ds:0x5f196,eax
   4fc80:	83 3d 96 f1 05 00 00 	cmp    DWORD PTR ds:0x5f196,0x0
   4fc87:	7e 48                	jle    0x4fcd1
   4fc89:	80 3d 3f 09 01 00 00 	cmp    BYTE PTR ds:0x1093f,0x0
   4fc90:	75 3f                	jne    0x4fcd1
   4fc92:	80 3d 5c 09 01 00 00 	cmp    BYTE PTR ds:0x1095c,0x0
   4fc99:	75 36                	jne    0x4fcd1
   4fc9b:	83 3d 30 1d 03 00 01 	cmp    DWORD PTR ds:0x31d30,0x1
   4fca2:	75 0c                	jne    0x4fcb0
   4fca4:	f7 05 38 1d 03 00 ff 	test   DWORD PTR ds:0x31d38,0xff
   4fcab:	00 00 00
   4fcae:	75 21                	jne    0x4fcd1
   4fcb0:	66 f7 05 a1 13 03 00 	test   WORD PTR ds:0x313a1,0xf0
   4fcb7:	f0 00
   4fcb9:	75 16                	jne    0x4fcd1
   4fcbb:	c7 05 20 03 01 00 00 	mov    DWORD PTR ds:0x10320,0x0
   4fcc2:	00 00 00
   4fcc5:	c7 05 07 fd 05 00 00 	mov    DWORD PTR ds:0x5fd07,0x0
   4fccc:	00 00 00
   4fccf:	eb 30                	jmp    0x4fd01
   4fcd1:	83 3d 20 03 01 00 01 	cmp    DWORD PTR ds:0x10320,0x1
   4fcd8:	74 27                	je     0x4fd01
   4fcda:	c7 05 20 03 01 00 01 	mov    DWORD PTR ds:0x10320,0x1
   4fce1:	00 00 00
   4fce4:	c7 05 07 fd 05 00 01 	mov    DWORD PTR ds:0x5fd07,0x1
   4fceb:	00 00 00
   4fcee:	c7 05 0b fd 05 00 02 	mov    DWORD PTR ds:0x5fd0b,0x2
   4fcf5:	00 00 00
   4fcf8:	c6 05 1f fd 05 00 01 	mov    BYTE PTR ds:0x5fd1f,0x1
   4fcff:	eb 00                	jmp    0x4fd01
   4fd01:	61                   	popa
   4fd02:	f8                   	clc
   4fd03:	c3                   	ret
   4fd04:	61                   	popa
   506fc:	51                   	push   ecx
   506fd:	56                   	push   esi
   506fe:	57                   	push   edi
   506ff:	8b 35 a5 09 01 00    	mov    esi,DWORD PTR ds:0x109a5
   50705:	bf 00 00 0a 00       	mov    edi,0xa0000
   5070a:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   50710:	b9 80 3e 00 00       	mov    ecx,0x3e80
   50715:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   50717:	5f                   	pop    edi
   50718:	5e                   	pop    esi
   50719:	59                   	pop    ecx
   5071a:	c3                   	ret
   50822:	e8 49 2b fd ff       	call   0x23370
   50827:	be 95 32 03 00       	mov    esi,0x33295
   5082c:	81 c6 c0 00 00 00    	add    esi,0xc0
   50832:	8b 46 0b             	mov    eax,DWORD PTR [esi+0xb]
   50835:	a3 24 03 01 00       	mov    ds:0x10324,eax
   5083a:	be 95 32 03 00       	mov    esi,0x33295
   5083f:	2b c9                	sub    ecx,ecx
   50841:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   50844:	0f ba e0 00          	bt     eax,0x0
   50848:	72 06                	jb     0x50850
   5084a:	83 c6 18             	add    esi,0x18
   5084d:	41                   	inc    ecx
   5084e:	eb f1                	jmp    0x50841
   50850:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   50854:	74 09                	je     0x5085f
   50856:	83 f9 02             	cmp    ecx,0x2
   50859:	0f 8e 8a 00 00 00    	jle    0x508e9
   5085f:	be 95 32 03 00       	mov    esi,0x33295
   50864:	81 c6 c0 00 00 00    	add    esi,0xc0
   5086a:	8b 46 03             	mov    eax,DWORD PTR [esi+0x3]
   5086d:	f7 d0                	not    eax
   5086f:	83 f8 00             	cmp    eax,0x0
   50872:	7f 3e                	jg     0x508b2
   50874:	c7 05 0c 03 01 00 01 	mov    DWORD PTR ds:0x1030c,0x1
   5087b:	00 00 00
   5087e:	c7 05 10 03 01 00 00 	mov    DWORD PTR ds:0x10310,0x0
   50885:	00 00 00
   50888:	c7 05 04 03 01 00 00 	mov    DWORD PTR ds:0x10304,0x0
   5088f:	00 00 00
   50892:	c7 05 08 03 01 00 01 	mov    DWORD PTR ds:0x10308,0x1
   50899:	00 00 00
   5089c:	c7 05 14 03 01 00 00 	mov    DWORD PTR ds:0x10314,0x0
   508a3:	00 00 00
   508a6:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   508ad:	e9 e2 00 00 00       	jmp    0x50994
   508b2:	c7 05 0c 03 01 00 01 	mov    DWORD PTR ds:0x1030c,0x1
   508b9:	00 00 00
   508bc:	c7 05 10 03 01 00 00 	mov    DWORD PTR ds:0x10310,0x0
   508c3:	00 00 00
   508c6:	c7 05 04 03 01 00 01 	mov    DWORD PTR ds:0x10304,0x1
   508cd:	00 00 00
   508d0:	c7 05 08 03 01 00 01 	mov    DWORD PTR ds:0x10308,0x1
   508d7:	00 00 00
   508da:	c7 05 14 03 01 00 00 	mov    DWORD PTR ds:0x10314,0x0
   508e1:	00 00 00
   508e4:	e9 ab 00 00 00       	jmp    0x50994
   508e9:	be 95 32 03 00       	mov    esi,0x33295
   508ee:	81 c6 c0 00 00 00    	add    esi,0xc0
   508f4:	8b 46 07             	mov    eax,DWORD PTR [esi+0x7]
   508f7:	f7 d0                	not    eax
   508f9:	25 ff 00 00 00       	and    eax,0xff
   508fe:	83 f8 03             	cmp    eax,0x3
   50901:	74 46                	je     0x50949
   50903:	c7 05 0c 03 01 00 01 	mov    DWORD PTR ds:0x1030c,0x1
   5090a:	00 00 00
   5090d:	c7 05 10 03 01 00 00 	mov    DWORD PTR ds:0x10310,0x0
   50914:	00 00 00
   50917:	c7 05 04 03 01 00 00 	mov    DWORD PTR ds:0x10304,0x0
   5091e:	00 00 00
   50921:	c7 05 08 03 01 00 00 	mov    DWORD PTR ds:0x10308,0x0
   50928:	00 00 00
   5092b:	c7 05 14 03 01 00 00 	mov    DWORD PTR ds:0x10314,0x0
   50932:	00 00 00
   50935:	8b 46 07             	mov    eax,DWORD PTR [esi+0x7]
   50938:	f7 d0                	not    eax
   5093a:	40                   	inc    eax
   5093b:	f7 d0                	not    eax
   5093d:	89 46 07             	mov    DWORD PTR [esi+0x7],eax
   50940:	c7 46 0b 00 00 00 00 	mov    DWORD PTR [esi+0xb],0x0
   50947:	eb 4b                	jmp    0x50994
   50949:	c7 05 0c 03 01 00 01 	mov    DWORD PTR ds:0x1030c,0x1
   50950:	00 00 00
   50953:	c7 05 10 03 01 00 01 	mov    DWORD PTR ds:0x10310,0x1
   5095a:	00 00 00
   5095d:	c7 05 04 03 01 00 00 	mov    DWORD PTR ds:0x10304,0x0
   50964:	00 00 00
   50967:	c7 05 08 03 01 00 01 	mov    DWORD PTR ds:0x10308,0x1
   5096e:	00 00 00
   50971:	c7 05 14 03 01 00 00 	mov    DWORD PTR ds:0x10314,0x0
   50978:	00 00 00
   5097b:	83 7e 0f ff          	cmp    DWORD PTR [esi+0xf],0xffffffff
   5097f:	74 0a                	je     0x5098b
   50981:	c7 05 14 03 01 00 01 	mov    DWORD PTR ds:0x10314,0x1
   50988:	00 00 00
   5098b:	c7 46 0b 00 00 00 00 	mov    DWORD PTR [esi+0xb],0x0
   50992:	eb 00                	jmp    0x50994
   50994:	c6 05 47 03 01 00 00 	mov    BYTE PTR ds:0x10347,0x0
   5099b:	b8 2c 16 01 00       	mov    eax,0x1162c
   509a0:	a3 a5 09 01 00       	mov    ds:0x109a5,eax
   509a5:	c7 05 9d 58 07 00 00 	mov    DWORD PTR ds:0x7589d,0x0
   509ac:	00 00 00
   509af:	be 35 03 01 00       	mov    esi,0x10335
   509b4:	bf 72 57 07 00       	mov    edi,0x75772
   509b9:	8b 0d 43 03 01 00    	mov    ecx,DWORD PTR ds:0x10343
   509bf:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   509c1:	a1 b2 04 01 00       	mov    eax,ds:0x104b2
   509c6:	05 00 00 20 00       	add    eax,0x200000
   509cb:	a3 56 03 01 00       	mov    ds:0x10356,eax
   509d0:	e8 09 32 fd ff       	call   0x23bde
   509d5:	83 3d 14 03 01 00 00 	cmp    DWORD PTR ds:0x10314,0x0
   509dc:	74 6a                	je     0x50a48
   509de:	e8 19 ee ff ff       	call   0x4f7fc
   509e3:	b8 00 00 00 00       	mov    eax,0x0
   509e8:	b9 80 3e 00 00       	mov    ecx,0x3e80
   509ed:	bf 00 00 0a 00       	mov    edi,0xa0000
   509f2:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   509f8:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   509fa:	b8 00 00 00 00       	mov    eax,0x0
   509ff:	b9 00 01 00 00       	mov    ecx,0x100
   50a04:	be 04 00 01 00       	mov    esi,0x10004
   50a09:	e8 cc fc fa ff       	call   0x6da
   50a0e:	e8 9f ef ff ff       	call   0x4f9b2
   50a13:	b8 00 00 00 00       	mov    eax,0x0
   50a18:	b9 80 3e 00 00       	mov    ecx,0x3e80
   50a1d:	bf 00 00 0a 00       	mov    edi,0xa0000
   50a22:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   50a28:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   50a2a:	b8 00 00 00 00       	mov    eax,0x0
   50a2f:	b9 00 01 00 00       	mov    ecx,0x100
   50a34:	be 04 00 01 00       	mov    esi,0x10004
   50a39:	e8 9c fc fa ff       	call   0x6da
   50a3e:	c7 05 1c 03 01 00 03 	mov    DWORD PTR ds:0x1031c,0x3
   50a45:	00 00 00
   50a48:	83 3d 08 03 01 00 00 	cmp    DWORD PTR ds:0x10308,0x0
   50a4f:	74 6a                	je     0x50abb
   50a51:	e8 24 54 fe ff       	call   0x35e7a
   50a56:	b8 00 00 00 00       	mov    eax,0x0
   50a5b:	b9 80 3e 00 00       	mov    ecx,0x3e80
   50a60:	bf 00 00 0a 00       	mov    edi,0xa0000
   50a65:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   50a6b:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   50a6d:	b8 00 00 00 00       	mov    eax,0x0
   50a72:	b9 00 01 00 00       	mov    ecx,0x100
   50a77:	be 04 00 01 00       	mov    esi,0x10004
   50a7c:	e8 59 fc fa ff       	call   0x6da
   50a81:	e8 08 55 fe ff       	call   0x35f8e
   50a86:	b8 00 00 00 00       	mov    eax,0x0
   50a8b:	b9 80 3e 00 00       	mov    ecx,0x3e80
   50a90:	bf 00 00 0a 00       	mov    edi,0xa0000
   50a95:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   50a9b:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   50a9d:	b8 00 00 00 00       	mov    eax,0x0
   50aa2:	b9 00 01 00 00       	mov    ecx,0x100
   50aa7:	be 04 00 01 00       	mov    esi,0x10004
   50aac:	e8 29 fc fa ff       	call   0x6da
   50ab1:	c7 05 1c 03 01 00 02 	mov    DWORD PTR ds:0x1031c,0x2
   50ab8:	00 00 00
   50abb:	83 3d 04 03 01 00 00 	cmp    DWORD PTR ds:0x10304,0x0
   50ac2:	74 6a                	je     0x50b2e
   50ac4:	e8 cd 98 fe ff       	call   0x3a396
   50ac9:	b8 00 00 00 00       	mov    eax,0x0
   50ace:	b9 80 3e 00 00       	mov    ecx,0x3e80
   50ad3:	bf 00 00 0a 00       	mov    edi,0xa0000
   50ad8:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   50ade:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   50ae0:	b8 00 00 00 00       	mov    eax,0x0
   50ae5:	b9 00 01 00 00       	mov    ecx,0x100
   50aea:	be 04 00 01 00       	mov    esi,0x10004
   50aef:	e8 e6 fb fa ff       	call   0x6da
   50af4:	e8 ae 99 fe ff       	call   0x3a4a7
   50af9:	b8 00 00 00 00       	mov    eax,0x0
   50afe:	b9 80 3e 00 00       	mov    ecx,0x3e80
   50b03:	bf 00 00 0a 00       	mov    edi,0xa0000
   50b08:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   50b0e:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   50b10:	b8 00 00 00 00       	mov    eax,0x0
   50b15:	b9 00 01 00 00       	mov    ecx,0x100
   50b1a:	be 04 00 01 00       	mov    esi,0x10004
   50b1f:	e8 b6 fb fa ff       	call   0x6da
   50b24:	c7 05 1c 03 01 00 01 	mov    DWORD PTR ds:0x1031c,0x1
   50b2b:	00 00 00
   50b2e:	83 3d 0c 03 01 00 00 	cmp    DWORD PTR ds:0x1030c,0x0
   50b35:	74 49                	je     0x50b80
   50b37:	e8 cb 4b fe ff       	call   0x35707
   50b3c:	b8 00 00 00 00       	mov    eax,0x0
   50b41:	b9 80 3e 00 00       	mov    ecx,0x3e80
   50b46:	bf 00 00 0a 00       	mov    edi,0xa0000
   50b4b:	2b 3d be 04 01 00    	sub    edi,DWORD PTR ds:0x104be
   50b51:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   50b53:	b8 00 00 00 00       	mov    eax,0x0
   50b58:	b9 00 01 00 00       	mov    ecx,0x100
   50b5d:	be 04 00 01 00       	mov    esi,0x10004
   50b62:	e8 73 fb fa ff       	call   0x6da
   50b67:	e8 01 4c fe ff       	call   0x3576d
   50b6c:	c7 05 1c 03 01 00 00 	mov    DWORD PTR ds:0x1031c,0x0
   50b73:	00 00 00
   50b76:	c7 05 18 03 01 00 00 	mov    DWORD PTR ds:0x10318,0x0
   50b7d:	00 00 00
   50b80:	c6 05 60 1d 03 00 00 	mov    BYTE PTR ds:0x31d60,0x0
   50b87:	c6 05 61 1d 03 00 00 	mov    BYTE PTR ds:0x31d61,0x0
   50b8e:	c6 05 62 1d 03 00 00 	mov    BYTE PTR ds:0x31d62,0x0
   50b95:	c6 05 63 1d 03 00 00 	mov    BYTE PTR ds:0x31d63,0x0
   50b9c:	c6 05 64 1d 03 00 00 	mov    BYTE PTR ds:0x31d64,0x0
   50ba3:	c6 05 65 1d 03 00 00 	mov    BYTE PTR ds:0x31d65,0x0
   50baa:	c6 05 66 1d 03 00 00 	mov    BYTE PTR ds:0x31d66,0x0
   50bb1:	c6 05 67 1d 03 00 00 	mov    BYTE PTR ds:0x31d67,0x0
   50bb8:	c6 05 68 1d 03 00 00 	mov    BYTE PTR ds:0x31d68,0x0
   50bbf:	c6 05 69 1d 03 00 00 	mov    BYTE PTR ds:0x31d69,0x0
   50bc6:	c6 05 6a 1d 03 00 00 	mov    BYTE PTR ds:0x31d6a,0x0
   50bcd:	c6 05 6b 1d 03 00 00 	mov    BYTE PTR ds:0x31d6b,0x0
   50bd4:	c6 05 87 13 03 00 00 	mov    BYTE PTR ds:0x31387,0x0
   50bdb:	c6 05 89 13 03 00 00 	mov    BYTE PTR ds:0x31389,0x0
   50be2:	c6 05 8b 13 03 00 00 	mov    BYTE PTR ds:0x3138b,0x0
   50be9:	c6 05 8d 13 03 00 00 	mov    BYTE PTR ds:0x3138d,0x0
   50bf0:	c6 05 8f 13 03 00 00 	mov    BYTE PTR ds:0x3138f,0x0
   50bf7:	c7 05 20 03 01 00 00 	mov    DWORD PTR ds:0x10320,0x0
   50bfe:	00 00 00
   50c01:	c3                   	ret
   50c02:	e8 a4 f4 ff ff       	call   0x500ab
   50c07:	e8 c1 f5 ff ff       	call   0x501cd
   50c0c:	e8 eb fa ff ff       	call   0x506fc
   50c11:	83 3d 1c 03 01 00 00 	cmp    DWORD PTR ds:0x1031c,0x0
   50c18:	74 2c                	je     0x50c46
   50c1a:	83 3d 1c 03 01 00 01 	cmp    DWORD PTR ds:0x1031c,0x1
   50c21:	0f 84 de 01 00 00    	je     0x50e05
   50c27:	83 3d 1c 03 01 00 02 	cmp    DWORD PTR ds:0x1031c,0x2
   50c2e:	0f 84 65 02 00 00    	je     0x50e99
   50c34:	83 3d 1c 03 01 00 03 	cmp    DWORD PTR ds:0x1031c,0x3
   50c3b:	0f 84 68 02 00 00    	je     0x50ea9
   50c41:	e9 1f 03 00 00       	jmp    0x50f65
   50c46:	e8 5b 30 fd ff       	call   0x23ca6
   50c4b:	e8 50 4d fe ff       	call   0x359a0
   50c50:	0f 83 0e 03 00 00    	jae    0x50f64
   50c56:	83 3d 04 03 01 00 00 	cmp    DWORD PTR ds:0x10304,0x0
   50c5d:	0f 84 8b 00 00 00    	je     0x50cee
   50c63:	be 95 32 03 00       	mov    esi,0x33295
   50c68:	be 95 32 03 00       	mov    esi,0x33295
   50c6d:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   50c71:	74 0a                	je     0x50c7d
   50c73:	83 7e 08 00          	cmp    DWORD PTR [esi+0x8],0x0
   50c77:	74 04                	je     0x50c7d
   50c79:	83 6e 08 03          	sub    DWORD PTR [esi+0x8],0x3
   50c7d:	83 c6 18             	add    esi,0x18
   50c80:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   50c84:	74 0a                	je     0x50c90
   50c86:	83 7e 08 00          	cmp    DWORD PTR [esi+0x8],0x0
   50c8a:	74 04                	je     0x50c90
   50c8c:	83 6e 08 02          	sub    DWORD PTR [esi+0x8],0x2
   50c90:	83 c6 18             	add    esi,0x18
   50c93:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   50c97:	74 0a                	je     0x50ca3
   50c99:	83 7e 08 00          	cmp    DWORD PTR [esi+0x8],0x0
   50c9d:	74 04                	je     0x50ca3
   50c9f:	83 6e 08 01          	sub    DWORD PTR [esi+0x8],0x1
   50ca3:	e8 73 fa ff ff       	call   0x5071b
   50ca8:	e8 4f fa ff ff       	call   0x506fc
   50cad:	c7 05 1c 03 01 00 01 	mov    DWORD PTR ds:0x1031c,0x1
   50cb4:	00 00 00
   50cb7:	e8 eb 97 fe ff       	call   0x3a4a7
   50cbc:	c7 05 70 2f 03 00 01 	mov    DWORD PTR ds:0x32f70,0x1
   50cc3:	00 00 00
   50cc6:	e8 5a 22 fd ff       	call   0x22f25
   50ccb:	e8 26 14 fd ff       	call   0x220f6
   50cd0:	e8 88 16 fd ff       	call   0x2235d
   50cd5:	e8 ff 13 fd ff       	call   0x220d9
   50cda:	c7 05 70 2f 03 00 00 	mov    DWORD PTR ds:0x32f70,0x0
   50ce1:	00 00 00
   50ce4:	e8 c5 fb fa ff       	call   0x8ae
   50ce9:	e9 76 02 00 00       	jmp    0x50f64
   50cee:	83 3d 10 03 01 00 00 	cmp    DWORD PTR ds:0x10310,0x0
   50cf5:	74 31                	je     0x50d28
   50cf7:	83 3d 18 03 01 00 01 	cmp    DWORD PTR ds:0x10318,0x1
   50cfe:	74 28                	je     0x50d28
   50d00:	c7 05 18 03 01 00 01 	mov    DWORD PTR ds:0x10318,0x1
   50d07:	00 00 00
   50d0a:	e8 0c fa ff ff       	call   0x5071b
   50d0f:	e8 e8 f9 ff ff       	call   0x506fc
   50d14:	c7 05 1c 03 01 00 00 	mov    DWORD PTR ds:0x1031c,0x0
   50d1b:	00 00 00
   50d1e:	e8 29 4b fe ff       	call   0x3584c
   50d23:	e9 3c 02 00 00       	jmp    0x50f64
   50d28:	83 3d 14 03 01 00 00 	cmp    DWORD PTR ds:0x10314,0x0
   50d2f:	74 64                	je     0x50d95
   50d31:	be 95 32 03 00       	mov    esi,0x33295
   50d36:	81 c6 c0 00 00 00    	add    esi,0xc0
   50d3c:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   50d43:	e8 31 02 00 00       	call   0x50f79
   50d48:	73 4b                	jae    0x50d95
   50d4a:	e8 cc f9 ff ff       	call   0x5071b
   50d4f:	e8 a8 f9 ff ff       	call   0x506fc
   50d54:	c7 05 1c 03 01 00 03 	mov    DWORD PTR ds:0x1031c,0x3
   50d5b:	00 00 00
   50d5e:	e8 4f ec ff ff       	call   0x4f9b2
   50d63:	c7 05 70 2f 03 00 01 	mov    DWORD PTR ds:0x32f70,0x1
   50d6a:	00 00 00
   50d6d:	e8 b3 21 fd ff       	call   0x22f25
   50d72:	e8 7f 13 fd ff       	call   0x220f6
   50d77:	e8 e1 15 fd ff       	call   0x2235d
   50d7c:	e8 58 13 fd ff       	call   0x220d9
   50d81:	c7 05 70 2f 03 00 00 	mov    DWORD PTR ds:0x32f70,0x0
   50d88:	00 00 00
   50d8b:	e8 1e fb fa ff       	call   0x8ae
   50d90:	e9 cf 01 00 00       	jmp    0x50f64
   50d95:	83 3d 08 03 01 00 00 	cmp    DWORD PTR ds:0x10308,0x0
   50d9c:	74 62                	je     0x50e00
   50d9e:	be 95 32 03 00       	mov    esi,0x33295
   50da3:	81 c6 c0 00 00 00    	add    esi,0xc0
   50da9:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   50db0:	e8 66 f9 ff ff       	call   0x5071b
   50db5:	e8 42 f9 ff ff       	call   0x506fc
   50dba:	c7 05 1c 03 01 00 02 	mov    DWORD PTR ds:0x1031c,0x2
   50dc1:	00 00 00
   50dc4:	e8 c5 51 fe ff       	call   0x35f8e
   50dc9:	c7 05 70 2f 03 00 01 	mov    DWORD PTR ds:0x32f70,0x1
   50dd0:	00 00 00
   50dd3:	e8 4d 21 fd ff       	call   0x22f25
   50dd8:	e8 19 13 fd ff       	call   0x220f6
   50ddd:	e8 7b 15 fd ff       	call   0x2235d
   50de2:	e8 f2 12 fd ff       	call   0x220d9
   50de7:	c7 05 70 2f 03 00 00 	mov    DWORD PTR ds:0x32f70,0x0
   50dee:	00 00 00
   50df1:	e8 b8 fa fa ff       	call   0x8ae
   50df6:	e8 b3 fa fa ff       	call   0x8ae
   50dfb:	e9 64 01 00 00       	jmp    0x50f64
   50e00:	e9 60 01 00 00       	jmp    0x50f65
   50e05:	e8 11 f9 ff ff       	call   0x5071b
   50e0a:	e8 65 99 fe ff       	call   0x3a774
   50e0f:	0f 83 4f 01 00 00    	jae    0x50f64
   50e15:	83 f8 00             	cmp    eax,0x0
   50e18:	7d 5d                	jge    0x50e77
   50e1a:	be 95 32 03 00       	mov    esi,0x33295
   50e1f:	81 c6 c0 00 00 00    	add    esi,0xc0
   50e25:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   50e2c:	e8 ea f8 ff ff       	call   0x5071b
   50e31:	e8 c6 f8 ff ff       	call   0x506fc
   50e36:	c7 05 1c 03 01 00 02 	mov    DWORD PTR ds:0x1031c,0x2
   50e3d:	00 00 00
   50e40:	e8 49 51 fe ff       	call   0x35f8e
   50e45:	c7 05 70 2f 03 00 01 	mov    DWORD PTR ds:0x32f70,0x1
   50e4c:	00 00 00
   50e4f:	e8 d1 20 fd ff       	call   0x22f25
   50e54:	e8 9d 12 fd ff       	call   0x220f6
   50e59:	e8 ff 14 fd ff       	call   0x2235d
   50e5e:	e8 76 12 fd ff       	call   0x220d9
   50e63:	c7 05 70 2f 03 00 00 	mov    DWORD PTR ds:0x32f70,0x0
   50e6a:	00 00 00
   50e6d:	e8 3c fa fa ff       	call   0x8ae
   50e72:	e9 ed 00 00 00       	jmp    0x50f64
   50e77:	be 95 32 03 00       	mov    esi,0x33295
   50e7c:	81 c6 c0 00 00 00    	add    esi,0xc0
   50e82:	8b 46 03             	mov    eax,DWORD PTR [esi+0x3]
   50e85:	f7 d0                	not    eax
   50e87:	48                   	dec    eax
   50e88:	f7 d0                	not    eax
   50e8a:	89 46 03             	mov    DWORD PTR [esi+0x3],eax
   50e8d:	c7 46 0b 00 00 00 00 	mov    DWORD PTR [esi+0xb],0x0
   50e94:	e9 cc 00 00 00       	jmp    0x50f65
   50e99:	e8 ff 53 fe ff       	call   0x3629d
   50e9e:	0f 83 c0 00 00 00    	jae    0x50f64
   50ea4:	e9 bc 00 00 00       	jmp    0x50f65
   50ea9:	e8 db eb ff ff       	call   0x4fa89
   50eae:	0f 83 b0 00 00 00    	jae    0x50f64
   50eb4:	be 95 32 03 00       	mov    esi,0x33295
   50eb9:	81 c6 c0 00 00 00    	add    esi,0xc0
   50ebf:	8b 46 07             	mov    eax,DWORD PTR [esi+0x7]
   50ec2:	f7 d0                	not    eax
   50ec4:	c1 e8 08             	shr    eax,0x8
   50ec7:	66 0f ab 05 f5 33 03 	bts    WORD PTR ds:0x333f5,ax
   50ece:	00
   50ecf:	8b 15 1a 36 03 00    	mov    edx,DWORD PTR ds:0x3361a
   50ed5:	e8 36 29 fd ff       	call   0x23810
   50eda:	ba 00 34 03 00       	mov    edx,0x33400
   50edf:	e8 29 f6 fa ff       	call   0x50d
   50ee4:	ba bc 33 03 00       	mov    edx,0x333bc
   50ee9:	b9 44 00 00 00       	mov    ecx,0x44
   50eee:	e8 f4 f6 fa ff       	call   0x5e7
   50ef3:	e8 8a f6 fa ff       	call   0x582
   50ef8:	8b 15 1e 36 03 00    	mov    edx,DWORD PTR ds:0x3361e
   50efe:	e8 0d 29 fd ff       	call   0x23810
   50f03:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   50f0a:	81 7e 07 fc fc ff ff 	cmp    DWORD PTR [esi+0x7],0xfffffcfc
   50f11:	74 48                	je     0x50f5b
   50f13:	e8 03 f8 ff ff       	call   0x5071b
   50f18:	e8 df f7 ff ff       	call   0x506fc
   50f1d:	c7 05 1c 03 01 00 02 	mov    DWORD PTR ds:0x1031c,0x2
   50f24:	00 00 00
   50f27:	e8 62 50 fe ff       	call   0x35f8e
   50f2c:	c7 05 70 2f 03 00 01 	mov    DWORD PTR ds:0x32f70,0x1
   50f33:	00 00 00
   50f36:	e8 ea 1f fd ff       	call   0x22f25
   50f3b:	e8 b6 11 fd ff       	call   0x220f6
   50f40:	e8 18 14 fd ff       	call   0x2235d
   50f45:	e8 8f 11 fd ff       	call   0x220d9
   50f4a:	c7 05 70 2f 03 00 00 	mov    DWORD PTR ds:0x32f70,0x0
   50f51:	00 00 00
   50f54:	e8 55 f9 fa ff       	call   0x8ae
   50f59:	eb 09                	jmp    0x50f64
   50f5b:	c7 46 0b 02 00 00 00 	mov    DWORD PTR [esi+0xb],0x2
   50f62:	eb 01                	jmp    0x50f65
   50f64:	c3                   	ret
   50f65:	e8 2c 24 fd ff       	call   0x23396
   50f6a:	c6 05 6e 2e 03 00 01 	mov    BYTE PTR ds:0x32e6e,0x1
   50f71:	c6 05 6c 2e 03 00 00 	mov    BYTE PTR ds:0x32e6c,0x0
   50f78:	c3                   	ret
   50f79:	60                   	pusha
   50f7a:	be 95 32 03 00       	mov    esi,0x33295
   50f7f:	b9 00 00 00 00       	mov    ecx,0x0
   50f84:	ba ff ff ff ff       	mov    edx,0xffffffff
   50f89:	39 56 08             	cmp    DWORD PTR [esi+0x8],edx
   50f8c:	7c 0e                	jl     0x50f9c
   50f8e:	75 07                	jne    0x50f97
   50f90:	0f ba 66 04 00       	bt     DWORD PTR [esi+0x4],0x0
   50f95:	73 05                	jae    0x50f9c
   50f97:	8b 56 08             	mov    edx,DWORD PTR [esi+0x8]
   50f9a:	8b c1                	mov    eax,ecx
   50f9c:	83 c6 18             	add    esi,0x18
   50f9f:	41                   	inc    ecx
   50fa0:	83 f9 08             	cmp    ecx,0x8
   50fa3:	7c e4                	jl     0x50f89
   50fa5:	6b c0 18             	imul   eax,eax,0x18
   50fa8:	05 95 32 03 00       	add    eax,0x33295
   50fad:	0f ba 60 04 00       	bt     DWORD PTR [eax+0x4],0x0
   50fb2:	61                   	popa
   50fb3:	c3                   	ret
; CREDITS/CREDITS.EXE 022249c24093a52e9acf5ba41a6f23ec60fa81ca99ffe77d06f3123517eb32f0 file +0x5e00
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
   3065e:	e8 dc fc ff ff       	call   0x3033f
