; RALLY.EXE SHA256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b base file offset 0x200
     bdf:	66 60                	pushad
     be1:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     be5:	e8 8c fd             	call   0x974
     be8:	e8 34 fd             	call   0x91f
     beb:	ba 31 05             	mov    dx,0x531
     bee:	e8 fa fd             	call   0x9eb
     bf1:	e8 09 fd             	call   0x8fd
     bf4:	be 10 06             	mov    si,0x610
     bf7:	81 c6 c0 00          	add    si,0xc0
     bfb:	66 83 7c 0b 01       	cmp    DWORD PTR [si+0xb],0x1
     c00:	74 12                	je     0xc14
     c02:	90                   	nop
     c03:	90                   	nop
     c04:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     c0b:	00
     c0c:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     c11:	eb 0e                	jmp    0xc21
     c13:	90                   	nop
     c14:	66 c7 44 0b 00 00 00 	mov    DWORD PTR [si+0xb],0x0
     c1b:	00
     c1c:	c6 06 f1 04 0a       	mov    BYTE PTR ds:0x4f1,0xa
     c21:	66 61                	popad
     c23:	c3                   	ret
; START/START.EXE SHA256 3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a base file offset 0x6e00
   4fe62:	9c                   	pushf
   4fe63:	60                   	pusha
   4fe64:	06                   	push   es
   4fe65:	1e                   	push   ds
   4fe66:	07                   	pop    es
   4fe67:	fc                   	cld
   4fe68:	e8 6a 06 00 00       	call   0x504d7
   4fe6d:	07                   	pop    es
   4fe6e:	61                   	popa
   4fe6f:	9d                   	popf
   4fe70:	e9 c3 4d fd ff       	jmp    0x24c38
; SETUP/SETUP.EXE SHA256 58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8 base file offset 0x8c00
   329ed:	60                   	pusha
   329ee:	8b 15 64 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff64
   329f4:	e8 8a ff ff ff       	call   0x32983
   329f9:	c7 05 6c ff 01 00 00 	mov    DWORD PTR ds:0x1ff6c,0x0
   32a00:	00 00 00
   32a03:	ba d6 42 01 00       	mov    edx,0x142d6
   32a08:	e8 2e db fd ff       	call   0x1053b
   32a0d:	72 1b                	jb     0x32a2a
   32a0f:	e8 16 d7 fd ff       	call   0x1012a
   32a14:	ba 00 00 01 00       	mov    edx,0x10000
   32a19:	b9 44 00 00 00       	mov    ecx,0x44
   32a1e:	e8 e2 d7 fd ff       	call   0x10205
   32a23:	e8 8a d7 fd ff       	call   0x101b2
   32a28:	eb 0a                	jmp    0x32a34
   32a2a:	c7 05 6c ff 01 00 01 	mov    DWORD PTR ds:0x1ff6c,0x1
   32a31:	00 00 00
   32a34:	be 4b 20 04 00       	mov    esi,0x4204b
   32a39:	81 c6 c0 00 00 00    	add    esi,0xc0
   32a3f:	83 7e 0b 01          	cmp    DWORD PTR [esi+0xb],0x1
   32a43:	74 0b                	je     0x32a50
   32a45:	8b 15 68 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff68
   32a4b:	e8 33 ff ff ff       	call   0x32983
   32a50:	61                   	popa
   32a51:	c3                   	ret
   32a52:	60                   	pusha
   32a53:	8b 15 64 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff64
   32a59:	e8 25 ff ff ff       	call   0x32983
   32a5e:	ba d6 42 01 00       	mov    edx,0x142d6
   32a63:	e8 ac d6 fd ff       	call   0x10114
   32a68:	ba 00 00 01 00       	mov    edx,0x10000
   32a6d:	b9 44 00 00 00       	mov    ecx,0x44
   32a72:	e8 a0 d7 fd ff       	call   0x10217
   32a77:	e8 36 d7 fd ff       	call   0x101b2
   32a7c:	be 4b 20 04 00       	mov    esi,0x4204b
   32a81:	81 c6 c0 00 00 00    	add    esi,0xc0
   32a87:	83 7e 0b 01          	cmp    DWORD PTR [esi+0xb],0x1
   32a8b:	74 0b                	je     0x32a98
   32a8d:	8b 15 68 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff68
   32a93:	e8 eb fe ff ff       	call   0x32983
   32a98:	61                   	popa
   32a99:	c3                   	ret
   32a9a:	60                   	pusha
   32a9b:	e8 11 00 00 00       	call   0x32ab1
   32aa0:	e8 ad ff ff ff       	call   0x32a52
   32aa5:	61                   	popa
   32aa6:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   32aad:	00 00 00
   32ab0:	c3                   	ret
   32f4e:	60                   	pusha
   32f4f:	e8 8a d5 fd ff       	call   0x104de
   32f54:	e8 8c 02 00 00       	call   0x331e5
   32f59:	e8 3e 01 00 00       	call   0x3309c
   32f5e:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   32f63:	0f ba e0 07          	bt     eax,0x7
   32f67:	72 02                	jb     0x32f6b
   32f69:	eb e4                	jmp    0x32f4f
   32f6b:	e8 6e d5 fd ff       	call   0x104de
   32f70:	e8 70 02 00 00       	call   0x331e5
   32f75:	e8 22 01 00 00       	call   0x3309c
   32f7a:	e8 da fc ff ff       	call   0x32c59
   32f7f:	e8 cb fd ff ff       	call   0x32d4f
   331e5:	60                   	pusha
   331e6:	e8 0f e8 ff ff       	call   0x319fa
   331eb:	51                   	push   ecx
   331ec:	56                   	push   esi
   331ed:	57                   	push   edi
   331ee:	8b 35 d5 05 02 00    	mov    esi,DWORD PTR ds:0x205d5
   331f4:	bf 00 00 0a 00       	mov    edi,0xa0000
   331f9:	2b 3d c5 00 02 00    	sub    edi,DWORD PTR ds:0x200c5
   331ff:	b9 80 3e 00 00       	mov    ecx,0x3e80
   33204:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   33206:	5f                   	pop    edi
   33207:	5e                   	pop    esi
   33208:	59                   	pop    ecx
   33209:	61                   	popa
   3320a:	c3                   	ret
   387b4:	be 4b 20 04 00       	mov    esi,0x4204b
   387b9:	81 c6 c0 00 00 00    	add    esi,0xc0
   387bf:	83 7e 0b 01          	cmp    DWORD PTR [esi+0xb],0x1
   387c3:	74 0b                	je     0x387d0
   387c5:	8b 15 68 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff68
   387cb:	e8 b3 a1 ff ff       	call   0x32983
   387d0:	c7 05 52 f7 01 00 01 	mov    DWORD PTR ds:0x1f752,0x1
   387d7:	00 00 00
   387da:	e8 0e a2 ff ff       	call   0x329ed
   387df:	80 3d 00 00 01 00 0b 	cmp    BYTE PTR ds:0x10000,0xb
   387e6:	0f 85 04 04 00 00    	jne    0x38bf0
   38b37:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   38b3e:	c6 05 cb 0f 04 00 ff 	mov    BYTE PTR ds:0x40fcb,0xff
   38b45:	66 c7 05 cd 0f 04 00 	mov    WORD PTR ds:0x40fcd,0x0
   38b4c:	00 00
   38b4e:	e8 ff 9e ff ff       	call   0x32a52
   38b53:	be 4b 20 04 00       	mov    esi,0x4204b
   38b58:	81 c6 c0 00 00 00    	add    esi,0xc0
   38b5e:	83 7e 0b 01          	cmp    DWORD PTR [esi+0xb],0x1
   38b62:	0f 84 7e 00 00 00    	je     0x38be6
; WorldRal/SETUP/SETUP.CFG bytes 68 SHA256 a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076
; wrf/SETUP/UK.KB bytes 1412 SHA256 4edba308ad35c9fc390fedb7a2f59ef3dcda051b0fa8c160c51a10097727f5f4
; wrf/SETUP/BE.KB bytes 1406 SHA256 3f5b075a62e1fd61a3a1bd90e403c97a2204fcf90de78a726ca123f6fdaebaa5
; wrf/SETUP/ENGLISH.LNG bytes 4312 SHA256 da789f0d0b3153e1a71d80c755995090785c5d7cea23c04b067bdd397210cb76
; wrf/SETUP/FRENCH.LNG bytes 4443 SHA256 e9bff161adc7360a7fce003268767764a2a5181e2a70758db29daefb97885ce2
