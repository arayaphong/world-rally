
build/hiscore/retrace-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

001505b0 <hiscore_measure_display>:
  1505b0:	55                                              	push   ebp
  1505b1:	89 e5                                           	mov    ebp,esp
  1505b3:	57                                              	push   edi
  1505b4:	56                                              	push   esi
  1505b5:	53                                              	push   ebx
  1505b6:	83 ec 14                                        	sub    esp,0x14
  1505b9:	8b 5d 08                                        	mov    ebx,DWORD PTR [ebp+0x8]
  1505bc:	80 7b 22 00                                     	cmp    BYTE PTR [ebx+0x22],0x0
  1505c0:	0f 84 e7 00 00 00                               	je     1506ad <hiscore_measure_display+0xfd>
  1505c6:	b8 00 09 00 00                                  	mov    eax,0x900
  1505cb:	cd 31                                           	int    0x31
  1505cd:	83 e0 01                                        	and    eax,0x1
  1505d0:	80 cc 09                                        	or     ah,0x9
  1505d3:	89 45 e8                                        	mov    DWORD PTR [ebp-0x18],eax
  1505d6:	e4 21                                           	in     al,0x21
  1505d8:	88 45 e7                                        	mov    BYTE PTR [ebp-0x19],al
  1505db:	b0 fe                                           	mov    al,0xfe
  1505dd:	e6 21                                           	out    0x21,al
  1505df:	8b 83 84 09 00 00                               	mov    eax,DWORD PTR [ebx+0x984]
  1505e5:	89 45 ec                                        	mov    DWORD PTR [ebp-0x14],eax
  1505e8:	b8 00 00 0a 00                                  	mov    eax,0xa0000
  1505ed:	2b 83 9d 04 00 00                               	sub    eax,DWORD PTR [ebx+0x49d]
  1505f3:	89 45 f0                                        	mov    DWORD PTR [ebp-0x10],eax
  1505f6:	8b 7d ec                                        	mov    edi,DWORD PTR [ebp-0x14]
  1505f9:	b9 00 40 00 00                                  	mov    ecx,0x4000
  1505fe:	31 c0                                           	xor    eax,eax
  150600:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
  150602:	ba 02 00 00 00                                  	mov    edx,0x2
  150607:	89 55 e0                                        	mov    DWORD PTR [ebp-0x20],edx
  15060a:	b0 30                                           	mov    al,0x30
  15060c:	e6 43                                           	out    0x43,al
  15060e:	e8 74 f3 ff ff                                  	call   14f987 <wait_retrace_start>
  150613:	31 c0                                           	xor    eax,eax
  150615:	e6 40                                           	out    0x40,al
  150617:	e6 40                                           	out    0x40,al
  150619:	e8 69 f3 ff ff                                  	call   14f987 <wait_retrace_start>
  15061e:	e8 55 f3 ff ff                                  	call   14f978 <pit_elapsed>
  150623:	0f b7 c0                                        	movzx  eax,ax
  150626:	89 83 f2 33 02 00                               	mov    DWORD PTR [ebx+0x233f2],eax
  15062c:	e8 56 f3 ff ff                                  	call   14f987 <wait_retrace_start>
  150631:	31 c0                                           	xor    eax,eax
  150633:	e6 40                                           	out    0x40,al
  150635:	e6 40                                           	out    0x40,al
  150637:	8b 75 ec                                        	mov    esi,DWORD PTR [ebp-0x14]
  15063a:	8b 7d f0                                        	mov    edi,DWORD PTR [ebp-0x10]
  15063d:	b9 00 40 00 00                                  	mov    ecx,0x4000
  150642:	f3 a5                                           	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
  150644:	e8 2f f3 ff ff                                  	call   14f978 <pit_elapsed>
  150649:	0f b7 c8                                        	movzx  ecx,ax
  15064c:	89 8b f6 33 02 00                               	mov    DWORD PTR [ebx+0x233f6],ecx
  150652:	83 7d e0 01                                     	cmp    DWORD PTR [ebp-0x20],0x1
  150656:	74 07                                           	je     15065f <hiscore_measure_display+0xaf>
  150658:	ba 01 00 00 00                                  	mov    edx,0x1
  15065d:	eb a8                                           	jmp    150607 <hiscore_measure_display+0x57>
  15065f:	85 c9                                           	test   ecx,ecx
  150661:	74 1b                                           	je     15067e <hiscore_measure_display+0xce>
  150663:	8b 83 f2 33 02 00                               	mov    eax,DWORD PTR [ebx+0x233f2]
  150669:	c1 e0 10                                        	shl    eax,0x10
  15066c:	31 d2                                           	xor    edx,edx
  15066e:	f7 f1                                           	div    ecx
  150670:	ba 00 00 01 00                                  	mov    edx,0x10000
  150675:	3d ff ff 00 00                                  	cmp    eax,0xffff
  15067a:	76 15                                           	jbe    150691 <hiscore_measure_display+0xe1>
  15067c:	eb 05                                           	jmp    150683 <hiscore_measure_display+0xd3>
  15067e:	b8 00 10 0e 00                                  	mov    eax,0xe1000
  150683:	89 c2                                           	mov    edx,eax
  150685:	3d 00 10 0e 00                                  	cmp    eax,0xe1000
  15068a:	76 05                                           	jbe    150691 <hiscore_measure_display+0xe1>
  15068c:	ba 00 10 0e 00                                  	mov    edx,0xe1000
  150691:	89 93 fa 33 02 00                               	mov    DWORD PTR [ebx+0x233fa],edx
  150697:	8b 7d f0                                        	mov    edi,DWORD PTR [ebp-0x10]
  15069a:	b9 00 40 00 00                                  	mov    ecx,0x4000
  15069f:	31 c0                                           	xor    eax,eax
  1506a1:	f3 ab                                           	rep stos DWORD PTR es:[edi],eax
  1506a3:	8a 45 e7                                        	mov    al,BYTE PTR [ebp-0x19]
  1506a6:	e6 21                                           	out    0x21,al
  1506a8:	8b 45 e8                                        	mov    eax,DWORD PTR [ebp-0x18]
  1506ab:	cd 31                                           	int    0x31
  1506ad:	83 c4 14                                        	add    esp,0x14
  1506b0:	5b                                              	pop    ebx
  1506b1:	5e                                              	pop    esi
  1506b2:	5f                                              	pop    edi
  1506b3:	5d                                              	pop    ebp
  1506b4:	c3                                              	ret

build/hiscore/retrace-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

001506b5 <hiscore_configure_split>:
  1506b5:	55                                              	push   ebp
  1506b6:	89 e5                                           	mov    ebp,esp
  1506b8:	57                                              	push   edi
  1506b9:	56                                              	push   esi
  1506ba:	53                                              	push   ebx
  1506bb:	8b 4d 08                                        	mov    ecx,DWORD PTR [ebp+0x8]
  1506be:	80 79 22 00                                     	cmp    BYTE PTR [ecx+0x22],0x0
  1506c2:	74 48                                           	je     15070c <hiscore_configure_split+0x57>
  1506c4:	66 8b 81 10 45 01 00                            	mov    ax,WORD PTR [ecx+0x14510]
  1506cb:	89 c3                                           	mov    ebx,eax
  1506cd:	66 d1 eb                                        	shr    bx,1
  1506d0:	80 b9 61 13 02 00 00                            	cmp    BYTE PTR [ecx+0x21361],0x0
  1506d7:	74 12                                           	je     1506eb <hiscore_configure_split+0x36>
  1506d9:	66 3b 99 a9 13 02 00                            	cmp    bx,WORD PTR [ecx+0x213a9]
  1506e0:	73 09                                           	jae    1506eb <hiscore_configure_split+0x36>
  1506e2:	66 2b 81 a9 13 02 00                            	sub    ax,WORD PTR [ecx+0x213a9]
  1506e9:	89 c3                                           	mov    ebx,eax
  1506eb:	0f b7 c3                                        	movzx  eax,bx
  1506ee:	8b 91 fa 33 02 00                               	mov    edx,DWORD PTR [ecx+0x233fa]
  1506f4:	8d b2 00 00 ff ff                               	lea    esi,[edx-0x10000]
  1506fa:	bf 00 38 0d 00                                  	mov    edi,0xd3800
  1506ff:	f7 e6                                           	mul    esi
  150701:	f7 f7                                           	div    edi
  150703:	29 c3                                           	sub    ebx,eax
  150705:	66 89 99 45 2f 02 00                            	mov    WORD PTR [ecx+0x22f45],bx
  15070c:	5b                                              	pop    ebx
  15070d:	5e                                              	pop    esi
  15070e:	5f                                              	pop    edi
  15070f:	5d                                              	pop    ebp
  150710:	c3                                              	ret
