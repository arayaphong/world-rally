
build/road/phase-1-3-9/steering-c/release-final/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019a180 <road_steering_coefficients_abi>:
  19a180:	60                   	pusha
  19a181:	55                   	push   ebp
  19a182:	56                   	push   esi
  19a183:	e8 79 00 00 00       	call   19a201 <road_steering_coefficients>
  19a188:	83 c4 08             	add    esp,0x8
  19a18b:	61                   	popa
  19a18c:	e9 ea 65 eb ff       	jmp    5077b <road_steering_coefficients_resume>

0019a191 <road_steering_clamp_abi>:
  19a191:	60                   	pusha
  19a192:	56                   	push   esi
  19a193:	e8 c2 00 00 00       	call   19a25a <road_steering_clamp_drag>
  19a198:	83 c4 04             	add    esp,0x4
  19a19b:	61                   	popa
  19a19c:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
  19a19f:	e9 53 67 eb ff       	jmp    508f7 <road_steering_clamp_resume>

0019a1a4 <road_steering_decay_abi>:
  19a1a4:	60                   	pusha
  19a1a5:	e8 00 00 00 00       	call   19a1aa <road_steering_decay_abi+0x6>
  19a1aa:	58                   	pop    eax
  19a1ab:	2d aa a1 19 00       	sub    eax,0x19a1aa
  19a1b0:	ff b0 00 42 01 00    	push   DWORD PTR [eax+0x14200]
  19a1b6:	57                   	push   edi
  19a1b7:	56                   	push   esi
  19a1b8:	e8 b0 00 00 00       	call   19a26d <road_steering_decay>
  19a1bd:	83 c4 0c             	add    esp,0xc
  19a1c0:	61                   	popa
  19a1c1:	e9 92 6b eb ff       	jmp    50d58 <road_steering_decay_resume>

0019a1c6 <road_steering_abi>:
  19a1c6:	60                   	pusha
  19a1c7:	6a 01                	push   0x1
  19a1c9:	eb 03                	jmp    19a1ce <road_steering_bypass_abi+0x3>

0019a1cb <road_steering_bypass_abi>:
  19a1cb:	60                   	pusha
  19a1cc:	6a 00                	push   0x0
  19a1ce:	e8 00 00 00 00       	call   19a1d3 <road_steering_bypass_abi+0x8>
  19a1d3:	58                   	pop    eax
  19a1d4:	2d d3 a1 19 00       	sub    eax,0x19a1d3
  19a1d9:	ff b0 00 42 01 00    	push   DWORD PTR [eax+0x14200]
  19a1df:	57                   	push   edi
  19a1e0:	55                   	push   ebp
  19a1e1:	56                   	push   esi
  19a1e2:	e8 16 01 00 00       	call   19a2fd <road_steering_update>
  19a1e7:	83 c4 14             	add    esp,0x14
  19a1ea:	89 44 24 08          	mov    DWORD PTR [esp+0x8],eax
  19a1ee:	61                   	popa
  19a1ef:	e9 f1 72 eb ff       	jmp    514e5 <road_steering_resume>

0019a1f4 <road_steering_idiv>:
  19a1f4:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  19a1f8:	8b 54 24 08          	mov    edx,DWORD PTR [esp+0x8]
  19a1fc:	f7 7c 24 0c          	idiv   DWORD PTR [esp+0xc]
  19a200:	c3                   	ret

0019a201 <road_steering_coefficients>:
  19a201:	55                   	push   ebp
  19a202:	89 e5                	mov    ebp,esp
  19a204:	56                   	push   esi
  19a205:	53                   	push   ebx
  19a206:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19a209:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19a20c:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19a20f:	ff 73 34             	push   DWORD PTR [ebx+0x34]
  19a212:	89 c2                	mov    edx,eax
  19a214:	c1 fa 10             	sar    edx,0x10
  19a217:	52                   	push   edx
  19a218:	c1 e0 10             	shl    eax,0x10
  19a21b:	50                   	push   eax
  19a21c:	e8 d3 ff ff ff       	call   19a1f4 <road_steering_idiv>
  19a221:	83 c4 0c             	add    esp,0xc
  19a224:	f7 c6 01 00 00 00    	test   esi,0x1
  19a22a:	74 13                	je     19a23f <road_steering_coefficients+0x3e>
  19a22c:	8b 53 54             	mov    edx,DWORD PTR [ebx+0x54]
  19a22f:	0f ba e6 1d          	bt     esi,0x1d
  19a233:	72 07                	jb     19a23c <road_steering_coefficients+0x3b>
  19a235:	89 d1                	mov    ecx,edx
  19a237:	c1 f9 02             	sar    ecx,0x2
  19a23a:	01 ca                	add    edx,ecx
  19a23c:	89 53 5c             	mov    DWORD PTR [ebx+0x5c],edx
  19a23f:	8b 4b 58             	mov    ecx,DWORD PTR [ebx+0x58]
  19a242:	f7 e9                	imul   ecx
  19a244:	89 c6                	mov    esi,eax
  19a246:	0f ac d6 10          	shrd   esi,edx,0x10
  19a24a:	39 ce                	cmp    esi,ecx
  19a24c:	7e 02                	jle    19a250 <road_steering_coefficients+0x4f>
  19a24e:	89 ce                	mov    esi,ecx
  19a250:	89 73 50             	mov    DWORD PTR [ebx+0x50],esi
  19a253:	8d 65 f8             	lea    esp,[ebp-0x8]
  19a256:	5b                   	pop    ebx
  19a257:	5e                   	pop    esi
  19a258:	5d                   	pop    ebp
  19a259:	c3                   	ret

0019a25a <road_steering_clamp_drag>:
  19a25a:	55                   	push   ebp
  19a25b:	89 e5                	mov    ebp,esp
  19a25d:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19a260:	8b 50 2c             	mov    edx,DWORD PTR [eax+0x2c]
  19a263:	3b 50 40             	cmp    edx,DWORD PTR [eax+0x40]
  19a266:	7d 03                	jge    19a26b <road_steering_clamp_drag+0x11>
  19a268:	89 50 40             	mov    DWORD PTR [eax+0x40],edx
  19a26b:	5d                   	pop    ebp
  19a26c:	c3                   	ret

0019a26d <road_steering_decay>:
  19a26d:	55                   	push   ebp
  19a26e:	89 e5                	mov    ebp,esp
  19a270:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19a273:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
  19a276:	39 50 14             	cmp    DWORD PTR [eax+0x14],edx
  19a279:	74 14                	je     19a28f <road_steering_decay+0x22>
  19a27b:	31 c9                	xor    ecx,ecx
  19a27d:	89 88 8c 00 00 00    	mov    DWORD PTR [eax+0x8c],ecx
  19a283:	89 88 90 00 00 00    	mov    DWORD PTR [eax+0x90],ecx
  19a289:	89 88 94 00 00 00    	mov    DWORD PTR [eax+0x94],ecx
  19a28f:	89 50 14             	mov    DWORD PTR [eax+0x14],edx
  19a292:	8b 90 94 00 00 00    	mov    edx,DWORD PTR [eax+0x94]
  19a298:	85 d2                	test   edx,edx
  19a29a:	74 30                	je     19a2cc <road_steering_decay+0x5f>
  19a29c:	8b 4d 10             	mov    ecx,DWORD PTR [ebp+0x10]
  19a29f:	c1 e1 10             	shl    ecx,0x10
  19a2a2:	85 d2                	test   edx,edx
  19a2a4:	7f 0a                	jg     19a2b0 <road_steering_decay+0x43>
  19a2a6:	01 ca                	add    edx,ecx
  19a2a8:	85 d2                	test   edx,edx
  19a2aa:	7e 0f                	jle    19a2bb <road_steering_decay+0x4e>
  19a2ac:	31 d2                	xor    edx,edx
  19a2ae:	eb 0b                	jmp    19a2bb <road_steering_decay+0x4e>
  19a2b0:	29 ca                	sub    edx,ecx
  19a2b2:	89 d1                	mov    ecx,edx
  19a2b4:	f7 d1                	not    ecx
  19a2b6:	c1 f9 1f             	sar    ecx,0x1f
  19a2b9:	21 ca                	and    edx,ecx
  19a2bb:	89 90 94 00 00 00    	mov    DWORD PTR [eax+0x94],edx
  19a2c1:	8b 90 90 00 00 00    	mov    edx,DWORD PTR [eax+0x90]
  19a2c7:	2b 50 4c             	sub    edx,DWORD PTR [eax+0x4c]
  19a2ca:	eb 29                	jmp    19a2f5 <road_steering_decay+0x88>
  19a2cc:	8b 90 8c 00 00 00    	mov    edx,DWORD PTR [eax+0x8c]
  19a2d2:	85 d2                	test   edx,edx
  19a2d4:	74 25                	je     19a2fb <road_steering_decay+0x8e>
  19a2d6:	7f 0e                	jg     19a2e6 <road_steering_decay+0x79>
  19a2d8:	81 c2 00 20 00 00    	add    edx,0x2000
  19a2de:	85 d2                	test   edx,edx
  19a2e0:	7e 13                	jle    19a2f5 <road_steering_decay+0x88>
  19a2e2:	31 d2                	xor    edx,edx
  19a2e4:	eb 0f                	jmp    19a2f5 <road_steering_decay+0x88>
  19a2e6:	81 ea 00 20 00 00    	sub    edx,0x2000
  19a2ec:	89 d1                	mov    ecx,edx
  19a2ee:	f7 d1                	not    ecx
  19a2f0:	c1 f9 1f             	sar    ecx,0x1f
  19a2f3:	21 ca                	and    edx,ecx
  19a2f5:	89 90 8c 00 00 00    	mov    DWORD PTR [eax+0x8c],edx
  19a2fb:	5d                   	pop    ebp
  19a2fc:	c3                   	ret

0019a2fd <road_steering_update>:
  19a2fd:	55                   	push   ebp
  19a2fe:	89 e5                	mov    ebp,esp
  19a300:	57                   	push   edi
  19a301:	56                   	push   esi
  19a302:	53                   	push   ebx
  19a303:	83 ec 08             	sub    esp,0x8
  19a306:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19a309:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19a30c:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19a30f:	83 7d 18 00          	cmp    DWORD PTR [ebp+0x18],0x0
  19a313:	74 0e                	je     19a323 <road_steering_update+0x26>
  19a315:	85 c0                	test   eax,eax
  19a317:	75 0a                	jne    19a323 <road_steering_update+0x26>
  19a319:	31 ff                	xor    edi,edi
  19a31b:	89 7b 4c             	mov    DWORD PTR [ebx+0x4c],edi
  19a31e:	e9 62 01 00 00       	jmp    19a485 <road_steering_update+0x188>
  19a323:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
  19a326:	81 e2 00 00 00 c0    	and    edx,0xc0000000
  19a32c:	81 fa 00 00 00 c0    	cmp    edx,0xc0000000
  19a332:	75 13                	jne    19a347 <road_steering_update+0x4a>
  19a334:	81 65 0c ff ff ff 3f 	and    DWORD PTR [ebp+0xc],0x3fffffff
  19a33b:	81 a3 cc 00 00 00 ff 	and    DWORD PTR [ebx+0xcc],0x3fffffff
  19a342:	ff ff 3f 
  19a345:	eb 04                	jmp    19a34b <road_steering_update+0x4e>
  19a347:	85 d2                	test   edx,edx
  19a349:	75 21                	jne    19a36c <road_steering_update+0x6f>
  19a34b:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19a34e:	2b 43 40             	sub    eax,DWORD PTR [ebx+0x40]
  19a351:	89 43 2c             	mov    DWORD PTR [ebx+0x2c],eax
  19a354:	31 c9                	xor    ecx,ecx
  19a356:	89 4b 40             	mov    DWORD PTR [ebx+0x40],ecx
  19a359:	66 c7 83 98 00 00 00 	mov    WORD PTR [ebx+0x98],0x0
  19a360:	00 00 
  19a362:	31 f6                	xor    esi,esi
  19a364:	89 73 74             	mov    DWORD PTR [ebx+0x74],esi
  19a367:	e9 19 01 00 00       	jmp    19a485 <road_steering_update+0x188>
  19a36c:	8b 7d 14             	mov    edi,DWORD PTR [ebp+0x14]
  19a36f:	0f af 7b 50          	imul   edi,DWORD PTR [ebx+0x50]
  19a373:	8b 43 4c             	mov    eax,DWORD PTR [ebx+0x4c]
  19a376:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19a379:	8b 73 5c             	mov    esi,DWORD PTR [ebx+0x5c]
  19a37c:	81 fa 00 00 00 80    	cmp    edx,0x80000000
  19a382:	75 0d                	jne    19a391 <road_steering_update+0x94>
  19a384:	89 c1                	mov    ecx,eax
  19a386:	29 f9                	sub    ecx,edi
  19a388:	f7 de                	neg    esi
  19a38a:	39 f1                	cmp    ecx,esi
  19a38c:	0f 9c c0             	setl   al
  19a38f:	eb 0b                	jmp    19a39c <road_steering_update+0x9f>
  19a391:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19a394:	8d 0c 07             	lea    ecx,[edi+eax*1]
  19a397:	39 f1                	cmp    ecx,esi
  19a399:	0f 9f c0             	setg   al
  19a39c:	89 c7                	mov    edi,eax
  19a39e:	84 c0                	test   al,al
  19a3a0:	75 02                	jne    19a3a4 <road_steering_update+0xa7>
  19a3a2:	89 ce                	mov    esi,ecx
  19a3a4:	23 93 d0 00 00 00    	and    edx,DWORD PTR [ebx+0xd0]
  19a3aa:	74 79                	je     19a425 <road_steering_update+0x128>
  19a3ac:	89 f8                	mov    eax,edi
  19a3ae:	84 c0                	test   al,al
  19a3b0:	74 73                	je     19a425 <road_steering_update+0x128>
  19a3b2:	8b 43 3c             	mov    eax,DWORD PTR [ebx+0x3c]
  19a3b5:	8d 88 00 80 fd ff    	lea    ecx,[eax-0x28000]
  19a3bb:	39 4d f0             	cmp    DWORD PTR [ebp-0x10],ecx
  19a3be:	7c 65                	jl     19a425 <road_steering_update+0x128>
  19a3c0:	8b 93 98 00 00 00    	mov    edx,DWORD PTR [ebx+0x98]
  19a3c6:	03 55 14             	add    edx,DWORD PTR [ebp+0x14]
  19a3c9:	66 89 93 98 00 00 00 	mov    WORD PTR [ebx+0x98],dx
  19a3d0:	0f bf 83 9a 00 00 00 	movsx  eax,WORD PTR [ebx+0x9a]
  19a3d7:	8b 4d 10             	mov    ecx,DWORD PTR [ebp+0x10]
  19a3da:	0f af 41 04          	imul   eax,DWORD PTR [ecx+0x4]
  19a3de:	c1 e8 10             	shr    eax,0x10
  19a3e1:	66 39 c2             	cmp    dx,ax
  19a3e4:	0f 8c 98 00 00 00    	jl     19a482 <road_steering_update+0x185>
  19a3ea:	89 f0                	mov    eax,esi
  19a3ec:	f7 d8                	neg    eax
  19a3ee:	89 43 74             	mov    DWORD PTR [ebx+0x74],eax
  19a3f1:	8b 43 30             	mov    eax,DWORD PTR [ebx+0x30]
  19a3f4:	ff 71 0c             	push   DWORD PTR [ecx+0xc]
  19a3f7:	89 c2                	mov    edx,eax
  19a3f9:	c1 ea 10             	shr    edx,0x10
  19a3fc:	52                   	push   edx
  19a3fd:	c1 e0 10             	shl    eax,0x10
  19a400:	50                   	push   eax
  19a401:	e8 ee fd ff ff       	call   19a1f4 <road_steering_idiv>
  19a406:	03 43 40             	add    eax,DWORD PTR [ebx+0x40]
  19a409:	8b 53 2c             	mov    edx,DWORD PTR [ebx+0x2c]
  19a40c:	c1 ea 02             	shr    edx,0x2
  19a40f:	83 c4 0c             	add    esp,0xc
  19a412:	39 d0                	cmp    eax,edx
  19a414:	7d 0a                	jge    19a420 <road_steering_update+0x123>
  19a416:	31 d2                	xor    edx,edx
  19a418:	89 93 f0 00 00 00    	mov    DWORD PTR [ebx+0xf0],edx
  19a41e:	89 c2                	mov    edx,eax
  19a420:	89 53 40             	mov    DWORD PTR [ebx+0x40],edx
  19a423:	eb 5d                	jmp    19a482 <road_steering_update+0x185>
  19a425:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19a428:	2b 43 40             	sub    eax,DWORD PTR [ebx+0x40]
  19a42b:	89 43 2c             	mov    DWORD PTR [ebx+0x2c],eax
  19a42e:	31 c9                	xor    ecx,ecx
  19a430:	89 4b 40             	mov    DWORD PTR [ebx+0x40],ecx
  19a433:	66 c7 83 98 00 00 00 	mov    WORD PTR [ebx+0x98],0x0
  19a43a:	00 00 
  19a43c:	31 ff                	xor    edi,edi
  19a43e:	89 7b 74             	mov    DWORD PTR [ebx+0x74],edi
  19a441:	85 d2                	test   edx,edx
  19a443:	75 3d                	jne    19a482 <road_steering_update+0x185>
  19a445:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19a448:	03 83 8c 00 00 00    	add    eax,DWORD PTR [ebx+0x8c]
  19a44e:	89 83 90 00 00 00    	mov    DWORD PTR [ebx+0x90],eax
  19a454:	31 c0                	xor    eax,eax
  19a456:	89 83 8c 00 00 00    	mov    DWORD PTR [ebx+0x8c],eax
  19a45c:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19a45f:	8b 40 0c             	mov    eax,DWORD PTR [eax+0xc]
  19a462:	83 bb 08 01 00 00 00 	cmp    DWORD PTR [ebx+0x108],0x0
  19a469:	7e 03                	jle    19a46e <road_steering_update+0x171>
  19a46b:	c1 e0 03             	shl    eax,0x3
  19a46e:	ba 00 00 1e 00       	mov    edx,0x1e0000
  19a473:	f7 ea                	imul   edx
  19a475:	0f ac d0 10          	shrd   eax,edx,0x10
  19a479:	c1 ea 10             	shr    edx,0x10
  19a47c:	89 83 94 00 00 00    	mov    DWORD PTR [ebx+0x94],eax
  19a482:	89 73 4c             	mov    DWORD PTR [ebx+0x4c],esi
  19a485:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19a488:	8d 65 f4             	lea    esp,[ebp-0xc]
  19a48b:	5b                   	pop    ebx
  19a48c:	5e                   	pop    esi
  19a48d:	5f                   	pop    edi
  19a48e:	5d                   	pop    ebp
  19a48f:	c3                   	ret
