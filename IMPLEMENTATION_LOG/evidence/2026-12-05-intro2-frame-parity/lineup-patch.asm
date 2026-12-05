
candidate.elf:     file format elf32-i386


Disassembly of section .text:

0003ee68 <_binary_image_bin_start+0x2ee68>:
   3ee68:	60                   	pusha
   3ee69:	ba 60 ec 03 00       	mov    edx,0x3ec60
   3ee6e:	e8 02 00 00 00       	call   3ee75 <wrf_entry+0x2e82c>
   3ee73:	61                   	popa
   3ee74:	c3                   	ret
   3ee75:	57                   	push   edi
   3ee76:	56                   	push   esi
   3ee77:	53                   	push   ebx
   3ee78:	89 c6                	mov    esi,eax
   3ee7a:	89 d1                	mov    ecx,edx
   3ee7c:	89 d0                	mov    eax,edx
   3ee7e:	8d ba c0 00 00 00    	lea    edi,[edx+0xc0]
   3ee84:	89 f2                	mov    edx,esi
   3ee86:	42                   	inc    edx
   3ee87:	83 e2 07             	and    edx,0x7
   3ee8a:	89 10                	mov    DWORD PTR [eax],edx
   3ee8c:	31 db                	xor    ebx,ebx
   3ee8e:	39 d6                	cmp    esi,edx
   3ee90:	0f 94 c3             	sete   bl
   3ee93:	8d 1c 5b             	lea    ebx,[ebx+ebx*2]
   3ee96:	89 58 04             	mov    DWORD PTR [eax+0x4],ebx
   3ee99:	31 db                	xor    ebx,ebx
   3ee9b:	89 58 08             	mov    DWORD PTR [eax+0x8],ebx
   3ee9e:	89 58 10             	mov    DWORD PTR [eax+0x10],ebx
   3eea1:	83 c0 18             	add    eax,0x18
   3eea4:	39 f8                	cmp    eax,edi
   3eea6:	75 de                	jne    3ee86 <wrf_entry+0x2e83d>
   3eea8:	31 c0                	xor    eax,eax
   3eeaa:	89 81 cb 00 00 00    	mov    DWORD PTR [ecx+0xcb],eax
   3eeb0:	c7 81 d3 00 00 00 78 	mov    DWORD PTR [ecx+0xd3],0x12345678
   3eeb7:	56 34 12
   3eeba:	5b                   	pop    ebx
   3eebb:	5e                   	pop    esi
   3eebc:	5f                   	pop    edi
   3eebd:	c3                   	ret
   3eebe:	90                   	nop
   3eebf:	90                   	nop
   3eec0:	90                   	nop
   3eec1:	90                   	nop
   3eec2:	90                   	nop
   3eec3:	90                   	nop
   3eec4:	90                   	nop
