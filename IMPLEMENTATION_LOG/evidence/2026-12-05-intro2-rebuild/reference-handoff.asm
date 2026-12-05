
reference.elf:     file format elf32-i386


Disassembly of section .text:

00010649 <_binary_image_bin_start+0x649>:
   10649:	e9 6f 28 02 00       	jmp    32ebd <wrf_entry+0x22874>

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003cb75 <_binary_image_bin_start+0x2cb75>:
   3cb75:	ff 05 67 cc 03 00    	inc    DWORD PTR ds:0x3cc67
   3cb7b:	a1 67 cc 03 00       	mov    eax,ds:0x3cc67
   3cb80:	83 f8 03             	cmp    eax,0x3
   3cb83:	7d 07                	jge    3cb8c <wrf_entry+0x2c543>
   3cb85:	c6 80 63 cc 03 00 61 	mov    BYTE PTR [eax+0x3cc63],0x61
   3cb8c:	eb 00                	jmp    3cb8e <wrf_entry+0x2c545>

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003cc20 <_binary_image_bin_start+0x2cc20>:
   3cc20:	83 3d 67 cc 03 00 03 	cmp    DWORD PTR ds:0x3cc67,0x3
   3cc27:	7d 05                	jge    3cc2e <wrf_entry+0x2c5e5>
   3cc29:	eb 00                	jmp    3cc2b <wrf_entry+0x2c5e2>
   3cc2b:	61                   	popa
   3cc2c:	f8                   	clc
   3cc2d:	c3                   	ret
   3cc2e:	be 60 ec 03 00       	mov    esi,0x3ec60
   3cc33:	81 c6 c0 00 00 00    	add    esi,0xc0
   3cc39:	a0 63 cc 03 00       	mov    al,ds:0x3cc63
   3cc3e:	88 06                	mov    BYTE PTR [esi],al
   3cc40:	a0 64 cc 03 00       	mov    al,ds:0x3cc64
   3cc45:	88 46 01             	mov    BYTE PTR [esi+0x1],al
   3cc48:	a0 65 cc 03 00       	mov    al,ds:0x3cc65
   3cc4d:	88 46 02             	mov    BYTE PTR [esi+0x2],al
   3cc50:	61                   	popa
   3cc51:	f9                   	stc
   3cc52:	c3                   	ret
	...

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003df35 <_binary_image_bin_start+0x2df35>:
   3df35:	bb 60 ec 03 00       	mov    ebx,0x3ec60
   3df3a:	81 c3 c0 00 00 00    	add    ebx,0xc0
   3df40:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3df45:	c1 e0 08             	shl    eax,0x8
   3df48:	a0 12 dd 03 00       	mov    al,ds:0x3dd12
   3df4d:	f7 d0                	not    eax
   3df4f:	89 43 07             	mov    DWORD PTR [ebx+0x7],eax
   3df52:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3df57:	8b 04 85 fd cd 03 00 	mov    eax,DWORD PTR [eax*4+0x3cdfd]
   3df5e:	f7 d0                	not    eax
   3df60:	89 43 03             	mov    DWORD PTR [ebx+0x3],eax
   3df63:	61                   	popa
   3df64:	f9                   	stc
   3df65:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003ed87 <_binary_image_bin_start+0x2ed87>:
   3ed87:	51                   	push   ecx
   3ed88:	56                   	push   esi
   3ed89:	57                   	push   edi
   3ed8a:	8b 35 85 0c 01 00    	mov    esi,DWORD PTR ds:0x10c85
   3ed90:	bf 00 00 0a 00       	mov    edi,0xa0000
   3ed95:	2b 3d 9e 07 01 00    	sub    edi,DWORD PTR ds:0x1079e
   3ed9b:	b9 80 3e 00 00       	mov    ecx,0x3e80
   3eda0:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   3eda2:	5f                   	pop    edi
   3eda3:	5e                   	pop    esi
   3eda4:	59                   	pop    ecx
   3eda5:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003ee68 <_binary_image_bin_start+0x2ee68>:
   3ee68:	60                   	pusha
   3ee69:	be 60 ec 03 00       	mov    esi,0x3ec60
   3ee6e:	8b c8                	mov    ecx,eax
   3ee70:	40                   	inc    eax
   3ee71:	83 f8 08             	cmp    eax,0x8
   3ee74:	7c 05                	jl     3ee7b <wrf_entry+0x2e832>
   3ee76:	b8 00 00 00 00       	mov    eax,0x0
   3ee7b:	3b c1                	cmp    eax,ecx
   3ee7d:	74 1c                	je     3ee9b <wrf_entry+0x2e852>
   3ee7f:	89 06                	mov    DWORD PTR [esi],eax
   3ee81:	c7 46 04 00 00 00 00 	mov    DWORD PTR [esi+0x4],0x0
   3ee88:	c7 46 08 00 00 00 00 	mov    DWORD PTR [esi+0x8],0x0
   3ee8f:	c7 46 10 00 00 00 00 	mov    DWORD PTR [esi+0x10],0x0
   3ee96:	83 c6 18             	add    esi,0x18
   3ee99:	eb d5                	jmp    3ee70 <wrf_entry+0x2e827>
   3ee9b:	89 0e                	mov    DWORD PTR [esi],ecx
   3ee9d:	c7 46 04 03 00 00 00 	mov    DWORD PTR [esi+0x4],0x3
   3eea4:	c7 46 08 00 00 00 00 	mov    DWORD PTR [esi+0x8],0x0
   3eeab:	c7 46 10 00 00 00 00 	mov    DWORD PTR [esi+0x10],0x0
   3eeb2:	83 c6 18             	add    esi,0x18
   3eeb5:	c7 46 13 78 56 34 12 	mov    DWORD PTR [esi+0x13],0x12345678
   3eebc:	c7 46 0b 00 00 00 00 	mov    DWORD PTR [esi+0xb],0x0
   3eec3:	61                   	popa
   3eec4:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003f033 <_binary_image_bin_start+0x2f033>:
   3f033:	80 3d 04 0c 01 00 00 	cmp    BYTE PTR ds:0x10c04,0x0
   3f03a:	74 3f                	je     3f07b <wrf_entry+0x2ea32>
   3f03c:	be 60 ec 03 00       	mov    esi,0x3ec60
   3f041:	81 c6 c0 00 00 00    	add    esi,0xc0
   3f047:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
