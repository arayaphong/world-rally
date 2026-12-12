
build/setup-locale-closure/setup.elf:     file format elf32-i386


Disassembly of section .text:

000467fd <setup_locale_accept_language>:
   467fd:	50                   	push   eax
   467fe:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   46801:	a2 42 00 01 00       	mov    ds:0x10042,al
   46806:	e8 2d 00 00 00       	call   46838 <read_language>
   4680b:	9c                   	pushf
   4680c:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   46813:	00 00 00
   46816:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   4681d:	00 00 00
   46820:	e8 fa c9 ff ff       	call   4321f <setup_locale_refresh_reference>
   46825:	9d                   	popf
   46826:	58                   	pop    eax
   46827:	c7 05 52 f7 01 00 03 	mov    DWORD PTR ds:0x1f752,0x3
   4682e:	00 00 00
   46831:	0f 82 b9 23 00 00    	jb     48bf0 <read_key_names+0xe56>
   46837:	c3                   	ret

build/setup-locale-closure/setup.elf:     file format elf32-i386


Disassembly of section .text:

00047d5f <setup_locale_accept_keys>:
   47d5f:	50                   	push   eax
   47d60:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   47d63:	a2 43 00 01 00       	mov    ds:0x10043,al
   47d68:	e8 2d 00 00 00       	call   47d9a <read_key_names>
   47d6d:	9c                   	pushf
   47d6e:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   47d75:	00 00 00
   47d78:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   47d7f:	00 00 00
   47d82:	e8 98 b4 ff ff       	call   4321f <setup_locale_refresh_reference>
   47d87:	9d                   	popf
   47d88:	58                   	pop    eax
   47d89:	c7 05 52 f7 01 00 04 	mov    DWORD PTR ds:0x1f752,0x4
   47d90:	00 00 00
   47d93:	0f 82 57 0e 00 00    	jb     48bf0 <read_key_names+0xe56>
   47d99:	c3                   	ret

build/setup-locale-closure/setup.elf:     file format elf32-i386


Disassembly of section .text:

0004321f <setup_locale_refresh_reference>:
   4321f:	bb 88 00 01 00       	mov    ebx,0x10088
   43224:	81 c3 80 00 00 00    	add    ebx,0x80
   4322a:	b0 3a                	mov    al,0x3a
   4322c:	8b 7b 04             	mov    edi,DWORD PTR [ebx+0x4]
   4322f:	e8 57 ef ff ff       	call   4218b <wrf_entry+0x2221b>
   43234:	2b c7                	sub    eax,edi
   43236:	40                   	inc    eax
   43237:	40                   	inc    eax
   43238:	e8 6c ef ff ff       	call   421a9 <wrf_entry+0x22239>
   4323d:	0f b6 05 42 00 01 00 	movzx  eax,BYTE PTR ds:0x10042
   43244:	89 43 08             	mov    DWORD PTR [ebx+0x8],eax
   43247:	8b 53 10             	mov    edx,DWORD PTR [ebx+0x10]
   4324a:	83 c2 20             	add    edx,0x20
   4324d:	81 3a 64 6e 45 4d    	cmp    DWORD PTR [edx],0x4d456e64
   43253:	74 0a                	je     4325f <setup_locale_refresh_reference+0x40>
   43255:	39 42 08             	cmp    DWORD PTR [edx+0x8],eax
   43258:	74 0c                	je     43266 <setup_locale_refresh_reference+0x47>
   4325a:	83 c2 20             	add    edx,0x20
   4325d:	eb ee                	jmp    4324d <setup_locale_refresh_reference+0x2e>
   4325f:	be 13 26 01 00       	mov    esi,0x12613
   43264:	eb 03                	jmp    43269 <setup_locale_refresh_reference+0x4a>
   43266:	8b 72 04             	mov    esi,DWORD PTR [edx+0x4]
   43269:	8b 7b 04             	mov    edi,DWORD PTR [ebx+0x4]
   4326c:	e8 6a ef ff ff       	call   421db <wrf_entry+0x2226b>
   43271:	83 c3 20             	add    ebx,0x20
   43274:	b0 3a                	mov    al,0x3a
   43276:	8b 7b 04             	mov    edi,DWORD PTR [ebx+0x4]
   43279:	e8 0d ef ff ff       	call   4218b <wrf_entry+0x2221b>
   4327e:	2b c7                	sub    eax,edi
   43280:	40                   	inc    eax
   43281:	40                   	inc    eax
   43282:	e8 22 ef ff ff       	call   421a9 <wrf_entry+0x22239>
   43287:	0f b6 05 43 00 01 00 	movzx  eax,BYTE PTR ds:0x10043
   4328e:	89 43 08             	mov    DWORD PTR [ebx+0x8],eax
   43291:	8b 53 10             	mov    edx,DWORD PTR [ebx+0x10]
   43294:	83 c2 20             	add    edx,0x20
   43297:	81 3a 64 6e 45 4d    	cmp    DWORD PTR [edx],0x4d456e64
   4329d:	74 0a                	je     432a9 <setup_locale_refresh_reference+0x8a>
   4329f:	39 42 08             	cmp    DWORD PTR [edx+0x8],eax
   432a2:	74 0c                	je     432b0 <setup_locale_refresh_reference+0x91>
   432a4:	83 c2 20             	add    edx,0x20
   432a7:	eb ee                	jmp    43297 <setup_locale_refresh_reference+0x78>
   432a9:	be 13 26 01 00       	mov    esi,0x12613
   432ae:	eb 03                	jmp    432b3 <setup_locale_refresh_reference+0x94>
   432b0:	8b 72 04             	mov    esi,DWORD PTR [edx+0x4]
   432b3:	8b 7b 04             	mov    edi,DWORD PTR [ebx+0x4]
   432b6:	e8 20 ef ff ff       	call   421db <wrf_entry+0x2226b>
   432bb:	83 c3 20             	add    ebx,0x20
   432be:	c3                   	ret

build/setup-locale-closure/setup.elf:     file format elf32-i386


Disassembly of section .text:

0004218b <_binary_image_bin_start+0x3218b>:
   4218b:	51                   	push   ecx
   4218c:	57                   	push   edi
   4218d:	b9 00 04 00 00       	mov    ecx,0x400
   42192:	38 07                	cmp    BYTE PTR [edi],al
   42194:	74 06                	je     4219c <wrf_entry+0x2222c>
   42196:	47                   	inc    edi
   42197:	49                   	dec    ecx
   42198:	75 f8                	jne    42192 <wrf_entry+0x22222>
   4219a:	eb 05                	jmp    421a1 <wrf_entry+0x22231>
   4219c:	8b c7                	mov    eax,edi
   4219e:	5f                   	pop    edi
   4219f:	59                   	pop    ecx
   421a0:	c3                   	ret
   421a1:	b8 00 00 00 00       	mov    eax,0x0
   421a6:	5f                   	pop    edi
   421a7:	59                   	pop    ecx
   421a8:	c3                   	ret
   421a9:	50                   	push   eax
   421aa:	53                   	push   ebx
   421ab:	51                   	push   ecx
   421ac:	57                   	push   edi
   421ad:	8b d8                	mov    ebx,eax
   421af:	b0 00                	mov    al,0x0
   421b1:	b9 ff ff 00 00       	mov    ecx,0xffff
   421b6:	57                   	push   edi
   421b7:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   421b9:	5f                   	pop    edi
   421ba:	f7 d9                	neg    ecx
   421bc:	81 c1 ff ff 00 00    	add    ecx,0xffff
   421c2:	49                   	dec    ecx
   421c3:	03 fb                	add    edi,ebx
   421c5:	3b cb                	cmp    ecx,ebx
   421c7:	77 0a                	ja     421d3 <wrf_entry+0x22263>
   421c9:	2b d9                	sub    ebx,ecx
   421cb:	87 d9                	xchg   ecx,ebx
   421cd:	2b f9                	sub    edi,ecx
   421cf:	b0 20                	mov    al,0x20
   421d1:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   421d3:	c6 07 00             	mov    BYTE PTR [edi],0x0
   421d6:	5f                   	pop    edi
   421d7:	59                   	pop    ecx
   421d8:	5b                   	pop    ebx
   421d9:	58                   	pop    eax
   421da:	c3                   	ret
   421db:	50                   	push   eax
   421dc:	51                   	push   ecx
   421dd:	56                   	push   esi
   421de:	57                   	push   edi
   421df:	b0 00                	mov    al,0x0
   421e1:	b9 ff ff 00 00       	mov    ecx,0xffff
   421e6:	87 f7                	xchg   edi,esi
   421e8:	57                   	push   edi
   421e9:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   421eb:	5f                   	pop    edi
   421ec:	87 f7                	xchg   edi,esi
   421ee:	f7 d9                	neg    ecx
   421f0:	81 c1 ff ff 00 00    	add    ecx,0xffff
   421f6:	49                   	dec    ecx
   421f7:	51                   	push   ecx
   421f8:	b0 00                	mov    al,0x0
   421fa:	b9 ff ff 00 00       	mov    ecx,0xffff
   421ff:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   42201:	4f                   	dec    edi
   42202:	59                   	pop    ecx
   42203:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   42205:	c6 07 00             	mov    BYTE PTR [edi],0x0
   42208:	5f                   	pop    edi
   42209:	5e                   	pop    esi
   4220a:	59                   	pop    ecx

build/setup-locale-closure/setup.elf:     file format elf32-i386


Disassembly of section .text:

00048ba0 <read_key_names+0xe06>:
   48ba0:	e8 7a a6 ff ff       	call   4321f <setup_locale_refresh_reference>
   48ba5:	be 88 00 01 00       	mov    esi,0x10088
   48baa:	e8 9f a3 ff ff       	call   42f4e <cfg_save+0x4fc>
   48baf:	c6 05 6e 16 04 00 04 	mov    BYTE PTR ds:0x4166e,0x4
