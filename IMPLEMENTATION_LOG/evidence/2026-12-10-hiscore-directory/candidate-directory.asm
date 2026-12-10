
build/hiscore/directory-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00150def <hiscore_directory>:
  150def:	55                   	push   ebp
  150df0:	89 e5                	mov    ebp,esp
  150df2:	56                   	push   esi
  150df3:	53                   	push   ebx
  150df4:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
  150df7:	8a 06                	mov    al,BYTE PTR [esi]
  150df9:	8d 50 bf             	lea    edx,[eax-0x41]
  150dfc:	80 fa 1a             	cmp    dl,0x1a
  150dff:	7e 03                	jle    150e04 <hiscore_directory+0x15>
  150e01:	8d 50 9f             	lea    edx,[eax-0x61]
  150e04:	0f b6 d2             	movzx  edx,dl
  150e07:	b8 00 0e 00 00       	mov    eax,0xe00
  150e0c:	31 db                	xor    ebx,ebx
  150e0e:	89 d9                	mov    ecx,ebx
  150e10:	cd 21                	int    0x21
  150e12:	31 db                	xor    ebx,ebx
  150e14:	83 7d 0c 13          	cmp    DWORD PTR [ebp+0xc],0x13
  150e18:	7f 21                	jg     150e3b <hiscore_directory+0x4c>
  150e1a:	b8 00 3b 00 00       	mov    eax,0x3b00
  150e1f:	89 f2                	mov    edx,esi
  150e21:	89 d9                	mov    ecx,ebx
  150e23:	cd 21                	int    0x21
  150e25:	0f 92 c2             	setb   dl
  150e28:	0f b6 d2             	movzx  edx,dl
  150e2b:	66 85 c0             	test   ax,ax
  150e2e:	0f 94 c3             	sete   bl
  150e31:	85 d2                	test   edx,edx
  150e33:	0f 94 c0             	sete   al
  150e36:	09 c3                	or     ebx,eax
  150e38:	0f b6 db             	movzx  ebx,bl
  150e3b:	89 d8                	mov    eax,ebx
  150e3d:	5b                   	pop    ebx
  150e3e:	5e                   	pop    esi
  150e3f:	5d                   	pop    ebp
  150e40:	c3                   	ret
