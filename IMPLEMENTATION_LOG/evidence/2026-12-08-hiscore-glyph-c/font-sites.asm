
build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

000245c1 <_binary_image_bin_start+0x145c1>:
   245c1:	b9 30 30 30 30       	mov    ecx,0x30303030
   245c6:	be 07 46 02 00       	mov    esi,0x24607
   245cb:	89 0e                	mov    DWORD PTR [esi],ecx
   245cd:	89 4e 04             	mov    DWORD PTR [esi+0x4],ecx
   245d0:	89 4e 08             	mov    DWORD PTR [esi+0x8],ecx
   245d3:	89 4e 0c             	mov    DWORD PTR [esi+0xc],ecx
   245d6:	89 4e 10             	mov    DWORD PTR [esi+0x10],ecx
   245d9:	83 f8 00             	cmp    eax,0x0
   245dc:	7d 06                	jge    245e4 <wrf_entry+0x1429c>
   245de:	f7 d8                	neg    eax
   245e0:	c6 06 2d             	mov    BYTE PTR [esi],0x2d
   245e3:	46                   	inc    esi
   245e4:	03 f3                	add    esi,ebx
   245e6:	c6 06 ff             	mov    BYTE PTR [esi],0xff
   245e9:	4e                   	dec    esi
   245ea:	8b cb                	mov    ecx,ebx
   245ec:	bd 0a 00 00 00       	mov    ebp,0xa
   245f1:	99                   	cdq
   245f2:	f7 fd                	idiv   ebp
   245f4:	80 c2 30             	add    dl,0x30
   245f7:	88 16                	mov    BYTE PTR [esi],dl
   245f9:	4e                   	dec    esi
   245fa:	e2 f5                	loop   245f1 <wrf_entry+0x142a9>
   245fc:	b8 07 46 02 00       	mov    eax,0x24607
   24601:	e8 43 00 00 00       	call   24649 <wrf_entry+0x14301>
   24606:	c3                   	ret
	...
   2461b:	ff c7                	inc    edi
   2461d:	05 14 48 02 00       	add    eax,0x24814
   24622:	6d                   	ins    DWORD PTR es:[edi],dx
   24623:	65 6c                	gs ins BYTE PTR es:[edi],dx
   24625:	00 60 be             	add    BYTE PTR [eax-0x42],ah
   24628:	b1 47                	mov    cl,0x47
   2462a:	02 00                	add    al,BYTE PTR [eax]
   2462c:	b9 63 00 00 00       	mov    ecx,0x63
   24631:	33 c0                	xor    eax,eax
   24633:	ac                   	lods   al,BYTE PTR ds:[esi]
   24634:	bf b1 46 02 00       	mov    edi,0x246b1
   24639:	03 f8                	add    edi,eax
   2463b:	b8 63 00 00 00       	mov    eax,0x63
   24640:	2b c1                	sub    eax,ecx
   24642:	88 07                	mov    BYTE PTR [edi],al
   24644:	49                   	dec    ecx
   24645:	75 ec                	jne    24633 <wrf_entry+0x142eb>
   24647:	61                   	popa
   24648:	c3                   	ret
   24649:	81 3d 14 48 02 00 6d 65 6c 00 	cmp    DWORD PTR ds:0x24814,0x6c656d
   24653:	60                   	pusha
   24654:	57                   	push   edi
   24655:	50                   	push   eax
   24656:	0f b6 00             	movzx  eax,BYTE PTR [eax]
   24659:	05 b1 46 02 00       	add    eax,0x246b1
   2465e:	0f b6 18             	movzx  ebx,BYTE PTR [eax]
   24661:	c1 e3 03             	shl    ebx,0x3
   24664:	03 1d a5 46 02 00    	add    ebx,DWORD PTR ds:0x246a5
   2466a:	8b 15 ad 46 02 00    	mov    edx,DWORD PTR ds:0x246ad
   24670:	c1 e2 03             	shl    edx,0x3
   24673:	8b 33                	mov    esi,DWORD PTR [ebx]
   24675:	03 f2                	add    esi,edx
   24677:	03 35 a5 46 02 00    	add    esi,DWORD PTR ds:0x246a5
   2467d:	8b 5b 04             	mov    ebx,DWORD PTR [ebx+0x4]
   24680:	03 da                	add    ebx,edx
   24682:	03 1d a5 46 02 00    	add    ebx,DWORD PTR ds:0x246a5
   24688:	ba 40 01 00 00       	mov    edx,0x140
   2468d:	2b 15 a9 46 02 00    	sub    edx,DWORD PTR ds:0x246a9
   24693:	ff d3                	call   ebx
   24695:	58                   	pop    eax
   24696:	40                   	inc    eax
   24697:	5f                   	pop    edi
   24698:	03 3d a9 46 02 00    	add    edi,DWORD PTR ds:0x246a9
   2469e:	80 38 00             	cmp    BYTE PTR [eax],0x0
   246a1:	7f b1                	jg     24654 <wrf_entry+0x1430c>
   246a3:	61                   	popa
   246a4:	c3                   	ret

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

00024818 <_binary_image_bin_start+0x14818>:
   24818:	e8 ff fd ff ff       	call   2461c <wrf_entry+0x142d4>
   2481d:	be cf 48 02 00       	mov    esi,0x248cf
   24822:	8d 56 04             	lea    edx,[esi+0x4]
   24825:	e8 d8 bc fe ff       	call   10502 <wrf_entry+0x1ba>
   2482a:	72 1c                	jb     24848 <wrf_entry+0x14500>
   2482c:	e8 42 bd fe ff       	call   10573 <wrf_entry+0x22b>
   24831:	8b c8                	mov    ecx,eax
   24833:	8b 16                	mov    edx,DWORD PTR [esi]
   24835:	e8 7a bd fe ff       	call   105b4 <wrf_entry+0x26c>
   2483a:	e8 22 bd fe ff       	call   10561 <wrf_entry+0x219>
   2483f:	83 c6 16             	add    esi,0x16
   24842:	83 3e ff             	cmp    DWORD PTR [esi],0xffffffff
   24845:	75 db                	jne    24822 <wrf_entry+0x144da>
   24847:	c3                   	ret
   24848:	66                   	data16

build/hiscore/glyph-analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

000245c1 <_binary_image_bin_start+0x145c1>:
   245c1:	e9 3a b3 13 00       	jmp    15f900 <_binary_image_bin_size+0xf610>

build/hiscore/glyph-analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

00024649 <_binary_image_bin_start+0x14649>:
   24649:	81 3d 14 48 02 00 6d 65 6c 00 	cmp    DWORD PTR ds:0x24814,0x6c656d
   24653:	e9 8b b2 13 00       	jmp    15f8e3 <_binary_image_bin_size+0xf5f3>
   24658:	90                   	nop

build/hiscore/glyph-bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f8e3 <hiscore_text_abi>:
  14f8e3:	9c                   	pushf
  14f8e4:	60                   	pusha
  14f8e5:	fc                   	cld
  14f8e6:	57                   	push   edi
  14f8e7:	50                   	push   eax
  14f8e8:	e8 00 00 00 00       	call   14f8ed <hiscore_text_abi+0xa>
  14f8ed:	59                   	pop    ecx
  14f8ee:	81 e9 ed f8 14 00    	sub    ecx,0x14f8ed
  14f8f4:	51                   	push   ecx
  14f8f5:	e8 34 01 00 00       	call   14fa2e <hiscore_draw_text>
  14f8fa:	83 c4 0c             	add    esp,0xc
  14f8fd:	61                   	popa
  14f8fe:	9d                   	popf
  14f8ff:	c3                   	ret

0014f900 <hiscore_number_abi>:
  14f900:	9c                   	pushf
  14f901:	60                   	pusha
  14f902:	fc                   	cld
  14f903:	57                   	push   edi
  14f904:	53                   	push   ebx
  14f905:	50                   	push   eax
  14f906:	e8 00 00 00 00       	call   14f90b <hiscore_number_abi+0xb>
  14f90b:	59                   	pop    ecx
  14f90c:	81 e9 0b f9 14 00    	sub    ecx,0x14f90b
  14f912:	51                   	push   ecx
  14f913:	e8 59 03 00 00       	call   14fc71 <hiscore_draw_number>
  14f918:	83 c4 10             	add    esp,0x10
  14f91b:	61                   	popa
  14f91c:	9d                   	popf
  14f91d:	c3                   	ret

0014f91e <tile>:
  14f91e:	55                   	push   ebp
  14f91f:	89 e5                	mov    ebp,esp
  14f921:	56                   	push   esi
