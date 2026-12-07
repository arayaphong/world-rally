
build/road/phase-1-3-9/speed-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

00199e0e <road_speed_abi>:
  199e0e:	60                   	pusha
  199e0f:	e8 00 00 00 00       	call   199e14 <road_speed_abi+0x6>
  199e14:	58                   	pop    eax
  199e15:	2d 14 9e 19 00       	sub    eax,0x199e14
  199e1a:	ff b0 de 93 05 00    	push   DWORD PTR [eax+0x593de]
  199e20:	ff b0 00 42 01 00    	push   DWORD PTR [eax+0x14200]
  199e26:	8d 80 da 11 05 00    	lea    eax,[eax+0x511da]
  199e2c:	50                   	push   eax
  199e2d:	55                   	push   ebp
  199e2e:	56                   	push   esi
  199e2f:	e8 15 00 00 00       	call   199e49 <road_speed_update>
  199e34:	83 c4 14             	add    esp,0x14
  199e37:	61                   	popa
  199e38:	e9 00 74 eb ff       	jmp    5123d <road_speed_resume>

00199e3d <road_speed_request_brake_effect>:
  199e3d:	56                   	push   esi
  199e3e:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  199e42:	e8 b7 9d e8 ff       	call   23bfe <road_brake_effect>
  199e47:	5e                   	pop    esi
  199e48:	c3                   	ret

00199e49 <road_speed_update>:
  199e49:	55                   	push   ebp
  199e4a:	89 e5                	mov    ebp,esp
  199e4c:	57                   	push   edi
  199e4d:	56                   	push   esi
  199e4e:	53                   	push   ebx
  199e4f:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  199e52:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  199e55:	83 e7 03             	and    edi,0x3
  199e58:	83 7d 18 00          	cmp    DWORD PTR [ebp+0x18],0x0
  199e5c:	7e 0a                	jle    199e68 <road_speed_update+0x1f>
  199e5e:	83 ff 03             	cmp    edi,0x3
  199e61:	75 73                	jne    199ed6 <road_speed_update+0x8d>
  199e63:	8b 75 10             	mov    esi,DWORD PTR [ebp+0x10]
  199e66:	eb 03                	jmp    199e6b <road_speed_update+0x22>
  199e68:	8d 71 2c             	lea    esi,[ecx+0x2c]
  199e6b:	8b 45 14             	mov    eax,DWORD PTR [ebp+0x14]
  199e6e:	0f af 41 30          	imul   eax,DWORD PTR [ecx+0x30]
  199e72:	8b 16                	mov    edx,DWORD PTR [esi]
  199e74:	8b 5d 0c             	mov    ebx,DWORD PTR [ebp+0xc]
  199e77:	81 e3 00 00 00 20    	and    ebx,0x20000000
  199e7d:	74 2a                	je     199ea9 <road_speed_update+0x60>
  199e7f:	83 ff 03             	cmp    edi,0x3
  199e82:	75 18                	jne    199e9c <road_speed_update+0x53>
  199e84:	8b 5d 10             	mov    ebx,DWORD PTR [ebp+0x10]
  199e87:	83 7b 04 00          	cmp    DWORD PTR [ebx+0x4],0x0
  199e8b:	7e 03                	jle    199e90 <road_speed_update+0x47>
  199e8d:	c1 e0 02             	shl    eax,0x2
  199e90:	8b 7d 10             	mov    edi,DWORD PTR [ebp+0x10]
  199e93:	83 7f 08 00          	cmp    DWORD PTR [edi+0x8],0x0
  199e97:	7e 03                	jle    199e9c <road_speed_update+0x53>
  199e99:	c1 e8 02             	shr    eax,0x2
  199e9c:	01 d0                	add    eax,edx
  199e9e:	8b 59 3c             	mov    ebx,DWORD PTR [ecx+0x3c]
  199ea1:	39 c3                	cmp    ebx,eax
  199ea3:	7e 2f                	jle    199ed4 <road_speed_update+0x8b>
  199ea5:	89 c3                	mov    ebx,eax
  199ea7:	eb 2b                	jmp    199ed4 <road_speed_update+0x8b>
  199ea9:	29 c2                	sub    edx,eax
  199eab:	89 d7                	mov    edi,edx
  199ead:	0f ba 65 0c 1c       	bt     DWORD PTR [ebp+0xc],0x1c
  199eb2:	73 1a                	jae    199ece <road_speed_update+0x85>
  199eb4:	8d 04 40             	lea    eax,[eax+eax*2]
  199eb7:	29 c7                	sub    edi,eax
  199eb9:	31 d2                	xor    edx,edx
  199ebb:	89 91 f0 00 00 00    	mov    DWORD PTR [ecx+0xf0],edx
  199ec1:	83 79 2c 00          	cmp    DWORD PTR [ecx+0x2c],0x0
  199ec5:	7e 07                	jle    199ece <road_speed_update+0x85>
  199ec7:	51                   	push   ecx
  199ec8:	e8 70 ff ff ff       	call   199e3d <road_speed_request_brake_effect>
  199ecd:	58                   	pop    eax
  199ece:	85 ff                	test   edi,edi
  199ed0:	78 02                	js     199ed4 <road_speed_update+0x8b>
  199ed2:	89 fb                	mov    ebx,edi
  199ed4:	89 1e                	mov    DWORD PTR [esi],ebx
  199ed6:	8d 65 f4             	lea    esp,[ebp-0xc]
  199ed9:	5b                   	pop    ebx
  199eda:	5e                   	pop    esi
  199edb:	5f                   	pop    edi
  199edc:	5d                   	pop    ebp
  199edd:	c3                   	ret
