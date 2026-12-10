
build/hiscore/pmode-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f841 <hiscore_start_runtime_abi>:
  14f841:	e8 00 00 00 00                                  	call   14f846 <hiscore_start_runtime_abi+0x5>
  14f846:	58                                              	pop    eax
  14f847:	2d 46 f8 14 00                                  	sub    eax,0x14f846
  14f84c:	50                                              	push   eax
  14f84d:	e8 8e 15 00 00                                  	call   150de0 <hiscore_start_runtime>
  14f852:	83 c4 04                                        	add    esp,0x4
  14f855:	c3                                              	ret

build/hiscore/pmode-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f856 <hiscore_exit_runtime_abi>:
  14f856:	fb                                              	sti
  14f857:	fc                                              	cld
  14f858:	e8 00 00 00 00                                  	call   14f85d <hiscore_exit_runtime_abi+0x7>
  14f85d:	58                                              	pop    eax
  14f85e:	2d 5d f8 14 00                                  	sub    eax,0x14f85d
  14f863:	50                                              	push   eax
  14f864:	e8 87 16 00 00                                  	call   150ef0 <hiscore_exit_runtime>

build/hiscore/pmode-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00150de0 <hiscore_start_runtime>:
  150de0:	55                                              	push   ebp
  150de1:	89 e5                                           	mov    ebp,esp
  150de3:	57                                              	push   edi
  150de4:	56                                              	push   esi
  150de5:	53                                              	push   ebx
  150de6:	83 ec 08                                        	sub    esp,0x8
  150de9:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150dec:	8d b8 61 04 00 00                               	lea    edi,[eax+0x461]
  150df2:	31 db                                           	xor    ebx,ebx
  150df4:	89 98 a1 04 00 00                               	mov    DWORD PTR [eax+0x4a1],ebx
  150dfa:	b8 00 05 00 00                                  	mov    eax,0x500
  150dff:	cd 31                                           	int    0x31
  150e01:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150e04:	8b 80 61 04 00 00                               	mov    eax,DWORD PTR [eax+0x461]
  150e0a:	89 45 f0                                        	mov    DWORD PTR [ebp-0x10],eax
  150e0d:	89 c3                                           	mov    ebx,eax
  150e0f:	c1 eb 10                                        	shr    ebx,0x10
  150e12:	b8 01 05 00 00                                  	mov    eax,0x501
  150e17:	8b 4d f0                                        	mov    ecx,DWORD PTR [ebp-0x10]
  150e1a:	cd 31                                           	int    0x31
  150e1c:	0f 93 45 ef                                     	setae  BYTE PTR [ebp-0x11]
  150e20:	80 7d ef 00                                     	cmp    BYTE PTR [ebp-0x11],0x0
  150e24:	75 18                                           	jne    150e3e <hiscore_start_runtime+0x5e>
  150e26:	b8 01 05 00 00                                  	mov    eax,0x501
  150e2b:	bb 38 00 00 00                                  	mov    ebx,0x38
  150e30:	31 c9                                           	xor    ecx,ecx
  150e32:	cd 31                                           	int    0x31
  150e34:	0f 93 45 ef                                     	setae  BYTE PTR [ebp-0x11]
  150e38:	80 7d ef 00                                     	cmp    BYTE PTR [ebp-0x11],0x0
  150e3c:	74 12                                           	je     150e50 <hiscore_start_runtime+0x70>
  150e3e:	c1 e3 10                                        	shl    ebx,0x10
  150e41:	0f b7 c9                                        	movzx  ecx,cx
  150e44:	09 cb                                           	or     ebx,ecx
  150e46:	c1 e6 10                                        	shl    esi,0x10
  150e49:	0f b7 ff                                        	movzx  edi,di
  150e4c:	09 fe                                           	or     esi,edi
  150e4e:	eb 5f                                           	jmp    150eaf <hiscore_start_runtime+0xcf>
  150e50:	b8 01 05 00 00                                  	mov    eax,0x501
  150e55:	bb 2e 00 00 00                                  	mov    ebx,0x2e
  150e5a:	b9 00 38 00 00                                  	mov    ecx,0x3800
  150e5f:	cd 31                                           	int    0x31
  150e61:	0f 93 c2                                        	setae  dl
  150e64:	84 d2                                           	test   dl,dl
  150e66:	74 12                                           	je     150e7a <hiscore_start_runtime+0x9a>
  150e68:	c1 e3 10                                        	shl    ebx,0x10
  150e6b:	0f b7 c9                                        	movzx  ecx,cx
  150e6e:	09 cb                                           	or     ebx,ecx
  150e70:	c1 e6 10                                        	shl    esi,0x10
  150e73:	0f b7 d7                                        	movzx  edx,di
  150e76:	09 d6                                           	or     esi,edx
  150e78:	eb 35                                           	jmp    150eaf <hiscore_start_runtime+0xcf>
  150e7a:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150e7d:	c7 80 a1 04 00 00 02 00 00 00                   	mov    DWORD PTR [eax+0x4a1],0x2
  150e87:	b8 03 00 00 00                                  	mov    eax,0x3
  150e8c:	cd 10                                           	int    0x10
  150e8e:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150e91:	8d 90 bc 04 00 00                               	lea    edx,[eax+0x4bc]
  150e97:	b8 00 09 00 00                                  	mov    eax,0x900
  150e9c:	31 db                                           	xor    ebx,ebx
  150e9e:	89 d9                                           	mov    ecx,ebx
  150ea0:	cd 21                                           	int    0x21
  150ea2:	b8 0c 4c 00 00                                  	mov    eax,0x4c0c
  150ea7:	31 db                                           	xor    ebx,ebx
  150ea9:	89 d9                                           	mov    ecx,ebx
  150eab:	89 da                                           	mov    edx,ebx
  150ead:	cd 21                                           	int    0x21
  150eaf:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150eb2:	89 98 91 04 00 00                               	mov    DWORD PTR [eax+0x491],ebx
  150eb8:	8b 45 f0                                        	mov    eax,DWORD PTR [ebp-0x10]
  150ebb:	8d 44 18 fc                                     	lea    eax,[eax+ebx*1-0x4]
  150ebf:	8b 7d 08                                        	mov    edi,DWORD PTR [ebp+0x8]
  150ec2:	89 87 95 04 00 00                               	mov    DWORD PTR [edi+0x495],eax
  150ec8:	89 b7 99 04 00 00                               	mov    DWORD PTR [edi+0x499],esi
  150ece:	66 8c cb                                        	mov    bx,cs
  150ed1:	b8 06 00 00 00                                  	mov    eax,0x6
  150ed6:	cd 31                                           	int    0x31
  150ed8:	c1 e1 10                                        	shl    ecx,0x10
  150edb:	0f b7 d2                                        	movzx  edx,dx
  150ede:	09 d1                                           	or     ecx,edx
  150ee0:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150ee3:	89 88 9d 04 00 00                               	mov    DWORD PTR [eax+0x49d],ecx
  150ee9:	58                                              	pop    eax
  150eea:	5a                                              	pop    edx
  150eeb:	5b                                              	pop    ebx
  150eec:	5e                                              	pop    esi
  150eed:	5f                                              	pop    edi
  150eee:	5d                                              	pop    ebp
  150eef:	c3                                              	ret

build/hiscore/pmode-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00150ef0 <hiscore_exit_runtime>:
  150ef0:	55                                              	push   ebp
  150ef1:	89 e5                                           	mov    ebp,esp
  150ef3:	57                                              	push   edi
  150ef4:	56                                              	push   esi
  150ef5:	53                                              	push   ebx
  150ef6:	31 c0                                           	xor    eax,eax
  150ef8:	e6 21                                           	out    0x21,al
  150efa:	b8 ff 0c 00 00                                  	mov    eax,0xcff
  150eff:	31 db                                           	xor    ebx,ebx
  150f01:	89 d9                                           	mov    ecx,ebx
  150f03:	89 da                                           	mov    edx,ebx
  150f05:	cd 21                                           	int    0x21
  150f07:	e8 31 0f ed ff                                  	call   21e3d <hiscore_le_close_input_driver>
  150f0c:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150f0f:	8b b8 99 04 00 00                               	mov    edi,DWORD PTR [eax+0x499]
  150f15:	89 fe                                           	mov    esi,edi
  150f17:	c1 ee 10                                        	shr    esi,0x10
  150f1a:	b8 02 05 00 00                                  	mov    eax,0x502
  150f1f:	cd 31                                           	int    0x31
  150f21:	8b 45 08                                        	mov    eax,DWORD PTR [ebp+0x8]
  150f24:	8b b8 75 2b 02 00                               	mov    edi,DWORD PTR [eax+0x22b75]
  150f2a:	85 ff                                           	test   edi,edi
  150f2c:	74 29                                           	je     150f57 <hiscore_exit_runtime+0x67>
  150f2e:	8b 94 b8 bc 27 02 00                            	mov    edx,DWORD PTR [eax+edi*4+0x227bc]
  150f35:	b8 03 00 00 00                                  	mov    eax,0x3
  150f3a:	cd 10                                           	int    0x10
  150f3c:	89 d6                                           	mov    esi,edx
  150f3e:	80 3e 00                                        	cmp    BYTE PTR [esi],0x0
  150f41:	74 03                                           	je     150f46 <hiscore_exit_runtime+0x56>
  150f43:	46                                              	inc    esi
  150f44:	eb f8                                           	jmp    150f3e <hiscore_exit_runtime+0x4e>
  150f46:	c6 06 24                                        	mov    BYTE PTR [esi],0x24
  150f49:	b8 00 09 00 00                                  	mov    eax,0x900
  150f4e:	31 db                                           	xor    ebx,ebx
  150f50:	89 d9                                           	mov    ecx,ebx
  150f52:	cd 21                                           	int    0x21
  150f54:	c6 06 00                                        	mov    BYTE PTR [esi],0x0
  150f57:	89 f8                                           	mov    eax,edi
  150f59:	0f b6 c0                                        	movzx  eax,al
  150f5c:	80 cc 4c                                        	or     ah,0x4c
  150f5f:	31 db                                           	xor    ebx,ebx
  150f61:	89 d9                                           	mov    ecx,ebx
  150f63:	89 da                                           	mov    edx,ebx
  150f65:	cd 21                                           	int    0x21
