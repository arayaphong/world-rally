
build/road/phase-1-3-9/ground-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019a0b6 <road_ground_abi>:
  19a0b6:	60                   	pusha
  19a0b7:	e8 00 00 00 00       	call   19a0bc <road_ground_abi+0x6>
  19a0bc:	58                   	pop    eax
  19a0bd:	2d bc a0 19 00       	sub    eax,0x19a0bc
  19a0c2:	50                   	push   eax
  19a0c3:	56                   	push   esi
  19a0c4:	e8 0a 00 00 00       	call   19a0d3 <road_ground_update>
  19a0c9:	83 c4 08             	add    esp,0x8
  19a0cc:	89 c7                	mov    edi,eax
  19a0ce:	e9 e4 61 eb ff       	jmp    502b7 <road_ground_resume>

0019a0d3 <road_ground_update>:
  19a0d3:	55                   	push   ebp
  19a0d4:	89 e5                	mov    ebp,esp
  19a0d6:	57                   	push   edi
  19a0d7:	56                   	push   esi
  19a0d8:	53                   	push   ebx
  19a0d9:	83 ec 08             	sub    esp,0x8
  19a0dc:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19a0df:	8d 88 fe 84 06 00    	lea    ecx,[eax+0x684fe]
  19a0e5:	8b 80 f6 84 06 00    	mov    eax,DWORD PTR [eax+0x684f6]
  19a0eb:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19a0ee:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19a0f1:	8b 40 24             	mov    eax,DWORD PTR [eax+0x24]
  19a0f4:	bf 40 00 00 00       	mov    edi,0x40
  19a0f9:	99                   	cdq
  19a0fa:	f7 ff                	idiv   edi
  19a0fc:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
  19a0ff:	6b c0 0e             	imul   eax,eax,0xe
  19a102:	8d 34 08             	lea    esi,[eax+ecx*1]
  19a105:	8d 46 f2             	lea    eax,[esi-0xe]
  19a108:	8d 56 0e             	lea    edx,[esi+0xe]
  19a10b:	0f bf 7e 02          	movsx  edi,WORD PTR [esi+0x2]
  19a10f:	39 c8                	cmp    eax,ecx
  19a111:	7d 06                	jge    19a119 <road_ground_update+0x46>
  19a113:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19a116:	83 e8 0e             	sub    eax,0xe
  19a119:	0f bf 40 02          	movsx  eax,WORD PTR [eax+0x2]
  19a11d:	89 c3                	mov    ebx,eax
  19a11f:	89 d6                	mov    esi,edx
  19a121:	3b 55 f0             	cmp    edx,DWORD PTR [ebp-0x10]
  19a124:	7c 02                	jl     19a128 <road_ground_update+0x55>
  19a126:	89 ce                	mov    esi,ecx
  19a128:	89 f8                	mov    eax,edi
  19a12a:	29 d8                	sub    eax,ebx
  19a12c:	c1 e0 18             	shl    eax,0x18
  19a12f:	c1 f8 06             	sar    eax,0x6
  19a132:	0f bf 76 02          	movsx  esi,WORD PTR [esi+0x2]
  19a136:	29 fe                	sub    esi,edi
  19a138:	c1 e6 18             	shl    esi,0x18
  19a13b:	c1 fe 06             	sar    esi,0x6
  19a13e:	29 c6                	sub    esi,eax
  19a140:	0f af 75 ec          	imul   esi,DWORD PTR [ebp-0x14]
  19a144:	c1 fe 06             	sar    esi,0x6
  19a147:	01 c6                	add    esi,eax
  19a149:	c1 fe 08             	sar    esi,0x8
  19a14c:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19a14f:	89 70 6c             	mov    DWORD PTR [eax+0x6c],esi
  19a152:	c1 e7 10             	shl    edi,0x10
  19a155:	89 fe                	mov    esi,edi
  19a157:	39 55 f0             	cmp    DWORD PTR [ebp-0x10],edx
  19a15a:	75 02                	jne    19a15e <road_ground_update+0x8b>
  19a15c:	89 ca                	mov    edx,ecx
  19a15e:	0f bf 42 02          	movsx  eax,WORD PTR [edx+0x2]
  19a162:	c1 e0 10             	shl    eax,0x10
  19a165:	29 f0                	sub    eax,esi
  19a167:	f7 6d ec             	imul   DWORD PTR [ebp-0x14]
  19a16a:	0f ac d0 06          	shrd   eax,edx,0x6
  19a16e:	c1 fa 06             	sar    edx,0x6
  19a171:	01 f0                	add    eax,esi
  19a173:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19a176:	89 41 70             	mov    DWORD PTR [ecx+0x70],eax
  19a179:	5a                   	pop    edx
  19a17a:	59                   	pop    ecx
  19a17b:	5b                   	pop    ebx
  19a17c:	5e                   	pop    esi
  19a17d:	5f                   	pop    edi
  19a17e:	5d                   	pop    ebp
  19a17f:	c3                   	ret
