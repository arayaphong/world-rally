
reference.elf:     file format elf32-i386


Disassembly of section .text:

0003227a <_binary_image_bin_start+0x2227a>:
   3227a:	83 3d a1 26 06 00 00 	cmp    DWORD PTR ds:0x626a1,0x0
   32281:	74 51                	je     322d4 <wrf_entry+0x21c98>
   32283:	8b 3d 21 00 01 00    	mov    edi,DWORD PTR ds:0x10021
   32289:	8b 0d 89 07 01 00    	mov    ecx,DWORD PTR ds:0x10789
   3228f:	2b cf                	sub    ecx,edi
   32291:	ba 72 25 06 00       	mov    edx,0x62572
   32296:	e8 5b 67 03 00       	call   689f6 <wrf_entry+0x583ba>
   3229b:	73 15                	jae    322b2 <wrf_entry+0x21c76>
   3229d:	c7 05 55 21 03 00 04 	mov    DWORD PTR ds:0x32155,0x4
   322a4:	00 00 00
   322a7:	01 05 55 21 03 00    	add    DWORD PTR ds:0x32155,eax
   322ad:	e9 85 01 00 00       	jmp    32437 <wrf_entry+0x21dfb>
   322b2:	01 05 21 00 01 00    	add    DWORD PTR ds:0x10021,eax
   322b8:	e8 b9 68 03 00       	call   68b76 <wrf_entry+0x5853a>
   322bd:	73 0f                	jae    322ce <wrf_entry+0x21c92>
   322bf:	c7 05 55 21 03 00 06 	mov    DWORD PTR ds:0x32155,0x6
   322c6:	00 00 00
   322c9:	e9 69 01 00 00       	jmp    32437 <wrf_entry+0x21dfb>
   322ce:	01 05 21 00 01 00    	add    DWORD PTR ds:0x10021,eax
   322d4:	e4 21                	in     al,0x21
   322d6:	0c 02                	or     al,0x2
   322d8:	e6 21                	out    0x21,al
   322da:	e4 a1                	in     al,0xa1
   322dc:	0c 10                	or     al,0x10
   322de:	e6 a1                	out    0xa1,al
   322e0:	e8 d2 07 00 00       	call   32ab7 <wrf_entry+0x2247b>
   322e5:	83 3d e3 16 03 00 00 	cmp    DWORD PTR ds:0x316e3,0x0
   322ec:	74 31                	je     3231f <wrf_entry+0x21ce3>
   322ee:	e8 85 f3 ff ff       	call   31678 <wrf_entry+0x2103c>
   322f3:	83 3d 55 21 03 00 14 	cmp    DWORD PTR ds:0x32155,0x14
   322fa:	7d 10                	jge    3230c <wrf_entry+0x21cd0>
   322fc:	e8 54 f3 ff ff       	call   31655 <wrf_entry+0x21019>
   32301:	83 3d 55 21 03 00 14 	cmp    DWORD PTR ds:0x32155,0x14
   32308:	7d 02                	jge    3230c <wrf_entry+0x21cd0>
   3230a:	eb 13                	jmp    3231f <wrf_entry+0x21ce3>
   3230c:	c6 05 d0 23 03 00 01 	mov    BYTE PTR ds:0x323d0,0x1
   32313:	c6 05 ce 23 03 00 00 	mov    BYTE PTR ds:0x323ce,0x0
   3231a:	e9 ca 00 00 00       	jmp    323e9 <wrf_entry+0x21dad>
   3231f:	80 3d 2d 1a 03 00 13 	cmp    BYTE PTR ds:0x31a2d,0x13
   32326:	eb 0c                	jmp    32334 <wrf_entry+0x21cf8>
   32328:	c7 05 55 21 03 00 19 	mov    DWORD PTR ds:0x32155,0x19
   3232f:	00 00 00
   32332:	eb d8                	jmp    3230c <wrf_entry+0x21cd0>
   32334:	c7                   	.byte 0xc7
   32335:	05                   	.byte 0x5
   32336:	94                   	xchg   esp,eax
   32337:	26                   	es

reference.elf:     file format elf32-i386


Disassembly of section .text:

000323d1 <_binary_image_bin_start+0x223d1>:
   323d1:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   323d8:	74 0a                	je     323e4 <wrf_entry+0x21da8>
   323da:	e8 03 6d 03 00       	call   690e2 <wrf_entry+0x58aa6>
   323df:	e8 ab 65 03 00       	call   6898f <wrf_entry+0x58353>
   323e4:	e8 37 e6 fd ff       	call   10a20 <wrf_entry+0x3e4>
   323e9:	83 3d 55 21 03 00 14 	cmp    DWORD PTR ds:0x32155,0x14
   323f0:	74 1d                	je     3240f <wrf_entry+0x21dd3>
   323f2:	83 3d e3 16 03 00 00 	cmp    DWORD PTR ds:0x316e3,0x0
   323f9:	74 14                	je     3240f <wrf_entry+0x21dd3>
   323fb:	e8 82 00 00 00       	call   32482 <wrf_entry+0x21e46>
   32400:	e8 6d f2 ff ff       	call   31672 <wrf_entry+0x21036>
   32405:	e8 cf f4 ff ff       	call   318d9 <wrf_entry+0x2129d>
   3240a:	e8 c9 f2 ff ff       	call   316d8 <wrf_entry+0x2109c>
   3240f:	80 3d ce 23 03 00 01 	cmp    BYTE PTR ds:0x323ce,0x1
   32416:	75 0c                	jne    32424 <wrf_entry+0x21de8>
   32418:	c6 05 ce 23 03 00 00 	mov    BYTE PTR ds:0x323ce,0x0
   3241f:	e9 e4 fd ff ff       	jmp    32208 <wrf_entry+0x21bcc>
   32424:	83 3d 55 21 03 00 14 	cmp    DWORD PTR ds:0x32155,0x14
   3242b:	7d 0a                	jge    32437 <wrf_entry+0x21dfb>
   3242d:	c7 05 55 21 03 00 00 	mov    DWORD PTR ds:0x32155,0x0
   32434:	00 00 00
   32437:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   3243e:	74 05                	je     32445 <wrf_entry+0x21e09>
   32440:	e8 65 64 03 00       	call   688aa <wrf_entry+0x5826e>
   32445:	fb                   	sti
   32446:	b0 00                	mov    al,0x0
   32448:	e6 21                	out    0x21,al
   3244a:	e8 a5 e4 fd ff       	call   108f4 <wrf_entry+0x2b8>
   3244f:	e8 0d e5 fd ff       	call   10961 <wrf_entry+0x325>
   32454:	e8 6e e3 fd ff       	call   107c7 <wrf_entry+0x18b>
   32459:	a1 55 21 03 00       	mov    eax,ds:0x32155
   3245e:	8b 14 85 9c 1d 03 00 	mov    edx,DWORD PTR [eax*4+0x31d9c]
   32465:	83 f8 00             	cmp    eax,0x0
   32468:	0f 84 82 e4 fd ff    	je     108f0 <wrf_entry+0x2b4>
   3246e:	66 50                	push   ax
   32470:	66 b8 03 00          	mov    ax,0x3
   32474:	cd 10                	int    0x10
   32476:	e8 44 e7 fd ff       	call   10bbf <wrf_entry+0x583>
   3247b:	66 58                	pop    ax
   3247d:	e9 6e e4 fd ff       	jmp    108f0 <wrf_entry+0x2b4>

reference.elf:     file format elf32-i386


Disassembly of section .text:

00068ec4 <_binary_image_bin_start+0x58ec4>:
   68ec4:	60                   	pusha
   68ec5:	b8 00 01 00 00       	mov    eax,0x100
   68eca:	8b 1d 5c 24 06 00    	mov    ebx,DWORD PTR ds:0x6245c
   68ed0:	83 c3 10             	add    ebx,0x10
   68ed3:	d1 e3                	shl    ebx,1
   68ed5:	c1 eb 04             	shr    ebx,0x4
   68ed8:	cd 31                	int    0x31
   68eda:	66 a3 c0 8e 06 00    	mov    ds:0x68ec0,ax
   68ee0:	66 89 15 c2 8e 06 00 	mov    WORD PTR ds:0x68ec2,dx
   68ee7:	0f 82 b5 00 00 00    	jb     68fa2 <wrf_entry+0x58966>
   68eed:	66                   	data16
   68eee:	b8                   	.byte 0xb8
