
build/road/phase-1-3-9/track-tables-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019dc6c <road_track_rows_abi>:
  19dc6c:	60                   	pusha
  19dc6d:	e8 00 00 00 00       	call   19dc72 <road_track_rows_abi+0x6>
  19dc72:	58                   	pop    eax
  19dc73:	2d 72 dc 19 00       	sub    eax,0x19dc72
  19dc78:	50                   	push   eax
  19dc79:	e8 b0 00 00 00       	call   19dd2e <road_track_map_rows>
  19dc7e:	83 c4 04             	add    esp,0x4
  19dc81:	85 c0                	test   eax,eax
  19dc83:	61                   	popa
  19dc84:	0f 84 1b a5 ec ff    	je     681a5 <road_track_map_format_error>
  19dc8a:	c3                   	ret

0019dc8b <road_track_groups_abi>:
  19dc8b:	60                   	pusha
  19dc8c:	e8 00 00 00 00       	call   19dc91 <road_track_groups_abi+0x6>
  19dc91:	58                   	pop    eax
  19dc92:	2d 91 dc 19 00       	sub    eax,0x19dc91
  19dc97:	50                   	push   eax
  19dc98:	e8 29 01 00 00       	call   19ddc6 <road_track_object_groups>
  19dc9d:	83 c4 04             	add    esp,0x4
  19dca0:	85 c0                	test   eax,eax
  19dca2:	61                   	popa
  19dca3:	0f 84 b0 9d ec ff    	je     67a59 <road_track_groups_error>
  19dca9:	c3                   	ret

0019dcaa <road_track_moving_abi>:
  19dcaa:	60                   	pusha
  19dcab:	e8 00 00 00 00       	call   19dcb0 <road_track_moving_abi+0x6>
  19dcb0:	58                   	pop    eax
  19dcb1:	2d b0 dc 19 00       	sub    eax,0x19dcb0
  19dcb6:	50                   	push   eax
  19dcb7:	e8 76 01 00 00       	call   19de32 <road_track_initial_moving>
  19dcbc:	83 c4 04             	add    esp,0x4
  19dcbf:	85 c0                	test   eax,eax
  19dcc1:	61                   	popa
  19dcc2:	0f 84 d7 b6 eb ff    	je     5939f <road_track_moving_error>
  19dcc8:	c3                   	ret

0019dcc9 <road_track_triggers_abi>:
  19dcc9:	60                   	pusha
  19dcca:	e8 00 00 00 00       	call   19dccf <road_track_triggers_abi+0x6>
  19dccf:	58                   	pop    eax
  19dcd0:	2d cf dc 19 00       	sub    eax,0x19dccf
  19dcd5:	50                   	push   eax
  19dcd6:	e8 81 02 00 00       	call   19df5c <road_track_initial_triggers>
  19dcdb:	83 c4 04             	add    esp,0x4
  19dcde:	61                   	popa
  19dcdf:	c3                   	ret

0019dce0 <road_track_oscillators_abi>:
  19dce0:	60                   	pusha
  19dce1:	e8 00 00 00 00       	call   19dce6 <road_track_oscillators_abi+0x6>
  19dce6:	58                   	pop    eax
  19dce7:	2d e6 dc 19 00       	sub    eax,0x19dce6
  19dcec:	50                   	push   eax
  19dced:	e8 43 03 00 00       	call   19e035 <road_track_initial_oscillators>
  19dcf2:	83 c4 04             	add    esp,0x4
  19dcf5:	61                   	popa
  19dcf6:	c3                   	ret

0019dcf7 <road_track_elevation_abi>:
  19dcf7:	60                   	pusha
  19dcf8:	e8 00 00 00 00       	call   19dcfd <road_track_elevation_abi+0x6>
  19dcfd:	58                   	pop    eax
  19dcfe:	2d fd dc 19 00       	sub    eax,0x19dcfd
  19dd03:	50                   	push   eax
  19dd04:	e8 9d 03 00 00       	call   19e0a6 <road_track_raise_scenery>
  19dd09:	83 c4 04             	add    esp,0x4
  19dd0c:	61                   	popa
  19dd0d:	c3                   	ret

0019dd0e <object_type.isra.0>:
  19dd0e:	66 81 fa ff 0f       	cmp    dx,0xfff
  19dd13:	77 16                	ja     19dd2b <object_type.isra.0+0x1d>
  19dd15:	0f b7 d2             	movzx  edx,dx
  19dd18:	6b d2 24             	imul   edx,edx,0x24
  19dd1b:	66 8b 84 10 ee bc 04 	mov    ax,WORD PTR [eax+edx*1+0x4bcee]
  19dd22:	00
  19dd23:	66 c1 e8 0c          	shr    ax,0xc
  19dd27:	0f b7 c0             	movzx  eax,ax
  19dd2a:	c3                   	ret
  19dd2b:	31 c0                	xor    eax,eax
  19dd2d:	c3                   	ret

0019dd2e <road_track_map_rows>:
  19dd2e:	55                   	push   ebp
  19dd2f:	89 e5                	mov    ebp,esp
  19dd31:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19dd34:	31 d2                	xor    edx,edx
  19dd36:	6b ca 0e             	imul   ecx,edx,0xe
  19dd39:	66 83 bc 08 fe 84 06 	cmp    WORD PTR [eax+ecx*1+0x684fe],0xffff
  19dd40:	00 ff
  19dd42:	74 0d                	je     19dd51 <road_track_map_rows+0x23>
  19dd44:	42                   	inc    edx
  19dd45:	81 fa 58 02 00 00    	cmp    edx,0x258
  19dd4b:	75 e9                	jne    19dd36 <road_track_map_rows+0x8>
  19dd4d:	31 c0                	xor    eax,eax
  19dd4f:	eb 73                	jmp    19ddc4 <road_track_map_rows+0x96>
  19dd51:	8d 8c 08 fe 84 06 00 	lea    ecx,[eax+ecx*1+0x684fe]
  19dd58:	89 88 f6 84 06 00    	mov    DWORD PTR [eax+0x684f6],ecx
  19dd5e:	89 90 fa 84 06 00    	mov    DWORD PTR [eax+0x684fa],edx
  19dd64:	31 d2                	xor    edx,edx
  19dd66:	89 90 60 80 06 00    	mov    DWORD PTR [eax+0x68060],edx
  19dd6c:	89 90 64 80 06 00    	mov    DWORD PTR [eax+0x68064],edx
  19dd72:	8d 90 f0 84 06 00    	lea    edx,[eax+0x684f0]
  19dd78:	89 90 d8 84 06 00    	mov    DWORD PTR [eax+0x684d8],edx
  19dd7e:	31 c9                	xor    ecx,ecx
  19dd80:	89 88 d4 84 06 00    	mov    DWORD PTR [eax+0x684d4],ecx
  19dd86:	89 88 12 49 06 00    	mov    DWORD PTR [eax+0x64912],ecx
  19dd8c:	8b 88 46 45 06 00    	mov    ecx,DWORD PTR [eax+0x64546]
  19dd92:	8d 51 20             	lea    edx,[ecx+0x20]
  19dd95:	89 90 0e 49 06 00    	mov    DWORD PTR [eax+0x6490e],edx
  19dd9b:	31 d2                	xor    edx,edx
  19dd9d:	89 90 c8 0f 03 00    	mov    DWORD PTR [eax+0x30fc8],edx
  19dda3:	66 c7 80 10 0c 03 00 	mov    WORD PTR [eax+0x30c10],0x0
  19ddaa:	00 00
  19ddac:	c7 80 c0 0f 03 00 00 	mov    DWORD PTR [eax+0x30fc0],0xc80000
  19ddb3:	00 c8 00
  19ddb6:	66 c7 80 3e 43 02 00 	mov    WORD PTR [eax+0x2433e],0xffff
  19ddbd:	ff ff
  19ddbf:	b8 01 00 00 00       	mov    eax,0x1
  19ddc4:	5d                   	pop    ebp
  19ddc5:	c3                   	ret

0019ddc6 <road_track_object_groups>:
  19ddc6:	55                   	push   ebp
  19ddc7:	89 e5                	mov    ebp,esp
  19ddc9:	57                   	push   edi
  19ddca:	56                   	push   esi
  19ddcb:	53                   	push   ebx
  19ddcc:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19ddcf:	8d b1 ce a5 06 00    	lea    esi,[ecx+0x6a5ce]
  19ddd5:	8d 99 ce dd 06 00    	lea    ebx,[ecx+0x6ddce]
  19dddb:	31 d2                	xor    edx,edx
  19dddd:	8d 46 02             	lea    eax,[esi+0x2]
  19dde0:	39 c3                	cmp    ebx,eax
  19dde2:	72 10                	jb     19ddf4 <road_track_object_groups+0x2e>
  19dde4:	42                   	inc    edx
  19dde5:	89 b4 91 a0 7a 06 00 	mov    DWORD PTR [ecx+edx*4+0x67aa0],esi
  19ddec:	81 fa 00 01 00 00    	cmp    edx,0x100
  19ddf2:	75 0e                	jne    19de02 <road_track_object_groups+0x3c>
  19ddf4:	31 c0                	xor    eax,eax
  19ddf6:	eb 35                	jmp    19de2d <road_track_object_groups+0x67>
  19ddf8:	66 83 78 fe ff       	cmp    WORD PTR [eax-0x2],0xffff
  19ddfd:	74 09                	je     19de08 <road_track_object_groups+0x42>
  19ddff:	83 c0 08             	add    eax,0x8
  19de02:	89 c6                	mov    esi,eax
  19de04:	39 c3                	cmp    ebx,eax
  19de06:	73 f0                	jae    19ddf8 <road_track_object_groups+0x32>
  19de08:	8d 78 02             	lea    edi,[eax+0x2]
  19de0b:	39 fb                	cmp    ebx,edi
  19de0d:	72 e5                	jb     19ddf4 <road_track_object_groups+0x2e>
  19de0f:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
  19de13:	75 c8                	jne    19dddd <road_track_object_groups+0x17>
  19de15:	8d 84 91 a4 7a 06 00 	lea    eax,[ecx+edx*4+0x67aa4]
  19de1c:	c7 00 ff ff ff ff    	mov    DWORD PTR [eax],0xffffffff
  19de22:	89 81 a0 7a 06 00    	mov    DWORD PTR [ecx+0x67aa0],eax
  19de28:	b8 01 00 00 00       	mov    eax,0x1
  19de2d:	5b                   	pop    ebx
  19de2e:	5e                   	pop    esi
  19de2f:	5f                   	pop    edi
  19de30:	5d                   	pop    ebp
  19de31:	c3                   	ret

0019de32 <road_track_initial_moving>:
  19de32:	55                   	push   ebp
  19de33:	89 e5                	mov    ebp,esp
  19de35:	57                   	push   edi
  19de36:	56                   	push   esi
  19de37:	53                   	push   ebx
  19de38:	83 ec 10             	sub    esp,0x10
  19de3b:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19de3e:	8d b1 fe 84 06 00    	lea    esi,[ecx+0x684fe]
  19de44:	8b 81 f6 84 06 00    	mov    eax,DWORD PTR [ecx+0x684f6]
  19de4a:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19de4d:	8d 81 b4 70 05 00    	lea    eax,[ecx+0x570b4]
  19de53:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19de56:	89 81 80 6c 05 00    	mov    DWORD PTR [ecx+0x56c80],eax
  19de5c:	31 c0                	xor    eax,eax
  19de5e:	66 c7 84 41 b4 70 05 	mov    WORD PTR [ecx+eax*2+0x570b4],0xffff
  19de65:	00 ff ff
  19de68:	40                   	inc    eax
  19de69:	3d 00 10 00 00       	cmp    eax,0x1000
  19de6e:	75 ee                	jne    19de5e <road_track_initial_moving+0x2c>
  19de70:	31 c0                	xor    eax,eax
  19de72:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19de75:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19de78:	3b 75 e8             	cmp    esi,DWORD PTR [ebp-0x18]
  19de7b:	73 6b                	jae    19dee8 <road_track_initial_moving+0xb6>
  19de7d:	0f b7 06             	movzx  eax,WORD PTR [esi]
  19de80:	8b 9c 81 a4 7a 06 00 	mov    ebx,DWORD PTR [ecx+eax*4+0x67aa4]
  19de87:	66 8b 3b             	mov    di,WORD PTR [ebx]
  19de8a:	66 83 ff ff          	cmp    di,0xffff
  19de8e:	74 4f                	je     19dedf <road_track_initial_moving+0xad>
  19de90:	0f b7 d7             	movzx  edx,di
  19de93:	89 c8                	mov    eax,ecx
  19de95:	e8 74 fe ff ff       	call   19dd0e <object_type.isra.0>
  19de9a:	83 e8 04             	sub    eax,0x4
  19de9d:	83 f8 01             	cmp    eax,0x1
  19dea0:	77 38                	ja     19deda <road_track_initial_moving+0xa8>
  19dea2:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19dea5:	c1 e0 05             	shl    eax,0x5
  19dea8:	03 45 e4             	add    eax,DWORD PTR [ebp-0x1c]
  19deab:	66 89 38             	mov    WORD PTR [eax],di
  19deae:	66 8b 53 02          	mov    dx,WORD PTR [ebx+0x2]
  19deb2:	66 89 50 02          	mov    WORD PTR [eax+0x2],dx
  19deb6:	66 8b 53 04          	mov    dx,WORD PTR [ebx+0x4]
  19deba:	66 89 50 04          	mov    WORD PTR [eax+0x4],dx
  19debe:	0f b7 53 06          	movzx  edx,WORD PTR [ebx+0x6]
  19dec2:	03 55 ec             	add    edx,DWORD PTR [ebp-0x14]
  19dec5:	89 50 06             	mov    DWORD PTR [eax+0x6],edx
  19dec8:	ff 81 d6 93 05 00    	inc    DWORD PTR [ecx+0x593d6]
  19dece:	ff 45 f0             	inc    DWORD PTR [ebp-0x10]
  19ded1:	81 7d f0 00 01 00 00 	cmp    DWORD PTR [ebp-0x10],0x100
  19ded8:	74 78                	je     19df52 <road_track_initial_moving+0x120>
  19deda:	83 c3 08             	add    ebx,0x8
  19dedd:	eb a8                	jmp    19de87 <road_track_initial_moving+0x55>
  19dedf:	83 c6 0e             	add    esi,0xe
  19dee2:	83 45 ec 40          	add    DWORD PTR [ebp-0x14],0x40
  19dee6:	eb 90                	jmp    19de78 <road_track_initial_moving+0x46>
  19dee8:	8d 99 ce a5 06 00    	lea    ebx,[ecx+0x6a5ce]
  19deee:	83 3b ff             	cmp    DWORD PTR [ebx],0xffffffff
  19def1:	74 58                	je     19df4b <road_track_initial_moving+0x119>
  19def3:	66 83 3b ff          	cmp    WORD PTR [ebx],0xffff
  19def7:	75 03                	jne    19defc <road_track_initial_moving+0xca>
  19def9:	83 c3 02             	add    ebx,0x2
  19defc:	89 df                	mov    edi,ebx
  19defe:	31 f6                	xor    esi,esi
  19df00:	66 83 3f ff          	cmp    WORD PTR [edi],0xffff
  19df04:	74 06                	je     19df0c <road_track_initial_moving+0xda>
  19df06:	46                   	inc    esi
  19df07:	83 c7 08             	add    edi,0x8
  19df0a:	eb f4                	jmp    19df00 <road_track_initial_moving+0xce>
  19df0c:	c1 e6 03             	shl    esi,0x3
  19df0f:	85 f6                	test   esi,esi
  19df11:	74 34                	je     19df47 <road_track_initial_moving+0x115>
  19df13:	0f b7 13             	movzx  edx,WORD PTR [ebx]
  19df16:	89 c8                	mov    eax,ecx
  19df18:	e8 f1 fd ff ff       	call   19dd0e <object_type.isra.0>
  19df1d:	83 e8 04             	sub    eax,0x4
  19df20:	83 f8 01             	cmp    eax,0x1
  19df23:	77 1a                	ja     19df3f <road_track_initial_moving+0x10d>
  19df25:	89 f2                	mov    edx,esi
  19df27:	d1 ea                	shr    edx,1
  19df29:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19df2c:	31 c0                	xor    eax,eax
  19df2e:	66 8b 54 43 08       	mov    dx,WORD PTR [ebx+eax*2+0x8]
  19df33:	66 89 14 43          	mov    WORD PTR [ebx+eax*2],dx
  19df37:	40                   	inc    eax
  19df38:	39 45 f0             	cmp    DWORD PTR [ebp-0x10],eax
  19df3b:	75 f1                	jne    19df2e <road_track_initial_moving+0xfc>
  19df3d:	eb 03                	jmp    19df42 <road_track_initial_moving+0x110>
  19df3f:	83 c3 08             	add    ebx,0x8
  19df42:	83 ee 08             	sub    esi,0x8
  19df45:	eb c8                	jmp    19df0f <road_track_initial_moving+0xdd>
  19df47:	89 fb                	mov    ebx,edi
  19df49:	eb a3                	jmp    19deee <road_track_initial_moving+0xbc>
  19df4b:	b8 01 00 00 00       	mov    eax,0x1
  19df50:	eb 02                	jmp    19df54 <road_track_initial_moving+0x122>
  19df52:	31 c0                	xor    eax,eax
  19df54:	83 c4 10             	add    esp,0x10
  19df57:	5b                   	pop    ebx
  19df58:	5e                   	pop    esi
  19df59:	5f                   	pop    edi
  19df5a:	5d                   	pop    ebp
  19df5b:	c3                   	ret

0019df5c <road_track_initial_triggers>:
  19df5c:	55                   	push   ebp
  19df5d:	89 e5                	mov    ebp,esp
  19df5f:	57                   	push   edi
  19df60:	56                   	push   esi
  19df61:	53                   	push   ebx
  19df62:	83 ec 10             	sub    esp,0x10
  19df65:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19df68:	8d b9 fe 84 06 00    	lea    edi,[ecx+0x684fe]
  19df6e:	8b 81 f6 84 06 00    	mov    eax,DWORD PTR [ecx+0x684f6]
  19df74:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19df77:	8d 81 03 bb 05 00    	lea    eax,[ecx+0x5bb03]
  19df7d:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19df80:	66 c7 81 8b bb 05 00 	mov    WORD PTR [ecx+0x5bb8b],0x0
  19df87:	00 00
  19df89:	31 d2                	xor    edx,edx
  19df8b:	89 91 f1 ba 05 00    	mov    DWORD PTR [ecx+0x5baf1],edx
  19df91:	89 91 f5 ba 05 00    	mov    DWORD PTR [ecx+0x5baf5],edx
  19df97:	66 c7 81 f9 ba 05 00 	mov    WORD PTR [ecx+0x5baf9],0xffff
  19df9e:	ff ff
  19dfa0:	89 81 ff ba 05 00    	mov    DWORD PTR [ecx+0x5baff],eax
  19dfa6:	31 c0                	xor    eax,eax
  19dfa8:	c7 84 81 03 bb 05 00 	mov    DWORD PTR [ecx+eax*4+0x5bb03],0xffffffff
  19dfaf:	ff ff ff ff
  19dfb3:	40                   	inc    eax
  19dfb4:	83 f8 10             	cmp    eax,0x10
  19dfb7:	75 ef                	jne    19dfa8 <road_track_initial_triggers+0x4c>
  19dfb9:	31 c0                	xor    eax,eax
  19dfbb:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19dfbe:	31 f6                	xor    esi,esi
  19dfc0:	3b 7d e8             	cmp    edi,DWORD PTR [ebp-0x18]
  19dfc3:	73 62                	jae    19e027 <road_track_initial_triggers+0xcb>
  19dfc5:	83 fe 10             	cmp    esi,0x10
  19dfc8:	74 5d                	je     19e027 <road_track_initial_triggers+0xcb>
  19dfca:	0f b7 07             	movzx  eax,WORD PTR [edi]
  19dfcd:	8b 9c 81 a4 7a 06 00 	mov    ebx,DWORD PTR [ecx+eax*4+0x67aa4]
  19dfd4:	0f b7 13             	movzx  edx,WORD PTR [ebx]
  19dfd7:	66 83 fa ff          	cmp    dx,0xffff
  19dfdb:	74 41                	je     19e01e <road_track_initial_triggers+0xc2>
  19dfdd:	83 fe 10             	cmp    esi,0x10
  19dfe0:	74 3c                	je     19e01e <road_track_initial_triggers+0xc2>
  19dfe2:	89 c8                	mov    eax,ecx
  19dfe4:	e8 25 fd ff ff       	call   19dd0e <object_type.isra.0>
  19dfe9:	83 f8 06             	cmp    eax,0x6
  19dfec:	75 2b                	jne    19e019 <road_track_initial_triggers+0xbd>
  19dfee:	66 8b 43 04          	mov    ax,WORD PTR [ebx+0x4]
  19dff2:	66 3d e7 03          	cmp    ax,0x3e7
  19dff6:	7f 21                	jg     19e019 <road_track_initial_triggers+0xbd>
  19dff8:	66 05 00 40          	add    ax,0x4000
  19dffc:	66 89 43 04          	mov    WORD PTR [ebx+0x4],ax
  19e000:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19e003:	8d 04 f0             	lea    eax,[eax+esi*8]
  19e006:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19e009:	0f b7 43 06          	movzx  eax,WORD PTR [ebx+0x6]
  19e00d:	03 45 ec             	add    eax,DWORD PTR [ebp-0x14]
  19e010:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19e013:	89 02                	mov    DWORD PTR [edx],eax
  19e015:	46                   	inc    esi
  19e016:	89 5a 04             	mov    DWORD PTR [edx+0x4],ebx
  19e019:	83 c3 08             	add    ebx,0x8
  19e01c:	eb b6                	jmp    19dfd4 <road_track_initial_triggers+0x78>
  19e01e:	83 c7 0e             	add    edi,0xe
  19e021:	83 45 ec 40          	add    DWORD PTR [ebp-0x14],0x40
  19e025:	eb 99                	jmp    19dfc0 <road_track_initial_triggers+0x64>
  19e027:	89 b1 fb ba 05 00    	mov    DWORD PTR [ecx+0x5bafb],esi
  19e02d:	83 c4 10             	add    esp,0x10
  19e030:	5b                   	pop    ebx
  19e031:	5e                   	pop    esi
  19e032:	5f                   	pop    edi
  19e033:	5d                   	pop    ebp
  19e034:	c3                   	ret

0019e035 <road_track_initial_oscillators>:
  19e035:	55                   	push   ebp
  19e036:	89 e5                	mov    ebp,esp
  19e038:	57                   	push   edi
  19e039:	56                   	push   esi
  19e03a:	53                   	push   ebx
  19e03b:	51                   	push   ecx
  19e03c:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19e03f:	8d b1 fe 84 06 00    	lea    esi,[ecx+0x684fe]
  19e045:	8b 81 f6 84 06 00    	mov    eax,DWORD PTR [ecx+0x684f6]
  19e04b:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19e04e:	31 db                	xor    ebx,ebx
  19e050:	3b 75 f0             	cmp    esi,DWORD PTR [ebp-0x10]
  19e053:	73 44                	jae    19e099 <road_track_initial_oscillators+0x64>
  19e055:	83 fb 10             	cmp    ebx,0x10
  19e058:	74 3f                	je     19e099 <road_track_initial_oscillators+0x64>
  19e05a:	0f b7 06             	movzx  eax,WORD PTR [esi]
  19e05d:	8b bc 81 a4 7a 06 00 	mov    edi,DWORD PTR [ecx+eax*4+0x67aa4]
  19e064:	0f b7 17             	movzx  edx,WORD PTR [edi]
  19e067:	66 83 fa ff          	cmp    dx,0xffff
  19e06b:	74 27                	je     19e094 <road_track_initial_oscillators+0x5f>
  19e06d:	83 fb 10             	cmp    ebx,0x10
  19e070:	74 22                	je     19e094 <road_track_initial_oscillators+0x5f>
  19e072:	89 c8                	mov    eax,ecx
  19e074:	e8 95 fc ff ff       	call   19dd0e <object_type.isra.0>
  19e079:	83 f8 08             	cmp    eax,0x8
  19e07c:	75 11                	jne    19e08f <road_track_initial_oscillators+0x5a>
  19e07e:	89 bc d9 cc 29 05 00 	mov    DWORD PTR [ecx+ebx*8+0x529cc],edi
  19e085:	31 d2                	xor    edx,edx
  19e087:	89 94 d9 d0 29 05 00 	mov    DWORD PTR [ecx+ebx*8+0x529d0],edx
  19e08e:	43                   	inc    ebx
  19e08f:	83 c7 08             	add    edi,0x8
  19e092:	eb d0                	jmp    19e064 <road_track_initial_oscillators+0x2f>
  19e094:	83 c6 0e             	add    esi,0xe
  19e097:	eb b7                	jmp    19e050 <road_track_initial_oscillators+0x1b>
  19e099:	66 89 99 ca 29 05 00 	mov    WORD PTR [ecx+0x529ca],bx
  19e0a0:	58                   	pop    eax
  19e0a1:	5b                   	pop    ebx
  19e0a2:	5e                   	pop    esi
  19e0a3:	5f                   	pop    edi
  19e0a4:	5d                   	pop    ebp
  19e0a5:	c3                   	ret

0019e0a6 <road_track_raise_scenery>:
  19e0a6:	55                   	push   ebp
  19e0a7:	89 e5                	mov    ebp,esp
  19e0a9:	57                   	push   edi
  19e0aa:	56                   	push   esi
  19e0ab:	53                   	push   ebx
  19e0ac:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
  19e0af:	8d 9e a4 7a 06 00    	lea    ebx,[esi+0x67aa4]
  19e0b5:	8b be a0 7a 06 00    	mov    edi,DWORD PTR [esi+0x67aa0]
  19e0bb:	39 fb                	cmp    ebx,edi
  19e0bd:	73 27                	jae    19e0e6 <road_track_raise_scenery+0x40>
  19e0bf:	8b 0b                	mov    ecx,DWORD PTR [ebx]
  19e0c1:	0f b7 11             	movzx  edx,WORD PTR [ecx]
  19e0c4:	66 83 fa ff          	cmp    dx,0xffff
  19e0c8:	74 17                	je     19e0e1 <road_track_raise_scenery+0x3b>
  19e0ca:	89 f0                	mov    eax,esi
  19e0cc:	e8 3d fc ff ff       	call   19dd0e <object_type.isra.0>
  19e0d1:	83 f8 09             	cmp    eax,0x9
  19e0d4:	75 06                	jne    19e0dc <road_track_raise_scenery+0x36>
  19e0d6:	66 81 41 04 c8 00    	add    WORD PTR [ecx+0x4],0xc8
  19e0dc:	83 c1 08             	add    ecx,0x8
  19e0df:	eb e0                	jmp    19e0c1 <road_track_raise_scenery+0x1b>
  19e0e1:	83 c3 04             	add    ebx,0x4
  19e0e4:	eb d5                	jmp    19e0bb <road_track_raise_scenery+0x15>
  19e0e6:	5b                   	pop    ebx
  19e0e7:	5e                   	pop    esi
  19e0e8:	5f                   	pop    edi
  19e0e9:	5d                   	pop    ebp
  19e0ea:	c3                   	ret
