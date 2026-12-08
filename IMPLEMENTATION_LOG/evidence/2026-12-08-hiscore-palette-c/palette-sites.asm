
build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

000106b9 <_binary_image_bin_start+0x6b9>:
   106b9:	66 52                	push   dx
   106bb:	66 ba c8 03          	mov    dx,0x3c8
   106bf:	ee                   	out    dx,al
   106c0:	66 ba c9 03          	mov    dx,0x3c9
   106c4:	8a 06                	mov    al,BYTE PTR [esi]
   106c6:	c0 e8 02             	shr    al,0x2
   106c9:	ee                   	out    dx,al
   106ca:	8a 46 01             	mov    al,BYTE PTR [esi+0x1]
   106cd:	c0 e8 02             	shr    al,0x2
   106d0:	ee                   	out    dx,al
   106d1:	8a 46 02             	mov    al,BYTE PTR [esi+0x2]
   106d4:	c0 e8 02             	shr    al,0x2
   106d7:	ee                   	out    dx,al
   106d8:	83 c6 03             	add    esi,0x3
   106db:	e2 e7                	loop   106c4 <wrf_entry+0x37c>
   106dd:	66 5a                	pop    dx
   106df:	c3                   	ret

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

00033b48 <_binary_image_bin_start+0x23b48>:
   33b48:	66 52                	push   dx
   33b4a:	66 ba c8 03          	mov    dx,0x3c8
   33b4e:	ee                   	out    dx,al
   33b4f:	66 ba c9 03          	mov    dx,0x3c9
   33b53:	8a 06                	mov    al,BYTE PTR [esi]
   33b55:	ee                   	out    dx,al
   33b56:	8a 46 01             	mov    al,BYTE PTR [esi+0x1]
   33b59:	ee                   	out    dx,al
   33b5a:	8a 46 02             	mov    al,BYTE PTR [esi+0x2]
   33b5d:	ee                   	out    dx,al
   33b5e:	83 c6 03             	add    esi,0x3
   33b61:	e2 f0                	loop   33b53 <wrf_entry+0x2380b>
   33b63:	66 5a                	pop    dx
   33b65:	c3                   	ret
   33b66:	60                   	pusha
   33b67:	b9 00 03 00 00       	mov    ecx,0x300
   33b6c:	8b 35 3c 38 03 00    	mov    esi,DWORD PTR ds:0x3383c
   33b72:	8b 3d 3c 38 03 00    	mov    edi,DWORD PTR ds:0x3383c
   33b78:	ac                   	lods   al,BYTE PTR ds:[esi]
   33b79:	c0 e8 02             	shr    al,0x2
   33b7c:	aa                   	stos   BYTE PTR es:[edi],al
   33b7d:	e2 f9                	loop   33b78 <wrf_entry+0x23830>
   33b7f:	61                   	popa
   33b80:	c3                   	ret
   33b81:	60                   	pusha
   33b82:	c7 05 2d 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x3382d,0x0
   33b8c:	c7 05 1d 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x3381d,0x0
   33b96:	c7 05 21 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x33821,0x0
   33ba0:	c7 05 25 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x33825,0x0
   33baa:	c7 05 29 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x33829,0x0
   33bb4:	c6 05 31 38 03 00 04 	mov    BYTE PTR ds:0x33831,0x4
   33bbb:	61                   	popa
   33bbc:	c3                   	ret
   33bbd:	60                   	pusha
   33bbe:	83 3d 1d 38 03 00 00 	cmp    DWORD PTR ds:0x3381d,0x0
   33bc5:	0f 84 12 01 00 00    	je     33cdd <wrf_entry+0x23995>
   33bcb:	83 3d 1d 38 03 00 01 	cmp    DWORD PTR ds:0x3381d,0x1
   33bd2:	74 0d                	je     33be1 <wrf_entry+0x23899>
   33bd4:	83 3d 1d 38 03 00 02 	cmp    DWORD PTR ds:0x3381d,0x2
   33bdb:	74 79                	je     33c56 <wrf_entry+0x2390e>
   33bdd:	90                   	nop
   33bde:	90                   	nop
   33bdf:	90                   	nop
   33be0:	90                   	nop
   33be1:	83 3d 2d 38 03 00 01 	cmp    DWORD PTR ds:0x3382d,0x1
   33be8:	74 11                	je     33bfb <wrf_entry+0x238b3>
   33bea:	c7 05 2d 38 03 00 01 00 00 00 	mov    DWORD PTR ds:0x3382d,0x1
   33bf4:	c6 05 32 38 03 00 3f 	mov    BYTE PTR ds:0x33832,0x3f
   33bfb:	a0 32 38 03 00       	mov    al,ds:0x33832
   33c00:	0f b6 15 31 38 03 00 	movzx  edx,BYTE PTR ds:0x33831
   33c07:	0f af 15 1c 45 02 00 	imul   edx,DWORD PTR ds:0x2451c
   33c0e:	2a c2                	sub    al,dl
   33c10:	3c 00                	cmp    al,0x0
   33c12:	7d 16                	jge    33c2a <wrf_entry+0x238e2>
   33c14:	c7 05 1d 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x3381d,0x0
   33c1e:	c7 05 2d 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x3382d,0x0
   33c28:	b0 00                	mov    al,0x0
   33c2a:	a2 32 38 03 00       	mov    ds:0x33832,al
   33c2f:	8a 25 32 38 03 00    	mov    ah,BYTE PTR ds:0x33832
   33c35:	b9 00 03 00 00       	mov    ecx,0x300
   33c3a:	8b 35 3c 38 03 00    	mov    esi,DWORD PTR ds:0x3383c
   33c40:	bf 48 38 03 00       	mov    edi,0x33848
   33c45:	ac                   	lods   al,BYTE PTR ds:[esi]
   33c46:	2a c4                	sub    al,ah
   33c48:	3c 00                	cmp    al,0x0
   33c4a:	7d 02                	jge    33c4e <wrf_entry+0x23906>
   33c4c:	b0 00                	mov    al,0x0
   33c4e:	aa                   	stos   BYTE PTR es:[edi],al
   33c4f:	e2 f4                	loop   33c45 <wrf_entry+0x238fd>
   33c51:	eb 77                	jmp    33cca <wrf_entry+0x23982>
   33c53:	90                   	nop
   33c54:	90                   	nop
   33c55:	90                   	nop
   33c56:	83 3d 2d 38 03 00 01 	cmp    DWORD PTR ds:0x3382d,0x1
   33c5d:	74 11                	je     33c70 <wrf_entry+0x23928>
   33c5f:	c7 05 2d 38 03 00 01 00 00 00 	mov    DWORD PTR ds:0x3382d,0x1
   33c69:	c6 05 32 38 03 00 00 	mov    BYTE PTR ds:0x33832,0x0
   33c70:	0f b6 05 32 38 03 00 	movzx  eax,BYTE PTR ds:0x33832
   33c77:	0f b6 15 31 38 03 00 	movzx  edx,BYTE PTR ds:0x33831
   33c7e:	0f af 15 1c 45 02 00 	imul   edx,DWORD PTR ds:0x2451c
   33c85:	02 c2                	add    al,dl
   33c87:	3c 3f                	cmp    al,0x3f
   33c89:	7e 16                	jle    33ca1 <wrf_entry+0x23959>
   33c8b:	c7 05 1d 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x3381d,0x0
   33c95:	c7 05 2d 38 03 00 00 00 00 00 	mov    DWORD PTR ds:0x3382d,0x0
   33c9f:	b0 3f                	mov    al,0x3f
   33ca1:	a2 32 38 03 00       	mov    ds:0x33832,al
   33ca6:	8a 25 32 38 03 00    	mov    ah,BYTE PTR ds:0x33832
   33cac:	b9 00 03 00 00       	mov    ecx,0x300
   33cb1:	8b 35 3c 38 03 00    	mov    esi,DWORD PTR ds:0x3383c
   33cb7:	bf 48 38 03 00       	mov    edi,0x33848
   33cbc:	ac                   	lods   al,BYTE PTR ds:[esi]
   33cbd:	2a c4                	sub    al,ah
   33cbf:	3c 00                	cmp    al,0x0
   33cc1:	7d 02                	jge    33cc5 <wrf_entry+0x2397d>
   33cc3:	b0 00                	mov    al,0x0
   33cc5:	aa                   	stos   BYTE PTR es:[edi],al
   33cc6:	e2 f4                	loop   33cbc <wrf_entry+0x23974>
   33cc8:	eb 00                	jmp    33cca <wrf_entry+0x23982>
   33cca:	b0 00                	mov    al,0x0
   33ccc:	b9 00 01 00 00       	mov    ecx,0x100
   33cd1:	be 48 38 03 00       	mov    esi,0x33848
   33cd6:	e8 6d fe ff ff       	call   33b48 <wrf_entry+0x23800>
   33cdb:	eb 00                	jmp    33cdd <wrf_entry+0x23995>
   33cdd:	61                   	popa
   33cde:	c3                   	ret

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

00055a4a <_binary_image_bin_start+0x45a4a>:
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
   5e71f:	e8                   	.byte 0xe8
   5e720:	eb                   	.byte 0xeb

build/hiscore/palette-analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

00055a4a <_binary_image_bin_start+0x45a4a>:
   55a4a:	60                   	pusha
   55a4b:	e8 d0 9d 10 00       	call   15f820 <_binary_image_bin_size+0xf2c0>
   55a50:	e8 d8 ee ff ff       	call   5492d <wrf_entry+0x445e5>
   55a55:	eb 13                	jmp    55a6a <wrf_entry+0x45722>
   55a57:	56                   	push   esi
   55a58:	45                   	inc    ebp
   55a59:	03 00                	add    eax,DWORD PTR [eax]
   55a5b:	83 c6 20             	add    esi,0x20
   55a5e:	bf 66 45 03 00       	mov    edi,0x34566
   55a63:	b9 00 03 00 00       	mov    ecx,0x300
   55a68:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   55a6a:	e8 c9 9d 10 00       	call   15f838 <_binary_image_bin_size+0xf2d8>
   55a6f:	e8 dc 9d 10 00       	call   15f850 <_binary_image_bin_size+0xf2f0>
   55a74:	be 66 45 03 00       	mov    esi,0x34566
   55a79:	89 35 3c 38 03 00    	mov    DWORD PTR ds:0x3383c,esi
   55a7f:	e8 2e 9e 10 00       	call   15f8b2 <_binary_image_bin_size+0xf352>
   55a84:	61                   	popa
   55a85:	c3                   	ret

build/hiscore/palette-analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

0005e6bf <_binary_image_bin_start+0x4e6bf>:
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
   5e6fb:	e8 ca 11 10 00       	call   15f8ca <_binary_image_bin_size+0xf36a>
   5e700:	c3                   	ret
   5e701:	e8 dc 11 10 00       	call   15f8e2 <_binary_image_bin_size+0xf382>
   5e706:	e8 b1 fe ff ff       	call   5e5bc <wrf_entry+0x4e274>
   5e70b:	e8 cb fe ff ff       	call   5e5db <wrf_entry+0x4e293>
   5e710:	e8 6d 11 10 00       	call   15f882 <_binary_image_bin_size+0xf322>
   5e715:	e8 4e 11 10 00       	call   15f868 <_binary_image_bin_size+0xf308>
