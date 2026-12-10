
build/hiscore/roots-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00150e0f <hiscore_read_setup>:
  150e0f:	55                   	push   ebp
  150e10:	89 e5                	mov    ebp,esp
  150e12:	57                   	push   edi
  150e13:	56                   	push   esi
  150e14:	53                   	push   ebx
  150e15:	83 ec 10             	sub    esp,0x10
  150e18:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
  150e1b:	8d 86 2d 33 02 00    	lea    eax,[esi+0x2332d]
  150e21:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  150e24:	b8 00 3d 00 00       	mov    eax,0x3d00
  150e29:	31 db                	xor    ebx,ebx
  150e2b:	8d 96 2d 33 02 00    	lea    edx,[esi+0x2332d]
  150e31:	89 d9                	mov    ecx,ebx
  150e33:	cd 21                	int    0x21
  150e35:	0f b7 c0             	movzx  eax,ax
  150e38:	73 0b                	jae    150e45 <hiscore_read_setup+0x36>
  150e3a:	31 ff                	xor    edi,edi
  150e3c:	85 c0                	test   eax,eax
  150e3e:	74 07                	je     150e47 <hiscore_read_setup+0x38>
  150e40:	e9 24 01 00 00       	jmp    150f69 <hiscore_read_setup+0x15a>
  150e45:	89 c7                	mov    edi,eax
  150e47:	8d 86 2d 31 02 00    	lea    eax,[esi+0x2312d]
  150e4d:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  150e50:	89 be e8 04 00 00    	mov    DWORD PTR [esi+0x4e8],edi
  150e56:	89 fb                	mov    ebx,edi
  150e58:	b9 00 02 00 00       	mov    ecx,0x200
  150e5d:	89 c2                	mov    edx,eax
  150e5f:	b8 00 3f 00 00       	mov    eax,0x3f00
  150e64:	cd 21                	int    0x21
  150e66:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  150e69:	0f 92 c0             	setb   al
  150e6c:	0f b6 c0             	movzx  eax,al
  150e6f:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  150e72:	b8 00 3e 00 00       	mov    eax,0x3e00
  150e77:	89 fb                	mov    ebx,edi
  150e79:	73 0b                	jae    150e86 <hiscore_read_setup+0x77>
  150e7b:	31 c9                	xor    ecx,ecx
  150e7d:	89 ca                	mov    edx,ecx
  150e7f:	cd 21                	int    0x21
  150e81:	e9 e3 00 00 00       	jmp    150f69 <hiscore_read_setup+0x15a>
  150e86:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  150e89:	89 ca                	mov    edx,ecx
  150e8b:	cd 21                	int    0x21
  150e8d:	f7 45 e4 fc ff 00 00 	test   DWORD PTR [ebp-0x1c],0xfffc
  150e94:	0f 84 cf 00 00 00    	je     150f69 <hiscore_read_setup+0x15a>
  150e9a:	0f b7 7d e4          	movzx  edi,WORD PTR [ebp-0x1c]
  150e9e:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  150ea1:	01 c7                	add    edi,eax
  150ea3:	39 f8                	cmp    eax,edi
  150ea5:	0f 83 be 00 00 00    	jae    150f69 <hiscore_read_setup+0x15a>
  150eab:	8a 10                	mov    dl,BYTE PTR [eax]
  150ead:	84 d2                	test   dl,dl
  150eaf:	74 08                	je     150eb9 <hiscore_read_setup+0xaa>
  150eb1:	80 fa 0d             	cmp    dl,0xd
  150eb4:	74 03                	je     150eb9 <hiscore_read_setup+0xaa>
  150eb6:	40                   	inc    eax
  150eb7:	eb ea                	jmp    150ea3 <hiscore_read_setup+0x94>
  150eb9:	39 45 e8             	cmp    DWORD PTR [ebp-0x18],eax
  150ebc:	0f 84 a7 00 00 00    	je     150f69 <hiscore_read_setup+0x15a>
  150ec2:	89 fa                	mov    edx,edi
  150ec4:	29 c2                	sub    edx,eax
  150ec6:	83 fa 02             	cmp    edx,0x2
  150ec9:	0f 8e 9a 00 00 00    	jle    150f69 <hiscore_read_setup+0x15a>
  150ecf:	8d 58 02             	lea    ebx,[eax+0x2]
  150ed2:	89 da                	mov    edx,ebx
  150ed4:	80 38 0d             	cmp    BYTE PTR [eax],0xd
  150ed7:	0f 85 8c 00 00 00    	jne    150f69 <hiscore_read_setup+0x15a>
  150edd:	39 fa                	cmp    edx,edi
  150edf:	73 0e                	jae    150eef <hiscore_read_setup+0xe0>
  150ee1:	8a 0a                	mov    cl,BYTE PTR [edx]
  150ee3:	84 c9                	test   cl,cl
  150ee5:	74 08                	je     150eef <hiscore_read_setup+0xe0>
  150ee7:	80 f9 0d             	cmp    cl,0xd
  150eea:	74 03                	je     150eef <hiscore_read_setup+0xe0>
  150eec:	42                   	inc    edx
  150eed:	eb ee                	jmp    150edd <hiscore_read_setup+0xce>
  150eef:	39 d3                	cmp    ebx,edx
  150ef1:	74 76                	je     150f69 <hiscore_read_setup+0x15a>
  150ef3:	39 55 ec             	cmp    DWORD PTR [ebp-0x14],edx
  150ef6:	74 71                	je     150f69 <hiscore_read_setup+0x15a>
  150ef8:	c6 00 00             	mov    BYTE PTR [eax],0x0
  150efb:	c6 02 00             	mov    BYTE PTR [edx],0x0
  150efe:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  150f01:	89 86 37 33 02 00    	mov    DWORD PTR [esi+0x23337],eax
  150f07:	89 9e 3b 33 02 00    	mov    DWORD PTR [esi+0x2333b],ebx
  150f0d:	8d 86 1d 31 02 00    	lea    eax,[esi+0x2311d]
  150f13:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  150f16:	b8 02 3d 00 00       	mov    eax,0x3d02
  150f1b:	31 db                	xor    ebx,ebx
  150f1d:	8d 96 1d 31 02 00    	lea    edx,[esi+0x2311d]
  150f23:	89 d9                	mov    ecx,ebx
  150f25:	cd 21                	int    0x21
  150f27:	0f b7 d8             	movzx  ebx,ax
  150f2a:	73 04                	jae    150f30 <hiscore_read_setup+0x121>
  150f2c:	85 db                	test   ebx,ebx
  150f2e:	75 6b                	jne    150f9b <hiscore_read_setup+0x18c>
  150f30:	89 9e e8 04 00 00    	mov    DWORD PTR [esi+0x4e8],ebx
  150f36:	b8 00 3e 00 00       	mov    eax,0x3e00
  150f3b:	31 c9                	xor    ecx,ecx
  150f3d:	89 ca                	mov    edx,ecx
  150f3f:	cd 21                	int    0x21
  150f41:	0f 92 c2             	setb   dl
  150f44:	0f b6 d2             	movzx  edx,dl
  150f47:	66 85 c0             	test   ax,ax
  150f4a:	74 04                	je     150f50 <hiscore_read_setup+0x141>
  150f4c:	85 d2                	test   edx,edx
  150f4e:	75 4b                	jne    150f9b <hiscore_read_setup+0x18c>
  150f50:	b8 00 3d 00 00       	mov    eax,0x3d00
  150f55:	31 db                	xor    ebx,ebx
  150f57:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  150f5a:	89 d9                	mov    ecx,ebx
  150f5c:	cd 21                	int    0x21
  150f5e:	0f b7 c0             	movzx  eax,ax
  150f61:	73 0f                	jae    150f72 <hiscore_read_setup+0x163>
  150f63:	31 ff                	xor    edi,edi
  150f65:	85 c0                	test   eax,eax
  150f67:	74 0b                	je     150f74 <hiscore_read_setup+0x165>
  150f69:	ff 75 ec             	push   DWORD PTR [ebp-0x14]
  150f6c:	56                   	push   esi
  150f6d:	e8 3d ec ff ff       	call   14fbaf <hiscore_asset_error>
  150f72:	89 c7                	mov    edi,eax
  150f74:	89                   	.byte 0x89
