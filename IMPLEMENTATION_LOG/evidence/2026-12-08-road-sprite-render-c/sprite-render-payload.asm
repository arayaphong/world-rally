
/home/arme/Projects/world-rally/build/road/phase-1-3-9/render-sprites-c/render-fixed/build/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019fca4 <road_stationary_sprites_abi>:
  19fca4:	60                   	pusha
  19fca5:	fc                   	cld
  19fca6:	89 e1                	mov    ecx,esp
  19fca8:	e8 00 00 00 00       	call   19fcad <road_stationary_sprites_abi+0x9>
  19fcad:	58                   	pop    eax
  19fcae:	2d ad fc 19 00       	sub    eax,0x19fcad
  19fcb3:	51                   	push   ecx
  19fcb4:	50                   	push   eax
  19fcb5:	e8 27 01 00 00       	call   19fde1 <road_prepare_stationary_sprites>
  19fcba:	83 c4 08             	add    esp,0x8
  19fcbd:	61                   	popa
  19fcbe:	c3                   	ret

0019fcbf <road_car_sprites_abi>:
  19fcbf:	60                   	pusha
  19fcc0:	fc                   	cld
  19fcc1:	89 e1                	mov    ecx,esp
  19fcc3:	e8 00 00 00 00       	call   19fcc8 <road_car_sprites_abi+0x9>
  19fcc8:	58                   	pop    eax
  19fcc9:	2d c8 fc 19 00       	sub    eax,0x19fcc8
  19fcce:	51                   	push   ecx
  19fccf:	50                   	push   eax
  19fcd0:	e8 4a 02 00 00       	call   19ff1f <road_prepare_car_sprites>
  19fcd5:	83 c4 08             	add    esp,0x8
  19fcd8:	61                   	popa
  19fcd9:	c3                   	ret

0019fcda <road_moving_sprites_abi>:
  19fcda:	60                   	pusha
  19fcdb:	fc                   	cld
  19fcdc:	89 e1                	mov    ecx,esp
  19fcde:	e8 00 00 00 00       	call   19fce3 <road_moving_sprites_abi+0x9>
  19fce3:	58                   	pop    eax
  19fce4:	2d e3 fc 19 00       	sub    eax,0x19fce3
  19fce9:	51                   	push   ecx
  19fcea:	50                   	push   eax
  19fceb:	e8 96 02 00 00       	call   19ff86 <road_prepare_moving_sprites>
  19fcf0:	83 c4 08             	add    esp,0x8
  19fcf3:	61                   	popa
  19fcf4:	c3                   	ret

0019fcf5 <road_sprite_pass_abi>:
  19fcf5:	60                   	pusha
  19fcf6:	fc                   	cld
  19fcf7:	89 e1                	mov    ecx,esp
  19fcf9:	e8 00 00 00 00       	call   19fcfe <road_sprite_pass_abi+0x9>
  19fcfe:	58                   	pop    eax
  19fcff:	2d fe fc 19 00       	sub    eax,0x19fcfe
  19fd04:	51                   	push   ecx
  19fd05:	50                   	push   eax
  19fd06:	e8 0d 04 00 00       	call   1a0118 <road_draw_sprite_pass>
  19fd0b:	83 c4 08             	add    esp,0x8
  19fd0e:	61                   	popa
  19fd0f:	c3                   	ret

0019fd10 <road_sprite_call_leaf>:
  19fd10:	60                   	pusha
  19fd11:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  19fd15:	8b 38                	mov    edi,DWORD PTR [eax]
  19fd17:	8b 70 04             	mov    esi,DWORD PTR [eax+0x4]
  19fd1a:	8b 68 08             	mov    ebp,DWORD PTR [eax+0x8]
  19fd1d:	8b 58 10             	mov    ebx,DWORD PTR [eax+0x10]
  19fd20:	8b 50 14             	mov    edx,DWORD PTR [eax+0x14]
  19fd23:	8b 48 18             	mov    ecx,DWORD PTR [eax+0x18]
  19fd26:	8b 40 1c             	mov    eax,DWORD PTR [eax+0x1c]
  19fd29:	ff 54 24 28          	call   DWORD PTR [esp+0x28]
  19fd2d:	60                   	pusha
  19fd2e:	fc                   	cld
  19fd2f:	89 e6                	mov    esi,esp
  19fd31:	8b 7c 24 44          	mov    edi,DWORD PTR [esp+0x44]
  19fd35:	b9 08 00 00 00       	mov    ecx,0x8
  19fd3a:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
  19fd3c:	83 c4 20             	add    esp,0x20
  19fd3f:	61                   	popa
  19fd40:	c3                   	ret

0019fd41 <merge_entries>:
  19fd41:	55                   	push   ebp
  19fd42:	89 e5                	mov    ebp,esp
  19fd44:	57                   	push   edi
  19fd45:	56                   	push   esi
  19fd46:	53                   	push   ebx
  19fd47:	83 ec 0c             	sub    esp,0xc
  19fd4a:	89 c3                	mov    ebx,eax
  19fd4c:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
  19fd4f:	89 c8                	mov    eax,ecx
  19fd51:	8d b3 a4 4c 06 00    	lea    esi,[ebx+0x64ca4]
  19fd57:	89 75 e8             	mov    DWORD PTR [ebp-0x18],esi
  19fd5a:	8b 93 98 4c 06 00    	mov    edx,DWORD PTR [ebx+0x64c98]
  19fd60:	2b 4d ec             	sub    ecx,DWORD PTR [ebp-0x14]
  19fd63:	01 d1                	add    ecx,edx
  19fd65:	89 8b 98 4c 06 00    	mov    DWORD PTR [ebx+0x64c98],ecx
  19fd6b:	3b 45 ec             	cmp    eax,DWORD PTR [ebp-0x14]
  19fd6e:	74 69                	je     19fdd9 <merge_entries+0x98>
  19fd70:	83 e8 08             	sub    eax,0x8
  19fd73:	66 8b 78 06          	mov    di,WORD PTR [eax+0x6]
  19fd77:	66 89 7d f2          	mov    WORD PTR [ebp-0xe],di
  19fd7b:	89 cb                	mov    ebx,ecx
  19fd7d:	3b 55 e8             	cmp    edx,DWORD PTR [ebp-0x18]
  19fd80:	75 2d                	jne    19fdaf <merge_entries+0x6e>
  19fd82:	8d 4b f8             	lea    ecx,[ebx-0x8]
  19fd85:	8b 30                	mov    esi,DWORD PTR [eax]
  19fd87:	8b 78 04             	mov    edi,DWORD PTR [eax+0x4]
  19fd8a:	89 73 f8             	mov    DWORD PTR [ebx-0x8],esi
  19fd8d:	89 7b fc             	mov    DWORD PTR [ebx-0x4],edi
  19fd90:	83 7d 08 00          	cmp    DWORD PTR [ebp+0x8],0x0
  19fd94:	74 d5                	je     19fd6b <merge_entries+0x2a>
  19fd96:	66 c7 00 ff ff       	mov    WORD PTR [eax],0xffff
  19fd9b:	66 c7 40 02 ff ff    	mov    WORD PTR [eax+0x2],0xffff
  19fda1:	66 c7 40 04 ff ff    	mov    WORD PTR [eax+0x4],0xffff
  19fda7:	66 c7 40 06 ff ff    	mov    WORD PTR [eax+0x6],0xffff
  19fdad:	eb bc                	jmp    19fd6b <merge_entries+0x2a>
  19fdaf:	66 8b 4a fe          	mov    cx,WORD PTR [edx-0x2]
  19fdb3:	66 3b 4d f2          	cmp    cx,WORD PTR [ebp-0xe]
  19fdb7:	7e 12                	jle    19fdcb <merge_entries+0x8a>
  19fdb9:	83 ea 08             	sub    edx,0x8
  19fdbc:	83 eb 08             	sub    ebx,0x8
  19fdbf:	8b 32                	mov    esi,DWORD PTR [edx]
  19fdc1:	8b 7a 04             	mov    edi,DWORD PTR [edx+0x4]
  19fdc4:	89 33                	mov    DWORD PTR [ebx],esi
  19fdc6:	89 7b 04             	mov    DWORD PTR [ebx+0x4],edi
  19fdc9:	eb b2                	jmp    19fd7d <merge_entries+0x3c>
  19fdcb:	83 7d 08 00          	cmp    DWORD PTR [ebp+0x8],0x0
  19fdcf:	75 b1                	jne    19fd82 <merge_entries+0x41>
  19fdd1:	66 3b 4d f2          	cmp    cx,WORD PTR [ebp-0xe]
  19fdd5:	74 e2                	je     19fdb9 <merge_entries+0x78>
  19fdd7:	eb a9                	jmp    19fd82 <merge_entries+0x41>
  19fdd9:	83 c4 0c             	add    esp,0xc
  19fddc:	5b                   	pop    ebx
  19fddd:	5e                   	pop    esi
  19fdde:	5f                   	pop    edi
  19fddf:	5d                   	pop    ebp
  19fde0:	c3                   	ret

0019fde1 <road_prepare_stationary_sprites>:
  19fde1:	55                   	push   ebp
  19fde2:	89 e5                	mov    ebp,esp
  19fde4:	57                   	push   edi
  19fde5:	56                   	push   esi
  19fde6:	53                   	push   ebx
  19fde7:	83 ec 20             	sub    esp,0x20
  19fdea:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19fded:	8d b8 a4 4c 06 00    	lea    edi,[eax+0x64ca4]
  19fdf3:	8d 98 24 77 06 00    	lea    ebx,[eax+0x67724]
  19fdf9:	89 5d ec             	mov    DWORD PTR [ebp-0x14],ebx
  19fdfc:	89 b8 98 4c 06 00    	mov    DWORD PTR [eax+0x64c98],edi
  19fe02:	8b b0 f2 84 06 00    	mov    esi,DWORD PTR [eax+0x684f2]
  19fe08:	8b 98 f6 84 06 00    	mov    ebx,DWORD PTR [eax+0x684f6]
  19fe0e:	89 5d e4             	mov    DWORD PTR [ebp-0x1c],ebx
  19fe11:	8b 90 ce 0f 03 00    	mov    edx,DWORD PTR [eax+0x30fce]
  19fe17:	83 fa 09             	cmp    edx,0x9
  19fe1a:	7e 09                	jle    19fe25 <road_prepare_stationary_sprites+0x44>
  19fe1c:	b9 40 00 00 00       	mov    ecx,0x40
  19fe21:	29 d1                	sub    ecx,edx
  19fe23:	eb 14                	jmp    19fe39 <road_prepare_stationary_sprites+0x58>
  19fe25:	8d 88 fe 84 06 00    	lea    ecx,[eax+0x684fe]
  19fe2b:	39 ce                	cmp    esi,ecx
  19fe2d:	75 03                	jne    19fe32 <road_prepare_stationary_sprites+0x51>
  19fe2f:	8b 75 e4             	mov    esi,DWORD PTR [ebp-0x1c]
  19fe32:	83 ee 0e             	sub    esi,0xe
  19fe35:	89 d1                	mov    ecx,edx
  19fe37:	f7 d9                	neg    ecx
  19fe39:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
  19fe3c:	8b 98 f4 0f 03 00    	mov    ebx,DWORD PTR [eax+0x30ff4]
  19fe42:	81 eb 90 01 00 00    	sub    ebx,0x190
  19fe48:	89 5d dc             	mov    DWORD PTR [ebp-0x24],ebx
  19fe4b:	8b 98 f8 0f 03 00    	mov    ebx,DWORD PTR [eax+0x30ff8]
  19fe51:	89 5d d8             	mov    DWORD PTR [ebp-0x28],ebx
  19fe54:	8b 90 d4 81 04 00    	mov    edx,DWORD PTR [eax+0x481d4]
  19fe5a:	89 55 d4             	mov    DWORD PTR [ebp-0x2c],edx
  19fe5d:	0f b7 16             	movzx  edx,WORD PTR [esi]
  19fe60:	8b 9c 90 a4 7a 06 00 	mov    ebx,DWORD PTR [eax+edx*4+0x67aa4]
  19fe67:	66 8b 0b             	mov    cx,WORD PTR [ebx]
  19fe6a:	66 89 4d e2          	mov    WORD PTR [ebp-0x1e],cx
  19fe6e:	66 41                	inc    cx
  19fe70:	75 07                	jne    19fe79 <road_prepare_stationary_sprites+0x98>
  19fe72:	3b 7d ec             	cmp    edi,DWORD PTR [ebp-0x14]
  19fe75:	75 5d                	jne    19fed4 <road_prepare_stationary_sprites+0xf3>
  19fe77:	eb 79                	jmp    19fef2 <road_prepare_stationary_sprites+0x111>
  19fe79:	3b 7d ec             	cmp    edi,DWORD PTR [ebp-0x14]
  19fe7c:	73 f4                	jae    19fe72 <road_prepare_stationary_sprites+0x91>
  19fe7e:	0f bf 4b 06          	movsx  ecx,WORD PTR [ebx+0x6]
  19fe82:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19fe85:	01 ca                	add    edx,ecx
  19fe87:	89 55 e8             	mov    DWORD PTR [ebp-0x18],edx
  19fe8a:	8b 55 dc             	mov    edx,DWORD PTR [ebp-0x24]
  19fe8d:	66 03 53 02          	add    dx,WORD PTR [ebx+0x2]
  19fe91:	66 89 55 e0          	mov    WORD PTR [ebp-0x20],dx
  19fe95:	8b 55 d8             	mov    edx,DWORD PTR [ebp-0x28]
  19fe98:	66 03 53 04          	add    dx,WORD PTR [ebx+0x4]
  19fe9c:	66 89 57 04          	mov    WORD PTR [edi+0x4],dx
  19fea0:	66 8b 55 e2          	mov    dx,WORD PTR [ebp-0x1e]
  19fea4:	66 89 17             	mov    WORD PTR [edi],dx
  19fea7:	8b 55 e0             	mov    edx,DWORD PTR [ebp-0x20]
  19feaa:	66 89 57 02          	mov    WORD PTR [edi+0x2],dx
  19feae:	8b 55 e8             	mov    edx,DWORD PTR [ebp-0x18]
  19feb1:	66 89 57 06          	mov    WORD PTR [edi+0x6],dx
  19feb5:	8d 14 09             	lea    edx,[ecx+ecx*1]
  19feb8:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19febb:	89 51 14             	mov    DWORD PTR [ecx+0x14],edx
  19febe:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
  19fec1:	8d 51 ca             	lea    edx,[ecx-0x36]
  19fec4:	81 fa 09 0a 00 00    	cmp    edx,0xa09
  19feca:	77 03                	ja     19fecf <road_prepare_stationary_sprites+0xee>
  19fecc:	83 c7 08             	add    edi,0x8
  19fecf:	83 c3 08             	add    ebx,0x8
  19fed2:	eb 93                	jmp    19fe67 <road_prepare_stationary_sprites+0x86>
  19fed4:	83 c6 0e             	add    esi,0xe
  19fed7:	39 75 e4             	cmp    DWORD PTR [ebp-0x1c],esi
  19feda:	75 06                	jne    19fee2 <road_prepare_stationary_sprites+0x101>
  19fedc:	8d b0 fe 84 06 00    	lea    esi,[eax+0x684fe]
  19fee2:	83 45 f0 40          	add    DWORD PTR [ebp-0x10],0x40
  19fee6:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19fee9:	39 4d d4             	cmp    DWORD PTR [ebp-0x2c],ecx
  19feec:	0f 8f 6b ff ff ff    	jg     19fe5d <road_prepare_stationary_sprites+0x7c>
  19fef2:	89 b8 98 4c 06 00    	mov    DWORD PTR [eax+0x64c98],edi
  19fef8:	8b 80 ce 0f 03 00    	mov    eax,DWORD PTR [eax+0x30fce]
  19fefe:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19ff01:	89 41 1c             	mov    DWORD PTR [ecx+0x1c],eax
  19ff04:	89 71 10             	mov    DWORD PTR [ecx+0x10],esi
  19ff07:	31 c0                	xor    eax,eax
  19ff09:	89 41 18             	mov    DWORD PTR [ecx+0x18],eax
  19ff0c:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19ff0f:	89 71 08             	mov    DWORD PTR [ecx+0x8],esi
  19ff12:	89 59 04             	mov    DWORD PTR [ecx+0x4],ebx
  19ff15:	89 39                	mov    DWORD PTR [ecx],edi
  19ff17:	83 c4 20             	add    esp,0x20
  19ff1a:	5b                   	pop    ebx
  19ff1b:	5e                   	pop    esi
  19ff1c:	5f                   	pop    edi
  19ff1d:	5d                   	pop    ebp
  19ff1e:	c3                   	ret

0019ff1f <road_prepare_car_sprites>:
  19ff1f:	55                   	push   ebp
  19ff20:	89 e5                	mov    ebp,esp
  19ff22:	57                   	push   edi
  19ff23:	56                   	push   esi
  19ff24:	53                   	push   ebx
  19ff25:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19ff28:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19ff2b:	8b 98 00 42 01 00    	mov    ebx,DWORD PTR [eax+0x14200]
  19ff31:	83 fb 04             	cmp    ebx,0x4
  19ff34:	7e 05                	jle    19ff3b <road_prepare_car_sprites+0x1c>
  19ff36:	bb 04 00 00 00       	mov    ebx,0x4
  19ff3b:	66 8b 90 24 39 04 00 	mov    dx,WORD PTR [eax+0x43924]
  19ff42:	01 da                	add    edx,ebx
  19ff44:	66 83 fa 03          	cmp    dx,0x3
  19ff48:	7e 0a                	jle    19ff54 <road_prepare_car_sprites+0x35>
  19ff4a:	66 f7 90 22 39 04 00 	not    WORD PTR [eax+0x43922]
  19ff51:	83 ea 04             	sub    edx,0x4
  19ff54:	66 89 90 24 39 04 00 	mov    WORD PTR [eax+0x43924],dx
  19ff5b:	8d 90 e0 32 04 00    	lea    edx,[eax+0x432e0]
  19ff61:	8b b8 d4 32 04 00    	mov    edi,DWORD PTR [eax+0x432d4]
  19ff67:	39 fa                	cmp    edx,edi
  19ff69:	73 0a                	jae    19ff75 <road_prepare_car_sprites+0x56>
  19ff6b:	6a 00                	push   0x0
  19ff6d:	89 f9                	mov    ecx,edi
  19ff6f:	e8 cd fd ff ff       	call   19fd41 <merge_entries>
  19ff74:	58                   	pop    eax
  19ff75:	89 5e 1c             	mov    DWORD PTR [esi+0x1c],ebx
  19ff78:	83 ef 08             	sub    edi,0x8
  19ff7b:	89 7e 14             	mov    DWORD PTR [esi+0x14],edi
  19ff7e:	8d 65 f4             	lea    esp,[ebp-0xc]
  19ff81:	5b                   	pop    ebx
  19ff82:	5e                   	pop    esi
  19ff83:	5f                   	pop    edi
  19ff84:	5d                   	pop    ebp
  19ff85:	c3                   	ret

0019ff86 <road_prepare_moving_sprites>:
  19ff86:	55                   	push   ebp
  19ff87:	89 e5                	mov    ebp,esp
  19ff89:	57                   	push   edi
  19ff8a:	56                   	push   esi
  19ff8b:	53                   	push   ebx
  19ff8c:	83 ec 24             	sub    esp,0x24
  19ff8f:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19ff92:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19ff95:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19ff98:	66 83 bb b4 70 05 00 	cmp    WORD PTR [ebx+0x570b4],0xffff
  19ff9f:	ff
  19ffa0:	0f 84 6a 01 00 00    	je     1a0110 <road_prepare_moving_sprites+0x18a>
  19ffa6:	8b 83 f2 84 06 00    	mov    eax,DWORD PTR [ebx+0x684f2]
  19ffac:	2d fe 84 06 00       	sub    eax,0x684fe
  19ffb1:	29 d8                	sub    eax,ebx
  19ffb3:	b9 0e 00 00 00       	mov    ecx,0xe
  19ffb8:	99                   	cdq
  19ffb9:	f7 f9                	idiv   ecx
  19ffbb:	c1 e0 06             	shl    eax,0x6
  19ffbe:	8b 93 ce 0f 03 00    	mov    edx,DWORD PTR [ebx+0x30fce]
  19ffc4:	8d 7c 10 f6          	lea    edi,[eax+edx*1-0xa]
  19ffc8:	8b 8b 80 6c 05 00    	mov    ecx,DWORD PTR [ebx+0x56c80]
  19ffce:	66 83 39 ff          	cmp    WORD PTR [ecx],0xffff
  19ffd2:	74 30                	je     1a0004 <road_prepare_moving_sprites+0x7e>
  19ffd4:	3b 79 06             	cmp    edi,DWORD PTR [ecx+0x6]
  19ffd7:	7e 2b                	jle    1a0004 <road_prepare_moving_sprites+0x7e>
  19ffd9:	8d 83 b4 90 05 00    	lea    eax,[ebx+0x590b4]
  19ffdf:	89 8b 80 6c 05 00    	mov    DWORD PTR [ebx+0x56c80],ecx
  19ffe5:	3b 79 06             	cmp    edi,DWORD PTR [ecx+0x6]
  19ffe8:	7c 37                	jl     1a0021 <road_prepare_moving_sprites+0x9b>
  19ffea:	66 83 39 ff          	cmp    WORD PTR [ecx],0xffff
  19ffee:	74 0c                	je     19fffc <road_prepare_moving_sprites+0x76>
  19fff0:	83 c1 20             	add    ecx,0x20
  19fff3:	39 c1                	cmp    ecx,eax
  19fff5:	75 e8                	jne    19ffdf <road_prepare_moving_sprites+0x59>
  19fff7:	e9 14 01 00 00       	jmp    1a0110 <road_prepare_moving_sprites+0x18a>
  19fffc:	39 c1                	cmp    ecx,eax
  19fffe:	0f 84 0c 01 00 00    	je     1a0110 <road_prepare_moving_sprites+0x18a>
  1a0004:	8d 83 94 70 05 00    	lea    eax,[ebx+0x57094]
  1a000a:	89 8b 80 6c 05 00    	mov    DWORD PTR [ebx+0x56c80],ecx
  1a0010:	3b 79 e6             	cmp    edi,DWORD PTR [ecx-0x1a]
  1a0013:	7f 0c                	jg     1a0021 <road_prepare_moving_sprites+0x9b>
  1a0015:	83 e9 20             	sub    ecx,0x20
  1a0018:	39 c1                	cmp    ecx,eax
  1a001a:	75 ee                	jne    1a000a <road_prepare_moving_sprites+0x84>
  1a001c:	e9 ef 00 00 00       	jmp    1a0110 <road_prepare_moving_sprites+0x18a>
  1a0021:	8d 83 84 6c 05 00    	lea    eax,[ebx+0x56c84]
  1a0027:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  1a002a:	8d 83 84 70 05 00    	lea    eax,[ebx+0x57084]
  1a0030:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  1a0033:	8b 83 f6 84 06 00    	mov    eax,DWORD PTR [ebx+0x684f6]
  1a0039:	2d fe 84 06 00       	sub    eax,0x684fe
  1a003e:	29 d8                	sub    eax,ebx
  1a0040:	be 0e 00 00 00       	mov    esi,0xe
  1a0045:	99                   	cdq
  1a0046:	f7 fe                	idiv   esi
  1a0048:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  1a004b:	8b 83 d4 81 04 00    	mov    eax,DWORD PTR [ebx+0x481d4]
  1a0051:	83 e8 40             	sub    eax,0x40
  1a0054:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  1a0057:	8b 83 f4 0f 03 00    	mov    eax,DWORD PTR [ebx+0x30ff4]
  1a005d:	2d 90 01 00 00       	sub    eax,0x190
  1a0062:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  1a0065:	8b 83 f8 0f 03 00    	mov    eax,DWORD PTR [ebx+0x30ff8]
  1a006b:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  1a006e:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  1a0071:	31 d2                	xor    edx,edx
  1a0073:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
  1a0076:	3b 45 e0             	cmp    eax,DWORD PTR [ebp-0x20]
  1a0079:	74 67                	je     1a00e2 <road_prepare_moving_sprites+0x15c>
  1a007b:	66 83 39 ff          	cmp    WORD PTR [ecx],0xffff
  1a007f:	75 15                	jne    1a0096 <road_prepare_moving_sprites+0x110>
  1a0081:	83 7d ec 00          	cmp    DWORD PTR [ebp-0x14],0x0
  1a0085:	75 5b                	jne    1a00e2 <road_prepare_moving_sprites+0x15c>
  1a0087:	8d 8b b4 70 05 00    	lea    ecx,[ebx+0x570b4]
  1a008d:	8b 75 d0             	mov    esi,DWORD PTR [ebp-0x30]
  1a0090:	c1 e6 06             	shl    esi,0x6
  1a0093:	89 75 ec             	mov    DWORD PTR [ebp-0x14],esi
  1a0096:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  1a0099:	29 fa                	sub    edx,edi
  1a009b:	03 51 06             	add    edx,DWORD PTR [ecx+0x6]
  1a009e:	89 d6                	mov    esi,edx
  1a00a0:	78 40                	js     1a00e2 <road_prepare_moving_sprites+0x15c>
  1a00a2:	39 55 dc             	cmp    DWORD PTR [ebp-0x24],edx
  1a00a5:	7e 3b                	jle    1a00e2 <road_prepare_moving_sprites+0x15c>
  1a00a7:	83 c0 08             	add    eax,0x8
  1a00aa:	8b 55 e8             	mov    edx,DWORD PTR [ebp-0x18]
  1a00ad:	66 03 51 02          	add    dx,WORD PTR [ecx+0x2]
  1a00b1:	66 89 55 e6          	mov    WORD PTR [ebp-0x1a],dx
  1a00b5:	8b 55 d8             	mov    edx,DWORD PTR [ebp-0x28]
  1a00b8:	66 03 51 04          	add    dx,WORD PTR [ecx+0x4]
  1a00bc:	66 89 55 e4          	mov    WORD PTR [ebp-0x1c],dx
  1a00c0:	66 8b 11             	mov    dx,WORD PTR [ecx]
  1a00c3:	66 89 50 f8          	mov    WORD PTR [eax-0x8],dx
  1a00c7:	66 8b 55 e6          	mov    dx,WORD PTR [ebp-0x1a]
  1a00cb:	66 89 50 fa          	mov    WORD PTR [eax-0x6],dx
  1a00cf:	8b 55 e4             	mov    edx,DWORD PTR [ebp-0x1c]
  1a00d2:	66 89 50 fc          	mov    WORD PTR [eax-0x4],dx
  1a00d6:	8d 56 36             	lea    edx,[esi+0x36]
  1a00d9:	66 89 50 fe          	mov    WORD PTR [eax-0x2],dx
  1a00dd:	83 c1 20             	add    ecx,0x20
  1a00e0:	eb 94                	jmp    1a0076 <road_prepare_moving_sprites+0xf0>
  1a00e2:	89 c2                	mov    edx,eax
  1a00e4:	2b 55 f0             	sub    edx,DWORD PTR [ebp-0x10]
  1a00e7:	c1 fa 03             	sar    edx,0x3
  1a00ea:	8b 7d d4             	mov    edi,DWORD PTR [ebp-0x2c]
  1a00ed:	89 57 1c             	mov    DWORD PTR [edi+0x1c],edx
  1a00f0:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  1a00f3:	39 f0                	cmp    eax,esi
  1a00f5:	74 19                	je     1a0110 <road_prepare_moving_sprites+0x18a>
  1a00f7:	c7 45 08 01 00 00 00 	mov    DWORD PTR [ebp+0x8],0x1
  1a00fe:	89 c1                	mov    ecx,eax
  1a0100:	89 f2                	mov    edx,esi
  1a0102:	89 d8                	mov    eax,ebx
  1a0104:	83 c4 24             	add    esp,0x24
  1a0107:	5b                   	pop    ebx
  1a0108:	5e                   	pop    esi
  1a0109:	5f                   	pop    edi
  1a010a:	5d                   	pop    ebp
  1a010b:	e9 31 fc ff ff       	jmp    19fd41 <merge_entries>
  1a0110:	83 c4 24             	add    esp,0x24
  1a0113:	5b                   	pop    ebx
  1a0114:	5e                   	pop    esi
  1a0115:	5f                   	pop    edi
  1a0116:	5d                   	pop    ebp
  1a0117:	c3                   	ret

001a0118 <road_draw_sprite_pass>:
  1a0118:	55                   	push   ebp
  1a0119:	89 e5                	mov    ebp,esp
  1a011b:	57                   	push   edi
  1a011c:	56                   	push   esi
  1a011d:	53                   	push   ebx
  1a011e:	83 ec 0c             	sub    esp,0xc
  1a0121:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  1a0124:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  1a0127:	8a 83 5f 4c 06 00    	mov    al,BYTE PTR [ebx+0x64c5f]
  1a012d:	88 45 f3             	mov    BYTE PTR [ebp-0xd],al
  1a0130:	8d 83 34 43 05 00    	lea    eax,[ebx+0x54334]
  1a0136:	80 7d f3 7f          	cmp    BYTE PTR [ebp-0xd],0x7f
  1a013a:	75 09                	jne    1a0145 <road_draw_sprite_pass+0x2d>
  1a013c:	8b 83 18 43 05 00    	mov    eax,DWORD PTR [ebx+0x54318]
  1a0142:	83 e8 04             	sub    eax,0x4
  1a0145:	89 83 1c 43 05 00    	mov    DWORD PTR [ebx+0x5431c],eax
  1a014b:	89 83 20 43 05 00    	mov    DWORD PTR [ebx+0x54320],eax
  1a0151:	89 83 24 43 05 00    	mov    DWORD PTR [ebx+0x54324],eax
  1a0157:	89 83 28 43 05 00    	mov    DWORD PTR [ebx+0x54328],eax
  1a015d:	89 47 1c             	mov    DWORD PTR [edi+0x1c],eax
  1a0160:	8b 83 f8 0f 03 00    	mov    eax,DWORD PTR [ebx+0x30ff8]
  1a0166:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  1a0169:	8d 93 a4 4c 06 00    	lea    edx,[ebx+0x64ca4]
  1a016f:	8b b3 98 4c 06 00    	mov    esi,DWORD PTR [ebx+0x64c98]
  1a0175:	39 f2                	cmp    edx,esi
  1a0177:	73 5e                	jae    1a01d7 <road_draw_sprite_pass+0xbf>
  1a0179:	83 ee 08             	sub    esi,0x8
  1a017c:	0f bf 46 04          	movsx  eax,WORD PTR [esi+0x4]
  1a0180:	2b 45 ec             	sub    eax,DWORD PTR [ebp-0x14]
  1a0183:	89 47 1c             	mov    DWORD PTR [edi+0x1c],eax
  1a0186:	89 77 04             	mov    DWORD PTR [edi+0x4],esi
  1a0189:	80 7d f3 7f          	cmp    BYTE PTR [ebp-0xd],0x7f
  1a018d:	75 06                	jne    1a0195 <road_draw_sprite_pass+0x7d>
  1a018f:	85 c0                	test   eax,eax
  1a0191:	7e 06                	jle    1a0199 <road_draw_sprite_pass+0x81>
  1a0193:	eb e0                	jmp    1a0175 <road_draw_sprite_pass+0x5d>
  1a0195:	85 c0                	test   eax,eax
  1a0197:	78 dc                	js     1a0175 <road_draw_sprite_pass+0x5d>
  1a0199:	66 8b 0e             	mov    cx,WORD PTR [esi]
  1a019c:	b8 dc 44 03 00       	mov    eax,0x344dc
  1a01a1:	66 83 f9 1f          	cmp    cx,0x1f
  1a01a5:	7e 1d                	jle    1a01c4 <road_draw_sprite_pass+0xac>
  1a01a7:	b8 f9 8b 02 00       	mov    eax,0x28bf9
  1a01ac:	66 81 f9 ff 0f       	cmp    cx,0xfff
  1a01b1:	7f 11                	jg     1a01c4 <road_draw_sprite_pass+0xac>
  1a01b3:	b8 20 6e 04 00       	mov    eax,0x46e20
  1a01b8:	66 81 f9 bf 00       	cmp    cx,0xbf
  1a01bd:	7f 05                	jg     1a01c4 <road_draw_sprite_pass+0xac>
  1a01bf:	b8 e0 35 04 00       	mov    eax,0x435e0
  1a01c4:	89 55 e8             	mov    DWORD PTR [ebp-0x18],edx
  1a01c7:	01 d8                	add    eax,ebx
  1a01c9:	50                   	push   eax
  1a01ca:	57                   	push   edi
  1a01cb:	e8 40 fb ff ff       	call   19fd10 <road_sprite_call_leaf>
  1a01d0:	58                   	pop    eax
  1a01d1:	5a                   	pop    edx
  1a01d2:	8b 55 e8             	mov    edx,DWORD PTR [ebp-0x18]
  1a01d5:	eb 9e                	jmp    1a0175 <road_draw_sprite_pass+0x5d>
  1a01d7:	8d 42 f8             	lea    eax,[edx-0x8]
  1a01da:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
  1a01dd:	8d 65 f4             	lea    esp,[ebp-0xc]
  1a01e0:	5b                   	pop    ebx
  1a01e1:	5e                   	pop    esi
  1a01e2:	5f                   	pop    edi
  1a01e3:	5d                   	pop    ebp
  1a01e4:	c3                   	ret
