
build/hiscore/irq0-fallback-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f9bd <irq0_vector>:
  14f9bd:	55                                              	push   ebp
  14f9be:	89 e5                                           	mov    ebp,esp
  14f9c0:	57                                              	push   edi
  14f9c1:	56                                              	push   esi
  14f9c2:	53                                              	push   ebx
  14f9c3:	89 d7                                           	mov    edi,edx
  14f9c5:	89 ce                                           	mov    esi,ecx
  14f9c7:	bb 08 00 00 00                                  	mov    ebx,0x8
  14f9cc:	8b 0a                                           	mov    ecx,DWORD PTR [edx]
  14f9ce:	8b 16                                           	mov    edx,DWORD PTR [esi]
  14f9d0:	cd 31                                           	int    0x31
  14f9d2:	0f 93 c0                                        	setae  al
  14f9d5:	0f b6 c0                                        	movzx  eax,al
  14f9d8:	89 0f                                           	mov    DWORD PTR [edi],ecx
  14f9da:	89 16                                           	mov    DWORD PTR [esi],edx
  14f9dc:	5b                                              	pop    ebx
  14f9dd:	5e                                              	pop    esi
  14f9de:	5f                                              	pop    edi
  14f9df:	5d                                              	pop    ebp
  14f9e0:	c3                                              	ret

build/hiscore/irq0-fallback-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f9e1 <install_irq0>:
  14f9e1:	55                                              	push   ebp
  14f9e2:	89 e5                                           	mov    ebp,esp
  14f9e4:	56                                              	push   esi
  14f9e5:	53                                              	push   ebx
  14f9e6:	83 ec 0c                                        	sub    esp,0xc
  14f9e9:	89 c3                                           	mov    ebx,eax
  14f9eb:	89 55 ec                                        	mov    DWORD PTR [ebp-0x14],edx
  14f9ee:	31 c0                                           	xor    eax,eax
  14f9f0:	89 45 f0                                        	mov    DWORD PTR [ebp-0x10],eax
  14f9f3:	89 45 f4                                        	mov    DWORD PTR [ebp-0xc],eax
  14f9f6:	8d 4d f4                                        	lea    ecx,[ebp-0xc]
  14f9f9:	8d 55 f0                                        	lea    edx,[ebp-0x10]
  14f9fc:	b8 04 02 00 00                                  	mov    eax,0x204
  14fa01:	e8 b7 ff ff ff                                  	call   14f9bd <irq0_vector>
  14fa06:	85 c0                                           	test   eax,eax
  14fa08:	74 32                                           	je     14fa3c <install_irq0+0x5b>
  14fa0a:	8b 75 f0                                        	mov    esi,DWORD PTR [ebp-0x10]
  14fa0d:	66 8c c8                                        	mov    ax,cs
  14fa10:	89 45 f0                                        	mov    DWORD PTR [ebp-0x10],eax
  14fa13:	8d 4d ec                                        	lea    ecx,[ebp-0x14]
  14fa16:	8d 55 f0                                        	lea    edx,[ebp-0x10]
  14fa19:	b8 05 02 00 00                                  	mov    eax,0x205
  14fa1e:	e8 9a ff ff ff                                  	call   14f9bd <irq0_vector>
  14fa23:	85 c0                                           	test   eax,eax
  14fa25:	74 15                                           	je     14fa3c <install_irq0+0x5b>
  14fa27:	8b 45 f4                                        	mov    eax,DWORD PTR [ebp-0xc]
  14fa2a:	89 83 0a 45 01 00                               	mov    DWORD PTR [ebx+0x1450a],eax
  14fa30:	66 89 b3 0e 45 01 00                            	mov    WORD PTR [ebx+0x1450e],si
  14fa37:	b8 01 00 00 00                                  	mov    eax,0x1
  14fa3c:	83 c4 0c                                        	add    esp,0xc
  14fa3f:	5b                                              	pop    ebx
  14fa40:	5e                                              	pop    esi
  14fa41:	5d                                              	pop    ebp
  14fa42:	c3                                              	ret

build/hiscore/irq0-fallback-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

001507cb <hiscore_timer_start>:
  1507cb:	55                                              	push   ebp
  1507cc:	89 e5                                           	mov    ebp,esp
  1507ce:	56                                              	push   esi
  1507cf:	53                                              	push   ebx
  1507d0:	8b 75 08                                        	mov    esi,DWORD PTR [ebp+0x8]
  1507d3:	b8 00 09 00 00                                  	mov    eax,0x900
  1507d8:	cd 31                                           	int    0x31
  1507da:	83 e0 01                                        	and    eax,0x1
  1507dd:	80 cc 09                                        	or     ah,0x9
  1507e0:	89 c3                                           	mov    ebx,eax
  1507e2:	8b 55 0c                                        	mov    edx,DWORD PTR [ebp+0xc]
  1507e5:	89 f0                                           	mov    eax,esi
  1507e7:	e8 f5 f1 ff ff                                  	call   14f9e1 <install_irq0>
  1507ec:	85 c0                                           	test   eax,eax
  1507ee:	75 19                                           	jne    150809 <hiscore_timer_start+0x3e>
  1507f0:	8d 96 b1 2d 02 00                               	lea    edx,[esi+0x22db1]
  1507f6:	89 f0                                           	mov    eax,esi
  1507f8:	e8 e4 f1 ff ff                                  	call   14f9e1 <install_irq0>
  1507fd:	89 c2                                           	mov    edx,eax
  1507ff:	85 c0                                           	test   eax,eax
  150801:	75 06                                           	jne    150809 <hiscore_timer_start+0x3e>
  150803:	89 d8                                           	mov    eax,ebx
  150805:	cd 31                                           	int    0x31
  150807:	eb 62                                           	jmp    15086b <hiscore_timer_start+0xa0>
  150809:	b0 30                                           	mov    al,0x30
  15080b:	e6 43                                           	out    0x43,al
  15080d:	31 c0                                           	xor    eax,eax
  15080f:	e6 40                                           	out    0x40,al
  150811:	b0 41                                           	mov    al,0x41
  150813:	e6 40                                           	out    0x40,al
  150815:	b0 30                                           	mov    al,0x30
  150817:	e6 43                                           	out    0x43,al
  150819:	e8 8a f1 ff ff                                  	call   14f9a8 <wait_retrace_start>
  15081e:	31 c0                                           	xor    eax,eax
  150820:	e6 40                                           	out    0x40,al
  150822:	e6 40                                           	out    0x40,al
  150824:	e8 7f f1 ff ff                                  	call   14f9a8 <wait_retrace_start>
  150829:	e8 6b f1 ff ff                                  	call   14f999 <pit_elapsed>
  15082e:	8d 88 40 ff ff ff                               	lea    ecx,[eax-0xc0]
  150834:	66 89 8e 10 45 01 00                            	mov    WORD PTR [esi+0x14510],cx
  15083b:	ba da 03 00 00                                  	mov    edx,0x3da
  150840:	ec                                              	in     al,dx
  150841:	a8 08                                           	test   al,0x8
  150843:	74 fb                                           	je     150840 <hiscore_timer_start+0x75>
  150845:	ba da 03 00 00                                  	mov    edx,0x3da
  15084a:	ec                                              	in     al,dx
  15084b:	a8 08                                           	test   al,0x8
  15084d:	75 fb                                           	jne    15084a <hiscore_timer_start+0x7f>
  15084f:	88 c8                                           	mov    al,cl
  150851:	e6 40                                           	out    0x40,al
  150853:	89 c8                                           	mov    eax,ecx
  150855:	66 c1 e8 08                                     	shr    ax,0x8
  150859:	e6 40                                           	out    0x40,al
  15085b:	e4 21                                           	in     al,0x21
  15085d:	83 e0 fe                                        	and    eax,0xfffffffe
  150860:	e6 21                                           	out    0x21,al
  150862:	89 d8                                           	mov    eax,ebx
  150864:	cd 31                                           	int    0x31
  150866:	ba 01 00 00 00                                  	mov    edx,0x1
  15086b:	89 d0                                           	mov    eax,edx
  15086d:	5b                                              	pop    ebx
  15086e:	5e                                              	pop    esi
  15086f:	5d                                              	pop    ebp
  150870:	c3                                              	ret

build/hiscore/irq0-fallback-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00150871 <hiscore_timer_stop>:
  150871:	55                                              	push   ebp
  150872:	89 e5                                           	mov    ebp,esp
  150874:	53                                              	push   ebx
  150875:	83 ec 08                                        	sub    esp,0x8
  150878:	8b 55 08                                        	mov    edx,DWORD PTR [ebp+0x8]
  15087b:	b8 00 09 00 00                                  	mov    eax,0x900
  150880:	cd 31                                           	int    0x31
  150882:	89 c3                                           	mov    ebx,eax
  150884:	0f b7 82 0e 45 01 00                            	movzx  eax,WORD PTR [edx+0x1450e]
  15088b:	89 45 f4                                        	mov    DWORD PTR [ebp-0xc],eax
  15088e:	8b 82 0a 45 01 00                               	mov    eax,DWORD PTR [edx+0x1450a]
  150894:	89 45 f8                                        	mov    DWORD PTR [ebp-0x8],eax
  150897:	8d 4d f8                                        	lea    ecx,[ebp-0x8]
  15089a:	8d 55 f4                                        	lea    edx,[ebp-0xc]
  15089d:	b8 05 02 00 00                                  	mov    eax,0x205
  1508a2:	e8 16 f1 ff ff                                  	call   14f9bd <irq0_vector>
  1508a7:	b0 36                                           	mov    al,0x36
  1508a9:	e6 43                                           	out    0x43,al
  1508ab:	31 c0                                           	xor    eax,eax
  1508ad:	e6 40                                           	out    0x40,al
  1508af:	e6 40                                           	out    0x40,al
  1508b1:	89 d8                                           	mov    eax,ebx
  1508b3:	83 e0 01                                        	and    eax,0x1
  1508b6:	80 cc 09                                        	or     ah,0x9
  1508b9:	cd 31                                           	int    0x31
  1508bb:	5a                                              	pop    edx
  1508bc:	59                                              	pop    ecx
  1508bd:	5b                                              	pop    ebx
  1508be:	5d                                              	pop    ebp
  1508bf:	c3                                              	ret
