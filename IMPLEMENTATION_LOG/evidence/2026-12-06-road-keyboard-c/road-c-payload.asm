
/home/arme/Projects/world-rally/build/road/phase-1-3-9/keyboard/verify/road-c/payload.elf:     file format elf32-i386


Disassembly of section .text:

00199d20 <road_keyboard_abi>:
  199d20:	73 4a                	jae    199d6c <road_keyboard_abi+0x4c>
  199d22:	83 ec 10             	sub    esp,0x10
  199d25:	89 e2                	mov    edx,esp
  199d27:	e8 00 00 00 00       	call   199d2c <road_keyboard_abi+0xc>
  199d2c:	5b                   	pop    ebx
  199d2d:	81 eb 2c 9d 19 00    	sub    ebx,0x199d2c
  199d33:	52                   	push   edx
  199d34:	8d 8b 50 95 05 00    	lea    ecx,[ebx+0x59550]
  199d3a:	51                   	push   ecx
  199d3b:	8d 8e 1a 01 00 00    	lea    ecx,[esi+0x11a]
  199d41:	51                   	push   ecx
  199d42:	8d 8b e3 05 00 00    	lea    ecx,[ebx+0x5e3]
  199d48:	51                   	push   ecx
  199d49:	8d 8b 14 29 05 00    	lea    ecx,[ebx+0x52914]
  199d4f:	51                   	push   ecx
  199d50:	50                   	push   eax
  199d51:	e8 1b 00 00 00       	call   199d71 <road_keyboard_read>
  199d56:	83 c4 18             	add    esp,0x18
  199d59:	8b 04 24             	mov    eax,DWORD PTR [esp]
  199d5c:	8b 4c 24 04          	mov    ecx,DWORD PTR [esp+0x4]
  199d60:	8b 54 24 08          	mov    edx,DWORD PTR [esp+0x8]
  199d64:	8b 5c 24 0c          	mov    ebx,DWORD PTR [esp+0xc]
  199d68:	8d 64 24 10          	lea    esp,[esp+0x10]
  199d6c:	e9 40 64 eb ff       	jmp    501b1 <road_resume_controls>

00199d71 <road_keyboard_read>:
  199d71:	55                   	push   ebp
  199d72:	89 e5                	mov    ebp,esp
  199d74:	57                   	push   edi
  199d75:	56                   	push   esi
  199d76:	53                   	push   ebx
  199d77:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  199d7a:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  199d7d:	8b 55 10             	mov    edx,DWORD PTR [ebp+0x10]
  199d80:	0f b6 19             	movzx  ebx,BYTE PTR [ecx]
  199d83:	80 3c 1a 00          	cmp    BYTE PTR [edx+ebx*1],0x0
  199d87:	74 05                	je     199d8e <road_keyboard_read+0x1d>
  199d89:	0d 00 00 00 20       	or     eax,0x20000000
  199d8e:	0f b6 59 01          	movzx  ebx,BYTE PTR [ecx+0x1]
  199d92:	80 3c 1a 00          	cmp    BYTE PTR [edx+ebx*1],0x0
  199d96:	74 05                	je     199d9d <road_keyboard_read+0x2c>
  199d98:	0d 00 00 00 10       	or     eax,0x10000000
  199d9d:	8b 5d 14             	mov    ebx,DWORD PTR [ebp+0x14]
  199da0:	66 83 3b 00          	cmp    WORD PTR [ebx],0x0
  199da4:	7f 0c                	jg     199db2 <road_keyboard_read+0x41>
  199da6:	bb 00 00 00 40       	mov    ebx,0x40000000
  199dab:	be 00 00 00 80       	mov    esi,0x80000000
  199db0:	eb 0a                	jmp    199dbc <road_keyboard_read+0x4b>
  199db2:	bb 00 00 00 80       	mov    ebx,0x80000000
  199db7:	be 00 00 00 40       	mov    esi,0x40000000
  199dbc:	0f b6 79 02          	movzx  edi,BYTE PTR [ecx+0x2]
  199dc0:	80 3c 3a 00          	cmp    BYTE PTR [edx+edi*1],0x0
  199dc4:	74 02                	je     199dc8 <road_keyboard_read+0x57>
  199dc6:	09 f0                	or     eax,esi
  199dc8:	0f b6 79 03          	movzx  edi,BYTE PTR [ecx+0x3]
  199dcc:	80 3c 3a 00          	cmp    BYTE PTR [edx+edi*1],0x0
  199dd0:	74 02                	je     199dd4 <road_keyboard_read+0x63>
  199dd2:	09 d8                	or     eax,ebx
  199dd4:	0f b6 79 04          	movzx  edi,BYTE PTR [ecx+0x4]
  199dd8:	80 3c 3a 00          	cmp    BYTE PTR [edx+edi*1],0x0
  199ddc:	74 0e                	je     199dec <road_keyboard_read+0x7b>
  199dde:	8b 7d 18             	mov    edi,DWORD PTR [ebp+0x18]
  199de1:	66 83 3f 00          	cmp    WORD PTR [edi],0x0
  199de5:	75 05                	jne    199dec <road_keyboard_read+0x7b>
  199de7:	0d 00 00 00 08       	or     eax,0x8000000
  199dec:	0f b6 49 05          	movzx  ecx,BYTE PTR [ecx+0x5]
  199df0:	80 3c 0a 00          	cmp    BYTE PTR [edx+ecx*1],0x0
  199df4:	74 05                	je     199dfb <road_keyboard_read+0x8a>
  199df6:	0d 00 00 01 00       	or     eax,0x10000
  199dfb:	8b 55 1c             	mov    edx,DWORD PTR [ebp+0x1c]
  199dfe:	89 02                	mov    DWORD PTR [edx],eax
  199e00:	89 72 04             	mov    DWORD PTR [edx+0x4],esi
  199e03:	89 5a 08             	mov    DWORD PTR [edx+0x8],ebx
  199e06:	89 4a 0c             	mov    DWORD PTR [edx+0xc],ecx
  199e09:	5b                   	pop    ebx
  199e0a:	5e                   	pop    esi
  199e0b:	5f                   	pop    edi
  199e0c:	5d                   	pop    ebp
  199e0d:	c3                   	ret
