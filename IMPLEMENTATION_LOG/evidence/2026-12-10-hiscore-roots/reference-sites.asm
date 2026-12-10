
build/hiscore/roots-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00023370 <.data+0x23370>:
   23370:	51                                              	push   ecx
   23371:	57                                              	push   edi
   23372:	b9 00 04 00 00                                  	mov    ecx,0x400
   23377:	38 07                                           	cmp    BYTE PTR [edi],al
   23379:	74 06                                           	je     0x23381
   2337b:	47                                              	inc    edi
   2337c:	49                                              	dec    ecx
   2337d:	75 f8                                           	jne    0x23377
   2337f:	eb 05                                           	jmp    0x23386
   23381:	8b c7                                           	mov    eax,edi
   23383:	5f                                              	pop    edi
   23384:	59                                              	pop    ecx
   23385:	c3                                              	ret
   23386:	b8 00 00 00 00                                  	mov    eax,0x0
   2338b:	5f                                              	pop    edi
   2338c:	59                                              	pop    ecx
   2338d:	c3                                              	ret

build/hiscore/roots-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

0002354b <.data+0x2354b>:
   2354b:	60                                              	pusha
   2354c:	ba 2d 33 03 00                                  	mov    edx,0x3332d
   23551:	e8 ac cf fd ff                                  	call   0x502
   23556:	ba 2d 31 03 00                                  	mov    edx,0x3312d
   2355b:	b9 00 02 00 00                                  	mov    ecx,0x200
   23560:	e8 4f d0 fd ff                                  	call   0x5b4
   23565:	e8 f7 cf fd ff                                  	call   0x561
   2356a:	bf 2d 31 03 00                                  	mov    edi,0x3312d
   2356f:	89 3d 37 33 03 00                               	mov    DWORD PTR ds:0x33337,edi
   23575:	b0 0d                                           	mov    al,0xd
   23577:	e8 f4 fd ff ff                                  	call   0x23370
   2357c:	8b f8                                           	mov    edi,eax
   2357e:	c6 07 00                                        	mov    BYTE PTR [edi],0x0
   23581:	83 c7 02                                        	add    edi,0x2
   23584:	89 3d 3b 33 03 00                               	mov    DWORD PTR ds:0x3333b,edi
   2358a:	b0 0d                                           	mov    al,0xd
   2358c:	e8 df fd ff ff                                  	call   0x23370
   23591:	8b f8                                           	mov    edi,eax
   23593:	c6 07 00                                        	mov    BYTE PTR [edi],0x0
   23596:	83 c7 02                                        	add    edi,0x2
   23599:	61                                              	popa
   2359a:	c3                                              	ret
