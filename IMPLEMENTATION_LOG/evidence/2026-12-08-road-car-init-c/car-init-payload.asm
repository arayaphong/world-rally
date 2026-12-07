
build/road/phase-1-3-9/car-init-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019e0ec <road_init_templates_abi>:
  19e0ec:	60                   	pusha
  19e0ed:	e8 00 00 00 00       	call   19e0f2 <road_init_templates_abi+0x6>
  19e0f2:	58                   	pop    eax
  19e0f3:	2d f2 e0 19 00       	sub    eax,0x19e0f2
  19e0f8:	fc                   	cld
  19e0f9:	50                   	push   eax
  19e0fa:	e8 65 00 00 00       	call   19e164 <road_init_car_templates>
  19e0ff:	83 c4 04             	add    esp,0x4
  19e102:	85 c0                	test   eax,eax
  19e104:	61                   	popa
  19e105:	0f 84 01 46 eb ff    	je     5270c <road_init_template_error>
  19e10b:	c3                   	ret

0019e10c <road_init_rally_abi>:
  19e10c:	60                   	pusha
  19e10d:	e8 00 00 00 00       	call   19e112 <road_init_rally_abi+0x6>
  19e112:	58                   	pop    eax
  19e113:	2d 12 e1 19 00       	sub    eax,0x19e112
  19e118:	fc                   	cld
  19e119:	50                   	push   eax
  19e11a:	e8 ea 00 00 00       	call   19e209 <road_init_rally_cars>
  19e11f:	83 c4 04             	add    esp,0x4
  19e122:	85 c0                	test   eax,eax
  19e124:	61                   	popa
  19e125:	0f 84 a4 67 e8 ff    	je     248cf <road_init_state_error>
  19e12b:	c3                   	ret

0019e12c <road_init_laps_abi>:
  19e12c:	60                   	pusha
  19e12d:	e8 00 00 00 00       	call   19e132 <road_init_laps_abi+0x6>
  19e132:	58                   	pop    eax
  19e133:	2d 32 e1 19 00       	sub    eax,0x19e132
  19e138:	fc                   	cld
  19e139:	50                   	push   eax
  19e13a:	e8 0d 02 00 00       	call   19e34c <road_init_lap_limit>
  19e13f:	83 c4 04             	add    esp,0x4
  19e142:	85 c0                	test   eax,eax
  19e144:	61                   	popa
  19e145:	0f 84 84 67 e8 ff    	je     248cf <road_init_state_error>
  19e14b:	c3                   	ret

0019e14c <road_init_grid_abi>:
  19e14c:	60                   	pusha
  19e14d:	e8 00 00 00 00       	call   19e152 <road_init_grid_abi+0x6>
  19e152:	58                   	pop    eax
  19e153:	2d 52 e1 19 00       	sub    eax,0x19e152
  19e158:	fc                   	cld
  19e159:	50                   	push   eax
  19e15a:	e8 3d 02 00 00       	call   19e39c <road_init_grid_distances>
  19e15f:	83 c4 04             	add    esp,0x4
  19e162:	61                   	popa
  19e163:	c3                   	ret

0019e164 <road_init_car_templates>:
  19e164:	55                   	push   ebp
  19e165:	89 e5                	mov    ebp,esp
  19e167:	57                   	push   edi
  19e168:	56                   	push   esi
  19e169:	53                   	push   ebx
  19e16a:	8b 7d 08             	mov    edi,DWORD PTR [ebp+0x8]
  19e16d:	31 c0                	xor    eax,eax
  19e16f:	89 87 6a 26 05 00    	mov    DWORD PTR [edi+0x5266a],eax
  19e175:	89 87 da 11 05 00    	mov    DWORD PTR [edi+0x511da],eax
  19e17b:	89 87 de 11 05 00    	mov    DWORD PTR [edi+0x511de],eax
  19e181:	89 87 e2 11 05 00    	mov    DWORD PTR [edi+0x511e2],eax
  19e187:	89 87 71 27 05 00    	mov    DWORD PTR [edi+0x52771],eax
  19e18d:	c7 87 6a 3d 02 00 ff 	mov    DWORD PTR [edi+0x23d6a],0xffffffff
  19e194:	ff ff ff
  19e197:	8d 9f 38 ec 04 00    	lea    ebx,[edi+0x4ec38]
  19e19d:	8d 87 98 f6 04 00    	lea    eax,[edi+0x4f698]
  19e1a3:	89 c6                	mov    esi,eax
  19e1a5:	31 c9                	xor    ecx,ecx
  19e1a7:	8a 14 0b             	mov    dl,BYTE PTR [ebx+ecx*1]
  19e1aa:	88 14 0e             	mov    BYTE PTR [esi+ecx*1],dl
  19e1ad:	41                   	inc    ecx
  19e1ae:	81 f9 48 01 00 00    	cmp    ecx,0x148
  19e1b4:	75 f1                	jne    19e1a7 <road_init_car_templates+0x43>
  19e1b6:	81 bb 48 01 00 00 6d 	cmp    DWORD PTR [ebx+0x148],0x6c656d
  19e1bd:	65 6c 00
  19e1c0:	75 40                	jne    19e202 <road_init_car_templates+0x9e>
  19e1c2:	81 c3 4c 01 00 00    	add    ebx,0x14c
  19e1c8:	81 c6 48 01 00 00    	add    esi,0x148
  19e1ce:	39 d8                	cmp    eax,ebx
  19e1d0:	75 d3                	jne    19e1a5 <road_init_car_templates+0x41>
  19e1d2:	8d 97 d8 00 05 00    	lea    edx,[edi+0x500d8]
  19e1d8:	39 c2                	cmp    edx,eax
  19e1da:	74 1f                	je     19e1fb <road_init_car_templates+0x97>
  19e1dc:	8b 48 54             	mov    ecx,DWORD PTR [eax+0x54]
  19e1df:	89 48 5c             	mov    DWORD PTR [eax+0x5c],ecx
  19e1e2:	8b 48 34             	mov    ecx,DWORD PTR [eax+0x34]
  19e1e5:	89 48 3c             	mov    DWORD PTR [eax+0x3c],ecx
  19e1e8:	8b 88 cc 00 00 00    	mov    ecx,DWORD PTR [eax+0xcc]
  19e1ee:	89 88 d0 00 00 00    	mov    DWORD PTR [eax+0xd0],ecx
  19e1f4:	05 48 01 00 00       	add    eax,0x148
  19e1f9:	eb dd                	jmp    19e1d8 <road_init_car_templates+0x74>
  19e1fb:	b8 01 00 00 00       	mov    eax,0x1
  19e200:	eb 02                	jmp    19e204 <road_init_car_templates+0xa0>
  19e202:	31 c0                	xor    eax,eax
  19e204:	5b                   	pop    ebx
  19e205:	5e                   	pop    esi
  19e206:	5f                   	pop    edi
  19e207:	5d                   	pop    ebp
  19e208:	c3                   	ret

0019e209 <road_init_rally_cars>:
  19e209:	55                   	push   ebp
  19e20a:	89 e5                	mov    ebp,esp
  19e20c:	57                   	push   edi
  19e20d:	56                   	push   esi
  19e20e:	53                   	push   ebx
  19e20f:	83 ec 18             	sub    esp,0x18
  19e212:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19e215:	ba 00 fa 0a 00       	mov    edx,0xafa00
  19e21a:	2b 90 55 01 00 00    	sub    edx,DWORD PTR [eax+0x155]
  19e220:	81 ba d3 00 00 00 78 	cmp    DWORD PTR [edx+0xd3],0x12345678
  19e227:	56 34 12
  19e22a:	74 07                	je     19e233 <road_init_rally_cars+0x2a>
  19e22c:	31 c0                	xor    eax,eax
  19e22e:	e9 11 01 00 00       	jmp    19e344 <road_init_rally_cars+0x13b>
  19e233:	8d b8 a4 c3 05 00    	lea    edi,[eax+0x5c3a4]
  19e239:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
  19e23c:	31 db                	xor    ebx,ebx
  19e23e:	89 5d f0             	mov    DWORD PTR [ebp-0x10],ebx
  19e241:	c7 45 dc 80 00 00 00 	mov    DWORD PTR [ebp-0x24],0x80
  19e248:	31 f6                	xor    esi,esi
  19e24a:	89 75 e0             	mov    DWORD PTR [ebp-0x20],esi
  19e24d:	6b 4d f0 18          	imul   ecx,DWORD PTR [ebp-0x10],0x18
  19e251:	8d 3c 0a             	lea    edi,[edx+ecx*1]
  19e254:	89 7d e8             	mov    DWORD PTR [ebp-0x18],edi
  19e257:	8b 37                	mov    esi,DWORD PTR [edi]
  19e259:	83 fe 07             	cmp    esi,0x7
  19e25c:	77 ce                	ja     19e22c <road_init_rally_cars+0x23>
  19e25e:	8b 7d e0             	mov    edi,DWORD PTR [ebp-0x20]
  19e261:	0f a3 f7             	bt     edi,esi
  19e264:	72 c6                	jb     19e22c <road_init_rally_cars+0x23>
  19e266:	bb 01 00 00 00       	mov    ebx,0x1
  19e26b:	89 f1                	mov    ecx,esi
  19e26d:	d3 e3                	shl    ebx,cl
  19e26f:	09 5d e0             	or     DWORD PTR [ebp-0x20],ebx
  19e272:	69 ce 48 01 00 00    	imul   ecx,esi,0x148
  19e278:	8d 8c 08 98 f6 04 00 	lea    ecx,[eax+ecx*1+0x4f698]
  19e27f:	8b 7d e8             	mov    edi,DWORD PTR [ebp-0x18]
  19e282:	8b 7f 04             	mov    edi,DWORD PTR [edi+0x4]
  19e285:	89 7d e4             	mov    DWORD PTR [ebp-0x1c],edi
  19e288:	8b 99 cc 00 00 00    	mov    ebx,DWORD PTR [ecx+0xcc]
  19e28e:	83 e3 fc             	and    ebx,0xfffffffc
  19e291:	83 e7 03             	and    edi,0x3
  19e294:	09 fb                	or     ebx,edi
  19e296:	89 99 cc 00 00 00    	mov    DWORD PTR [ecx+0xcc],ebx
  19e29c:	f6 45 e4 02          	test   BYTE PTR [ebp-0x1c],0x2
  19e2a0:	74 18                	je     19e2ba <road_init_rally_cars+0xb1>
  19e2a2:	0f b7 b9 b6 00 00 00 	movzx  edi,WORD PTR [ecx+0xb6]
  19e2a9:	89 fb                	mov    ebx,edi
  19e2ab:	89 b8 75 27 05 00    	mov    DWORD PTR [eax+0x52775],edi
  19e2b1:	83 c3 30             	add    ebx,0x30
  19e2b4:	88 98 0d 66 04 00    	mov    BYTE PTR [eax+0x4660d],bl
  19e2ba:	8b 5d e8             	mov    ebx,DWORD PTR [ebp-0x18]
  19e2bd:	8b 5b 08             	mov    ebx,DWORD PTR [ebx+0x8]
  19e2c0:	89 99 c8 00 00 00    	mov    DWORD PTR [ecx+0xc8],ebx
  19e2c6:	8b 7d dc             	mov    edi,DWORD PTR [ebp-0x24]
  19e2c9:	89 79 44             	mov    DWORD PTR [ecx+0x44],edi
  19e2cc:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
  19e2cf:	89 0f                	mov    DWORD PTR [edi],ecx
  19e2d1:	89 5f 04             	mov    DWORD PTR [edi+0x4],ebx
  19e2d4:	6b 4d f0 c0          	imul   ecx,DWORD PTR [ebp-0x10],0xffffffc0
  19e2d8:	81 c1 c0 01 00 00    	add    ecx,0x1c0
  19e2de:	89 8c b0 b8 27 05 00 	mov    DWORD PTR [eax+esi*4+0x527b8],ecx
  19e2e5:	f7 5d dc             	neg    DWORD PTR [ebp-0x24]
  19e2e8:	ff 45 f0             	inc    DWORD PTR [ebp-0x10]
  19e2eb:	83 45 ec 10          	add    DWORD PTR [ebp-0x14],0x10
  19e2ef:	83 7d f0 08          	cmp    DWORD PTR [ebp-0x10],0x8
  19e2f3:	0f 85 54 ff ff ff    	jne    19e24d <road_init_rally_cars+0x44>
  19e2f9:	31 c9                	xor    ecx,ecx
  19e2fb:	89 8a d3 00 00 00    	mov    DWORD PTR [edx+0xd3],ecx
  19e301:	8a 8a c0 00 00 00    	mov    cl,BYTE PTR [edx+0xc0]
  19e307:	88 88 ae 46 02 00    	mov    BYTE PTR [eax+0x246ae],cl
  19e30d:	8a 8a c1 00 00 00    	mov    cl,BYTE PTR [edx+0xc1]
  19e313:	88 88 af 46 02 00    	mov    BYTE PTR [eax+0x246af],cl
  19e319:	8a 8a c2 00 00 00    	mov    cl,BYTE PTR [edx+0xc2]
  19e31f:	88 88 b0 46 02 00    	mov    BYTE PTR [eax+0x246b0],cl
  19e325:	8b 8a c3 00 00 00    	mov    ecx,DWORD PTR [edx+0xc3]
  19e32b:	89 88 9c 49 02 00    	mov    DWORD PTR [eax+0x2499c],ecx
  19e331:	8b 92 cf 00 00 00    	mov    edx,DWORD PTR [edx+0xcf]
  19e337:	f7 d2                	not    edx
  19e339:	88 90 c0 ca 05 00    	mov    BYTE PTR [eax+0x5cac0],dl
  19e33f:	b8 01 00 00 00       	mov    eax,0x1
  19e344:	83 c4 18             	add    esp,0x18
  19e347:	5b                   	pop    ebx
  19e348:	5e                   	pop    esi
  19e349:	5f                   	pop    edi
  19e34a:	5d                   	pop    ebp
  19e34b:	c3                   	ret

0019e34c <road_init_lap_limit>:
  19e34c:	55                   	push   ebp
  19e34d:	89 e5                	mov    ebp,esp
  19e34f:	53                   	push   ebx
  19e350:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
  19e353:	8b 82 da 93 05 00    	mov    eax,DWORD PTR [edx+0x593da]
  19e359:	f7 d0                	not    eax
  19e35b:	f6 c4 fc             	test   ah,0xfc
  19e35e:	75 37                	jne    19e397 <road_init_lap_limit+0x4b>
  19e360:	0f b6 c8             	movzx  ecx,al
  19e363:	83 f9 04             	cmp    ecx,0x4
  19e366:	77 2f                	ja     19e397 <road_init_lap_limit+0x4b>
  19e368:	0f b6 c4             	movzx  eax,ah
  19e36b:	bb 29 cb 05 00       	mov    ebx,0x5cb29
  19e370:	80 ba c0 ca 05 00 00 	cmp    BYTE PTR [edx+0x5cac0],0x0
  19e377:	74 05                	je     19e37e <road_init_lap_limit+0x32>
  19e379:	bb 15 cb 05 00       	mov    ebx,0x5cb15
  19e37e:	8d 04 80             	lea    eax,[eax+eax*4]
  19e381:	01 d0                	add    eax,edx
  19e383:	01 d8                	add    eax,ebx
  19e385:	0f b6 04 08          	movzx  eax,BYTE PTR [eax+ecx*1]
  19e389:	66 89 82 4e 95 05 00 	mov    WORD PTR [edx+0x5954e],ax
  19e390:	b8 01 00 00 00       	mov    eax,0x1
  19e395:	eb 02                	jmp    19e399 <road_init_lap_limit+0x4d>
  19e397:	31 c0                	xor    eax,eax
  19e399:	5b                   	pop    ebx
  19e39a:	5d                   	pop    ebp
  19e39b:	c3                   	ret

0019e39c <road_init_grid_distances>:
  19e39c:	55                   	push   ebp
  19e39d:	89 e5                	mov    ebp,esp
  19e39f:	56                   	push   esi
  19e3a0:	53                   	push   ebx
  19e3a1:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19e3a4:	8b 91 fa 84 06 00    	mov    edx,DWORD PTR [ecx+0x684fa]
  19e3aa:	c1 e2 06             	shl    edx,0x6
  19e3ad:	81 ea e8 03 00 00    	sub    edx,0x3e8
  19e3b3:	31 c0                	xor    eax,eax
  19e3b5:	69 d8 48 01 00 00    	imul   ebx,eax,0x148
  19e3bb:	8b b4 81 b8 27 05 00 	mov    esi,DWORD PTR [ecx+eax*4+0x527b8]
  19e3c2:	01 d6                	add    esi,edx
  19e3c4:	89 b4 19 bc f6 04 00 	mov    DWORD PTR [ecx+ebx*1+0x4f6bc],esi
  19e3cb:	40                   	inc    eax
  19e3cc:	83 f8 08             	cmp    eax,0x8
  19e3cf:	75 e4                	jne    19e3b5 <road_init_grid_distances+0x19>
  19e3d1:	5b                   	pop    ebx
  19e3d2:	5e                   	pop    esi
  19e3d3:	5d                   	pop    ebp
  19e3d4:	c3                   	ret
