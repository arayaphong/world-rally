# Define Keyboard bind slot 1 · object 1 offset 0x353b3–0x354a7

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

000453b3 <_binary_image_bin_start+0x353b3>:
   453b3:	60                   	pusha
   453b4:	c7 05 6f 59 04 00 0a 	mov    DWORD PTR ds:0x4596f,0xa
   453bb:	00 00 00
   453be:	c7 05 6b 59 04 00 00 	mov    DWORD PTR ds:0x4596b,0x0
   453c5:	00 00 00
   453c8:	8b ce                	mov    ecx,esi
   453ca:	be d4 0a 01 00       	mov    esi,0x10ad4
   453cf:	e8 80 32 00 00       	call   48654 <wrf_entry+0x286e4>
   453d4:	e8 05 b1 fd ff       	call   204de <wrf_entry+0x56e>
   453d9:	e8 07 de ff ff       	call   431e5 <wrf_entry+0x23275>
   453de:	e8 b9 dc ff ff       	call   4309c <wrf_entry+0x2312c>
   453e3:	e8 71 d8 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   453e8:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   453ed:	0f ba e0 07          	bt     eax,0x7
   453f1:	73 dc                	jae    453cf <wrf_entry+0x2545f>
   453f3:	e8 5c 32 00 00       	call   48654 <wrf_entry+0x286e4>
   453f8:	8b 59 04             	mov    ebx,DWORD PTR [ecx+0x4]
   453fb:	ba 13 26 01 00       	mov    edx,0x12613
   45400:	e8 d9 b0 fd ff       	call   204de <wrf_entry+0x56e>
   45405:	e8 db dd ff ff       	call   431e5 <wrf_entry+0x23275>
   4540a:	e8 8d dc ff ff       	call   4309c <wrf_entry+0x2312c>
   4540f:	a1 6b 59 04 00       	mov    eax,ds:0x4596b
   45414:	2b 05 70 41 03 00    	sub    eax,DWORD PTR ds:0x34170
   4541a:	83 f8 00             	cmp    eax,0x0
   4541d:	7f 07                	jg     45426 <wrf_entry+0x254b6>
   4541f:	a1 6f 59 04 00       	mov    eax,ds:0x4596f
   45424:	87 da                	xchg   edx,ebx
   45426:	a3 6b 59 04 00       	mov    ds:0x4596b,eax
   4542b:	89 59 04             	mov    DWORD PTR [ecx+0x4],ebx
   4542e:	be d4 0a 01 00       	mov    esi,0x10ad4
   45433:	e8 21 d8 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45438:	e8 17 32 00 00       	call   48654 <wrf_entry+0x286e4>
   4543d:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   45442:	66 0f ba e0 07       	bt     ax,0x7
   45447:	72 b7                	jb     45400 <wrf_entry+0x25490>
   45449:	a2 0d 00 01 00       	mov    ds:0x1000d,al
   4544e:	be cb 3e 01 00       	mov    esi,0x13ecb
   45453:	0f b6 c0             	movzx  eax,al
   45456:	e8 b0 dd ff ff       	call   4320b <wrf_entry+0x2329b>
   4545b:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   4545e:	80 38 9c             	cmp    BYTE PTR [eax],0x9c
   45461:	74 9d                	je     45400 <wrf_entry+0x25490>
   45463:	e8 76 b0 fd ff       	call   204de <wrf_entry+0x56e>
   45468:	e8 78 dd ff ff       	call   431e5 <wrf_entry+0x23275>
   4546d:	e8 2a dc ff ff       	call   4309c <wrf_entry+0x2312c>
   45472:	be d4 0a 01 00       	mov    esi,0x10ad4
   45477:	e8 dd d7 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   4547c:	be d4 0a 01 00       	mov    esi,0x10ad4
   45481:	e8 ce 31 00 00       	call   48654 <wrf_entry+0x286e4>
   45486:	e8 53 b0 fd ff       	call   204de <wrf_entry+0x56e>
   4548b:	e8 55 dd ff ff       	call   431e5 <wrf_entry+0x23275>
   45490:	e8 07 dc ff ff       	call   4309c <wrf_entry+0x2312c>
   45495:	e8 bf d7 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   4549a:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   4549f:	0f ba e0 07          	bt     eax,0x7
   454a3:	73 dc                	jae    45481 <wrf_entry+0x25511>
   454a5:	61                   	popa
   454a6:	c3                   	ret
# Define Keyboard bind slot 6 and cancel · object 1 offset 0x35877–0x359c6

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

00045877 <_binary_image_bin_start+0x35877>:
   45877:	60                   	pusha
   45878:	c7 05 6f 59 04 00 0a 	mov    DWORD PTR ds:0x4596f,0xa
   4587f:	00 00 00
   45882:	c7 05 6b 59 04 00 00 	mov    DWORD PTR ds:0x4596b,0x0
   45889:	00 00 00
   4588c:	8b ce                	mov    ecx,esi
   4588e:	be d4 0a 01 00       	mov    esi,0x10ad4
   45893:	e8 bc 2d 00 00       	call   48654 <wrf_entry+0x286e4>
   45898:	e8 41 ac fd ff       	call   204de <wrf_entry+0x56e>
   4589d:	e8 43 d9 ff ff       	call   431e5 <wrf_entry+0x23275>
   458a2:	e8 f5 d7 ff ff       	call   4309c <wrf_entry+0x2312c>
   458a7:	e8 ad d3 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   458ac:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   458b1:	0f ba e0 07          	bt     eax,0x7
   458b5:	73 dc                	jae    45893 <wrf_entry+0x25923>
   458b7:	e8 98 2d 00 00       	call   48654 <wrf_entry+0x286e4>
   458bc:	8b 59 04             	mov    ebx,DWORD PTR [ecx+0x4]
   458bf:	ba 13 26 01 00       	mov    edx,0x12613
   458c4:	e8 15 ac fd ff       	call   204de <wrf_entry+0x56e>
   458c9:	e8 17 d9 ff ff       	call   431e5 <wrf_entry+0x23275>
   458ce:	e8 c9 d7 ff ff       	call   4309c <wrf_entry+0x2312c>
   458d3:	a1 6b 59 04 00       	mov    eax,ds:0x4596b
   458d8:	2b 05 70 41 03 00    	sub    eax,DWORD PTR ds:0x34170
   458de:	83 f8 00             	cmp    eax,0x0
   458e1:	7f 07                	jg     458ea <wrf_entry+0x2597a>
   458e3:	a1 6f 59 04 00       	mov    eax,ds:0x4596f
   458e8:	87 da                	xchg   edx,ebx
   458ea:	a3 6b 59 04 00       	mov    ds:0x4596b,eax
   458ef:	89 59 04             	mov    DWORD PTR [ecx+0x4],ebx
   458f2:	be d4 0a 01 00       	mov    esi,0x10ad4
   458f7:	e8 5d d3 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   458fc:	e8 53 2d 00 00       	call   48654 <wrf_entry+0x286e4>
   45901:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   45906:	66 0f ba e0 07       	bt     ax,0x7
   4590b:	72 b7                	jb     458c4 <wrf_entry+0x25954>
   4590d:	a2 12 00 01 00       	mov    ds:0x10012,al
   45912:	be cb 3e 01 00       	mov    esi,0x13ecb
   45917:	0f b6 c0             	movzx  eax,al
   4591a:	e8 ec d8 ff ff       	call   4320b <wrf_entry+0x2329b>
   4591f:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45922:	80 38 9c             	cmp    BYTE PTR [eax],0x9c
   45925:	74 9d                	je     458c4 <wrf_entry+0x25954>
   45927:	e8 b2 ab fd ff       	call   204de <wrf_entry+0x56e>
   4592c:	e8 b4 d8 ff ff       	call   431e5 <wrf_entry+0x23275>
   45931:	e8 66 d7 ff ff       	call   4309c <wrf_entry+0x2312c>
   45936:	be d4 0a 01 00       	mov    esi,0x10ad4
   4593b:	e8 19 d3 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45940:	be d4 0a 01 00       	mov    esi,0x10ad4
   45945:	e8 0a 2d 00 00       	call   48654 <wrf_entry+0x286e4>
   4594a:	e8 8f ab fd ff       	call   204de <wrf_entry+0x56e>
   4594f:	e8 91 d8 ff ff       	call   431e5 <wrf_entry+0x23275>
   45954:	e8 43 d7 ff ff       	call   4309c <wrf_entry+0x2312c>
   45959:	e8 fb d2 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   4595e:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   45963:	0f ba e0 07          	bt     eax,0x7
   45967:	73 dc                	jae    45945 <wrf_entry+0x259d5>
   45969:	61                   	popa
   4596a:	c3                   	ret
	...
   45973:	50                   	push   eax
   45974:	a0 51 00 01 00       	mov    al,ds:0x10051
   45979:	a2 0d 00 01 00       	mov    ds:0x1000d,al
   4597e:	a0 52 00 01 00       	mov    al,ds:0x10052
   45983:	a2 0e 00 01 00       	mov    ds:0x1000e,al
   45988:	a0 53 00 01 00       	mov    al,ds:0x10053
   4598d:	a2 0f 00 01 00       	mov    ds:0x1000f,al
   45992:	a0 54 00 01 00       	mov    al,ds:0x10054
   45997:	a2 10 00 01 00       	mov    ds:0x10010,al
   4599c:	a0 55 00 01 00       	mov    al,ds:0x10055
   459a1:	a2 11 00 01 00       	mov    ds:0x10011,al
   459a6:	a0 56 00 01 00       	mov    al,ds:0x10056
   459ab:	a2 12 00 01 00       	mov    ds:0x10012,al
   459b0:	58                   	pop    eax
   459b1:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   459b8:	00 00 00
   459bb:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   459c2:	00 00 00
   459c5:	c3                   	ret
