
build/setup-133-final/analysis/setup.elf:     file format elf32-i386


Disassembly of section .text:

0002053b <_binary_image_bin_start+0x1053b>:
   2053b:	50                   	push   eax
   2053c:	52                   	push   edx
   2053d:	b8 02 3d 00 00       	mov    eax,0x3d02
   20542:	cd 21                	int    0x21
   20544:	72 0a                	jb     20550 <wrf_entry+0x5e0>
   20546:	a3 10 01 02 00       	mov    ds:0x20110,eax
   2054b:	e8 62 fc ff ff       	call   201b2 <wrf_entry+0x242>
   20550:	5a                   	pop    edx
   20551:	58                   	pop    eax
   20552:	c3                   	ret

build/setup-133-final/analysis/setup.elf:     file format elf32-i386


Disassembly of section .text:

000429ed <cfg_load>:
   429ed:	60                   	pusha
   429ee:	8b 15 64 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff64
   429f4:	e8 8a ff ff ff       	call   42983 <wrf_entry+0x22a13>
   429f9:	c7 05 6c ff 01 00 00 	mov    DWORD PTR ds:0x1ff6c,0x0
   42a00:	00 00 00
   42a03:	ba d6 42 01 00       	mov    edx,0x142d6
   42a08:	e8 2e db fd ff       	call   2053b <wrf_entry+0x5cb>
   42a0d:	72 1b                	jb     42a2a <cfg_load+0x3d>
   42a0f:	e8 16 d7 fd ff       	call   2012a <wrf_entry+0x1ba>
   42a14:	ba 00 00 01 00       	mov    edx,0x10000
   42a19:	b9 44 00 00 00       	mov    ecx,0x44
   42a1e:	e8 e2 d7 fd ff       	call   20205 <wrf_entry+0x295>
   42a23:	e8 8a d7 fd ff       	call   201b2 <wrf_entry+0x242>
   42a28:	eb 0a                	jmp    42a34 <cfg_load+0x47>
   42a2a:	c7 05 6c ff 01 00 01 	mov    DWORD PTR ds:0x1ff6c,0x1
   42a31:	00 00 00
   42a34:	be 4b 20 04 00       	mov    esi,0x4204b
   42a39:	81 c6 c0 00 00 00    	add    esi,0xc0
   42a3f:	83 7e 0b 01          	cmp    DWORD PTR [esi+0xb],0x1
   42a43:	74 0b                	je     42a50 <cfg_load+0x63>
   42a45:	8b 15 68 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff68
   42a4b:	e8 33 ff ff ff       	call   42983 <wrf_entry+0x22a13>
   42a50:	61                   	popa
   42a51:	c3                   	ret

00042a52 <cfg_save>:
   42a52:	60                   	pusha
   42a53:	8b 15 64 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff64
   42a59:	e8 25 ff ff ff       	call   42983 <wrf_entry+0x22a13>
   42a5e:	ba d6 42 01 00       	mov    edx,0x142d6
   42a63:	e8 ac d6 fd ff       	call   20114 <wrf_entry+0x1a4>
   42a68:	ba 00 00 01 00       	mov    edx,0x10000
   42a6d:	b9 44 00 00 00       	mov    ecx,0x44
   42a72:	e8 a0 d7 fd ff       	call   20217 <wrf_entry+0x2a7>
   42a77:	e8 36 d7 fd ff       	call   201b2 <wrf_entry+0x242>
   42a7c:	be 4b 20 04 00       	mov    esi,0x4204b
   42a81:	81 c6 c0 00 00 00    	add    esi,0xc0
   42a87:	83 7e 0b 01          	cmp    DWORD PTR [esi+0xb],0x1
   42a8b:	74 0b                	je     42a98 <cfg_save+0x46>
   42a8d:	8b 15 68 ff 01 00    	mov    edx,DWORD PTR ds:0x1ff68
   42a93:	e8 eb fe ff ff       	call   42983 <wrf_entry+0x22a13>
   42a98:	61                   	popa
   42a99:	c3                   	ret

build/setup-133-final/analysis/setup.elf:     file format elf32-i386


Disassembly of section .text:

00046838 <read_language>:
   46838:	60                   	pusha
   46839:	8b 14 85 83 42 01 00 	mov    edx,DWORD PTR [eax*4+0x14283]
   46840:	e8 e5 98 fd ff       	call   2012a <wrf_entry+0x1ba>
   46845:	0f 82 d3 00 00 00    	jb     4691e <read_language+0xe6>
   4684b:	e8 74 99 fd ff       	call   201c4 <wrf_entry+0x254>
   46850:	3b 05 21 7d 04 00    	cmp    eax,DWORD PTR ds:0x47d21
   46856:	0f 8f c2 00 00 00    	jg     4691e <read_language+0xe6>
   4685c:	a3 25 7d 04 00       	mov    ds:0x47d25,eax
   46861:	8b c8                	mov    ecx,eax
   46863:	ba 21 69 04 00       	mov    edx,0x46921
   46868:	e8 98 99 fd ff       	call   20205 <wrf_entry+0x295>
   4686d:	e8 40 99 fd ff       	call   201b2 <wrf_entry+0x242>
   46872:	8b 15 25 7d 04 00    	mov    edx,DWORD PTR ds:0x47d25
   46878:	be 21 69 04 00       	mov    esi,0x46921
   4687d:	bf a1 13 01 00       	mov    edi,0x113a1
   46882:	83 3f ff             	cmp    DWORD PTR [edi],0xffffffff
   46885:	74 58                	je     468df <read_language+0xa7>
   46887:	8b df                	mov    ebx,edi
   46889:	b0 22                	mov    al,0x22
   4688b:	8b ca                	mov    ecx,edx
   4688d:	87 f7                	xchg   edi,esi
   4688f:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   46891:	87 f7                	xchg   edi,esi
   46893:	e3 02                	jecxz  46897 <read_language+0x5f>
   46895:	eb 05                	jmp    4689c <read_language+0x64>
   46897:	e9 7f 00 00 00       	jmp    4691b <read_language+0xe3>
   4689c:	8b d1                	mov    edx,ecx
   4689e:	b8 20 20 20 20       	mov    eax,0x20202020
   468a3:	51                   	push   ecx
   468a4:	b9 0a 00 00 00       	mov    ecx,0xa
   468a9:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   468ab:	59                   	pop    ecx
   468ac:	b0 22                	mov    al,0x22
   468ae:	8b ca                	mov    ecx,edx
   468b0:	87 f7                	xchg   edi,esi
   468b2:	57                   	push   edi
   468b3:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   468b5:	5f                   	pop    edi
   468b6:	87 f7                	xchg   edi,esi
   468b8:	e3 61                	jecxz  4691b <read_language+0xe3>
   468ba:	f7 d9                	neg    ecx
   468bc:	03 ca                	add    ecx,edx
   468be:	2b d1                	sub    edx,ecx
   468c0:	49                   	dec    ecx
   468c1:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   468c3:	46                   	inc    esi
   468c4:	b8 20 20 20 20       	mov    eax,0x20202020
   468c9:	51                   	push   ecx
   468ca:	b9 0a 00 00 00       	mov    ecx,0xa
   468cf:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   468d1:	59                   	pop    ecx
   468d2:	b0 00                	mov    al,0x0
   468d4:	aa                   	stos   BYTE PTR es:[edi],al
   468d5:	8b fb                	mov    edi,ebx
   468d7:	81 c7 51 01 00 00    	add    edi,0x151
   468dd:	eb a3                	jmp    46882 <read_language+0x4a>
   468df:	bf 15 26 01 00       	mov    edi,0x12615
   468e4:	83 3f ff             	cmp    DWORD PTR [edi],0xffffffff
   468e7:	74 32                	je     4691b <read_language+0xe3>
   468e9:	8b df                	mov    ebx,edi
   468eb:	b0 22                	mov    al,0x22
   468ed:	8b ca                	mov    ecx,edx
   468ef:	87 f7                	xchg   edi,esi
   468f1:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   468f3:	87 f7                	xchg   edi,esi
   468f5:	e3 24                	jecxz  4691b <read_language+0xe3>
   468f7:	8b d1                	mov    edx,ecx
   468f9:	b0 22                	mov    al,0x22
   468fb:	8b ca                	mov    ecx,edx
   468fd:	87 f7                	xchg   edi,esi
   468ff:	57                   	push   edi
   46900:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   46902:	5f                   	pop    edi
   46903:	87 f7                	xchg   edi,esi
   46905:	e3 14                	jecxz  4691b <read_language+0xe3>
   46907:	f7 d9                	neg    ecx
   46909:	03 ca                	add    ecx,edx
   4690b:	2b d1                	sub    edx,ecx
   4690d:	49                   	dec    ecx
   4690e:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   46910:	46                   	inc    esi
   46911:	b0 00                	mov    al,0x0
   46913:	aa                   	stos   BYTE PTR es:[edi],al
   46914:	8b fb                	mov    edi,ebx
   46916:	83 c7 29             	add    edi,0x29
   46919:	eb c9                	jmp    468e4 <read_language+0xac>
   4691b:	f8                   	clc
   4691c:	61                   	popa
   4691d:	c3                   	ret
   4691e:	f9                   	stc
   4691f:	61                   	popa
   46920:	c3                   	ret

build/setup-133-final/analysis/setup.elf:     file format elf32-i386


Disassembly of section .text:

00047d9a <read_key_names>:
   47d9a:	60                   	pusha
   47d9b:	8b 14 85 b2 42 01 00 	mov    edx,DWORD PTR [eax*4+0x142b2]
   47da2:	e8 83 83 fd ff       	call   2012a <wrf_entry+0x1ba>
   47da7:	72 71                	jb     47e1a <read_key_names+0x80>
   47da9:	90                   	nop
   47daa:	90                   	nop
   47dab:	90                   	nop
   47dac:	90                   	nop
   47dad:	e8 12 84 fd ff       	call   201c4 <wrf_entry+0x254>
   47db2:	3b 05 1d 86 04 00    	cmp    eax,DWORD PTR ds:0x4861d
   47db8:	7f 60                	jg     47e1a <read_key_names+0x80>
   47dba:	a3 21 86 04 00       	mov    ds:0x48621,eax
   47dbf:	8b c8                	mov    ecx,eax
   47dc1:	ba 1d 7e 04 00       	mov    edx,0x47e1d
   47dc6:	e8 3a 84 fd ff       	call   20205 <wrf_entry+0x295>
   47dcb:	e8 e2 83 fd ff       	call   201b2 <wrf_entry+0x242>
   47dd0:	8b 15 21 86 04 00    	mov    edx,DWORD PTR ds:0x48621
   47dd6:	be 1d 7e 04 00       	mov    esi,0x47e1d
   47ddb:	bf 87 3c 01 00       	mov    edi,0x13c87
   47de0:	83 3f ff             	cmp    DWORD PTR [edi],0xffffffff
   47de3:	74 32                	je     47e17 <read_key_names+0x7d>
   47de5:	8b df                	mov    ebx,edi
   47de7:	b0 22                	mov    al,0x22
   47de9:	8b ca                	mov    ecx,edx
   47deb:	87 f7                	xchg   edi,esi
   47ded:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   47def:	87 f7                	xchg   edi,esi
   47df1:	e3 24                	jecxz  47e17 <read_key_names+0x7d>
   47df3:	8b d1                	mov    edx,ecx
   47df5:	b0 22                	mov    al,0x22
   47df7:	8b ca                	mov    ecx,edx
   47df9:	87 f7                	xchg   edi,esi
   47dfb:	57                   	push   edi
   47dfc:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   47dfe:	5f                   	pop    edi
   47dff:	87 f7                	xchg   edi,esi
   47e01:	e3 14                	jecxz  47e17 <read_key_names+0x7d>
   47e03:	f7 d9                	neg    ecx
   47e05:	03 ca                	add    ecx,edx
   47e07:	2b d1                	sub    edx,ecx
   47e09:	49                   	dec    ecx
   47e0a:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   47e0c:	46                   	inc    esi
   47e0d:	b0 00                	mov    al,0x0
   47e0f:	aa                   	stos   BYTE PTR es:[edi],al
   47e10:	8b fb                	mov    edi,ebx
   47e12:	83 c7 06             	add    edi,0x6
   47e15:	eb c9                	jmp    47de0 <read_key_names+0x46>
   47e17:	f8                   	clc
   47e18:	61                   	popa
   47e19:	c3                   	ret
   47e1a:	f9                   	stc
   47e1b:	61                   	popa
   47e1c:	c3                   	ret
