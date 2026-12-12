
build/setup-joystick-closure/analysis/reference.elf:     file format elf32-i386


Disassembly of section .text:

00045a8f <setup_bind_first_reference>:
   45a8f:	60                   	pusha
   45a90:	56                   	push   esi
   45a91:	e8 48 aa fd ff       	call   204de <wrf_entry+0x56e>
   45a96:	e8 4a d7 ff ff       	call   431e5 <wrf_entry+0x23275>
   45a9b:	e8 fc d5 ff ff       	call   4309c <wrf_entry+0x2312c>
   45aa0:	be b8 0c 01 00       	mov    esi,0x10cb8
   45aa5:	e8 af d1 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45aaa:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45ab1:	75 0e                	jne    45ac1 <setup_bind_first_reference+0x32>
   45ab3:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   45aba:	0f 00 00
   45abd:	75 d2                	jne    45a91 <setup_bind_first_reference+0x2>
   45abf:	eb 0b                	jmp    45acc <setup_bind_first_reference+0x3d>
   45ac1:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   45ac8:	ff 00
   45aca:	75 c5                	jne    45a91 <setup_bind_first_reference+0x2>
   45acc:	5e                   	pop    esi
   45acd:	c7 05 6f 59 04 00 0a 	mov    DWORD PTR ds:0x4596f,0xa
   45ad4:	00 00 00
   45ad7:	c7 05 6b 59 04 00 00 	mov    DWORD PTR ds:0x4596b,0x0
   45ade:	00 00 00
   45ae1:	8b ce                	mov    ecx,esi
   45ae3:	be b8 0c 01 00       	mov    esi,0x10cb8
   45ae8:	e8 67 2b 00 00       	call   48654 <setup_bind_last_reference+0x24c2>
   45aed:	e8 ec a9 fd ff       	call   204de <wrf_entry+0x56e>
   45af2:	e8 ee d6 ff ff       	call   431e5 <wrf_entry+0x23275>
   45af7:	e8 a0 d5 ff ff       	call   4309c <wrf_entry+0x2312c>
   45afc:	e8 58 d1 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45b01:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   45b06:	0f ba e0 07          	bt     eax,0x7
   45b0a:	73 dc                	jae    45ae8 <setup_bind_first_reference+0x59>
   45b0c:	8b 59 04             	mov    ebx,DWORD PTR [ecx+0x4]
   45b0f:	ba 13 26 01 00       	mov    edx,0x12613
   45b14:	e8 c5 a9 fd ff       	call   204de <wrf_entry+0x56e>
   45b19:	e8 c7 d6 ff ff       	call   431e5 <wrf_entry+0x23275>
   45b1e:	a1 6b 59 04 00       	mov    eax,ds:0x4596b
   45b23:	2b 05 70 41 03 00    	sub    eax,DWORD PTR ds:0x34170
   45b29:	83 f8 00             	cmp    eax,0x0
   45b2c:	7f 07                	jg     45b35 <setup_bind_first_reference+0xa6>
   45b2e:	a1 6f 59 04 00       	mov    eax,ds:0x4596f
   45b33:	87 da                	xchg   edx,ebx
   45b35:	a3 6b 59 04 00       	mov    ds:0x4596b,eax
   45b3a:	89 59 04             	mov    DWORD PTR [ecx+0x4],ebx
   45b3d:	e8 5a d5 ff ff       	call   4309c <wrf_entry+0x2312c>
   45b42:	be b8 0c 01 00       	mov    esi,0x10cb8
   45b47:	e8 0d d1 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45b4c:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45b53:	75 36                	jne    45b8b <setup_bind_first_reference+0xfc>
   45b55:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   45b5c:	75 2d                	jne    45b8b <setup_bind_first_reference+0xfc>
   45b5e:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   45b65:	0f 00 00
   45b68:	74 aa                	je     45b14 <setup_bind_first_reference+0x85>
   45b6a:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   45b6f:	66 a3 2d 00 01 00    	mov    ds:0x1002d,ax
   45b75:	be 1b 42 01 00       	mov    esi,0x1421b
   45b7a:	e8 8c d6 ff ff       	call   4320b <wrf_entry+0x2329b>
   45b7f:	3d 13 26 01 00       	cmp    eax,0x12613
   45b84:	74 8e                	je     45b14 <setup_bind_first_reference+0x85>
   45b86:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45b89:	eb 31                	jmp    45bbc <setup_bind_first_reference+0x12d>
   45b8b:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   45b92:	74 60                	je     45bf4 <setup_bind_first_reference+0x165>
   45b94:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   45b9b:	00
   45b9c:	0f 84 72 ff ff ff    	je     45b14 <setup_bind_first_reference+0x85>
   45ba2:	0f b7 05 cd 0f 04 00 	movzx  eax,WORD PTR ds:0x40fcd
   45ba9:	66 a3 2d 00 01 00    	mov    ds:0x1002d,ax
   45baf:	be d3 41 01 00       	mov    esi,0x141d3
   45bb4:	e8 52 d6 ff ff       	call   4320b <wrf_entry+0x2329b>
   45bb9:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45bbc:	e8 1d a9 fd ff       	call   204de <wrf_entry+0x56e>
   45bc1:	e8 1f d6 ff ff       	call   431e5 <wrf_entry+0x23275>
   45bc6:	e8 d1 d4 ff ff       	call   4309c <wrf_entry+0x2312c>
   45bcb:	be b8 0c 01 00       	mov    esi,0x10cb8
   45bd0:	e8 84 d0 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45bd5:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45bdc:	75 0b                	jne    45be9 <setup_bind_first_reference+0x15a>
   45bde:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   45be5:	75 d5                	jne    45bbc <setup_bind_first_reference+0x12d>
   45be7:	eb 0b                	jmp    45bf4 <setup_bind_first_reference+0x165>
   45be9:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   45bf0:	ff 00
   45bf2:	75 c8                	jne    45bbc <setup_bind_first_reference+0x12d>
   45bf4:	61                   	popa
   45bf5:	c3                   	ret

build/setup-joystick-closure/analysis/reference.elf:     file format elf32-i386


Disassembly of section .text:

00046192 <setup_bind_last_reference>:
   46192:	60                   	pusha
   46193:	56                   	push   esi
   46194:	e8 45 a3 fd ff       	call   204de <wrf_entry+0x56e>
   46199:	e8 47 d0 ff ff       	call   431e5 <wrf_entry+0x23275>
   4619e:	e8 f9 ce ff ff       	call   4309c <wrf_entry+0x2312c>
   461a3:	be b8 0c 01 00       	mov    esi,0x10cb8
   461a8:	e8 ac ca ff ff       	call   42c59 <wrf_entry+0x22ce9>
   461ad:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   461b4:	75 0e                	jne    461c4 <setup_bind_last_reference+0x32>
   461b6:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   461bd:	0f 00 00
   461c0:	75 d2                	jne    46194 <setup_bind_last_reference+0x2>
   461c2:	eb 0b                	jmp    461cf <setup_bind_last_reference+0x3d>
   461c4:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   461cb:	ff 00
   461cd:	75 c5                	jne    46194 <setup_bind_last_reference+0x2>
   461cf:	5e                   	pop    esi
   461d0:	c7 05 6f 59 04 00 0a 	mov    DWORD PTR ds:0x4596f,0xa
   461d7:	00 00 00
   461da:	c7 05 6b 59 04 00 00 	mov    DWORD PTR ds:0x4596b,0x0
   461e1:	00 00 00
   461e4:	8b ce                	mov    ecx,esi
   461e6:	be b8 0c 01 00       	mov    esi,0x10cb8
   461eb:	e8 64 24 00 00       	call   48654 <setup_bind_last_reference+0x24c2>
   461f0:	e8 e9 a2 fd ff       	call   204de <wrf_entry+0x56e>
   461f5:	e8 eb cf ff ff       	call   431e5 <wrf_entry+0x23275>
   461fa:	e8 9d ce ff ff       	call   4309c <wrf_entry+0x2312c>
   461ff:	e8 55 ca ff ff       	call   42c59 <wrf_entry+0x22ce9>
   46204:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   46209:	0f ba e0 07          	bt     eax,0x7
   4620d:	73 dc                	jae    461eb <setup_bind_last_reference+0x59>
   4620f:	8b 59 04             	mov    ebx,DWORD PTR [ecx+0x4]
   46212:	ba 13 26 01 00       	mov    edx,0x12613
   46217:	e8 c2 a2 fd ff       	call   204de <wrf_entry+0x56e>
   4621c:	e8 c4 cf ff ff       	call   431e5 <wrf_entry+0x23275>
   46221:	a1 6b 59 04 00       	mov    eax,ds:0x4596b
   46226:	2b 05 70 41 03 00    	sub    eax,DWORD PTR ds:0x34170
   4622c:	83 f8 00             	cmp    eax,0x0
   4622f:	7f 07                	jg     46238 <setup_bind_last_reference+0xa6>
   46231:	a1 6f 59 04 00       	mov    eax,ds:0x4596f
   46236:	87 da                	xchg   edx,ebx
   46238:	a3 6b 59 04 00       	mov    ds:0x4596b,eax
   4623d:	89 59 04             	mov    DWORD PTR [ecx+0x4],ebx
   46240:	e8 57 ce ff ff       	call   4309c <wrf_entry+0x2312c>
   46245:	be b8 0c 01 00       	mov    esi,0x10cb8
   4624a:	e8 0a ca ff ff       	call   42c59 <wrf_entry+0x22ce9>
   4624f:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   46256:	75 36                	jne    4628e <setup_bind_last_reference+0xfc>
   46258:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   4625f:	75 2d                	jne    4628e <setup_bind_last_reference+0xfc>
   46261:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   46268:	0f 00 00
   4626b:	74 aa                	je     46217 <setup_bind_last_reference+0x85>
   4626d:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   46272:	66 a3 37 00 01 00    	mov    ds:0x10037,ax
   46278:	be 1b 42 01 00       	mov    esi,0x1421b
   4627d:	e8 89 cf ff ff       	call   4320b <wrf_entry+0x2329b>
   46282:	3d 13 26 01 00       	cmp    eax,0x12613
   46287:	74 8e                	je     46217 <setup_bind_last_reference+0x85>
   46289:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   4628c:	eb 31                	jmp    462bf <setup_bind_last_reference+0x12d>
   4628e:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   46295:	74 60                	je     462f7 <setup_bind_last_reference+0x165>
   46297:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   4629e:	00
   4629f:	0f 84 72 ff ff ff    	je     46217 <setup_bind_last_reference+0x85>
   462a5:	0f b7 05 cd 0f 04 00 	movzx  eax,WORD PTR ds:0x40fcd
   462ac:	66 a3 37 00 01 00    	mov    ds:0x10037,ax
   462b2:	be d3 41 01 00       	mov    esi,0x141d3
   462b7:	e8 4f cf ff ff       	call   4320b <wrf_entry+0x2329b>
   462bc:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   462bf:	e8 1a a2 fd ff       	call   204de <wrf_entry+0x56e>
   462c4:	e8 1c cf ff ff       	call   431e5 <wrf_entry+0x23275>
   462c9:	e8 ce cd ff ff       	call   4309c <wrf_entry+0x2312c>
   462ce:	be b8 0c 01 00       	mov    esi,0x10cb8
   462d3:	e8 81 c9 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   462d8:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   462df:	75 0b                	jne    462ec <setup_bind_last_reference+0x15a>
   462e1:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   462e8:	75 d5                	jne    462bf <setup_bind_last_reference+0x12d>
   462ea:	eb 0b                	jmp    462f7 <setup_bind_last_reference+0x165>
   462ec:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   462f3:	ff 00
   462f5:	75 c8                	jne    462bf <setup_bind_last_reference+0x12d>
   462f7:	61                   	popa
   462f8:	c3                   	ret

build/setup-joystick-closure/analysis/reference.elf:     file format elf32-i386


Disassembly of section .text:

0004320b <_binary_image_bin_start+0x3320b>:
   4320b:	56                   	push   esi
   4320c:	83 3e ff             	cmp    DWORD PTR [esi],0xffffffff
   4320f:	74 09                	je     4321a <wrf_entry+0x232aa>
   43211:	39 06                	cmp    DWORD PTR [esi],eax
   43213:	74 05                	je     4321a <wrf_entry+0x232aa>
   43215:	83 c6 08             	add    esi,0x8
   43218:	eb f2                	jmp    4320c <wrf_entry+0x2329c>
   4321a:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   4321d:	5e                   	pop    esi
   4321e:	c3                   	ret
