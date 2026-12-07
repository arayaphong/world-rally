
build/road/phase-1-3-9/distance-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019c0f8 <road_distance_abi>:
  19c0f8:	60                   	pusha
  19c0f9:	8d 4c 24 10          	lea    ecx,[esp+0x10]
  19c0fd:	e8 00 00 00 00       	call   19c102 <road_distance_abi+0xa>
  19c102:	58                   	pop    eax
  19c103:	2d 02 c1 19 00       	sub    eax,0x19c102
  19c108:	51                   	push   ecx
  19c109:	50                   	push   eax
  19c10a:	55                   	push   ebp
  19c10b:	56                   	push   esi
  19c10c:	e8 16 00 00 00       	call   19c127 <road_distance_update>
  19c111:	83 c4 10             	add    esp,0x10
  19c114:	61                   	popa
  19c115:	e9 ac 59 eb ff       	jmp    51ac6 <road_distance_resume>

0019c11a <road_distance_idiv>:
  19c11a:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  19c11e:	8b 54 24 08          	mov    edx,DWORD PTR [esp+0x8]
  19c122:	f7 7c 24 0c          	idiv   DWORD PTR [esp+0xc]
  19c126:	c3                   	ret

0019c127 <road_distance_update>:
  19c127:	55                   	push   ebp
  19c128:	89 e5                	mov    ebp,esp
  19c12a:	57                   	push   edi
  19c12b:	56                   	push   esi
  19c12c:	53                   	push   ebx
  19c12d:	83 ec 10             	sub    esp,0x10
  19c130:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19c133:	8b 75 14             	mov    esi,DWORD PTR [ebp+0x14]
  19c136:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c139:	8b 80 00 42 01 00    	mov    eax,DWORD PTR [eax+0x14200]
  19c13f:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19c142:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19c145:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19c148:	89 c1                	mov    ecx,eax
  19c14a:	2b 4b 40             	sub    ecx,DWORD PTR [ebx+0x40]
  19c14d:	8b 53 10             	mov    edx,DWORD PTR [ebx+0x10]
  19c150:	8b 83 8c 00 00 00    	mov    eax,DWORD PTR [ebx+0x8c]
  19c156:	03 43 74             	add    eax,DWORD PTR [ebx+0x74]
  19c159:	03 43 4c             	add    eax,DWORD PTR [ebx+0x4c]
  19c15c:	0f af 45 f0          	imul   eax,DWORD PTR [ebp-0x10]
  19c160:	89 d7                	mov    edi,edx
  19c162:	29 c7                	sub    edi,eax
  19c164:	79 04                	jns    19c16a <road_distance_update+0x43>
  19c166:	29 d0                	sub    eax,edx
  19c168:	89 c7                	mov    edi,eax
  19c16a:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19c16d:	f7 e9                	imul   ecx
  19c16f:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19c172:	89 55 e8             	mov    DWORD PTR [ebp-0x18],edx
  19c175:	c1 e9 10             	shr    ecx,0x10
  19c178:	0f af cf             	imul   ecx,edi
  19c17b:	c1 e9 05             	shr    ecx,0x5
  19c17e:	8b 7d e4             	mov    edi,DWORD PTR [ebp-0x1c]
  19c181:	29 cf                	sub    edi,ecx
  19c183:	89 f8                	mov    eax,edi
  19c185:	f7 d0                	not    eax
  19c187:	c1 f8 1f             	sar    eax,0x1f
  19c18a:	21 c7                	and    edi,eax
  19c18c:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19c18f:	89 46 08             	mov    DWORD PTR [esi+0x8],eax
  19c192:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19c195:	89 46 04             	mov    DWORD PTR [esi+0x4],eax
  19c198:	f6 45 0c 01          	test   BYTE PTR [ebp+0xc],0x1
  19c19c:	74 4c                	je     19c1ea <road_distance_update+0xc3>
  19c19e:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19c1a1:	3b 98 9c c3 05 00    	cmp    ebx,DWORD PTR [eax+0x5c39c]
  19c1a7:	75 41                	jne    19c1ea <road_distance_update+0xc3>
  19c1a9:	ff 73 3c             	push   DWORD PTR [ebx+0x3c]
  19c1ac:	8b 80 98 c3 05 00    	mov    eax,DWORD PTR [eax+0x5c398]
  19c1b2:	8b 4d 10             	mov    ecx,DWORD PTR [ebp+0x10]
  19c1b5:	2b 81 a0 c3 05 00    	sub    eax,DWORD PTR [ecx+0x5c3a0]
  19c1bb:	3d 80 06 00 00       	cmp    eax,0x680
  19c1c0:	7e 07                	jle    19c1c9 <road_distance_update+0xa2>
  19c1c2:	b8 80 06 00 00       	mov    eax,0x680
  19c1c7:	eb 09                	jmp    19c1d2 <road_distance_update+0xab>
  19c1c9:	89 c2                	mov    edx,eax
  19c1cb:	f7 d2                	not    edx
  19c1cd:	c1 fa 1f             	sar    edx,0x1f
  19c1d0:	21 d0                	and    eax,edx
  19c1d2:	c1 e0 05             	shl    eax,0x5
  19c1d5:	f7 6d ec             	imul   DWORD PTR [ebp-0x14]
  19c1d8:	52                   	push   edx
  19c1d9:	50                   	push   eax
  19c1da:	e8 3b ff ff ff       	call   19c11a <road_distance_idiv>
  19c1df:	89 46 08             	mov    DWORD PTR [esi+0x8],eax
  19c1e2:	89 56 04             	mov    DWORD PTR [esi+0x4],edx
  19c1e5:	01 c7                	add    edi,eax
  19c1e7:	83 c4 0c             	add    esp,0xc
  19c1ea:	89 f8                	mov    eax,edi
  19c1ec:	c1 f8 10             	sar    eax,0x10
  19c1ef:	c1 e7 10             	shl    edi,0x10
  19c1f2:	01 7b 28             	add    DWORD PTR [ebx+0x28],edi
  19c1f5:	11 43 24             	adc    DWORD PTR [ebx+0x24],eax
  19c1f8:	8b 93 c8 00 00 00    	mov    edx,DWORD PTR [ebx+0xc8]
  19c1fe:	01 c2                	add    edx,eax
  19c200:	89 93 c8 00 00 00    	mov    DWORD PTR [ebx+0xc8],edx
  19c206:	89 06                	mov    DWORD PTR [esi],eax
  19c208:	89 56 0c             	mov    DWORD PTR [esi+0xc],edx
  19c20b:	8d 65 f4             	lea    esp,[ebp-0xc]
  19c20e:	5b                   	pop    ebx
  19c20f:	5e                   	pop    esi
  19c210:	5f                   	pop    edi
  19c211:	5d                   	pop    ebp
  19c212:	c3                   	ret
