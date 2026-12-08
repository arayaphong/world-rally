
build/road/phase-1-3-9/render-scene-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019eea8 <road_hud_minimap_abi>:
  19eea8:	60                   	pusha
  19eea9:	fc                   	cld
  19eeaa:	89 e1                	mov    ecx,esp
  19eeac:	e8 00 00 00 00       	call   19eeb1 <road_hud_minimap_abi+0x9>
  19eeb1:	58                   	pop    eax
  19eeb2:	2d b1 ee 19 00       	sub    eax,0x19eeb1
  19eeb7:	51                   	push   ecx
  19eeb8:	50                   	push   eax
  19eeb9:	e8 20 00 00 00       	call   19eede <road_hud_draw_minimap>
  19eebe:	83 c4 08             	add    esp,0x8
  19eec1:	61                   	popa
  19eec2:	c3                   	ret

0019eec3 <road_hud_notices_abi>:
  19eec3:	60                   	pusha
  19eec4:	fc                   	cld
  19eec5:	89 e1                	mov    ecx,esp
  19eec7:	e8 00 00 00 00       	call   19eecc <road_hud_notices_abi+0x9>
  19eecc:	58                   	pop    eax
  19eecd:	2d cc ee 19 00       	sub    eax,0x19eecc
  19eed2:	51                   	push   ecx
  19eed3:	50                   	push   eax
  19eed4:	e8 4c 01 00 00       	call   19f025 <road_hud_draw_notices>
  19eed9:	83 c4 08             	add    esp,0x8
  19eedc:	61                   	popa
  19eedd:	c3                   	ret

0019eede <road_hud_draw_minimap>:
  19eede:	55                   	push   ebp
  19eedf:	89 e5                	mov    ebp,esp
  19eee1:	57                   	push   edi
  19eee2:	56                   	push   esi
  19eee3:	53                   	push   ebx
  19eee4:	83 ec 10             	sub    esp,0x10
  19eee7:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19eeea:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19eeed:	8b 83 d8 84 06 00    	mov    eax,DWORD PTR [ebx+0x684d8]
  19eef3:	0f b7 00             	movzx  eax,WORD PTR [eax]
  19eef6:	c1 e0 02             	shl    eax,0x2
  19eef9:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19eefc:	89 83 b8 a0 04 00    	mov    DWORD PTR [ebx+0x4a0b8],eax
  19ef02:	8b 83 65 06 00 00    	mov    eax,DWORD PTR [ebx+0x665]
  19ef08:	05 e0 4b 00 00       	add    eax,0x4be0
  19ef0d:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19ef10:	8d 83 26 a3 04 00    	lea    eax,[ebx+0x4a326]
  19ef16:	68 e0 00 00 00       	push   0xe0
  19ef1b:	ff 75 ec             	push   DWORD PTR [ebp-0x14]
  19ef1e:	8b 93 22 a3 04 00    	mov    edx,DWORD PTR [ebx+0x4a322]
  19ef24:	01 c2                	add    edx,eax
  19ef26:	52                   	push   edx
  19ef27:	03 83 1e a3 04 00    	add    eax,DWORD PTR [ebx+0x4a31e]
  19ef2d:	50                   	push   eax
  19ef2e:	56                   	push   esi
  19ef2f:	e8 4e fb ff ff       	call   19ea82 <road_scene_copy_outline>
  19ef34:	8d 83 0e a3 04 00    	lea    eax,[ebx+0x4a30e]
  19ef3a:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19ef3d:	83 c4 14             	add    esp,0x14
  19ef40:	31 ff                	xor    edi,edi
  19ef42:	8b 84 3b bc f6 04 00 	mov    eax,DWORD PTR [ebx+edi*1+0x4f6bc]
  19ef49:	b9 40 00 00 00       	mov    ecx,0x40
  19ef4e:	99                   	cdq
  19ef4f:	f7 f9                	idiv   ecx
  19ef51:	01 c0                	add    eax,eax
  19ef53:	8d 94 03 1e b5 04 00 	lea    edx,[ebx+eax*1+0x4b51e]
  19ef5a:	0f b6 42 01          	movzx  eax,BYTE PTR [edx+0x1]
  19ef5e:	69 c0 40 01 00 00    	imul   eax,eax,0x140
  19ef64:	0f b6 12             	movzx  edx,BYTE PTR [edx]
  19ef67:	01 d0                	add    eax,edx
  19ef69:	03 45 ec             	add    eax,DWORD PTR [ebp-0x14]
  19ef6c:	8b 8c 3b 64 f7 04 00 	mov    ecx,DWORD PTR [ebx+edi*1+0x4f764]
  19ef73:	89 4e 1c             	mov    DWORD PTR [esi+0x1c],ecx
  19ef76:	8d 93 28 46 01 00    	lea    edx,[ebx+0x14628]
  19ef7c:	80 e1 01             	and    cl,0x1
  19ef7f:	74 05                	je     19ef86 <road_hud_draw_minimap+0xa8>
  19ef81:	89 46 08             	mov    DWORD PTR [esi+0x8],eax
  19ef84:	eb 30                	jmp    19efb6 <road_hud_draw_minimap+0xd8>
  19ef86:	89 93 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],edx
  19ef8c:	89 55 e4             	mov    DWORD PTR [ebp-0x1c],edx
  19ef8f:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19ef96:	00 00 00
  19ef99:	c7 83 91 43 01 00 63 	mov    DWORD PTR [ebx+0x14391],0x63
  19efa0:	00 00 00
  19efa3:	2d 82 02 00 00       	sub    eax,0x282
  19efa8:	50                   	push   eax
  19efa9:	ff 75 e8             	push   DWORD PTR [ebp-0x18]
  19efac:	e8 7a f9 ff ff       	call   19e92b <road_scene_text>
  19efb1:	58                   	pop    eax
  19efb2:	5a                   	pop    edx
  19efb3:	8b 55 e4             	mov    edx,DWORD PTR [ebp-0x1c]
  19efb6:	83 45 e8 02          	add    DWORD PTR [ebp-0x18],0x2
  19efba:	81 c7 48 01 00 00    	add    edi,0x148
  19efc0:	81 ff 40 0a 00 00    	cmp    edi,0xa40
  19efc6:	0f 85 76 ff ff ff    	jne    19ef42 <road_hud_draw_minimap+0x64>
  19efcc:	8b 7e 08             	mov    edi,DWORD PTR [esi+0x8]
  19efcf:	89 93 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],edx
  19efd5:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19efdc:	00 00 00
  19efdf:	c7 83 91 43 01 00 63 	mov    DWORD PTR [ebx+0x14391],0x63
  19efe6:	00 00 00
  19efe9:	81 ef 82 02 00 00    	sub    edi,0x282
  19efef:	57                   	push   edi
  19eff0:	8d 83 0c a3 04 00    	lea    eax,[ebx+0x4a30c]
  19eff6:	50                   	push   eax
  19eff7:	e8 2f f9 ff ff       	call   19e92b <road_scene_text>
  19effc:	89 3e                	mov    DWORD PTR [esi],edi
  19effe:	8d 83 d8 00 05 00    	lea    eax,[ebx+0x500d8]
  19f004:	89 46 04             	mov    DWORD PTR [esi+0x4],eax
  19f007:	81 c3 1e a3 04 00    	add    ebx,0x4a31e
  19f00d:	89 5e 10             	mov    DWORD PTR [esi+0x10],ebx
  19f010:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19f013:	89 46 14             	mov    DWORD PTR [esi+0x14],eax
  19f016:	31 c0                	xor    eax,eax
  19f018:	89 46 18             	mov    DWORD PTR [esi+0x18],eax
  19f01b:	5a                   	pop    edx
  19f01c:	59                   	pop    ecx
  19f01d:	8d 65 f4             	lea    esp,[ebp-0xc]
  19f020:	5b                   	pop    ebx
  19f021:	5e                   	pop    esi
  19f022:	5f                   	pop    edi
  19f023:	5d                   	pop    ebp
  19f024:	c3                   	ret

0019f025 <road_hud_draw_notices>:
  19f025:	55                   	push   ebp
  19f026:	89 e5                	mov    ebp,esp
  19f028:	57                   	push   edi
  19f029:	56                   	push   esi
  19f02a:	53                   	push   ebx
  19f02b:	83 ec 0c             	sub    esp,0xc
  19f02e:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19f031:	8d bb 8d a1 04 00    	lea    edi,[ebx+0x4a18d]
  19f037:	8b 83 89 a1 04 00    	mov    eax,DWORD PTR [ebx+0x4a189]
  19f03d:	29 f8                	sub    eax,edi
  19f03f:	c1 e8 02             	shr    eax,0x2
  19f042:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19f045:	31 f6                	xor    esi,esi
  19f047:	3b 75 f0             	cmp    esi,DWORD PTR [ebp-0x10]
  19f04a:	0f 84 bd 00 00 00    	je     19f10d <road_hud_draw_notices+0xe8>
  19f050:	8b 94 b3 8d a1 04 00 	mov    edx,DWORD PTR [ebx+esi*4+0x4a18d]
  19f057:	66 8b 02             	mov    ax,WORD PTR [edx]
  19f05a:	66 83 f8 01          	cmp    ax,0x1
  19f05e:	74 2d                	je     19f08d <road_hud_draw_notices+0x68>
  19f060:	66 83 f8 02          	cmp    ax,0x2
  19f064:	74 49                	je     19f0af <road_hud_draw_notices+0x8a>
  19f066:	66 85 c0             	test   ax,ax
  19f069:	75 64                	jne    19f0cf <road_hud_draw_notices+0xaa>
  19f06b:	8d 83 bc 74 01 00    	lea    eax,[ebx+0x174bc]
  19f071:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19f077:	c7 83 8d 43 01 00 10 	mov    DWORD PTR [ebx+0x1438d],0x10
  19f07e:	00 00 00
  19f081:	c7 83 91 43 01 00 2b 	mov    DWORD PTR [ebx+0x14391],0x2b
  19f088:	00 00 00
  19f08b:	eb 42                	jmp    19f0cf <road_hud_draw_notices+0xaa>
  19f08d:	8d 83 28 46 01 00    	lea    eax,[ebx+0x14628]
  19f093:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19f099:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19f0a0:	00 00 00
  19f0a3:	c7 83 91 43 01 00 63 	mov    DWORD PTR [ebx+0x14391],0x63
  19f0aa:	00 00 00
  19f0ad:	eb 20                	jmp    19f0cf <road_hud_draw_notices+0xaa>
  19f0af:	8d 83 38 b9 01 00    	lea    eax,[ebx+0x1b938]
  19f0b5:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19f0bb:	c7 83 8d 43 01 00 20 	mov    DWORD PTR [ebx+0x1438d],0x20
  19f0c2:	00 00 00
  19f0c5:	c7 83 91 43 01 00 16 	mov    DWORD PTR [ebx+0x14391],0x16
  19f0cc:	00 00 00
  19f0cf:	0f b7 42 04          	movzx  eax,WORD PTR [edx+0x4]
  19f0d3:	69 c0 40 01 00 00    	imul   eax,eax,0x140
  19f0d9:	0f b7 4a 02          	movzx  ecx,WORD PTR [edx+0x2]
  19f0dd:	01 c8                	add    eax,ecx
  19f0df:	03 83 65 06 00 00    	add    eax,DWORD PTR [ebx+0x665]
  19f0e5:	83 c2 06             	add    edx,0x6
  19f0e8:	50                   	push   eax
  19f0e9:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19f0ec:	52                   	push   edx
  19f0ed:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
  19f0f0:	e8 36 f8 ff ff       	call   19e92b <road_scene_text>
  19f0f5:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19f0f8:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19f0fb:	89 50 1c             	mov    DWORD PTR [eax+0x1c],edx
  19f0fe:	89 c1                	mov    ecx,eax
  19f100:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19f103:	89 01                	mov    DWORD PTR [ecx],eax
  19f105:	46                   	inc    esi
  19f106:	5a                   	pop    edx
  19f107:	59                   	pop    ecx
  19f108:	e9 3a ff ff ff       	jmp    19f047 <road_hud_draw_notices+0x22>
  19f10d:	8d 04 b7             	lea    eax,[edi+esi*4]
  19f110:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19f113:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
  19f116:	31 c0                	xor    eax,eax
  19f118:	89 41 18             	mov    DWORD PTR [ecx+0x18],eax
  19f11b:	89 bb 89 a1 04 00    	mov    DWORD PTR [ebx+0x4a189],edi
  19f121:	8d 65 f4             	lea    esp,[ebp-0xc]
  19f124:	5b                   	pop    ebx
  19f125:	5e                   	pop    esi
  19f126:	5f                   	pop    edi
  19f127:	5d                   	pop    ebp
  19f128:	c3                   	ret
