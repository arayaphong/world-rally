# Binding 0, callback LE object 1 offset 0x35a8f; ELF is based at 0x10000

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00045b4c <setup_key_bind+0x799>:
   45b4c:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45b53:	75 36                	jne    45b8b <setup_key_bind+0x7d8>
   45b55:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   45b5c:	75 2d                	jne    45b8b <setup_key_bind+0x7d8>
   45b5e:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   45b65:	0f 00 00
   45b68:	74 aa                	je     45b14 <setup_key_bind+0x761>
   45b6a:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   45b6f:	66 a3 2d 00 01 00    	mov    ds:0x1002d,ax
   45b75:	be 1b 42 01 00       	mov    esi,0x1421b
   45b7a:	e8 8c d6 ff ff       	call   4320b <wrf_entry+0x2329b>
   45b7f:	3d 13 26 01 00       	cmp    eax,0x12613
   45b84:	74 8e                	je     45b14 <setup_key_bind+0x761>
   45b86:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45b89:	eb 31                	jmp    45bbc <setup_key_bind+0x809>
   45b8b:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   45b92:	74 60                	je     45bf4 <setup_key_bind+0x841>
   45b94:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   45b9b:	00
   45b9c:	0f 84 72 ff ff ff    	je     45b14 <setup_key_bind+0x761>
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
   45bdc:	75 0b                	jne    45be9 <setup_key_bind+0x836>
   45bde:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   45be5:	75 d5                	jne    45bbc <setup_key_bind+0x809>
   45be7:	eb 0b                	jmp    45bf4 <setup_key_bind+0x841>
   45be9:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   45bf0:	ff 00
   45bf2:	75 c8                	jne    45bbc <setup_key_bind+0x809>
   45bf4:	61                   	popa
   45bf5:	c3                   	ret
# Binding 1, callback LE object 1 offset 0x35bf6; ELF is based at 0x10000

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00045cb3 <setup_key_bind+0x900>:
   45cb3:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45cba:	75 36                	jne    45cf2 <setup_key_bind+0x93f>
   45cbc:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   45cc3:	75 2d                	jne    45cf2 <setup_key_bind+0x93f>
   45cc5:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   45ccc:	0f 00 00
   45ccf:	74 aa                	je     45c7b <setup_key_bind+0x8c8>
   45cd1:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   45cd6:	66 a3 2f 00 01 00    	mov    ds:0x1002f,ax
   45cdc:	be 1b 42 01 00       	mov    esi,0x1421b
   45ce1:	e8 25 d5 ff ff       	call   4320b <wrf_entry+0x2329b>
   45ce6:	3d 13 26 01 00       	cmp    eax,0x12613
   45ceb:	74 8e                	je     45c7b <setup_key_bind+0x8c8>
   45ced:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45cf0:	eb 31                	jmp    45d23 <setup_key_bind+0x970>
   45cf2:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   45cf9:	74 60                	je     45d5b <setup_key_bind+0x9a8>
   45cfb:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   45d02:	00
   45d03:	0f 84 72 ff ff ff    	je     45c7b <setup_key_bind+0x8c8>
   45d09:	0f b7 05 cd 0f 04 00 	movzx  eax,WORD PTR ds:0x40fcd
   45d10:	66 a3 2f 00 01 00    	mov    ds:0x1002f,ax
   45d16:	be d3 41 01 00       	mov    esi,0x141d3
   45d1b:	e8 eb d4 ff ff       	call   4320b <wrf_entry+0x2329b>
   45d20:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45d23:	e8 b6 a7 fd ff       	call   204de <wrf_entry+0x56e>
   45d28:	e8 b8 d4 ff ff       	call   431e5 <wrf_entry+0x23275>
   45d2d:	e8 6a d3 ff ff       	call   4309c <wrf_entry+0x2312c>
   45d32:	be b8 0c 01 00       	mov    esi,0x10cb8
   45d37:	e8 1d cf ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45d3c:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45d43:	75 0b                	jne    45d50 <setup_key_bind+0x99d>
   45d45:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   45d4c:	75 d5                	jne    45d23 <setup_key_bind+0x970>
   45d4e:	eb 0b                	jmp    45d5b <setup_key_bind+0x9a8>
   45d50:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   45d57:	ff 00
   45d59:	75 c8                	jne    45d23 <setup_key_bind+0x970>
   45d5b:	61                   	popa
   45d5c:	c3                   	ret
# Binding 2, callback LE object 1 offset 0x35d5d; ELF is based at 0x10000

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00045e1a <setup_key_bind+0xa67>:
   45e1a:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45e21:	75 36                	jne    45e59 <setup_key_bind+0xaa6>
   45e23:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   45e2a:	75 2d                	jne    45e59 <setup_key_bind+0xaa6>
   45e2c:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   45e33:	0f 00 00
   45e36:	74 aa                	je     45de2 <setup_key_bind+0xa2f>
   45e38:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   45e3d:	66 a3 31 00 01 00    	mov    ds:0x10031,ax
   45e43:	be 1b 42 01 00       	mov    esi,0x1421b
   45e48:	e8 be d3 ff ff       	call   4320b <wrf_entry+0x2329b>
   45e4d:	3d 13 26 01 00       	cmp    eax,0x12613
   45e52:	74 8e                	je     45de2 <setup_key_bind+0xa2f>
   45e54:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45e57:	eb 31                	jmp    45e8a <setup_key_bind+0xad7>
   45e59:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   45e60:	74 60                	je     45ec2 <setup_key_bind+0xb0f>
   45e62:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   45e69:	00
   45e6a:	0f 84 72 ff ff ff    	je     45de2 <setup_key_bind+0xa2f>
   45e70:	0f b7 05 cd 0f 04 00 	movzx  eax,WORD PTR ds:0x40fcd
   45e77:	66 a3 31 00 01 00    	mov    ds:0x10031,ax
   45e7d:	be d3 41 01 00       	mov    esi,0x141d3
   45e82:	e8 84 d3 ff ff       	call   4320b <wrf_entry+0x2329b>
   45e87:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45e8a:	e8 4f a6 fd ff       	call   204de <wrf_entry+0x56e>
   45e8f:	e8 51 d3 ff ff       	call   431e5 <wrf_entry+0x23275>
   45e94:	e8 03 d2 ff ff       	call   4309c <wrf_entry+0x2312c>
   45e99:	be b8 0c 01 00       	mov    esi,0x10cb8
   45e9e:	e8 b6 cd ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45ea3:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45eaa:	75 0b                	jne    45eb7 <setup_key_bind+0xb04>
   45eac:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   45eb3:	75 d5                	jne    45e8a <setup_key_bind+0xad7>
   45eb5:	eb 0b                	jmp    45ec2 <setup_key_bind+0xb0f>
   45eb7:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   45ebe:	ff 00
   45ec0:	75 c8                	jne    45e8a <setup_key_bind+0xad7>
   45ec2:	61                   	popa
   45ec3:	c3                   	ret
# Binding 3, callback LE object 1 offset 0x35ec4; ELF is based at 0x10000

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00045f81 <setup_key_bind+0xbce>:
   45f81:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45f88:	75 36                	jne    45fc0 <setup_key_bind+0xc0d>
   45f8a:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   45f91:	75 2d                	jne    45fc0 <setup_key_bind+0xc0d>
   45f93:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   45f9a:	0f 00 00
   45f9d:	74 aa                	je     45f49 <setup_key_bind+0xb96>
   45f9f:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   45fa4:	66 a3 33 00 01 00    	mov    ds:0x10033,ax
   45faa:	be 1b 42 01 00       	mov    esi,0x1421b
   45faf:	e8 57 d2 ff ff       	call   4320b <wrf_entry+0x2329b>
   45fb4:	3d 13 26 01 00       	cmp    eax,0x12613
   45fb9:	74 8e                	je     45f49 <setup_key_bind+0xb96>
   45fbb:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45fbe:	eb 31                	jmp    45ff1 <setup_key_bind+0xc3e>
   45fc0:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   45fc7:	74 60                	je     46029 <setup_key_bind+0xc76>
   45fc9:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   45fd0:	00
   45fd1:	0f 84 72 ff ff ff    	je     45f49 <setup_key_bind+0xb96>
   45fd7:	0f b7 05 cd 0f 04 00 	movzx  eax,WORD PTR ds:0x40fcd
   45fde:	66 a3 33 00 01 00    	mov    ds:0x10033,ax
   45fe4:	be d3 41 01 00       	mov    esi,0x141d3
   45fe9:	e8 1d d2 ff ff       	call   4320b <wrf_entry+0x2329b>
   45fee:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45ff1:	e8 e8 a4 fd ff       	call   204de <wrf_entry+0x56e>
   45ff6:	e8 ea d1 ff ff       	call   431e5 <wrf_entry+0x23275>
   45ffb:	e8 9c d0 ff ff       	call   4309c <wrf_entry+0x2312c>
   46000:	be b8 0c 01 00       	mov    esi,0x10cb8
   46005:	e8 4f cc ff ff       	call   42c59 <wrf_entry+0x22ce9>
   4600a:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   46011:	75 0b                	jne    4601e <setup_key_bind+0xc6b>
   46013:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   4601a:	75 d5                	jne    45ff1 <setup_key_bind+0xc3e>
   4601c:	eb 0b                	jmp    46029 <setup_key_bind+0xc76>
   4601e:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   46025:	ff 00
   46027:	75 c8                	jne    45ff1 <setup_key_bind+0xc3e>
   46029:	61                   	popa
   4602a:	c3                   	ret
# Binding 4, callback LE object 1 offset 0x3602b; ELF is based at 0x10000

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

000460e8 <setup_key_bind+0xd35>:
   460e8:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   460ef:	75 36                	jne    46127 <setup_key_bind+0xd74>
   460f1:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   460f8:	75 2d                	jne    46127 <setup_key_bind+0xd74>
   460fa:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   46101:	0f 00 00
   46104:	74 aa                	je     460b0 <setup_key_bind+0xcfd>
   46106:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   4610b:	66 a3 35 00 01 00    	mov    ds:0x10035,ax
   46111:	be 1b 42 01 00       	mov    esi,0x1421b
   46116:	e8 f0 d0 ff ff       	call   4320b <wrf_entry+0x2329b>
   4611b:	3d 13 26 01 00       	cmp    eax,0x12613
   46120:	74 8e                	je     460b0 <setup_key_bind+0xcfd>
   46122:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   46125:	eb 31                	jmp    46158 <setup_key_bind+0xda5>
   46127:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   4612e:	74 60                	je     46190 <setup_key_bind+0xddd>
   46130:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   46137:	00
   46138:	0f 84 72 ff ff ff    	je     460b0 <setup_key_bind+0xcfd>
   4613e:	0f b7 05 cd 0f 04 00 	movzx  eax,WORD PTR ds:0x40fcd
   46145:	66 a3 35 00 01 00    	mov    ds:0x10035,ax
   4614b:	be d3 41 01 00       	mov    esi,0x141d3
   46150:	e8 b6 d0 ff ff       	call   4320b <wrf_entry+0x2329b>
   46155:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   46158:	e8 81 a3 fd ff       	call   204de <wrf_entry+0x56e>
   4615d:	e8 83 d0 ff ff       	call   431e5 <wrf_entry+0x23275>
   46162:	e8 35 cf ff ff       	call   4309c <wrf_entry+0x2312c>
   46167:	be b8 0c 01 00       	mov    esi,0x10cb8
   4616c:	e8 e8 ca ff ff       	call   42c59 <wrf_entry+0x22ce9>
   46171:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   46178:	75 0b                	jne    46185 <setup_key_bind+0xdd2>
   4617a:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   46181:	75 d5                	jne    46158 <setup_key_bind+0xda5>
   46183:	eb 0b                	jmp    46190 <setup_key_bind+0xddd>
   46185:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   4618c:	ff 00
   4618e:	75 c8                	jne    46158 <setup_key_bind+0xda5>
   46190:	61                   	popa
   46191:	c3                   	ret
# Binding 5, callback LE object 1 offset 0x36192; ELF is based at 0x10000

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

0004624f <setup_key_bind+0xe9c>:
   4624f:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   46256:	75 36                	jne    4628e <setup_key_bind+0xedb>
   46258:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   4625f:	75 2d                	jne    4628e <setup_key_bind+0xedb>
   46261:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xfff
   46268:	0f 00 00
   4626b:	74 aa                	je     46217 <setup_key_bind+0xe64>
   4626d:	a1 d8 24 04 00       	mov    eax,ds:0x424d8
   46272:	66 a3 37 00 01 00    	mov    ds:0x10037,ax
   46278:	be 1b 42 01 00       	mov    esi,0x1421b
   4627d:	e8 89 cf ff ff       	call   4320b <wrf_entry+0x2329b>
   46282:	3d 13 26 01 00       	cmp    eax,0x12613
   46287:	74 8e                	je     46217 <setup_key_bind+0xe64>
   46289:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   4628c:	eb 31                	jmp    462bf <setup_key_bind+0xf0c>
   4628e:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   46295:	74 60                	je     462f7 <setup_key_bind+0xf44>
   46297:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   4629e:	00
   4629f:	0f 84 72 ff ff ff    	je     46217 <setup_key_bind+0xe64>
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
   462df:	75 0b                	jne    462ec <setup_key_bind+0xf39>
   462e1:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   462e8:	75 d5                	jne    462bf <setup_key_bind+0xf0c>
   462ea:	eb 0b                	jmp    462f7 <setup_key_bind+0xf44>
   462ec:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   462f3:	ff 00
   462f5:	75 c8                	jne    462bf <setup_key_bind+0xf0c>
   462f7:	61                   	popa
   462f8:	c3                   	ret
# The original label lookup compares the full EAX sample.

build/setup-options/symbolized.elf:     file format elf32-i386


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
