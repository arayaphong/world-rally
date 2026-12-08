
build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

000549c3 <_binary_image_bin_start+0x449c3>:
   549c3:	60                   	pusha
   549c4:	8b 15 37 33 03 00    	mov    edx,DWORD PTR ds:0x33337
   549ca:	e8 5e eb fd ff       	call   3352d <wrf_entry+0x231e5>
   549cf:	ba ab 49 05 00       	mov    edx,0x549ab
   549d4:	e8 11 bf fb ff       	call   108ea <wrf_entry+0x5a2>
   549d9:	73 05                	jae    549e0 <wrf_entry+0x44698>
   549db:	e8 55 fb fd ff       	call   34535 <wrf_entry+0x241ed>
   549e0:	e8 1d bb fb ff       	call   10502 <wrf_entry+0x1ba>
   549e5:	e8 89 bb fb ff       	call   10573 <wrf_entry+0x22b>
   549ea:	8b c8                	mov    ecx,eax
   549ec:	8b 15 44 00 01 00    	mov    edx,DWORD PTR ds:0x10044
   549f2:	89 15 bf 49 05 00    	mov    DWORD PTR ds:0x549bf,edx
   549f8:	e8 b7 bb fb ff       	call   105b4 <wrf_entry+0x26c>
   549fd:	01 05 44 00 01 00    	add    DWORD PTR ds:0x10044,eax
   54a03:	e8 59 bb fb ff       	call   10561 <wrf_entry+0x219>
   54a08:	8b 15 3b 33 03 00    	mov    edx,DWORD PTR ds:0x3333b
   54a0e:	e8 1a eb fd ff       	call   3352d <wrf_entry+0x231e5>
   54a13:	61                   	popa
   54a14:	c3                   	ret

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

00054bdc <_binary_image_bin_start+0x44bdc>:
   54bdc:	60                   	pusha
   54bdd:	a1 44 00 01 00       	mov    eax,ds:0x10044
   54be2:	a3 5a 45 03 00       	mov    ds:0x3455a,eax
   54be7:	a3 1d 4a 05 00       	mov    ds:0x54a1d,eax
   54bec:	81 05 44 00 01 00 00 e8 03 00 	add    DWORD PTR ds:0x10044,0x3e800
   54bf6:	8b 3d 5a 45 03 00    	mov    edi,DWORD PTR ds:0x3455a
   54bfc:	b8 00 00 00 00       	mov    eax,0x0
   54c01:	b9 00 fa 00 00       	mov    ecx,0xfa00
   54c06:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   54c08:	8b 2d bf 49 05 00    	mov    ebp,DWORD PTR ds:0x549bf
   54c0e:	c7 05 15 4a 05 00 00 00 00 00 	mov    DWORD PTR ds:0x54a15,0x0
   54c18:	8b 1d 15 4a 05 00    	mov    ebx,DWORD PTR ds:0x54a15
   54c1e:	8b 1c 9d 21 4a 05 00 	mov    ebx,DWORD PTR [ebx*4+0x54a21]
   54c25:	50                   	push   eax
   54c26:	51                   	push   ecx
   54c27:	57                   	push   edi
   54c28:	c7 05 a5 46 02 00 d8 77 02 00 	mov    DWORD PTR ds:0x246a5,0x277d8
   54c32:	c7 05 a9 46 02 00 10 00 00 00 	mov    DWORD PTR ds:0x246a9,0x10
   54c3c:	c7 05 ad 46 02 00 2b 00 00 00 	mov    DWORD PTR ds:0x246ad,0x2b
   54c46:	8b c3                	mov    eax,ebx
   54c48:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   54c4d:	83 f9 ff             	cmp    ecx,0xffffffff
   54c50:	75 29                	jne    54c7b <wrf_entry+0x44933>
   54c52:	50                   	push   eax
   54c53:	8b f8                	mov    edi,eax
   54c55:	b0 00                	mov    al,0x0
   54c57:	b9 ff ff 00 00       	mov    ecx,0xffff
   54c5c:	57                   	push   edi
   54c5d:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   54c5f:	5f                   	pop    edi
   54c60:	f7 d9                	neg    ecx
   54c62:	81 c1 ff ff 00 00    	add    ecx,0xffff
   54c68:	49                   	dec    ecx
   54c69:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   54c70:	d1 e9                	shr    ecx,1
   54c72:	f7 d9                	neg    ecx
   54c74:	81 c1 a0 00 00 00    	add    ecx,0xa0
   54c7a:	58                   	pop    eax
   54c7b:	bf 04 00 00 00       	mov    edi,0x4
   54c80:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54c86:	03 f9                	add    edi,ecx
   54c88:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54c8e:	e8 b6 f9 fc ff       	call   24649 <wrf_entry+0x14301>
   54c93:	5f                   	pop    edi
   54c94:	59                   	pop    ecx
   54c95:	58                   	pop    eax
   54c96:	8b 35 1d 49 05 00    	mov    esi,DWORD PTR ds:0x5491d
   54c9c:	8b 3d c8 4b 05 00    	mov    edi,DWORD PTR ds:0x54bc8
   54ca2:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54ca8:	03 3d c4 4b 05 00    	add    edi,DWORD PTR ds:0x54bc4
   54cae:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54cb4:	8b df                	mov    ebx,edi
   54cb6:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   54cbc:	51                   	push   ecx
   54cbd:	57                   	push   edi
   54cbe:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   54cc4:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   54cc6:	5f                   	pop    edi
   54cc7:	59                   	pop    ecx
   54cc8:	81 c7 40 01 00 00    	add    edi,0x140
   54cce:	e2 ec                	loop   54cbc <wrf_entry+0x44974>
   54cd0:	8b 35 d4 4b 05 00    	mov    esi,DWORD PTR ds:0x54bd4
   54cd6:	8b 3d c8 4b 05 00    	mov    edi,DWORD PTR ds:0x54bc8
   54cdc:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54ce2:	03 3d c4 4b 05 00    	add    edi,DWORD PTR ds:0x54bc4
   54ce8:	83 c7 14             	add    edi,0x14
   54ceb:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54cf1:	8b df                	mov    ebx,edi
   54cf3:	b9 02 00 00 00       	mov    ecx,0x2
   54cf8:	51                   	push   ecx
   54cf9:	57                   	push   edi
   54cfa:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   54d00:	51                   	push   ecx
   54d01:	57                   	push   edi
   54d02:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   54d08:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   54d0a:	5f                   	pop    edi
   54d0b:	59                   	pop    ecx
   54d0c:	81 c7 40 01 00 00    	add    edi,0x140
   54d12:	e2 ec                	loop   54d00 <wrf_entry+0x449b8>
   54d14:	5f                   	pop    edi
   54d15:	59                   	pop    ecx
   54d16:	83 c7 10             	add    edi,0x10
   54d19:	e2 dd                	loop   54cf8 <wrf_entry+0x449b0>
   54d1b:	8b 35 29 49 05 00    	mov    esi,DWORD PTR ds:0x54929
   54d21:	8b 3d d0 4b 05 00    	mov    edi,DWORD PTR ds:0x54bd0
   54d27:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54d2d:	03 3d cc 4b 05 00    	add    edi,DWORD PTR ds:0x54bcc
   54d33:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54d39:	8b df                	mov    ebx,edi
   54d3b:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   54d41:	51                   	push   ecx
   54d42:	57                   	push   edi
   54d43:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   54d49:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   54d4b:	5f                   	pop    edi
   54d4c:	59                   	pop    ecx
   54d4d:	81 c7 40 01 00 00    	add    edi,0x140
   54d53:	e2 ec                	loop   54d41 <wrf_entry+0x449f9>
   54d55:	8b 35 d8 4b 05 00    	mov    esi,DWORD PTR ds:0x54bd8
   54d5b:	8b 3d d0 4b 05 00    	mov    edi,DWORD PTR ds:0x54bd0
   54d61:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54d67:	03 3d cc 4b 05 00    	add    edi,DWORD PTR ds:0x54bcc
   54d6d:	83 ef 24             	sub    edi,0x24
   54d70:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54d76:	8b df                	mov    ebx,edi
   54d78:	b9 02 00 00 00       	mov    ecx,0x2
   54d7d:	51                   	push   ecx
   54d7e:	57                   	push   edi
   54d7f:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   54d85:	51                   	push   ecx
   54d86:	57                   	push   edi
   54d87:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   54d8d:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   54d8f:	5f                   	pop    edi
   54d90:	59                   	pop    ecx
   54d91:	81 c7 40 01 00 00    	add    edi,0x140
   54d97:	e2 ec                	loop   54d85 <wrf_entry+0x44a3d>
   54d99:	5f                   	pop    edi
   54d9a:	59                   	pop    ecx
   54d9b:	83 c7 10             	add    edi,0x10
   54d9e:	e2 dd                	loop   54d7d <wrf_entry+0x44a35>
   54da0:	c7 05 19 4a 05 00 00 00 00 00 	mov    DWORD PTR ds:0x54a19,0x0
   54daa:	8b 15 19 4a 05 00    	mov    edx,DWORD PTR ds:0x54a19
   54db0:	8b 34 95 fb 4a 05 00 	mov    esi,DWORD PTR [edx*4+0x54afb]
   54db7:	03 35 1b 4b 05 00    	add    esi,DWORD PTR ds:0x54b1b
   54dbd:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   54dc4:	03 3d 1f 4b 05 00    	add    edi,DWORD PTR ds:0x54b1f
   54dca:	8b 1d 15 4a 05 00    	mov    ebx,DWORD PTR ds:0x54a15
   54dd0:	c1 e3 02             	shl    ebx,0x2
   54dd3:	03 1d 19 4a 05 00    	add    ebx,DWORD PTR ds:0x54a19
   54dd9:	50                   	push   eax
   54dda:	51                   	push   ecx
   54ddb:	57                   	push   edi
   54ddc:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   54de6:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   54df0:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   54dfa:	8b 04 9d 4b 4a 05 00 	mov    eax,DWORD PTR [ebx*4+0x54a4b]
   54e01:	8b ce                	mov    ecx,esi
   54e03:	83 f9 ff             	cmp    ecx,0xffffffff
   54e06:	75 29                	jne    54e31 <wrf_entry+0x44ae9>
   54e08:	50                   	push   eax
   54e09:	8b f8                	mov    edi,eax
   54e0b:	b0 00                	mov    al,0x0
   54e0d:	b9 ff ff 00 00       	mov    ecx,0xffff
   54e12:	57                   	push   edi
   54e13:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   54e15:	5f                   	pop    edi
   54e16:	f7 d9                	neg    ecx
   54e18:	81 c1 ff ff 00 00    	add    ecx,0xffff
   54e1e:	49                   	dec    ecx
   54e1f:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   54e26:	d1 e9                	shr    ecx,1
   54e28:	f7 d9                	neg    ecx
   54e2a:	81 c1 a0 00 00 00    	add    ecx,0xa0
   54e30:	58                   	pop    eax
   54e31:	8b ff                	mov    edi,edi
   54e33:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54e39:	03 f9                	add    edi,ecx
   54e3b:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54e41:	e8 03 f8 fc ff       	call   24649 <wrf_entry+0x14301>
   54e46:	5f                   	pop    edi
   54e47:	59                   	pop    ecx
   54e48:	58                   	pop    eax
   54e49:	8a 45 01             	mov    al,BYTE PTR [ebp+0x1]
   54e4c:	a2 23 4b 05 00       	mov    ds:0x54b23,al
   54e51:	8a 45 02             	mov    al,BYTE PTR [ebp+0x2]
   54e54:	a2 24 4b 05 00       	mov    ds:0x54b24,al
   54e59:	8a 45 03             	mov    al,BYTE PTR [ebp+0x3]
   54e5c:	a2 25 4b 05 00       	mov    ds:0x54b25,al
   54e61:	8b 34 95 fb 4a 05 00 	mov    esi,DWORD PTR [edx*4+0x54afb]
   54e68:	03 35 27 4b 05 00    	add    esi,DWORD PTR ds:0x54b27
   54e6e:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   54e75:	03 3d 2b 4b 05 00    	add    edi,DWORD PTR ds:0x54b2b
   54e7b:	50                   	push   eax
   54e7c:	51                   	push   ecx
   54e7d:	57                   	push   edi
   54e7e:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   54e88:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   54e92:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   54e9c:	b8 23 4b 05 00       	mov    eax,0x54b23
   54ea1:	8b ce                	mov    ecx,esi
   54ea3:	83 f9 ff             	cmp    ecx,0xffffffff
   54ea6:	75 29                	jne    54ed1 <wrf_entry+0x44b89>
   54ea8:	50                   	push   eax
   54ea9:	8b f8                	mov    edi,eax
   54eab:	b0 00                	mov    al,0x0
   54ead:	b9 ff ff 00 00       	mov    ecx,0xffff
   54eb2:	57                   	push   edi
   54eb3:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   54eb5:	5f                   	pop    edi
   54eb6:	f7 d9                	neg    ecx
   54eb8:	81 c1 ff ff 00 00    	add    ecx,0xffff
   54ebe:	49                   	dec    ecx
   54ebf:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   54ec6:	d1 e9                	shr    ecx,1
   54ec8:	f7 d9                	neg    ecx
   54eca:	81 c1 a0 00 00 00    	add    ecx,0xa0
   54ed0:	58                   	pop    eax
   54ed1:	8b ff                	mov    edi,edi
   54ed3:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54ed9:	03 f9                	add    edi,ecx
   54edb:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54ee1:	e8 63 f7 fc ff       	call   24649 <wrf_entry+0x14301>
   54ee6:	5f                   	pop    edi
   54ee7:	59                   	pop    ecx
   54ee8:	58                   	pop    eax
   54ee9:	0f b6 45 00          	movzx  eax,BYTE PTR [ebp+0x0]
   54eed:	8b 34 85 fd 48 05 00 	mov    esi,DWORD PTR [eax*4+0x548fd]
   54ef4:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   54efb:	03 3d 4b 4b 05 00    	add    edi,DWORD PTR ds:0x54b4b
   54f01:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54f07:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   54f0e:	03 3d 47 4b 05 00    	add    edi,DWORD PTR ds:0x54b47
   54f14:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54f1a:	8b 0d 6b 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b6b
   54f20:	51                   	push   ecx
   54f21:	57                   	push   edi
   54f22:	8b 0d 67 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b67
   54f28:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   54f2a:	5f                   	pop    edi
   54f2b:	59                   	pop    ecx
   54f2c:	81 c7 40 01 00 00    	add    edi,0x140
   54f32:	e2 ec                	loop   54f20 <wrf_entry+0x44bd8>
   54f34:	8b 4d 04             	mov    ecx,DWORD PTR [ebp+0x4]
   54f37:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   54f3e:	03 3d 7c 4b 05 00    	add    edi,DWORD PTR ds:0x54b7c
   54f44:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54f4a:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   54f51:	03 3d 78 4b 05 00    	add    edi,DWORD PTR ds:0x54b78
   54f57:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   54f5d:	8b df                	mov    ebx,edi
   54f5f:	50                   	push   eax
   54f60:	51                   	push   ecx
   54f61:	57                   	push   edi
   54f62:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   54f6c:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   54f76:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   54f80:	b8 6f 4b 05 00       	mov    eax,0x54b6f
   54f85:	b9 00 00 00 00       	mov    ecx,0x0
   54f8a:	83 f9 ff             	cmp    ecx,0xffffffff
   54f8d:	75 29                	jne    54fb8 <wrf_entry+0x44c70>
   54f8f:	50                   	push   eax
   54f90:	8b f8                	mov    edi,eax
   54f92:	b0 00                	mov    al,0x0
   54f94:	b9 ff ff 00 00       	mov    ecx,0xffff
   54f99:	57                   	push   edi
   54f9a:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   54f9c:	5f                   	pop    edi
   54f9d:	f7 d9                	neg    ecx
   54f9f:	81 c1 ff ff 00 00    	add    ecx,0xffff
   54fa5:	49                   	dec    ecx
   54fa6:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   54fad:	d1 e9                	shr    ecx,1
   54faf:	f7 d9                	neg    ecx
   54fb1:	81 c1 a0 00 00 00    	add    ecx,0xa0
   54fb7:	58                   	pop    eax
   54fb8:	bf 00 00 00 00       	mov    edi,0x0
   54fbd:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   54fc3:	03 f9                	add    edi,ecx
   54fc5:	03 fb                	add    edi,ebx
   54fc7:	e8 7d f6 fc ff       	call   24649 <wrf_entry+0x14301>
   54fcc:	5f                   	pop    edi
   54fcd:	59                   	pop    ecx
   54fce:	58                   	pop    eax
   54fcf:	50                   	push   eax
   54fd0:	53                   	push   ebx
   54fd1:	52                   	push   edx
   54fd2:	56                   	push   esi
   54fd3:	57                   	push   edi
   54fd4:	55                   	push   ebp
   54fd5:	8b c1                	mov    eax,ecx
   54fd7:	2b d2                	sub    edx,edx
   54fd9:	bb 68 10 00 00       	mov    ebx,0x1068
   54fde:	f7 f3                	div    ebx
   54fe0:	8b d8                	mov    ebx,eax
   54fe2:	69 db 68 10 00 00    	imul   ebx,ebx,0x1068
   54fe8:	2b cb                	sub    ecx,ebx
   54fea:	bb 02 00 00 00       	mov    ebx,0x2
   54fef:	51                   	push   ecx
   54ff0:	e8 cc f5 fc ff       	call   245c1 <wrf_entry+0x14279>
   54ff5:	59                   	pop    ecx
   54ff6:	5d                   	pop    ebp
   54ff7:	5f                   	pop    edi
   54ff8:	5e                   	pop    esi
   54ff9:	5a                   	pop    edx
   54ffa:	5b                   	pop    ebx
   54ffb:	58                   	pop    eax
   54ffc:	83 c7 18             	add    edi,0x18
   54fff:	50                   	push   eax
   55000:	53                   	push   ebx
   55001:	52                   	push   edx
   55002:	56                   	push   esi
   55003:	57                   	push   edi
   55004:	55                   	push   ebp
   55005:	8b c1                	mov    eax,ecx
   55007:	2b d2                	sub    edx,edx
   55009:	bb 46 00 00 00       	mov    ebx,0x46
   5500e:	f7 f3                	div    ebx
   55010:	8b d8                	mov    ebx,eax
   55012:	6b db 46             	imul   ebx,ebx,0x46
   55015:	2b cb                	sub    ecx,ebx
   55017:	bb 02 00 00 00       	mov    ebx,0x2
   5501c:	51                   	push   ecx
   5501d:	e8 9f f5 fc ff       	call   245c1 <wrf_entry+0x14279>
   55022:	59                   	pop    ecx
   55023:	5d                   	pop    ebp
   55024:	5f                   	pop    edi
   55025:	5e                   	pop    esi
   55026:	5a                   	pop    edx
   55027:	5b                   	pop    ebx
   55028:	58                   	pop    eax
   55029:	83 c7 18             	add    edi,0x18
   5502c:	50                   	push   eax
   5502d:	53                   	push   ebx
   5502e:	52                   	push   edx
   5502f:	56                   	push   esi
   55030:	57                   	push   edi
   55031:	55                   	push   ebp
   55032:	8b c1                	mov    eax,ecx
   55034:	bb 64 00 00 00       	mov    ebx,0x64
   55039:	f7 e3                	mul    ebx
   5503b:	bb 46 00 00 00       	mov    ebx,0x46
   55040:	f7 f3                	div    ebx
   55042:	bb 02 00 00 00       	mov    ebx,0x2
   55047:	e8 75 f5 fc ff       	call   245c1 <wrf_entry+0x14279>
   5504c:	5d                   	pop    ebp
   5504d:	5f                   	pop    edi
   5504e:	5e                   	pop    esi
   5504f:	5a                   	pop    edx
   55050:	5b                   	pop    ebx
   55051:	58                   	pop    eax
   55052:	8b 35 1d 49 05 00    	mov    esi,DWORD PTR ds:0x5491d
   55058:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   5505f:	03 3d 9c 4b 05 00    	add    edi,DWORD PTR ds:0x54b9c
   55065:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5506b:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   55072:	03 3d 98 4b 05 00    	add    edi,DWORD PTR ds:0x54b98
   55078:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   5507e:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   55084:	51                   	push   ecx
   55085:	57                   	push   edi
   55086:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   5508c:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   5508e:	5f                   	pop    edi
   5508f:	59                   	pop    ecx
   55090:	81 c7 40 01 00 00    	add    edi,0x140
   55096:	e2 ec                	loop   55084 <wrf_entry+0x44d3c>
   55098:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   5509f:	03 3d 2b 4b 05 00    	add    edi,DWORD PTR ds:0x54b2b
   550a5:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   550ab:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   550b2:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   550b8:	b9 08 00 00 00       	mov    ecx,0x8
   550bd:	51                   	push   ecx
   550be:	57                   	push   edi
   550bf:	b9 80 00 00 00       	mov    ecx,0x80
   550c4:	80 3f fb             	cmp    BYTE PTR [edi],0xfb
   550c7:	74 07                	je     550d0 <wrf_entry+0x44d88>
   550c9:	80 3f f5             	cmp    BYTE PTR [edi],0xf5
   550cc:	74 02                	je     550d0 <wrf_entry+0x44d88>
   550ce:	eb 07                	jmp    550d7 <wrf_entry+0x44d8f>
   550d0:	a0 c0 4b 05 00       	mov    al,ds:0x54bc0
   550d5:	88 07                	mov    BYTE PTR [edi],al
   550d7:	47                   	inc    edi
   550d8:	e2 ea                	loop   550c4 <wrf_entry+0x44d7c>
   550da:	5f                   	pop    edi
   550db:	81 c7 40 01 00 00    	add    edi,0x140
   550e1:	59                   	pop    ecx
   550e2:	e2 d9                	loop   550bd <wrf_entry+0x44d75>
   550e4:	8a 45 09             	mov    al,BYTE PTR [ebp+0x9]
   550e7:	a2 23 4b 05 00       	mov    ds:0x54b23,al
   550ec:	8a 45 0a             	mov    al,BYTE PTR [ebp+0xa]
   550ef:	a2 24 4b 05 00       	mov    ds:0x54b24,al
   550f4:	8a 45 0b             	mov    al,BYTE PTR [ebp+0xb]
   550f7:	a2 25 4b 05 00       	mov    ds:0x54b25,al
   550fc:	8b 34 95 fb 4a 05 00 	mov    esi,DWORD PTR [edx*4+0x54afb]
   55103:	03 35 2f 4b 05 00    	add    esi,DWORD PTR ds:0x54b2f
   55109:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55110:	03 3d 33 4b 05 00    	add    edi,DWORD PTR ds:0x54b33
   55116:	50                   	push   eax
   55117:	51                   	push   ecx
   55118:	57                   	push   edi
   55119:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   55123:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   5512d:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   55137:	b8 23 4b 05 00       	mov    eax,0x54b23
   5513c:	8b ce                	mov    ecx,esi
   5513e:	83 f9 ff             	cmp    ecx,0xffffffff
   55141:	75 29                	jne    5516c <wrf_entry+0x44e24>
   55143:	50                   	push   eax
   55144:	8b f8                	mov    edi,eax
   55146:	b0 00                	mov    al,0x0
   55148:	b9 ff ff 00 00       	mov    ecx,0xffff
   5514d:	57                   	push   edi
   5514e:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   55150:	5f                   	pop    edi
   55151:	f7 d9                	neg    ecx
   55153:	81 c1 ff ff 00 00    	add    ecx,0xffff
   55159:	49                   	dec    ecx
   5515a:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   55161:	d1 e9                	shr    ecx,1
   55163:	f7 d9                	neg    ecx
   55165:	81 c1 a0 00 00 00    	add    ecx,0xa0
   5516b:	58                   	pop    eax
   5516c:	8b ff                	mov    edi,edi
   5516e:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   55174:	03 f9                	add    edi,ecx
   55176:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   5517c:	e8 c8 f4 fc ff       	call   24649 <wrf_entry+0x14301>
   55181:	5f                   	pop    edi
   55182:	59                   	pop    ecx
   55183:	58                   	pop    eax
   55184:	0f b6 45 08          	movzx  eax,BYTE PTR [ebp+0x8]
   55188:	8b 34 85 fd 48 05 00 	mov    esi,DWORD PTR [eax*4+0x548fd]
   5518f:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55196:	03 3d 53 4b 05 00    	add    edi,DWORD PTR ds:0x54b53
   5519c:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   551a2:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   551a9:	03 3d 4f 4b 05 00    	add    edi,DWORD PTR ds:0x54b4f
   551af:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   551b5:	8b 0d 6b 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b6b
   551bb:	51                   	push   ecx
   551bc:	57                   	push   edi
   551bd:	8b 0d 67 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b67
   551c3:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   551c5:	5f                   	pop    edi
   551c6:	59                   	pop    ecx
   551c7:	81 c7 40 01 00 00    	add    edi,0x140
   551cd:	e2 ec                	loop   551bb <wrf_entry+0x44e73>
   551cf:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
   551d2:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   551d9:	03 3d 84 4b 05 00    	add    edi,DWORD PTR ds:0x54b84
   551df:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   551e5:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   551ec:	03 3d 80 4b 05 00    	add    edi,DWORD PTR ds:0x54b80
   551f2:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   551f8:	8b df                	mov    ebx,edi
   551fa:	50                   	push   eax
   551fb:	51                   	push   ecx
   551fc:	57                   	push   edi
   551fd:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   55207:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   55211:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   5521b:	b8 6f 4b 05 00       	mov    eax,0x54b6f
   55220:	b9 00 00 00 00       	mov    ecx,0x0
   55225:	83 f9 ff             	cmp    ecx,0xffffffff
   55228:	75 29                	jne    55253 <wrf_entry+0x44f0b>
   5522a:	50                   	push   eax
   5522b:	8b f8                	mov    edi,eax
   5522d:	b0 00                	mov    al,0x0
   5522f:	b9 ff ff 00 00       	mov    ecx,0xffff
   55234:	57                   	push   edi
   55235:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   55237:	5f                   	pop    edi
   55238:	f7 d9                	neg    ecx
   5523a:	81 c1 ff ff 00 00    	add    ecx,0xffff
   55240:	49                   	dec    ecx
   55241:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   55248:	d1 e9                	shr    ecx,1
   5524a:	f7 d9                	neg    ecx
   5524c:	81 c1 a0 00 00 00    	add    ecx,0xa0
   55252:	58                   	pop    eax
   55253:	bf 00 00 00 00       	mov    edi,0x0
   55258:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5525e:	03 f9                	add    edi,ecx
   55260:	03 fb                	add    edi,ebx
   55262:	e8 e2 f3 fc ff       	call   24649 <wrf_entry+0x14301>
   55267:	5f                   	pop    edi
   55268:	59                   	pop    ecx
   55269:	58                   	pop    eax
   5526a:	50                   	push   eax
   5526b:	53                   	push   ebx
   5526c:	52                   	push   edx
   5526d:	56                   	push   esi
   5526e:	57                   	push   edi
   5526f:	55                   	push   ebp
   55270:	8b c1                	mov    eax,ecx
   55272:	2b d2                	sub    edx,edx
   55274:	bb 68 10 00 00       	mov    ebx,0x1068
   55279:	f7 f3                	div    ebx
   5527b:	8b d8                	mov    ebx,eax
   5527d:	69 db 68 10 00 00    	imul   ebx,ebx,0x1068
   55283:	2b cb                	sub    ecx,ebx
   55285:	bb 02 00 00 00       	mov    ebx,0x2
   5528a:	51                   	push   ecx
   5528b:	e8 31 f3 fc ff       	call   245c1 <wrf_entry+0x14279>
   55290:	59                   	pop    ecx
   55291:	5d                   	pop    ebp
   55292:	5f                   	pop    edi
   55293:	5e                   	pop    esi
   55294:	5a                   	pop    edx
   55295:	5b                   	pop    ebx
   55296:	58                   	pop    eax
   55297:	83 c7 18             	add    edi,0x18
   5529a:	50                   	push   eax
   5529b:	53                   	push   ebx
   5529c:	52                   	push   edx
   5529d:	56                   	push   esi
   5529e:	57                   	push   edi
   5529f:	55                   	push   ebp
   552a0:	8b c1                	mov    eax,ecx
   552a2:	2b d2                	sub    edx,edx
   552a4:	bb 46 00 00 00       	mov    ebx,0x46
   552a9:	f7 f3                	div    ebx
   552ab:	8b d8                	mov    ebx,eax
   552ad:	6b db 46             	imul   ebx,ebx,0x46
   552b0:	2b cb                	sub    ecx,ebx
   552b2:	bb 02 00 00 00       	mov    ebx,0x2
   552b7:	51                   	push   ecx
   552b8:	e8 04 f3 fc ff       	call   245c1 <wrf_entry+0x14279>
   552bd:	59                   	pop    ecx
   552be:	5d                   	pop    ebp
   552bf:	5f                   	pop    edi
   552c0:	5e                   	pop    esi
   552c1:	5a                   	pop    edx
   552c2:	5b                   	pop    ebx
   552c3:	58                   	pop    eax
   552c4:	83 c7 18             	add    edi,0x18
   552c7:	50                   	push   eax
   552c8:	53                   	push   ebx
   552c9:	52                   	push   edx
   552ca:	56                   	push   esi
   552cb:	57                   	push   edi
   552cc:	55                   	push   ebp
   552cd:	8b c1                	mov    eax,ecx
   552cf:	bb 64 00 00 00       	mov    ebx,0x64
   552d4:	f7 e3                	mul    ebx
   552d6:	bb 46 00 00 00       	mov    ebx,0x46
   552db:	f7 f3                	div    ebx
   552dd:	bb 02 00 00 00       	mov    ebx,0x2
   552e2:	e8 da f2 fc ff       	call   245c1 <wrf_entry+0x14279>
   552e7:	5d                   	pop    ebp
   552e8:	5f                   	pop    edi
   552e9:	5e                   	pop    esi
   552ea:	5a                   	pop    edx
   552eb:	5b                   	pop    ebx
   552ec:	58                   	pop    eax
   552ed:	8b 35 21 49 05 00    	mov    esi,DWORD PTR ds:0x54921
   552f3:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   552fa:	03 3d a4 4b 05 00    	add    edi,DWORD PTR ds:0x54ba4
   55300:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   55306:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   5530d:	03 3d a0 4b 05 00    	add    edi,DWORD PTR ds:0x54ba0
   55313:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   55319:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   5531f:	51                   	push   ecx
   55320:	57                   	push   edi
   55321:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   55327:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55329:	5f                   	pop    edi
   5532a:	59                   	pop    ecx
   5532b:	81 c7 40 01 00 00    	add    edi,0x140
   55331:	e2 ec                	loop   5531f <wrf_entry+0x44fd7>
   55333:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   5533a:	03 3d 33 4b 05 00    	add    edi,DWORD PTR ds:0x54b33
   55340:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   55346:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   5534d:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   55353:	b9 08 00 00 00       	mov    ecx,0x8
   55358:	51                   	push   ecx
   55359:	57                   	push   edi
   5535a:	b9 80 00 00 00       	mov    ecx,0x80
   5535f:	80 3f fb             	cmp    BYTE PTR [edi],0xfb
   55362:	74 07                	je     5536b <wrf_entry+0x45023>
   55364:	80 3f f5             	cmp    BYTE PTR [edi],0xf5
   55367:	74 02                	je     5536b <wrf_entry+0x45023>
   55369:	eb 07                	jmp    55372 <wrf_entry+0x4502a>
   5536b:	a0 c1 4b 05 00       	mov    al,ds:0x54bc1
   55370:	88 07                	mov    BYTE PTR [edi],al
   55372:	47                   	inc    edi
   55373:	e2 ea                	loop   5535f <wrf_entry+0x45017>
   55375:	5f                   	pop    edi
   55376:	81 c7 40 01 00 00    	add    edi,0x140
   5537c:	59                   	pop    ecx
   5537d:	e2 d9                	loop   55358 <wrf_entry+0x45010>
   5537f:	8a 45 11             	mov    al,BYTE PTR [ebp+0x11]
   55382:	a2 23 4b 05 00       	mov    ds:0x54b23,al
   55387:	8a 45 12             	mov    al,BYTE PTR [ebp+0x12]
   5538a:	a2 24 4b 05 00       	mov    ds:0x54b24,al
   5538f:	8a 45 13             	mov    al,BYTE PTR [ebp+0x13]
   55392:	a2 25 4b 05 00       	mov    ds:0x54b25,al
   55397:	8b 34 95 fb 4a 05 00 	mov    esi,DWORD PTR [edx*4+0x54afb]
   5539e:	03 35 37 4b 05 00    	add    esi,DWORD PTR ds:0x54b37
   553a4:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   553ab:	03 3d 3b 4b 05 00    	add    edi,DWORD PTR ds:0x54b3b
   553b1:	50                   	push   eax
   553b2:	51                   	push   ecx
   553b3:	57                   	push   edi
   553b4:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   553be:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   553c8:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   553d2:	b8 23 4b 05 00       	mov    eax,0x54b23
   553d7:	8b ce                	mov    ecx,esi
   553d9:	83 f9 ff             	cmp    ecx,0xffffffff
   553dc:	75 29                	jne    55407 <wrf_entry+0x450bf>
   553de:	50                   	push   eax
   553df:	8b f8                	mov    edi,eax
   553e1:	b0 00                	mov    al,0x0
   553e3:	b9 ff ff 00 00       	mov    ecx,0xffff
   553e8:	57                   	push   edi
   553e9:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   553eb:	5f                   	pop    edi
   553ec:	f7 d9                	neg    ecx
   553ee:	81 c1 ff ff 00 00    	add    ecx,0xffff
   553f4:	49                   	dec    ecx
   553f5:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   553fc:	d1 e9                	shr    ecx,1
   553fe:	f7 d9                	neg    ecx
   55400:	81 c1 a0 00 00 00    	add    ecx,0xa0
   55406:	58                   	pop    eax
   55407:	8b ff                	mov    edi,edi
   55409:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5540f:	03 f9                	add    edi,ecx
   55411:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   55417:	e8 2d f2 fc ff       	call   24649 <wrf_entry+0x14301>
   5541c:	5f                   	pop    edi
   5541d:	59                   	pop    ecx
   5541e:	58                   	pop    eax
   5541f:	0f b6 45 10          	movzx  eax,BYTE PTR [ebp+0x10]
   55423:	8b 34 85 fd 48 05 00 	mov    esi,DWORD PTR [eax*4+0x548fd]
   5542a:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55431:	03 3d 5b 4b 05 00    	add    edi,DWORD PTR ds:0x54b5b
   55437:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5543d:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   55444:	03 3d 57 4b 05 00    	add    edi,DWORD PTR ds:0x54b57
   5544a:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   55450:	8b 0d 6b 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b6b
   55456:	51                   	push   ecx
   55457:	57                   	push   edi
   55458:	8b 0d 67 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b67
   5545e:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55460:	5f                   	pop    edi
   55461:	59                   	pop    ecx
   55462:	81 c7 40 01 00 00    	add    edi,0x140
   55468:	e2 ec                	loop   55456 <wrf_entry+0x4510e>
   5546a:	8b 4d 14             	mov    ecx,DWORD PTR [ebp+0x14]
   5546d:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55474:	03 3d 8c 4b 05 00    	add    edi,DWORD PTR ds:0x54b8c
   5547a:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   55480:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   55487:	03 3d 88 4b 05 00    	add    edi,DWORD PTR ds:0x54b88
   5548d:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   55493:	8b df                	mov    ebx,edi
   55495:	50                   	push   eax
   55496:	51                   	push   ecx
   55497:	57                   	push   edi
   55498:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   554a2:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   554ac:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   554b6:	b8 6f 4b 05 00       	mov    eax,0x54b6f
   554bb:	b9 00 00 00 00       	mov    ecx,0x0
   554c0:	83 f9 ff             	cmp    ecx,0xffffffff
   554c3:	75 29                	jne    554ee <wrf_entry+0x451a6>
   554c5:	50                   	push   eax
   554c6:	8b f8                	mov    edi,eax
   554c8:	b0 00                	mov    al,0x0
   554ca:	b9 ff ff 00 00       	mov    ecx,0xffff
   554cf:	57                   	push   edi
   554d0:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   554d2:	5f                   	pop    edi
   554d3:	f7 d9                	neg    ecx
   554d5:	81 c1 ff ff 00 00    	add    ecx,0xffff
   554db:	49                   	dec    ecx
   554dc:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   554e3:	d1 e9                	shr    ecx,1
   554e5:	f7 d9                	neg    ecx
   554e7:	81 c1 a0 00 00 00    	add    ecx,0xa0
   554ed:	58                   	pop    eax
   554ee:	bf 00 00 00 00       	mov    edi,0x0
   554f3:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   554f9:	03 f9                	add    edi,ecx
   554fb:	03 fb                	add    edi,ebx
   554fd:	e8 47 f1 fc ff       	call   24649 <wrf_entry+0x14301>
   55502:	5f                   	pop    edi
   55503:	59                   	pop    ecx
   55504:	58                   	pop    eax
   55505:	50                   	push   eax
   55506:	53                   	push   ebx
   55507:	52                   	push   edx
   55508:	56                   	push   esi
   55509:	57                   	push   edi
   5550a:	55                   	push   ebp
   5550b:	8b c1                	mov    eax,ecx
   5550d:	2b d2                	sub    edx,edx
   5550f:	bb 68 10 00 00       	mov    ebx,0x1068
   55514:	f7 f3                	div    ebx
   55516:	8b d8                	mov    ebx,eax
   55518:	69 db 68 10 00 00    	imul   ebx,ebx,0x1068
   5551e:	2b cb                	sub    ecx,ebx
   55520:	bb 02 00 00 00       	mov    ebx,0x2
   55525:	51                   	push   ecx
   55526:	e8 96 f0 fc ff       	call   245c1 <wrf_entry+0x14279>
   5552b:	59                   	pop    ecx
   5552c:	5d                   	pop    ebp
   5552d:	5f                   	pop    edi
   5552e:	5e                   	pop    esi
   5552f:	5a                   	pop    edx
   55530:	5b                   	pop    ebx
   55531:	58                   	pop    eax
   55532:	83 c7 18             	add    edi,0x18
   55535:	50                   	push   eax
   55536:	53                   	push   ebx
   55537:	52                   	push   edx
   55538:	56                   	push   esi
   55539:	57                   	push   edi
   5553a:	55                   	push   ebp
   5553b:	8b c1                	mov    eax,ecx
   5553d:	2b d2                	sub    edx,edx
   5553f:	bb 46 00 00 00       	mov    ebx,0x46
   55544:	f7 f3                	div    ebx
   55546:	8b d8                	mov    ebx,eax
   55548:	6b db 46             	imul   ebx,ebx,0x46
   5554b:	2b cb                	sub    ecx,ebx
   5554d:	bb 02 00 00 00       	mov    ebx,0x2
   55552:	51                   	push   ecx
   55553:	e8 69 f0 fc ff       	call   245c1 <wrf_entry+0x14279>
   55558:	59                   	pop    ecx
   55559:	5d                   	pop    ebp
   5555a:	5f                   	pop    edi
   5555b:	5e                   	pop    esi
   5555c:	5a                   	pop    edx
   5555d:	5b                   	pop    ebx
   5555e:	58                   	pop    eax
   5555f:	83 c7 18             	add    edi,0x18
   55562:	50                   	push   eax
   55563:	53                   	push   ebx
   55564:	52                   	push   edx
   55565:	56                   	push   esi
   55566:	57                   	push   edi
   55567:	55                   	push   ebp
   55568:	8b c1                	mov    eax,ecx
   5556a:	bb 64 00 00 00       	mov    ebx,0x64
   5556f:	f7 e3                	mul    ebx
   55571:	bb 46 00 00 00       	mov    ebx,0x46
   55576:	f7 f3                	div    ebx
   55578:	bb 02 00 00 00       	mov    ebx,0x2
   5557d:	e8 3f f0 fc ff       	call   245c1 <wrf_entry+0x14279>
   55582:	5d                   	pop    ebp
   55583:	5f                   	pop    edi
   55584:	5e                   	pop    esi
   55585:	5a                   	pop    edx
   55586:	5b                   	pop    ebx
   55587:	58                   	pop    eax
   55588:	8b 35 25 49 05 00    	mov    esi,DWORD PTR ds:0x54925
   5558e:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55595:	03 3d ac 4b 05 00    	add    edi,DWORD PTR ds:0x54bac
   5559b:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   555a1:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   555a8:	03 3d a8 4b 05 00    	add    edi,DWORD PTR ds:0x54ba8
   555ae:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   555b4:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   555ba:	51                   	push   ecx
   555bb:	57                   	push   edi
   555bc:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   555c2:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   555c4:	5f                   	pop    edi
   555c5:	59                   	pop    ecx
   555c6:	81 c7 40 01 00 00    	add    edi,0x140
   555cc:	e2 ec                	loop   555ba <wrf_entry+0x45272>
   555ce:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   555d5:	03 3d 3b 4b 05 00    	add    edi,DWORD PTR ds:0x54b3b
   555db:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   555e1:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   555e8:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   555ee:	b9 08 00 00 00       	mov    ecx,0x8
   555f3:	51                   	push   ecx
   555f4:	57                   	push   edi
   555f5:	b9 80 00 00 00       	mov    ecx,0x80
   555fa:	80 3f fb             	cmp    BYTE PTR [edi],0xfb
   555fd:	74 07                	je     55606 <wrf_entry+0x452be>
   555ff:	80 3f f5             	cmp    BYTE PTR [edi],0xf5
   55602:	74 02                	je     55606 <wrf_entry+0x452be>
   55604:	eb 07                	jmp    5560d <wrf_entry+0x452c5>
   55606:	a0 c2 4b 05 00       	mov    al,ds:0x54bc2
   5560b:	88 07                	mov    BYTE PTR [edi],al
   5560d:	47                   	inc    edi
   5560e:	e2 ea                	loop   555fa <wrf_entry+0x452b2>
   55610:	5f                   	pop    edi
   55611:	81 c7 40 01 00 00    	add    edi,0x140
   55617:	59                   	pop    ecx
   55618:	e2 d9                	loop   555f3 <wrf_entry+0x452ab>
   5561a:	8a 45 19             	mov    al,BYTE PTR [ebp+0x19]
   5561d:	a2 23 4b 05 00       	mov    ds:0x54b23,al
   55622:	8a 45 1a             	mov    al,BYTE PTR [ebp+0x1a]
   55625:	a2 24 4b 05 00       	mov    ds:0x54b24,al
   5562a:	8a 45 1b             	mov    al,BYTE PTR [ebp+0x1b]
   5562d:	a2 25 4b 05 00       	mov    ds:0x54b25,al
   55632:	8b 34 95 fb 4a 05 00 	mov    esi,DWORD PTR [edx*4+0x54afb]
   55639:	03 35 3f 4b 05 00    	add    esi,DWORD PTR ds:0x54b3f
   5563f:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55646:	03 3d 43 4b 05 00    	add    edi,DWORD PTR ds:0x54b43
   5564c:	50                   	push   eax
   5564d:	51                   	push   ecx
   5564e:	57                   	push   edi
   5564f:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   55659:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   55663:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   5566d:	b8 23 4b 05 00       	mov    eax,0x54b23
   55672:	8b ce                	mov    ecx,esi
   55674:	83 f9 ff             	cmp    ecx,0xffffffff
   55677:	75 29                	jne    556a2 <wrf_entry+0x4535a>
   55679:	50                   	push   eax
   5567a:	8b f8                	mov    edi,eax
   5567c:	b0 00                	mov    al,0x0
   5567e:	b9 ff ff 00 00       	mov    ecx,0xffff
   55683:	57                   	push   edi
   55684:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   55686:	5f                   	pop    edi
   55687:	f7 d9                	neg    ecx
   55689:	81 c1 ff ff 00 00    	add    ecx,0xffff
   5568f:	49                   	dec    ecx
   55690:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   55697:	d1 e9                	shr    ecx,1
   55699:	f7 d9                	neg    ecx
   5569b:	81 c1 a0 00 00 00    	add    ecx,0xa0
   556a1:	58                   	pop    eax
   556a2:	8b ff                	mov    edi,edi
   556a4:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   556aa:	03 f9                	add    edi,ecx
   556ac:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   556b2:	e8 92 ef fc ff       	call   24649 <wrf_entry+0x14301>
   556b7:	5f                   	pop    edi
   556b8:	59                   	pop    ecx
   556b9:	58                   	pop    eax
   556ba:	0f b6 45 18          	movzx  eax,BYTE PTR [ebp+0x18]
   556be:	8b 34 85 fd 48 05 00 	mov    esi,DWORD PTR [eax*4+0x548fd]
   556c5:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   556cc:	03 3d 63 4b 05 00    	add    edi,DWORD PTR ds:0x54b63
   556d2:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   556d8:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   556df:	03 3d 5f 4b 05 00    	add    edi,DWORD PTR ds:0x54b5f
   556e5:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   556eb:	8b 0d 6b 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b6b
   556f1:	51                   	push   ecx
   556f2:	57                   	push   edi
   556f3:	8b 0d 67 4b 05 00    	mov    ecx,DWORD PTR ds:0x54b67
   556f9:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   556fb:	5f                   	pop    edi
   556fc:	59                   	pop    ecx
   556fd:	81 c7 40 01 00 00    	add    edi,0x140
   55703:	e2 ec                	loop   556f1 <wrf_entry+0x453a9>
   55705:	8b 4d 1c             	mov    ecx,DWORD PTR [ebp+0x1c]
   55708:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   5570f:	03 3d 94 4b 05 00    	add    edi,DWORD PTR ds:0x54b94
   55715:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5571b:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   55722:	03 3d 90 4b 05 00    	add    edi,DWORD PTR ds:0x54b90
   55728:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   5572e:	8b df                	mov    ebx,edi
   55730:	50                   	push   eax
   55731:	51                   	push   ecx
   55732:	57                   	push   edi
   55733:	c7 05 a5 46 02 00 44 49 02 00 	mov    DWORD PTR ds:0x246a5,0x24944
   5573d:	c7 05 a9 46 02 00 08 00 00 00 	mov    DWORD PTR ds:0x246a9,0x8
   55747:	c7 05 ad 46 02 00 63 00 00 00 	mov    DWORD PTR ds:0x246ad,0x63
   55751:	b8 6f 4b 05 00       	mov    eax,0x54b6f
   55756:	b9 00 00 00 00       	mov    ecx,0x0
   5575b:	83 f9 ff             	cmp    ecx,0xffffffff
   5575e:	75 29                	jne    55789 <wrf_entry+0x45441>
   55760:	50                   	push   eax
   55761:	8b f8                	mov    edi,eax
   55763:	b0 00                	mov    al,0x0
   55765:	b9 ff ff 00 00       	mov    ecx,0xffff
   5576a:	57                   	push   edi
   5576b:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   5576d:	5f                   	pop    edi
   5576e:	f7 d9                	neg    ecx
   55770:	81 c1 ff ff 00 00    	add    ecx,0xffff
   55776:	49                   	dec    ecx
   55777:	0f af 0d a9 46 02 00 	imul   ecx,DWORD PTR ds:0x246a9
   5577e:	d1 e9                	shr    ecx,1
   55780:	f7 d9                	neg    ecx
   55782:	81 c1 a0 00 00 00    	add    ecx,0xa0
   55788:	58                   	pop    eax
   55789:	bf 00 00 00 00       	mov    edi,0x0
   5578e:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   55794:	03 f9                	add    edi,ecx
   55796:	03 fb                	add    edi,ebx
   55798:	e8 ac ee fc ff       	call   24649 <wrf_entry+0x14301>
   5579d:	5f                   	pop    edi
   5579e:	59                   	pop    ecx
   5579f:	58                   	pop    eax
   557a0:	50                   	push   eax
   557a1:	53                   	push   ebx
   557a2:	52                   	push   edx
   557a3:	56                   	push   esi
   557a4:	57                   	push   edi
   557a5:	55                   	push   ebp
   557a6:	8b c1                	mov    eax,ecx
   557a8:	2b d2                	sub    edx,edx
   557aa:	bb 68 10 00 00       	mov    ebx,0x1068
   557af:	f7 f3                	div    ebx
   557b1:	8b d8                	mov    ebx,eax
   557b3:	69 db 68 10 00 00    	imul   ebx,ebx,0x1068
   557b9:	2b cb                	sub    ecx,ebx
   557bb:	bb 02 00 00 00       	mov    ebx,0x2
   557c0:	51                   	push   ecx
   557c1:	e8 fb ed fc ff       	call   245c1 <wrf_entry+0x14279>
   557c6:	59                   	pop    ecx
   557c7:	5d                   	pop    ebp
   557c8:	5f                   	pop    edi
   557c9:	5e                   	pop    esi
   557ca:	5a                   	pop    edx
   557cb:	5b                   	pop    ebx
   557cc:	58                   	pop    eax
   557cd:	83 c7 18             	add    edi,0x18
   557d0:	50                   	push   eax
   557d1:	53                   	push   ebx
   557d2:	52                   	push   edx
   557d3:	56                   	push   esi
   557d4:	57                   	push   edi
   557d5:	55                   	push   ebp
   557d6:	8b c1                	mov    eax,ecx
   557d8:	2b d2                	sub    edx,edx
   557da:	bb 46 00 00 00       	mov    ebx,0x46
   557df:	f7 f3                	div    ebx
   557e1:	8b d8                	mov    ebx,eax
   557e3:	6b db 46             	imul   ebx,ebx,0x46
   557e6:	2b cb                	sub    ecx,ebx
   557e8:	bb 02 00 00 00       	mov    ebx,0x2
   557ed:	51                   	push   ecx
   557ee:	e8 ce ed fc ff       	call   245c1 <wrf_entry+0x14279>
   557f3:	59                   	pop    ecx
   557f4:	5d                   	pop    ebp
   557f5:	5f                   	pop    edi
   557f6:	5e                   	pop    esi
   557f7:	5a                   	pop    edx
   557f8:	5b                   	pop    ebx
   557f9:	58                   	pop    eax
   557fa:	83 c7 18             	add    edi,0x18
   557fd:	50                   	push   eax
   557fe:	53                   	push   ebx
   557ff:	52                   	push   edx
   55800:	56                   	push   esi
   55801:	57                   	push   edi
   55802:	55                   	push   ebp
   55803:	8b c1                	mov    eax,ecx
   55805:	bb 64 00 00 00       	mov    ebx,0x64
   5580a:	f7 e3                	mul    ebx
   5580c:	bb 46 00 00 00       	mov    ebx,0x46
   55811:	f7 f3                	div    ebx
   55813:	bb 02 00 00 00       	mov    ebx,0x2
   55818:	e8 a4 ed fc ff       	call   245c1 <wrf_entry+0x14279>
   5581d:	5d                   	pop    ebp
   5581e:	5f                   	pop    edi
   5581f:	5e                   	pop    esi
   55820:	5a                   	pop    edx
   55821:	5b                   	pop    ebx
   55822:	58                   	pop    eax
   55823:	8b 35 29 49 05 00    	mov    esi,DWORD PTR ds:0x54929
   55829:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55830:	03 3d b4 4b 05 00    	add    edi,DWORD PTR ds:0x54bb4
   55836:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5583c:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   55843:	03 3d b0 4b 05 00    	add    edi,DWORD PTR ds:0x54bb0
   55849:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   5584f:	8b 0d bc 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bbc
   55855:	51                   	push   ecx
   55856:	57                   	push   edi
   55857:	8b 0d b8 4b 05 00    	mov    ecx,DWORD PTR ds:0x54bb8
   5585d:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   5585f:	5f                   	pop    edi
   55860:	59                   	pop    ecx
   55861:	81 c7 40 01 00 00    	add    edi,0x140
   55867:	e2 ec                	loop   55855 <wrf_entry+0x4550d>
   55869:	8b 3c 95 0b 4b 05 00 	mov    edi,DWORD PTR [edx*4+0x54b0b]
   55870:	03 3d 43 4b 05 00    	add    edi,DWORD PTR ds:0x54b43
   55876:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   5587c:	03 3c 95 fb 4a 05 00 	add    edi,DWORD PTR [edx*4+0x54afb]
   55883:	03 3d 1d 4a 05 00    	add    edi,DWORD PTR ds:0x54a1d
   55889:	b9 08 00 00 00       	mov    ecx,0x8
   5588e:	51                   	push   ecx
   5588f:	57                   	push   edi
   55890:	b9 80 00 00 00       	mov    ecx,0x80
   55895:	80 3f fb             	cmp    BYTE PTR [edi],0xfb
   55898:	74 07                	je     558a1 <wrf_entry+0x45559>
   5589a:	80 3f f5             	cmp    BYTE PTR [edi],0xf5
   5589d:	74 02                	je     558a1 <wrf_entry+0x45559>
   5589f:	eb 07                	jmp    558a8 <wrf_entry+0x45560>
   558a1:	a0 c3 4b 05 00       	mov    al,ds:0x54bc3
   558a6:	88 07                	mov    BYTE PTR [edi],al
   558a8:	47                   	inc    edi
   558a9:	e2 ea                	loop   55895 <wrf_entry+0x4554d>
   558ab:	5f                   	pop    edi
   558ac:	81 c7 40 01 00 00    	add    edi,0x140
   558b2:	59                   	pop    ecx
   558b3:	e2 d9                	loop   5588e <wrf_entry+0x45546>
   558b5:	83 c5 20             	add    ebp,0x20
   558b8:	ff 05 19 4a 05 00    	inc    DWORD PTR ds:0x54a19
   558be:	83 3d 19 4a 05 00 04 	cmp    DWORD PTR ds:0x54a19,0x4
   558c5:	0f 8c df f4 ff ff    	jl     54daa <wrf_entry+0x44a62>
   558cb:	81 05 1d 4a 05 00 00 fa 00 00 	add    DWORD PTR ds:0x54a1d,0xfa00
   558d5:	ff 05 15 4a 05 00    	inc    DWORD PTR ds:0x54a15
   558db:	83 3d 15 4a 05 00 04 	cmp    DWORD PTR ds:0x54a15,0x4
   558e2:	0f 8c 30 f3 ff ff    	jl     54c18 <wrf_entry+0x448d0>
   558e8:	61                   	popa
   558e9:	c3                   	ret
   558ea:	60                   	pusha
   558eb:	8b 3d 5a 45 03 00    	mov    edi,DWORD PTR ds:0x3455a
   558f1:	bb 66 48 03 00       	mov    ebx,0x34866
   558f6:	be e6 54 03 00       	mov    esi,0x354e6
   558fb:	bd 20 03 00 00       	mov    ebp,0x320
   55900:	57                   	push   edi
   55901:	89 33                	mov    DWORD PTR [ebx],esi
   55903:	83 c3 04             	add    ebx,0x4
   55906:	2a c0                	sub    al,al
   55908:	b9 40 01 00 00       	mov    ecx,0x140
   5590d:	8b d1                	mov    edx,ecx
   5590f:	f3 ae                	repz scas al,BYTE PTR es:[edi]
   55911:	4f                   	dec    edi
   55912:	83 f9 00             	cmp    ecx,0x0
   55915:	7e 20                	jle    55937 <wrf_entry+0x455ef>
   55917:	2b d1                	sub    edx,ecx
   55919:	4a                   	dec    edx
   5591a:	89 16                	mov    DWORD PTR [esi],edx
   5591c:	83 c6 04             	add    esi,0x4
   5591f:	41                   	inc    ecx
   55920:	8b d1                	mov    edx,ecx
   55922:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   55924:	4f                   	dec    edi
   55925:	83 f9 00             	cmp    ecx,0x0
   55928:	7e 0d                	jle    55937 <wrf_entry+0x455ef>
   5592a:	2b d1                	sub    edx,ecx
   5592c:	4a                   	dec    edx
   5592d:	89 16                	mov    DWORD PTR [esi],edx
   5592f:	83 c6 04             	add    esi,0x4
   55932:	41                   	inc    ecx
   55933:	8b d1                	mov    edx,ecx
   55935:	eb d8                	jmp    5590f <wrf_entry+0x455c7>
   55937:	5f                   	pop    edi
   55938:	81 c7 40 01 00 00    	add    edi,0x140
   5593e:	c7 06 ff ff ff ff    	mov    DWORD PTR [esi],0xffffffff
   55944:	83 c6 04             	add    esi,0x4
   55947:	4d                   	dec    ebp
   55948:	75 b6                	jne    55900 <wrf_entry+0x455b8>
   5594a:	61                   	popa
   5594b:	c3                   	ret
   5594c:	60                   	pusha
   5594d:	bb 66 48 03 00       	mov    ebx,0x34866
   55952:	a1 e6 48 05 00       	mov    eax,ds:0x548e6
   55957:	c1 e0 02             	shl    eax,0x2
   5595a:	03 d8                	add    ebx,eax
   5595c:	8b 35 5a 45 03 00    	mov    esi,DWORD PTR ds:0x3455a
   55962:	a1 e6 48 05 00       	mov    eax,ds:0x548e6
   55967:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   5596d:	03 f0                	add    esi,eax
   5596f:	8b 3d 84 09 01 00    	mov    edi,DWORD PTR ds:0x10984
   55975:	b9 c8 00 00 00       	mov    ecx,0xc8
   5597a:	51                   	push   ecx
   5597b:	56                   	push   esi
   5597c:	57                   	push   edi
   5597d:	8b 13                	mov    edx,DWORD PTR [ebx]
   5597f:	8b 02                	mov    eax,DWORD PTR [edx]
   55981:	83 c2 04             	add    edx,0x4
   55984:	83 f8 ff             	cmp    eax,0xffffffff
   55987:	74 30                	je     559b9 <wrf_entry+0x45671>
   55989:	03 f0                	add    esi,eax
   5598b:	03 f8                	add    edi,eax
   5598d:	8b 02                	mov    eax,DWORD PTR [edx]
   5598f:	83 c2 04             	add    edx,0x4
   55992:	83 f8 ff             	cmp    eax,0xffffffff
   55995:	74 22                	je     559b9 <wrf_entry+0x45671>
   55997:	83 f8 03             	cmp    eax,0x3
   5599a:	7e 14                	jle    559b0 <wrf_entry+0x45668>
   5599c:	8b cf                	mov    ecx,edi
   5599e:	f6 d1                	not    cl
   559a0:	fe c1                	inc    cl
   559a2:	83 e1 03             	and    ecx,0x3
   559a5:	2b c1                	sub    eax,ecx
   559a7:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   559a9:	8b c8                	mov    ecx,eax
   559ab:	c1 e9 02             	shr    ecx,0x2
   559ae:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   559b0:	8b c8                	mov    ecx,eax
   559b2:	83 e1 03             	and    ecx,0x3
   559b5:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   559b7:	eb c6                	jmp    5597f <wrf_entry+0x45637>
   559b9:	5f                   	pop    edi
   559ba:	81 c7 40 01 00 00    	add    edi,0x140
   559c0:	5e                   	pop    esi
   559c1:	81 c6 40 01 00 00    	add    esi,0x140
   559c7:	83 c3 04             	add    ebx,0x4
   559ca:	59                   	pop    ecx
   559cb:	e2 ad                	loop   5597a <wrf_entry+0x45632>
   559cd:	61                   	popa
   559ce:	c3                   	ret
	...
   559d7:	60                   	pusha
   559d8:	83 3d e6 48 05 00 00 	cmp    DWORD PTR ds:0x548e6,0x0
   559df:	74 26                	je     55a07 <wrf_entry+0x456bf>
   559e1:	81 3d e6 48 05 00 c8 00 00 00 	cmp    DWORD PTR ds:0x548e6,0xc8
   559eb:	74 1a                	je     55a07 <wrf_entry+0x456bf>
   559ed:	81 3d e6 48 05 00 90 01 00 00 	cmp    DWORD PTR ds:0x548e6,0x190
   559f7:	74 0e                	je     55a07 <wrf_entry+0x456bf>
   559f9:	81 3d e6 48 05 00 58 02 00 00 	cmp    DWORD PTR ds:0x548e6,0x258
   55a03:	74 02                	je     55a07 <wrf_entry+0x456bf>
   55a05:	eb 1e                	jmp    55a25 <wrf_entry+0x456dd>
   55a07:	a1 1c 45 02 00       	mov    eax,ds:0x2451c
   55a0c:	29 05 d3 59 05 00    	sub    DWORD PTR ds:0x559d3,eax
   55a12:	83 3d d3 59 05 00 00 	cmp    DWORD PTR ds:0x559d3,0x0
   55a19:	7f 2d                	jg     55a48 <wrf_entry+0x45700>
   55a1b:	a1 cf 59 05 00       	mov    eax,ds:0x559cf
   55a20:	a3 d3 59 05 00       	mov    ds:0x559d3,eax
   55a25:	a1 e6 48 05 00       	mov    eax,ds:0x548e6
   55a2a:	83 c0 04             	add    eax,0x4
   55a2d:	3d 58 02 00 00       	cmp    eax,0x258
   55a32:	7e 0f                	jle    55a43 <wrf_entry+0x456fb>
   55a34:	b8 58 02 00 00       	mov    eax,0x258
   55a39:	c7 05 5e 45 03 00 01 00 00 00 	mov    DWORD PTR ds:0x3455e,0x1
   55a43:	a3 e6 48 05 00       	mov    ds:0x548e6,eax
   55a48:	61                   	popa
   55a49:	c3                   	ret
   55a4a:	60                   	pusha
   55a4b:	e8 73 ef ff ff       	call   549c3 <wrf_entry+0x4467b>
   55a50:	e8 d8 ee ff ff       	call   5492d <wrf_entry+0x445e5>
   55a55:	8b 35 56 45 03 00    	mov    esi,DWORD PTR ds:0x34556
   55a5b:	83 c6 20             	add    esi,0x20
   55a5e:	bf 66 45 03 00       	mov    edi,0x34566
   55a63:	b9 00 03 00 00       	mov    ecx,0x300
   55a68:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55a6a:	e8 6d f1 ff ff       	call   54bdc <wrf_entry+0x44894>
   55a6f:	e8 76 fe ff ff       	call   558ea <wrf_entry+0x455a2>
   55a74:	be 66 45 03 00       	mov    esi,0x34566
   55a79:	89 35 3c 38 03 00    	mov    DWORD PTR ds:0x3383c,esi
   55a7f:	e8 e2 e0 fd ff       	call   33b66 <wrf_entry+0x2381e>
   55a84:	61                   	popa
   55a85:	c3                   	ret
   55a86:	60                   	pusha
   55a87:	b0 00                	mov    al,0x0
   55a89:	b9 00 01 00 00       	mov    ecx,0x100
   55a8e:	be 66 45 03 00       	mov    esi,0x34566
   55a93:	89 35 3c 38 03 00    	mov    DWORD PTR ds:0x3383c,esi
   55a99:	e8 aa e0 fd ff       	call   33b48 <wrf_entry+0x23800>
   55a9e:	e8 de e0 fd ff       	call   33b81 <wrf_entry+0x23839>
   55aa3:	c7 05 1d 38 03 00 01 00 00 00 	mov    DWORD PTR ds:0x3381d,0x1
   55aad:	c6 05 31 38 03 00 04 	mov    BYTE PTR ds:0x33831,0x4
   55ab4:	c7 05 e6 48 05 00 00 00 00 00 	mov    DWORD PTR ds:0x548e6,0x0
   55abe:	be 0e 42 03 00       	mov    esi,0x3420e
   55ac3:	81 c6 c0 00 00 00    	add    esi,0xc0
   55ac9:	83 7e 0b 00          	cmp    DWORD PTR [esi+0xb],0x0
   55acd:	74 16                	je     55ae5 <wrf_entry+0x4579d>
   55acf:	c7 05 cf 59 05 00 bc 02 00 00 	mov    DWORD PTR ds:0x559cf,0x2bc
   55ad9:	c7 05 d3 59 05 00 bc 02 00 00 	mov    DWORD PTR ds:0x559d3,0x2bc
   55ae3:	eb 14                	jmp    55af9 <wrf_entry+0x457b1>
   55ae5:	c7 05 cf 59 05 00 d2 00 00 00 	mov    DWORD PTR ds:0x559cf,0xd2
   55aef:	c7 05 d3 59 05 00 d2 00 00 00 	mov    DWORD PTR ds:0x559d3,0xd2
   55af9:	c7 05 5e 45 03 00 00 00 00 00 	mov    DWORD PTR ds:0x3455e,0x0
   55b03:	c7 05 62 45 03 00 00 00 00 00 	mov    DWORD PTR ds:0x34562,0x0
   55b0d:	61                   	popa
   55b0e:	c3                   	ret
   55b0f:	60                   	pusha
   55b10:	e8 37 fe ff ff       	call   5594c <wrf_entry+0x45604>
   55b15:	e8 bd fe ff ff       	call   559d7 <wrf_entry+0x4568f>
   55b1a:	80 3d 03 09 01 00 00 	cmp    BYTE PTR ds:0x10903,0x0
   55b21:	74 0f                	je     55b32 <wrf_entry+0x457ea>
   55b23:	c7 05 5e 45 03 00 01 00 00 00 	mov    DWORD PTR ds:0x3455e,0x1
   55b2d:	eb 62                	jmp    55b91 <wrf_entry+0x45849>
   55b2f:	90                   	nop
   55b30:	90                   	nop
   55b31:	90                   	nop
   55b32:	0f b6 05 18 45 02 00 	movzx  eax,BYTE PTR ds:0x24518
   55b39:	0f ba e0 07          	bt     eax,0x7
   55b3d:	73 19                	jae    55b58 <wrf_entry+0x45810>
   55b3f:	f7 05 d4 1c 03 00 ff 00 00 00 	test   DWORD PTR ds:0x31cd4,0xff
   55b49:	75 0d                	jne    55b58 <wrf_entry+0x45810>
   55b4b:	66 f7 05 7d 13 03 00 f0 00 	test   WORD PTR ds:0x3137d,0xf0
   55b54:	75 02                	jne    55b58 <wrf_entry+0x45810>
   55b56:	eb 39                	jmp    55b91 <wrf_entry+0x45849>
   55b58:	83 3d e6 48 05 00 00 	cmp    DWORD PTR ds:0x548e6,0x0
   55b5f:	74 26                	je     55b87 <wrf_entry+0x4583f>
   55b61:	81 3d e6 48 05 00 c8 00 00 00 	cmp    DWORD PTR ds:0x548e6,0xc8
   55b6b:	74 1a                	je     55b87 <wrf_entry+0x4583f>
   55b6d:	81 3d e6 48 05 00 90 01 00 00 	cmp    DWORD PTR ds:0x548e6,0x190
   55b77:	74 0e                	je     55b87 <wrf_entry+0x4583f>
   55b79:	81 3d e6 48 05 00 58 02 00 00 	cmp    DWORD PTR ds:0x548e6,0x258
   55b83:	74 02                	je     55b87 <wrf_entry+0x4583f>
   55b85:	eb 0a                	jmp    55b91 <wrf_entry+0x45849>
   55b87:	c7 05 d3 59 05 00 00 00 00 00 	mov    DWORD PTR ds:0x559d3,0x0
   55b91:	83 3d 5e 45 03 00 00 	cmp    DWORD PTR ds:0x3455e,0x0
   55b98:	74 2a                	je     55bc4 <wrf_entry+0x4587c>
   55b9a:	83 3d 62 45 03 00 00 	cmp    DWORD PTR ds:0x34562,0x0
   55ba1:	74 0b                	je     55bae <wrf_entry+0x45866>
   55ba3:	83 3d 1d 38 03 00 00 	cmp    DWORD PTR ds:0x3381d,0x0
   55baa:	74 1b                	je     55bc7 <wrf_entry+0x4587f>
   55bac:	eb 16                	jmp    55bc4 <wrf_entry+0x4587c>
   55bae:	c7 05 62 45 03 00 01 00 00 00 	mov    DWORD PTR ds:0x34562,0x1
   55bb8:	c7 05 1d 38 03 00 02 00 00 00 	mov    DWORD PTR ds:0x3381d,0x2
   55bc2:	eb 00                	jmp    55bc4 <wrf_entry+0x4587c>
   55bc4:	61                   	popa
   55bc5:	f8                   	clc
   55bc6:	c3                   	ret
   55bc7:	61                   	popa
   55bc8:	f9                   	stc
   55bc9:	c3                   	ret
   55bca:	c7 05 98 85 05 00 bc 85 05 00 	mov    DWORD PTR ds:0x58598,0x585bc
   55bd4:	c7 05 7c 5d 05 00 8c 5d 05 00 	mov    DWORD PTR ds:0x55d7c,0x55d8c
   55bde:	c7 05 80 5d 05 00 8c 5d 05 00 	mov    DWORD PTR ds:0x55d80,0x55d8c
   55be8:	c7 05 84 5d 05 00 8c 5d 05 00 	mov    DWORD PTR ds:0x55d84,0x55d8c
   55bf2:	c7 05 88 5d 05 00 8c 5d 05 00 	mov    DWORD PTR ds:0x55d88,0x55d8c
   55bfc:	ba 1d 5c 05 00       	mov    edx,0x55c1d
   55c01:	e8 fc a8 fb ff       	call   10502 <wrf_entry+0x1ba>
   55c06:	e8 68 a9 fb ff       	call   10573 <wrf_entry+0x22b>
   55c0b:	8b c8                	mov    ecx,eax
   55c0d:	ba 78 62 05 00       	mov    edx,0x56278
   55c12:	e8 9d a9 fb ff       	call   105b4 <wrf_entry+0x26c>
   55c17:	e8 45 a9 fb ff       	call   10561 <wrf_entry+0x219>
   55c1c:	c3                   	ret
   55c1d:	68 69 73 63 6f       	push   0x6f637369
   55c22:	72 65                	jb     55c89 <wrf_entry+0x45941>
   55c24:	5c                   	pop    esp
   55c25:	66 6c                	data16 ins BYTE PTR es:[edi],dx
   55c27:	67 5f                	addr16 pop edi
   55c29:	74 69                	je     55c94 <wrf_entry+0x4594c>
   55c2b:	6c                   	ins    BYTE PTR es:[edi],dx
   55c2c:	65 2e 72 61          	gs cs jb 55c91 <wrf_entry+0x45949>
   55c30:	77 00                	ja     55c32 <wrf_entry+0x458ea>
   55c32:	e8 0b 00 00 00       	call   55c42 <wrf_entry+0x458fa>
   55c37:	e8 d3 00 00 00       	call   55d0f <wrf_entry+0x459c7>
   55c3c:	e8 66 00 00 00       	call   55ca7 <wrf_entry+0x4595f>
   55c41:	c3                   	ret
   55c42:	a1 7c 5d 05 00       	mov    eax,ds:0x55d7c
   55c47:	83 c0 02             	add    eax,0x2
   55c4a:	3d 02 60 05 00       	cmp    eax,0x56002
   55c4f:	7c 05                	jl     55c56 <wrf_entry+0x4590e>
   55c51:	2d 76 02 00 00       	sub    eax,0x276
   55c56:	a3 7c 5d 05 00       	mov    ds:0x55d7c,eax
   55c5b:	a1 80 5d 05 00       	mov    eax,ds:0x55d80
   55c60:	83 e8 01             	sub    eax,0x1
   55c63:	3d 8c 5d 05 00       	cmp    eax,0x55d8c
   55c68:	7d 05                	jge    55c6f <wrf_entry+0x45927>
   55c6a:	05 76 02 00 00       	add    eax,0x276
   55c6f:	a3 80 5d 05 00       	mov    ds:0x55d80,eax
   55c74:	a1 84 5d 05 00       	mov    eax,ds:0x55d84
   55c79:	83 e8 03             	sub    eax,0x3
   55c7c:	3d 8c 5d 05 00       	cmp    eax,0x55d8c
   55c81:	7d 05                	jge    55c88 <wrf_entry+0x45940>
   55c83:	05 76 02 00 00       	add    eax,0x276
   55c88:	a3 84 5d 05 00       	mov    ds:0x55d84,eax
   55c8d:	a1 88 5d 05 00       	mov    eax,ds:0x55d88
   55c92:	83 c0 03             	add    eax,0x3
   55c95:	3d 02 60 05 00       	cmp    eax,0x56002
   55c9a:	7c 05                	jl     55ca1 <wrf_entry+0x45959>
   55c9c:	2d 76 02 00 00       	sub    eax,0x276
   55ca1:	a3 88 5d 05 00       	mov    ds:0x55d88,eax
   55ca6:	c3                   	ret
   55ca7:	8b 3d 84 09 01 00    	mov    edi,DWORD PTR ds:0x10984
   55cad:	8b 1d 7c 5d 05 00    	mov    ebx,DWORD PTR ds:0x55d7c
   55cb3:	8b 2d 84 5d 05 00    	mov    ebp,DWORD PTR ds:0x55d84
   55cb9:	ba 40 00 00 00       	mov    edx,0x40
   55cbe:	e8 1f 00 00 00       	call   55ce2 <wrf_entry+0x4599a>
   55cc3:	ba 40 00 00 00       	mov    edx,0x40
   55cc8:	e8 15 00 00 00       	call   55ce2 <wrf_entry+0x4599a>
   55ccd:	ba 40 00 00 00       	mov    edx,0x40
   55cd2:	e8 0b 00 00 00       	call   55ce2 <wrf_entry+0x4599a>
   55cd7:	ba 08 00 00 00       	mov    edx,0x8
   55cdc:	e8 01 00 00 00       	call   55ce2 <wrf_entry+0x4599a>
   55ce1:	c3                   	ret
   55ce2:	8b 35 98 85 05 00    	mov    esi,DWORD PTR ds:0x58598
   55ce8:	56                   	push   esi
   55ce9:	0f b6 03             	movzx  eax,BYTE PTR [ebx]
   55cec:	83 c3 01             	add    ebx,0x1
   55cef:	0f b6 4d 00          	movzx  ecx,BYTE PTR [ebp+0x0]
   55cf3:	83 c5 03             	add    ebp,0x3
   55cf6:	03 c1                	add    eax,ecx
   55cf8:	c1 e8 03             	shr    eax,0x3
   55cfb:	03 f0                	add    esi,eax
   55cfd:	b9 50 00 00 00       	mov    ecx,0x50
   55d02:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   55d04:	5e                   	pop    esi
   55d05:	81 c6 80 01 00 00    	add    esi,0x180
   55d0b:	4a                   	dec    edx
   55d0c:	75 da                	jne    55ce8 <wrf_entry+0x459a0>
   55d0e:	c3                   	ret
   55d0f:	8b 1d 80 5d 05 00    	mov    ebx,DWORD PTR ds:0x55d80
   55d15:	8b 2d 88 5d 05 00    	mov    ebp,DWORD PTR ds:0x55d88
   55d1b:	be 98 65 05 00       	mov    esi,0x56598
   55d20:	8b 3d 98 85 05 00    	mov    edi,DWORD PTR ds:0x58598
   55d26:	b9 80 01 00 00       	mov    ecx,0x180
   55d2b:	ba 7f 01 00 00       	mov    edx,0x17f
   55d30:	51                   	push   ecx
   55d31:	56                   	push   esi
   55d32:	57                   	push   edi
   55d33:	0f b6 03             	movzx  eax,BYTE PTR [ebx]
   55d36:	83 c3 01             	add    ebx,0x1
   55d39:	0f b6 4d 00          	movzx  ecx,BYTE PTR [ebp+0x0]
   55d3d:	83 c5 01             	add    ebp,0x1
   55d40:	03 c1                	add    eax,ecx
   55d42:	c1 e8 03             	shr    eax,0x3
   55d45:	83 e0 3f             	and    eax,0x3f
   55d48:	03 f0                	add    esi,eax
   55d4a:	b9 10 00 00 00       	mov    ecx,0x10
   55d4f:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55d50:	03 fa                	add    edi,edx
   55d52:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55d53:	03 fa                	add    edi,edx
   55d55:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55d56:	03 fa                	add    edi,edx
   55d58:	a4                   	movs   BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55d59:	03 fa                	add    edi,edx
   55d5b:	e2 f2                	loop   55d4f <wrf_entry+0x45a07>
   55d5d:	5f                   	pop    edi
   55d5e:	5e                   	pop    esi
   55d5f:	59                   	pop    ecx
   55d60:	47                   	inc    edi
   55d61:	81 c6 80 00 00 00    	add    esi,0x80
   55d67:	81 ee 98 65 05 00    	sub    esi,0x56598
   55d6d:	81 e6 ff 1f 00 00    	and    esi,0x1fff
   55d73:	81 c6 98 65 05 00    	add    esi,0x56598
   55d79:	e2 b5                	loop   55d30 <wrf_entry+0x459e8>
   55d7b:	c3                   	ret

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

0005e69c <_binary_image_bin_start+0x4e69c>:
   5e69c:	e8 48 5c fd ff       	call   342e9 <wrf_entry+0x23fa1>
   5e6a1:	c6 05 22 00 01 00 00 	mov    BYTE PTR ds:0x10022,0x0
   5e6a8:	b8 00 00 00 00       	mov    eax,0x0
   5e6ad:	b9 80 3e 00 00       	mov    ecx,0x3e80
   5e6b2:	bf 00 00 0a 00       	mov    edi,0xa0000
   5e6b7:	2b 3d 9d 04 01 00    	sub    edi,DWORD PTR ds:0x1049d
   5e6bd:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   5e6bf:	b8 00 00 00 00       	mov    eax,0x0
   5e6c4:	b9 00 01 00 00       	mov    ecx,0x100
   5e6c9:	be 48 00 01 00       	mov    esi,0x10048
   5e6ce:	e8 e6 1f fb ff       	call   106b9 <wrf_entry+0x371>
   5e6d3:	c7 05 03 21 03 00 10 00 00 00 	mov    DWORD PTR ds:0x32103,0x10
   5e6dd:	b8 08 16 01 00       	mov    eax,0x11608
   5e6e2:	a3 84 09 01 00       	mov    ds:0x10984,eax
   5e6e7:	a1 91 04 01 00       	mov    eax,ds:0x10491
   5e6ec:	a3 44 00 01 00       	mov    ds:0x10044,eax
   5e6f1:	e8 d4 74 ff ff       	call   55bca <wrf_entry+0x45882>
   5e6f6:	e8 4f 73 ff ff       	call   55a4a <wrf_entry+0x45702>
   5e6fb:	e8 86 73 ff ff       	call   55a86 <wrf_entry+0x4573e>
   5e700:	c3                   	ret
   5e701:	e8 b7 54 fd ff       	call   33bbd <wrf_entry+0x23875>
   5e706:	e8 b1 fe ff ff       	call   5e5bc <wrf_entry+0x4e274>
   5e70b:	e8 cb fe ff ff       	call   5e5db <wrf_entry+0x4e293>
   5e710:	e8 1d 75 ff ff       	call   55c32 <wrf_entry+0x458ea>
   5e715:	e8 f5 73 ff ff       	call   55b0f <wrf_entry+0x457c7>
   5e71a:	72 03                	jb     5e71f <wrf_entry+0x4e3d7>
   5e71c:	eb 00                	jmp    5e71e <wrf_entry+0x4e3d6>
   5e71e:	c3                   	ret
   5e71f:	e8 eb 5b fd ff       	call   3430f <wrf_entry+0x23fc7>
   5e724:	c6 05 f1 2c 03 00 01 	mov    BYTE PTR ds:0x32cf1,0x1
   5e72b:	c6 05 ef 2c 03 00 00 	mov    BYTE PTR ds:0x32cef,0x0
   5e732:	c3                   	ret
