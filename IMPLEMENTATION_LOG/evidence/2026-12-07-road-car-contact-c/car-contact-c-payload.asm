
build/road/phase-1-3-9/car-contact-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019afc9 <road_car_contact_abi>:
  19afc9:	60                   	pusha
  19afca:	e8 00 00 00 00       	call   19afcf <road_car_contact_abi+0x6>
  19afcf:	58                   	pop    eax
  19afd0:	2d cf af 19 00       	sub    eax,0x19afcf
  19afd5:	50                   	push   eax
  19afd6:	56                   	push   esi
  19afd7:	e8 1c 00 00 00       	call   19aff8 <road_car_contact_detect>
  19afdc:	83 c4 08             	add    esp,0x8
  19afdf:	61                   	popa
  19afe0:	81 c6 40 0a 00 00    	add    esi,0xa40
  19afe6:	b9 00 00 00 00       	mov    ecx,0x0
  19afeb:	c3                   	ret

0019afec <road_car_contact_effect>:
  19afec:	56                   	push   esi
  19afed:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  19aff1:	e8 8b 8c e8 ff       	call   23c81 <road_le_car_contact_effect>
  19aff6:	5e                   	pop    esi
  19aff7:	c3                   	ret

0019aff8 <road_car_contact_detect>:
  19aff8:	55                   	push   ebp
  19aff9:	89 e5                	mov    ebp,esp
  19affb:	57                   	push   edi
  19affc:	56                   	push   esi
  19affd:	53                   	push   ebx
  19affe:	83 ec 24             	sub    esp,0x24
  19b001:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  19b004:	8b 87 f6 84 06 00    	mov    eax,DWORD PTR [edi+0x684f6]
  19b00a:	2d fe 84 06 00       	sub    eax,0x684fe
  19b00f:	29 f8                	sub    eax,edi
  19b011:	b9 0e 00 00 00       	mov    ecx,0xe
  19b016:	99                   	cdq
  19b017:	f7 f9                	idiv   ecx
  19b019:	c1 e0 06             	shl    eax,0x6
  19b01c:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19b01f:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19b022:	31 c0                	xor    eax,eax
  19b024:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19b027:	8b 83 d0 00 00 00    	mov    eax,DWORD PTR [ebx+0xd0]
  19b02d:	25 00 00 80 00       	and    eax,0x800000
  19b032:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19b035:	0f 85 63 02 00 00    	jne    19b29e <road_car_contact_detect+0x2a6>
  19b03b:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19b03e:	8d 70 24             	lea    esi,[eax+0x24]
  19b041:	8b 4d e0             	mov    ecx,DWORD PTR [ebp-0x20]
  19b044:	39 4d dc             	cmp    DWORD PTR [ebp-0x24],ecx
  19b047:	0f 84 3e 02 00 00    	je     19b28b <road_car_contact_detect+0x293>
  19b04d:	f6 86 ae 00 00 00 80 	test   BYTE PTR [esi+0xae],0x80
  19b054:	0f 85 31 02 00 00    	jne    19b28b <road_car_contact_detect+0x293>
  19b05a:	8b 43 24             	mov    eax,DWORD PTR [ebx+0x24]
  19b05d:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19b060:	8b 06                	mov    eax,DWORD PTR [esi]
  19b062:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19b065:	8b 45 d8             	mov    eax,DWORD PTR [ebp-0x28]
  19b068:	2d 00 0a 00 00       	sub    eax,0xa00
  19b06d:	3b 45 f0             	cmp    eax,DWORD PTR [ebp-0x10]
  19b070:	7d 11                	jge    19b083 <road_car_contact_detect+0x8b>
  19b072:	81 7d ec ff 09 00 00 	cmp    DWORD PTR [ebp-0x14],0x9ff
  19b079:	7f 24                	jg     19b09f <road_car_contact_detect+0xa7>
  19b07b:	8b 4d d8             	mov    ecx,DWORD PTR [ebp-0x28]
  19b07e:	01 4d ec             	add    DWORD PTR [ebp-0x14],ecx
  19b081:	eb 1c                	jmp    19b09f <road_car_contact_detect+0xa7>
  19b083:	81 7d f0 ff 09 00 00 	cmp    DWORD PTR [ebp-0x10],0x9ff
  19b08a:	0f 9e c2             	setle  dl
  19b08d:	39 45 ec             	cmp    DWORD PTR [ebp-0x14],eax
  19b090:	0f 9f c0             	setg   al
  19b093:	0f b6 c0             	movzx  eax,al
  19b096:	21 d0                	and    eax,edx
  19b098:	0f af 45 d8          	imul   eax,DWORD PTR [ebp-0x28]
  19b09c:	01 45 f0             	add    DWORD PTR [ebp-0x10],eax
  19b09f:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19b0a2:	89 87 66 d2 04 00    	mov    DWORD PTR [edi+0x4d266],eax
  19b0a8:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19b0ab:	89 87 6a d2 04 00    	mov    DWORD PTR [edi+0x4d26a],eax
  19b0b1:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19b0b4:	83 c0 14             	add    eax,0x14
  19b0b7:	8b 4d ec             	mov    ecx,DWORD PTR [ebp-0x14]
  19b0ba:	39 c8                	cmp    eax,ecx
  19b0bc:	0f 8e 95 01 00 00    	jle    19b257 <road_car_contact_detect+0x25f>
  19b0c2:	8d 41 14             	lea    eax,[ecx+0x14]
  19b0c5:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19b0c8:	39 c8                	cmp    eax,ecx
  19b0ca:	0f 8e 87 01 00 00    	jle    19b257 <road_car_contact_detect+0x25f>
  19b0d0:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
  19b0d3:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19b0d6:	8b 46 20             	mov    eax,DWORD PTR [esi+0x20]
  19b0d9:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19b0dc:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19b0e2:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19b0e5:	83 e0 02             	and    eax,0x2
  19b0e8:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19b0eb:	74 10                	je     19b0fd <road_car_contact_detect+0x105>
  19b0ed:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19b0f0:	29 c8                	sub    eax,ecx
  19b0f2:	0f bf 84 47 28 12 03 	movsx  eax,WORD PTR [edi+eax*2+0x31228]
  19b0f9:	00 
  19b0fa:	01 45 e8             	add    DWORD PTR [ebp-0x18],eax
  19b0fd:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19b100:	89 87 6e d2 04 00    	mov    DWORD PTR [edi+0x4d26e],eax
  19b106:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19b109:	89 87 72 d2 04 00    	mov    DWORD PTR [edi+0x4d272],eax
  19b10f:	8d 50 29             	lea    edx,[eax+0x29]
  19b112:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19b115:	83 e8 29             	sub    eax,0x29
  19b118:	39 c2                	cmp    edx,eax
  19b11a:	0f 8c 37 01 00 00    	jl     19b257 <road_car_contact_detect+0x25f>
  19b120:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19b123:	8d 50 29             	lea    edx,[eax+0x29]
  19b126:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19b129:	83 e8 29             	sub    eax,0x29
  19b12c:	39 c2                	cmp    edx,eax
  19b12e:	0f 8c 23 01 00 00    	jl     19b257 <road_car_contact_detect+0x25f>
  19b134:	8b 53 78             	mov    edx,DWORD PTR [ebx+0x78]
  19b137:	03 53 60             	add    edx,DWORD PTR [ebx+0x60]
  19b13a:	8b 43 7c             	mov    eax,DWORD PTR [ebx+0x7c]
  19b13d:	29 d0                	sub    eax,edx
  19b13f:	c1 f8 10             	sar    eax,0x10
  19b142:	8b 4e 54             	mov    ecx,DWORD PTR [esi+0x54]
  19b145:	03 4e 3c             	add    ecx,DWORD PTR [esi+0x3c]
  19b148:	8b 56 58             	mov    edx,DWORD PTR [esi+0x58]
  19b14b:	29 ca                	sub    edx,ecx
  19b14d:	c1 fa 10             	sar    edx,0x10
  19b150:	8d 4a d2             	lea    ecx,[edx-0x2e]
  19b153:	39 c1                	cmp    ecx,eax
  19b155:	0f 8f fc 00 00 00    	jg     19b257 <road_car_contact_detect+0x25f>
  19b15b:	83 e8 2e             	sub    eax,0x2e
  19b15e:	39 d0                	cmp    eax,edx
  19b160:	0f 8f f1 00 00 00    	jg     19b257 <road_car_contact_detect+0x25f>
  19b166:	8b 4d d4             	mov    ecx,DWORD PTR [ebp-0x2c]
  19b169:	80 cd 40             	or     ch,0x40
  19b16c:	89 8b cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],ecx
  19b172:	83 7d d0 00          	cmp    DWORD PTR [ebp-0x30],0x0
  19b176:	74 3b                	je     19b1b3 <road_car_contact_detect+0x1bb>
  19b178:	83 7b 2c 00          	cmp    DWORD PTR [ebx+0x2c],0x0
  19b17c:	74 35                	je     19b1b3 <road_car_contact_detect+0x1bb>
  19b17e:	01 d0                	add    eax,edx
  19b180:	d1 f8                	sar    eax,1
  19b182:	03 87 f8 0f 03 00    	add    eax,DWORD PTR [edi+0x30ff8]
  19b188:	89 87 1c 48 06 00    	mov    DWORD PTR [edi+0x6481c],eax
  19b18e:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19b191:	03 45 e8             	add    eax,DWORD PTR [ebp-0x18]
  19b194:	d1 f8                	sar    eax,1
  19b196:	03 87 f4 0f 03 00    	add    eax,DWORD PTR [edi+0x30ff4]
  19b19c:	89 87 18 48 06 00    	mov    DWORD PTR [edi+0x64818],eax
  19b1a2:	83 bf 14 48 06 00 ff 	cmp    DWORD PTR [edi+0x64814],0xffffffff
  19b1a9:	75 08                	jne    19b1b3 <road_car_contact_detect+0x1bb>
  19b1ab:	31 c0                	xor    eax,eax
  19b1ad:	89 87 14 48 06 00    	mov    DWORD PTR [edi+0x64814],eax
  19b1b3:	53                   	push   ebx
  19b1b4:	e8 33 fe ff ff       	call   19afec <road_car_contact_effect>
  19b1b9:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19b1bf:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19b1c2:	58                   	pop    eax
  19b1c3:	ba 00 00 20 00       	mov    edx,0x200000
  19b1c8:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19b1cb:	39 45 e4             	cmp    DWORD PTR [ebp-0x1c],eax
  19b1ce:	7e 05                	jle    19b1d5 <road_car_contact_detect+0x1dd>
  19b1d0:	ba 00 00 40 00       	mov    edx,0x400000
  19b1d5:	8b 45 d4             	mov    eax,DWORD PTR [ebp-0x2c]
  19b1d8:	09 d0                	or     eax,edx
  19b1da:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19b1e0:	8b 8e f8 00 00 00    	mov    ecx,DWORD PTR [esi+0xf8]
  19b1e6:	66 85 c9             	test   cx,cx
  19b1e9:	7e 0a                	jle    19b1f5 <road_car_contact_detect+0x1fd>
  19b1eb:	c7 83 00 01 00 00 00 	mov    DWORD PTR [ebx+0x100],0x80000
  19b1f2:	00 08 00 
  19b1f5:	66 83 bb 1c 01 00 00 	cmp    WORD PTR [ebx+0x11c],0x0
  19b1fc:	00 
  19b1fd:	7f 58                	jg     19b257 <road_car_contact_detect+0x25f>
  19b1ff:	8b 43 2c             	mov    eax,DWORD PTR [ebx+0x2c]
  19b202:	2b 43 40             	sub    eax,DWORD PTR [ebx+0x40]
  19b205:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19b208:	8b 56 08             	mov    edx,DWORD PTR [esi+0x8]
  19b20b:	2b 56 1c             	sub    edx,DWORD PTR [esi+0x1c]
  19b20e:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19b211:	39 45 ec             	cmp    DWORD PTR [ebp-0x14],eax
  19b214:	7f 1c                	jg     19b232 <road_car_contact_detect+0x23a>
  19b216:	66 85 c9             	test   cx,cx
  19b219:	7e 09                	jle    19b224 <road_car_contact_detect+0x22c>
  19b21b:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19b21e:	d1 e8                	shr    eax,1
  19b220:	89 c2                	mov    edx,eax
  19b222:	eb 06                	jmp    19b22a <road_car_contact_detect+0x232>
  19b224:	c1 ea 02             	shr    edx,0x2
  19b227:	03 55 e8             	add    edx,DWORD PTR [ebp-0x18]
  19b22a:	89 93 04 01 00 00    	mov    DWORD PTR [ebx+0x104],edx
  19b230:	eb 25                	jmp    19b257 <road_car_contact_detect+0x25f>
  19b232:	66 85 c9             	test   cx,cx
  19b235:	7e 0a                	jle    19b241 <road_car_contact_detect+0x249>
  19b237:	31 c9                	xor    ecx,ecx
  19b239:	89 8b 04 01 00 00    	mov    DWORD PTR [ebx+0x104],ecx
  19b23f:	eb 16                	jmp    19b257 <road_car_contact_detect+0x25f>
  19b241:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19b244:	39 d0                	cmp    eax,edx
  19b246:	7e 02                	jle    19b24a <road_car_contact_detect+0x252>
  19b248:	89 d0                	mov    eax,edx
  19b24a:	89 c2                	mov    edx,eax
  19b24c:	c1 fa 02             	sar    edx,0x2
  19b24f:	29 d0                	sub    eax,edx
  19b251:	89 83 04 01 00 00    	mov    DWORD PTR [ebx+0x104],eax
  19b257:	83 bb 00 01 00 00 00 	cmp    DWORD PTR [ebx+0x100],0x0
  19b25e:	75 2b                	jne    19b28b <road_car_contact_detect+0x293>
  19b260:	31 c0                	xor    eax,eax
  19b262:	89 83 8c 00 00 00    	mov    DWORD PTR [ebx+0x8c],eax
  19b268:	89 83 90 00 00 00    	mov    DWORD PTR [ebx+0x90],eax
  19b26e:	89 83 94 00 00 00    	mov    DWORD PTR [ebx+0x94],eax
  19b274:	89 43 40             	mov    DWORD PTR [ebx+0x40],eax
  19b277:	89 83 08 01 00 00    	mov    DWORD PTR [ebx+0x108],eax
  19b27d:	66 c7 83 98 00 00 00 	mov    WORD PTR [ebx+0x98],0x0
  19b284:	00 00 
  19b286:	31 d2                	xor    edx,edx
  19b288:	89 53 74             	mov    DWORD PTR [ebx+0x74],edx
  19b28b:	ff 45 e0             	inc    DWORD PTR [ebp-0x20]
  19b28e:	81 c6 48 01 00 00    	add    esi,0x148
  19b294:	83 7d e0 08          	cmp    DWORD PTR [ebp-0x20],0x8
  19b298:	0f 85 a3 fd ff ff    	jne    19b041 <road_car_contact_detect+0x49>
  19b29e:	ff 45 dc             	inc    DWORD PTR [ebp-0x24]
  19b2a1:	81 c3 48 01 00 00    	add    ebx,0x148
  19b2a7:	83 7d dc 08          	cmp    DWORD PTR [ebp-0x24],0x8
  19b2ab:	0f 85 76 fd ff ff    	jne    19b027 <road_car_contact_detect+0x2f>
  19b2b1:	8d 65 f4             	lea    esp,[ebp-0xc]
  19b2b4:	5b                   	pop    ebx
  19b2b5:	5e                   	pop    esi
  19b2b6:	5f                   	pop    edi
  19b2b7:	5d                   	pop    ebp
  19b2b8:	c3                   	ret
