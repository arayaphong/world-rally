
build/road/phase-1-3-9/moving-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019cff4 <road_moving_abi>:
  19cff4:	60                   	pusha
  19cff5:	fc                   	cld
  19cff6:	e8 00 00 00 00       	call   19cffb <road_moving_abi+0x7>
  19cffb:	58                   	pop    eax
  19cffc:	2d fb cf 19 00       	sub    eax,0x19cffb
  19d001:	50                   	push   eax
  19d002:	e8 c8 00 00 00       	call   19d0cf <road_moving_update>
  19d007:	83 c4 04             	add    esp,0x4
  19d00a:	61                   	popa
  19d00b:	c3                   	ret

0019d00c <road_moving_reserve>:
  19d00c:	56                   	push   esi
  19d00d:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  19d011:	8b 4c 24 0c          	mov    ecx,DWORD PTR [esp+0xc]
  19d015:	e8 02 9b eb ff       	call   56b1c <road_le_reserve_object>
  19d01a:	31 c0                	xor    eax,eax
  19d01c:	85 c9                	test   ecx,ecx
  19d01e:	0f 94 c0             	sete   al
  19d021:	5e                   	pop    esi
  19d022:	c3                   	ret

0019d023 <road_moving_remove>:
  19d023:	57                   	push   edi
  19d024:	56                   	push   esi
  19d025:	53                   	push   ebx
  19d026:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  19d02a:	e8 1b 9b eb ff       	call   56b4a <road_le_remove_object>
  19d02f:	5b                   	pop    ebx
  19d030:	5e                   	pop    esi
  19d031:	5f                   	pop    edi
  19d032:	c3                   	ret

0019d033 <road_moving_place>:
  19d033:	57                   	push   edi
  19d034:	56                   	push   esi
  19d035:	53                   	push   ebx
  19d036:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  19d03a:	e8 30 9b eb ff       	call   56b6f <road_le_place_object>
  19d03f:	5b                   	pop    ebx
  19d040:	5e                   	pop    esi
  19d041:	5f                   	pop    edi
  19d042:	c3                   	ret

0019d043 <free_slots>:
  19d043:	31 d2                	xor    edx,edx
  19d045:	31 c9                	xor    ecx,ecx
  19d047:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
  19d04b:	75 14                	jne    19d061 <free_slots+0x1e>
  19d04d:	83 78 06 ff          	cmp    DWORD PTR [eax+0x6],0xffffffff
  19d051:	75 0e                	jne    19d061 <free_slots+0x1e>
  19d053:	41                   	inc    ecx
  19d054:	83 f9 02             	cmp    ecx,0x2
  19d057:	75 08                	jne    19d061 <free_slots+0x1e>
  19d059:	b8 ff 00 00 00       	mov    eax,0xff
  19d05e:	29 d0                	sub    eax,edx
  19d060:	c3                   	ret
  19d061:	42                   	inc    edx
  19d062:	83 c0 20             	add    eax,0x20
  19d065:	81 fa 00 01 00 00    	cmp    edx,0x100
  19d06b:	75 da                	jne    19d047 <free_slots+0x4>
  19d06d:	31 c0                	xor    eax,eax
  19d06f:	c3                   	ret

0019d070 <move_with_drag>:
  19d070:	55                   	push   ebp
  19d071:	89 e5                	mov    ebp,esp
  19d073:	56                   	push   esi
  19d074:	53                   	push   ebx
  19d075:	89 d1                	mov    ecx,edx
  19d077:	8b 70 0c             	mov    esi,DWORD PTR [eax+0xc]
  19d07a:	8b 58 10             	mov    ebx,DWORD PTR [eax+0x10]
  19d07d:	89 da                	mov    edx,ebx
  19d07f:	c1 fa 05             	sar    edx,0x5
  19d082:	39 ca                	cmp    edx,ecx
  19d084:	7e 02                	jle    19d088 <move_with_drag+0x18>
  19d086:	89 ca                	mov    edx,ecx
  19d088:	89 f1                	mov    ecx,esi
  19d08a:	c1 f9 05             	sar    ecx,0x5
  19d08d:	29 ce                	sub    esi,ecx
  19d08f:	89 70 0c             	mov    DWORD PTR [eax+0xc],esi
  19d092:	29 d3                	sub    ebx,edx
  19d094:	89 58 10             	mov    DWORD PTR [eax+0x10],ebx
  19d097:	0f b7 58 02          	movzx  ebx,WORD PTR [eax+0x2]
  19d09b:	c1 e3 10             	shl    ebx,0x10
  19d09e:	0f b7 70 14          	movzx  esi,WORD PTR [eax+0x14]
  19d0a2:	09 f3                	or     ebx,esi
  19d0a4:	01 d9                	add    ecx,ebx
  19d0a6:	89 cb                	mov    ebx,ecx
  19d0a8:	c1 eb 10             	shr    ebx,0x10
  19d0ab:	66 89 58 02          	mov    WORD PTR [eax+0x2],bx
  19d0af:	66 89 48 14          	mov    WORD PTR [eax+0x14],cx
  19d0b3:	0f b7 48 16          	movzx  ecx,WORD PTR [eax+0x16]
  19d0b7:	0f b7 da             	movzx  ebx,dx
  19d0ba:	01 d9                	add    ecx,ebx
  19d0bc:	66 89 48 16          	mov    WORD PTR [eax+0x16],cx
  19d0c0:	c1 fa 10             	sar    edx,0x10
  19d0c3:	c1 e9 10             	shr    ecx,0x10
  19d0c6:	01 ca                	add    edx,ecx
  19d0c8:	01 50 06             	add    DWORD PTR [eax+0x6],edx
  19d0cb:	5b                   	pop    ebx
  19d0cc:	5e                   	pop    esi
  19d0cd:	5d                   	pop    ebp
  19d0ce:	c3                   	ret

0019d0cf <road_moving_update>:
  19d0cf:	55                   	push   ebp
  19d0d0:	89 e5                	mov    ebp,esp
  19d0d2:	57                   	push   edi
  19d0d3:	56                   	push   esi
  19d0d4:	53                   	push   ebx
  19d0d5:	83 ec 2c             	sub    esp,0x2c
  19d0d8:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d0db:	05 b4 70 05 00       	add    eax,0x570b4
  19d0e0:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19d0e3:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d0e6:	8b 80 00 42 01 00    	mov    eax,DWORD PTR [eax+0x14200]
  19d0ec:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19d0ef:	8b 5d e0             	mov    ebx,DWORD PTR [ebp-0x20]
  19d0f2:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d0f5:	05 b4 90 05 00       	add    eax,0x590b4
  19d0fa:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19d0fd:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19d100:	c1 e0 0e             	shl    eax,0xe
  19d103:	89 45 cc             	mov    DWORD PTR [ebp-0x34],eax
  19d106:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19d109:	c1 e0 06             	shl    eax,0x6
  19d10c:	89 45 c8             	mov    DWORD PTR [ebp-0x38],eax
  19d10f:	89 de                	mov    esi,ebx
  19d111:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
  19d115:	0f 84 36 05 00 00    	je     19d651 <road_moving_update+0x582>
  19d11b:	8a 43 0a             	mov    al,BYTE PTR [ebx+0xa]
  19d11e:	3c 03                	cmp    al,0x3
  19d120:	0f 84 98 02 00 00    	je     19d3be <road_moving_update+0x2ef>
  19d126:	77 0d                	ja     19d135 <road_moving_update+0x66>
  19d128:	3c 01                	cmp    al,0x1
  19d12a:	74 51                	je     19d17d <road_moving_update+0xae>
  19d12c:	3c 02                	cmp    al,0x2
  19d12e:	75 22                	jne    19d152 <road_moving_update+0x83>
  19d130:	e9 ef 01 00 00       	jmp    19d324 <road_moving_update+0x255>
  19d135:	3c 05                	cmp    al,0x5
  19d137:	0f 84 5e 04 00 00    	je     19d59b <road_moving_update+0x4cc>
  19d13d:	3c 06                	cmp    al,0x6
  19d13f:	0f 84 a1 04 00 00    	je     19d5e6 <road_moving_update+0x517>
  19d145:	3c 04                	cmp    al,0x4
  19d147:	0f 84 25 03 00 00    	je     19d472 <road_moving_update+0x3a3>
  19d14d:	e9 f3 04 00 00       	jmp    19d645 <road_moving_update+0x576>
  19d152:	81 7b 10 ff 7f 00 00 	cmp    DWORD PTR [ebx+0x10],0x7fff
  19d159:	7f 08                	jg     19d163 <road_moving_update+0x94>
  19d15b:	c6 43 0a ff          	mov    BYTE PTR [ebx+0xa],0xff
  19d15f:	c6 43 0b ff          	mov    BYTE PTR [ebx+0xb],0xff
  19d163:	31 f6                	xor    esi,esi
  19d165:	39 75 f0             	cmp    DWORD PTR [ebp-0x10],esi
  19d168:	0f 84 22 04 00 00    	je     19d590 <road_moving_update+0x4c1>
  19d16e:	ba ff ff ff 7f       	mov    edx,0x7fffffff
  19d173:	89 d8                	mov    eax,ebx
  19d175:	e8 f6 fe ff ff       	call   19d070 <move_with_drag>
  19d17a:	46                   	inc    esi
  19d17b:	eb e8                	jmp    19d165 <road_moving_update+0x96>
  19d17d:	0f b6 43 0b          	movzx  eax,BYTE PTR [ebx+0xb]
  19d181:	8b 7d 08             	mov    edi,DWORD PTR [ebp+0x8]
  19d184:	8d 84 c7 34 65 05 00 	lea    eax,[edi+eax*8+0x56534]
  19d18b:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19d18e:	31 c0                	xor    eax,eax
  19d190:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19d193:	40                   	inc    eax
  19d194:	8b 7d e4             	mov    edi,DWORD PTR [ebp-0x1c]
  19d197:	8b 75 ec             	mov    esi,DWORD PTR [ebp-0x14]
  19d19a:	80 7c 37 01 00       	cmp    BYTE PTR [edi+esi*1+0x1],0x0
  19d19f:	74 0e                	je     19d1af <road_moving_update+0xe0>
  19d1a1:	83 f8 07             	cmp    eax,0x7
  19d1a4:	75 ea                	jne    19d190 <road_moving_update+0xc1>
  19d1a6:	c7 45 ec 07 00 00 00 	mov    DWORD PTR [ebp-0x14],0x7
  19d1ad:	eb 04                	jmp    19d1b3 <road_moving_update+0xe4>
  19d1af:	85 f6                	test   esi,esi
  19d1b1:	74 24                	je     19d1d7 <road_moving_update+0x108>
  19d1b3:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19d1b6:	e8 88 fe ff ff       	call   19d043 <free_slots>
  19d1bb:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
  19d1be:	39 f8                	cmp    eax,edi
  19d1c0:	0f 82 7f 04 00 00    	jb     19d645 <road_moving_update+0x576>
  19d1c6:	57                   	push   edi
  19d1c7:	53                   	push   ebx
  19d1c8:	e8 3f fe ff ff       	call   19d00c <road_moving_reserve>
  19d1cd:	5a                   	pop    edx
  19d1ce:	59                   	pop    ecx
  19d1cf:	85 c0                	test   eax,eax
  19d1d1:	0f 84 6e 04 00 00    	je     19d645 <road_moving_update+0x576>
  19d1d7:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d1da:	8d b8 fc 6a 05 00    	lea    edi,[eax+0x56afc]
  19d1e0:	8b 43 1c             	mov    eax,DWORD PTR [ebx+0x1c]
  19d1e3:	89 47 1c             	mov    DWORD PTR [edi+0x1c],eax
  19d1e6:	b9 07 00 00 00       	mov    ecx,0x7
  19d1eb:	89 de                	mov    esi,ebx
  19d1ed:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
  19d1ef:	89 d8                	mov    eax,ebx
  19d1f1:	31 ff                	xor    edi,edi
  19d1f3:	89 7d e8             	mov    DWORD PTR [ebp-0x18],edi
  19d1f6:	8b 7d e4             	mov    edi,DWORD PTR [ebp-0x1c]
  19d1f9:	8b 75 e8             	mov    esi,DWORD PTR [ebp-0x18]
  19d1fc:	0f b6 34 37          	movzx  esi,BYTE PTR [edi+esi*1]
  19d200:	8b 7d 08             	mov    edi,DWORD PTR [ebp+0x8]
  19d203:	66 03 b7 fc 6a 05 00 	add    si,WORD PTR [edi+0x56afc]
  19d20a:	8b 7d e4             	mov    edi,DWORD PTR [ebp-0x1c]
  19d20d:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
  19d210:	0f be 7c 0f 20       	movsx  edi,BYTE PTR [edi+ecx*1+0x20]
  19d215:	89 f9                	mov    ecx,edi
  19d217:	88 4d d8             	mov    BYTE PTR [ebp-0x28],cl
  19d21a:	89 7d dc             	mov    DWORD PTR [ebp-0x24],edi
  19d21d:	8b 7d e4             	mov    edi,DWORD PTR [ebp-0x1c]
  19d220:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
  19d223:	0f be 7c 0f 40       	movsx  edi,BYTE PTR [edi+ecx*1+0x40]
  19d228:	89 f9                	mov    ecx,edi
  19d22a:	89 7d d4             	mov    DWORD PTR [ebp-0x2c],edi
  19d22d:	0f b7 fe             	movzx  edi,si
  19d230:	69 ff 20 05 00 00    	imul   edi,edi,0x520
  19d236:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
  19d239:	0f b7 bc 3a 16 59 03 	movzx  edi,WORD PTR [edx+edi*1+0x35916]
  19d240:	00
  19d241:	66 89 30             	mov    WORD PTR [eax],si
  19d244:	66 8b b4 3a b8 ed 03 	mov    si,WORD PTR [edx+edi*1+0x3edb8]
  19d24b:	00
  19d24c:	66 d1 ee             	shr    si,1
  19d24f:	66 89 70 18          	mov    WORD PTR [eax+0x18],si
  19d253:	66 0f be 55 d8       	movsx  dx,BYTE PTR [ebp-0x28]
  19d258:	8b 7d 08             	mov    edi,DWORD PTR [ebp+0x8]
  19d25b:	66 03 97 fe 6a 05 00 	add    dx,WORD PTR [edi+0x56afe]
  19d262:	66 89 50 02          	mov    WORD PTR [eax+0x2],dx
  19d266:	89 fe                	mov    esi,edi
  19d268:	66 0f be f9          	movsx  di,cl
  19d26c:	66 03 be 00 6b 05 00 	add    di,WORD PTR [esi+0x56b00]
  19d273:	66 89 78 04          	mov    WORD PTR [eax+0x4],di
  19d277:	8b 96 02 6b 05 00    	mov    edx,DWORD PTR [esi+0x56b02]
  19d27d:	89 50 06             	mov    DWORD PTR [eax+0x6],edx
  19d280:	c6 40 0a 02          	mov    BYTE PTR [eax+0xa],0x2
  19d284:	c6 40 0b 04          	mov    BYTE PTR [eax+0xb],0x4
  19d288:	66 c7 40 14 00 00    	mov    WORD PTR [eax+0x14],0x0
  19d28e:	66 c7 40 16 00 00    	mov    WORD PTR [eax+0x16],0x0
  19d294:	c6 40 1e 00          	mov    BYTE PTR [eax+0x1e],0x0
  19d298:	8b 75 e8             	mov    esi,DWORD PTR [ebp-0x18]
  19d29b:	8d 56 08             	lea    edx,[esi+0x8]
  19d29e:	88 50 1f             	mov    BYTE PTR [eax+0x1f],dl
  19d2a1:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
  19d2a4:	6b 8e 08 6b 05 00 32 	imul   ecx,DWORD PTR [esi+0x56b08],0x32
  19d2ab:	8b 55 d4             	mov    edx,DWORD PTR [ebp-0x2c]
  19d2ae:	c1 e2 12             	shl    edx,0x12
  19d2b1:	01 d1                	add    ecx,edx
  19d2b3:	8b 75 dc             	mov    esi,DWORD PTR [ebp-0x24]
  19d2b6:	c1 fe 1f             	sar    esi,0x1f
  19d2b9:	8b 55 dc             	mov    edx,DWORD PTR [ebp-0x24]
  19d2bc:	31 f2                	xor    edx,esi
  19d2be:	29 f2                	sub    edx,esi
  19d2c0:	69 d2 00 00 fe ff    	imul   edx,edx,0xfffe0000
  19d2c6:	01 ca                	add    edx,ecx
  19d2c8:	89 d1                	mov    ecx,edx
  19d2ca:	f7 d1                	not    ecx
  19d2cc:	c1 f9 1f             	sar    ecx,0x1f
  19d2cf:	21 ca                	and    edx,ecx
  19d2d1:	89 50 10             	mov    DWORD PTR [eax+0x10],edx
  19d2d4:	89 c1                	mov    ecx,eax
  19d2d6:	c1 e9 04             	shr    ecx,0x4
  19d2d9:	81 e1 00 00 0f 00    	and    ecx,0xf0000
  19d2df:	f6 45 e8 01          	test   BYTE PTR [ebp-0x18],0x1
  19d2e3:	74 02                	je     19d2e7 <road_moving_update+0x218>
  19d2e5:	f7 d9                	neg    ecx
  19d2e7:	8b 55 d4             	mov    edx,DWORD PTR [ebp-0x2c]
  19d2ea:	d1 fa                	sar    edx,1
  19d2ec:	03 55 dc             	add    edx,DWORD PTR [ebp-0x24]
  19d2ef:	c1 e2 12             	shl    edx,0x12
  19d2f2:	01 ca                	add    edx,ecx
  19d2f4:	89 50 0c             	mov    DWORD PTR [eax+0xc],edx
  19d2f7:	89 c2                	mov    edx,eax
  19d2f9:	c1 ea 03             	shr    edx,0x3
  19d2fc:	83 e2 3f             	and    edx,0x3f
  19d2ff:	83 c2 3f             	add    edx,0x3f
  19d302:	88 50 1a             	mov    BYTE PTR [eax+0x1a],dl
  19d305:	c6 40 1b 00          	mov    BYTE PTR [eax+0x1b],0x0
  19d309:	66 89 78 1c          	mov    WORD PTR [eax+0x1c],di
  19d30d:	ff 45 e8             	inc    DWORD PTR [ebp-0x18]
  19d310:	83 c0 20             	add    eax,0x20
  19d313:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
  19d316:	39 4d ec             	cmp    DWORD PTR [ebp-0x14],ecx
  19d319:	0f 83 d7 fe ff ff    	jae    19d1f6 <road_moving_update+0x127>
  19d31f:	e9 21 03 00 00       	jmp    19d645 <road_moving_update+0x576>
  19d324:	31 f6                	xor    esi,esi
  19d326:	80 7b 0b 00          	cmp    BYTE PTR [ebx+0xb],0x0
  19d32a:	75 67                	jne    19d393 <road_moving_update+0x2c4>
  19d32c:	c6 43 0a ff          	mov    BYTE PTR [ebx+0xa],0xff
  19d330:	c6 43 0b ff          	mov    BYTE PTR [ebx+0xb],0xff
  19d334:	e9 ec 02 00 00       	jmp    19d625 <road_moving_update+0x556>
  19d339:	ba 00 00 08 00       	mov    edx,0x80000
  19d33e:	89 d8                	mov    eax,ebx
  19d340:	e8 2b fd ff ff       	call   19d070 <move_with_drag>
  19d345:	8a 4b 1a             	mov    cl,BYTE PTR [ebx+0x1a]
  19d348:	d0 e9                	shr    cl,1
  19d34a:	0f b6 d1             	movzx  edx,cl
  19d34d:	8a 43 1b             	mov    al,BYTE PTR [ebx+0x1b]
  19d350:	88 45 ec             	mov    BYTE PTR [ebp-0x14],al
  19d353:	40                   	inc    eax
  19d354:	88 43 1b             	mov    BYTE PTR [ebx+0x1b],al
  19d357:	0f b6 45 ec          	movzx  eax,BYTE PTR [ebp-0x14]
  19d35b:	29 d0                	sub    eax,edx
  19d35d:	0f af c0             	imul   eax,eax
  19d360:	c1 f8 04             	sar    eax,0x4
  19d363:	0f af d2             	imul   edx,edx
  19d366:	c1 fa 04             	sar    edx,0x4
  19d369:	29 d0                	sub    eax,edx
  19d36b:	66 03 43 1c          	add    ax,WORD PTR [ebx+0x1c]
  19d36f:	66 8b 53 18          	mov    dx,WORD PTR [ebx+0x18]
  19d373:	89 d7                	mov    edi,edx
  19d375:	f7 df                	neg    edi
  19d377:	66 39 f8             	cmp    ax,di
  19d37a:	7c 12                	jl     19d38e <road_moving_update+0x2bf>
  19d37c:	f7 d2                	not    edx
  19d37e:	66 89 53 1c          	mov    WORD PTR [ebx+0x1c],dx
  19d382:	fe 4b 0b             	dec    BYTE PTR [ebx+0xb]
  19d385:	c6 43 1b 00          	mov    BYTE PTR [ebx+0x1b],0x0
  19d389:	88 4b 1a             	mov    BYTE PTR [ebx+0x1a],cl
  19d38c:	89 f8                	mov    eax,edi
  19d38e:	66 89 43 04          	mov    WORD PTR [ebx+0x4],ax
  19d392:	46                   	inc    esi
  19d393:	39 75 f0             	cmp    DWORD PTR [ebp-0x10],esi
  19d396:	75 a1                	jne    19d339 <road_moving_update+0x26a>
  19d398:	8a 43 1f             	mov    al,BYTE PTR [ebx+0x1f]
  19d39b:	48                   	dec    eax
  19d39c:	8a 53 1e             	mov    dl,BYTE PTR [ebx+0x1e]
  19d39f:	38 d0                	cmp    al,dl
  19d3a1:	79 13                	jns    19d3b6 <road_moving_update+0x2e7>
  19d3a3:	66 c7 43 04 00 40    	mov    WORD PTR [ebx+0x4],0x4000
  19d3a9:	03 55 f0             	add    edx,DWORD PTR [ebp-0x10]
  19d3ac:	80 fa 0f             	cmp    dl,0xf
  19d3af:	7f 03                	jg     19d3b4 <road_moving_update+0x2e5>
  19d3b1:	88 53 1e             	mov    BYTE PTR [ebx+0x1e],dl
  19d3b4:	b0 10                	mov    al,0x10
  19d3b6:	88 43 1f             	mov    BYTE PTR [ebx+0x1f],al
  19d3b9:	e9 d2 01 00 00       	jmp    19d590 <road_moving_update+0x4c1>
  19d3be:	31 d2                	xor    edx,edx
  19d3c0:	66 8b 7b 02          	mov    di,WORD PTR [ebx+0x2]
  19d3c4:	39 55 f0             	cmp    DWORD PTR [ebp-0x10],edx
  19d3c7:	74 13                	je     19d3dc <road_moving_update+0x30d>
  19d3c9:	66 8b 43 12          	mov    ax,WORD PTR [ebx+0x12]
  19d3cd:	29 f8                	sub    eax,edi
  19d3cf:	66 c1 f8 04          	sar    ax,0x4
  19d3d3:	01 f8                	add    eax,edi
  19d3d5:	66 89 43 02          	mov    WORD PTR [ebx+0x2],ax
  19d3d9:	42                   	inc    edx
  19d3da:	eb e4                	jmp    19d3c0 <road_moving_update+0x2f1>
  19d3dc:	8b 45 cc             	mov    eax,DWORD PTR [ebp-0x34]
  19d3df:	03 43 0c             	add    eax,DWORD PTR [ebx+0xc]
  19d3e2:	89 43 0c             	mov    DWORD PTR [ebx+0xc],eax
  19d3e5:	c1 f8 10             	sar    eax,0x10
  19d3e8:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19d3eb:	66 8b 43 04          	mov    ax,WORD PTR [ebx+0x4]
  19d3ef:	66 8b 53 10          	mov    dx,WORD PTR [ebx+0x10]
  19d3f3:	89 c1                	mov    ecx,eax
  19d3f5:	66 01 d1             	add    cx,dx
  19d3f8:	79 07                	jns    19d401 <road_moving_update+0x332>
  19d3fa:	03 45 ec             	add    eax,DWORD PTR [ebp-0x14]
  19d3fd:	66 89 43 04          	mov    WORD PTR [ebx+0x4],ax
  19d401:	8b 4b 06             	mov    ecx,DWORD PTR [ebx+0x6]
  19d404:	c1 e9 06             	shr    ecx,0x6
  19d407:	6b f1 0e             	imul   esi,ecx,0xe
  19d40a:	89 75 e8             	mov    DWORD PTR [ebp-0x18],esi
  19d40d:	be 04 00 00 00       	mov    esi,0x4
  19d412:	66 85 ff             	test   di,di
  19d415:	78 0e                	js     19d425 <road_moving_update+0x356>
  19d417:	31 c9                	xor    ecx,ecx
  19d419:	66 81 ff 21 03       	cmp    di,0x321
  19d41e:	0f 9d c1             	setge  cl
  19d421:	8d 74 09 06          	lea    esi,[ecx+ecx*1+0x6]
  19d425:	8b 7d 08             	mov    edi,DWORD PTR [ebp+0x8]
  19d428:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
  19d42b:	8d 8c 0f fe 84 06 00 	lea    ecx,[edi+ecx*1+0x684fe]
  19d432:	66 83 3c 31 17       	cmp    WORD PTR [ecx+esi*1],0x17
  19d437:	7e 23                	jle    19d45c <road_moving_update+0x38d>
  19d439:	03 45 ec             	add    eax,DWORD PTR [ebp-0x14]
  19d43c:	66 89 43 04          	mov    WORD PTR [ebx+0x4],ax
  19d440:	66 83 f8 31          	cmp    ax,0x31
  19d444:	0f 8e fb 01 00 00    	jle    19d645 <road_moving_update+0x576>
  19d44a:	31 f6                	xor    esi,esi
  19d44c:	89 73 0c             	mov    DWORD PTR [ebx+0xc],esi
  19d44f:	c6 43 0a 01          	mov    BYTE PTR [ebx+0xa],0x1
  19d453:	c6 43 0b 00          	mov    BYTE PTR [ebx+0xb],0x0
  19d457:	e9 e9 01 00 00       	jmp    19d645 <road_moving_update+0x576>
  19d45c:	01 d0                	add    eax,edx
  19d45e:	66 85 c0             	test   ax,ax
  19d461:	0f 8e de 01 00 00    	jle    19d645 <road_moving_update+0x576>
  19d467:	f7 da                	neg    edx
  19d469:	66 89 53 04          	mov    WORD PTR [ebx+0x4],dx
  19d46d:	e9 d3 01 00 00       	jmp    19d645 <road_moving_update+0x576>
  19d472:	8b 43 18             	mov    eax,DWORD PTR [ebx+0x18]
  19d475:	85 c0                	test   eax,eax
  19d477:	0f 8f ad 00 00 00    	jg     19d52a <road_moving_update+0x45b>
  19d47d:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19d480:	e8 be fb ff ff       	call   19d043 <free_slots>
  19d485:	83 f8 04             	cmp    eax,0x4
  19d488:	0f 86 b7 01 00 00    	jbe    19d645 <road_moving_update+0x576>
  19d48e:	6a 05                	push   0x5
  19d490:	53                   	push   ebx
  19d491:	e8 76 fb ff ff       	call   19d00c <road_moving_reserve>
  19d496:	5a                   	pop    edx
  19d497:	59                   	pop    ecx
  19d498:	85 c0                	test   eax,eax
  19d49a:	0f 84 a5 01 00 00    	je     19d645 <road_moving_update+0x576>
  19d4a0:	66 8b 43 02          	mov    ax,WORD PTR [ebx+0x2]
  19d4a4:	66 89 45 ec          	mov    WORD PTR [ebp-0x14],ax
  19d4a8:	8b 43 02             	mov    eax,DWORD PTR [ebx+0x2]
  19d4ab:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19d4ae:	66 8b 7b 04          	mov    di,WORD PTR [ebx+0x4]
  19d4b2:	8b 43 06             	mov    eax,DWORD PTR [ebx+0x6]
  19d4b5:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19d4b8:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d4bb:	8b 80 f4 a2 05 00    	mov    eax,DWORD PTR [eax+0x5a2f4]
  19d4c1:	83 c0 06             	add    eax,0x6
  19d4c4:	66 89 45 dc          	mov    WORD PTR [ebp-0x24],ax
  19d4c8:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d4cb:	05 be 6a 05 00       	add    eax,0x56abe
  19d4d0:	8d 8b c0 00 00 00    	lea    ecx,[ebx+0xc0]
  19d4d6:	89 4d d8             	mov    DWORD PTR [ebp-0x28],ecx
  19d4d9:	8b 4d dc             	mov    ecx,DWORD PTR [ebp-0x24]
  19d4dc:	66 89 0e             	mov    WORD PTR [esi],cx
  19d4df:	c6 46 0a 06          	mov    BYTE PTR [esi+0xa],0x6
  19d4e3:	8b 4d e4             	mov    ecx,DWORD PTR [ebp-0x1c]
  19d4e6:	89 4e 14             	mov    DWORD PTR [esi+0x14],ecx
  19d4e9:	89 46 10             	mov    DWORD PTR [esi+0x10],eax
  19d4ec:	8a 48 fd             	mov    cl,BYTE PTR [eax-0x3]
  19d4ef:	88 4e 0b             	mov    BYTE PTR [esi+0xb],cl
  19d4f2:	66 0f be 50 fe       	movsx  dx,BYTE PTR [eax-0x2]
  19d4f7:	03 55 ec             	add    edx,DWORD PTR [ebp-0x14]
  19d4fa:	66 89 56 02          	mov    WORD PTR [esi+0x2],dx
  19d4fe:	66 0f be 50 ff       	movsx  dx,BYTE PTR [eax-0x1]
  19d503:	01 fa                	add    edx,edi
  19d505:	66 89 56 04          	mov    WORD PTR [esi+0x4],dx
  19d509:	c6 46 0c 04          	mov    BYTE PTR [esi+0xc],0x4
  19d50d:	c6 46 0d 00          	mov    BYTE PTR [esi+0xd],0x0
  19d511:	88 4e 0e             	mov    BYTE PTR [esi+0xe],cl
  19d514:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
  19d517:	89 4e 06             	mov    DWORD PTR [esi+0x6],ecx
  19d51a:	83 c6 20             	add    esi,0x20
  19d51d:	83 c0 09             	add    eax,0x9
  19d520:	3b 75 d8             	cmp    esi,DWORD PTR [ebp-0x28]
  19d523:	75 b4                	jne    19d4d9 <road_moving_update+0x40a>
  19d525:	e9 1b 01 00 00       	jmp    19d645 <road_moving_update+0x576>
  19d52a:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19d52d:	8d 0c bd 00 00 00 00 	lea    ecx,[edi*4+0x0]
  19d534:	89 c6                	mov    esi,eax
  19d536:	29 ce                	sub    esi,ecx
  19d538:	89 73 18             	mov    DWORD PTR [ebx+0x18],esi
  19d53b:	8b 53 14             	mov    edx,DWORD PTR [ebx+0x14]
  19d53e:	83 fa ff             	cmp    edx,0xffffffff
  19d541:	75 05                	jne    19d548 <road_moving_update+0x479>
  19d543:	03 4b 06             	add    ecx,DWORD PTR [ebx+0x6]
  19d546:	eb 29                	jmp    19d571 <road_moving_update+0x4a2>
  19d548:	29 c1                	sub    ecx,eax
  19d54a:	03 4a 24             	add    ecx,DWORD PTR [edx+0x24]
  19d54d:	79 22                	jns    19d571 <road_moving_update+0x4a2>
  19d54f:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d552:	8b 80 f6 84 06 00    	mov    eax,DWORD PTR [eax+0x684f6]
  19d558:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19d55b:	2d fe 84 06 00       	sub    eax,0x684fe
  19d560:	2b 45 08             	sub    eax,DWORD PTR [ebp+0x8]
  19d563:	c1 e8 06             	shr    eax,0x6
  19d566:	bf 0e 00 00 00       	mov    edi,0xe
  19d56b:	31 d2                	xor    edx,edx
  19d56d:	f7 f7                	div    edi
  19d56f:	01 c1                	add    ecx,eax
  19d571:	89 4b 06             	mov    DWORD PTR [ebx+0x6],ecx
  19d574:	8b 43 0c             	mov    eax,DWORD PTR [ebx+0xc]
  19d577:	d1 f8                	sar    eax,1
  19d579:	29 c6                	sub    esi,eax
  19d57b:	0f af c0             	imul   eax,eax
  19d57e:	0f af f6             	imul   esi,esi
  19d581:	29 f0                	sub    eax,esi
  19d583:	c1 f8 07             	sar    eax,0x7
  19d586:	66 8b 53 1c          	mov    dx,WORD PTR [ebx+0x1c]
  19d58a:	29 c2                	sub    edx,eax
  19d58c:	66 89 53 04          	mov    WORD PTR [ebx+0x4],dx
  19d590:	53                   	push   ebx
  19d591:	e8 9d fa ff ff       	call   19d033 <road_moving_place>
  19d596:	e9 90 00 00 00       	jmp    19d62b <road_moving_update+0x55c>
  19d59b:	0f b7 53 0e          	movzx  edx,WORD PTR [ebx+0xe]
  19d59f:	89 d0                	mov    eax,edx
  19d5a1:	25 ff 03 00 00       	and    eax,0x3ff
  19d5a6:	2d 00 02 00 00       	sub    eax,0x200
  19d5ab:	0f af c0             	imul   eax,eax
  19d5ae:	c1 f8 0f             	sar    eax,0xf
  19d5b1:	66 81 fa ff 03       	cmp    dx,0x3ff
  19d5b6:	7e 09                	jle    19d5c1 <road_moving_update+0x4f2>
  19d5b8:	b9 10 00 00 00       	mov    ecx,0x10
  19d5bd:	29 c1                	sub    ecx,eax
  19d5bf:	89 c8                	mov    eax,ecx
  19d5c1:	66 03 43 0c          	add    ax,WORD PTR [ebx+0xc]
  19d5c5:	66 89 43 04          	mov    WORD PTR [ebx+0x4],ax
  19d5c9:	03 55 c8             	add    edx,DWORD PTR [ebp-0x38]
  19d5cc:	81 fa ff 07 00 00    	cmp    edx,0x7ff
  19d5d2:	7e 06                	jle    19d5da <road_moving_update+0x50b>
  19d5d4:	81 ea 00 08 00 00    	sub    edx,0x800
  19d5da:	66 89 53 0e          	mov    WORD PTR [ebx+0xe],dx
  19d5de:	80 7b 0b 00          	cmp    BYTE PTR [ebx+0xb],0x0
  19d5e2:	74 61                	je     19d645 <road_moving_update+0x576>
  19d5e4:	eb 3f                	jmp    19d625 <road_moving_update+0x556>
  19d5e6:	8a 53 0e             	mov    dl,BYTE PTR [ebx+0xe]
  19d5e9:	2a 55 f0             	sub    dl,BYTE PTR [ebp-0x10]
  19d5ec:	79 40                	jns    19d62e <road_moving_update+0x55f>
  19d5ee:	8a 53 0b             	mov    dl,BYTE PTR [ebx+0xb]
  19d5f1:	8a 43 0d             	mov    al,BYTE PTR [ebx+0xd]
  19d5f4:	40                   	inc    eax
  19d5f5:	24 01                	and    al,0x1
  19d5f7:	88 43 0d             	mov    BYTE PTR [ebx+0xd],al
  19d5fa:	75 32                	jne    19d62e <road_moving_update+0x55f>
  19d5fc:	8b 4b 10             	mov    ecx,DWORD PTR [ebx+0x10]
  19d5ff:	8d 41 02             	lea    eax,[ecx+0x2]
  19d602:	89 43 10             	mov    DWORD PTR [ebx+0x10],eax
  19d605:	8b 43 14             	mov    eax,DWORD PTR [ebx+0x14]
  19d608:	66 0f be 31          	movsx  si,BYTE PTR [ecx]
  19d60c:	01 c6                	add    esi,eax
  19d60e:	66 89 73 02          	mov    WORD PTR [ebx+0x2],si
  19d612:	c1 e8 10             	shr    eax,0x10
  19d615:	66 0f be 49 01       	movsx  cx,BYTE PTR [ecx+0x1]
  19d61a:	01 c8                	add    eax,ecx
  19d61c:	66 89 43 04          	mov    WORD PTR [ebx+0x4],ax
  19d620:	fe 4b 0c             	dec    BYTE PTR [ebx+0xc]
  19d623:	75 09                	jne    19d62e <road_moving_update+0x55f>
  19d625:	53                   	push   ebx
  19d626:	e8 f8 f9 ff ff       	call   19d023 <road_moving_remove>
  19d62b:	58                   	pop    eax
  19d62c:	eb 17                	jmp    19d645 <road_moving_update+0x576>
  19d62e:	88 53 0e             	mov    BYTE PTR [ebx+0xe],dl
  19d631:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d634:	8b 90 f4 a2 05 00    	mov    edx,DWORD PTR [eax+0x5a2f4]
  19d63a:	0f b6 43 0d          	movzx  eax,BYTE PTR [ebx+0xd]
  19d63e:	8d 44 10 06          	lea    eax,[eax+edx*1+0x6]
  19d642:	66 89 03             	mov    WORD PTR [ebx],ax
  19d645:	83 c3 20             	add    ebx,0x20
  19d648:	39 5d d0             	cmp    DWORD PTR [ebp-0x30],ebx
  19d64b:	0f 85 be fa ff ff    	jne    19d10f <road_moving_update+0x40>
  19d651:	8d 65 f4             	lea    esp,[ebp-0xc]
  19d654:	5b                   	pop    ebx
  19d655:	5e                   	pop    esi
  19d656:	5f                   	pop    edi
  19d657:	5d                   	pop    ebp
  19d658:	c3                   	ret
