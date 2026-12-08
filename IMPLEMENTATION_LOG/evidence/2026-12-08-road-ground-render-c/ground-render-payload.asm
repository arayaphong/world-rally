
/home/arme/Projects/world-rally/build/road/phase-1-3-9/render-ground-c/render-c-fixed/build/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019f12c <road_prepare_rows_abi>:
  19f12c:	60                   	pusha
  19f12d:	fc                   	cld
  19f12e:	89 e1                	mov    ecx,esp
  19f130:	e8 00 00 00 00       	call   19f135 <road_prepare_rows_abi+0x9>
  19f135:	58                   	pop    eax
  19f136:	2d 35 f1 19 00       	sub    eax,0x19f135
  19f13b:	51                   	push   ecx
  19f13c:	50                   	push   eax
  19f13d:	e8 05 01 00 00       	call   19f247 <road_prepare_rows>
  19f142:	83 c4 08             	add    esp,0x8
  19f145:	61                   	popa
  19f146:	c3                   	ret

0019f147 <road_draw_sky_abi>:
  19f147:	60                   	pusha
  19f148:	fc                   	cld
  19f149:	89 e1                	mov    ecx,esp
  19f14b:	e8 00 00 00 00       	call   19f150 <road_draw_sky_abi+0x9>
  19f150:	58                   	pop    eax
  19f151:	2d 50 f1 19 00       	sub    eax,0x19f150
  19f156:	51                   	push   ecx
  19f157:	50                   	push   eax
  19f158:	e8 95 07 00 00       	call   19f8f2 <road_draw_sky>
  19f15d:	83 c4 08             	add    esp,0x8
  19f160:	61                   	popa
  19f161:	c3                   	ret

0019f162 <road_draw_surface_abi>:
  19f162:	60                   	pusha
  19f163:	fc                   	cld
  19f164:	89 e1                	mov    ecx,esp
  19f166:	e8 00 00 00 00       	call   19f16b <road_draw_surface_abi+0x9>
  19f16b:	58                   	pop    eax
  19f16c:	2d 6b f1 19 00       	sub    eax,0x19f16b
  19f171:	51                   	push   ecx
  19f172:	50                   	push   eax
  19f173:	e8 39 04 00 00       	call   19f5b1 <road_draw_surface>
  19f178:	83 c4 08             	add    esp,0x8
  19f17b:	61                   	popa
  19f17c:	c3                   	ret

0019f17d <draw_span>:
  19f17d:	55                   	push   ebp
  19f17e:	89 e5                	mov    ebp,esp
  19f180:	57                   	push   edi
  19f181:	56                   	push   esi
  19f182:	53                   	push   ebx
  19f183:	53                   	push   ebx
  19f184:	89 c6                	mov    esi,eax
  19f186:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19f189:	89 cb                	mov    ebx,ecx
  19f18b:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f18e:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19f191:	01 c1                	add    ecx,eax
  19f193:	3d 3f 01 00 00       	cmp    eax,0x13f
  19f198:	0f 8f a3 00 00 00    	jg     19f241 <draw_span+0xc4>
  19f19e:	85 c9                	test   ecx,ecx
  19f1a0:	0f 8e 9b 00 00 00    	jle    19f241 <draw_span+0xc4>
  19f1a6:	81 f9 40 01 00 00    	cmp    ecx,0x140
  19f1ac:	7e 05                	jle    19f1b3 <draw_span+0x36>
  19f1ae:	b9 40 01 00 00       	mov    ecx,0x140
  19f1b3:	85 c0                	test   eax,eax
  19f1b5:	79 0d                	jns    19f1c4 <draw_span+0x47>
  19f1b7:	f7 d8                	neg    eax
  19f1b9:	0f af 45 10          	imul   eax,DWORD PTR [ebp+0x10]
  19f1bd:	c1 e8 10             	shr    eax,0x10
  19f1c0:	01 c3                	add    ebx,eax
  19f1c2:	31 c0                	xor    eax,eax
  19f1c4:	89 cf                	mov    edi,ecx
  19f1c6:	29 c7                	sub    edi,eax
  19f1c8:	8b 96 b5 31 05 00    	mov    edx,DWORD PTR [esi+0x531b5]
  19f1ce:	85 d2                	test   edx,edx
  19f1d0:	75 3b                	jne    19f20d <draw_span+0x90>
  19f1d2:	0f b6 4d 14          	movzx  ecx,BYTE PTR [ebp+0x14]
  19f1d6:	69 c9 01 01 01 01    	imul   ecx,ecx,0x1010101
  19f1dc:	03 8e 14 43 05 00    	add    ecx,DWORD PTR [esi+0x54314]
  19f1e2:	8b 5d f0             	mov    ebx,DWORD PTR [ebp-0x10]
  19f1e5:	8d 34 03             	lea    esi,[ebx+eax*1]
  19f1e8:	8d 5a 04             	lea    ebx,[edx+0x4]
  19f1eb:	39 df                	cmp    edi,ebx
  19f1ed:	72 08                	jb     19f1f7 <draw_span+0x7a>
  19f1ef:	89 4c 1e fc          	mov    DWORD PTR [esi+ebx*1-0x4],ecx
  19f1f3:	89 da                	mov    edx,ebx
  19f1f5:	eb f1                	jmp    19f1e8 <draw_span+0x6b>
  19f1f7:	8b 5d f0             	mov    ebx,DWORD PTR [ebp-0x10]
  19f1fa:	01 d8                	add    eax,ebx
  19f1fc:	39 fa                	cmp    edx,edi
  19f1fe:	73 06                	jae    19f206 <draw_span+0x89>
  19f200:	88 0c 10             	mov    BYTE PTR [eax+edx*1],cl
  19f203:	42                   	inc    edx
  19f204:	eb f6                	jmp    19f1fc <draw_span+0x7f>
  19f206:	8b 45 18             	mov    eax,DWORD PTR [ebp+0x18]
  19f209:	89 08                	mov    DWORD PTR [eax],ecx
  19f20b:	eb 34                	jmp    19f241 <draw_span+0xc4>
  19f20d:	6b ff f7             	imul   edi,edi,0xfffffff7
  19f210:	8d 94 3e 06 43 05 00 	lea    edx,[esi+edi*1+0x54306]
  19f217:	8b 75 10             	mov    esi,DWORD PTR [ebp+0x10]
  19f21a:	c1 ee 10             	shr    esi,0x10
  19f21d:	39 c1                	cmp    ecx,eax
  19f21f:	7e 1b                	jle    19f23c <draw_span+0xbf>
  19f221:	89 d7                	mov    edi,edx
  19f223:	81 e7 00 ff ff ff    	and    edi,0xffffff00
  19f229:	0f b6 13             	movzx  edx,BYTE PTR [ebx]
  19f22c:	09 fa                	or     edx,edi
  19f22e:	03 55 14             	add    edx,DWORD PTR [ebp+0x14]
  19f231:	11 f3                	adc    ebx,esi
  19f233:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19f236:	88 14 07             	mov    BYTE PTR [edi+eax*1],dl
  19f239:	40                   	inc    eax
  19f23a:	eb e1                	jmp    19f21d <draw_span+0xa0>
  19f23c:	8b 45 18             	mov    eax,DWORD PTR [ebp+0x18]
  19f23f:	89 10                	mov    DWORD PTR [eax],edx
  19f241:	58                   	pop    eax
  19f242:	5b                   	pop    ebx
  19f243:	5e                   	pop    esi
  19f244:	5f                   	pop    edi
  19f245:	5d                   	pop    ebp
  19f246:	c3                   	ret

0019f247 <road_prepare_rows>:
  19f247:	55                   	push   ebp
  19f248:	89 e5                	mov    ebp,esp
  19f24a:	57                   	push   edi
  19f24b:	56                   	push   esi
  19f24c:	53                   	push   ebx
  19f24d:	83 ec 40             	sub    esp,0x40
  19f250:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19f253:	8d 91 38 4f 05 00    	lea    edx,[ecx+0x54f38]
  19f259:	8d 81 38 43 05 00    	lea    eax,[ecx+0x54338]
  19f25f:	89 81 18 43 05 00    	mov    DWORD PTR [ecx+0x54318],eax
  19f265:	89 d0                	mov    eax,edx
  19f267:	8d 99 1a 5a 05 00    	lea    ebx,[ecx+0x55a1a]
  19f26d:	66 c7 00 ff ff       	mov    WORD PTR [eax],0xffff
  19f272:	83 c0 0e             	add    eax,0xe
  19f275:	39 c3                	cmp    ebx,eax
  19f277:	75 f4                	jne    19f26d <road_prepare_rows+0x26>
  19f279:	66 c7 81 de 0f 03 00 	mov    WORD PTR [ecx+0x30fde],0x0
  19f280:	00 00
  19f282:	8b 81 f2 84 06 00    	mov    eax,DWORD PTR [ecx+0x684f2]
  19f288:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19f28b:	8d 81 28 12 03 00    	lea    eax,[ecx+0x31228]
  19f291:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19f294:	b8 40 00 00 00       	mov    eax,0x40
  19f299:	2b 81 ce 0f 03 00    	sub    eax,DWORD PTR [ecx+0x30fce]
  19f29f:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19f2a2:	8b 81 d4 81 04 00    	mov    eax,DWORD PTR [ecx+0x481d4]
  19f2a8:	83 e8 40             	sub    eax,0x40
  19f2ab:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19f2ae:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19f2b1:	31 ff                	xor    edi,edi
  19f2b3:	89 78 18             	mov    DWORD PTR [eax+0x18],edi
  19f2b6:	89 10                	mov    DWORD PTR [eax],edx
  19f2b8:	c7 45 e4 40 00 00 00 	mov    DWORD PTR [ebp-0x1c],0x40
  19f2bf:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19f2c2:	89 81 d6 0f 03 00    	mov    DWORD PTR [ecx+0x30fd6],eax
  19f2c8:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19f2cb:	83 c0 0e             	add    eax,0xe
  19f2ce:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19f2d1:	3b 81 f6 84 06 00    	cmp    eax,DWORD PTR [ecx+0x684f6]
  19f2d7:	72 06                	jb     19f2df <road_prepare_rows+0x98>
  19f2d9:	8d 81 fe 84 06 00    	lea    eax,[ecx+0x684fe]
  19f2df:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19f2e2:	0f bf 5f 02          	movsx  ebx,WORD PTR [edi+0x2]
  19f2e6:	0f bf 40 02          	movsx  eax,WORD PTR [eax+0x2]
  19f2ea:	89 c7                	mov    edi,eax
  19f2ec:	89 d8                	mov    eax,ebx
  19f2ee:	29 f8                	sub    eax,edi
  19f2f0:	c1 e0 10             	shl    eax,0x10
  19f2f3:	ba 40 00 00 00       	mov    edx,0x40
  19f2f8:	2b 55 e8             	sub    edx,DWORD PTR [ebp-0x18]
  19f2fb:	f7 ea                	imul   edx
  19f2fd:	89 c6                	mov    esi,eax
  19f2ff:	0f ac d6 06          	shrd   esi,edx,0x6
  19f303:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19f306:	8d 50 c0             	lea    edx,[eax-0x40]
  19f309:	0f af 91 34 35 05 00 	imul   edx,DWORD PTR [ecx+0x53534]
  19f310:	c1 fa 10             	sar    edx,0x10
  19f313:	03 91 f8 0f 03 00    	add    edx,DWORD PTR [ecx+0x30ff8]
  19f319:	29 da                	sub    edx,ebx
  19f31b:	c1 fe 10             	sar    esi,0x10
  19f31e:	01 f2                	add    edx,esi
  19f320:	03 45 e8             	add    eax,DWORD PTR [ebp-0x18]
  19f323:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19f326:	8d 58 c0             	lea    ebx,[eax-0x40]
  19f329:	0f af 99 34 35 05 00 	imul   ebx,DWORD PTR [ecx+0x53534]
  19f330:	c1 fb 10             	sar    ebx,0x10
  19f333:	03 99 f8 0f 03 00    	add    ebx,DWORD PTR [ecx+0x30ff8]
  19f339:	29 fb                	sub    ebx,edi
  19f33b:	8b 81 d4 81 04 00    	mov    eax,DWORD PTR [ecx+0x481d4]
  19f341:	8b 75 ec             	mov    esi,DWORD PTR [ebp-0x14]
  19f344:	39 c6                	cmp    esi,eax
  19f346:	7c 03                	jl     19f34b <road_prepare_rows+0x104>
  19f348:	8d 70 ff             	lea    esi,[eax-0x1]
  19f34b:	89 d0                	mov    eax,edx
  19f34d:	c1 e0 06             	shl    eax,0x6
  19f350:	99                   	cdq
  19f351:	f7 7d e4             	idiv   DWORD PTR [ebp-0x1c]
  19f354:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19f357:	89 d8                	mov    eax,ebx
  19f359:	c1 e0 06             	shl    eax,0x6
  19f35c:	99                   	cdq
  19f35d:	f7 fe                	idiv   esi
  19f35f:	8b 91 18 43 05 00    	mov    edx,DWORD PTR [ecx+0x54318]
  19f365:	8d 78 65             	lea    edi,[eax+0x65]
  19f368:	66 8b 5a fc          	mov    bx,WORD PTR [edx-0x4]
  19f36c:	66 39 fb             	cmp    bx,di
  19f36f:	7e 02                	jle    19f373 <road_prepare_rows+0x12c>
  19f371:	89 fb                	mov    ebx,edi
  19f373:	66 89 1a             	mov    WORD PTR [edx],bx
  19f376:	66 89 72 02          	mov    WORD PTR [edx+0x2],si
  19f37a:	83 c2 04             	add    edx,0x4
  19f37d:	89 91 18 43 05 00    	mov    DWORD PTR [ecx+0x54318],edx
  19f383:	0f bf df             	movsx  ebx,di
  19f386:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
  19f389:	89 5a 14             	mov    DWORD PTR [edx+0x14],ebx
  19f38c:	89 42 10             	mov    DWORD PTR [edx+0x10],eax
  19f38f:	83 f8 63             	cmp    eax,0x63
  19f392:	0f 9f c3             	setg   bl
  19f395:	39 45 dc             	cmp    DWORD PTR [ebp-0x24],eax
  19f398:	0f 9e c2             	setle  dl
  19f39b:	08 da                	or     dl,bl
  19f39d:	0f 85 ac 01 00 00    	jne    19f54f <road_prepare_rows+0x308>
  19f3a3:	83 7d dc 9c          	cmp    DWORD PTR [ebp-0x24],0xffffff9c
  19f3a7:	0f 8c a2 01 00 00    	jl     19f54f <road_prepare_rows+0x308>
  19f3ad:	8b 5d dc             	mov    ebx,DWORD PTR [ebp-0x24]
  19f3b0:	29 c3                	sub    ebx,eax
  19f3b2:	89 5d e0             	mov    DWORD PTR [ebp-0x20],ebx
  19f3b5:	b8 00 c8 00 00       	mov    eax,0xc800
  19f3ba:	99                   	cdq
  19f3bb:	f7 7d e4             	idiv   DWORD PTR [ebp-0x1c]
  19f3be:	89 c7                	mov    edi,eax
  19f3c0:	b8 00 c8 00 00       	mov    eax,0xc800
  19f3c5:	99                   	cdq
  19f3c6:	f7 fe                	idiv   esi
  19f3c8:	89 c3                	mov    ebx,eax
  19f3ca:	89 f8                	mov    eax,edi
  19f3cc:	29 d8                	sub    eax,ebx
  19f3ce:	c1 c0 10             	rol    eax,0x10
  19f3d1:	31 d2                	xor    edx,edx
  19f3d3:	f7 75 e0             	div    DWORD PTR [ebp-0x20]
  19f3d6:	89 45 bc             	mov    DWORD PTR [ebp-0x44],eax
  19f3d9:	89 f8                	mov    eax,edi
  19f3db:	c1 c0 10             	rol    eax,0x10
  19f3de:	89 45 cc             	mov    DWORD PTR [ebp-0x34],eax
  19f3e1:	8b 99 f4 0f 03 00    	mov    ebx,DWORD PTR [ecx+0x30ff4]
  19f3e7:	c1 e3 06             	shl    ebx,0x6
  19f3ea:	89 d8                	mov    eax,ebx
  19f3ec:	99                   	cdq
  19f3ed:	f7 7d e4             	idiv   DWORD PTR [ebp-0x1c]
  19f3f0:	89 c6                	mov    esi,eax
  19f3f2:	89 d8                	mov    eax,ebx
  19f3f4:	99                   	cdq
  19f3f5:	f7 7d ec             	idiv   DWORD PTR [ebp-0x14]
  19f3f8:	89 c3                	mov    ebx,eax
  19f3fa:	89 f0                	mov    eax,esi
  19f3fc:	29 d8                	sub    eax,ebx
  19f3fe:	c1 c0 10             	rol    eax,0x10
  19f401:	99                   	cdq
  19f402:	f7 7d e0             	idiv   DWORD PTR [ebp-0x20]
  19f405:	89 45 b8             	mov    DWORD PTR [ebp-0x48],eax
  19f408:	81 c6 a0 00 00 00    	add    esi,0xa0
  19f40e:	c1 c6 10             	rol    esi,0x10
  19f411:	89 75 c4             	mov    DWORD PTR [ebp-0x3c],esi
  19f414:	6b 45 dc 0e          	imul   eax,DWORD PTR [ebp-0x24],0xe
  19f418:	8d 84 01 b0 54 05 00 	lea    eax,[ecx+eax*1+0x554b0]
  19f41f:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19f422:	89 c3                	mov    ebx,eax
  19f424:	8b 45 cc             	mov    eax,DWORD PTR [ebp-0x34]
  19f427:	89 45 c8             	mov    DWORD PTR [ebp-0x38],eax
  19f42a:	31 f6                	xor    esi,esi
  19f42c:	89 75 c0             	mov    DWORD PTR [ebp-0x40],esi
  19f42f:	b8 40 00 00 00       	mov    eax,0x40
  19f434:	2b 45 ec             	sub    eax,DWORD PTR [ebp-0x14]
  19f437:	89 45 b4             	mov    DWORD PTR [ebp-0x4c],eax
  19f43a:	8b 75 c0             	mov    esi,DWORD PTR [ebp-0x40]
  19f43d:	39 75 e0             	cmp    DWORD PTR [ebp-0x20],esi
  19f440:	0f 8e d2 00 00 00    	jle    19f518 <road_prepare_rows+0x2d1>
  19f446:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
  19f44a:	0f 85 97 00 00 00    	jne    19f4e7 <road_prepare_rows+0x2a0>
  19f450:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19f453:	66 8b 40 04          	mov    ax,WORD PTR [eax+0x4]
  19f457:	66 89 03             	mov    WORD PTR [ebx],ax
  19f45a:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19f45d:	66 8b 40 06          	mov    ax,WORD PTR [eax+0x6]
  19f461:	66 89 43 02          	mov    WORD PTR [ebx+0x2],ax
  19f465:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19f468:	66 8b 40 08          	mov    ax,WORD PTR [eax+0x8]
  19f46c:	66 89 43 04          	mov    WORD PTR [ebx+0x4],ax
  19f470:	8b 75 c8             	mov    esi,DWORD PTR [ebp-0x38]
  19f473:	c1 ee 10             	shr    esi,0x10
  19f476:	66 89 73 08          	mov    WORD PTR [ebx+0x8],si
  19f47a:	b8 00 c8 00 00       	mov    eax,0xc800
  19f47f:	99                   	cdq
  19f480:	f7 fe                	idiv   esi
  19f482:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19f485:	83 e8 40             	sub    eax,0x40
  19f488:	bf 60 ff ff ff       	mov    edi,0xffffff60
  19f48d:	99                   	cdq
  19f48e:	f7 ff                	idiv   edi
  19f490:	83 c0 03             	add    eax,0x3
  19f493:	89 c2                	mov    edx,eax
  19f495:	f7 d2                	not    edx
  19f497:	c1 fa 1f             	sar    edx,0x1f
  19f49a:	21 d0                	and    eax,edx
  19f49c:	66 89 43 0c          	mov    WORD PTR [ebx+0xc],ax
  19f4a0:	8b 45 b4             	mov    eax,DWORD PTR [ebp-0x4c]
  19f4a3:	03 45 e4             	add    eax,DWORD PTR [ebp-0x1c]
  19f4a6:	83 f8 3f             	cmp    eax,0x3f
  19f4a9:	7e 05                	jle    19f4b0 <road_prepare_rows+0x269>
  19f4ab:	b8 3f 00 00 00       	mov    eax,0x3f
  19f4b0:	89 c2                	mov    edx,eax
  19f4b2:	d1 ea                	shr    edx,1
  19f4b4:	66 89 53 06          	mov    WORD PTR [ebx+0x6],dx
  19f4b8:	8b 55 e8             	mov    edx,DWORD PTR [ebp-0x18]
  19f4bb:	8d 44 02 c0          	lea    eax,[edx+eax*1-0x40]
  19f4bf:	8b 55 d8             	mov    edx,DWORD PTR [ebp-0x28]
  19f4c2:	0f bf 04 42          	movsx  eax,WORD PTR [edx+eax*2]
  19f4c6:	0f bf 91 de 0f 03 00 	movsx  edx,WORD PTR [ecx+0x30fde]
  19f4cd:	01 d0                	add    eax,edx
  19f4cf:	c1 e0 06             	shl    eax,0x6
  19f4d2:	99                   	cdq
  19f4d3:	f7 7d e4             	idiv   DWORD PTR [ebp-0x1c]
  19f4d6:	8b 55 c4             	mov    edx,DWORD PTR [ebp-0x3c]
  19f4d9:	c1 fa 10             	sar    edx,0x10
  19f4dc:	66 d1 ee             	shr    si,1
  19f4df:	29 f2                	sub    edx,esi
  19f4e1:	01 c2                	add    edx,eax
  19f4e3:	66 89 53 0a          	mov    WORD PTR [ebx+0xa],dx
  19f4e7:	8b 75 bc             	mov    esi,DWORD PTR [ebp-0x44]
  19f4ea:	29 75 c8             	sub    DWORD PTR [ebp-0x38],esi
  19f4ed:	8b 75 b8             	mov    esi,DWORD PTR [ebp-0x48]
  19f4f0:	29 75 c4             	sub    DWORD PTR [ebp-0x3c],esi
  19f4f3:	8d 81 46 4f 05 00    	lea    eax,[ecx+0x54f46]
  19f4f9:	39 d8                	cmp    eax,ebx
  19f4fb:	73 0a                	jae    19f507 <road_prepare_rows+0x2c0>
  19f4fd:	8d 81 1a 5a 05 00    	lea    eax,[ecx+0x55a1a]
  19f503:	39 d8                	cmp    eax,ebx
  19f505:	73 06                	jae    19f50d <road_prepare_rows+0x2c6>
  19f507:	66 c7 43 f4 ff ff    	mov    WORD PTR [ebx-0xc],0xffff
  19f50d:	ff 45 c0             	inc    DWORD PTR [ebp-0x40]
  19f510:	83 eb 0e             	sub    ebx,0xe
  19f513:	e9 22 ff ff ff       	jmp    19f43a <road_prepare_rows+0x1f3>
  19f518:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19f51b:	f7 d0                	not    eax
  19f51d:	c1 f8 1f             	sar    eax,0x1f
  19f520:	8b 7d e0             	mov    edi,DWORD PTR [ebp-0x20]
  19f523:	21 c7                	and    edi,eax
  19f525:	89 f8                	mov    eax,edi
  19f527:	6b d7 f2             	imul   edx,edi,0xfffffff2
  19f52a:	8b 7d dc             	mov    edi,DWORD PTR [ebp-0x24]
  19f52d:	01 fa                	add    edx,edi
  19f52f:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  19f532:	89 17                	mov    DWORD PTR [edi],edx
  19f534:	8b 55 bc             	mov    edx,DWORD PTR [ebp-0x44]
  19f537:	0f af d0             	imul   edx,eax
  19f53a:	8b 45 cc             	mov    eax,DWORD PTR [ebp-0x34]
  19f53d:	29 d0                	sub    eax,edx
  19f53f:	89 47 10             	mov    DWORD PTR [edi+0x10],eax
  19f542:	89 f8                	mov    eax,edi
  19f544:	8b 7d b8             	mov    edi,DWORD PTR [ebp-0x48]
  19f547:	89 78 14             	mov    DWORD PTR [eax+0x14],edi
  19f54a:	31 d2                	xor    edx,edx
  19f54c:	89 50 18             	mov    DWORD PTR [eax+0x18],edx
  19f54f:	8b 45 d4             	mov    eax,DWORD PTR [ebp-0x2c]
  19f552:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19f555:	3b 81 f6 84 06 00    	cmp    eax,DWORD PTR [ecx+0x684f6]
  19f55b:	72 09                	jb     19f566 <road_prepare_rows+0x31f>
  19f55d:	8d 81 fe 84 06 00    	lea    eax,[ecx+0x684fe]
  19f563:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19f566:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19f569:	01 c0                	add    eax,eax
  19f56b:	01 45 d8             	add    DWORD PTR [ebp-0x28],eax
  19f56e:	c7 45 e8 40 00 00 00 	mov    DWORD PTR [ebp-0x18],0x40
  19f575:	8b 75 ec             	mov    esi,DWORD PTR [ebp-0x14]
  19f578:	39 75 d0             	cmp    DWORD PTR [ebp-0x30],esi
  19f57b:	7e 0b                	jle    19f588 <road_prepare_rows+0x341>
  19f57d:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19f580:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19f583:	e9 37 fd ff ff       	jmp    19f2bf <road_prepare_rows+0x78>
  19f588:	89 b1 d2 0f 03 00    	mov    DWORD PTR [ecx+0x30fd2],esi
  19f58e:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19f591:	89 81 a4 10 03 00    	mov    DWORD PTR [ecx+0x310a4],eax
  19f597:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19f59a:	8b 4d d0             	mov    ecx,DWORD PTR [ebp-0x30]
  19f59d:	89 48 1c             	mov    DWORD PTR [eax+0x1c],ecx
  19f5a0:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19f5a3:	89 78 04             	mov    DWORD PTR [eax+0x4],edi
  19f5a6:	89 70 08             	mov    DWORD PTR [eax+0x8],esi
  19f5a9:	83 c4 40             	add    esp,0x40
  19f5ac:	5b                   	pop    ebx
  19f5ad:	5e                   	pop    esi
  19f5ae:	5f                   	pop    edi
  19f5af:	5d                   	pop    ebp
  19f5b0:	c3                   	ret

0019f5b1 <road_draw_surface>:
  19f5b1:	55                   	push   ebp
  19f5b2:	89 e5                	mov    ebp,esp
  19f5b4:	57                   	push   edi
  19f5b5:	56                   	push   esi
  19f5b6:	53                   	push   ebx
  19f5b7:	83 ec 18             	sub    esp,0x18
  19f5ba:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f5bd:	8b 80 65 06 00 00    	mov    eax,DWORD PTR [eax+0x665]
  19f5c3:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19f5c6:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f5c9:	8d 98 38 4f 05 00    	lea    ebx,[eax+0x54f38]
  19f5cf:	05 1a 5a 05 00       	add    eax,0x55a1a
  19f5d4:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19f5d7:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19f5da:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19f5dd:	0f b7 0b             	movzx  ecx,WORD PTR [ebx]
  19f5e0:	66 83 f9 ff          	cmp    cx,0xffff
  19f5e4:	0f 84 80 01 00 00    	je     19f76a <road_draw_surface+0x1b9>
  19f5ea:	0f b7 73 08          	movzx  esi,WORD PTR [ebx+0x8]
  19f5ee:	89 f7                	mov    edi,esi
  19f5f0:	b8 00 00 80 02       	mov    eax,0x2800000
  19f5f5:	31 d2                	xor    edx,edx
  19f5f7:	f7 f6                	div    esi
  19f5f9:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19f5fc:	89 c2                	mov    edx,eax
  19f5fe:	c1 e2 10             	shl    edx,0x10
  19f601:	0f b7 43 0c          	movzx  eax,WORD PTR [ebx+0xc]
  19f605:	09 c2                	or     edx,eax
  19f607:	89 55 e8             	mov    DWORD PTR [ebp-0x18],edx
  19f60a:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f60d:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19f610:	89 b0 0c 43 05 00    	mov    DWORD PTR [eax+0x5430c],esi
  19f616:	89 90 10 43 05 00    	mov    DWORD PTR [eax+0x54310],edx
  19f61c:	0f bf 73 0a          	movsx  esi,WORD PTR [ebx+0xa]
  19f620:	89 f0                	mov    eax,esi
  19f622:	0f bf d7             	movsx  edx,di
  19f625:	85 f6                	test   esi,esi
  19f627:	7e 04                	jle    19f62d <road_draw_surface+0x7c>
  19f629:	29 d6                	sub    esi,edx
  19f62b:	eb f8                	jmp    19f625 <road_draw_surface+0x74>
  19f62d:	66 39 f0             	cmp    ax,si
  19f630:	74 6b                	je     19f69d <road_draw_surface+0xec>
  19f632:	0f b7 43 06          	movzx  eax,WORD PTR [ebx+0x6]
  19f636:	69 c0 80 02 00 00    	imul   eax,eax,0x280
  19f63c:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19f63f:	69 c9 00 50 00 00    	imul   ecx,ecx,0x5000
  19f645:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
  19f648:	03 8a 46 45 06 00    	add    ecx,DWORD PTR [edx+0x64546]
  19f64e:	0f b6 11             	movzx  edx,BYTE PTR [ecx]
  19f651:	69 d2 01 01 01 01    	imul   edx,edx,0x1010101
  19f657:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f65a:	89 90 14 43 05 00    	mov    DWORD PTR [eax+0x54314],edx
  19f660:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19f663:	01 c8                	add    eax,ecx
  19f665:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19f668:	66 83 3b 17          	cmp    WORD PTR [ebx],0x17
  19f66c:	7f 20                	jg     19f68e <road_draw_surface+0xdd>
  19f66e:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19f671:	83 c0 1c             	add    eax,0x1c
  19f674:	50                   	push   eax
  19f675:	ff 75 e8             	push   DWORD PTR [ebp-0x18]
  19f678:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
  19f67b:	57                   	push   edi
  19f67c:	56                   	push   esi
  19f67d:	8b 4d e0             	mov    ecx,DWORD PTR [ebp-0x20]
  19f680:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19f683:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f686:	e8 f2 fa ff ff       	call   19f17d <draw_span>
  19f68b:	83 c4 14             	add    esp,0x14
  19f68e:	0f b7 7b 08          	movzx  edi,WORD PTR [ebx+0x8]
  19f692:	0f bf c7             	movsx  eax,di
  19f695:	01 c6                	add    esi,eax
  19f697:	66 39 73 0a          	cmp    WORD PTR [ebx+0xa],si
  19f69b:	7f cb                	jg     19f668 <road_draw_surface+0xb7>
  19f69d:	0f b7 4b 02          	movzx  ecx,WORD PTR [ebx+0x2]
  19f6a1:	89 ca                	mov    edx,ecx
  19f6a3:	69 c9 00 50 00 00    	imul   ecx,ecx,0x5000
  19f6a9:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f6ac:	03 88 46 45 06 00    	add    ecx,DWORD PTR [eax+0x64546]
  19f6b2:	0f b6 01             	movzx  eax,BYTE PTR [ecx]
  19f6b5:	69 c0 01 01 01 01    	imul   eax,eax,0x1010101
  19f6bb:	8b 7d 08             	mov    edi,DWORD PTR [ebp+0x8]
  19f6be:	89 87 14 43 05 00    	mov    DWORD PTR [edi+0x54314],eax
  19f6c4:	66 83 fa 17          	cmp    dx,0x17
  19f6c8:	7f 2c                	jg     19f6f6 <road_draw_surface+0x145>
  19f6ca:	0f b7 43 06          	movzx  eax,WORD PTR [ebx+0x6]
  19f6ce:	69 c0 80 02 00 00    	imul   eax,eax,0x280
  19f6d4:	01 c1                	add    ecx,eax
  19f6d6:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19f6d9:	83 c0 1c             	add    eax,0x1c
  19f6dc:	50                   	push   eax
  19f6dd:	ff 75 e8             	push   DWORD PTR [ebp-0x18]
  19f6e0:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
  19f6e3:	0f b7 43 08          	movzx  eax,WORD PTR [ebx+0x8]
  19f6e7:	50                   	push   eax
  19f6e8:	56                   	push   esi
  19f6e9:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19f6ec:	89 f8                	mov    eax,edi
  19f6ee:	e8 8a fa ff ff       	call   19f17d <draw_span>
  19f6f3:	83 c4 14             	add    esp,0x14
  19f6f6:	0f b7 7b 04          	movzx  edi,WORD PTR [ebx+0x4]
  19f6fa:	89 f8                	mov    eax,edi
  19f6fc:	69 ff 00 50 00 00    	imul   edi,edi,0x5000
  19f702:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19f705:	03 b9 46 45 06 00    	add    edi,DWORD PTR [ecx+0x64546]
  19f70b:	0f b6 17             	movzx  edx,BYTE PTR [edi]
  19f70e:	69 d2 01 01 01 01    	imul   edx,edx,0x1010101
  19f714:	89 91 14 43 05 00    	mov    DWORD PTR [ecx+0x54314],edx
  19f71a:	0f b7 53 06          	movzx  edx,WORD PTR [ebx+0x6]
  19f71e:	69 d2 80 02 00 00    	imul   edx,edx,0x280
  19f724:	01 d7                	add    edi,edx
  19f726:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19f729:	89 79 04             	mov    DWORD PTR [ecx+0x4],edi
  19f72c:	66 83 f8 17          	cmp    ax,0x17
  19f730:	7f 32                	jg     19f764 <road_draw_surface+0x1b3>
  19f732:	0f b7 43 08          	movzx  eax,WORD PTR [ebx+0x8]
  19f736:	0f bf d0             	movsx  edx,ax
  19f739:	01 d6                	add    esi,edx
  19f73b:	81 fe 3f 01 00 00    	cmp    esi,0x13f
  19f741:	7f 21                	jg     19f764 <road_draw_surface+0x1b3>
  19f743:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19f746:	8d 51 1c             	lea    edx,[ecx+0x1c]
  19f749:	52                   	push   edx
  19f74a:	ff 75 e8             	push   DWORD PTR [ebp-0x18]
  19f74d:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
  19f750:	50                   	push   eax
  19f751:	56                   	push   esi
  19f752:	89 f9                	mov    ecx,edi
  19f754:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19f757:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f75a:	e8 1e fa ff ff       	call   19f17d <draw_span>
  19f75f:	83 c4 14             	add    esp,0x14
  19f762:	eb ce                	jmp    19f732 <road_draw_surface+0x181>
  19f764:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19f767:	89 70 08             	mov    DWORD PTR [eax+0x8],esi
  19f76a:	81 45 ec 40 01 00 00 	add    DWORD PTR [ebp-0x14],0x140
  19f771:	83 c3 0e             	add    ebx,0xe
  19f774:	39 5d dc             	cmp    DWORD PTR [ebp-0x24],ebx
  19f777:	0f 85 60 fe ff ff    	jne    19f5dd <road_draw_surface+0x2c>
  19f77d:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19f780:	05 1a 5a 05 00       	add    eax,0x55a1a
  19f785:	8b 5d 0c             	mov    ebx,DWORD PTR [ebp+0xc]
  19f788:	89 43 10             	mov    DWORD PTR [ebx+0x10],eax
  19f78b:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19f78e:	05 c0 f8 00 00       	add    eax,0xf8c0
  19f793:	89 03                	mov    DWORD PTR [ebx],eax
  19f795:	31 c0                	xor    eax,eax
  19f797:	89 43 18             	mov    DWORD PTR [ebx+0x18],eax
  19f79a:	8d 65 f4             	lea    esp,[ebp-0xc]
  19f79d:	5b                   	pop    ebx
  19f79e:	5e                   	pop    esi
  19f79f:	5f                   	pop    edi
  19f7a0:	5d                   	pop    ebp
  19f7a1:	c3                   	ret

0019f7a2 <load_span>:
  19f7a2:	55                   	push   ebp
  19f7a3:	89 e5                	mov    ebp,esp
  19f7a5:	56                   	push   esi
  19f7a6:	53                   	push   ebx
  19f7a7:	89 c1                	mov    ecx,eax
  19f7a9:	89 d0                	mov    eax,edx
  19f7ab:	8b 51 04             	mov    edx,DWORD PTR [ecx+0x4]
  19f7ae:	8b 1a                	mov    ebx,DWORD PTR [edx]
  19f7b0:	83 c2 04             	add    edx,0x4
  19f7b3:	89 51 04             	mov    DWORD PTR [ecx+0x4],edx
  19f7b6:	8b 71 0c             	mov    esi,DWORD PTR [ecx+0xc]
  19f7b9:	85 f6                	test   esi,esi
  19f7bb:	75 13                	jne    19f7d0 <load_span+0x2e>
  19f7bd:	3d fe 3f 00 00       	cmp    eax,0x3ffe
  19f7c2:	76 18                	jbe    19f7dc <load_span+0x3a>
  19f7c4:	2d ff 3f 00 00       	sub    eax,0x3fff
  19f7c9:	be 01 00 00 00       	mov    esi,0x1
  19f7ce:	eb 0c                	jmp    19f7dc <load_span+0x3a>
  19f7d0:	c1 eb 10             	shr    ebx,0x10
  19f7d3:	29 c3                	sub    ebx,eax
  19f7d5:	01 da                	add    edx,ebx
  19f7d7:	89 51 04             	mov    DWORD PTR [ecx+0x4],edx
  19f7da:	31 f6                	xor    esi,esi
  19f7dc:	89 71 10             	mov    DWORD PTR [ecx+0x10],esi
  19f7df:	89 41 08             	mov    DWORD PTR [ecx+0x8],eax
  19f7e2:	5b                   	pop    ebx
  19f7e3:	5e                   	pop    esi
  19f7e4:	5d                   	pop    ebp
  19f7e5:	c3                   	ret

0019f7e6 <next_span>:
  19f7e6:	83 78 10 00          	cmp    DWORD PTR [eax+0x10],0x0
  19f7ea:	74 0b                	je     19f7f7 <next_span+0x11>
  19f7ec:	8b 10                	mov    edx,DWORD PTR [eax]
  19f7ee:	89 50 04             	mov    DWORD PTR [eax+0x4],edx
  19f7f1:	0f b6 52 f9          	movzx  edx,BYTE PTR [edx-0x7]
  19f7f5:	eb 09                	jmp    19f800 <next_span+0x1a>
  19f7f7:	31 d2                	xor    edx,edx
  19f7f9:	83 78 0c 00          	cmp    DWORD PTR [eax+0xc],0x0
  19f7fd:	0f 94 c2             	sete   dl
  19f800:	89 50 0c             	mov    DWORD PTR [eax+0xc],edx
  19f803:	8b 50 04             	mov    edx,DWORD PTR [eax+0x4]
  19f806:	8b 12                	mov    edx,DWORD PTR [edx]
  19f808:	c1 ea 10             	shr    edx,0x10
  19f80b:	eb 95                	jmp    19f7a2 <load_span>

0019f80d <apply_motion>:
  19f80d:	55                   	push   ebp
  19f80e:	89 e5                	mov    ebp,esp
  19f810:	57                   	push   edi
  19f811:	56                   	push   esi
  19f812:	53                   	push   ebx
  19f813:	53                   	push   ebx
  19f814:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19f817:	8b 3c 08             	mov    edi,DWORD PTR [eax+ecx*1]
  19f81a:	8b 5d 0c             	mov    ebx,DWORD PTR [ebp+0xc]
  19f81d:	01 c3                	add    ebx,eax
  19f81f:	8b 33                	mov    esi,DWORD PTR [ebx]
  19f821:	89 fa                	mov    edx,edi
  19f823:	29 f2                	sub    edx,esi
  19f825:	89 14 08             	mov    DWORD PTR [eax+ecx*1],edx
  19f828:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19f82b:	01 c2                	add    edx,eax
  19f82d:	03 45 08             	add    eax,DWORD PTR [ebp+0x8]
  19f830:	8b 0a                	mov    ecx,DWORD PTR [edx]
  19f832:	39 f7                	cmp    edi,esi
  19f834:	1b 08                	sbb    ecx,DWORD PTR [eax]
  19f836:	89 0a                	mov    DWORD PTR [edx],ecx
  19f838:	31 f6                	xor    esi,esi
  19f83a:	89 30                	mov    DWORD PTR [eax],esi
  19f83c:	89 33                	mov    DWORD PTR [ebx],esi
  19f83e:	5f                   	pop    edi
  19f83f:	5b                   	pop    ebx
  19f840:	5e                   	pop    esi
  19f841:	5f                   	pop    edi
  19f842:	5d                   	pop    ebp
  19f843:	c3                   	ret

0019f844 <paint_wrap>:
  19f844:	55                   	push   ebp
  19f845:	89 e5                	mov    ebp,esp
  19f847:	57                   	push   edi
  19f848:	56                   	push   esi
  19f849:	53                   	push   ebx
  19f84a:	83 ec 08             	sub    esp,0x8
  19f84d:	89 c6                	mov    esi,eax
  19f84f:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19f852:	89 cf                	mov    edi,ecx
  19f854:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19f857:	85 c9                	test   ecx,ecx
  19f859:	7e 61                	jle    19f8bc <paint_wrap+0x78>
  19f85b:	89 4d ec             	mov    DWORD PTR [ebp-0x14],ecx
  19f85e:	8b 43 08             	mov    eax,DWORD PTR [ebx+0x8]
  19f861:	85 c0                	test   eax,eax
  19f863:	75 09                	jne    19f86e <paint_wrap+0x2a>
  19f865:	89 d8                	mov    eax,ebx
  19f867:	e8 7a ff ff ff       	call   19f7e6 <next_span>
  19f86c:	eb f0                	jmp    19f85e <paint_wrap+0x1a>
  19f86e:	39 45 ec             	cmp    DWORD PTR [ebp-0x14],eax
  19f871:	73 03                	jae    19f876 <paint_wrap+0x32>
  19f873:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19f876:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19f879:	83 7b 0c 00          	cmp    DWORD PTR [ebx+0xc],0x0
  19f87d:	74 03                	je     19f882 <paint_wrap+0x3e>
  19f87f:	8b 7b 04             	mov    edi,DWORD PTR [ebx+0x4]
  19f882:	31 d2                	xor    edx,edx
  19f884:	8d 4a 04             	lea    ecx,[edx+0x4]
  19f887:	39 c8                	cmp    eax,ecx
  19f889:	72 0c                	jb     19f897 <paint_wrap+0x53>
  19f88b:	8b 54 0f fc          	mov    edx,DWORD PTR [edi+ecx*1-0x4]
  19f88f:	89 54 0e fc          	mov    DWORD PTR [esi+ecx*1-0x4],edx
  19f893:	89 ca                	mov    edx,ecx
  19f895:	eb ed                	jmp    19f884 <paint_wrap+0x40>
  19f897:	39 c2                	cmp    edx,eax
  19f899:	73 09                	jae    19f8a4 <paint_wrap+0x60>
  19f89b:	8a 0c 17             	mov    cl,BYTE PTR [edi+edx*1]
  19f89e:	88 0c 16             	mov    BYTE PTR [esi+edx*1],cl
  19f8a1:	42                   	inc    edx
  19f8a2:	eb f3                	jmp    19f897 <paint_wrap+0x53>
  19f8a4:	83 7b 0c 00          	cmp    DWORD PTR [ebx+0xc],0x0
  19f8a8:	74 03                	je     19f8ad <paint_wrap+0x69>
  19f8aa:	01 43 04             	add    DWORD PTR [ebx+0x4],eax
  19f8ad:	01 c6                	add    esi,eax
  19f8af:	01 45 f0             	add    DWORD PTR [ebp-0x10],eax
  19f8b2:	29 43 08             	sub    DWORD PTR [ebx+0x8],eax
  19f8b5:	29 45 ec             	sub    DWORD PTR [ebp-0x14],eax
  19f8b8:	75 a4                	jne    19f85e <paint_wrap+0x1a>
  19f8ba:	eb 2f                	jmp    19f8eb <paint_wrap+0xa7>
  19f8bc:	83 7b 08 00          	cmp    DWORD PTR [ebx+0x8],0x0
  19f8c0:	75 09                	jne    19f8cb <paint_wrap+0x87>
  19f8c2:	89 d8                	mov    eax,ebx
  19f8c4:	e8 1d ff ff ff       	call   19f7e6 <next_span>
  19f8c9:	eb f1                	jmp    19f8bc <paint_wrap+0x78>
  19f8cb:	83 7b 0c 00          	cmp    DWORD PTR [ebx+0xc],0x0
  19f8cf:	74 06                	je     19f8d7 <paint_wrap+0x93>
  19f8d1:	8b 43 04             	mov    eax,DWORD PTR [ebx+0x4]
  19f8d4:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19f8d7:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19f8da:	83 e7 03             	and    edi,0x3
  19f8dd:	01 c7                	add    edi,eax
  19f8df:	39 f8                	cmp    eax,edi
  19f8e1:	74 08                	je     19f8eb <paint_wrap+0xa7>
  19f8e3:	8a 10                	mov    dl,BYTE PTR [eax]
  19f8e5:	88 16                	mov    BYTE PTR [esi],dl
  19f8e7:	40                   	inc    eax
  19f8e8:	46                   	inc    esi
  19f8e9:	eb f4                	jmp    19f8df <paint_wrap+0x9b>
  19f8eb:	58                   	pop    eax
  19f8ec:	5a                   	pop    edx
  19f8ed:	5b                   	pop    ebx
  19f8ee:	5e                   	pop    esi
  19f8ef:	5f                   	pop    edi
  19f8f0:	5d                   	pop    ebp
  19f8f1:	c3                   	ret

0019f8f2 <road_draw_sky>:
  19f8f2:	55                   	push   ebp
  19f8f3:	89 e5                	mov    ebp,esp
  19f8f5:	57                   	push   edi
  19f8f6:	56                   	push   esi
  19f8f7:	53                   	push   ebx
  19f8f8:	83 ec 48             	sub    esp,0x48
  19f8fb:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19f8fe:	69 8b 34 35 05 00 00 	imul   ecx,DWORD PTR [ebx+0x53534],0xa00
  19f905:	0a 00 00
  19f908:	c1 f9 0a             	sar    ecx,0xa
  19f90b:	8b 93 f8 0f 03 00    	mov    edx,DWORD PTR [ebx+0x30ff8]
  19f911:	c1 e2 06             	shl    edx,0x6
  19f914:	01 d1                	add    ecx,edx
  19f916:	8b bb 18 06 03 00    	mov    edi,DWORD PTR [ebx+0x30618]
  19f91c:	be 40 09 00 00       	mov    esi,0x940
  19f921:	89 c8                	mov    eax,ecx
  19f923:	99                   	cdq
  19f924:	f7 fe                	idiv   esi
  19f926:	8d 34 38             	lea    esi,[eax+edi*1]
  19f929:	89 c8                	mov    eax,ecx
  19f92b:	b9 00 08 00 00       	mov    ecx,0x800
  19f930:	99                   	cdq
  19f931:	f7 f9                	idiv   ecx
  19f933:	01 f8                	add    eax,edi
  19f935:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19f938:	89 b3 5c 06 03 00    	mov    DWORD PTR [ebx+0x3065c],esi
  19f93e:	89 83 74 06 03 00    	mov    DWORD PTR [ebx+0x30674],eax
  19f944:	68 34 06 03 00       	push   0x30634
  19f949:	68 24 06 03 00       	push   0x30624
  19f94e:	b9 58 06 03 00       	mov    ecx,0x30658
  19f953:	ba 54 06 03 00       	mov    edx,0x30654
  19f958:	89 d8                	mov    eax,ebx
  19f95a:	e8 ae fe ff ff       	call   19f80d <apply_motion>
  19f95f:	68 38 06 03 00       	push   0x30638
  19f964:	68 28 06 03 00       	push   0x30628
  19f969:	b9 70 06 03 00       	mov    ecx,0x30670
  19f96e:	ba 6c 06 03 00       	mov    edx,0x3066c
  19f973:	89 d8                	mov    eax,ebx
  19f975:	e8 93 fe ff ff       	call   19f80d <apply_motion>
  19f97a:	8b 83 1c 06 03 00    	mov    eax,DWORD PTR [ebx+0x3061c]
  19f980:	89 45 c0             	mov    DWORD PTR [ebp-0x40],eax
  19f983:	8b bb 20 06 03 00    	mov    edi,DWORD PTR [ebx+0x30620]
  19f989:	89 7d d4             	mov    DWORD PTR [ebp-0x2c],edi
  19f98c:	8b 8b 65 06 00 00    	mov    ecx,DWORD PTR [ebx+0x665]
  19f992:	89 4d bc             	mov    DWORD PTR [ebp-0x44],ecx
  19f995:	89 83 48 06 03 00    	mov    DWORD PTR [ebx+0x30648],eax
  19f99b:	89 bb 60 06 03 00    	mov    DWORD PTR [ebx+0x30660],edi
  19f9a1:	8b 4d bc             	mov    ecx,DWORD PTR [ebp-0x44]
  19f9a4:	89 8b 44 06 03 00    	mov    DWORD PTR [ebx+0x30644],ecx
  19f9aa:	c7 83 4c 06 03 00 40 	mov    DWORD PTR [ebx+0x3064c],0x140
  19f9b1:	01 00 00
  19f9b4:	c7 83 50 06 03 00 c8 	mov    DWORD PTR [ebx+0x30650],0xc8
  19f9bb:	00 00 00
  19f9be:	8b 8b 64 06 03 00    	mov    ecx,DWORD PTR [ebx+0x30664]
  19f9c4:	89 4d c8             	mov    DWORD PTR [ebp-0x38],ecx
  19f9c7:	8b 93 68 06 03 00    	mov    edx,DWORD PTR [ebx+0x30668]
  19f9cd:	83 c4 10             	add    esp,0x10
  19f9d0:	83 7d dc 00          	cmp    DWORD PTR [ebp-0x24],0x0
  19f9d4:	79 23                	jns    19f9f9 <road_draw_sky+0x107>
  19f9d6:	89 d0                	mov    eax,edx
  19f9d8:	f7 d8                	neg    eax
  19f9da:	3b 45 dc             	cmp    eax,DWORD PTR [ebp-0x24]
  19f9dd:	7c 0a                	jl     19f9e9 <road_draw_sky+0xf7>
  19f9df:	b8 01 00 00 00       	mov    eax,0x1
  19f9e4:	29 d0                	sub    eax,edx
  19f9e6:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19f9e9:	8b 4d dc             	mov    ecx,DWORD PTR [ebp-0x24]
  19f9ec:	0f af 4d c8          	imul   ecx,DWORD PTR [ebp-0x38]
  19f9f0:	89 f8                	mov    eax,edi
  19f9f2:	29 c8                	sub    eax,ecx
  19f9f4:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19f9f7:	eb 08                	jmp    19fa01 <road_draw_sky+0x10f>
  19f9f9:	39 55 dc             	cmp    DWORD PTR [ebp-0x24],edx
  19f9fc:	7e 03                	jle    19fa01 <road_draw_sky+0x10f>
  19f9fe:	89 55 dc             	mov    DWORD PTR [ebp-0x24],edx
  19fa01:	8b 8b 6c 06 03 00    	mov    ecx,DWORD PTR [ebx+0x3066c]
  19fa07:	89 4d d8             	mov    DWORD PTR [ebp-0x28],ecx
  19fa0a:	85 c9                	test   ecx,ecx
  19fa0c:	7e 06                	jle    19fa14 <road_draw_sky+0x122>
  19fa0e:	8b 45 c8             	mov    eax,DWORD PTR [ebp-0x38]
  19fa11:	29 45 d8             	sub    DWORD PTR [ebp-0x28],eax
  19fa14:	8b 4d c8             	mov    ecx,DWORD PTR [ebp-0x38]
  19fa17:	f7 d9                	neg    ecx
  19fa19:	3b 4d d8             	cmp    ecx,DWORD PTR [ebp-0x28]
  19fa1c:	7c 06                	jl     19fa24 <road_draw_sky+0x132>
  19fa1e:	8b 45 c8             	mov    eax,DWORD PTR [ebp-0x38]
  19fa21:	01 45 d8             	add    DWORD PTR [ebp-0x28],eax
  19fa24:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19fa27:	89 83 6c 06 03 00    	mov    DWORD PTR [ebx+0x3066c],eax
  19fa2d:	8b 45 d4             	mov    eax,DWORD PTR [ebp-0x2c]
  19fa30:	2b 45 d8             	sub    eax,DWORD PTR [ebp-0x28]
  19fa33:	89 45 c4             	mov    DWORD PTR [ebp-0x3c],eax
  19fa36:	8b 83 80 06 03 00    	mov    eax,DWORD PTR [ebx+0x30680]
  19fa3c:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19fa3f:	8b 8b 54 06 03 00    	mov    ecx,DWORD PTR [ebx+0x30654]
  19fa45:	89 4d d4             	mov    DWORD PTR [ebp-0x2c],ecx
  19fa48:	89 c1                	mov    ecx,eax
  19fa4a:	f7 d9                	neg    ecx
  19fa4c:	3b 4d d4             	cmp    ecx,DWORD PTR [ebp-0x2c]
  19fa4f:	7c 06                	jl     19fa57 <road_draw_sky+0x165>
  19fa51:	8b 4d d0             	mov    ecx,DWORD PTR [ebp-0x30]
  19fa54:	01 4d d4             	add    DWORD PTR [ebp-0x2c],ecx
  19fa57:	83 7d d4 00          	cmp    DWORD PTR [ebp-0x2c],0x0
  19fa5b:	7e 06                	jle    19fa63 <road_draw_sky+0x171>
  19fa5d:	8b 4d d0             	mov    ecx,DWORD PTR [ebp-0x30]
  19fa60:	29 4d d4             	sub    DWORD PTR [ebp-0x2c],ecx
  19fa63:	8b 45 d4             	mov    eax,DWORD PTR [ebp-0x2c]
  19fa66:	89 83 54 06 03 00    	mov    DWORD PTR [ebx+0x30654],eax
  19fa6c:	85 f6                	test   esi,esi
  19fa6e:	7e 17                	jle    19fa87 <road_draw_sky+0x195>
  19fa70:	89 75 cc             	mov    DWORD PTR [ebp-0x34],esi
  19fa73:	81 fe c8 00 00 00    	cmp    esi,0xc8
  19fa79:	7e 07                	jle    19fa82 <road_draw_sky+0x190>
  19fa7b:	c7 45 cc c8 00 00 00 	mov    DWORD PTR [ebp-0x34],0xc8
  19fa82:	8b 45 c0             	mov    eax,DWORD PTR [ebp-0x40]
  19fa85:	eb 1d                	jmp    19faa4 <road_draw_sky+0x1b2>
  19fa87:	8b 83 84 06 03 00    	mov    eax,DWORD PTR [ebx+0x30684]
  19fa8d:	f7 de                	neg    esi
  19fa8f:	39 c6                	cmp    esi,eax
  19fa91:	7e 02                	jle    19fa95 <road_draw_sky+0x1a3>
  19fa93:	89 c6                	mov    esi,eax
  19fa95:	8b 45 c0             	mov    eax,DWORD PTR [ebp-0x40]
  19fa98:	03 84 b3 88 06 03 00 	add    eax,DWORD PTR [ebx+esi*4+0x30688]
  19fa9f:	31 c9                	xor    ecx,ecx
  19faa1:	89 4d cc             	mov    DWORD PTR [ebp-0x34],ecx
  19faa4:	0f af 55 c8          	imul   edx,DWORD PTR [ebp-0x38]
  19faa8:	01 d7                	add    edi,edx
  19faaa:	89 7d ac             	mov    DWORD PTR [ebp-0x54],edi
  19faad:	8b 7d bc             	mov    edi,DWORD PTR [ebp-0x44]
  19fab0:	81 c7 40 01 00 00    	add    edi,0x140
  19fab6:	89 7d b4             	mov    DWORD PTR [ebp-0x4c],edi
  19fab9:	31 f6                	xor    esi,esi
  19fabb:	89 75 b8             	mov    DWORD PTR [ebp-0x48],esi
  19fabe:	8b 70 10             	mov    esi,DWORD PTR [eax+0x10]
  19fac1:	8b 7d d4             	mov    edi,DWORD PTR [ebp-0x2c]
  19fac4:	29 f7                	sub    edi,esi
  19fac6:	89 f9                	mov    ecx,edi
  19fac8:	8d 78 14             	lea    edi,[eax+0x14]
  19facb:	89 7d b0             	mov    DWORD PTR [ebp-0x50],edi
  19face:	85 c9                	test   ecx,ecx
  19fad0:	0f 84 97 00 00 00    	je     19fb6d <road_draw_sky+0x27b>
  19fad6:	8b 78 04             	mov    edi,DWORD PTR [eax+0x4]
  19fad9:	89 7d d0             	mov    DWORD PTR [ebp-0x30],edi
  19fadc:	8b 50 08             	mov    edx,DWORD PTR [eax+0x8]
  19fadf:	89 d7                	mov    edi,edx
  19fae1:	7e 41                	jle    19fb24 <road_draw_sky+0x232>
  19fae3:	8d 14 39             	lea    edx,[ecx+edi*1]
  19fae6:	8b 75 d0             	mov    esi,DWORD PTR [ebp-0x30]
  19fae9:	8d 7c 30 14          	lea    edi,[eax+esi*1+0x14]
  19faed:	8b 37                	mov    esi,DWORD PTR [edi]
  19faef:	c1 ee 10             	shr    esi,0x10
  19faf2:	39 f2                	cmp    edx,esi
  19faf4:	7e 68                	jle    19fb5e <road_draw_sky+0x26c>
  19faf6:	83 7d d0 00          	cmp    DWORD PTR [ebp-0x30],0x0
  19fafa:	75 0c                	jne    19fb08 <road_draw_sky+0x216>
  19fafc:	0f b7 50 16          	movzx  edx,WORD PTR [eax+0x16]
  19fb00:	8a 48 0d             	mov    cl,BYTE PTR [eax+0xd]
  19fb03:	88 48 0c             	mov    BYTE PTR [eax+0xc],cl
  19fb06:	eb 56                	jmp    19fb5e <road_draw_sky+0x26c>
  19fb08:	29 f2                	sub    edx,esi
  19fb0a:	89 d1                	mov    ecx,edx
  19fb0c:	80 70 0c ff          	xor    BYTE PTR [eax+0xc],0xff
  19fb10:	ba 04 00 00 00       	mov    edx,0x4
  19fb15:	74 06                	je     19fb1d <road_draw_sky+0x22b>
  19fb17:	0f b7 17             	movzx  edx,WORD PTR [edi]
  19fb1a:	83 c2 04             	add    edx,0x4
  19fb1d:	29 55 d0             	sub    DWORD PTR [ebp-0x30],edx
  19fb20:	31 ff                	xor    edi,edi
  19fb22:	eb bf                	jmp    19fae3 <road_draw_sky+0x1f1>
  19fb24:	83 7d d4 00          	cmp    DWORD PTR [ebp-0x2c],0x0
  19fb28:	79 34                	jns    19fb5e <road_draw_sky+0x26c>
  19fb2a:	85 f6                	test   esi,esi
  19fb2c:	7e 03                	jle    19fb31 <road_draw_sky+0x23f>
  19fb2e:	8b 4d d4             	mov    ecx,DWORD PTR [ebp-0x2c]
  19fb31:	89 d6                	mov    esi,edx
  19fb33:	89 ca                	mov    edx,ecx
  19fb35:	01 f2                	add    edx,esi
  19fb37:	85 d2                	test   edx,edx
  19fb39:	7f 23                	jg     19fb5e <road_draw_sky+0x26c>
  19fb3b:	80 70 0c ff          	xor    BYTE PTR [eax+0xc],0xff
  19fb3f:	be 04 00 00 00       	mov    esi,0x4
  19fb44:	75 0b                	jne    19fb51 <road_draw_sky+0x25f>
  19fb46:	8b 7d d0             	mov    edi,DWORD PTR [ebp-0x30]
  19fb49:	0f b7 74 38 16       	movzx  esi,WORD PTR [eax+edi*1+0x16]
  19fb4e:	83 c6 04             	add    esi,0x4
  19fb51:	01 75 d0             	add    DWORD PTR [ebp-0x30],esi
  19fb54:	8b 7d d0             	mov    edi,DWORD PTR [ebp-0x30]
  19fb57:	0f b7 74 38 16       	movzx  esi,WORD PTR [eax+edi*1+0x16]
  19fb5c:	eb d7                	jmp    19fb35 <road_draw_sky+0x243>
  19fb5e:	8b 7d d0             	mov    edi,DWORD PTR [ebp-0x30]
  19fb61:	89 78 04             	mov    DWORD PTR [eax+0x4],edi
  19fb64:	89 50 08             	mov    DWORD PTR [eax+0x8],edx
  19fb67:	8b 75 d4             	mov    esi,DWORD PTR [ebp-0x2c]
  19fb6a:	89 70 10             	mov    DWORD PTR [eax+0x10],esi
  19fb6d:	8b 7d d8             	mov    edi,DWORD PTR [ebp-0x28]
  19fb70:	f7 df                	neg    edi
  19fb72:	89 7d d0             	mov    DWORD PTR [ebp-0x30],edi
  19fb75:	89 bb 78 06 03 00    	mov    DWORD PTR [ebx+0x30678],edi
  19fb7b:	83 7d cc 00          	cmp    DWORD PTR [ebp-0x34],0x0
  19fb7f:	75 07                	jne    19fb88 <road_draw_sky+0x296>
  19fb81:	8b 7d c0             	mov    edi,DWORD PTR [ebp-0x40]
  19fb84:	03 38                	add    edi,DWORD PTR [eax]
  19fb86:	eb 05                	jmp    19fb8d <road_draw_sky+0x29b>
  19fb88:	ff 4d cc             	dec    DWORD PTR [ebp-0x34]
  19fb8b:	89 c7                	mov    edi,eax
  19fb8d:	8b 75 b8             	mov    esi,DWORD PTR [ebp-0x48]
  19fb90:	66 8b 94 33 38 4f 05 	mov    dx,WORD PTR [ebx+esi*1+0x54f38]
  19fb97:	00
  19fb98:	66 83 fa ff          	cmp    dx,0xffff
  19fb9c:	74 06                	je     19fba4 <road_draw_sky+0x2b2>
  19fb9e:	66 83 fa 17          	cmp    dx,0x17
  19fba2:	7e 6d                	jle    19fc11 <road_draw_sky+0x31f>
  19fba4:	8b 75 b0             	mov    esi,DWORD PTR [ebp-0x50]
  19fba7:	89 75 e0             	mov    DWORD PTR [ebp-0x20],esi
  19fbaa:	8b 50 04             	mov    edx,DWORD PTR [eax+0x4]
  19fbad:	01 f2                	add    edx,esi
  19fbaf:	89 55 e4             	mov    DWORD PTR [ebp-0x1c],edx
  19fbb2:	31 f6                	xor    esi,esi
  19fbb4:	89 75 e8             	mov    DWORD PTR [ebp-0x18],esi
  19fbb7:	0f b6 50 0c          	movzx  edx,BYTE PTR [eax+0xc]
  19fbbb:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
  19fbbe:	31 d2                	xor    edx,edx
  19fbc0:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19fbc3:	8b 50 08             	mov    edx,DWORD PTR [eax+0x8]
  19fbc6:	8d 75 e0             	lea    esi,[ebp-0x20]
  19fbc9:	89 f0                	mov    eax,esi
  19fbcb:	e8 d2 fb ff ff       	call   19f7a2 <load_span>
  19fbd0:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19fbd3:	8d 88 40 01 00 00    	lea    ecx,[eax+0x140]
  19fbd9:	8b 45 b4             	mov    eax,DWORD PTR [ebp-0x4c]
  19fbdc:	2d 40 01 00 00       	sub    eax,0x140
  19fbe1:	56                   	push   esi
  19fbe2:	8b 55 c4             	mov    edx,DWORD PTR [ebp-0x3c]
  19fbe5:	e8 5a fc ff ff       	call   19f844 <paint_wrap>
  19fbea:	59                   	pop    ecx
  19fbeb:	83 7d d8 00          	cmp    DWORD PTR [ebp-0x28],0x0
  19fbef:	74 20                	je     19fc11 <road_draw_sky+0x31f>
  19fbf1:	8b 45 c4             	mov    eax,DWORD PTR [ebp-0x3c]
  19fbf4:	8b 55 d8             	mov    edx,DWORD PTR [ebp-0x28]
  19fbf7:	01 c2                	add    edx,eax
  19fbf9:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19fbfc:	03 45 b4             	add    eax,DWORD PTR [ebp-0x4c]
  19fbff:	56                   	push   esi
  19fc00:	8b 4d d0             	mov    ecx,DWORD PTR [ebp-0x30]
  19fc03:	e8 3c fc ff ff       	call   19f844 <paint_wrap>
  19fc08:	31 d2                	xor    edx,edx
  19fc0a:	89 93 78 06 03 00    	mov    DWORD PTR [ebx+0x30678],edx
  19fc10:	59                   	pop    ecx
  19fc11:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19fc14:	8b 75 b0             	mov    esi,DWORD PTR [ebp-0x50]
  19fc17:	89 70 08             	mov    DWORD PTR [eax+0x8],esi
  19fc1a:	b8 ff ff ff ff       	mov    eax,0xffffffff
  19fc1f:	83 7d dc 00          	cmp    DWORD PTR [ebp-0x24],0x0
  19fc23:	7f 1b                	jg     19fc40 <road_draw_sky+0x34e>
  19fc25:	8b 45 c4             	mov    eax,DWORD PTR [ebp-0x3c]
  19fc28:	03 45 c8             	add    eax,DWORD PTR [ebp-0x38]
  19fc2b:	83 7d dc 00          	cmp    DWORD PTR [ebp-0x24],0x0
  19fc2f:	75 05                	jne    19fc36 <road_draw_sky+0x344>
  19fc31:	89 45 c4             	mov    DWORD PTR [ebp-0x3c],eax
  19fc34:	eb 0d                	jmp    19fc43 <road_draw_sky+0x351>
  19fc36:	3b 45 ac             	cmp    eax,DWORD PTR [ebp-0x54]
  19fc39:	72 f6                	jb     19fc31 <road_draw_sky+0x33f>
  19fc3b:	b8 01 00 00 00       	mov    eax,0x1
  19fc40:	01 45 dc             	add    DWORD PTR [ebp-0x24],eax
  19fc43:	83 45 b8 0e          	add    DWORD PTR [ebp-0x48],0xe
  19fc47:	81 45 b4 40 01 00 00 	add    DWORD PTR [ebp-0x4c],0x140
  19fc4e:	81 7d b8 f0 0a 00 00 	cmp    DWORD PTR [ebp-0x48],0xaf0
  19fc55:	74 07                	je     19fc5e <road_draw_sky+0x36c>
  19fc57:	89 f8                	mov    eax,edi
  19fc59:	e9 60 fe ff ff       	jmp    19fabe <road_draw_sky+0x1cc>
  19fc5e:	8b 45 cc             	mov    eax,DWORD PTR [ebp-0x34]
  19fc61:	89 83 ac 09 03 00    	mov    DWORD PTR [ebx+0x309ac],eax
  19fc67:	8d 83 28 5a 05 00    	lea    eax,[ebx+0x55a28]
  19fc6d:	89 83 14 06 03 00    	mov    DWORD PTR [ebx+0x30614],eax
  19fc73:	8b 45 dc             	mov    eax,DWORD PTR [ebp-0x24]
  19fc76:	89 83 7c 06 03 00    	mov    DWORD PTR [ebx+0x3067c],eax
  19fc7c:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19fc7f:	89 78 04             	mov    DWORD PTR [eax+0x4],edi
  19fc82:	8b 5d c4             	mov    ebx,DWORD PTR [ebp-0x3c]
  19fc85:	89 58 10             	mov    DWORD PTR [eax+0x10],ebx
  19fc88:	8b 45 bc             	mov    eax,DWORD PTR [ebp-0x44]
  19fc8b:	05 00 fa 00 00       	add    eax,0xfa00
  19fc90:	8b 5d 0c             	mov    ebx,DWORD PTR [ebp+0xc]
  19fc93:	89 03                	mov    DWORD PTR [ebx],eax
  19fc95:	31 c0                	xor    eax,eax
  19fc97:	89 43 18             	mov    DWORD PTR [ebx+0x18],eax
  19fc9a:	8d 65 f4             	lea    esp,[ebp-0xc]
  19fc9d:	5b                   	pop    ebx
  19fc9e:	5e                   	pop    esi
  19fc9f:	5f                   	pop    edi
  19fca0:	5d                   	pop    ebp
  19fca1:	c3                   	ret
