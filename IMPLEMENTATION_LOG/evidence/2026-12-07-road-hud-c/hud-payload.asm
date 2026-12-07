
build/road/phase-1-3-9/hud-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019cf60 <road_hud_abi>:
  19cf60:	0f ba e5 01          	bt     ebp,0x1
  19cf64:	0f 83 3b 4f eb ff    	jae    51ea5 <road_hud_return>
  19cf6a:	60                   	pusha
  19cf6b:	89 e1                	mov    ecx,esp
  19cf6d:	e8 00 00 00 00       	call   19cf72 <road_hud_abi+0x12>
  19cf72:	58                   	pop    eax
  19cf73:	05 ee b0 ec ff       	add    eax,0xffecb0ee
  19cf78:	51                   	push   ecx
  19cf79:	50                   	push   eax
  19cf7a:	56                   	push   esi
  19cf7b:	e8 09 00 00 00       	call   19cf89 <road_hud_publish>
  19cf80:	83 c4 0c             	add    esp,0xc
  19cf83:	61                   	popa
  19cf84:	e9 db 4e eb ff       	jmp    51e64 <road_hud_icon>

0019cf89 <road_hud_publish>:
  19cf89:	55                   	push   ebp
  19cf8a:	89 e5                	mov    ebp,esp
  19cf8c:	56                   	push   esi
  19cf8d:	53                   	push   ebx
  19cf8e:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
  19cf91:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19cf94:	8b 5d 10             	mov    ebx,DWORD PTR [ebp+0x10]
  19cf97:	8b 82 d4 00 00 00    	mov    eax,DWORD PTR [edx+0xd4]
  19cf9d:	89 41 0e             	mov    DWORD PTR [ecx+0xe],eax
  19cfa0:	8b 82 d8 00 00 00    	mov    eax,DWORD PTR [edx+0xd8]
  19cfa6:	89 41 12             	mov    DWORD PTR [ecx+0x12],eax
  19cfa9:	8b 82 e0 00 00 00    	mov    eax,DWORD PTR [edx+0xe0]
  19cfaf:	89 41 16             	mov    DWORD PTR [ecx+0x16],eax
  19cfb2:	8b 82 c8 00 00 00    	mov    eax,DWORD PTR [edx+0xc8]
  19cfb8:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
  19cfbb:	66 8b 82 a2 00 00 00 	mov    ax,WORD PTR [edx+0xa2]
  19cfc2:	66 89 01             	mov    WORD PTR [ecx],ax
  19cfc5:	0f b6 82 a5 00 00 00 	movzx  eax,BYTE PTR [edx+0xa5]
  19cfcc:	66 89 41 02          	mov    WORD PTR [ecx+0x2],ax
  19cfd0:	8b 42 2c             	mov    eax,DWORD PTR [edx+0x2c]
  19cfd3:	2b 42 40             	sub    eax,DWORD PTR [edx+0x40]
  19cfd6:	be bd 0d 00 00       	mov    esi,0xdbd
  19cfdb:	99                   	cdq
  19cfdc:	f7 fe                	idiv   esi
  19cfde:	89 41 08             	mov    DWORD PTR [ecx+0x8],eax
  19cfe1:	89 43 1c             	mov    DWORD PTR [ebx+0x1c],eax
  19cfe4:	c7 43 10 bd 0d 00 00 	mov    DWORD PTR [ebx+0x10],0xdbd
  19cfeb:	89 53 14             	mov    DWORD PTR [ebx+0x14],edx
  19cfee:	5b                   	pop    ebx
  19cfef:	5e                   	pop    esi
  19cff0:	5d                   	pop    ebp
  19cff1:	c3                   	ret
