; GO/GOV.EXE SHA256 02afe34090944bc49358f0ff0342570ed6b0c39738de940d7fa2d9f8a65e7e77
; LE object 1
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
   50c02:	e8 a4 f4 ff ff       	call   0x500ab
   50c07:	e8 c1 f5 ff ff       	call   0x501cd
   50c0c:	e8 eb fa ff ff       	call   0x506fc
